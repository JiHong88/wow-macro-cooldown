local _, addon = ...
local ko = GetLocale() == "koKR"
function addon.T(korean, english)
    if ko then return korean end
    return english
end
local T = addon.T
addon.policies = { "ANY", "ALL", "PRIORITY", "MIN", "MAX" }
addon.limit = 5

function addon.describe(source)
    if source.kind == "spell" then
        return C_Spell.GetSpellName(source.id), C_Spell.GetSpellTexture(source.id)
    end
    return C_Item.GetItemNameByID(source.id) or ("item:" .. source.id), C_Item.GetItemIconByID(source.id)
end

function addon.cursorSource()
    if InCombatLockdown() then return end
    local kind, id, _, spell = GetCursorInfo()
    if kind == "spell" then id = spell elseif kind ~= "item" then return end
    if (issecretvalue and issecretvalue(id)) or type(id) ~= "number" or id <= 0 then return end
    return {kind = kind, id = id}
end

function addon.build(group)
    local commands, texture = {}, nil
    if #group.sources < 1 or #group.sources > addon.limit then return end
    for i, source in ipairs(group.sources) do
        local title, icon = addon.describe(source)
        if not title or title:find("[\r\n]") then return end
        if i == group.icon then texture = icon end
        if source.kind == "spell" then
            commands[i] = "/cast " .. title
        else
            commands[i] = "/use item:" .. source.id
        end
    end
    return table.concat(commands, "\n"), texture
end

local function normalized(body)
    return (body or ""):gsub("\r", ""):gsub("%s+$", "")
end

function addon.sameMacro(group, id)
    local name, icon, body = GetMacroInfo(id)
    return name == group.macro and normalized(body) == group.body
        and (not group.owned or icon == group.macroIcon)
end

-- Check both account and character lists. Never overwrite a same-name macro
-- unless it is the exact character macro previously created by this group.
local function lookup(name)
    local shared, personal = GetNumMacros()
    local base = Constants.MacroConsts.MAX_ACCOUNT_MACROS
    local found
    for i = 1, shared + personal do
        local id = i <= shared and i or base + i - shared
        local title = GetMacroInfo(id)
        if title and title:lower() == name:lower() then
            if found then return nil, true end
            found = id
        end
    end
    return found, false
end

local conflict = T("같은 이름의 매크로가 있거나 내용이 변경되었습니다. 다른 이름을 쓰거나 표시만 연결하세요.",
    "Name in use or macro changed. Choose another name or link display only.")
local unavailable = T("매크로를 저장하지 못했습니다. 빈칸과 API 지원 여부를 확인하세요.",
    "Cannot save macro. Check free character macro slots and API support.")

function addon.saveGroup(groups, draft, existing, link)
    if InCombatLockdown() then return nil, T("전투 중입니다.", "In combat.") end
    local name = draft.macro:match("^%s*(.-)%s*$")
    if name == "" or #name > 16 or name:find("[%c|]") or name:upper() == "WOTF_PVP" then
        return nil, T("16바이트 이하 이름을 입력하세요. WOTF_PVP는 예약되어 있습니다.",
            "Use a name up to 16 bytes. WOTF_PVP is reserved.")
    end
    if existing and existing.macro ~= name then return nil, conflict end
    for _, group in ipairs(groups) do
        if group ~= existing and group.macro:lower() == name:lower() then return nil, conflict end
    end
    local body, texture = addon.build(draft)
    if not body or not texture or (not link and #body > 255) then
        return nil, T("항목, 아이콘 또는 매크로 길이를 확인하세요.", "Check sources, icon or macro length.")
    end
    local id, duplicate = lookup(name)
    if duplicate then return nil, conflict end
    if link then
        if not id or GetMacroInfo(id) ~= name then
            return nil, T("같은 이름의 기존 매크로가 필요합니다.", "Enter an existing macro name exactly.")
        end
    elseif id then
        if not existing or not existing.owned or id <= Constants.MacroConsts.MAX_ACCOUNT_MACROS
            or not addon.sameMacro(existing, id) then return nil, conflict end
        if not EditMacro then return nil, unavailable end
        EditMacro(id, name, texture, body)
    else
        if not CreateMacro then return nil, unavailable end
        CreateMacro(name, texture, body, true)
    end
    id, duplicate = lookup(name)
    if not id or duplicate then return nil, unavailable end
    local actual, icon, text = GetMacroInfo(id)
    if actual ~= name or (not link and (normalized(text) ~= normalized(body)
        or id <= Constants.MacroConsts.MAX_ACCOUNT_MACROS)) then return nil, unavailable end
    local group = existing or {}
    group.macro, group.texture, group.policy = name, texture, draft.policy
    group.body, group.macroIcon, group.owned = normalized(text), icon, not link
    group.icon, group.sources = draft.icon, {}
    for i, source in ipairs(draft.sources) do group.sources[i] = {kind=source.kind, id=source.id} end
    if not existing then groups[#groups+1] = group end
    return group
end

function addon.pickup(group)
    if InCombatLockdown() or GetCursorInfo() or not PickupMacro then return false end
    local id, duplicate = lookup(group.macro)
    if duplicate or not id or not addon.sameMacro(group, id) then return false end
    PickupMacro(id)
    return GetCursorInfo() == "macro"
end
