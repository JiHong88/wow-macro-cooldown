local _, addon = ...
local gcd = {}

local function readable(v)
    return not issecretvalue or not issecretvalue(v)
end

local function timer(start, duration, now)
    if not readable(start) or not readable(duration) then return end
    if type(start) ~= "number" or type(duration) ~= "number" then return end
    if duration == 0 then return 0 end
    return math.max(0, start + duration - now), start, duration
end

local function spellTimer(id, event, now)
    local s = C_Spell.GetSpellCooldown(id)
    if event == "SPELL_UPDATE_COOLDOWN" then gcd[id] = nil end
    if not s or not readable(s.isEnabled) or not s.isEnabled then return end
    local left, start, duration = timer(s.startTime, s.duration, now)
    if event == "SPELL_UPDATE_COOLDOWN" and readable(s.isOnGCD) and s.isOnGCD then
        if start then gcd[id] = { start, duration } end
        return 0
    end
    if readable(s.isActive) and s.isActive == false then return 0 end
    if not left or left == 0 then return left end
    local cached = gcd[id]
    if cached and start == cached[1] and duration == cached[2] then return 0 end
    if not readable(s.modRate) or (s.modRate or 1) ~= 1 then return end
    return left, start, duration
end

-- false means absent, nil means unknown. Never treat restricted data as ready.
local function itemTimer(id, slot, now)
    local a, b, enabled
    if slot then
        local equipped = GetInventoryItemID("player", slot)
        if not readable(equipped) then return end
        if not id or equipped ~= id then return false end
        a, b, enabled = GetInventoryItemCooldown("player", slot)
    else
        local count = C_Item.GetItemCount(id)
        if not readable(count) or not count then return end
        if count == 0 then return false end
        a, b, enabled = C_Item.GetItemCooldown(id)
    end
    if not readable(enabled) or (enabled ~= 1 and enabled ~= true) then return end
    return timer(a, b, now)
end

local function read(source, event, now)
    if source.kind == "spell" then return spellTimer(source.id, event, now) end
    return itemTimer(source.id, nil, now)
end

-- First return: nil -> native display, 0 -> clear, positive -> next expiry.
function addon.evaluate(rule, event)
    local now, policy = GetTime(), rule.policy or "ANY"
    local ready, unknown, earliest, chosen, start, duration
    for i = 1, rule.sources and #rule.sources or 2 do
        local left, a, b
        if rule.sources then
            left, a, b = read(rule.sources[i], event, now)
        elseif i == 1 then
            left, a, b = spellTimer(rule.spell, event, now)
        else
            left, a, b = itemTimer(rule.itemID, rule.slot, now)
        end
        if policy == "PRIORITY" and left ~= false then return left, a, b end
        if left == nil then
            unknown = true
        elseif left == 0 then
            ready = true
        elseif left then
            earliest = math.min(earliest or left, left)
            if not chosen or (policy == "MIN" and left < chosen) or (policy == "MAX" and left > chosen) then
                chosen, start, duration = left, a, b
            end
        end
    end
    if policy == "ANY" and ready then return 0 end
    if unknown then return end
    if chosen then return earliest, start, duration end
    if ready then return 0 end
end
