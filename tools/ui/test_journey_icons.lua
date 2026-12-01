-- Run with Lua 5.1 from the viewer checkout.
local root = arg[1] or "ZygorGuidesViewerRM"
ZygorGuidesViewer = {DIR = "addon", db = {profile = {fontsize = 15}}}
function GetItemInfo() end
function GetItemIcon(id) return id == 6948 and "HearthstoneArt" end
function GetSpellInfo(id) return nil, nil, id == 2050 and "HealArt" end
dofile(root .. "/JourneyLayout.lua")
local journey = ZygorGuidesViewer.JourneyLayout

local icon = {}
function icon:SetTexture(value) self.texture = value end
function icon:SetTexCoord(...) self.coords = {...} end
function icon:SetDesaturated(value) self.desaturated = value end
function icon:SetVertexColor(_, _, _, alpha) self.alpha = alpha end
function icon:SetPoint(...) self.anchor = {...} end
local function cell(coords) return coords[1] * 4 + coords[3] * 16 end

for _, example in ipairs({
 {{action = "talk"}, "passive", 0},
 {{action = "accept"}, "incomplete", 1},
 {{action = "turnin"}, "impossible", 2},
 {{action = "goto"}, "passive", 3},
 {{action = "from"}, "passive", 4},
 {{action = "buy"}, "incomplete", 5},
 {{action = "goal", clickobject = true}, "passive", 6},
 {{action = "confirm"}, "incomplete", 7},
 {{action = "goto", routegroup = true}, "complete", 8},
 {{action = "home"}, "incomplete", 9},
 {{action = "fpath"}, "incomplete", 10},
 {{action = "goto", routegroup = true}, "incomplete", 11},
 {{action = "goto", routegroup = true, routekind = "loop"}, "incomplete", 12},
 {{script = "print(1)"}, "passive", 13},
 {{action = "rep"}, "obsolete", 14},
 {{}, "passive", 15},
}) do
 local goal, status, expected = unpack(example)
 journey:UseActionIcon(icon, goal, status)
 assert(icon.texture:find("journey%-actions%.tga") and cell(icon.coords) == expected)
 assert(icon.desaturated == (status == "obsolete"))
 assert(icon.alpha == ((status == "obsolete" or status == "impossible") and 0.65 or 1))
end

journey:UseActionIcon(icon, {action = "collect", targetid = 6948}, "passive")
assert(icon.texture == "HearthstoneArt" and icon.coords[2] == 1)
journey:UseActionIcon(icon, {action = "cast", castspellid = 2050}, "passive")
assert(icon.texture == "HealArt")
assert(journey:InlineIcon({kind = "item"}, {useitemid = 6948}, "passive") == "HearthstoneArt")
assert(journey:InlineIcon({kind = "spell"}, {castspellid = 2050}, "passive") == "HealArt")
assert(journey:InlineIcon({kind = "petaction"}, {}, "passive") == nil)
assert(cell(journey:InlineIcon({kind = "kill"}, {}, "complete").coords) == 8)
assert(cell(journey:InlineIcon({kind = "script"}, {}, "passive").coords) == 13)

local label = {GetFont = function() return "font", 20 end}
local row = {label = label}
journey:PositionIcon(icon, row, 14)
assert(icon.anchor[2] == row and icon.anchor[3] == "TOPLEFT"
 and icon.anchor[4] == 2 and icon.anchor[5] == -10)

local chrome = {}
function chrome:SetAlpha(alpha) self.alpha = alpha end
function chrome:SetTexture(texture) self.texture = texture end
function chrome:SetBlendMode(mode) self.mode = mode end
function chrome:SetAllPoints() end
local inline = {icon = {ClearAllPoints = function() end, SetPoint = function() end}}
function inline:GetNormalTexture() return chrome end
inline.GetPushedTexture = inline.GetNormalTexture
inline.GetHighlightTexture = inline.GetNormalTexture
journey:StyleInlineButton(inline, true)
assert(chrome.alpha == 0)
journey:StyleInlineButton(inline, false)
assert(chrome.alpha == 1)

local secure = {highlight = chrome}
function secure:CreateTexture() return setmetatable({}, {__index = chrome}) end
function secure:GetHighlightTexture() return self.highlight end
function secure:SetHighlightTexture(texture, blend) self.highlight = texture; self.highlight.mode = blend end
journey:StyleInlineButton(secure, true, true)
assert(secure.highlight.texture:find("journey%-hover%.tga") and secure.highlight.mode == "BLEND")
journey:StyleInlineButton(secure, false, true)
assert(secure.highlight == chrome)

print("PASS: compact Journey atlas, native art, anchoring, and button treatment")
