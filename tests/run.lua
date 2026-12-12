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
    SetScript=function(_,_,fn) handler=fn end,
    CreateTexture=function(self) return self end,
    GetFrameLevel=function() return 1 end,
    Show=function(self) self.visible=true end,
    Hide=function(self) self.visible=false end,
    Clear=function(self) self.length=nil end,
    SetCooldown=function(self,_,d) self.length=d end,
}, {__index=function() return noop end})
function CreateFrame(kind,_,parent)
    assert(not combat)
    local frame=setmetatable({visible=false,length=false},{__index=methods})
    if parent and kind=="Frame" then overlay=frame end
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
MacroCooldownDB={slot=14,enabled=false}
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
print("PASS cooldown and mocked UI tests")
