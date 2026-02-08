local mod = get_mod("gbbh")

local Enum = mod:io_dofile("gbbh/scripts/mods/gbbh/data/enum")
local UnitUtils = mod:io_dofile("gbbh/scripts/mods/gbbh/utils/unit_utils")

local Tag = { }

function Tag.new(tagger, target, cause)
    local instance = setmetatable({ }, { __index = Tag, __tostring = Tag.tostring })

    instance._tagger = tagger
    instance._target = target
    instance._cause = cause

    if (instance._cause == Enum.Cause.Ping and mod:get("ping_owner_priority") and instance._tagger == UnitUtils.getLocalUnit()) then
        instance._priority = math.huge
    else
        instance._priority = UnitUtils.getPriority(instance._target)
    end

    return instance
end

function Tag:getTagger()
    return self._tagger
end

function Tag:getTarget()
    return self._target
end

function Tag:getCause()
    return self._cause
end

function Tag:getPriority()
    return self._priority
end

function Tag:isExpired()
    return (self._target == nil or not HEALTH_ALIVE[self._target])
end

function Tag:equals(otherTag)
    return (
        self._tagger == otherTag:getTagger()
        and self._target == otherTag:getTarget()
        and self._cause == otherTag:getCause()
    )
end

function Tag:compare(otherTag)
    if (self:equals(otherTag)) then
        return 0
    elseif (otherTag:isExpired()) then
        return 1
    elseif (self._cause == Enum.Cause.Rescue and otherTag:getCause() ~= Enum.Cause.Rescue) then
        return 1
    elseif (self._cause == Enum.Cause.Rescue and otherTag:getCause() == Enum.Cause.Rescue) then
        return 0
    elseif (self._cause == Enum.Cause.Scouting and otherTag:getCause() == Enum.Cause.Ping) then
        return -1
    elseif (self._priority == otherTag:getPriority()) then
        return 0
    elseif (self._priority > otherTag:getPriority()) then
        return 1
    end

    return -1
end

function Tag:tostring()
    return string.format("Tag{tagger=%s, target=%s, cause=%s, priority=%d, expired=%s}",
        UnitUtils.getPlayerFromUnit(self._tagger):name(),
        UnitUtils.getBreedName(self._target),
        self._cause,
        self._priority,
        self:isExpired()
    )
end

return Tag
