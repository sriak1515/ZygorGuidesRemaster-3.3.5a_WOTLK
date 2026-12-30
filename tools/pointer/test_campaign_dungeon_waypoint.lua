local root = arg[1] or "ZygorGuidesViewerRM"
local instance, instanceType, zone = true, "party", "Wailing Caverns"
local map, floor = "WailingCaverns", 1
local px, py = 0.5, 0.5
local mapOpen, refreshed = false, 0
local L = setmetatable({}, {__index=function(_, key) return key end})
local viewer = {
	BZL={}, BSZL={}, BFL={}, StandingNamesEngRev={},
	StepProto_mt={}, GoalProto_mt={__index={IsComplete=function() return false, true end}},
}
ZygorGuidesViewer = viewer
WorldMapFrame = {IsVisible = function() return mapOpen end}
tinsert, tremove = table.insert, table.remove
function ZygorGuidesViewer_L() return L end
function TableKeys(tbl)
	local keys = {}
	for key in pairs(tbl) do keys[#keys+1] = key end
	return keys
end
function IsInInstance() return instance, instanceType end
function GetRealZoneText() return zone end
function GetMapInfo() return map end
function GetCurrentMapDungeonLevel() return floor end
function GetPlayerMapPosition() return px, py end
function GetTime() return 1 end
local dead = false
function UnitIsDeadOrGhost() return dead end
function viewer:GetQuestName() return nil end
function SetMapToCurrentZone()
	refreshed = refreshed + 1
	map, floor = "WailingCaverns", 1
end

dofile(root .. "/Parser.lua")
dofile(root .. "/CampaignDungeonWaypoint.lua")
local waypoints = assert(io.open(root .. "/Waypoints.lua", "rb"))
local source = waypoints:read("*a")
waypoints:close()
local start = assert(source:find("setwaypoint = function", assert(source:find("['internal']", 1, true)), true))
local stop = assert(source:find("addmapnote = function", start, true))
local setWaypoint = assert(loadstring("return {" .. source:sub(start, stop-1) .. "}"))().setwaypoint

function FormatWaypointLocation() end
function GetRemasterArrowTitle() return "Fixture waypoint" end
function StartLibRoverPath() error("dungeon target should bypass LibRover") end
local selected
viewer.Pointer = {
	ClearWaypoints = function() end,
	SetWaypoint = function(_, continent, mapZone, x, y, data)
		assert(not continent and not mapZone, "local waypoints bypass outdoor zone lookup")
		data.x, data.y = x/100, y/100
		return data
	end,
	ShowArrow = function(_, waypoint) selected = waypoint end,
}

local function target(x, y)
	local guide = assert(viewer:ParseEntry(("step\ngoto Wailing Caverns,%d,%d |n |localmap\nkill Test##3636 |q 1487/1"):format(x,y)))
	viewer.CurrentStep = guide.steps[1]
	setWaypoint(viewer)
	assert(selected and selected.goal.action == "kill" and not selected.goal.map)
	return selected
end

local function measure(waypoint)
	return viewer:GetCampaignDungeonWaypointMetrics(waypoint)
end
local first, second = target(60,50), target(50,40)
local dist, _, _, east = measure(first)
assert(math.abs(dist - 93.6475) < 0.01)
local northDist, _, _, north = measure(second)
assert(math.abs(northDist - 62.4316) < 0.01)
local _, _, _, west = measure(target(40,50))
local _, _, _, south = measure(target(50,60))
local function near(actual, expected) return math.abs(actual - expected) < 1e-6 end
-- Same convention as GetPlayerFacing: north is 0 and angles grow counterclockwise.
assert(near(north, 0) and near(west, math.pi/2) and near(east, -math.pi/2) and near(math.abs(south), math.pi))

-- Run the real arrow update, up to its text labels, against these waypoints.
local function read(name)
	local file = assert(io.open(root .. "/" .. name, "rb"))
	local text = file:read("*a")
	file:close()
	return text
end
local pointerSource = read("Pointer.lua")
local from = assert(pointerSource:find("local function IsWorldMapVisible", 1, true))
local to = assert(pointerSource:find("\n\t-- labels", from, true))
local facing, drawn, shown = 0, nil, nil
local widget = setmetatable({}, {__index=function() return function() end end})
local arrow = setmetatable({SetTexCoord=function(_, degrees) drawn = degrees end}, {__index=widget})
local pointer = {RefreshArrowStyle=function() end}
local env = setmetatable({
	Pointer=pointer, ZGV=viewer, profile={arrowcolormode="direction"}, elapsed=0, oldangle=0,
	DEFAULT_ARROW_BAD={1,0,0}, DEFAULT_ARROW_MID={1,1,0}, DEFAULT_ARROW_GOOD={0,1,0},
	RETAIL_REMASTER_ARROW_DEG_COORDS=setmetatable({}, {__index=function(_, degrees) return {degrees} end}),
	GetPlayerFacing=function() return facing end,
	GetCurrentMapContinentAndZone=function() return 0, 0 end,
	Astrolabe=setmetatable({}, {__index=function() error("dungeon arrow used outdoor math") end}),
}, {__index=_G})
viewer.gradient3 = function() return 1, 1, 1 end
pointer.ArrowFrame_OnUpdate = nil
setfenv(assert(loadstring(pointerSource:sub(from, to) .. "\nend")), env)()
local frame = {
	_retail_style=true, arrow=arrow, gem=widget, gemhl=widget, here={Hide=function() end, zoomy=widget},
	back={turny=widget}, title=widget,
	Show=function() shown = true end, Hide=function() shown = false end,
}
local function draw(waypoint)
	drawn, shown, frame.waypoint = nil, nil, waypoint
	pointer.ArrowFrame_OnUpdate(frame, 0.02)
	return shown and drawn
end
assert(draw(second) == 0 and draw(first) == 270, "arrow points at the target")
assert(draw(target(40,50)) == 90 and draw(target(50,60)) == 180)
facing = math.pi/2
assert(draw(first) == 180, "arrow turns with the player")
facing = 0
assert(draw({x=0.6, y=0.5}) == false, "outdoor waypoints stay hidden in instances")

dead, px, py = true, 0, 0
assert(draw(first) == false and refreshed == 0, "dead players get no arrow and no map refresh")
dead, px, py = false, 0.5, 0.5
assert(draw(first) == 270, "arrow returns after resurrection")
assert(read("files.xml"):find('<Script file="CampaignDungeonWaypoint.lua"/>', 1, true))
mapOpen, map = true, "WailingCavernsBarrens20_"
assert(measure(first) == nil)
map, floor = "WailingCaverns", 2
assert(measure(first) == nil and refreshed == 0)
mapOpen = false
assert(measure(first) and refreshed == 1)
px, py = 0, 0
assert(measure(first) == nil and refreshed == 1)
px, py, zone = 0.5, 0.5, "Other dungeon"
assert(measure(first) == nil)
zone, instance = first.localmapName, false
assert(measure(first) == nil)
print("Campaign dungeon waypoint regression passed")
