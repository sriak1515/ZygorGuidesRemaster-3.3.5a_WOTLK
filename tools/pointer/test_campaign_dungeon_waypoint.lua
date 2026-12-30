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
function UnitIsDeadOrGhost() return false end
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
assert(east ~= north)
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
