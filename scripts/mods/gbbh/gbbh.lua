local mod = get_mod("gbbh")

local Enum = mod:io_dofile("gbbh/scripts/mods/gbbh/data/enum")
local Tag = mod:io_dofile("gbbh/scripts/mods/gbbh/data/tag")

local UnitUtils = mod:io_dofile("gbbh/scripts/mods/gbbh/utils/unit_utils")

function mod:debug(log)
    if (self._DEBUG) then
        self:echo(string.format("[Debug] %s", log))
    end
end

local function isPlayingMission()
    local gameState = Managers.presence and Managers.presence._current_game_state_name
    local gameMode = Managers.state.game_mode and Managers.state.game_mode:game_mode_name()
    return (gameState == "StateGameplay" and gameMode ~= "hub")
end

local currentTag = nil
local debounce = 0.0
local function updateTag(newTag)
    if (debounce > 0.0) then
        return false
    elseif (currentTag ~= nil) then
        if (newTag:equals(currentTag) or newTag:getTarget() == currentTag:getTarget()) then
            -- mod:debug(string.format("New tag is the same as current tag"))
            return false
        elseif (newTag:compare(currentTag) < 1) then
            -- mod:debug(string.format("Expired: %s, comparison: %d, auto?: %s:", currentTag:isExpired(), newTag:compare(currentTag), newTag:isAuto()))
            return false
        end
    end

    -- mod:debug(string.format("Current tag: %s", currentTag))
    -- mod:debug(string.format("New tag: %s", newTag))

    local result = UnitUtils.mark(newTag:getTarget())
    if (result) then
        currentTag = newTag
        -- mod:debug("Tag accepted")
    end

    debounce = 0.25
    return result
end

local function rescue(player)
    local playerUnit = player.player_unit
    local disablingUnit = UnitUtils.getDisablingUnit(playerUnit)

    if (disablingUnit == nil) then
        return false
    end

    local result = updateTag(Tag.new(playerUnit, disablingUnit, Enum.Cause.Rescue))
    if (result) then
        mod:echo(string.format("[Rescuing] Helping %s with %s", UnitUtils.getCharacterName(player), UnitUtils.getBreedName(disablingUnit)))
    end

    return result
end

local queue = nil
local function enqueueUnit(_, _, unit)
    if (not mod:get("scouting_enabled")) then
        queue = nil
        return
    elseif (UnitUtils.getPriority(unit) == -1) then
        return
    elseif (queue == nil) then
        queue = { }
    end

    queue[#queue + 1] = Tag.new(UnitUtils.getLocalUnit(), unit, Enum.Cause.Scouting)
end

local function scout()
    if (queue == nil or #queue < 1) then
        return false
    end

    local bestTag = nil
    local expired = { }
    for i, tag in pairs(queue) do
        if (tag == nil or tag:isExpired()) then
            expired[#expired + 1] = i
        elseif (currentTag ~= nil and currentTag:getTarget() == tag:getTarget()) then
            return false
        elseif (bestTag == nil or tag:compare(bestTag) == 1) then
            bestTag = tag
        end
    end

    for _, index in pairs(expired) do
        table.remove(queue, index)
    end

    if (bestTag == nil) then
        return false
    end

    local result = updateTag(bestTag)
    if (result) then
        mod:echo(string.format("[Scouting] Attacking %s", UnitUtils.getBreedName(bestTag:getTarget())))
    end

    return result
end

mod:hook_safe("HealthExtension", "init", enqueueUnit)
mod:hook_safe("HuskHealthExtension", "init", enqueueUnit)

mod:hook_safe("SmartTag", "destroy", function(self)
    if (self._tagger_unit == UnitUtils.getLocalUnit()) then
        currentTag = nil
    end
end)

mod:hook_safe("SmartTag", "init", function(_, _, _, taggerUnit, targetUnit)
    local localUnit = UnitUtils.getLocalUnit()

    if ((not mod:get("ping_enabled") and taggerUnit ~= localUnit)
        or (mod:get("ping_ignore_arbitrators") and taggerUnit ~= localUnit and UnitUtils.hasCompanion(taggerUnit))) then
        return
    end

    if ((currentTag ~= nil and currentTag:getTarget() ~= targetUnit) and UnitUtils.getPriority(unit) == -1 and updateTag(Tag.new(taggerUnit, targetUnit, Enum.Cause.Ping))) then
        mod:echo(string.format("[Ping] Helping %s with %s", UnitUtils.getCharacterName(UnitUtils.getPlayerFromUnit(taggerUnit)), UnitUtils.getBreedName(targetUnit)))
    end
end)

function mod.update(dt)
    if (not isPlayingMission()) then
        queue = nil
        currentTag = nil
        return
    end

    debounce = debounce - dt

    if (currentTag ~= nil) then
        if (not currentTag:isExpired() and currentTag:getCause() == Enum.Cause.Rescue) then
            return
        end
    end

    if (mod:get("rescue_enabled")) then
        if (mod:get("rescue_owner_priority") and rescue(UnitUtils.getLocalPlayer())) then
            return
        end

        for _, player in pairs(Managers.player:players()) do
            if (rescue(player)) then
                return
            end
        end
    end

    if (mod:get("scouting_enabled")) then
        scout()
    end
end
