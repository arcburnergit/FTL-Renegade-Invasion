
local time_increment = mods.multiverse.time_increment
local vter = mods.multiverse.vter
local userdata_table = mods.multiverse.userdata_table
local is_first_shot = mods.multiverse.is_first_shot

local offset_point_in_direction = mods.ri.offset_point_in_direction
local get_distance = mods.ri.get_distance
local get_room_at_location = mods.ri.get_room_at_location
local get_random_point_in_radius = mods.ri.get_random_point_in_radius

script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	local shipManager = Hyperspace.ships(weapon.iShipId)
	local i = 0
	local found = false
	local weaponList = shipManager:GetWeaponList()
	for w in vter(weaponList) do
		if tostring(w) == tostring(weapon) then
			found = true
			break
		end
		i = i + 1
	end

	if i > 0 and weaponList[i - 1].blueprint.name == "RI_MINOR_CRYSTAL_1" then
		if shipManager:HasSystem(10) and shipManager.cloakSystem.bTurnedOn and shipManager:HasAugmentation("CLOAK_FIRE") == 0 and is_first_shot(weapon, true) then
			local timer = shipManager.cloakSystem.timer
			timer.currTime = timer.currTime - timer.currGoal/5
		end
	end
end)

script.on_internal_event(Defines.InternalEvents.SHIELD_COLLISION, function(shipManager, projectile, damage, responce)
	if projectile.extend.name == "RI_MINOR_CRYSTAL_2" then
		projectile.damage.iDamage = projectile.damage.iDamage + 1
	end
	return Defines.Chain.CONTINUE
end)

script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	if weapon.blueprint.name == "RI_MINOR_ENGI_3" then
		if weapon.boostLevel >= 3 then
			weapon.boostLevel = 0
			projectile.damage.iIonDamage = projectile.damage.iIonDamage * 2
		else
			weapon.boostLevel = weapon.boostLevel + 1
		end
	end
end)

script.on_internal_event(Defines.InternalEvents.WEAPON_RENDERBOX, function(weapon, cooldown, maxCooldown, firstLine, secondLine, thirdLine)
	if weapon.blueprint.name == "RI_MINOR_ENGI_3" then
		if weapon.boostLevel >= 3 then
			secondLine = "6"
		end
	end
	return Defines.Chain.CONTINUE, firstLine, secondLine, thirdLine
end)

local fed_phantom_dist = 100
script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	if weapon.blueprint.name == "RI_MINOR_FED_2" then
		projectile.table.ri_minor_fed_phantom = {}
		projectile.table.ri_minor_fed_phantom.x = projectile.position.x
		projectile.table.ri_minor_fed_phantom.y = projectile.position.y
		projectile.table.ri_minor_fed_phantom.space = projectile.currentSpace
		projectile.table.ri_minor_fed_phantom.count = 5
	end
end)

local fed_phantom_shard_blueprint = Hyperspace.Blueprints:GetWeaponBlueprint("RI_MINOR_FED_2_PHANTOM")
script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA, function(shipManager, projectile, location, damage, forceHit, shipFriendlyFire)
	if projectile and (projectile.extend.name == "RI_MINOR_FED_2" or projectile.extend.name == "RI_MINOR_FED_2_PHANTOM") and projectile.table.ri_minor_fed_phantom then
		local spaceManager = Hyperspace.App.world.space
		local projectileNew = spaceManager:CreateLaserBlast(
			fed_phantom_shard_blueprint,
			Hyperspace.Pointf(projectile.table.ri_minor_fed_phantom.x + math.random(-50, 50), projectile.table.ri_minor_fed_phantom.y + math.random(-50, 50)),
			projectile.table.ri_minor_fed_phantom.space,
			projectile.ownerId,
			shipManager:GetRandomRoomCenter(),
			projectile.destinationSpace,
			0
			)
		projectile.table.ri_minor_fed_phantom.count = projectile.table.ri_minor_fed_phantom.count - 1
		if projectile.table.ri_minor_fed_phantom.count >= 1 then
			projectileNew.table.ri_minor_fed_phantom = projectile.table.ri_minor_fed_phantom
		end
	end
	return Defines.Chain.CONTINUE, forceHit, shipFriendlyFire
end)

script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	if weapon.blueprint.name == "RI_MINOR_FREEMAN_1" and weapon.iShipId == 0 then
		Hyperspace.ships.player:ModifyMissileCount(1)
	end
end)

local bonus_power = 0
script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA_HIT, function(shipManager, projectile, location, damage, shipFriendlyFire)
	if projectile.extend.name == "RI_MINOR_LEECH_1" and projectile.flight_animation.animName == "debris_large_fire" and bonus_power < 3 then
		bonus_power = bonus_power + 1
	end
	return Defines.Chain.CONTINUE
end)

script.on_internal_event(Defines.InternalEvents.JUMP_ARRIVE, function(shipManager)
	if shipManager.iShipId == 0 and bonus_power > 0 then
		bonus_power = 0
	end
end)

script.on_internal_event(Defines.InternalEvents.SET_BONUS_POWER, function(system, amount)
	if system.iSystemType == 3 and bonus_power > 0 then
		amount = amount + bonus_power
	end
	return Defines.Chain.CONTINUE, amount
end)

local active_oxygen_rooms = {[0] = false, [1] = false}
local oxygen_rooms = {[0] = {}, [1] = {}}
script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA_HIT, function(shipManager, projectile, location, damage, shipFriendlyFire)
	if projectile.extend.name == "RI_MINOR_LOSTSUN_1" then
		local room = get_room_at_location(shipManager, location, true)
		oxygen_rooms[shipManager.iShipId][room] = 10
		active_oxygen_rooms[shipManager.iShipId] = true
	end
	return Defines.Chain.CONTINUE
end)

script.on_internal_event(Defines.InternalEvents.SHIP_LOOP, function(shipManager)
	if active_oxygen_rooms[shipManager.iShipId] then
		local any = false
		for room in vter(shipManager.ship.vRoomList) do
			if oxygen_rooms[shipManager.iShipId][room.iRoomId] then
				shipManager.oxygenSystem:ModifyRoomOxygen(room.iRoomId, 10)
				oxygen_rooms[shipManager.iShipId][room.iRoomId] = oxygen_rooms[shipManager.iShipId][room.iRoomId] - time_increment(true)
				if oxygen_rooms[shipManager.iShipId][room.iRoomId] <= 0 then
					oxygen_rooms[shipManager.iShipId][room.iRoomId] = false
				else
					any = true
				end
			end
		end
		if not any then
			active_oxygen_rooms[shipManager.iShipId] = false
		end
	end
end)

script.on_internal_event(Defines.InternalEvents.PROJECTILE_INITIALIZE, function(projectile, blueprint)
	if blueprint.name == "RI_MINOR_LOSTSUN_2_DEBRIS" then
		projectile.target = get_random_point_in_radius(projectile.target, 100) 
		projectile.bBroadcastTarget = true
	end
end)

local last_hull = 30
script.on_internal_event(Defines.InternalEvents.SHIP_LOOP, function(shipManager)
	if shipManager.iShipId == 0 and last_hull ~= shipManager.ship.hullIntegrity.first then
		last_hull = shipManager.ship.hullIntegrity.first
		local ratio = 0
		if shipManager.ship.hullIntegrity.second > 1 then
			ratio = (shipManager.ship.hullIntegrity.first - 1) / (shipManager.ship.hullIntegrity.second - 1)
		end
		local result = 0.375 + (ratio * 0.625)
		Hyperspace.Blueprints:GetWeaponBlueprint("RI_MINOR_MANTIS_2").cooldown = 4 * result
	end
end)

script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	local shipManager = Hyperspace.ships(weapon.iShipId)
	if is_first_shot(weapon, true) and shipManager:HasEquipment("RI_MINOR_ORCHID_2") then
		for listWeapon in vter(shipManager:GetWeaponList()) do
			if listWeapon.blueprint.name == "RI_MINOR_ORCHID_2" and listWeapon.boostLevel < listWeapon.blueprint.boostPower.count then
				listWeapon.boostLevel = weapon.boostLevel + 1
			end
		end
	end
end)

script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	local shipManager = Hyperspace.ships(weapon.iShipId)
	if weapon.blueprint.name == "RI_MINOR_ROCK_2" and is_first_shot(weapon, true) then
		projectile.damage.fireChance = 0
		projectile.damage.breachChance = 10
		projectile.table.ri_minor_rock_crack = true
		projectile.flight_animation = Hyperspace.Animations:GetAnimation("ba_laser_artillery_shot")
		projectile.flight_animation:Start(true)
	end
end)

local rock_breach_blueprint = Hyperspace.Blueprints:GetWeaponBlueprint("RI_MINOR_ROCK_2_BREACH")
script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA_HIT, function(shipManager, projectile, location, damage, shipFriendlyFire)
	if projectile.table.ri_minor_rock_crack then
		local angle = math.random(0, 360)
		local target_pos = offset_point_in_direction(location, angle, 500, 0)
		local target_neg = offset_point_in_direction(location, angle, -500, 0)
		local spaceManager = Hyperspace.App.world.space
		local proj_pos = spaceManager:CreateBeam(
			rock_breach_blueprint,
			location,
			projectile.currentSpace,
			projectile.ownerId,
			location,
			target_pos,
			projectile.destinationSpace,
			500,
			0
			)
		local proj_neg = spaceManager:CreateBeam(
			rock_breach_blueprint,
			location,
			projectile.currentSpace,
			projectile.ownerId,
			location,
			target_neg,
			projectile.destinationSpace,
			500,
			0
			)
	end
	return Defines.Chain.CONTINUE
end)

script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	if weapon.blueprint.name == "RI_MINOR_SHELL_1" then
		projectile.table.ri_minor_shell_weapon = weapon
	end
end)

script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA_HIT, function(shipManager, projectile, location, damage, shipFriendlyFire)
	if projectile.table.ri_minor_shell_weapon then
		local room = get_room_at_location(shipManager, location, true)
		if not shipManager:GetSystemInRoom(room) then
			local weapon = projectile.table.ri_minor_shell_weapon
			weapon.cooldown.first = weapon.cooldown.first + 2.5
		end
	end
	return Defines.Chain.CONTINUE
end)

script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	if weapon.blueprint.name == "RI_MINOR_SLUG_1" then
		local shipManager = Hyperspace.ships(1 - weapon.iShipId)
		for crewmem in vter(shipManager.vCrewList) do
			if crewmem.table.ri_minor_slug_stun then
				crewmem.fStunTime = 3.0
			end
		end
	end
end)

script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA_HIT, function(shipManager, projectile, location, damage, shipFriendlyFire)
	if projectile.extend.name == "RI_MINOR_SLUG_1" then
		local room = get_room_at_location(shipManager, location, true)
		for crewmem in vter(shipManager.vCrewList) do
			if crewmem.iRoomId == room and crewmem.iShipId == shipManager.iShipId then
				crewmem.table.ri_minor_slug_stun = true
			end
		end
	end
	return Defines.Chain.CONTINUE
end)

script.on_internal_event(Defines.InternalEvents.JUMP_ARRIVE, function(shipManager)
	if shipManager.iShipId == 0 then
		for crewmem in vter(shipManager.vCrewList) do
			if crewmem.table.ri_minor_slug_stun then
				crewmem.table.ri_minor_slug_stun = nil
			end
		end
	end
end)

local ri_minor_slug_stun_image = Hyperspace.Resources:CreateImagePrimitiveString("people/ri_minor_slug_stun.png", -17, -17, 0, Graphics.GL_Color(1, 1, 1, 1), 1.0, false)
script.on_render_event(Defines.RenderEvents.CREW_MEMBER_HEALTH, function(crewmem)
	if crewmem.table.ri_minor_slug_stun then
		local position = crewmem:GetPosition()
		Graphics.CSurface.GL_PushMatrix()
		Graphics.CSurface.GL_Translate(position.x, position.y, 0)
		Graphics.CSurface.GL_RenderPrimitive(ri_minor_slug_stun_image)
		Graphics.CSurface.GL_PopMatrix()
	end
	return Defines.Chain.CONTINUE
end, function() return Defines.Chain.CONTINUE end)

local ion_active = {[0] = false, [1] = false}
script.on_internal_event(Defines.InternalEvents.SHIP_LOOP, function(shipManager)
	if shipManager:HasEquipment("RI_MINOR_SLUG_3") then
		for weapon in vter(shipManager:GetWeaponList()) do
			if weapon.blueprint.name == "RI_MINOR_SLUG_3" and weapon:IsChargedGoal() then
				ion_active[shipManager.iShipId] = true
			end
		end
	end
end)

script.on_internal_event(Defines.InternalEvents.GET_AUGMENTATION_VALUE, function(shipManager, aug, value)
	if aug == "ION_ARMOR" and ion_active[shipManager.iShipId] then
		value = 1
	end
	return Defines.Chain.CONTINUE, value
end)
script.on_internal_event(Defines.InternalEvents.HAS_AUGMENTATION, function(shipManager, aug, value)
	if aug == "ION_ARMOR" and ion_active[shipManager.iShipId] then
		value = 1
	end
	return Defines.Chain.CONTINUE, value
end)
script.on_internal_event(Defines.InternalEvents.HAS_EQUIPMENT, function(shipManager, aug, value)
	if aug == "ION_ARMOR" and ion_active[shipManager.iShipId] then
		value = 1
	end
	return Defines.Chain.CONTINUE, value
end)

script.on_internal_event(Defines.InternalEvents.SHIELD_COLLISION, function(shipManager, projectile, damage, responce)
	if ion_active[shipManager.iShipId] and damage.iIonDamage > 0 then
		for weapon in vter(shipManager:GetWeaponList()) do
			if weapon.blueprint.name == "RI_MINOR_SLUG_3" and weapon:IsChargedGoal() then
				weapon.cooldown.first = 0
				break
			end
		end
	end
	return Defines.Chain.CONTINUE
end)
script.on_internal_event(Defines.InternalEvents.DAMAGE_AREA_HIT, function(shipManager, projectile, location, damage, shipFriendlyFire)
	if ion_active[shipManager.iShipId] and damage.iIonDamage > 0 then
		for weapon in vter(shipManager:GetWeaponList()) do
			if weapon.blueprint.name == "RI_MINOR_SLUG_3" and weapon:IsChargedGoal() then
				weapon.cooldown.first = 0
				break
			end
		end
	end
	return Defines.Chain.CONTINUE
end)

script.on_internal_event(Defines.InternalEvents.DAMAGE_BEAM, function(shipManager, projectile, location, damage, realNewTile, beamHitType)
	if beamHitType == Defines.BeamHit.NEW_ROOM then
		if ion_active[shipManager.iShipId] and damage.iIonDamage > 0 then
			for weapon in vter(shipManager:GetWeaponList()) do
				if weapon.blueprint.name == "RI_MINOR_SLUG_3" and weapon:IsChargedGoal() then
					weapon.cooldown.first = 0
					weapon.fireWhenReady = false
					break
				end
			end
		end
	end
	return Defines.Chain.CONTINUE, beamHitType
end)


script.on_internal_event(Defines.InternalEvents.JUMP_ARRIVE, function(shipManager)
	if shipManager:HasEquipment("RI_MINOR_SLUG_2") then
		for weapon in vter(shipManager:GetWeaponList()) do
			if weapon.blueprint.name == "RI_MINOR_SLUG_2" then
				weapon.table.ri_minor_slug_double_damage = true
			end
		end
	end
end)
script.on_internal_event(Defines.InternalEvents.PROJECTILE_FIRE, function(projectile, weapon)
	if weapon.table.ri_minor_slug_double_damage then
		weapon.table.ri_minor_slug_double_damage = nil
		projectile.damage.iPersDamage = 12
	end
end)