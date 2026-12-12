local ns = ...
local now, combat, cursor = 100, false, nil
local spells = {
    [1]={isEnabled=true,startTime=90,duration=60},
    [2]={isEnabled=true,startTime=90,duration=100},
}
function GetTime() return now end
function InCombatLockdown() return combat end
function GetCursorInfo() if cursor then return cursor[1],cursor[2],cursor[3],cursor[4] end end
function ClearCursor() cursor=nil end
C_Spell={
    GetSpellCooldown=function(id) return spells[id] end,
    GetSpellTexture=function(id) return 100+id end,
    GetSpellName=function(id) return "Spell"..id end,
}
local count, seconds=1,20
C_Item={
    GetItemCount=function() return count end,
    GetItemCooldown=function() return 90,seconds,true end,
    GetItemNameByID=function() return "Stone" end,
    GetItemIconByID=function() return 333 end,
}
local sources={{kind="spell",id=1},{kind="item",id=7},{kind="spell",id=2}}
local draft={macro="Test",policy="ANY",icon=2,sources=sources}
local function check(policy,expected,display)
    draft.policy=policy
    local delay,_,length=ns.evaluate(draft,"SPELL_UPDATE_COOLDOWN")
    assert(delay==expected and length==display,policy..": "..tostring(delay).." / "..tostring(length))
end
check("ANY",10,60)
check("ALL",10,60)
check("MIN",10,20)
check("MAX",10,100)
check("PRIORITY",50,60)
seconds=0
check("ANY",0)
check("ALL",50,60)
check("MIN",50,60)
check("MAX",50,100)
spells[1].duration=0
check("PRIORITY",0)
check("ALL",90,100)
spells[2].duration=0
check("ALL",0)
spells[1].duration=60
spells[2].duration=100
spells[2].isOnGCD=true
count=0
check("ANY",0)
check("MAX",50,60)
spells[2].isOnGCD=false
check("ANY",50,60)
count="secret"
check("MAX",nil)
count,seconds=1,20
cursor={"spell",900,"spell",2}
assert(ns.cursorSource().id==2)
cursor={"item",7}
assert(ns.cursorSource().id==7)
cursor={"macro",1}
assert(not ns.cursorSource())
cursor=nil

Constants={MacroConsts={MAX_ACCOUNT_MACROS=120}}
local records={[1]={name="User",icon=1,body="/cast Custom"}}
local n=0
function GetNumMacros() return 1,n end
function GetMacroInfo(i)
    local m=records[i]
    if m then return m.name,m.icon,m.body end
end
function CreateMacro(name,texture,body,personal)
    assert(personal and not combat)
    n=n+1
    records[120+n]={name=name,icon=texture,body=body}
    return 120+n
end
function EditMacro(i,name,texture,body)
    assert(not combat and i>120)
    records[i]={name=name,icon=texture,body=body}
end
function PickupMacro(id) cursor={"macro",id} end
local groups={}
draft.policy="ANY"
local first=assert(ns.saveGroup(groups,draft))
assert(records[121].body=="/cast Spell1\n/use item:7\n/cast Spell2")
assert(records[121].icon==333 and first.owned)
assert(ns.pickup(first) and cursor[2]==121)
ClearCursor()
assert(not ns.saveGroup(groups,draft))
draft.icon=1
assert(ns.saveGroup(groups,draft,first))
assert(records[121].icon==101)
records[121].body="/cast Edited"
assert(not ns.saveGroup(groups,draft,first))
assert(not ns.pickup(first))
draft.macro="User"
assert(not ns.saveGroup(groups,draft))
local linked=assert(ns.saveGroup(groups,draft,nil,true))
assert(not linked.owned and not ns.saveGroup(groups,draft,linked,false))
assert(records[1].body=="/cast Custom")
draft.macro="WOTF_PVP"
assert(not ns.saveGroup(groups,draft))
draft.macro="New"
combat=true
assert(not ns.saveGroup(groups,draft) and not ns.pickup(linked))
combat=false

-- Exercise the real editor handlers with a minimal frame mock.
local controls, input, frame = {}
local noop=function() end
local methods=setmetatable({
    GetName=function(self) return self.name end,
    SetEnabled=function(self,b) self.enabled=b end,
    SetText=function(self,t) self.text=t end,
    GetText=function(self) return self.text end,
    SetScript=function(self,key,callback) self[key]=callback end,
    CreateTexture=function(self) return self end,
    CreateFontString=function(self)
        self.caption=CreateFrame("Font")
        return self.caption
    end,
    Hide=function(self) self.hidden=true end,
    Show=function(self) self.hidden=false end,
},{__index=function() return noop end})
function CreateFrame(kind,name)
    local f=setmetatable({name=name,enabled=true},{__index=methods})
    if kind=="Button" then controls[#controls+1]=f end
    if kind=="EditBox" then input=f end
    if kind=="Frame" then frame=f end
    return f
end
UISpecialFrames={}
local function button(text)
    for _,b in ipairs(controls) do
        if b.text==text or (rawget(b,"caption") and b.caption.text==text) then return b end
    end
    error("Missing button "..text)
end
local changed=0
local saved={}
ns.openEditor(saved,function() changed=changed+1 end)
input:SetText("Demo")
cursor={"spell",111,"spell",1}
button("+ 항목 추가"):OnReceiveDrag()
cursor={"item",7}
button("+ 항목 추가"):OnReceiveDrag()
button("ANY"):OnClick()
button("매크로 생성 및 저장"):OnClick()
assert(#saved==1 and saved[1].policy=="ALL" and changed==1)
assert(records[122].body=="/cast Spell1\n/use item:7")
button("매크로 집기 → 단축바에 놓기"):OnClick()
assert(frame.hidden and cursor[2]==122)
ClearCursor()
ns.openEditor(saved,noop)
button("그룹 삭제"):OnClick()
assert(#saved==1)
button("그룹 삭제"):OnClick()
assert(#saved==0 and records[122].name=="Demo")
print("PASS policies, macro ownership, cursor, editor")
