local ZGV = ZygorGuidesViewer
local dungeonMaps = {
	-- DungeonMap.dbc row 28. Extents are in yards, in map X/Y order.
	wailingcavernsbarrens20_ = {width=1006.475, height=670.983},
}

local nextMapRefresh = 0

local function GetFloorBounds()
	local map = GetMapInfo()
	if map and GetCurrentMapDungeonLevel() == 1 then return dungeonMaps[map:lower()] end
end

function ZGV:GetCampaignDungeonWaypointMetrics(waypoint)
	local inInstance, instanceType = IsInInstance()
	local goal = waypoint.goal
	if not inInstance or instanceType ~= "party" or not goal or GetRealZoneText() ~= goal.map then
		return
	end

	local bounds = GetFloorBounds()
	local px, py = GetPlayerMapPosition("player")
	if (not bounds or not px or not py or (px == 0 and py == 0))
		and not WorldMapFrame:IsVisible() and GetTime() >= nextMapRefresh then
		nextMapRefresh = GetTime() + 0.5
		SetMapToCurrentZone()
		bounds = GetFloorBounds()
		px, py = GetPlayerMapPosition("player")
	end
	if not bounds or not px or not py or not (px >= 0 and px <= 1 and py >= 0 and py <= 1)
		or (px == 0 and py == 0) then
		return
	end

	local dx = (waypoint.x - px) * bounds.width
	local dy = (waypoint.y - py) * bounds.height
	return math.sqrt(dx*dx + dy*dy), dx, dy, -math.atan2(dx, -dy)
end
