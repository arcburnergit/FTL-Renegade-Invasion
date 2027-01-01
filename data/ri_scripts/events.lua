
local time_increment = mods.multiverse.time_increment
local vter = mods.multiverse.vter
local userdata_table = mods.multiverse.userdata_table
local is_first_shot = mods.multiverse.is_first_shot

local offset_point_in_direction = mods.ri.offset_point_in_direction
local get_distance = mods.ri.get_distance
local get_room_at_location = mods.ri.get_room_at_location
local get_random_point_in_radius = mods.ri.get_random_point_in_radius

local emptyReq = Hyperspace.ChoiceReq()

script.on_internal_event(Defines.InternalEvents.PRE_CREATE_CHOICEBOX, function(event)
	if (event.eventName == "MV_TRAVELER" or event.eventName == "NEBULA_LIGHT_MV_TRAVELER_STARGROVE") and Hyperspace.playerVariables.loc_ri_beacon_active >= 1 then
		event:RemoveChoice(0)
		local nextEvent = Hyperspace.Event:CreateEvent("RI_TRAVELER_LOAD", 0, false)
		event:AddChoice(nextEvent, "Continue...", emptyReq, false)
	end
end)