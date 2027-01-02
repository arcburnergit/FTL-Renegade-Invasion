
local time_increment = mods.multiverse.time_increment
local vter = mods.multiverse.vter
local userdata_table = mods.multiverse.userdata_table
local is_first_shot = mods.multiverse.is_first_shot

local laser_weapon_lists = {}
laser_weapon_lists["LASER_BURST_3"] = true
laser_weapon_lists["LASER_BURST_5"] = true
laser_weapon_lists["LASER_BURST_8"] = true
laser_weapon_lists["LASER_HULL_2"] = true
laser_weapon_lists["LASER_HULL_3"] = true
laser_weapon_lists["LASER_HULL_3_PLAYER"] = true
laser_weapon_lists["LASER_PIERCE"] = true
laser_weapon_lists["LASER_PIERCE_2"] = true
laser_weapon_lists["LASER_CHAINGUN_DAMAGE"] = true
laser_weapon_lists["LASER_FIRE"] = true
laser_weapon_lists["LASER_FROST_1"] = true
laser_weapon_lists["LASER_FROST_2"] = true
laser_weapon_lists["LASER_FROST_2_PLAYER"] = true


script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	local shipManager = Hyperspace.ships(weapon.iShipId)
	if shipManager:HasAugmentation("RI_MINOR_FED_1") > 0 and laser_weapon_lists[weapon.blueprint.name] and is_first_shot(weapon, true) and not weapon.table.ri_minor_fed_skip_next_check then
		local spaceManager = Hyperspace.App.world.space
		local projectileNew = spaceManager:CreateLaserBlast(
			weapon.blueprint,
			projectile.position,
			projectile.currentSpace,
			projectile.ownerId,
			projectile.target,
			projectile.destinationSpace,
			projectile.heading
			)
		spaceManager.projectiles:pop_back()
		projectileNew.entryAngle = projectile.entryAngle
		weapon.queuedProjectiles:push_back(projectileNew)
		weapon.table.ri_minor_fed_skip_next_check = true
	elseif weapon.table.ri_minor_fed_skip_next_check then
		weapon.table.ri_minor_fed_skip_next_check = false
	end
end)


local mantis_boost_damage = Hyperspace.StatBoostDefinition()
mantis_boost_damage.stat = Hyperspace.CrewStat.DAMAGE_MULTIPLIER
mantis_boost_damage.amount = 0.01
mantis_boost_damage.boostType = Hyperspace.StatBoostDefinition.BoostType.ADD
mantis_boost_damage.boostSource = Hyperspace.StatBoostDefinition.BoostSource.AUGMENT
mantis_boost_damage.shipTarget = Hyperspace.StatBoostDefinition.ShipTarget.ALL
mantis_boost_damage.crewTarget = Hyperspace.StatBoostDefinition.CrewTarget.ALL
mantis_boost_damage.duration = -1
mantis_boost_damage.realBoostId = Hyperspace.StatBoostDefinition.statBoostDefs:size()
Hyperspace.StatBoostDefinition.statBoostDefs:push_back(mantis_boost_damage)

local mantis_crew = {}
for item in vter(Hyperspace.Blueprints:GetBlueprintList("LIST_CREW_MANTIS")) do
	mantis_crew[item] = true
end

script.on_internal_event(Defines.InternalEvents.CREW_LOOP, function(crewmem)
	local shipManager = Hyperspace.ships(1 - crewmem.iShipId)
	if crewmem.health.first <= 0 and (not crewmem:IsDrone()) and shipManager:HasAugmentation("RI_MINOR_MANTIS_1") > 0 and (not crewmem.table.ri_minor_mantis_dead) then
		crewmem.table.ri_minor_mantis_dead = true

		local crewShip = Hyperspace.ships(crewmem.currentShipId)

		for crew in vter(crewShip.vCrewList) do
			if mantis_crew[crew.type] and crew.iShipId ~= crewmem.iShipId then
				Hyperspace.StatBoostManager.GetInstance():CreateTimedAugmentBoost(Hyperspace.StatBoost(mantis_boost_damage), crew)
			end
		end
	elseif crewmem.health.first > 0 and crewmem.table.ri_minor_mantis_dead then
		crewmem.table.ri_minor_mantis_dead = nil
	end
end)

script.on_internal_event(Defines.InternalEvents.HAS_EQUIPMENT, function(shipManager, equipment, value)
	local map = Hyperspace.App.world.starMap
	if map.bOpen and equipment == "UPG_AETHER_SCANNERS" and Hyperspace.playerVariables.loc_ri_beacon_active >= 1 then
		value = value + 1
	end
	return Defines.Chain.CONTINUE, value
end)

script.on_internal_event(Defines.InternalEvents.GET_AUGMENTATION_VALUE, function(shipManager, augment, value)
	if augment == "ROCK_ARMOR" and shipManager:HasAugmentation("RI_MINOR_ROCK_1") > 0 and shipManager.ship.hullIntegrity.first >= math.floor(shipManager.ship.hullIntegrity.second * 0.75) then 
		value = value + 0.3
	end
	return Defines.Chain.CONTINUE, value
end)

local list_crew_gas = {}
for item in vter(Hyperspace.Blueprints:GetBlueprintList("LIST_CREW_GAS")) do
	list_crew_gas[item] = true
end

script.on_internal_event(Defines.InternalEvents.CALCULATE_STAT_POST, function(crewmem, stat, def, amount, value)
	if stat == Hyperspace.CrewStat.TRUE_HEAL_AMOUNT and crewmem.currentShipId ~= crewmem.iShipId and Hyperspace.ships(crewmem.currentShipId):HasAugmentation("RI_MINOR_SHELL_2") > 0 and (not list_crew_gas[crewmem.type]) and (not crewmem:IsDrone()) then
		amount = amount - (crewmem.health.second * 0.05)
	end
	return Defines.Chain.CONTINUE, amount, value
end)

script.on_internal_event(Defines.InternalEvents.CALCULATE_STAT_POST, function(crewmem, stat, def, amount, value)

	if stat ~= Hyperspace.CrewStat.ACTIVE_HEAL_AMOUNT or crewmem.currentShipId < 0 or not Hyperspace.ships(crewmem.currentShipId) then return Defines.Chain.CONTINUE, amount, value end
	local shipManager = Hyperspace.ships(crewmem.currentShipId)

	if crewmem.currentShipId == crewmem.iShipId and shipManager:HasAugmentation("RI_MINOR_SHELL_3") > 0 and shipManager:HasSystem(5) then
		amount = amount + (crewmem.health.first * 0.03 * shipManager:GetSystem(5):GetEffectivePower())
	end
	return Defines.Chain.CONTINUE, amount, value
end)