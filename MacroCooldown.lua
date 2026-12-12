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
    if kind ~= "macro" or not id then return end
    local macro = GetMacroInfo(id)
    if macro == rule.macro then return rule end
    for _, group in ipairs(db.groups) do
        if group.macro == macro and addon.sameMacro(group, id) then return group end
    end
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
    frame.art = texture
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
                    targets[button] = match
                elseif overlays[button] then
                    overlays[button]:Hide()
                end
            end
        end
    end
end

local function draw(button, group, delay, start, duration)
    local frame = overlays[button]
    if not delay or matches(button) ~= group then
        if frame then frame:Hide() end
        return
    end
    frame = frame or createOverlay(button)
    if not frame then return end
    frame.art:SetTexture(group.texture or C_Spell.GetSpellTexture(group.spell))
    if delay == 0 then frame.cd:Clear() else frame.cd:SetCooldown(start, duration) end
    frame:Show()
end

local function refresh(event)
    if timer then timer:Cancel() timer = nil end
    if event ~= "SPELL_UPDATE_COOLDOWN" and event ~= "BAG_UPDATE_COOLDOWN"
        and event ~= "expiry" then scan() end
    if not next(targets) then return end
    local results, nextExpiry = {}, nil
    for button, group in pairs(targets) do
        if not results[group] then
            local ok, delay, start, duration = pcall(addon.evaluate, group, event)
            if not db.enabled or not ok then delay = nil end
            results[group] = {delay, start, duration}
            if delay and delay > 0 then nextExpiry = math.min(nextExpiry or delay, delay) end
        end
        local r = results[group]
        if not pcall(draw, button, group, r[1], r[2], r[3]) and overlays[button] then
            overlays[button]:Hide()
        end
    end
    if nextExpiry then
        timer = C_Timer.NewTimer(nextExpiry + 0.05, function()
            timer = nil
            refresh("expiry")
        end)
    end
end

local ko = GetLocale() == "koKR"
local updatePanel, category
local function openGroups()
    addon.openEditor(db.groups, function() refresh("groups") end)
end

local function equipped(slot)
    local id = GetInventoryItemID("player", slot)
    if (issecretvalue and issecretvalue(id)) or type(id) ~= "number" or id <= 0 then return end
    return id
end

local function bind(slot, expected)
    local id = equipped(slot)
    if not id or (expected and expected ~= id) then return false end
    db.slot, rule.slot = slot, slot
    db.itemID, rule.itemID = id, id
    return true
end

local function createSettings()
    if updatePanel or InCombatLockdown() or not Settings or not Settings.RegisterCanvasLayoutCategory then return end
    local panel = CreateFrame("Frame")
    panel:Hide()
    local function label(y, font, text)
        local line = panel:CreateFontString(nil, "ARTWORK", font)
        line:SetPoint("TOPLEFT", 16, -y)
        line:SetPoint("TOPRIGHT", -16, -y)
        line:SetJustifyH("LEFT")
        line:SetText(text)
        return line
    end
    local function button(x, y, text, action)
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetPoint("TOPLEFT", x, -y)
        b:SetSize(180, 28)
        b:SetText(text)
        b:SetScript("OnClick", function()
            if not InCombatLockdown() then action() refresh("settings") end
            updatePanel()
        end)
        return b
    end
    label(16, "GameFontNormalLarge", name)
    label(52, "GameFontHighlight", ko and "착용 중인 PvP 급장을 선택하세요. 이 캐릭터에 바로 저장됩니다."
        or "Select your equipped PvP trinket. Changes are saved immediately for this character.")
    local rows = {}
    local function row(slot, y, title)
        local entry = { text = label(y, "GameFontNormal", title) }
        entry.button = button(16, y + 24, title, function()
            if entry.id then bind(slot, entry.id) end
        end)
        rows[slot] = entry
    end
    row(13, 98, ko and "위쪽 급장 등록 (13)" or "Bind upper trinket (13)")
    row(14, 172, ko and "아래쪽 급장 등록 (14)" or "Bind lower trinket (14)")
    local status = label(252, "GameFontHighlight", "")
    local clear = button(16, 292, ko and "등록 해제" or "Unbind", function()
        db.itemID, rule.itemID = nil, nil
    end)
    local toggle = button(208, 292, "", function() db.enabled = not db.enabled end)
    label(344, "GameFontHighlight", ko and "WOTF_PVP 매크로의 /사용 번호도 선택한 슬롯에 맞춰 주세요. 다른 장신구로 바꾸면 그 장신구가 사용될 수 있습니다."
        or "Match the /use slot in WOTF_PVP to your selection. Swapping gear can activate a different item.")
    local groupsButton = button(16, 400, ko and "매크로 그룹 관리" or "Manage groups", openGroups)
    updatePanel = function()
        local locked = InCombatLockdown()
        for slot, entry in pairs(rows) do
            entry.id = not locked and equipped(slot) or nil
            local link = entry.id and GetInventoryItemLink("player", slot)
            if issecretvalue and issecretvalue(link) then link = nil end
            entry.text:SetText(slot .. "   " .. (link or entry.id or (locked and "—") or (ko and "비어 있음" or "Empty")))
            entry.button:SetEnabled(entry.id ~= nil)
        end
        local info = ko and "급장 미등록" or "No trinket bound"
        if locked then
            info = ko and "전투 종료 후 설정할 수 있습니다." or "Settings are locked during combat."
        elseif db.itemID then
            info = (ko and "등록 슬롯 " or "Bound slot ") .. db.slot .. "   ·   ID " .. db.itemID
            if db.itemID ~= rows[db.slot].id then info = info .. (ko and "   (미착용)" or "   (not equipped)") end
        end
        status:SetText(info)
        clear:SetEnabled(not locked and db.itemID ~= nil)
        toggle:SetEnabled(not locked)
        groupsButton:SetEnabled(not locked)
        toggle:SetText(db.enabled and (ko and "표시 끄기" or "Disable overlay") or (ko and "표시 켜기" or "Enable overlay"))
    end
    panel:SetScript("OnShow", updatePanel)
    category = Settings.RegisterCanvasLayoutCategory(panel, name)
    Settings.RegisterAddOnCategory(category)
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
        db.groups = type(db.groups) == "table" and db.groups or {}
        db.slot = db.slot == 14 and 14 or 13
        rule.slot = db.slot
        rule.itemID = db.itemID
        createSettings()
        for _, key in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED",
            "PLAYER_REGEN_DISABLED", "ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED",
            "UPDATE_MACROS", "SPELL_UPDATE_COOLDOWN", "BAG_UPDATE_COOLDOWN",
            "UPDATE_SHAPESHIFT_FORM", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED" }) do self:RegisterEvent(key) end
        return
    end
    if event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_ENTERING_WORLD" then createSettings() end
    if updatePanel and (event == "PLAYER_EQUIPMENT_CHANGED" or event == "PLAYER_REGEN_DISABLED"
        or event == "PLAYER_REGEN_ENABLED") then updatePanel() end
    refresh(event)
end)

SLASH_MACROCOOLDOWN1 = "/macrocd"
SLASH_MACROCOOLDOWN2 = "/wftpvp"
SlashCmdList.MACROCOOLDOWN = function(msg)
    if msg == "groups" then
        openGroups()
        return
    elseif msg == "ui" and category and not InCombatLockdown() then
        Settings.OpenToCategory(category:GetID())
        return
    elseif msg == "13" or msg == "14" then
        db.slot = tonumber(msg)
        rule.slot = db.slot
    elseif msg == "bind" then
        if not bind(db.slot) then
            print(name, ko and "장착한 급장을 확인하세요" or "Check equipped trinket", db.slot)
            return
        end
    elseif msg == "on" or msg == "off" then
        db.enabled = msg == "on"
    end
    refresh("command")
    if updatePanel then updatePanel() end
    local status = db.enabled and (ko and "켜짐" or "ON") or (ko and "꺼짐" or "OFF")
    print(name, status, rule.macro, db.slot, db.itemID or (ko and "급장 미등록" or "No trinket bound"), "/macrocd groups|ui|13|14|bind|on|off")
end
