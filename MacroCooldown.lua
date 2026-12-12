local name, addon = ...
local rule = { macro = "WOTF_PVP", spell = 7744 }
local bars = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
    "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button" }
local overlays, targets = {}, {}
local db, timer

local function matches(button)
    local slot = button.action
    if (issecretvalue and issecretvalue(slot)) or not slot then return false end
    local kind, id = GetActionInfo(slot)
    if issecretvalue and (issecretvalue(kind) or issecretvalue(id)) then return false end
    return kind == "macro" and id and GetMacroInfo(id) == rule.macro
end

local function createOverlay(button)
    if InCombatLockdown() then return end
    local icon = button.icon or button.Icon or _G[button:GetName() .. "Icon"]
    if not icon then return end
    local frame = CreateFrame("Frame", nil, button)
    frame:Hide()
    frame:SetAllPoints(icon)
    frame:SetFrameLevel(button:GetFrameLevel() + 2)
    frame:EnableMouse(false)
    local texture = frame:CreateTexture(nil, "ARTWORK")
    texture:SetAllPoints()
    texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    texture:SetTexture(C_Spell.GetSpellTexture(rule.spell))
    frame.cd = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
    frame.cd:SetAllPoints()
    frame.cd:EnableMouse(false)
    frame.cd:SetDrawEdge(false)
    frame.cd:SetHideCountdownNumbers(false)
    overlays[button] = frame
    return frame
end

local function scan()
    wipe(targets)
    for _, prefix in ipairs(bars) do
        for i = 1, 12 do
            local button = _G[prefix .. i]
            if button then
                local ok, match = pcall(matches, button)
                if ok and match then
                    targets[button] = true
                elseif overlays[button] then
                    overlays[button]:Hide()
                end
            end
        end
    end
end

local function draw(button, delay, start, duration)
    local frame = overlays[button]
    if not delay or not matches(button) then
        if frame then frame:Hide() end
        return
    end
    frame = frame or createOverlay(button)
    if not frame then return end
    if delay == 0 then frame.cd:Clear() else frame.cd:SetCooldown(start, duration) end
    frame:Show()
end

local function refresh(event)
    if timer then timer:Cancel() timer = nil end
    if event ~= "SPELL_UPDATE_COOLDOWN" and event ~= "BAG_UPDATE_COOLDOWN"
        and event ~= "expiry" then scan() end
    if not next(targets) then return end
    local ok, delay, start, duration = pcall(addon.evaluate, rule, event)
    if not db.enabled or not ok then delay = nil end
    for button in pairs(targets) do
        if not pcall(draw, button, delay, start, duration) and overlays[button] then
            overlays[button]:Hide()
        end
    end
    if delay and delay > 0 then
        timer = C_Timer.NewTimer(delay + 0.05, function()
            timer = nil
            refresh("expiry")
        end)
    end
end

local listener = CreateFrame("Frame")
listener:RegisterEvent("ADDON_LOADED")
listener:SetScript("OnEvent", function(self, event, loaded)
    if event == "ADDON_LOADED" then
        if loaded ~= name then return end
        self:UnregisterEvent(event)
        db = type(MacroCooldownDB) == "table" and MacroCooldownDB or {}
        MacroCooldownDB = db
        db.enabled = db.enabled ~= false
        db.slot = db.slot == 14 and 14 or 13
        rule.slot = db.slot
        rule.itemID = db.itemID
        for _, key in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED",
            "PLAYER_REGEN_DISABLED", "ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED",
            "UPDATE_MACROS", "SPELL_UPDATE_COOLDOWN", "BAG_UPDATE_COOLDOWN",
            "UPDATE_SHAPESHIFT_FORM", "PLAYER_EQUIPMENT_CHANGED" }) do self:RegisterEvent(key) end
        return
    end
    refresh(event)
end)

SLASH_MACROCOOLDOWN1 = "/macrocd"
SLASH_MACROCOOLDOWN2 = "/wftpvp"
SlashCmdList.MACROCOOLDOWN = function(msg)
    local ko = GetLocale() == "koKR"
    if msg == "13" or msg == "14" then
        db.slot = tonumber(msg)
        rule.slot = db.slot
    elseif msg == "bind" then
        local id = GetInventoryItemID("player", db.slot)
        if (issecretvalue and issecretvalue(id)) or type(id) ~= "number" or id <= 0 then
            print(name, ko and "장착한 급장을 확인하세요" or "Check equipped trinket", db.slot)
            return
        end
        db.itemID, rule.itemID = id, id
    elseif msg == "on" or msg == "off" then
        db.enabled = msg == "on"
    end
    refresh("command")
    local status = db.enabled and (ko and "켜짐" or "ON") or (ko and "꺼짐" or "OFF")
    print(name, status, rule.macro, db.slot, db.itemID or (ko and "급장 미등록" or "No trinket bound"), "/macrocd 13|14|bind|on|off")
end
