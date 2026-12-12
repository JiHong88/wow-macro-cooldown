local _, addon = ...
local gcdStart, gcdDuration

local function readable(value)
    return not issecretvalue or not issecretvalue(value)
end

local function remaining(start, duration, now)
    if not readable(start) or not readable(duration) then return end
    if type(start) ~= "number" or type(duration) ~= "number" then return end
    if duration == 0 then return 0 end
    return math.max(0, start + duration - now)
end

-- nil delegates to Blizzard, zero clears our swipe, positive schedules expiry.
function addon.evaluate(rule, event)
    local spell = C_Spell.GetSpellCooldown(rule.spell)
    local item = GetInventoryItemID("player", rule.slot)
    if not readable(item) or not spell or not spell.isEnabled then return end
    local now = GetTime()
    local start, duration = spell.startTime, spell.duration
    local racial = remaining(start, duration, now)

    -- Forever only guarantees isOnGCD during SPELL_UPDATE_COOLDOWN.
    if event == "SPELL_UPDATE_COOLDOWN" then
        gcdStart, gcdDuration = nil, nil
        if spell.isOnGCD then
            if racial then gcdStart, gcdDuration = start, duration end
            return 0
        end
    end
    if spell.isActive == false or racial == 0 then return 0 end
    local delay = racial
    if item and item == rule.itemID then
        local a, b, enabled = GetInventoryItemCooldown("player", rule.slot)
        if not readable(enabled) or (enabled ~= 1 and enabled ~= true) then return end
        local trinket = remaining(a, b, now)
        if trinket == 0 then return 0 end
        if not racial or not trinket then return end
        delay = math.min(racial, trinket)
    end
    if not delay then return end
    if start == gcdStart and duration == gcdDuration then return 0 end
    if not readable(spell.modRate) or (spell.modRate or 1) ~= 1 then return end
    return delay, start, duration
end
