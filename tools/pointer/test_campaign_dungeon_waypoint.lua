local root = arg[1] or "ZygorGuidesViewerRM"
local instance, instanceType, zone = true, "party", "Wailing Caverns"
local map, floor = "WailingCavernsBarrens20_", 1
local px, py = 0.5, 0.5
local mapOpen, refreshed = false, 0
ZygorGuidesViewer = {}
WorldMapFrame = {IsVisible = function() return mapOpen end}
function IsInInstance() return instance, instanceType end
function GetRealZoneText() return zone end
function GetMapInfo() return map end
function GetCurrentMapDungeonLevel() return floor end
function GetPlayerMapPosition() return px, py end
function GetTime() return 1 end
function SetMapToCurrentZone()
	refreshed = refreshed + 1
	map, floor = "WailingCavernsBarrens20_", 1
end
dofile(root .. "/CampaignDungeonWaypoint.lua")

local goal = {map = zone}
local function measure(x, y)
	return ZygorGuidesViewer:GetCampaignDungeonWaypointMetrics({goal=goal,x=x,y=y})
end

local dist, _, _, east = measure(0.6, 0.5)
assert(math.abs(dist - 100.6475) < 0.01)
local northDist, _, _, north = measure(0.5, 0.4)
assert(math.abs(northDist - 67.0983) < 0.01)
assert(east ~= north)
floor, mapOpen = 2, true
assert(measure(0.6, 0.5) == nil and refreshed == 0)
mapOpen = false
assert(measure(0.6, 0.5) and refreshed == 1)
px, py = 0, 0
assert(measure(0.6, 0.5) == nil and refreshed == 1)
px, py, zone = 0.5, 0.5, "Other dungeon"
assert(measure(0.6, 0.5) == nil)
zone, instance = goal.map, false
assert(measure(0.6, 0.5) == nil)
print("Campaign dungeon waypoint regression passed")
