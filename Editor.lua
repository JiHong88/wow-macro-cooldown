local name, addon = ...
local T = addon.T
local editor
local hints = {
    ANY = T("하나라도 준비되면 숨김. 모두 대기 중이면 첫 항목", "Clear if any ready, otherwise show first"),
    ALL = T("모두 준비되면 숨김. 첫 대기 항목 표시", "First cooling down until all ready"),
    PRIORITY = T("첫 보유 항목만 추적", "Only track the first present source"),
    MIN = T("대기 중인 항목 중 가장 짧은 시간", "Shortest active cooldown"),
    MAX = T("대기 중인 항목 중 가장 긴 시간", "Longest active cooldown"),
}

local function makeEditor(groups, changed)
    local frame = CreateFrame("Frame", "MacroCooldownGroupEditor", UIParent, "BackdropTemplate")
    frame:SetSize(480, 548)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8", edgeFile="Interface\\Buttons\\WHITE8X8", edgeSize=1})
    frame:SetBackdropColor(0.04, 0.055, 0.08, 0.98)
    frame:SetBackdropBorderColor(0.65, 0.52, 0.28)
    table.insert(UISpecialFrames, frame:GetName())
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:SetScript("OnEvent", frame.Hide)
    local function label(x,y,width,style)
        local l = frame:CreateFontString(nil, "ARTWORK", style or "GameFontHighlight")
        l:SetPoint("TOPLEFT", x,-y)
        l:SetWidth(width)
        l:SetJustifyH("LEFT")
        return l
    end
    local function button(x,y,w,text,click)
        local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        b:SetSize(w,26)
        b:SetPoint("TOPLEFT", x,-y)
        b:SetText(text)
        b:SetScript("OnClick", function()
            if not InCombatLockdown() then click() end
        end)
        return b
    end
    local draft, index, policy, dirty, confirm, redraw, selectGroup
    local title = label(18,16,398,"GameFontNormalLarge")
    button(430,10,34,"X",function() frame:Hide() end)
    local message = label(18,502,444,"GameFontNormal")
    local function navigate(n)
        if dirty and confirm~="discard" then
            confirm="discard"
            message:SetText(T("저장하지 않은 변경사항이 있습니다. 한 번 더 누르면 버립니다.",
                "Unsaved changes. Click again to discard them."))
            return
        end
        selectGroup(n)
    end
    button(16,48,44,"<",function() navigate(index==1 and #groups or index-1) end)
    button(64,48,44,">",function() navigate(index+1) end)
    button(120,48,124,T("+ 새 그룹","+ New group"),function() navigate(0) end)
    local remove = button(308,48,156,T("그룹 삭제","Remove group"),function()
        if confirm~="remove" then
            confirm = "remove"
            message:SetText(T("한 번 더 누르면 그룹만 삭제됩니다. 매크로는 남습니다.",
                "Click again to remove tracking only. The macro stays."))
            return
        end
        table.remove(groups,index)
        selectGroup(math.min(index,#groups))
        changed()
    end)
    label(18,92,117,"GameFontNormal"):SetText(T("매크로 이름","Macro name"))
    local input = CreateFrame("EditBox",nil,frame,"InputBoxTemplate")
    input:SetPoint("TOPLEFT",138,-84)
    input:SetSize(320,26)
    input:SetMaxBytes(16)
    input:SetAutoFocus(false)
    input:SetScript("OnEnterPressed",input.ClearFocus)
    input:SetScript("OnEscapePressed",input.ClearFocus)
    label(18,122,450):SetText(T("주문책·가방에서 빈 줄로 끌어 놓으세요. 별표는 고정 아이콘입니다.",
        "Drop spells or bag items below. The starred row sets the icon."))
    local rows = {}
    local function change()
        dirty, confirm = true, false
        message:SetText("")
        redraw()
    end
    input:SetScript("OnTextChanged",function(_,userInput)
        if userInput then change() end
    end)
    local function drop(i)
        if InCombatLockdown() then return end
        local source = addon.cursorSource()
        if not source then
            message:SetText(T("주문 또는 아이템을 끌어 놓으세요.", "Drag a spell or item here."))
            return
        end
        for j, s in ipairs(draft.sources) do
            if j ~= i and s.id == source.id and s.kind == source.kind then
                message:SetText(T("이미 추가된 항목입니다.", "Already added."))
                return
            end
        end
        draft.sources[math.min(i,#draft.sources+1)] = source
        ClearCursor()
        change()
    end
    local function makeRow(i)
        local y = 150 + (i-1)*34
        local target = button(16,y,280,"",function() drop(i) end)
        target:SetScript("OnReceiveDrag",function() drop(i) end)
        local icon = target:CreateTexture(nil,"ARTWORK")
        icon:SetSize(20,20)
        icon:SetPoint("LEFT",6,0)
        local caption = target:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        caption:SetPoint("LEFT",32,0)
        caption:SetWidth(236)
        caption:SetJustifyH("LEFT")
        caption:SetWordWrap(false)
        local star = button(300,y,70,"",function() draft.icon=i change() end)
        local up = button(374,y,42,T("위","Up"),function()
            local list=draft.sources
            list[i-1],list[i]=list[i],list[i-1]
            if draft.icon==i then draft.icon=i-1 elseif draft.icon==i-1 then draft.icon=i end
            change()
        end)
        local del = button(420,y,44,"X",function()
            table.remove(draft.sources,i)
            if draft.icon==i then draft.icon=1 elseif draft.icon>i then draft.icon=draft.icon-1 end
            change()
        end)
        rows[i]=function(s)
            local text, texture
            if s then text,texture=addon.describe(s) end
            icon:SetTexture(texture)
            caption:SetText(s and (text or tostring(s.id)) or T("+ 항목 추가","+ Drop here"))
            star:SetText(s and draft.icon==i and T("* 고정","* Fixed") or T("아이콘","Icon"))
            star:SetEnabled(s~=nil)
            del:SetEnabled(s~=nil)
            up:SetEnabled(i>1 and s~=nil)
        end
    end
    for i=1,addon.limit do makeRow(i) end
    local cycle = button(16,326,108,"",function()
        policy = policy % #addon.policies + 1
        draft.policy = addon.policies[policy]
        change()
    end)
    local hint = label(134,332,330)
    label(18,366,444):SetText(T("모든 줄을 위에서부터 시도합니다. 여러 항목이 함께 소모되거나 장비가 교체될 수 있습니다.",
        "Lines run in order. Multiple items may activate or gear may be equipped."))
    local function save(link)
        input:ClearFocus()
        draft.macro=input:GetText()
        local ok, result, err = pcall(addon.saveGroup,groups,draft,groups[index],link)
        if not ok or not result then
            message:SetText(ok and err or T("저장 실패. 게임 API와 매크로 빈칸을 확인하세요.", "Save failed. Check API and free macro slots."))
            return
        end
        selectGroup(index==0 and #groups or index)
        changed()
        message:SetText(T("저장했습니다. 아래 버튼으로 단축바에 놓으세요.", "Saved. Pick up the macro and place it on a bar."))
    end
    local saveButton = button(16,408,220,"",function() save(false) end)
    local link = button(244,408,220,T("기존 매크로에 표시만 연결","Link existing display only"),function() save(true) end)
    local preview = button(16,452,124,T("미리보기","Preview"),function() end)
    preview:SetScript("OnEnter",function(self)
        if InCombatLockdown() then return end
        local current=groups[index]
        local body=current and not current.owned and current.body or addon.build(draft)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        GameTooltip:SetText(T("매크로 내용","Macro body"))
        GameTooltip:AddLine(body or T("항목을 추가하세요.","Add a source."),1,1,1,true)
        GameTooltip:Show()
    end)
    preview:SetScript("OnLeave",function() GameTooltip:Hide() end)
    local pickup = button(146,452,318,T("매크로 집기 → 단축바에 놓기","Pick up macro → place on action bar"),function()
        local ok, picked = pcall(addon.pickup,groups[index])
        if ok and picked then frame:Hide()
        else message:SetText(T("커서와 매크로 변경 여부를 확인하세요.", "Check cursor and macro changes.")) end
    end)
    redraw=function()
        local current=groups[index]
        title:SetText(name .. "   /   " .. (current and (index.." / "..#groups) or T("새 그룹","New group")))
        remove:SetEnabled(current~=nil)
        input:SetEnabled(not current)
        for i,render in ipairs(rows) do render(draft.sources[i]) end
        cycle:SetText(draft.policy)
        preview:SetEnabled(#draft.sources>0)
        hint:SetText(hints[draft.policy])
        pickup:SetEnabled(current~=nil and not dirty)
        saveButton:SetText(current and T("매크로 수정 및 저장","Update macro") or T("매크로 생성 및 저장","Create macro"))
        saveButton:SetEnabled(#draft.sources>0 and (not current or current.owned))
        link:SetEnabled(#draft.sources>0 and (not current or not current.owned))
    end
    selectGroup=function(n)
        if #groups==0 then n=0 elseif n<0 then n=#groups elseif n>#groups then n=1 end
        index,policy,dirty,confirm=n,1,false,false
        local current=groups[index]
        draft={sources={},icon=1,policy="ANY"}
        if current then
            for i,s in ipairs(current.sources) do draft.sources[i]=s end
            draft.icon,draft.policy=current.icon,current.policy
            for i,p in ipairs(addon.policies) do if p==draft.policy then policy=i end end
        end
        input:SetText(current and current.macro or "")
        input:ClearFocus()
        message:SetText("")
        redraw()
    end
    selectGroup(#groups>0 and 1 or 0)
    return frame
end

function addon.openEditor(groups,changed)
    if InCombatLockdown() then return end
    if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
    editor = editor or makeEditor(groups,changed)
    editor:Show()
    editor:Raise()
end
