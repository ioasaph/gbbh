local mod = get_mod("gbbh")

local UnitUtils = mod:io_dofile("gbbh/scripts/mods/gbbh/utils/unit_utils")

local Tag = { }

function Tag.new(tagger, target, auto)
    local instance = setmetatable({ }, { __index = Tag, __tostring = Tag.tostring })

    instance._tagger = tagger
    instance._target = target
    instance._auto = auto

    instance._priority = UnitUtils.getPriority(instance._target)
    return instance
end

function Tag:getTagger()
    return self._tagger
end

function Tag:getTarget()
    return self._target
end

function Tag:isAuto()
    return self._auto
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
        and self._auto == otherTag:isAuto()
    )
end

function Tag:compare(otherTag)
    if (self:equals(otherTag)) then
        return 0
    elseif (mod:get("ping_owner_priority") and self._tagger == UnitUtils.getLocalUnit()) then
        return 1
    elseif (self._priority == otherTag:getPriority()) then
        if (self._auto and not otherTag:isAuto()) then
            return 1
        else
            return 0
        end
    elseif (self._priority > otherTag:getPriority()) then
        return 1
    end

    return -1
end

function Tag:tostring()
    return string.format("Tag{tagger=%s, target=%s, auto=%s, priority=%d, expired=%s}",
        UnitUtils.getPlayerFromUnit(self._tagger):name(),
        UnitUtils.getBreedName(self._target),
        self._auto,
        self._priority,
        self:isExpired()
    )
end

return Tag
