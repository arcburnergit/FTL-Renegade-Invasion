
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
	if equipment == "UPG_AETHER_SCANNERS" and Hyperspace.playerVariables.loc_ri_beacon_active >= 1 then
		value = value + 1
	end
	return Defines.Chain.CONTINUE, value
end)