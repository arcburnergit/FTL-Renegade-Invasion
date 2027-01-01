
local time_increment = mods.multiverse.time_increment
local vter = mods.multiverse.vter
local userdata_table = mods.multiverse.userdata_table
local is_first_shot = mods.multiverse.is_first_shot

script.on_internal_event(Defines.InternalEvents.POWER_REQ, function(power, req, state)
	--if power.def.name == "ri_minor_crew_fed_4_cheat" then print("state:"..tostring(state)) end
	if power.def.name == "ri_minor_crew_fed_4_cheat" and not power.crew:OutOfGame() and state == 20 then
		local crewmem = power.crew
		if crewmem.health.first <= 0 or crewmem.bDead then
			state = 1
		end
	end
	--if power.def.name == "ri_minor_crew_fed_4_cheat" then print("end state:"..tostring(state)) end
	return Defines.Chain.CONTINUE, state
end)

script.on_internal_event(Defines.InternalEvents.CREW_LOOP, function(crewmem)
	if crewmem.type == "ri_minor_fed_4" then
		for power in vter(crewmem.extend.crewPowers) do
			local state = power:PowerReady()
			if power.def.name == "ri_minor_crew_fed_4_cheat" and state == 1 then
				print("trigger")
				power:ActivatePower()
				power.powerCharges.first = 0
				print("after trigger")
				--power:ActivateTemporaryPower()
			end
		end
	end
end)

script.on_internal_event(Defines.InternalEvents.ACTIVATE_POWER, function(power, ship)
	if power.def.name == "ri_minor_crew_fed_4_cheat" then 
		print("activate") 
		local crewmem = power.crew
		print(crewmem.health.first)
		print(crewmem.bDead)
		if crewmem.health.first <= 0 or crewmem.bDead then
			crewmem.health.first = 1
			crewmem.bDead = false
			power:ActivateTemporaryPower()
		end
	end
	return Defines.Chain.CONTINUE
end)

local freeman_boost_health = Hyperspace.StatBoostDefinition()
freeman_boost_health.stat = Hyperspace.CrewStat.MAX_HEALTH
freeman_boost_health.amount = 1
freeman_boost_health.boostType = Hyperspace.StatBoostDefinition.BoostType.ADD
freeman_boost_health.boostSource = Hyperspace.StatBoostDefinition.BoostSource.AUGMENT
freeman_boost_health.shipTarget = Hyperspace.StatBoostDefinition.ShipTarget.ALL
freeman_boost_health.crewTarget = Hyperspace.StatBoostDefinition.CrewTarget.ALL
freeman_boost_health.duration = -1
freeman_boost_health.realBoostId = Hyperspace.StatBoostDefinition.statBoostDefs:size()
Hyperspace.StatBoostDefinition.statBoostDefs:push_back(freeman_boost_health)

local freeman_boost_speed = Hyperspace.StatBoostDefinition()
freeman_boost_speed.stat = Hyperspace.CrewStat.MOVE_SPEED_MULTIPLIER
freeman_boost_speed.amount = 1.03
freeman_boost_speed.boostType = Hyperspace.StatBoostDefinition.BoostType.MULT
freeman_boost_speed.boostSource = Hyperspace.StatBoostDefinition.BoostSource.AUGMENT
freeman_boost_speed.shipTarget = Hyperspace.StatBoostDefinition.ShipTarget.ALL
freeman_boost_speed.crewTarget = Hyperspace.StatBoostDefinition.CrewTarget.ALL
freeman_boost_speed.duration = -1
freeman_boost_speed.realBoostId = Hyperspace.StatBoostDefinition.statBoostDefs:size()
Hyperspace.StatBoostDefinition.statBoostDefs:push_back(freeman_boost_speed)

local freeman_boost_damage = Hyperspace.StatBoostDefinition()
freeman_boost_damage.stat = Hyperspace.CrewStat.DAMAGE_MULTIPLIER
freeman_boost_damage.amount = 1.03
freeman_boost_damage.boostType = Hyperspace.StatBoostDefinition.BoostType.MULT
freeman_boost_damage.boostSource = Hyperspace.StatBoostDefinition.BoostSource.AUGMENT
freeman_boost_damage.shipTarget = Hyperspace.StatBoostDefinition.ShipTarget.ALL
freeman_boost_damage.crewTarget = Hyperspace.StatBoostDefinition.CrewTarget.ALL
freeman_boost_damage.duration = -1
freeman_boost_damage.realBoostId = Hyperspace.StatBoostDefinition.statBoostDefs:size()
Hyperspace.StatBoostDefinition.statBoostDefs:push_back(freeman_boost_damage)

script.on_internal_event(Defines.InternalEvents.ACTIVATE_POWER, function(power, ship)
	if power.def.name == "og_minor_freeman_2_boost" then
		Hyperspace.StatBoostManager.GetInstance():CreateTimedAugmentBoost(Hyperspace.StatBoost(freeman_boost_health), power.crew)
		Hyperspace.StatBoostManager.GetInstance():CreateTimedAugmentBoost(Hyperspace.StatBoost(freeman_boost_speed), power.crew)
		Hyperspace.StatBoostManager.GetInstance():CreateTimedAugmentBoost(Hyperspace.StatBoost(freeman_boost_damage), power.crew)
	end
end)