local mod = get_mod("gbbh")

local UnitUtils = class("UnitUtils")
UnitUtils._marking = false

function UnitUtils.getLocalPlayer()
    return Managers.player:local_player_safe(1)
end

function UnitUtils.getLocalUnit()
    return UnitUtils.getLocalPlayer().player_unit
end

function UnitUtils.getPlayerFromUnit(unit)
    for _, player in pairs(Managers.player:players()) do
        if (player.player_unit == unit) then
            return player
        end
    end

    return UnitUtils.getLocalPlayer()
end

function UnitUtils.getCharacterName(player)
    if (player.player_unit == UnitUtils.getLocalUnit()) then
        return "[owner]"
    end

    return player:profile().name
end

function UnitUtils.hasCompanion(unit)
    local spawner = ScriptUnit.has_extension(unit, "companion_spawner_system")
    return (spawner ~= nil and spawner:should_have_companion())
end

function UnitUtils.getDisablingUnit(unit)
    local unitData = ScriptUnit.has_extension(unit, "unit_data_system")
    if (unitData == nil) then
        return
    end

    local state = unitData:read_component("disabled_character_state")
    if (state == nil or not state.is_disabled or state.disabling_unit == nil or not HEALTH_ALIVE[state.disabling_unit]) then
        return
    end

    return state.disabling_unit
end

function UnitUtils.getBreedName(unit)
    local name = "[enemy]"
    local unitData = ScriptUnit.has_extension(unit, "unit_data_system")

    if (unitData ~= nil) then
        local breed = unitData:breed()
        name = ((breed ~= nil and breed.name) or name)
    end

    return name
end

function UnitUtils.getPriority(unit)
    return mod.UnitPriority[UnitUtils.getBreedName(unit)] or -1
end

function UnitUtils.mark(unit)
    if (UnitUtils._marking) then
        -- mod:debug("Mark fail: already marking")
        return false
    end

    local localUnit = UnitUtils.getLocalUnit()
    if (not UnitUtils.hasCompanion(localUnit)) then
        -- mod:debug("Mark fail: hound isn't spawned")
        return false
    end

    local unitData = ScriptUnit.has_extension(unit, "unit_data_system")
    if (unitData == nil) then
        -- mod:debug("Mark fail: unit has no data")
        return false
    end

    local tags = Managers.state.extension:system("smart_tag_system")
    if (tags == nil) then
        -- mod:debug("Mark fail: tag system isn't initialised")
        return false
    end

    UnitUtils._marking = true
    tags:set_contextual_unit_tag(localUnit, unit, true)
    UnitUtils._marking = false

    return true
end

return UnitUtils
