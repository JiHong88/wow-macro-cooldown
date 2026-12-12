local ns, now, combat, macro = {}, 100, false, "WOTF_PVP"
local spell = {isEnabled=true, startTime=90, duration=120}
local item, duration, enabled = 42, 30, 1
function GetTime() return now end
function issecretvalue(v) return v == "secret" end
function GetInventoryItemID() return item end
function GetInventoryItemCooldown(_, slot) return 90, duration, enabled end
C_Spell = {GetSpellCooldown=function(id) assert(id == 7744) return spell end,
    GetSpellTexture=function() return 123 end}
local function loadModule(path) assert(loadfile(path))("MacroCooldown", ns) end
loadModule("Cooldown.lua")
local function check(expected, event)
    local delay, start, length = ns.evaluate({spell=7744,slot=13,itemID=42}, event)
    assert(delay == expected, tostring(delay) .. " expected " .. tostring(expected))
    if delay and delay > 0 then assert(start == 90 and length == 120) end
end
check(20)
duration=0
check(0)
spell.duration=0
check(0)
duration=30
check(0)
spell.duration="secret"
check(nil)
spell.duration=120
spell.isOnGCD=true
check(0,"SPELL_UPDATE_COOLDOWN")
check(0,"BAG_UPDATE_COOLDOWN")
spell.isOnGCD=false
check(20,"SPELL_UPDATE_COOLDOWN")
duration="secret"
check(nil)
duration=30
enabled=0
check(nil)
enabled=1
item=nil
check(110)
item=43
duration=0
check(110)
spell.duration=0
check(0)
spell.duration=120
duration=30
item="secret"
check(nil)
item=42
now=120
check(0)
now=100

local handler, overlay, expiry
local noop=function() end
local methods=setmetatable({
    SetScript=function(self,key,fn)
        if key=="OnEvent" then handler=fn else self[key]=fn end
    end,
    SetText=function(self,value) self.text=value end,
    SetEnabled=function(self,value) self.enabled=value end,
    CreateTexture=function(self) return self end,
    GetFrameLevel=function() return 1 end,
    Show=function(self) self.visible=true end,
    Hide=function(self) self.visible=false end,
    Clear=function(self) self.length=nil end,
    SetCooldown=function(self,_,d) self.length=d end,
}, {__index=function() return noop end})
local buttons, panel = {}
methods.CreateFontString=function() return setmetatable({}, {__index=methods}) end
function CreateFrame(kind,_,parent)
    assert(not combat)
    local frame=setmetatable({visible=false,length=false},{__index=methods})
    if parent and kind=="Frame" then overlay=frame end
    if kind=="Button" then buttons[#buttons+1]=frame end
    return frame
end
ActionButton1={action=1,icon={},GetFrameLevel=methods.GetFrameLevel}
function GetActionInfo() return "macro", 1 end
function GetMacroInfo() return macro end
function GetLocale() return "koKR" end
function InCombatLockdown() return combat end
function wipe(t) for k in pairs(t) do t[k]=nil end end
local expectedDelay=110.05
C_Timer={NewTimer=function(delay,fn) assert(delay==expectedDelay) expiry=fn return {Cancel=noop} end}
SlashCmdList={}
Settings={
    RegisterCanvasLayoutCategory=function(frame,name)
        assert(name=="MacroCooldown")
        panel=frame
        return {GetID=function() return 123 end}
    end,
    RegisterAddOnCategory=noop,
    OpenToCategory=function(id) assert(id==123) panel:OnShow() end
}
function GetInventoryItemLink() return nil end
MacroCooldownDB={slot=14,enabled=false}
loadModule("Groups.lua")
loadModule("Editor.lua")
loadModule("MacroCooldown.lua")
handler(listener or {UnregisterEvent=noop,RegisterEvent=noop},"ADDON_LOADED","MacroCooldown")
assert(MacroCooldownDB.slot==14 and not MacroCooldownDB.enabled)
combat=true
SlashCmdList.MACROCOOLDOWN("on")
assert(not overlay)
combat=false
expectedDelay=20.05
SlashCmdList.MACROCOOLDOWN("bind")
assert(MacroCooldownDB.itemID==42)
handler(nil,"PLAYER_REGEN_ENABLED")
assert(overlay.visible and overlay.cd.length==120)
combat=true
now=120
expiry()
assert(overlay.visible and rawget(overlay.cd,"length")==nil)
item=nil
expectedDelay=90.05
handler(nil,"PLAYER_EQUIPMENT_CHANGED")
assert(overlay.cd.length==120)
SlashCmdList.MACROCOOLDOWN("bind")
assert(MacroCooldownDB.itemID==42)
macro="other"
handler(nil,"ACTIONBAR_PAGE_CHANGED")
assert(not overlay.visible)
SlashCmdList.MACROCOOLDOWN("13")
assert(MacroCooldownDB.slot==13)
combat=false
local gear={[14]=73}
function GetInventoryItemID(_,slot) return gear[slot] end
SlashCmdList.MACROCOOLDOWN("ui")
assert(#buttons==5 and not buttons[1].enabled and buttons[2].enabled)
buttons[2]:OnClick()
assert(MacroCooldownDB.slot==14 and MacroCooldownDB.itemID==73)
gear[13]=88
handler(nil,"PLAYER_EQUIPMENT_CHANGED")
assert(buttons[1].enabled)
combat=true
handler(nil,"PLAYER_REGEN_DISABLED")
for _,b in ipairs(buttons) do assert(not b.enabled) b:OnClick() end
assert(MacroCooldownDB.slot==14 and MacroCooldownDB.itemID==73 and MacroCooldownDB.enabled)
combat=false
handler(nil,"PLAYER_REGEN_ENABLED")
buttons[1]:OnClick()
assert(MacroCooldownDB.slot==13 and MacroCooldownDB.itemID==88)
buttons[3]:OnClick()
assert(not MacroCooldownDB.itemID and not buttons[3].enabled)
buttons[4]:OnClick()
assert(not MacroCooldownDB.enabled)
-- Two independent groups on separate action slots share one expiry timer.
local firstFrame=overlay
ActionButton2={action=2, icon={}, GetFrameLevel=methods.GetFrameLevel}
function GetActionInfo(slot) return "macro",slot end
local manual="second"
function GetMacroInfo(id)
    if id==1 then return "A",11,"first" end
    return "B",22,manual
end
local groups=MacroCooldownDB.groups
groups[1]={macro="A",texture=11,macroIcon=11,body="first",sources={{kind="spell",id=7744}},policy="ANY"}
groups[2]={macro="B",texture=22,macroIcon=22,body="second",sources={{kind="item",id=7}},policy="MIN"}
C_Item={GetItemCount=function() return 1 end, GetItemCooldown=function() return 110,20,true end}
methods.SetTexture=function(self,id) self.texture=id end
expectedDelay=10.05
SlashCmdList.MACROCOOLDOWN("on")
assert(firstFrame.visible and firstFrame.texture==11 and firstFrame.cd.length==120)
assert(overlay~=firstFrame and overlay.visible and overlay.texture==22 and overlay.cd.length==20)
manual="changed externally"
expectedDelay=90.05
handler(nil,"UPDATE_MACROS")
assert(not overlay.visible and firstFrame.visible)
print("PASS cooldown and mocked UI tests")
assert(loadfile("tests/groups.lua"))(ns)
