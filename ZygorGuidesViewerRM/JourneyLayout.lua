-- Compact campaign layout. Native Zygor frames retain their actions.
local ZGV = ZygorGuidesViewer
local J = {}
ZGV.JourneyLayout = J

function J:IsActive()
 local profile = ZGV.db and ZGV.db.profile
 local narration = ZGV.CampaignNarration
 return profile and profile.displaymode == "guide" and not profile.showallsteps
     and ZGV:IsRemasterSkin() and narration and narration:HasCurrentGuide()
end

local function anchor(frame, point, relative, relativePoint, x, y)
 frame:ClearAllPoints()
 frame:SetPoint(point, relative, relativePoint, x, y)
end

local function reparent(frame, parent, point, relative, relativePoint, x, y)
 frame:SetParent(parent)
 anchor(frame, point, relative, relativePoint, x, y)
end

function J:ToggleControls(frames)
 frames.journeyControlsOpen = not frames.journeyControlsOpen
 ZGV:ResizeFrame()
end

function J:Arrange(f, resizeUp)
 if not self:IsActive() then
  if f.journeyActive then
   f.journeyActive = nil
   f.journeyControls:Hide()
   reparent(f.prevButton, f.toolbar, "LEFT", f.guideButton, "RIGHT", 8, 0)
   reparent(f.nextButton, f.toolbar, "LEFT", f.prevButton, "RIGHT", 4, 0)
   reparent(f.stepLabel, f.toolbar, "LEFT", f.nextButton, "RIGHT", 8, 0)
   f.lockButton:SetWidth(20) f.lockButton:SetText(ZGV.db.profile.windowlocked and "L" or "U")
   f.miniButton:SetWidth(20) f.miniButton:SetText("M")
   f.settingsButton:SetWidth(20) f.settingsButton:SetText("S")
   if not ZGV.remasterChromeHidden then f.toolbar:Show() end
  end
  return
 end

 if not f.journeyActive then
  f.journeyActive = true
  -- Leave a slot for the existing Story button beside Close.
  anchor(f.journeyControls, "RIGHT", f.closeButton, "LEFT", -38, 0)
  reparent(f.nextButton, f.header, "RIGHT", f.journeyControls, "LEFT", -3, 0)
  reparent(f.stepLabel, f.header, "RIGHT", f.nextButton, "LEFT", -3, 0)
  reparent(f.prevButton, f.header, "RIGHT", f.stepLabel, "LEFT", -3, 0)
  f.lockButton:SetWidth(42) f.lockButton:SetText(ZGV.db.profile.windowlocked and "Unlock" or "Lock")
  f.miniButton:SetWidth(50) f.miniButton:SetText("Steps")
  f.settingsButton:SetWidth(58) f.settingsButton:SetText("Settings")
  f.journeyControls:Show()
 end

 local outer = resizeUp and "BOTTOM" or "TOP"
 local inner = resizeUp and "TOP" or "BOTTOM"
 local sign = resizeUp and 1 or -1
 local function edge(frame, side, relative, relativeSide, x, y)
  anchor(frame, side.."LEFT", relative, relativeSide.."LEFT", x, y)
  frame:SetPoint(side.."RIGHT", relative, relativeSide.."RIGHT", -x, y)
 end
 edge(f.header, outer, f.root, outer, 4, sign * 3)
 edge(f.toolbar, outer, f.header, inner, 0, sign * 2)
 local adjacent = f.journeyControlsOpen and f.toolbar or f.header
 edge(f.content, outer, adjacent, inner, 0, sign * 4)
 for _, side in ipairs({"LEFT","RIGHT"}) do
  f.content:SetPoint(inner..side, f.root, inner..side, side == "LEFT" and 4 or -4, -sign * 4)
 end
 edge(f.separator, outer, f.header, inner, 0, sign)
 f.footer:Hide()
 if f.journeyControlsOpen then f.toolbar:Show() else f.toolbar:Hide() end
 return true
end

function J:ChromeHeight(frames)
 return frames.header:GetHeight() + 15
     + (frames.journeyControlsOpen and frames.toolbar:GetHeight() + 2 or 0)
end

function J:HasObjective(step)
 for _, goal in ipairs(step.goals) do
  if goal.action ~= "goto" and goal.action ~= "info" and goal:GetStatus() ~= "hidden" then return true end
 end
 return false
end

function J:GoalStyle(goal, first, hasObjective)
 if hasObjective and goal.action == "goto" and goal:GetStatus() == "passive" then return "coordinate" end
 if first then return "primary" end
end

function J:IconHeight()
 return math.max(18, ZGV.db.profile.fontsize + 2)
end

function J:TextIndent()
 return self:IconHeight() + 4
end

local actionIcons = {
 talk = 0, accept = 1, turnin = 2, ["goto"] = 3,
 kill = 4, from = 4, get = 5, collect = 5, goldcollect = 5, buy = 5,
 confirm = 7, home = 9, fpath = 10,
}
local actionAtlas = ZGV.DIR.."\\Skin\\journey-actions.tga"
local hoverTexture = ZGV.DIR.."\\Skin\\journey-hover.tga"

local function atlasIcon(cell)
 local x, y = cell % 4 / 4, math.floor(cell / 4) / 4
 return {file = actionAtlas, coords = {x, x + 0.25, y, y + 0.25}}
end

local function subjectIcon(goal)
 local item = goal.useitemid or goal.useitem or goal.itemid or goal.item
 if not item and (actionIcons[goal.action] == 5 or goal.action == "trash") then
  item = goal.targetid or goal.target
 end
 if item then return (GetItemIcon and GetItemIcon(item)) or select(10, GetItemInfo(item)) end
 local spell = goal.castspellid or goal.castspell or goal.recipeid
 if spell then return select(3, GetSpellInfo(spell)) end
end

function J:InlineIcon(spec, goal, status)
 if spec.kind == "item" or spec.kind == "spell" then return subjectIcon(goal) end
 local cell = actionIcons[spec.kind]
 if spec.kind == "script" then cell = 13 end
 if cell then return atlasIcon(status == "complete" and 8 or cell) end
end

function J:UseActionIcon(icon, goal, status)
 local art
 if status == "complete" then
  art = atlasIcon(8)
 elseif goal.routegroup then
  art = atlasIcon(goal.routekind == "loop" and 12 or 11)
 else
  art = subjectIcon(goal) or atlasIcon(goal.action == "goal" and goal.clickobject and 6 or actionIcons[goal.action]
      or (goal.script and 13) or (goal.action and 14 or 15))
 end
 icon:SetTexture(type(art) == "table" and art.file or art)
 if type(art) == "table" then
  icon:SetTexCoord(unpack(art.coords))
 else
  icon:SetTexCoord(0, 1, 0, 1)
 end
 icon:SetDesaturated(status == "obsolete")
 icon:SetVertexColor(1, 1, 1, (status == "impossible" or status == "obsolete") and 0.65 or 1)
end

function J:StyleInlineButton(button, active, secure)
 if (button.journeyStyle or false) == active then return end
 button.journeyStyle = active or nil
 if secure then
  if not button.journeyHighlight then
   button.journeyHighlight = button:CreateTexture(nil, "HIGHLIGHT")
   button.journeyHighlight:SetTexture(hoverTexture)
   button.journeyHighlight:SetAllPoints(button)
   button.defaultHighlight = button:GetHighlightTexture()
  end
  if active then
   button:SetHighlightTexture(button.journeyHighlight, "BLEND")
  else
   button:SetHighlightTexture(button.defaultHighlight, "ADD")
  end
  return
 end
 local alpha = active and 0 or 1
 button:GetNormalTexture():SetAlpha(alpha)
 button:GetPushedTexture():SetAlpha(alpha)
 button:GetHighlightTexture():SetAlpha(alpha)
 local inset = active and 1 or 2
 button.icon:ClearAllPoints()
 button.icon:SetPoint("TOPLEFT", button.overlay, "TOPLEFT", inset, -inset)
 button.icon:SetPoint("BOTTOMRIGHT", button.overlay, "BOTTOMRIGHT", -inset, inset)
end

function J:PositionIcon(icon, row, size)
 local fontSize = select(2, row.label:GetFont()) or ZGV.db.profile.fontsize
 local slot = self:IconHeight()
 icon:SetPoint("LEFT", row, "TOPLEFT", (slot - size) / 2, -math.max(slot, fontSize) / 2)
end
