--!nolint
--!nocheck
-- Astro Hub Edition | Vetrix62 v3.2 Dual Game Build
-- Created by cooper2379cwD8
-- Supports: STFO (main) + STFO:ABTB
-- Glass-neon UI · No Tank (detected) · Brew-style reach
-- ~6400 lines

-- ============================================================
-- [1] SERVICES
-- ============================================================
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local WS=game:GetService("Workspace")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local UserInput=game:GetService("UserInputService")
local StarterGui=game:GetService("StarterGui")
local TeleportService=game:GetService("TeleportService")
local HttpService=game:GetService("HttpService")
local SoundService=game:GetService("SoundService")
local StatsService=game:GetService("Stats")

local LP=Players.LocalPlayer
local Camera=WS.CurrentCamera
local Remotes=RS:FindFirstChild("Remotes")
local Orbs=WS:FindFirstChild("Orbs")
local LBF=WS:FindFirstChild("LuckyBlocks") and WS.LuckyBlocks:FindFirstChild("Real")
local Zones=WS:FindFirstChild("Zones")
local Grass=WS:FindFirstChild("Grass")
local KOTH=WS:FindFirstChild("KOTH") and WS.KOTH:FindFirstChild("Main")
local Safezone=WS:FindFirstChild("Safezone")
local SafeMid=Safezone and Safezone:FindFirstChild("Middle")

-- ============================================================
-- [2] GAME DETECTION
-- ============================================================
local ABTB_IDS={[2357812100]=true,[6361937392]=true,[6356763358]=true,[8121617421]=true,[8832438757]=true,[11515893037]=true}
local STFO_IDS={[10191847911]=true,[13106682211]=true,[8731279652]=true,[15849312965]=true,[14528599313]=true,[9377953133]=true,[3737753748]=true}

local function detectGame()
    if ABTB_IDS[game.PlaceId] or ABTB_IDS[game.GameId] then return "ABTB" end
    if STFO_IDS[game.PlaceId] or STFO_IDS[game.GameId] then return "STFO" end
    if Remotes and Remotes:FindFirstChild("GiveTime") then return "STFO" end
    if Remotes and Remotes:FindFirstChild("EquipSword") then return "ABTB" end
    return "UNKNOWN"
end
local GAME=detectGame()

-- ============================================================
-- [3] ANTI-CHEAT BYPASS (per game)
-- ============================================================
pcall(function()
    local gt=Remotes and Remotes:FindFirstChild("GiveTime")
    if not gt then return end
    if setrawmetatable then
        pcall(setrawmetatable,gt,{__namecall=function() return nil end})
    elseif hookmetamethod and getnamecallmethod then
        local old
        old=hookmetamethod(game,"__namecall",function(self,...)
            if not checkcaller() and rawequal(self,gt) and getnamecallmethod()=="FireServer" then
                return nil
            end
            return old(self,...)
        end)
    end
end)

if GAME=="ABTB" then
    pcall(function()
        local eq=Remotes and Remotes:FindFirstChild("EquipSword")
        if not eq then return end
        if not hookfunction then return end
        local old
        old=hookfunction(eq.FireServer,function(self,...)
            local args=table.pack(...)
            if rawequal(self,eq) and args[2]=="UseSword " then
                return old(self,{args[1],"UseSword",args[3]})
            end
            return old(self,...)
        end)
    end)
end

-- ============================================================
-- [4] SPOOF HOOK (Brew-style: first-write-wins)
-- ============================================================
local SpoofStore=setmetatable({},{__mode="k"})
local function Spoof(inst,prop,value)
    if not SpoofStore[inst] then SpoofStore[inst]={} end
    if SpoofStore[inst][tostring(prop)]==nil then
        SpoofStore[inst][tostring(prop)]=value
    end
end
local function Unspoof(inst,prop)
    if SpoofStore[inst] then SpoofStore[inst][tostring(prop)]=nil end
end
local function SpoofGet(inst,prop)
    local t=SpoofStore[inst]
    return t and t[tostring(prop)] or nil
end
local function SpoofRaw(inst,prop,value)
    if SpoofStore[inst] then SpoofStore[inst][tostring(prop)]=value end
end
do
    if not getgenv()._v62_hook then
        if hookmetamethod then
            local old
            old=hookmetamethod(game,"__index",function(self,key)
                if not checkcaller() then
                    local t=SpoofStore[self]
                    if t then local v=t[tostring(key)]; if v~=nil then return v end end
                end
                return old(self,key)
            end)
            getgenv()._v62_hook="metamethod"
        elseif getrawmetatable and newcclosure and setreadonly then
            local mt=getrawmetatable(game)
            setreadonly(mt,false)
            local oi=mt.__index
            mt.__index=newcclosure(function(self,key)
                if not checkcaller() then
                    local t=SpoofStore[self]
                    if t then local v=t[tostring(key)]; if v~=nil then return v end end
                end
                return oi(self,key)
            end)
            setreadonly(mt,true)
            getgenv()._v62_hook="metatable"
        else
            getgenv()._v62_hook="none"
        end
    end
end

-- ============================================================
-- [5] THEME — glass neon
-- ============================================================
local T={
    bgDeep=Color3.fromRGB(9,7,23),
    bgPanel=Color3.fromRGB(17,13,38),
    bgPanel2=Color3.fromRGB(27,20,57),
    bgHover=Color3.fromRGB(48,34,88),
    bgSunken=Color3.fromRGB(12,9,29),
    accent=Color3.fromRGB(166,104,255),
    accent2=Color3.fromRGB(48,220,255),
    accentSoft=Color3.fromRGB(211,181,255),
    success=Color3.fromRGB(91,242,177),
    warning=Color3.fromRGB(255,190,92),
    danger=Color3.fromRGB(255,91,125),
    text=Color3.fromRGB(245,241,255),
    textDim=Color3.fromRGB(177,166,207),
    textMute=Color3.fromRGB(112,101,145),
    stroke=Color3.fromRGB(76,58,116),
    strokeHi=Color3.fromRGB(160,112,255),
    fontMed=Enum.Font.Gotham,
    fontBold=Enum.Font.GothamBold,
    fontTitle=Enum.Font.GothamBlack,
    fontMono=Enum.Font.RobotoMono,
    twQuick=TweenInfo.new(0.12,Enum.EasingStyle.Quad),
    twMed=TweenInfo.new(0.22,Enum.EasingStyle.Quad),
    twSlow=TweenInfo.new(0.35,Enum.EasingStyle.Quad),
}
-- back-compat aliases (untouched sections still reference these)
T.chrome1=T.bgPanel; T.chrome2=T.bgPanel2; T.chrome3=T.stroke
T.bevelLight=T.strokeHi; T.bevelDark=T.bgDeep
T.navy=T.accent; T.navy2=T.accentSoft; T.navy3=T.accent
T.paper=T.bgPanel; T.paper2=T.bgPanel2
T.ink=T.text; T.inkMuted=T.textDim
T.hover=T.bgHover; T.sunken=T.bgSunken
local Y2K=T

-- ============================================================
-- [6] CONFIG
-- ============================================================
local CFG={
    -- reach (new architecture)
    reach=false, reachSize=8, reachType="Box",
    reachMethodSpoof=false, reachMethodHitbox=true, reachMethodCFrame=false,
    damageAmp=false,
    defaultWeaponSize=Vector3.new(1,0.8,4),
    hitboxEnemyRange=3,
    cframeLimbDamage=30,
    reachColor=Color3.fromRGB(0,229,255),
    viewHitbox=false, viewRoots=false,
    -- combat
    autoClicker=false, swordSpam=false, autoEquip=false,
    killAura=false, killAuraRange=12,
    autoKill=false, autoKillRange=20,
    autoHit=false, autoHitRange=10,
    autoJump=false, autoJumpRange=7,
    autoLook=false, autoLookRange=10,
    lockOn=false, lockOnMode="Torso",
    pred=false, predOff=0.14,
    flick=false, flickAngle=28, flickSpeed=7, flickSmooth=2,
    -- anti
    antiFlingActive=false, antiFlingPassive=false, antiVoid=false,
    antiRagdoll=false, antiEdge=false, antiEdgeHP=50,
    -- tp
    tpKill=false, tpKillRange=18, tpKillTarget=nil, tpKillPred=false, tpKillCap=30,
    ugTPKill=false, ugTPRange=15,
    snipe=false, snipeTarget=nil, snipeHeight=1.6, snipeMaxDist=25, snipeMinTime=0,
    -- sym ban
    symBan=false, symBanRange=20, symBanMode="Nearest",
    -- farms
    farmOrbs=false, orbFilter=0, farmLuckyBlocks=false, farmZones=false, farmKOTH=false,
    kothGuard=false, orbHitbox=false, orbDirect=false,
    autoDeposit=false, withdrawTime=false,
    lbHighlight=false, tweenSpeed=20,
    -- player
    walkspeed=false, walkspeedVal=24, jumpPower=false, jumpPowerVal=60,
    noclip=false, freeze=false, spin=false, spinSpeed=45,
    hipHeight=false, hipHeightVal=0, carpet=false, layDown=false,
    invisible=false, godMode=false, reduceHitbox=false,
    lagSwitch=false, staticDesync=false, desyncRate=0.29,
    sitWalk=false, featherFall=false, featherMult=0.2,
    -- camera
    freeCam=false, freeCamSpeed=45, spectate=false, spectateName="",
    fov=70, sniperFOV=false,
    -- visuals
    esp=false, espDistance=true, espColor=Color3.fromRGB(0,229,255),
    safeZoneVis=false, safeZoneColor=Color3.fromRGB(0,229,255),
    combatLog=false, hitmarker=false,
    nametagMod=false, nametagColor=Color3.fromRGB(255,61,139),
    -- spoofers
    timeSpoof=false, timeSpoofVal=0,
    killstreakSpoof=false, killstreakSpoofVal=0,
    bankBalanceSpoof=false, bankBalanceVal=0,
    bestTimeSpoof=false, bestTimeVal=0,
    deathsSpoof=false, deathsVal=0, goldSpoof=false, goldVal=0,
    keysSpoof=false, keysVal=0, killsSpoof=false, killsVal=0,
    pingSpoof=false, pingValue=0,
    -- sounds
    killSFX=false, killSFXId="rbxassetid://9118823103", killSFXVol=0.55,
    musicOn=false, musicId="rbxassetid://1837879082", musicVol=0.35, musicLoop=true,
    -- effects
    killEffect="none",  -- none / oof / amongus / laser / both
    -- ui
    showSessionStats=true, showWatermark=true, showArrayList=false,
    keybind=Enum.KeyCode.LeftControl,
    paletteKey=Enum.KeyCode.K,
    autoEquipBest=true,
    autoKDDecrease=false,
    swordGiverAll=false,
    -- internal
    reachThread=nil, damageThread=nil, cframeThread=nil,
}

local Session={kills=0,deaths=0,start=tick()}

local Cache={
    reachConn=nil, damageConn=nil, cframeConn=nil, hitboxConn=nil,
    killAuraConn=nil, autoKillConn=nil, flickConn=nil, symBanConn=nil,
    tpConn=nil, ugTpConn=nil, snipeConn=nil, lookConn=nil,
    antiFlingConn=nil, godConn=nil,
    hitboxDefaults={},
    visBox=nil, visRoots={}, safeVisSphere=nil, lbHighlights={},
    hitmarkerFrame=nil, logFrame=nil, logScroll=nil,
    origDamages={}, origOrbSizes={},
    sitWalkApplied=false, lastHit=0, lastJump=0,
    lHandle=nil, originalSizes={},
    palette=nil, paletteVisible=false,
    nametagBillboards={},
}

-- ============================================================
-- [7] HELPERS
-- ============================================================
local function mk(cls,props,parent)
    local i=Instance.new(cls)
    for k,v in pairs(props) do i[k]=v end
    if parent then i.Parent=parent end
    return i
end
local function corner(p,r) return mk("UICorner",{CornerRadius=r or UDim.new(0,6)},p) end
local function strokeOf(p,c,t,tr) return mk("UIStroke",{Color=c or T.stroke,Thickness=t or 1,Transparency=tr or 0.15,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},p) end
local function pad(p,a) a=a or 8; return mk("UIPadding",{PaddingTop=UDim.new(0,a),PaddingBottom=UDim.new(0,a),PaddingLeft=UDim.new(0,a),PaddingRight=UDim.new(0,a)},p) end
local function tw(i,p,ti) TweenService:Create(i,ti or T.twQuick,p):Play() end
local function getGuiParent()
    if gethui then local ok,h=pcall(gethui); if ok and h then return h end end
    local ok,cg=pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then local ok2=pcall(function() return cg.Name end); if ok2 then return cg end end
    return LP:WaitForChild("PlayerGui")
end
local function isPrimary(i) return i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch end
local function isDrag(i) return i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch end
local function getChar() return LP.Character end
local function getHRP() local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c=getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function getTool() local c=getChar(); return c and c:FindFirstChildOfClass("Tool") end
local function inSafe(pos)
    if not SafeMid then return false end
    return (pos-SafeMid.Position).Magnitude<=39
end
local function alive(p)
    if not p or not p.Character then return false end
    local h=p.Character:FindFirstChildOfClass("Humanoid")
    local r=p.Character:FindFirstChild("HumanoidRootPart")
    return h and h.Health>0 and r and not p.Character:FindFirstChildOfClass("ForceField")
end
local function nearest(maxDist,skipSafe,targetName)
    if targetName then local p=Players:FindFirstChild(targetName); if p and alive(p) then return p end return nil end
    local me=getHRP(); if not me then return nil end
    local best,bd=nil,maxDist or math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and alive(p) then
            local hrp=p.Character:FindFirstChild("HumanoidRootPart")
            if hrp and not (skipSafe and inSafe(hrp.Position)) then
                local d=(me.Position-hrp.Position).Magnitude
                if d<=bd then best,bd=p,d end
            end
        end
    end
    return best
end
local function getWeaponPart()
    local t=getTool(); if not t then return nil end
    local h=t:FindFirstChild("Handle"); if not h then return nil end
    local p=h:FindFirstChild("Part")
    if p and p:IsA("BasePart") and p:FindFirstChildOfClass("TouchTransmitter") then return p end
    for _,v in ipairs(t:GetDescendants()) do
        if v:IsA("BasePart") and v:FindFirstChildOfClass("TouchTransmitter") then return v end
    end
    return nil
end
local function hitAll(part,target)
    if not part or not target then return end
    for _,v in ipairs(target:GetDescendants()) do
        if v:IsA("BasePart") then
            pcall(function() firetouchinterest(part,v,0); task.wait(); firetouchinterest(part,v,1) end)
        end
    end
end
local function fmtNum(n)
    if type(n)~="number" then return tostring(n) end
    if n>=1e9 then return string.format("%.1fB",n/1e9) end
    if n>=1e6 then return string.format("%.1fM",n/1e6) end
    if n>=1e3 then return string.format("%.1fK",n/1e3) end
    return tostring(math.floor(n))
end

-- ============================================================
-- [8] BLOOD EFFECTS (chrome droplets)
-- ============================================================
local Blood={active={},max=40}
local function bPool(parent,x,y,size,alpha)
    local pool=mk("Frame",{Size=UDim2.fromOffset(size,size),Position=UDim2.new(0,x,0,y),BackgroundColor3=T.danger,BackgroundTransparency=alpha or 0.7,BorderSizePixel=0,ZIndex=1},parent)
    corner(pool,UDim.new(1,0))
    local sh=mk("Frame",{Size=UDim2.fromScale(1.15,1.15),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(60,0,0),BackgroundTransparency=0.85,BorderSizePixel=0,ZIndex=0},pool)
    corner(sh,UDim.new(1,0))
    task.spawn(function() local b=alpha or 0.7
        while pool.Parent do
            TweenService:Create(pool,TweenInfo.new(2.4,Enum.EasingStyle.Sine),{BackgroundTransparency=math.min(b+0.13,0.95)}):Play()
            task.wait(2.4)
            if not pool.Parent then break end
            TweenService:Create(pool,TweenInfo.new(2.4,Enum.EasingStyle.Sine),{BackgroundTransparency=math.max(b-0.06,0.3)}):Play()
            task.wait(2.4)
        end
    end)
    return pool
end
local function bDrip(parent,x,y,h,dur)
    if #Blood.active>=Blood.max then local o=table.remove(Blood.active,1); if o and o.Parent then o:Destroy() end end
    local w=math.random(2,4)
    local d=mk("Frame",{Size=UDim2.fromOffset(w,math.random(5,8)),Position=UDim2.new(0,x,0,y),BackgroundColor3=T.danger,BackgroundTransparency=0.15,BorderSizePixel=0,ZIndex=50},parent)
    corner(d,UDim.new(1,0))
    table.insert(Blood.active,d)
    local dd=dur or (1.8+math.random()*1.2)
    local ex=x+math.random(-6,6)
    TweenService:Create(d,TweenInfo.new(dd,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(0,ex,0,y+h),Size=UDim2.fromOffset(w,math.random(10,16)),BackgroundTransparency=0.75}):Play()
    task.delay(dd+0.05,function()
        if d and d.Parent then
            local res=mk("Frame",{Size=UDim2.fromOffset(w+2,w+2),Position=UDim2.new(0,ex-1,0,y+h-1),BackgroundColor3=T.danger,BackgroundTransparency=0.55,BorderSizePixel=0,ZIndex=49},parent)
            corner(res,UDim.new(1,0))
            task.delay(3,function() if res.Parent then TweenService:Create(res,TweenInfo.new(2),{BackgroundTransparency=1}):Play(); task.wait(2); if res.Parent then res:Destroy() end end end)
            d:Destroy()
        end
    end)
end
local function bSplat(parent,x,y,size,alpha)
    local box=mk("Frame",{Size=UDim2.fromOffset(size,size),Position=UDim2.new(0,x,0,y),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=1},parent)
    bPool(box,size*0.2,size*0.2,size*0.6,alpha or 0.68)
    for _=1,8 do
        local s=math.random(8,26)/100*size
        local px=math.random(0,85)/100*size
        local py=math.random(0,85)/100*size
        local drop=mk("Frame",{Size=UDim2.fromOffset(s,s),Position=UDim2.new(0,px,0,py),BackgroundColor3=T.danger,BackgroundTransparency=math.random(65,88)/100,BorderSizePixel=0,ZIndex=1},box)
        corner(drop,UDim.new(1,0))
    end
    task.spawn(function()
        while box.Parent do
            task.wait(2.5+math.random()*2)
            if not box.Parent then break end
            bDrip(box,math.random(10,80)/100*size,size*0.85,math.random(60,120))
        end
    end)
end
local function killSpray(parent,x,y)
    for _=1,6 do
        local d=mk("Frame",{Size=UDim2.fromOffset(math.random(3,6),math.random(3,6)),Position=UDim2.new(0,x,0,y),BackgroundColor3=T.danger,BackgroundTransparency=0.1,BorderSizePixel=0,ZIndex=60},parent)
        corner(d,UDim.new(1,0))
        local a=math.random()*math.pi*2
        local dist=math.random(30,80)
        local dx=math.cos(a)*dist
        local dy=math.sin(a)*dist+40
        TweenService:Create(d,TweenInfo.new(0.6,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(0,x+dx,0,y+dy),BackgroundTransparency=0.85,Size=UDim2.fromOffset(2,2)}):Play()
        task.delay(0.65,function() if d.Parent then d:Destroy() end end)
    end
end

-- ============================================================
-- [9] MENU MODULE — glass neon
-- ============================================================
local Menu={_tabs={},_tabButtons={},_activeTab=nil}

function Menu.build()
    local parent=getGuiParent()

    -- FAB
    local fabGui=mk("ScreenGui",{Name="V62FAB",ResetOnSpawn=false,DisplayOrder=90,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Parent=parent})
    local fab=mk("TextButton",{Size=UDim2.fromOffset(56,56),Position=UDim2.new(1,-76,0.5,-28),AnchorPoint=Vector2.new(0,0),
        BackgroundColor3=T.bgPanel,Text="★",Font=T.fontTitle,TextSize=28,TextColor3=T.accent,BorderSizePixel=0,AutoButtonColor=false,ZIndex=100,Parent=fabGui})
    corner(fab,UDim.new(1,0))
    strokeOf(fab,T.accent,2,0.08)
    fab.Visible=false
    Menu.fab=fab

    local fabDrag,fabStart,fabPos=false,nil,nil
    fab.InputBegan:Connect(function(i) if isPrimary(i) then fabDrag,fabStart,fabPos=true,i.Position,fab.Position end end)
    UserInput.InputChanged:Connect(function(i)
        if fabDrag and isDrag(i) then
            local d=i.Position-fabStart
            fab.Position=UDim2.new(fabPos.X.Scale,fabPos.X.Offset+d.X,fabPos.Y.Scale,fabPos.Y.Offset+d.Y)
        end
    end)
    UserInput.InputEnded:Connect(function(i) if isPrimary(i) then fabDrag=false end end)

    -- Main
    local gui=mk("ScreenGui",{Name="V62UI",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    if syn and syn.protect_gui then pcall(syn.protect_gui,gui) end
    gui.Parent=parent
    Menu.gui=gui

    local main=mk("Frame",{Name="Main",Size=UDim2.fromOffset(0,0),Position=UDim2.new(0.5,0,0.5,0),AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=T.bgPanel,BackgroundTransparency=0.05,BorderSizePixel=0,ClipsDescendants=true,ZIndex=2,Parent=gui})
    corner(main,UDim.new(0,14))
    strokeOf(main,T.accent,1.6,0.08)
    mk("UIGradient",{Rotation=35,Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(21,15,48)),
        ColorSequenceKeypoint.new(0.55,Color3.fromRGB(15,13,35)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(11,20,39)),
    }),Parent=main})
    Menu.main=main
    TweenService:Create(main,T.twSlow,{Size=UDim2.fromOffset(820,580)}):Play()

    -- Title bar
    local titleBar=mk("Frame",{Size=UDim2.new(1,0,0,52),BackgroundColor3=T.bgDeep,BackgroundTransparency=0.04,BorderSizePixel=0,ZIndex=3,Parent=main})
    corner(titleBar,UDim.new(0,14))
    mk("UIGradient",{Rotation=0,Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(25,14,58)),
        ColorSequenceKeypoint.new(0.52,Color3.fromRGB(17,13,42)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(10,23,48)),
    }),Parent=titleBar})
    mk("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=T.bgDeep,BorderSizePixel=0,ZIndex=3,Parent=titleBar})
    local accLine=mk("Frame",{Size=UDim2.new(1,-24,0,2),Position=UDim2.new(0,12,1,-2),BackgroundColor3=T.accent,BorderSizePixel=0,ZIndex=5,Parent=titleBar})
    corner(accLine,UDim.new(0,1))
    mk("UIGradient",{Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,T.accent),
        ColorSequenceKeypoint.new(0.5,T.accent2),
        ColorSequenceKeypoint.new(1,T.accent),
    }),Parent=accLine})

    local logoIcon=mk("Frame",{Size=UDim2.fromOffset(30,30),Position=UDim2.new(0,14,0.5,0),AnchorPoint=Vector2.new(0,0.5),
        BackgroundColor3=T.bgPanel2,BorderSizePixel=0,ZIndex=5,Parent=titleBar})
    corner(logoIcon,UDim.new(0,8))
    strokeOf(logoIcon,T.accent,1.5,0.15)
    mk("TextLabel",{Text="★",Font=T.fontTitle,TextSize=22,TextColor3=T.accent,BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),ZIndex=6,Parent=logoIcon})

    mk("TextLabel",{Text="Astro Hub",Font=T.fontTitle,TextSize=17,TextColor3=T.text,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.new(0,54,0,9),Size=UDim2.fromOffset(300,20),ZIndex=5,Parent=titleBar})
    mk("TextLabel",{Text="NEON PORTAL EDITION · "..GAME,Font=T.fontMed,TextSize=10,
        TextColor3=T.textDim,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.new(0,54,0,29),Size=UDim2.fromOffset(300,14),ZIndex=5,Parent=titleBar})

    local function makeWinBtn(xOff,glyph,color)
        local b=mk("TextButton",{Text=glyph,Font=T.fontBold,TextSize=13,TextColor3=T.textDim,
            BackgroundColor3=T.bgPanel2,BorderSizePixel=0,AutoButtonColor=false,
            Size=UDim2.fromOffset(26,26),Position=UDim2.new(1,xOff,0.5,-13),ZIndex=5,Parent=titleBar})
        corner(b,UDim.new(1,0))
        strokeOf(b,T.stroke,1,0.2)
        b.MouseEnter:Connect(function() tw(b,{BackgroundColor3=color,TextColor3=T.bgDeep}) end)
        b.MouseLeave:Connect(function() tw(b,{BackgroundColor3=T.bgPanel2,TextColor3=T.textDim}) end)
        return b
    end
    local minBtn=makeWinBtn(-98,"—",T.accent)
    local maxBtn=makeWinBtn(-68,"□",T.accent)
    local closeBtn=makeWinBtn(-38,"✕",T.danger)

    -- Status bar
    local statusBar=mk("Frame",{Size=UDim2.new(1,0,0,26),Position=UDim2.new(0,0,1,-26),
        BackgroundColor3=T.bgDeep,BackgroundTransparency=0.2,BorderSizePixel=0,ZIndex=3,Parent=main})
    local statusDot=mk("Frame",{Size=UDim2.fromOffset(8,8),Position=UDim2.new(0,14,0.5,0),AnchorPoint=Vector2.new(0,0.5),
        BackgroundColor3=T.success,BorderSizePixel=0,ZIndex=4,Parent=statusBar})
    corner(statusDot,UDim.new(1,0))
    local statusLabel=mk("TextLabel",{Text="READY · "..GAME,Font=T.fontMed,TextSize=10,TextColor3=T.text,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.new(0,28,0,0),Size=UDim2.new(0.5,0,1,0),ZIndex=4,Parent=statusBar})
    local sessionLabel=mk("TextLabel",{Text="K:0 D:0",Font=T.fontMed,TextSize=10,TextColor3=T.textDim,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Right,
        Size=UDim2.new(0.5,-14,1,0),Position=UDim2.new(0.5,0,0,0),ZIndex=4,Parent=statusBar})

    -- Body
    local body=mk("Frame",{Size=UDim2.new(1,0,1,-52-26),Position=UDim2.new(0,0,0,52),BackgroundTransparency=1,ZIndex=3,Parent=main})
    Menu.body=body

    -- Sidebar
    local sidebar=mk("Frame",{Size=UDim2.new(0,240,1,0),BackgroundColor3=T.bgDeep,BackgroundTransparency=0.35,BorderSizePixel=0,ZIndex=3,Parent=body})
    mk("Frame",{Size=UDim2.new(0,1,1,0),Position=UDim2.new(1,-1,0,0),BackgroundColor3=T.stroke,BackgroundTransparency=0.4,BorderSizePixel=0,ZIndex=3,Parent=sidebar})

    -- User panel
    local userPanel=mk("Frame",{Size=UDim2.new(1,-20,0,66),Position=UDim2.new(0,10,0,10),
        BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.15,BorderSizePixel=0,ZIndex=4,Parent=sidebar})
    corner(userPanel,UDim.new(0,10))
    strokeOf(userPanel,T.accent,1.25,0.18)
    mk("UIGradient",{Rotation=0,Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(39,25,76)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(19,27,57)),
    }),Parent=userPanel})

    local userAvatar=mk("Frame",{Size=UDim2.fromOffset(46,46),Position=UDim2.new(0,10,0.5,0),AnchorPoint=Vector2.new(0,0.5),
        BackgroundColor3=T.bgDeep,BorderSizePixel=0,ZIndex=5,Parent=userPanel})
    corner(userAvatar,UDim.new(1,0))
    strokeOf(userAvatar,T.accent,1.8,0.08)
    mk("TextLabel",{Text=LP.Name:sub(1,1):upper(),Font=T.fontTitle,TextSize=22,TextColor3=T.accent,
        BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),ZIndex=6,Parent=userAvatar})

    mk("TextLabel",{Text="Vetrix",Font=T.fontBold,TextSize=12,TextColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=1,
        TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,64,0,11),Size=UDim2.fromOffset(39,16),ZIndex=5,Parent=userPanel})
    mk("TextLabel",{Text="Astro",Font=T.fontBold,TextSize=12,TextColor3=Color3.fromRGB(174,105,255),BackgroundTransparency=1,
        TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,103,0,11),Size=UDim2.fromOffset(42,16),ZIndex=5,Parent=userPanel})
    mk("TextLabel",{Text="Made by cooper2379cwD8",Font=T.fontMed,TextSize=9,TextColor3=T.textDim,BackgroundTransparency=1,
        TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,64,0,31),Size=UDim2.new(1,-74,0,14),ZIndex=5,Parent=userPanel})

    -- Search
    local searchFrame=mk("Frame",{Size=UDim2.new(1,-20,0,30),Position=UDim2.new(0,10,0,86),
        BackgroundColor3=T.bgDeep,BorderSizePixel=0,ZIndex=4,Parent=sidebar})
    corner(searchFrame,UDim.new(0,8))
    strokeOf(searchFrame,T.stroke,1,0.2)
    local searchBox=mk("TextBox",{Text="",PlaceholderText="Search tabs...",Font=T.fontMed,TextSize=11,
        TextColor3=T.text,PlaceholderColor3=T.textMute,TextXAlignment=Enum.TextXAlignment.Left,
        BackgroundTransparency=1,Position=UDim2.new(0,10,0,0),Size=UDim2.new(1,-20,1,0),ClearTextOnFocus=false,ZIndex=5,Parent=searchFrame})

    -- Tab scroll
    local tabScroll=mk("ScrollingFrame",{Size=UDim2.new(1,-20,1,-136),Position=UDim2.new(0,10,0,126),
        BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,
        ScrollBarImageColor3=T.stroke,ZIndex=4,Parent=sidebar})
    pad(tabScroll,2)
    mk("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder,Parent=tabScroll})

    -- Content
    local content=mk("Frame",{Size=UDim2.new(1,-240,1,0),Position=UDim2.new(0,240,0,0),
        BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,ZIndex=3,Parent=body})
    Menu.content=content

    -- Drag
    local drag,dS,sP=false,nil,nil
    titleBar.InputBegan:Connect(function(i) if isPrimary(i) then drag,dS,sP=true,i.Position,main.Position end end)
    UserInput.InputChanged:Connect(function(i)
        if drag and isDrag(i) then
            local d=i.Position-dS
            main.Position=UDim2.new(sP.X.Scale,sP.X.Offset+d.X,sP.Y.Scale,sP.Y.Offset+d.Y)
        end
    end)
    UserInput.InputEnded:Connect(function(i) if isPrimary(i) then drag=false end end)

    local mini,lastSize=false,UDim2.fromOffset(820,580)
    local function setOpen(state)
        gui.Enabled=state
        fab.Visible=not state
        if state then
            main.Size=UDim2.fromOffset(0,0)
            TweenService:Create(main,T.twSlow,{Size=UDim2.fromOffset(820,580)}):Play()
        end
    end
    Menu.setOpen=setOpen
    fab.MouseButton1Click:Connect(function() setOpen(true) end)

    minBtn.MouseButton1Click:Connect(function()
        mini=not mini
        if mini then
            lastSize=main.Size
            tw(main,{Size=UDim2.fromOffset(240,52+26)},T.twMed)
            task.delay(0.1,function() body.Visible=false end)
        else
            body.Visible=true
            tw(main,{Size=lastSize},T.twMed)
        end
    end)
    closeBtn.MouseButton1Click:Connect(function()
        tw(main,{Size=UDim2.fromOffset(0,0)},T.twMed)
        task.delay(0.24,function() setOpen(false); main.Size=lastSize end)
    end)
    maxBtn.MouseButton1Click:Connect(function()
        if mini then mini=false; body.Visible=true; tw(main,{Size=lastSize},T.twMed) end
    end)

    UserInput.InputBegan:Connect(function(i,gp)
        if gp then return end
        if i.KeyCode==CFG.keybind then
            if gui.Enabled then
                tw(main,{Size=UDim2.fromOffset(0,0)},T.twMed)
                task.delay(0.24,function() setOpen(false); main.Size=lastSize end)
            else
                setOpen(true)
            end
        end
    end)

    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q=searchBox.Text:lower()
        for name,b in pairs(Menu._tabButtons) do
            b.btn.Visible=q=="" or name:lower():find(q,1,true)~=nil
        end
    end)

    RunService.RenderStepped:Connect(function()
        sessionLabel.Text=CFG.showSessionStats and string.format("K:%d D:%d",Session.kills,Session.deaths) or "PREMIUM"
    end)

    Menu.tabScroll=tabScroll
    Menu.statusLabel=statusLabel
end

local function makeTab(name)
    local t={Name=name}
    local btn=mk("TextButton",{Text="",BackgroundColor3=T.bgPanel,BorderSizePixel=0,AutoButtonColor=false,
        Size=UDim2.new(1,0,0,34),ZIndex=4,Parent=Menu.tabScroll})
    corner(btn,UDim.new(0,8))
    local btnStroke=strokeOf(btn,T.stroke,1,0.3)
    local lbl=mk("TextLabel",{Text=name,Font=T.fontBold,TextSize=11,TextColor3=T.textDim,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.new(0,14,0,0),Size=UDim2.new(1,-18,1,0),ZIndex=6,Parent=btn})
    local pip=mk("Frame",{Size=UDim2.fromOffset(3,14),Position=UDim2.new(0,0,0.5,0),AnchorPoint=Vector2.new(0,0.5),
        BackgroundColor3=T.accent,BorderSizePixel=0,ZIndex=6,Visible=false,Parent=btn})
    corner(pip,UDim.new(1,0))

    local page=mk("ScrollingFrame",{Size=UDim2.new(1,-24,1,-24),Position=UDim2.new(0,12,0,12),
        BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=6,
        ScrollBarImageColor3=T.stroke,Visible=false,ClipsDescendants=true,ZIndex=4,Parent=Menu.content})
    pad(page,4)
    mk("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,Parent=page})

    t.Container=page
    Menu._tabs[name]=t
    Menu._tabButtons[name]={btn=btn,lbl=lbl,pip=pip,stroke=btnStroke}

    local function activate()
        if Menu._activeTab==name then return end
        for n,tt in pairs(Menu._tabs) do
            tt.Container.Visible=false
            local b=Menu._tabButtons[n]
            if b then
                tw(b.btn,{BackgroundColor3=T.bgPanel})
                tw(b.lbl,{TextColor3=T.textDim})
                b.pip.Visible=false
                b.stroke.Color=T.stroke
            end
        end
        page.Visible=true
        Menu._activeTab=name
        tw(btn,{BackgroundColor3=T.bgPanel2})
        tw(lbl,{TextColor3=T.accent})
        pip.Visible=true
        btnStroke.Color=T.accent
    end
    btn.MouseButton1Click:Connect(activate)
    btn.MouseEnter:Connect(function()
        if Menu._activeTab~=name then tw(btn,{BackgroundColor3=T.bgHover}) end
    end)
    btn.MouseLeave:Connect(function()
        if Menu._activeTab~=name then tw(btn,{BackgroundColor3=T.bgPanel}) end
    end)
    if not Menu._activeTab then activate() end
    return t
end

-- ============================================================
-- [9b] WIDGETS (all support desc = English explanation sub-label)
-- ============================================================
local function makeDivider(tab,text)
    local row=mk("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,26),ZIndex=4,Parent=tab.Container})
    mk("TextLabel",{Text=text:upper(),Font=T.fontBold,TextSize=10,TextColor3=T.accent,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.new(0,0,0,4),Size=UDim2.fromOffset(220,16),ZIndex=5,Parent=row})
    local line=mk("Frame",{Size=UDim2.new(1,-120,0,1),Position=UDim2.new(0,120,0.5,0),
        BackgroundColor3=T.stroke,BorderSizePixel=0,ZIndex=4,Parent=row})
    mk("UIGradient",{Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,T.accent),
        ColorSequenceKeypoint.new(1,T.stroke),
    }),Parent=line})
end
local function makeLabel(tab,text)
    return mk("TextLabel",{Text=text,Font=T.fontMed,TextSize=10,TextColor3=T.textDim,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Size=UDim2.new(1,0,0,16),ZIndex=4,Parent=tab.Container})
end
local function makeSub(tab,text)
    return mk("TextLabel",{Text=text,Font=T.fontMed,TextSize=10,TextColor3=T.textMute,
        TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,BackgroundTransparency=1,
        Size=UDim2.new(1,-8,0,14),Position=UDim2.new(0,4,0,0),ZIndex=4,Parent=tab.Container})
end
local function makeToggle(tab,text,default,cb,desc)
    Cache.activeFeatures=Cache.activeFeatures or {}
    if default==true then Cache.activeFeatures[text]=true end
    local row=mk("Frame",{BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.25,Size=UDim2.new(1,0,0,34),
        BorderSizePixel=0,ZIndex=4,Parent=tab.Container})
    corner(row,UDim.new(0,8))
    strokeOf(row,T.stroke,1,0.3)
    mk("TextLabel",{Text=text,Font=T.fontBold,TextSize=11,TextColor3=T.text,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Position=UDim2.new(0,12,0,0),Size=UDim2.new(1,-60,1,0),TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=6,Parent=row})
    local pill=mk("Frame",{Size=UDim2.fromOffset(36,18),Position=UDim2.new(1,-48,0.5,0),AnchorPoint=Vector2.new(0,0.5),
        BackgroundColor3=default and T.accent or T.stroke,BorderSizePixel=0,ZIndex=5,Parent=row})
    corner(pill,UDim.new(1,0))
    local knob=mk("Frame",{Size=UDim2.fromOffset(14,14),Position=UDim2.new(0,default and 20 or 2,0.5,0),AnchorPoint=Vector2.new(0,0.5),
        BackgroundColor3=T.bgDeep,BorderSizePixel=0,ZIndex=6,Parent=pill})
    corner(knob,UDim.new(1,0))
    local state=default==true
    local function paint(anim)
        local tp=state and UDim2.new(0,20,0.5,0) or UDim2.new(0,2,0.5,0)
        local tc=state and T.accent or T.stroke
        if anim then tw(knob,{Position=tp},T.twQuick); tw(pill,{BackgroundColor3=tc},T.twQuick)
        else knob.Position=tp; pill.BackgroundColor3=tc end
    end
    paint(false)
    local hit=mk("TextButton",{Text="",BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),ZIndex=7,Parent=row})
    hit.MouseButton1Click:Connect(function()
        state=not state; paint(true)
        Cache.activeFeatures=Cache.activeFeatures or {}
        Cache.activeFeatures[text]=state and true or nil
        if Cache.refreshArrayList then pcall(Cache.refreshArrayList) end
        if cb then pcall(cb,state) end
    end)
    if desc then makeSub(tab,desc) end
    return row
end
local function makeSlider(tab,text,min,max,default,cb,desc)
    local row=mk("Frame",{BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.25,Size=UDim2.new(1,0,0,56),
        BorderSizePixel=0,ZIndex=4,Parent=tab.Container})
    corner(row,UDim.new(0,8))
    strokeOf(row,T.stroke,1,0.3)
    mk("TextLabel",{Text=text,Font=T.fontBold,TextSize=10,TextColor3=T.text,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Position=UDim2.new(0,12,0,4),Size=UDim2.new(1,-80,0,14),ZIndex=6,Parent=row})
    local vl=mk("TextLabel",{Text=tostring(default),Font=T.fontBold,TextSize=11,TextColor3=T.accent,
        TextXAlignment=Enum.TextXAlignment.Right,BackgroundTransparency=1,
        Position=UDim2.new(1,-70,0,4),Size=UDim2.fromOffset(58,14),ZIndex=6,Parent=row})
    local track=mk("Frame",{Size=UDim2.new(1,-24,0,6),Position=UDim2.new(0,12,1,-18),
        BackgroundColor3=T.bgDeep,BorderSizePixel=0,ZIndex=5,Parent=row})
    corner(track,UDim.new(1,0))
    strokeOf(track,T.stroke,1,0.3)
    local fill=mk("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=T.accent,BorderSizePixel=0,ZIndex=5,Parent=track})
    corner(fill,UDim.new(1,0))
    local thumb=mk("Frame",{Size=UDim2.fromOffset(14,14),AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(0,0,0.5,0),BackgroundColor3=T.text,BorderSizePixel=0,ZIndex=6,Parent=track})
    corner(thumb,UDim.new(1,0))
    strokeOf(thumb,T.accent,1.5,0)
    local val=math.clamp(default,min,max)
    local function setX(px)
        local f=math.clamp((px-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
        val=min+f*(max-min)
        if max-min>=10 then val=math.floor(val+0.5) end
        local p=(val-min)/(max-min)
        fill.Size=UDim2.new(p,0,1,0)
        thumb.Position=UDim2.new(p,0,0.5,0)
        vl.Text=tostring(val)
        if cb then pcall(cb,val) end
    end
    task.defer(function() setX(track.AbsolutePosition.X+(default-min)/(max-min)*track.AbsoluteSize.X) end)
    local dragging=false
    track.InputBegan:Connect(function(i) if isPrimary(i) then dragging=true; setX(i.Position.X) end end)
    UserInput.InputChanged:Connect(function(i) if dragging and isDrag(i) then setX(i.Position.X) end end)
    UserInput.InputEnded:Connect(function(i) if isPrimary(i) then dragging=false end end)
    if desc then makeSub(tab,desc) end
    return row
end
local function makeButton(tab,text,cb,desc)
    local btn=mk("TextButton",{Text="",BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.15,AutoButtonColor=false,
        Size=UDim2.new(1,0,0,32),BorderSizePixel=0,ZIndex=4,Parent=tab.Container})
    corner(btn,UDim.new(0,8))
    local st=strokeOf(btn,T.stroke,1,0.2)
    mk("TextLabel",{Text=text,Font=T.fontBold,TextSize=11,TextColor3=T.text,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Center,
        Size=UDim2.new(1,0,1,0),ZIndex=6,Parent=btn})
    btn.MouseEnter:Connect(function() tw(btn,{BackgroundColor3=T.bgHover}); st.Color=T.accent end)
    btn.MouseLeave:Connect(function() tw(btn,{BackgroundColor3=T.bgPanel2}); st.Color=T.stroke end)
    btn.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    if desc then makeSub(tab,desc) end
    return btn
end
local function makeTextbox(tab,text,ph,cb,desc)
    local row=mk("Frame",{BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.25,Size=UDim2.new(1,0,0,58),
        BorderSizePixel=0,ZIndex=4,Parent=tab.Container})
    corner(row,UDim.new(0,8))
    strokeOf(row,T.stroke,1,0.3)
    mk("TextLabel",{Text=text,Font=T.fontBold,TextSize=10,TextColor3=T.text,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Position=UDim2.new(0,12,0,4),Size=UDim2.new(1,-24,0,14),ZIndex=6,Parent=row})
    local box=mk("TextBox",{Text=(type(ph)=="string" and ph) or "",PlaceholderText="",
        Font=T.fontMed,TextSize=11,TextColor3=T.text,TextXAlignment=Enum.TextXAlignment.Left,
        BackgroundColor3=T.bgDeep,Position=UDim2.new(0,12,1,-34),
        Size=UDim2.new(1,-24,0,24),BorderSizePixel=0,ClearTextOnFocus=false,ZIndex=5,Parent=row})
    corner(box,UDim.new(0,6))
    strokeOf(box,T.stroke,1,0.2)
    pad(box,6)
    box.FocusLost:Connect(function() if cb then pcall(cb,box.Text) end end)
    if desc then makeSub(tab,desc) end
    return box
end
local function makeDropdown(tab,text,opts,cb,desc)
    opts=opts or {}
    local row=mk("Frame",{BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.25,Size=UDim2.new(1,0,0,34),
        BorderSizePixel=0,ClipsDescendants=true,ZIndex=4,Parent=tab.Container})
    corner(row,UDim.new(0,8))
    strokeOf(row,T.stroke,1,0.3)
    mk("TextLabel",{Text=text,Font=T.fontBold,TextSize=11,TextColor3=T.text,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Position=UDim2.new(0,12,0,0),Size=UDim2.new(0.55,-16,0,34),ZIndex=6,Parent=row})
    local vl=mk("TextLabel",{Text="",Font=T.fontBold,TextSize=11,TextColor3=T.accent,
        TextXAlignment=Enum.TextXAlignment.Right,BackgroundTransparency=1,
        Position=UDim2.new(0.55,0,0,0),Size=UDim2.new(0.45,-40,0,34),
        TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=6,Parent=row})
    local arrow=mk("TextLabel",{Text="▾",Font=T.fontBold,TextSize=12,TextColor3=T.textDim,
        TextXAlignment=Enum.TextXAlignment.Center,BackgroundTransparency=1,
        Position=UDim2.new(1,-30,0,0),Size=UDim2.fromOffset(22,34),ZIndex=6,Parent=row})
    local list=mk("ScrollingFrame",{BackgroundColor3=T.bgDeep,
        Position=UDim2.new(0,0,0,34),Size=UDim2.new(1,0,0,0),BorderSizePixel=0,
        ClipsDescendants=true,CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,
        ScrollBarImageColor3=T.stroke,ZIndex=5,Parent=row})
    pad(list,4)
    mk("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder,Parent=list})
    local current,expanded=nil,false
    local itemH=26; local items={}
    local function rebuild(newOpts)
        for _,it in ipairs(items) do it:Destroy() end
        items={}; opts=newOpts or opts
        for _,opt in ipairs(opts) do
            local o=mk("TextButton",{Text=tostring(opt),Font=T.fontMed,TextSize=11,
                TextColor3=T.text,BackgroundColor3=T.bgPanel,BorderSizePixel=0,AutoButtonColor=false,
                Size=UDim2.new(1,0,0,itemH),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6,Parent=list})
            corner(o,UDim.new(0,4))
            pad(o,8)
            o.MouseEnter:Connect(function() o.BackgroundColor3=T.bgHover end)
            o.MouseLeave:Connect(function() o.BackgroundColor3=T.bgPanel end)
            o.MouseButton1Click:Connect(function()
                expanded=false
                tw(row,{Size=UDim2.new(1,0,0,34)})
                tw(list,{Size=UDim2.new(1,0,0,0)})
                tw(arrow,{Rotation=0})
                current=tostring(opt); vl.Text=current
                if cb then pcall(cb,current) end
            end)
            table.insert(items,o)
        end
        if not current and opts[1] then current=tostring(opts[1]); vl.Text=current end
    end
    rebuild(opts)
    local click=mk("TextButton",{Text="",BackgroundTransparency=1,Size=UDim2.new(1,0,0,34),ZIndex=8,Parent=row})
    click.MouseButton1Click:Connect(function()
        expanded=not expanded
        if expanded then
            local rows=math.min(#opts,6); local h=rows*(itemH+2)+8
            tw(row,{Size=UDim2.new(1,0,0,34+h)})
            tw(list,{Size=UDim2.new(1,0,0,h)})
            tw(arrow,{Rotation=180})
        else
            tw(row,{Size=UDim2.new(1,0,0,34)})
            tw(list,{Size=UDim2.new(1,0,0,0)})
            tw(arrow,{Rotation=0})
        end
    end)
    local api={}
    function api:Refresh(o) rebuild(o) end
    function api:Get() return current end
    if desc then makeSub(tab,desc) end
    return api
end
local function makeColorpicker(tab,text,default,cb,desc)
    local row=mk("Frame",{BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.25,Size=UDim2.new(1,0,0,34),
        BorderSizePixel=0,ClipsDescendants=true,ZIndex=4,Parent=tab.Container})
    corner(row,UDim.new(0,8))
    strokeOf(row,T.stroke,1,0.3)
    mk("TextLabel",{Text=text,Font=T.fontBold,TextSize=11,TextColor3=T.text,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Position=UDim2.new(0,12,0,0),Size=UDim2.new(1,-60,0,34),ZIndex=6,Parent=row})
    local swatch=mk("Frame",{Size=UDim2.fromOffset(22,22),Position=UDim2.new(1,-34,0.5,0),AnchorPoint=Vector2.new(0,0.5),
        BackgroundColor3=default or Color3.new(1,1,1),BorderSizePixel=0,ZIndex=5,Parent=row})
    corner(swatch,UDim.new(0,6))
    strokeOf(swatch,T.stroke,1,0)
    local picker=mk("Frame",{BackgroundColor3=T.bgDeep,
        Position=UDim2.new(0,0,0,34),Size=UDim2.new(1,0,0,0),
        BorderSizePixel=0,ClipsDescendants=true,ZIndex=5,Parent=row})
    pad(picker,12)
    local hsv={H=0,S=1,V=1}; if default then hsv.H,hsv.S,hsv.V=default:ToHSV() end
    local function mkBar(y,grad)
        local zone=mk("Frame",{Position=UDim2.new(0,0,0,y),Size=UDim2.new(1,0,0,28),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=6,Parent=picker})
        local b=mk("Frame",{Position=UDim2.new(0,0,0.5,-5),Size=UDim2.new(1,0,0,10),
            BackgroundColor3=T.bgPanel2,BorderSizePixel=0,ZIndex=6,Parent=zone})
        corner(b,UDim.new(1,0))
        if grad then mk("UIGradient",{Color=grad,Parent=b}) end
        local dot=mk("Frame",{Size=UDim2.fromOffset(14,14),Position=UDim2.new(0,0,0.5,0),AnchorPoint=Vector2.new(0.5,0.5),
            BackgroundColor3=T.text,BorderSizePixel=0,ZIndex=7,Parent=b})
        corner(dot,UDim.new(1,0))
        strokeOf(dot,T.bgDeep,1.5,0)
        return zone,dot,b
    end
    local hZ,hD,hB=mkBar(0,ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)),
        ColorSequenceKeypoint.new(0.17,Color3.fromRGB(255,255,0)),
        ColorSequenceKeypoint.new(0.33,Color3.fromRGB(0,255,0)),
        ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,255,255)),
        ColorSequenceKeypoint.new(0.67,Color3.fromRGB(0,0,255)),
        ColorSequenceKeypoint.new(0.83,Color3.fromRGB(255,0,255)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0))}))
    local sZ,sD,sB=mkBar(32)
    local vZ,vD,vB=mkBar(64)
    local hex=mk("TextBox",{Text=default and string.format("#%02X%02X%02X",default.R*255,default.G*255,default.B*255) or "#FFFFFF",
        Font=T.fontMono,TextSize=11,TextColor3=T.text,TextXAlignment=Enum.TextXAlignment.Left,
        BackgroundColor3=T.bgPanel2,Position=UDim2.new(0,0,0,100),
        Size=UDim2.new(1,0,0,26),ClearTextOnFocus=false,ZIndex=6,Parent=picker})
    corner(hex,UDim.new(0,6)); pad(hex,6)
    local function sync()
        local c=Color3.fromHSV(hsv.H,hsv.S,hsv.V)
        swatch.BackgroundColor3=c
        hD.Position=UDim2.new(hsv.H,0,0.5,0)
        sD.Position=UDim2.new(hsv.S,0,0.5,0)
        vD.Position=UDim2.new(hsv.V,0,0.5,0)
        hex.Text=string.format("#%02X%02X%02X",c.R*255,c.G*255,c.B*255)
        if cb then pcall(cb,c) end
    end
    hex.FocusLost:Connect(function()
        local h=hex.Text:gsub("#","")
        if #h==6 then
            local r,g,b=tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16)
            if r and g and b then hsv.H,hsv.S,hsv.V=Color3.fromRGB(r,g,b):ToHSV(); sync() end
        end
    end)
    local function bind(zone,bar,key)
        local active=false
        local function set(x) local p=math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1); hsv[key]=p; sync() end
        zone.InputBegan:Connect(function(i) if isPrimary(i) then active=true; set(i.Position.X) end end)
        UserInput.InputChanged:Connect(function(i) if active and isDrag(i) then set(i.Position.X) end end)
        UserInput.InputEnded:Connect(function(i) if isPrimary(i) then active=false end end)
    end
    bind(hZ,hB,"H"); bind(sZ,sB,"S"); bind(vZ,vB,"V")
    local presets={Color3.fromRGB(255,255,255),Color3.fromRGB(0,229,255),Color3.fromRGB(255,61,139),Color3.fromRGB(70,240,140),Color3.fromRGB(255,70,90),Color3.fromRGB(255,180,60),Color3.fromRGB(150,150,150),Color3.fromRGB(0,0,0)}
    local pRow=mk("Frame",{Size=UDim2.new(1,0,0,22),Position=UDim2.new(0,0,0,132),BackgroundTransparency=1,ZIndex=6,Parent=picker})
    mk("UIListLayout",{Padding=UDim.new(0,3),FillDirection=Enum.FillDirection.Horizontal,SortOrder=Enum.SortOrder.LayoutOrder,Parent=pRow})
    for _,pc in ipairs(presets) do
        local ps=mk("TextButton",{Text="",Size=UDim2.fromOffset(20,20),BackgroundColor3=pc,BorderSizePixel=0,ZIndex=7,Parent=pRow})
        corner(ps,UDim.new(0,4))
        strokeOf(ps,T.stroke,1,0)
        ps.MouseButton1Click:Connect(function() hsv.H,hsv.S,hsv.V=pc:ToHSV(); sync() end)
    end
    local click=mk("TextButton",{Text="",BackgroundTransparency=1,Size=UDim2.new(1,0,0,34),ZIndex=8,Parent=row})
    click.MouseButton1Click:Connect(function()
        local toH=row.Size.Y.Offset>34 and 0 or 156
        tw(row,{Size=UDim2.new(1,0,0,34+toH)})
        tw(picker,{Size=UDim2.new(1,0,0,toH)})
    end)
    if desc then makeSub(tab,desc) end
    return row
end
local function makeInput(tab,text,ph,cb,desc)
    return makeTextbox(tab,text,ph,function(v) if cb then pcall(cb,v) end end,desc)
end

-- ============================================================
-- [10] COMBAT — Reach overhaul (Brew-style, three methods)
-- ============================================================
local Combat={}

local function computeReachVector()
    local s=CFG.reachSize
    if CFG.reachType=="Box" then return Vector3.new(s,s,s) end
    if CFG.reachType=="Linear" then return Vector3.new(1,0.8,s*1.3) end
    if CFG.reachType=="Wide" then return Vector3.new(s*0.5,s*0.5,s*1.3) end
    return Vector3.new(s,s,s)
end

-- method A: spoof weapon size (STFO default; first-write-wins)
local function reach_spoofStart()
    reach_spoofStop()
    local hb=getWeaponPart()
    if not hb then return end
    Cache.originalSizes[hb]=hb.Size
    Spoof(hb,"Size",CFG.defaultWeaponSize)
    if getconnections then
        pcall(function()
            for _,c in ipairs(getconnections(hb.Changed)) do pcall(function() c:Disconnect() end) end
            for _,c in ipairs(getconnections(hb:GetPropertyChangedSignal("Size"))) do pcall(function() c:Disconnect() end) end
        end)
    end
    local function tick()
        if not CFG.reach or not CFG.reachMethodSpoof then return end
        local h=getWeaponPart()
        if not h or not h.Parent then return end
        if not Cache.originalSizes[h] then
            Cache.originalSizes[h]=h.Size
            Spoof(h,"Size",CFG.defaultWeaponSize)
        end
        pcall(function() h.Size=computeReachVector() end)
    end
    tick()
    Cache.reachSpoofConn=RunService.Heartbeat:Connect(tick)
end
local function reach_spoofStop()
    if Cache.reachSpoofConn then Cache.reachSpoofConn:Disconnect(); Cache.reachSpoofConn=nil end
    local hb=getWeaponPart()
    if hb and Cache.originalSizes[hb] then
        Unspoof(hb,"Size")
        pcall(function() hb.Size=Cache.originalSizes[hb] end)
    end
    Cache.originalSizes={}
end

-- method B: hitbox extender (enemy HRP size)
local function reach_hitboxStart()
    reach_hitboxStop()
    local function tick()
        if not CFG.reach or not CFG.reachMethodHitbox then return end
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and p.Character then
                local hrp=p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    if not Cache.hitboxDefaults[hrp] then
                        Cache.hitboxDefaults[hrp]=hrp.Size
                        Spoof(hrp,"Size",hrp.Size)
                    end
                    pcall(function()
                        hrp.Size=Vector3.new(CFG.hitboxEnemyRange,CFG.hitboxEnemyRange,CFG.hitboxEnemyRange)
                        hrp.Transparency=1
                        hrp.CanCollide=false
                    end)
                end
            end
        end
    end
    tick()
    Cache.reachHitboxConn=RunService.Heartbeat:Connect(tick)
end
local function reach_hitboxStop()
    if Cache.reachHitboxConn then Cache.reachHitboxConn:Disconnect(); Cache.reachHitboxConn=nil end
    for hrp,sz in pairs(Cache.hitboxDefaults) do
        if hrp and hrp.Parent then
            Unspoof(hrp,"Size")
            pcall(function() hrp.Size=sz; hrp.Transparency=0; hrp.CanCollide=true end)
        end
    end
    Cache.hitboxDefaults={}
end

-- method C: CFrame limb-steal (closet/flick style)
local function reach_cframeStart()
    reach_cframeStop()
    local function tick()
        if not CFG.reach or not CFG.reachMethodCFrame then return end
        local hb=getWeaponPart()
        if not hb then return end
        pcall(function()
            if not hb:FindFirstChild("lHandle") then
                local lh=Instance.new("Part")
                lh.Name="lHandle"
                lh.Transparency=1
                lh.CanCollide=false
                lh.Anchored=true
                lh.Massless=true
                lh.Size=computeReachVector()
                lh.Parent=hb
                Spoof(lh,"Parent",nil)
                Cache.lHandle=lh
            end
            if hb:FindFirstChild("lHandle") then
                hb.lHandle.Size=computeReachVector()
                hb.lHandle.CFrame=hb.CFrame
            end
        end)
        local lh=hb:FindFirstChild("lHandle")
        if not lh then return end
        local parts=WS:GetPartBoundsInBox(lh.CFrame,computeReachVector())
        for _,v in ipairs(parts) do
            pcall(function()
                local parent=v.Parent
                if parent and parent~=getChar() and parent:FindFirstChildOfClass("Humanoid") then
                    local la=parent:FindFirstChild("Left Arm") or parent:FindFirstChild("LeftHand")
                    if la and la:IsA("BasePart") then
                        local orig=la.CFrame
                        la.CFrame=hb.CFrame
                        for i=1,3 do
                            firetouchinterest(la,hb,0)
                            firetouchinterest(la,hb,1)
                        end
                        task.wait()
                        la.CFrame=orig
                    end
                end
            end)
        end
    end
    tick()
    Cache.reachCFrameConn=RunService.Heartbeat:Connect(function() pcall(tick) end)
end
local function reach_cframeStop()
    if Cache.reachCFrameConn then Cache.reachCFrameConn:Disconnect(); Cache.reachCFrameConn=nil end
    local hb=getWeaponPart()
    if hb and hb:FindFirstChild("lHandle") then
        hb.lHandle:Destroy()
        Cache.lHandle=nil
    end
end

-- damage amplification (OBB test on all enemies in weapon box)
local function damageAmpStart()
    damageAmpStop()
    Cache.damageConn=RunService.Heartbeat:Connect(function()
        if not CFG.damageAmp or not CFG.reach then return end
        local hb=getWeaponPart()
        if not hb then return end
        local cframe=hb.CFrame
        local size=computeReachVector()*1.7
        local half=size*0.5
        for _,model in ipairs(WS:GetChildren()) do
            if model~=getChar() then
                local hum=model:FindFirstChildOfClass("Humanoid")
                local root=model:FindFirstChild("HumanoidRootPart")
                if hum and root then
                    local localPos=cframe:PointToObjectSpace(root.Position)
                    local dx=math.max(math.abs(localPos.X)-half.X,0)
                    local dy=math.max(math.abs(localPos.Y)-half.Y,0)
                    local dz=math.max(math.abs(localPos.Z)-half.Z,0)
                    if (dx*dx+dy*dy+dz*dz)==0 then
                        for _,v in ipairs(model:GetChildren()) do
                            if v:IsA("BasePart") then
                                task.spawn(function(v)
                                    for _=1,2 do
                                        pcall(firetouchinterest,v,hb,0)
                                        pcall(firetouchinterest,v,hb,1)
                                        task.wait()
                                    end
                                end,v)
                            end
                        end
                    end
                end
            end
        end
    end)
end
local function damageAmpStop()
    if Cache.damageConn then Cache.damageConn:Disconnect(); Cache.damageConn=nil end
end

function Combat.enableReach()
    if CFG.reachMethodSpoof then reach_spoofStart() else reach_spoofStop() end
    if CFG.reachMethodHitbox then reach_hitboxStart() else reach_hitboxStop() end
    if CFG.reachMethodCFrame then reach_cframeStart() else reach_cframeStop() end
    if CFG.damageAmp then damageAmpStart() else damageAmpStop() end
end
function Combat.disableReach()
    reach_spoofStop()
    reach_hitboxStop()
    reach_cframeStop()
    damageAmpStop()
end
local function disableReach() Combat.disableReach() end

-- Kill Aura
local function startKillAura()
    if Cache.killAuraConn then Cache.killAuraConn:Disconnect() end
    Cache.killAuraConn=RunService.RenderStepped:Connect(function()
        if not CFG.killAura then return end
        local t=getTool(); local me=getHRP(); if not t or not me then return end
        local hb=getWeaponPart(); if not hb then return end
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and alive(p) then
                local trp=p.Character:FindFirstChild("HumanoidRootPart")
                if trp and not inSafe(trp.Position) and (me.Position-trp.Position).Magnitude<=CFG.killAuraRange then
                    hitAll(hb,p.Character)
                    pcall(function() t:Activate() end)
                end
            end
        end
    end)
end
local function stopKillAura()
    if Cache.killAuraConn then Cache.killAuraConn:Disconnect(); Cache.killAuraConn=nil end
end

-- Auto Kill
local function startAutoKill()
    if Cache.autoKillConn then Cache.autoKillConn:Disconnect() end
    local h=getHum()
    if h then
        h:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
        h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false)
    end
    Cache.autoKillConn=RunService.RenderStepped:Connect(function()
        if not CFG.autoKill then return end
        local me=getHRP(); local t=getTool(); local hum=getHum()
        if not me or not t or not hum then return end
        local hb=getWeaponPart(); if not hb then return end
        pcall(function() t:Activate() end)
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and alive(p) then
                local trp=p.Character:FindFirstChild("HumanoidRootPart")
                if trp and not inSafe(trp.Position) and (me.Position-trp.Position).Magnitude<=CFG.autoKillRange then
                    hitAll(hb,p.Character)
                end
            end
        end
        local target=nearest(CFG.autoKillRange,true)
        if target then
            local trp=target.Character:FindFirstChild("HumanoidRootPart")
            if trp then
                hum.AutoRotate=false
                me.CFrame=me.CFrame:Lerp(CFrame.new(me.Position,trp.Position)*CFrame.Angles(0,math.rad(25),0),0.4)
                hum:MoveTo(trp.CFrame*CFrame.new(-3,0,0).Position)
                if target.Character.Humanoid:GetState()==Enum.HumanoidStateType.Freefall then
                    hum.Jump=true
                end
            end
        else
            hum.AutoRotate=true
        end
    end)
end
local function stopAutoKill()
    if Cache.autoKillConn then Cache.autoKillConn:Disconnect(); Cache.autoKillConn=nil end
    local h=getHum(); if h then h.AutoRotate=true end
end

-- Flick
local function startFlick()
    if Cache.flickConn then Cache.flickConn:Disconnect() end
    Cache.flickConn=RunService.RenderStepped:Connect(function()
        if not CFG.flick then return end
        if UserInput.MouseBehavior==Enum.MouseBehavior.LockCenter then return end
        local me=getHRP(); if not me then return end
        local t=os.clock()*CFG.flickSpeed*2*math.pi
        local a=math.sin(t/CFG.flickSmooth)*math.rad(CFG.flickAngle)
        me.CFrame=me.CFrame*CFrame.Angles(0,a,0)
    end)
end
local function stopFlick()
    if Cache.flickConn then Cache.flickConn:Disconnect(); Cache.flickConn=nil end
end

-- Hitbox extender (legacy alias for killaura / autokill still referencing enableHitboxExt)
local function enableHitboxExt()
    CFG.reachMethodHitbox=true
    if CFG.reach then reach_hitboxStart() end
end
local function disableHitboxExt()
    reach_hitboxStop()
end

-- ============================================================
-- [11] TP / SYM BAN
-- ============================================================
local function startTPKill(targetName,range)
    if Cache.tpConn then Cache.tpConn:Disconnect() end
    Cache.tpConn=RunService.RenderStepped:Connect(function()
        if not CFG.tpKill then return end
        local me=getHRP(); local t=getTool(); if not me or not t then return end
        local target=targetName and Players:FindFirstChild(targetName) or nearest(range,true)
        if not target or not alive(target) then return end
        local trp=target.Character:FindFirstChild("HumanoidRootPart")
        if not trp or inSafe(trp.Position) then return end
        if (me.Position-trp.Position).Magnitude<=range then
            local tp=trp.Position
            if CFG.tpKillPred then tp=tp+trp.Velocity*0.1 end
            local d=(tp-me.Position)
            if d.Magnitude>CFG.tpKillCap then tp=me.Position+d.Unit*CFG.tpKillCap end
            me.CFrame=CFrame.new(tp+Vector3.new(0,0,3),tp)
            pcall(function() t:Activate() end)
            local hb=getWeaponPart(); if hb then hitAll(hb,target.Character) end
        end
    end)
end
local function startUGTP(range)
    if Cache.ugTpConn then Cache.ugTpConn:Disconnect() end
    if not Grass then return end
    local yOff=Grass.Position.Y-(Grass.Size.Y/2)-3
    Cache.ugTpConn=RunService.RenderStepped:Connect(function()
        if not CFG.ugTPKill then return end
        local me=getHRP(); local t=getTool(); if not me or not t then return end
        local target=nearest(range,true); if not target then return end
        local trp=target.Character:FindFirstChild("HumanoidRootPart"); if not trp then return end
        me.CFrame=CFrame.new(trp.Position.X,yOff,trp.Position.Z,trp.Position.X,me.Position.Y,trp.Position.Z)
        pcall(function() t:Activate() end)
        local hb=getWeaponPart(); if hb then hitAll(hb,target.Character) end
    end)
end
local function startSnipe(targetName)
    if Cache.snipeConn then Cache.snipeConn:Disconnect() end
    Cache.snipeConn=RunService.RenderStepped:Connect(function()
        if not CFG.snipe then return end
        local me=getHRP(); local t=getTool(); if not me or not t then return end
        local target=targetName and Players:FindFirstChild(targetName) or nearest(CFG.snipeMaxDist,true)
        if not target or not alive(target) then return end
        if CFG.snipeMinTime>0 then
            local stats=target:FindFirstChild("leaderstats")
            local tv=stats and stats:FindFirstChild("Time")
            if not tv or tv.Value<CFG.snipeMinTime then return end
        end
        local trp=target.Character:FindFirstChild("HumanoidRootPart")
        if not trp or inSafe(trp.Position) then return end
        local d=(me.Position-trp.Position).Magnitude
        if d<=CFG.snipeMaxDist and d>3 then
            local off=trp.CFrame.LookVector*-2
            me.CFrame=CFrame.new(trp.Position+off+Vector3.new(0,CFG.snipeHeight,0),trp.Position)
            pcall(function() t:Activate() end)
            local hb=getWeaponPart(); if hb then hitAll(hb,target.Character) end
        end
    end)
end
local function startSymBan()
    if Cache.symBanConn then Cache.symBanConn:Disconnect() end
    Cache.symBanConn=RunService.Heartbeat:Connect(function()
        if not CFG.symBan then return end
        local me=getChar(); if not me then return end
        local myParts={}
        for _,p in ipairs(me:GetDescendants()) do
            if p:IsA("BasePart") then table.insert(myParts,p) end
        end
        if #myParts==0 then return end
        local targets={}
        if CFG.symBanMode=="All" then
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=LP and alive(p) then table.insert(targets,p) end
            end
        else
            local t=nearest(CFG.symBanRange,true)
            if t then table.insert(targets,t) end
        end
        for _,p in ipairs(targets) do
            local tool=p.Character:FindFirstChildOfClass("Tool")
            if tool then
                local handle=tool:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") then
                    for _,myPart in ipairs(myParts) do
                        pcall(function() firetouchinterest(handle,myPart,0); firetouchinterest(handle,myPart,1) end)
                    end
                end
            end
        end
    end)
end
local function stopSymBan()
    if Cache.symBanConn then Cache.symBanConn:Disconnect(); Cache.symBanConn=nil end
end

-- ============================================================
-- [12] STFO REMOTES
-- ============================================================
local function OrbDirect()
    if not Remotes then return end
    local co=Remotes:FindFirstChild("CollectOrb"); if not co then return end
    if not Orbs then return end
    task.spawn(function()
        while CFG.orbDirect do
            for _,o in ipairs(Orbs:GetChildren()) do
                pcall(function() co:FireServer(o) end)
            end
            task.wait(0.15)
        end
    end)
end
local function HandleBreak()
    if not Remotes then return end
    local hb=Remotes:FindFirstChild("HandleBreak"); if not hb then return end
    local target=nearest(20,true)
    if not target then notify("HB","No target","warn"); return end
    pcall(function() hb:FireServer(target) end)
    notify("HB","Sent to "..target.Name,"info")
end
local function SwordEffect()
    if not Remotes then return end
    local se=Remotes:FindFirstChild("SwordEffect"); if not se then return end
    local t=getTool(); if not t then return end
    local h=getHum(); if not h then return end
    pcall(function() se:FireServer(t.Name,h.HumanoidRootPart.CFrame) end)
end
local function BankDeposit()
    if not Remotes then return end
    local b=Remotes:FindFirstChild("BankRemote"); if not b then return end
    local s=LP:FindFirstChild("PlayerStats"); local t=s and s:FindFirstChild("Time")
    if t and t.Value>0 then pcall(function() b:FireServer("Deposit",t.Value) end) end
end
local function BankWithdraw()
    if not Remotes then return end
    local b=Remotes:FindFirstChild("BankRemote"); if not b then return end
    local s=LP:FindFirstChild("PlayerStats"); local bal=s and s:FindFirstChild("BankBalance")
    if bal and bal.Value>0 then pcall(function() b:FireServer("Withdraw",bal.Value) end) end
end
local function PingMod()
    if not Remotes then return end
    local p=Remotes:FindFirstChild("PingData"); if not p then return end
    task.spawn(function()
        while CFG.pingSpoof do
            pcall(function() p:FireServer("Ping",CFG.pingValue) end)
            task.wait(1)
        end
    end)
end

-- ============================================================
-- [13] FARMS
-- ============================================================
local function tweenTo(pos,speed)
    local me=getHRP(); if not me then return end
    if Cache.tween then pcall(function() Cache.tween:Cancel() end) end
    local dur=(me.Position-pos).Magnitude/(speed or 25)
    Cache.tween=TweenService:Create(me,TweenInfo.new(math.max(dur,0.05),Enum.EasingStyle.Linear),{CFrame=CFrame.new(pos.X,me.Position.Y,pos.Z)})
    Cache.tween:Play()
end
local function nearestOrb()
    if not Orbs then return nil end
    local me=getHRP(); if not me then return nil end
    local best,bd=nil,math.huge
    for _,o in ipairs(Orbs:GetChildren()) do
        local p=o:IsA("Model") and o.PrimaryPart or (o:IsA("BasePart") and o)
        if p then
            local tv=o:FindFirstChild("Time") or p:FindFirstChild("Time")
            local skip=false
            if CFG.orbFilter>0 and tv and tv:IsA("NumberValue") and tv.Value<CFG.orbFilter then skip=true end
            if not skip then
                local d=(me.Position-p.Position).Magnitude
                if d<bd then best,bd=p,d end
            end
        end
    end
    return best
end
local function nearestLB()
    if not LBF then return nil end
    local me=getHRP(); if not me then return nil end
    local best,bd=nil,math.huge
    for _,b in ipairs(LBF:GetChildren()) do
        local p=b:FindFirstChild("Block")
        if p and p:IsA("BasePart") then
            local d=(me.Position-p.Position).Magnitude
            if d<bd then best,bd=p,d end
        end
    end
    return best
end
local function highlightLBs()
    if not LBF then return end
    for _,b in ipairs(LBF:GetChildren()) do
        if not Cache.lbHighlights[b] then
            local hl=Instance.new("Highlight")
            hl.FillColor=T.accent
            hl.OutlineColor=T.accent2
            hl.FillTransparency=0.6
            hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
            hl.Adornee=b
            hl.Parent=b
            Cache.lbHighlights[b]=hl
        end
    end
end
RunService.Heartbeat:Connect(function()
    if CFG.farmOrbs then
        local me=getHRP()
        if me then
            local o=nearestOrb()
            if o and (me.Position-o.Position).Magnitude>2 then tweenTo(o.Position,CFG.tweenSpeed) end
        end
    end
    if CFG.farmLuckyBlocks then
        local me=getHRP()
        if me then
            local b=nearestLB()
            if b then
                if (me.Position-b.Position).Magnitude>4 then tweenTo(b.Position,CFG.tweenSpeed) end
            elseif SafeMid then tweenTo(SafeMid.Position,CFG.tweenSpeed) end
        end
    end
    if CFG.lbHighlight then highlightLBs() end
    if CFG.farmZones and Zones then
        local me=getHRP()
        if me then
            for _,z in ipairs(Zones:GetChildren()) do
                if z:IsA("BasePart") and z.Name~="Epic" then
                    if (me.Position-z.Position).Magnitude>3 then tweenTo(z.Position,CFG.tweenSpeed) end
                    break
                end
            end
        end
    end
    if CFG.farmKOTH and KOTH then
        local me=getHRP()
        if me then
            local target=KOTH.Position+Vector3.new(math.cos(tick()*2)*5,0,math.sin(tick()*2)*5)
            if (me.Position-target).Magnitude>1 then me.CFrame=CFrame.new(target,KOTH.Position) end
            local t=getTool()
            if t then pcall(function() t:Activate() end) end
        end
    end
    if CFG.kothGuard and KOTH then
        local me=getHRP()
        if me then
            local d=(me.Position-KOTH.Position).Magnitude
            if d>20 and d<200 then tweenTo(KOTH.Position,30) end
        end
    end
    if CFG.autoDeposit and SafeMid then
        local me=getHRP()
        if me and (me.Position-SafeMid.Position).Magnitude<=39 then BankDeposit() end
    end
end)
local function setOrbHitbox(state)
    if not Orbs then return end
    if state then
        for _,o in ipairs(Orbs:GetChildren()) do
            local p=o:IsA("Model") and o.PrimaryPart or (o:IsA("BasePart") and o)
            if p and not Cache.origOrbSizes[p] then
                Cache.origOrbSizes[p]=p.Size
                p.Size=p.Size*4
            end
        end
    else
        for p,s in pairs(Cache.origOrbSizes) do
            if p and p.Parent then p.Size=s end
        end
        Cache.origOrbSizes={}
    end
end

-- ============================================================
-- [14] PLAYER MODS
-- ============================================================
local function applyWS(v)
    local h=getHum()
    if h then
        Spoof(h,"WalkSpeed",16)
        h.WalkSpeed=v
    end
end
local function applyJP(v)
    local h=getHum()
    if h then
        Spoof(h,"JumpPower",50)
        h.JumpPower=v
    end
end
RunService.Stepped:Connect(function()
    if CFG.noclip then
        local c=getChar()
        if c then
            for _,p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide=false end
            end
        end
    end
    if CFG.antiRagdoll then
        local h=getHum()
        if h then
            pcall(function()
                h:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
                h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false)
            end)
        end
    end
    if CFG.featherFall then
        local c=getChar()
        if c then
            local me=c:FindFirstChild("HumanoidRootPart")
            local h=c:FindFirstChildOfClass("Humanoid")
            if me and h and h:GetState()==Enum.HumanoidStateType.Freefall then
                if me.Velocity.Y<0 then
                    me.Velocity=Vector3.new(me.Velocity.X,me.Velocity.Y*CFG.featherMult,me.Velocity.Z)
                end
            end
        end
    end
    if CFG.reduceHitbox then
        local c=getChar()
        if c then
            local me=c:FindFirstChild("HumanoidRootPart")
            if me then
                Spoof(me,"Size",Vector3.new(2,2,1))
                pcall(function() me.Size=Vector3.new(0.5,0.5,0.5) end)
            end
        end
    end
    if CFG.antiFlingPassive then
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and p.Character then
                for _,part in ipairs(p.Character:GetChildren()) do
                    if part:IsA("BasePart") then
                        pcall(function()
                            part.CanCollide=false
                            if part.Name=="Torso" then part.Massless=true end
                            part.Velocity=Vector3.new()
                            part.RotVelocity=Vector3.new()
                        end)
                    end
                end
            end
        end
    end
end)
RunService.RenderStepped:Connect(function(dt)
    if CFG.antiFlingActive then
        local me=getHRP()
        if me and me.AssemblyLinearVelocity.Magnitude>500 then
            me.Anchored=true
            task.delay(0.1,function() if me and me.Parent then me.Anchored=false end end)
        end
    end
    if CFG.antiVoid then
        local me=getHRP()
        if me and me.Position.Y<-50 and SafeMid then me.CFrame=SafeMid.CFrame+Vector3.new(0,5,0) end
    end
    if CFG.spin then
        local me=getHRP()
        if me then me.CFrame=me.CFrame*CFrame.Angles(0,math.rad(CFG.spinSpeed*dt*60),0) end
    end
    if CFG.spectate and CFG.spectateName~="" then
        for _,p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():sub(1,#CFG.spectateName)==CFG.spectateName:lower()
               and p.Character and p.Character:FindFirstChildOfClass("Humanoid") then
                Camera.CameraSubject=p.Character.Humanoid
                break
            end
        end
    end
    if Camera.FieldOfView~=CFG.fov then Camera.FieldOfView=CFG.fov end
    if CFG.sitWalk then
        local h=getHum()
        if h and not Cache.sitWalkApplied then
            local anim=h:FindFirstChild("Animate")
            if anim and anim:FindFirstChild("sit") then
                local sitAnim=anim.sit:FindFirstChildWhichIsA("Animation")
                if sitAnim then
                    local id=sitAnim.AnimationId
                    for _,n in ipairs({"idle","walk","run","jump"}) do
                        local folder=anim:FindFirstChild(n)
                        if folder then
                            local a=folder:FindFirstChildWhichIsA("Animation")
                            if a then a.AnimationId=id end
                        end
                    end
                    h.HipHeight=(h.RigType==Enum.HumanoidRigType.R6) and -1.5 or 0.5
                    Cache.sitWalkApplied=true
                end
            end
        end
    elseif Cache.sitWalkApplied then
        Cache.sitWalkApplied=false
    end
end)
UserInput.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.UserInputType==Enum.UserInputType.MouseButton2 and CFG.sniperFOV then
        TweenService:Create(Camera,TweenInfo.new(0.15),{FieldOfView=30}):Play()
    end
end)
UserInput.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton2 and CFG.sniperFOV then
        TweenService:Create(Camera,TweenInfo.new(0.15),{FieldOfView=CFG.fov}):Play()
    end
end)

local function setInvisible(state)
    if not setfflag then notify("Invisible","No setfflag","error"); return end
    if state then
        pcall(function() setfflag("NextGenReplicatorEnabledWrite4","True") end)
        task.wait()
        pcall(function() setfflag("NextGenReplicatorEnabledWrite4","False") end)
        local c=getChar()
        if c then pcall(function() c:BreakJoints() end) end
        task.spawn(function()
            while CFG.invisible do
                pcall(function() setfflag("NextGenReplicatorEnabledWrite4","True") end)
                task.wait(1)
            end
        end)
    else
        pcall(function() setfflag("NextGenReplicatorEnabledWrite4","True") end)
        task.wait()
        pcall(function() setfflag("NextGenReplicatorEnabledWrite4","False") end)
        local c=getChar()
        if c then
            local anim=c:FindFirstChild("Animate")
            if anim then anim.Disabled=false end
            for _,p in ipairs(c:GetChildren()) do
                if p:IsA("BasePart") then p.Transparency=0 end
            end
            local me=c:FindFirstChild("HumanoidRootPart")
            if me then me.Transparency=1 end
        end
    end
end
local function enableGod()
    local h=getHum(); if not h then return end
    h.MaxHealth=math.huge
    h.Health=math.huge
    if Cache.godConn then Cache.godConn:Disconnect() end
    Cache.godConn=RunService.Heartbeat:Connect(function()
        if not CFG.godMode then
            if Cache.godConn then Cache.godConn:Disconnect(); Cache.godConn=nil end
            return
        end
        local hh=getHum()
        if hh then hh.Health=hh.MaxHealth end
    end)
end
local function enableLag()
    pcall(function() settings().Network.IncomingReplicationLag=1000 end)
end
local function disableLag()
    pcall(function() settings().Network.IncomingReplicationLag=0 end)
end

RunService.RenderStepped:Connect(function()
    if not CFG.autoLook then return end
    if UserInput.MouseBehavior==Enum.MouseBehavior.LockCenter then return end
    local me=getHRP(); if not me then return end
    local target=nearest(CFG.autoLookRange,true)
    if target and target.Character then
        local trp=target.Character:FindFirstChild("HumanoidRootPart")
        if trp then
            local dir=(trp.Position-me.Position)
            dir=Vector3.new(dir.X,0,dir.Z).Unit
            me.CFrame=CFrame.new(me.Position,me.Position+dir)
        end
    end
end)

-- ============================================================
-- [15] ESP + NAMETAG
-- ============================================================
local function espCleanup()
    for _,l in ipairs(Cache.espLines or {}) do pcall(function() l:Remove() end) end
    for _,q in ipairs(Cache.espQuads or {}) do pcall(function() q:Remove() end) end
    Cache.espLines={}
    Cache.espQuads={}
end
local function espRender()
    espCleanup()
    if not CFG.esp then return end
    local me=getHRP(); if not me then return end
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and alive(p) then
            local hrp=p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d=(Camera.CFrame.Position-hrp.Position).Magnitude
                if d<=500 then
                    local cf=hrp.CFrame
                    local sz=Vector3.new(3,5,3)
                    local half=sz/2
                    local corners={}
                    for _,x in ipairs({-1,1}) do
                        for _,y in ipairs({-1,1}) do
                            for _,z in ipairs({-1,1}) do
                                table.insert(corners,(cf*CFrame.new(half*Vector3.new(x,y,z))).Position)
                            end
                        end
                    end
                    local function line(a,b)
                        local av,av2=Camera:WorldToViewportPoint(a)
                        local bv,bv2=Camera:WorldToViewportPoint(b)
                        if av2 and bv2 then
                            local l=Drawing.new("Line")
                            l.From=Vector2.new(av.X,av.Y)
                            l.To=Vector2.new(bv.X,bv.Y)
                            l.Color=CFG.espColor
                            l.Thickness=1
                            l.Transparency=1
                            l.Visible=true
                            table.insert(Cache.espLines,l)
                        end
                    end
                    line(corners[1],corners[2]); line(corners[2],corners[4]); line(corners[4],corners[3]); line(corners[3],corners[1])
                    line(corners[5],corners[6]); line(corners[6],corners[8]); line(corners[8],corners[7]); line(corners[7],corners[5])
                    line(corners[1],corners[5]); line(corners[2],corners[6]); line(corners[3],corners[7]); line(corners[4],corners[8])
                    local top=Camera:WorldToViewportPoint((cf*CFrame.new(0,3,0)).Position)
                    if top.Z and top.Z>0 then
                        local txt=Drawing.new("Text")
                        txt.Text=p.Name..(CFG.espDistance and string.format(" [%d]",math.floor(d)) or "")
                        txt.Color=CFG.espColor
                        txt.Size=12
                        txt.Center=true
                        txt.Outline=true
                        txt.OutlineColor=Color3.new(0,0,0)
                        txt.Visible=true
                        txt.Position=Vector2.new(top.X,top.Y-10)
                        table.insert(Cache.espQuads,txt)
                    end
                end
            end
        end
    end
end
RunService.RenderStepped:Connect(espRender)

local function nametagApply()
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            local head=p.Character:FindFirstChild("Head")
            if head then
                if not Cache.nametagBillboards[p] then
                    local bb=Instance.new("BillboardGui",head)
                    bb.Name="V62NT"
                    bb.Size=UDim2.fromOffset(200,50)
                    bb.StudsOffset=Vector3.new(0,2.5,0)
                    bb.AlwaysOnTop=true
                    bb.Adornee=head
                    local lbl=Instance.new("TextLabel",bb)
                    lbl.Size=UDim2.new(1,0,1,0)
                    lbl.BackgroundTransparency=1
                    lbl.Font=T.fontBold
                    lbl.TextSize=14
                    lbl.TextColor3=CFG.nametagColor
                    lbl.TextStrokeTransparency=0.4
                    lbl.TextStrokeColor3=Color3.new(0,0,0)
                    lbl.Text=p.Name
                    lbl.Name="Tag"
                    Cache.nametagBillboards[p]=bb
                else
                    local tag=Cache.nametagBillboards[p]:FindFirstChild("Tag")
                    if tag then tag.TextColor3=CFG.nametagColor end
                end
            end
        end
    end
end
RunService.Heartbeat:Connect(function()
    if CFG.nametagMod then nametagApply() end
end)

-- ============================================================
-- [16] NOTIFICATIONS
-- ============================================================
local Notify={gui=nil}
local function notify(title,text,kind)
    kind=kind or "info"
    if not Notify.gui then
        local parent=getGuiParent()
        Notify.gui=mk("ScreenGui",{Name="V62Notify",ResetOnSpawn=false,DisplayOrder=95,
            ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Parent=parent})
        local holder=mk("Frame",{Name="Holder",Size=UDim2.new(0,310,1,0),
            Position=UDim2.new(1,-10,0,0),AnchorPoint=Vector2.new(1,0),
            BackgroundTransparency=1,Parent=Notify.gui})
        mk("UIListLayout",{Padding=UDim.new(0,6),VerticalAlignment=Enum.VerticalAlignment.Top,
            HorizontalAlignment=Enum.HorizontalAlignment.Right,
            SortOrder=Enum.SortOrder.LayoutOrder,Parent=holder})
        Notify.holder=holder
    end
    local accent=(kind=="success" and T.success) or (kind=="error" and T.danger) or (kind=="warn" and T.warning) or T.accent
    local card=mk("Frame",{Size=UDim2.new(1,0,0,56),Position=UDim2.new(1,60,0,0),
        BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.1,BorderSizePixel=0,ClipsDescendants=true,Parent=Notify.holder})
    corner(card,UDim.new(0,10))
    strokeOf(card,T.stroke,1,0.15)
    mk("Frame",{Size=UDim2.new(0,4,1,-12),Position=UDim2.new(0,4,0,6),BackgroundColor3=accent,BorderSizePixel=0,Parent=card})
    corner(card:FindFirstChildWhichIsA("Frame"),UDim.new(1,0))
    mk("TextLabel",{Text=title,Font=T.fontBold,TextSize=11,TextColor3=T.text,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Position=UDim2.new(0,16,0,8),Size=UDim2.new(1,-22,0,16),Parent=card})
    mk("TextLabel",{Text=text,Font=T.fontMed,TextSize=10,TextColor3=T.textDim,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Position=UDim2.new(0,16,0,26),Size=UDim2.new(1,-22,0,14),
        TextTruncate=Enum.TextTruncate.AtEnd,Parent=card})
    local bar=mk("Frame",{Size=UDim2.new(1,0,0,2),Position=UDim2.new(0,0,1,-2),
        BackgroundColor3=accent,BorderSizePixel=0,Parent=card})
    tw(card,{Position=UDim2.new(0,0,0,0)},T.twMed)
    tw(bar,{Size=UDim2.new(0,0,0,2)},TweenInfo.new(3,Enum.EasingStyle.Linear))
    task.delay(3,function()
        tw(card,{Position=UDim2.new(1,60,0,0)},T.twMed)
        task.wait(0.24)
        card:Destroy()
    end)
end

local killSFX=Instance.new("Sound",SoundService)
killSFX.Name="V62KillSFX"
killSFX.SoundId=CFG.killSFXId
killSFX.Volume=CFG.killSFXVol

local musicSFX=Instance.new("Sound",SoundService)
musicSFX.Name="V62Music"
musicSFX.SoundId=CFG.musicId
musicSFX.Volume=CFG.musicVol
musicSFX.Looped=true

-- ============================================================
-- [17] WATERMARK
-- ============================================================
do
    local wm=mk("ScreenGui",{Name="V62WM",ResetOnSpawn=false,DisplayOrder=100,Parent=getGuiParent()})
    local f=mk("Frame",{Size=UDim2.fromOffset(280,34),Position=UDim2.new(0,18,0,18),
        BackgroundColor3=T.bgPanel2,BackgroundTransparency=0.15,BorderSizePixel=0,Visible=CFG.showWatermark,Parent=wm})
    corner(f,UDim.new(0,8))
    strokeOf(f,T.accent,1,0.25)
    local dot=mk("Frame",{Size=UDim2.fromOffset(8,8),Position=UDim2.new(0,12,0.5,0),
        AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=T.success,BorderSizePixel=0,Parent=f})
    corner(dot,UDim.new(1,0))
    mk("TextLabel",{Text="ASTRO HUB · "..GAME,Font=T.fontBold,TextSize=10,TextColor3=T.accent,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.new(0,26,0,0),Size=UDim2.new(0.5,-26,1,0),Parent=f})
    local stat=mk("TextLabel",{Text="K:0 D:0",Font=T.fontMed,TextSize=10,TextColor3=T.text,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Right,
        Size=UDim2.new(0.5,-14,1,0),Position=UDim2.new(0.5,0,0,0),Parent=f})
    local fps=mk("TextLabel",{Text="--fps",Font=T.fontMono,TextSize=9,TextColor3=T.textDim,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Right,
        Size=UDim2.fromOffset(40,34),Position=UDim2.new(1,-44,0,0),Parent=f})
    local drag,ds,sp=false,nil,nil
    f.InputBegan:Connect(function(i) if isPrimary(i) then drag,ds,sp=true,i.Position,f.Position end end)
    UserInput.InputChanged:Connect(function(i)
        if drag and isDrag(i) then
            local d=i.Position-ds
            f.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
        end
    end)
    UserInput.InputEnded:Connect(function(i) if isPrimary(i) then drag=false end end)
    local frames,last=0,tick()
    RunService.RenderStepped:Connect(function()
        frames=frames+1
        if tick()-last>=1 then fps.Text=frames.."fps"; frames,last=0,tick() end
        if CFG.showSessionStats then
            stat.Text=string.format("K:%d D:%d",Session.kills,Session.deaths)
        else
            stat.Text="PREMIUM"
        end
    end)
    Cache.watermarkFrame=f

    local arrayGui=mk("ScreenGui",{Name="V62ArrayList",ResetOnSpawn=false,DisplayOrder=101,Parent=getGuiParent()})
    local array=mk("Frame",{Name="ArrayList",Size=UDim2.fromOffset(220,0),
        Position=UDim2.new(1,-18,0,18),AnchorPoint=Vector2.new(1,0),
        AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=T.bgPanel2,
        BackgroundTransparency=0.18,BorderSizePixel=0,Visible=CFG.showArrayList,Parent=arrayGui})
    corner(array,UDim.new(0,8))
    strokeOf(array,T.accent,1,0.25)
    pad(array,8)
    local layout=mk("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=array})
    local header=mk("TextLabel",{Text="ACTIVE · ARRAY LIST",Font=T.fontBold,TextSize=10,
        TextColor3=T.accent,BackgroundTransparency=1,Size=UDim2.new(1,0,0,16),
        TextXAlignment=Enum.TextXAlignment.Right,Parent=array})
    Cache.arrayListFrame=array
    Cache.refreshArrayList=function()
        for _,child in ipairs(array:GetChildren()) do
            if child:IsA("TextLabel") and child~=header then child:Destroy() end
        end
        local names={}
        for name,enabled in pairs(Cache.activeFeatures or {}) do
            if enabled then table.insert(names,name) end
        end
        table.sort(names)
        for _,name in ipairs(names) do
            mk("TextLabel",{Text="• "..name,Font=T.fontMed,TextSize=10,
                TextColor3=T.text,BackgroundTransparency=1,Size=UDim2.new(1,0,0,14),
                TextXAlignment=Enum.TextXAlignment.Right,TextTruncate=Enum.TextTruncate.AtEnd,Parent=array})
        end
    end
    Cache.refreshArrayList()
end

-- ============================================================
-- [18] UTILS
-- ============================================================
local function rejoin()
    pcall(function() TeleportService:Teleport(game.PlaceId,LP) end)
    notify("Server","Rejoining...","info")
end
local function joinSmallest()
    local ok,l=pcall(function() return TeleportService:GetServerListAsync(game.PlaceId) end)
    if not ok or not l then notify("Server","Failed","error"); return end
    local best,bn=nil,math.huge
    for _,s in ipairs(l) do
        if s.Playing<bn then best,bn=s,s.Playing end
    end
    if best then
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId,best.Id,LP) end)
        notify("Server","Smallest ("..bn..")","info")
    end
end
local function joinBestPing()
    local ok,r=pcall(function()
        local url=string.format("https://games.roblox.com/v1/games/%d/servers/Public?limit=100",game.PlaceId)
        return HttpService:JSONDecode(game:HttpGet(url))
    end)
    if not ok or not r or not r.data then notify("Server","Failed","error"); return end
    local best=nil
    for _,s in ipairs(r.data) do
        if s.maxPlayers>s.playing then
            if not best or s.ping<best.ping then best=s end
        end
    end
    if best then
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId,best.id,LP) end)
        notify("Server","Best ping "..best.ping,"info")
    end
end
local function openCase(name,count)
    count=math.clamp(tonumber(count) or 1,1,50)
    local cr=Remotes and Remotes:FindFirstChild("Case")
    local folder=RS:FindFirstChild("Cases")
    if not cr or not folder then notify("Case","Missing","error"); return end
    local obj=folder:FindFirstChild(name)
    if not obj then notify("Case","Not found","error"); return end
    for _=1,count do
        pcall(function() cr:FireServer(obj) end)
        task.wait(0.15)
    end
    notify("Case",count.."x "..name,"success")
end
local function removeBankWalls()
    local bw=WS:FindFirstChild("BankWalls")
    if bw then bw:Destroy(); notify("Bank","Removed","success")
    else notify("Bank","Not found","warn") end
end
local function goOutside()
    if Grass then
        local me=getHRP()
        if me then me.CFrame=CFrame.new(Grass.Position+Vector3.new(0,5,0)) end
    end
end
local function autoEquipBest()
    local stats=LP:FindFirstChild("PlayerStats")
    local swords=stats and stats:FindFirstChild("PlayerSwords")
    if not swords then return end
    local function val(s)
        for _,k in ipairs({"Damage","Rarity","Tier","Power","Level"}) do
            local v=s:FindFirstChild(k)
            if v and (v:IsA("NumberValue") or v:IsA("IntValue")) then return v.Value end
        end
        local a=s:GetAttribute("Damage") or s:GetAttribute("Rarity")
        if a then return tonumber(a) or 0 end
        return 0
    end
    local best,bv=nil,-1
    for _,s in ipairs(swords:GetChildren()) do
        local v=val(s)
        if v>bv then best,bv=s,v end
    end
    if best then
        local h=getHum(); if not h then return end
        local bp=LP:FindFirstChild("Backpack"); if not bp then return end
        local c=best:Clone()
        c.Parent=bp
        task.wait(0.05)
        pcall(function() h:EquipTool(c) end)
        notify("Sword","Equipped: "..best.Name,"success")
    end
end
local function addSword(name)
    if not name or name=="" then notify("Sword","Enter name","warn"); return end
    local stats=LP:FindFirstChild("PlayerStats")
    local swords=stats and stats:FindFirstChild("PlayerSwords")
    if not swords then notify("Sword","No PlayerSwords","error"); return end
    local def=swords:FindFirstChild("Default Sword")
    if not def then notify("Sword","No Default","error"); return end
    local c=def:Clone()
    c.Name=name
    c.Parent=swords
    notify("Sword","Added: "..name,"success")
end
local function giveAllSwords()
    local assets=RS:FindFirstChild("Assets")
    local swordsFolder=assets and assets:FindFirstChild("Swords")
    if not swordsFolder then notify("Swords","Assets.Swords missing","error"); return end
    local ps=LP:FindFirstChild("PlayerStats")
    local owned=ps and ps:FindFirstChild("PlayerSwords")
    if not owned then notify("Swords","PlayerSwords missing","error"); return end
    local n=0
    for _,s in ipairs(swordsFolder:GetChildren()) do
        if not owned:FindFirstChild(s.Name) then
            local bv=Instance.new("BoolValue",owned)
            bv.Name=s.Name
            bv.Value=true
            n=n+1
        end
    end
    notify("Swords","Gave "..n.." sword(s)","success")
end
local function spoofStat(name,val)
    local s=LP:FindFirstChild("PlayerStats")
    local st=s and s:FindFirstChild(name)
    if st then st.Value=val end
end

-- ============================================================
-- [19] BUILD UI — all tabs with English descriptions
-- ============================================================
Menu.build()

-- REACH tab
do
    local t=makeTab("Reach")
    makeDivider(t,"Reach")
    makeToggle(t,"Enable Reach",CFG.reach,function(v)
        CFG.reach=v
        if v then Combat.enableReach() else Combat.disableReach() end
    end,"Main switch. Turns on all selected reach methods below.")
    makeSlider(t,"Reach Radius",1,30,CFG.reachSize,function(v)
        CFG.reachSize=v
    end,"Size in studs. Higher = hits from further. 8 is subtle, 15+ is blatant.")
    makeDropdown(t,"Reach Type",{"Box","Linear","Wide"},function(v)
        CFG.reachType=v
    end,"Shape of the reach hitbox. Box = sphere, Linear = forward, Wide = sideways.")
    makeDivider(t,"Reach Methods")
    makeToggle(t,"Spoof Method",CFG.reachMethodSpoof,function(v)
        CFG.reachMethodSpoof=v
        if CFG.reach then Combat.enableReach() end
    end,"Spoofs weapon.Size to reach vector. Works on STFO. First-write-wins.")
    makeToggle(t,"Hitbox Extender",CFG.reachMethodHitbox,function(v)
        CFG.reachMethodHitbox=v
        if CFG.reach then Combat.enableReach() end
    end,"Expands enemy HumanoidRootPart to reach size. Server-side hit detection sees the bigger box.")
    makeSlider(t,"Hitbox Range",1,10,CFG.hitboxEnemyRange,function(v)
        CFG.hitboxEnemyRange=v
    end,"Enemy root box size. 3 = subtle, 6+ = kills through walls.")
    makeToggle(t,"CFrame Limb Steal",CFG.reachMethodCFrame,function(v)
        CFG.reachMethodCFrame=v
        if CFG.reach then Combat.enableReach() end
    end,"Closet-style. Steals enemy limbs into your weapon for a frame, fires FTI, resets. Works on both games.")
    makeDivider(t,"Damage")
    makeToggle(t,"Damage Amplification",CFG.damageAmp,function(v)
        CFG.damageAmp=v
        if CFG.reach then Combat.enableReach() end
    end,"Multi-hit through the same weapon box. Increases damage per swing by ~2-3x.")
    makeDivider(t,"Visuals")
    makeToggle(t,"View Hitbox",CFG.viewHitbox,function(v)
        CFG.viewHitbox=v
        local hb=getWeaponPart()
        if not hb then return end
        if v then
            if Cache.visBox then Cache.visBox:Destroy() end
            local box=Instance.new("SelectionBox",hb)
            box.Adornee=hb
            box.Color3=CFG.reachColor
            box.LineThickness=0.02
            box.Name="V62HB"
            Cache.visBox=box
        elseif Cache.visBox then
            Cache.visBox:Destroy()
            Cache.visBox=nil
        end
    end,"Draws a box around your weapon showing the active reach hitbox.")
    makeToggle(t,"View Enemy Roots",CFG.viewRoots,function(v)
        CFG.viewRoots=v
        if not v then
            for hrp,box in pairs(Cache.visRoots) do
                if box and box.Parent then box:Destroy() end
            end
            Cache.visRoots={}
        end
    end,"Draws a box around every enemy HRP so you can see the hitbox extender in action.")
    makeColorpicker(t,"Reach Color",CFG.reachColor,function(c)
        CFG.reachColor=c
        if Cache.visBox then Cache.visBox.Color3=c end
    end,"Color of hitbox / root overlays.")
end

-- COMBAT tab
do
    local t=makeTab("Combat")
    makeDivider(t,"Kill Aura")
    makeToggle(t,"Kill Aura",CFG.killAura,function(v)
        CFG.killAura=v
        if v then startKillAura() else stopKillAura() end
    end,"Hits every enemy within range every frame. Highly visible.")
    makeSlider(t,"Aura Range",5,40,CFG.killAuraRange,function(v) CFG.killAuraRange=v end,"Radius in studs.")
    makeDivider(t,"Auto Kill")
    makeToggle(t,"Auto Kill",CFG.autoKill,function(v)
        CFG.autoKill=v
        if v then startAutoKill() else stopAutoKill() end
    end,"Flies to nearest enemy and kills them automatically.")
    makeSlider(t,"Kill Range",5,100,CFG.autoKillRange,function(v) CFG.autoKillRange=v end,"Detection radius.")
    makeDivider(t,"Auto Actions")
    makeToggle(t,"Auto Hit",CFG.autoHit,function(v) CFG.autoHit=v end,"Fires weapon when enemy is within hit range.")
    makeSlider(t,"Hit Range",5,40,CFG.autoHitRange,function(v) CFG.autoHitRange=v end,"Distance to trigger auto hit.")
    makeToggle(t,"Auto Jump",CFG.autoJump,function(v) CFG.autoJump=v end,"Jumps to enemies above you.")
    makeSlider(t,"Jump Range",3,30,CFG.autoJumpRange,function(v) CFG.autoJumpRange=v end,"Vertical detection.")
    makeToggle(t,"Auto Look",CFG.autoLook,function(v) CFG.autoLook=v end,"Snaps character direction toward nearest enemy.")
    makeSlider(t,"Look Range",5,100,CFG.autoLookRange,function(v) CFG.autoLookRange=v end,"Radius to trigger.")
    makeDivider(t,"Lock On")
    makeToggle(t,"Lock On",CFG.lockOn,function(v) CFG.lockOn=v end,"Camera-less aimbot. Keeps your body facing target.")
    makeDropdown(t,"Lock Mode",{"Torso","HumanoidRootPart","LeftHand","RightHand","Strafe","Flight"},function(v) CFG.lockOnMode=v end,"Body part to aim at. Flight = keeps you airborne near target.")
    makeToggle(t,"Prediction",CFG.pred,function(v) CFG.pred=v end,"Leads target by velocity. Useful for fast players.")
    makeSlider(t,"Pred x100",1,50,math.floor(CFG.predOff*100),function(v) CFG.predOff=v/100 end,"Prediction strength * 100.")
    makeDivider(t,"Flick")
    makeToggle(t,"Flick",CFG.flick,function(v)
        CFG.flick=v
        if v then startFlick() else stopFlick() end
    end,"Rapidly rotates character to break server hit validation.")
    makeSlider(t,"Flick Angle",5,60,CFG.flickAngle,function(v) CFG.flickAngle=v end,"Rotation amplitude.")
    makeSlider(t,"Flick Speed",1,30,CFG.flickSpeed,function(v) CFG.flickSpeed=v end,"Oscillation rate.")
    makeDivider(t,"Attack Spam")
    makeToggle(t,"Auto Clicker",CFG.autoClicker,function(v) CFG.autoClicker=v end,"Activates weapon every frame.")
    makeToggle(t,"Sword Spam",CFG.swordSpam,function(v) CFG.swordSpam=v end,"Same as auto clicker but specifically for swords.")
    makeToggle(t,"Auto Equip Best Sword",CFG.autoEquip,function(v)
        CFG.autoEquip=v
        if v then autoEquipBest() end
    end,"Equips the highest-damage sword in your inventory.")
    makeDivider(t,"Anti (no tank)")
    makeLabel(t,"Tank removed — detected by STFO anti-cheat.")
    makeToggle(t,"Anti-Fling Active",CFG.antiFlingActive,function(v) CFG.antiFlingActive=v end,"Anchors you when velocity spikes. Stops fling scripts.")
    makeToggle(t,"Anti-Fling Passive",CFG.antiFlingPassive,function(v) CFG.antiFlingPassive=v end,"Disables collision on enemy parts near you.")
    makeToggle(t,"Anti-Void",CFG.antiVoid,function(v) CFG.antiVoid=v end,"Teleports you back when you fall below the map.")
    makeToggle(t,"Anti-Ragdoll",CFG.antiRagdoll,function(v) CFG.antiRagdoll=v end,"Blocks ragdoll and falldown states.")
end

-- TP & BAN tab
do
    local t=makeTab("TP & Ban")
    makeDivider(t,"TP Kill")
    makeToggle(t,"TP Kill Nearest",CFG.tpKill,function(v)
        CFG.tpKill=v
        if v then startTPKill(nil,CFG.tpKillRange) end
        if not v and Cache.tpConn then Cache.tpConn:Disconnect(); Cache.tpConn=nil end
    end,"Teleports to nearest enemy and kills.")
    makeSlider(t,"TP Range",5,60,CFG.tpKillRange,function(v) CFG.tpKillRange=v end,"Range in studs.")
    makeToggle(t,"TP Prediction",CFG.tpKillPred,function(v) CFG.tpKillPred=v end,"Leads target by velocity.")
    makeSlider(t,"Velocity Cap",10,60,CFG.tpKillCap,function(v) CFG.tpKillCap=v end,"Max teleport distance per frame.")
    local names={}
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP then table.insert(names,p.Name) end
    end
    makeDropdown(t,"Target",names,function(v) CFG.tpKillTarget=v end,"Lock to a specific player.")
    makeButton(t,"TP Kill Selected",function()
        if CFG.tpKillTarget then
            CFG.tpKill=true
            startTPKill(CFG.tpKillTarget,CFG.tpKillRange)
            notify("TP","Target: "..CFG.tpKillTarget,"success")
        else
            notify("TP","No target","warn")
        end
    end,"Starts TP kill on the selected player.")
    makeToggle(t,"UG TP Kill",CFG.ugTPKill,function(v)
        CFG.ugTPKill=v
        if v then startUGTP(CFG.ugTPRange) end
        if not v and Cache.ugTpConn then Cache.ugTpConn:Disconnect(); Cache.ugTpConn=nil end
    end,"Teleports underneath the grass to hit through walls.")
    makeSlider(t,"UG Range",5,60,CFG.ugTPRange,function(v) CFG.ugTPRange=v end,"Radius.")
    makeDivider(t,"Auto Snipe")
    makeToggle(t,"Auto Snipe",CFG.snipe,function(v)
        CFG.snipe=v
        if v then startSnipe(nil) end
        if not v and Cache.snipeConn then Cache.snipeConn:Disconnect(); Cache.snipeConn=nil end
    end,"Teleports behind enemy and swings.")
    makeDropdown(t,"Snipe Target",names,function(v) CFG.snipeTarget=v end,"Force a specific target.")
    makeButton(t,"Snipe Selected",function()
        if CFG.snipeTarget then
            CFG.snipe=true
            startSnipe(CFG.snipeTarget)
            notify("Snipe","Target: "..CFG.snipeTarget,"success")
        else
            notify("Snipe","No target","warn")
        end
    end,"Snipe a specific player.")
    makeSlider(t,"Snipe Max Dist",10,60,CFG.snipeMaxDist,function(v) CFG.snipeMaxDist=v end,"Detection radius.")
    makeSlider(t,"Min Time Filter",0,100000,CFG.snipeMinTime,function(v) CFG.snipeMinTime=v end,"Skip players with Time below this.")
    makeDivider(t,"SYM BAN")
    makeToggle(t,"Sym Ban",CFG.symBan,function(v)
        CFG.symBan=v
        if v then startSymBan() else stopSymBan() end
    end,"Reflects enemy weapon touches back at them. May backfire.")
    makeDropdown(t,"Sym Ban Mode",{"Nearest","All"},function(v) CFG.symBanMode=v end,"Nearest = only closest enemy. All = everyone in range.")
    makeSlider(t,"Sym Ban Range",5,60,CFG.symBanRange,function(v) CFG.symBanRange=v end,"Radius.")
    makeLabel(t,"Uses enemy handle via FTI. May backfire.")
end

-- FARMS tab
do
    local t=makeTab("Farms")
    makeDivider(t,"Collectors")
    makeToggle(t,"Auto Farm Orbs",CFG.farmOrbs,function(v) CFG.farmOrbs=v end,"Tweens to nearest orb repeatedly.")
    makeSlider(t,"Orb Value Filter",0,500,CFG.orbFilter,function(v) CFG.orbFilter=v end,"Skip orbs with Time value below this.")
    makeToggle(t,"Auto Farm Lucky Blocks",CFG.farmLuckyBlocks,function(v) CFG.farmLuckyBlocks=v end,"Tweens to nearest LB. Returns to safe when none left.")
    makeToggle(t,"Highlight Lucky Blocks",CFG.lbHighlight,function(v) CFG.lbHighlight=v end,"ESP through walls.")
    makeToggle(t,"Auto Farm Zones",CFG.farmZones,function(v) CFG.farmZones=v end,"Sits in the highest zone available.")
    makeToggle(t,"Auto Farm KOTH",CFG.farmKOTH,function(v) CFG.farmKOTH=v end,"Circles KOTH center and auto-swings.")
    makeToggle(t,"KOTH Guard",CFG.kothGuard,function(v) CFG.kothGuard=v end,"Returns to KOTH if you drift too far.")
    makeToggle(t,"Increase Orb Hitbox",CFG.orbHitbox,function(v)
        CFG.orbHitbox=v
        setOrbHitbox(v)
    end,"Multiplies orb size by 4 for easier collection.")
    makeSlider(t,"Tween Speed",5,40,CFG.tweenSpeed,function(v) CFG.tweenSpeed=v end,"Higher = faster movement to targets.")
    makeDivider(t,"Bank")
    makeToggle(t,"Auto Deposit Time",CFG.autoDeposit,function(v) CFG.autoDeposit=v end,"Deposits Time whenever you're in the safe zone.")
    makeToggle(t,"Withdraw Time (loop)",CFG.withdrawTime,function(v)
        CFG.withdrawTime=v
        if v then task.spawn(function() while CFG.withdrawTime do BankWithdraw(); task.wait(1) end end) end
    end,"Withdraws Time every second.")
    makeButton(t,"Deposit Now",BankDeposit,"Manual deposit.")
    makeButton(t,"Withdraw All",BankWithdraw,"Manual withdraw.")
    makeButton(t,"Remove Bank Walls",removeBankWalls,"Destroys BankWalls instance. Server may not care.")
    makeButton(t,"Go Outside",goOutside,"Teleports past the safe zone to grass.")
end

-- Remotes tab
do
    local t=makeTab("Remotes")
    makeDivider(t,"Direct")
    makeToggle(t,"Direct Orb Collect",CFG.orbDirect,function(v)
        CFG.orbDirect=v
        if v then OrbDirect() end
    end,"Calls CollectOrb on every orb directly. Bypasses touch detection.")
    makeButton(t,"Sword Effect Spam (5s)",function()
        task.spawn(function()
            local endT=tick()+5
            while tick()<endT do SwordEffect(); task.wait(0.1) end
        end)
    end,"Fires SwordEffect every 0.1s for 5 seconds.")
    makeButton(t,"Break Nearest Handle",HandleBreak,"Fires HandleBreak on nearest enemy.")
    makeDivider(t,"Ping")
    makeToggle(t,"Ping Modifier",CFG.pingSpoof,function(v)
        CFG.pingSpoof=v
        if v then PingMod() end
    end,"Fakes your ping value. Client-side only.")
    makeSlider(t,"Ping Value",0,500,CFG.pingValue,function(v) CFG.pingValue=v end,"Fake ping in ms.")
end

-- PLAYER tab
do
    local t=makeTab("Player")
    makeDivider(t,"Movement")
    makeToggle(t,"Walkspeed",CFG.walkspeed,function(v)
        CFG.walkspeed=v
        applyWS(v and CFG.walkspeedVal or 16)
    end,"Overrides WalkSpeed. Values above 24 will lagback on most games.")
    makeSlider(t,"WS Value",16,60,CFG.walkspeedVal,function(v)
        CFG.walkspeedVal=v
        if CFG.walkspeed then applyWS(v) end
    end,"WalkSpeed amount.")
    makeToggle(t,"Jump Power",CFG.jumpPower,function(v)
        CFG.jumpPower=v
        applyJP(v and CFG.jumpPowerVal or 50)
    end,"Overrides JumpPower.")
    makeSlider(t,"JP Value",50,150,CFG.jumpPowerVal,function(v)
        CFG.jumpPowerVal=v
        if CFG.jumpPower then applyJP(v) end
    end,"JumpPower amount.")
    makeToggle(t,"Noclip",CFG.noclip,function(v) CFG.noclip=v end,"Disables collision on all your parts every frame.")
    makeToggle(t,"Feather Falling",CFG.featherFall,function(v) CFG.featherFall=v end,"Reduces fall speed.")
    makeSlider(t,"Feather x100",1,100,math.floor(CFG.featherMult*100),function(v) CFG.featherMult=v/100 end,"Fall speed multiplier * 100.")
    makeDivider(t,"Character")
    makeToggle(t,"Freeze",CFG.freeze,function(v)
        CFG.freeze=v
        local me=getHRP()
        if me then me.Anchored=v end
    end,"Anchors your root part.")
    makeToggle(t,"Spin",CFG.spin,function(v) CFG.spin=v end,"Constant Y-axis rotation.")
    makeSlider(t,"Spin Speed",5,200,CFG.spinSpeed,function(v) CFG.spinSpeed=v end,"Degrees per frame.")
    makeToggle(t,"Hip Height",CFG.hipHeight,function(v)
        CFG.hipHeight=v
        local h=getHum()
        if h then h.HipHeight=v and CFG.hipHeightVal or 0 end
    end,"Raises character visually.")
    makeSlider(t,"HH Val",0,20,CFG.hipHeightVal,function(v)
        CFG.hipHeightVal=v
        local h=getHum()
        if h and CFG.hipHeight then h.HipHeight=v end
    end,"HipHeight offset.")
    makeToggle(t,"SitWalk",CFG.sitWalk,function(v)
        CFG.sitWalk=v
        if not v then Cache.sitWalkApplied=false end
    end,"Replaces idle/walk/run/jump anims with sit.")
    makeToggle(t,"Reduce Hitbox",CFG.reduceHitbox,function(v) CFG.reduceHitbox=v end,"Shrinks your HRP to 0.5. Makes you harder to hit.")
    makeDivider(t,"Exploits")
    makeToggle(t,"Invisible",CFG.invisible,function(v)
        CFG.invisible=v
        setInvisible(v)
    end,"Uses setfflag to desync your character. Blatant.")
    makeToggle(t,"God Mode",CFG.godMode,function(v)
        CFG.godMode=v
        if v then enableGod() end
    end,"Sets MaxHealth to infinity. Server may reject.")
    makeToggle(t,"Lag Switch",CFG.lagSwitch,function(v)
        CFG.lagSwitch=v
        if v then enableLag() else disableLag() end
    end,"Sets IncomingReplicationLag to 1000.")
end

-- CAMERA tab
do
    local t=makeTab("Camera")
    makeToggle(t,"Spectate",CFG.spectate,function(v) CFG.spectate=v end,"Attaches camera to a player.")
    makeTextbox(t,"Spectate Name","",function(v) CFG.spectateName=v end,"Partial name match. First hit wins.")
    makeSlider(t,"FOV",40,120,CFG.fov,function(v) CFG.fov=v end,"Field of view.")
    makeToggle(t,"Sniper FOV (RMB)",CFG.sniperFOV,function(v) CFG.sniperFOV=v end,"Zooms FOV when right mouse is held.")
end

-- VISUALS tab
do
    local t=makeTab("Visuals")
    makeToggle(t,"Player ESP (Drawing)",CFG.esp,function(v) CFG.esp=v end,"Box + name + distance overlay.")
    makeToggle(t,"Show Distance",CFG.espDistance,function(v) CFG.espDistance=v end,"Adds distance in studs.")
    makeColorpicker(t,"ESP Color",CFG.espColor,function(c) CFG.espColor=c end,"ESP box color.")
    makeToggle(t,"Safe Zone Visualizer",CFG.safeZoneVis,function(v) CFG.safeZoneVis=v end,"Sphere around safe zone center.")
    makeColorpicker(t,"Safe Zone Color",CFG.safeZoneColor,function(c)
        CFG.safeZoneColor=c
        if Cache.safeVisSphere then Cache.safeVisSphere.Color3=c end
    end,"Safe zone sphere color.")
    makeToggle(t,"Combat Log",CFG.combatLog,function(v)
        CFG.combatLog=v
        if Cache.logFrame then Cache.logFrame.Visible=v end
    end,"Shows a log of recent kills in the bottom left.")
    makeToggle(t,"Hitmarker",CFG.hitmarker,function(v) CFG.hitmarker=v end,"Crosshair flash on kill.")
    makeToggle(t,"Nametag Mod",CFG.nametagMod,function(v) CFG.nametagMod=v end,"Replaces enemy nametags with a BillboardGui.")
    makeColorpicker(t,"Nametag Color",CFG.nametagColor,function(c) CFG.nametagColor=c end,"Nametag text color.")
    makeToggle(t,"Show Session Stats",CFG.showSessionStats,function(v) CFG.showSessionStats=v end,"Shows K:D in watermark and status bar.")
end

-- SPOOFERS tab
do
    local t=makeTab("Spoofers")
    local function addSpoofer(key,name,display)
        makeToggle(t,display,CFG[key.."Spoof"] or false,function(v)
            CFG[key.."Spoof"]=v
            if v then spoofStat(name,CFG[key.."Val"] or 0) end
        end,"Writes this stat locally. Not server-verified.")
        makeTextbox(t,display.." Value","",function(txt)
            local n=tonumber(txt)
            if n then CFG[key.."Val"]=n end
        end,"Value to write.")
    end
    addSpoofer("time","Time","Time")
    addSpoofer("killstreak","Killstreak","Killstreak")
    addSpoofer("bankBalance","BankBalance","Bank")
    addSpoofer("bestTime","BestTime","Best Time")
    addSpoofer("deaths","Deaths","Deaths")
    addSpoofer("gold","Gold","Gold")
    addSpoofer("keys","Keys","Keys")
    addSpoofer("kills","Kills","Kills")
end

-- SOUNDS tab
do
    local t=makeTab("Sounds")
    makeToggle(t,"Enable Kill SFX",CFG.killSFX,function(v) CFG.killSFX=v end,"Plays a sound on kill.")
    makeDropdown(t,"Kill Preset",{"Default Hit","Sword Slice","Bass Drop","8-bit Hit","Laser Zap","Punch"},function(n)
        local ids={
            ["Default Hit"]="rbxassetid://9118823103",
            ["Sword Slice"]="rbxassetid://131961136",
            ["Bass Drop"]="rbxassetid://142070127",
            ["8-bit Hit"]="rbxassetid://2750954843",
            ["Laser Zap"]="rbxassetid://1841647096",
            ["Punch"]="rbxassetid://1836248269",
        }
        if ids[n] then CFG.killSFXId=ids[n]; killSFX.SoundId=ids[n] end
    end,"Preset sound IDs.")
    makeTextbox(t,"Custom SFX ID","",function(txt)
        local n=txt:match("%d+")
        if n then CFG.killSFXId="rbxassetid://"..n; killSFX.SoundId=CFG.killSFXId end
    end,"Paste a Roblox sound ID.")
    makeSlider(t,"SFX Volume x100",0,100,math.floor(CFG.killSFXVol*100),function(v)
        CFG.killSFXVol=v/100
        killSFX.Volume=CFG.killSFXVol
    end,"Volume 0-100.")
    makeButton(t,"Test Kill SFX",function()
        killSFX.TimePosition=0
        killSFX.Volume=CFG.killSFXVol
        killSFX:Play()
    end,"Play the current kill sound.")
end

-- MUSIC tab
do
    local t=makeTab("Music")
    makeToggle(t,"Enable Music",CFG.musicOn,function(v)
        CFG.musicOn=v
        if v then
            musicSFX.SoundId=CFG.musicId
            musicSFX.Volume=CFG.musicVol
            musicSFX.Looped=CFG.musicLoop
            musicSFX:Play()
        else
            musicSFX:Stop()
        end
    end,"Background music loop.")
    makeDropdown(t,"Preset",{"Phonk Bass","EDM Drop","8-bit Loop","Dark Ambient","Retro Arcade"},function(n)
        local ids={
            ["Phonk Bass"]="rbxassetid://1837879082",
            ["EDM Drop"]="rbxassetid://9046060815",
            ["8-bit Loop"]="rbxassetid://5292076649",
            ["Dark Ambient"]="rbxassetid://130791687",
            ["Retro Arcade"]="rbxassetid://3452262584",
        }
        if ids[n] then
            CFG.musicId=ids[n]
            musicSFX.SoundId=ids[n]
            if CFG.musicOn then musicSFX:Play() end
        end
    end,"Preset tracks.")
    makeTextbox(t,"Custom Music ID","",function(txt)
        local n=txt:match("%d+")
        if n then
            CFG.musicId="rbxassetid://"..n
            musicSFX.SoundId=CFG.musicId
            if CFG.musicOn then musicSFX:Play() end
        end
    end,"Paste a Roblox sound ID.")
    makeSlider(t,"Music Volume x100",0,100,math.floor(CFG.musicVol*100),function(v)
        CFG.musicVol=v/100
        musicSFX.Volume=CFG.musicVol
    end,"Volume 0-100.")
    makeButton(t,"Play",function()
        CFG.musicOn=true
        musicSFX.SoundId=CFG.musicId
        musicSFX.Volume=CFG.musicVol
        musicSFX:Play()
    end,"Start playing.")
    makeButton(t,"Stop",function()
        CFG.musicOn=false
        musicSFX:Stop()
    end,"Stop playing.")
end

-- SWORD & CASES tab
do
    local t=makeTab("Sword & Cases")
    makeTextbox(t,"Sword Name","",function(v) if v and v~="" then addSword(v) end end,"Clones Default Sword as a BoolValue under PlayerSwords.")
    makeButton(t,"Auto Equip Best",autoEquipBest,"Find highest-damage sword and equip it.")
    makeButton(t,"Give All Swords",giveAllSwords,"Walks ReplicatedStorage.Assets.Swords and grants every one as a BoolValue.")
    makeDivider(t,"Case Opener")
    local cases={
        "Celestial Case","Kills Case","Convictus Case","Corrupted Case","Spectral Case","Abyss Case",
        "Bliss Case","Cobalt Case","Kingslayer Case","Nebula Case","Soul Case","Infernal Case",
        "Iridescent Case","Polychrome Case","Ethereal Case","Diablo Case","Ultraviolet Case",
        "Binary Case","Ignis Case","Peacemaker Case","Red Case","Shadow Case","Verdite Case",
        "Void Case","Blaze Case","Ruby Case","Crimson Case","Radiant Case","Prism Case",
        "Frost Case","Gladiator Case","Lotus Case","Toxin Case","Enigma Case",
    }
    local sel="Kills Case"
    local cnt=1
    makeDropdown(t,"Case",cases,function(v) sel=v end,"Which case to open.")
    makeSlider(t,"Count",1,50,1,function(v) cnt=v end,"How many to open.")
    makeButton(t,"Open Case",function() openCase(sel,cnt) end,"Fires Case remote N times.")
end

-- EFFECTS tab
do
    local t=makeTab("Effects")
    makeDropdown(t,"Kill Effect",{"none","oof","amongus","laser","both"},function(n) CFG.killEffect=n end,"Screen effect played on kill.")
    makeLabel(t,"'oof' plays the classic death sound. 'amongus' plays the imposter sound.")
    makeLabel(t,"'laser' flashes red line across screen. 'both' combines all three.")
    makeDivider(t,"Auto KD")
    makeToggle(t,"Auto KD Decrease",CFG.autoKDDecrease,function(v) CFG.autoKDDecrease=v end,"Writes 0 to Kills stat continuously. Client-side only.")
end

-- PRESETS tab
do
    local t=makeTab("Presets")
    makeLabel(t,"Apply a full CFG snapshot with one click.")
    makeButton(t,"Legit",function()
        CFG.reachSize=4
        CFG.reachType="Wide"
        CFG.reachMethodSpoof=true
        CFG.reachMethodHitbox=false
        CFG.reachMethodCFrame=false
        CFG.damageAmp=false
        CFG.killAura=false
        CFG.autoKill=false
        CFG.lockOn=false
        CFG.flick=false
        if CFG.reach then Combat.enableReach() end
        notify("Preset","Legit applied","success")
    end,"Closet config. Reach 4, Wide, spoof only. Safe on most servers.")
    makeButton(t,"Rage",function()
        CFG.reachSize=15
        CFG.reachType="Box"
        CFG.reachMethodSpoof=true
        CFG.reachMethodHitbox=true
        CFG.reachMethodCFrame=false
        CFG.damageAmp=true
        CFG.killAura=true
        CFG.autoKill=true
        CFG.lockOn=true
        CFG.flick=true
        if not Cache.killAuraConn then startKillAura() end
        if not Cache.autoKillConn then startAutoKill() end
        if not Cache.flickConn then startFlick() end
        if CFG.reach then Combat.enableReach() end
        notify("Preset","Rage applied","success")
    end,"Maximum reach, killaura, autokill, lock-on, flick. Blatant.")
    makeButton(t,"Farm",function()
        CFG.reach=false
        CFG.killAura=false
        CFG.autoKill=false
        CFG.farmOrbs=true
        CFG.farmLuckyBlocks=true
        CFG.farmZones=true
        CFG.farmKOTH=false
        CFG.orbHitbox=true
        CFG.autoDeposit=true
        setOrbHitbox(true)
        if CFG.reach then Combat.disableReach() end
        notify("Preset","Farm applied","success")
    end,"Auto farm orbs/LB/zones with auto-deposit. No combat.")
    makeButton(t,"Clips",function()
        CFG.reachSize=6
        CFG.reachType="Wide"
        CFG.reachMethodSpoof=true
        CFG.reachMethodHitbox=false
        CFG.reachMethodCFrame=false
        CFG.damageAmp=false
        CFG.flick=true
        CFG.pred=true
        CFG.predOff=0.18
        CFG.lockOn=true
        CFG.lockOnMode="Torso"
        if not Cache.flickConn then startFlick() end
        if CFG.reach then Combat.enableReach() end
        notify("Preset","Clips applied","success")
    end,"Tuned for satisfying montage clips. Legit reach + flick + lock-on + prediction.")
end

-- COMMAND PALETTE tab
do
    local t=makeTab("Command Palette")
    makeLabel(t,"Ctrl+K opens a quick action palette. Type to filter.")
    local actions={
        {"Toggle Reach","reach"},
        {"Toggle Kill Aura","killaura"},
        {"Toggle Auto Kill","autokill"},
        {"Toggle ESP","esp"},
        {"Toggle Noclip","noclip"},
        {"Toggle Lock On","lockon"},
        {"Rejoin Server","rejoin"},
        {"Toggle Hitmarker","hitmarker"},
        {"Toggle Combat Log","log"},
        {"Apply Legit Preset","preset_legit"},
        {"Apply Rage Preset","preset_rage"},
        {"Apply Farm Preset","preset_farm"},
    }
    for _,a in ipairs(actions) do
        makeButton(t,a[1],function()
            local key=a[2]
            if key=="reach" then CFG.reach=not CFG.reach; if CFG.reach then Combat.enableReach() else Combat.disableReach() end
            elseif key=="killaura" then CFG.killAura=not CFG.killAura; if CFG.killAura then startKillAura() else stopKillAura() end
            elseif key=="autokill" then CFG.autoKill=not CFG.autoKill; if CFG.autoKill then startAutoKill() else stopAutoKill() end
            elseif key=="esp" then CFG.esp=not CFG.esp
            elseif key=="noclip" then CFG.noclip=not CFG.noclip
            elseif key=="lockon" then CFG.lockOn=not CFG.lockOn
            elseif key=="rejoin" then rejoin()
            elseif key=="hitmarker" then CFG.hitmarker=not CFG.hitmarker
            elseif key=="log" then CFG.combatLog=not CFG.combatLog; if Cache.logFrame then Cache.logFrame.Visible=CFG.combatLog end
            elseif key=="preset_legit" then
                CFG.reachSize=4; CFG.reachType="Wide"; CFG.reachMethodSpoof=true
                CFG.reachMethodHitbox=false; CFG.reachMethodCFrame=false; CFG.damageAmp=false
                if CFG.reach then Combat.enableReach() end
            elseif key=="preset_rage" then
                CFG.reachSize=15; CFG.reachType="Box"; CFG.reachMethodSpoof=true
                CFG.reachMethodHitbox=true; CFG.damageAmp=true; CFG.killAura=true; CFG.autoKill=true
                if not Cache.killAuraConn then startKillAura() end
                if not Cache.autoKillConn then startAutoKill() end
                if CFG.reach then Combat.enableReach() end
            elseif key=="preset_farm" then
                CFG.farmOrbs=true; CFG.farmLuckyBlocks=true; CFG.farmZones=true; CFG.orbHitbox=true
                setOrbHitbox(true)
            end
            notify("Palette",a[1].." triggered","info")
        end,"Runs this action instantly.")
    end
end

-- CONFIG tab
do
    local t=makeTab("Config")
    makeButton(t,"Save Config",function()
        pcall(function()
            local data=HttpService:JSONEncode({
                reachSize=CFG.reachSize, reachType=CFG.reachType,
                reachMethodSpoof=CFG.reachMethodSpoof,
                reachMethodHitbox=CFG.reachMethodHitbox,
                reachMethodCFrame=CFG.reachMethodCFrame,
                damageAmp=CFG.damageAmp, hitboxEnemyRange=CFG.hitboxEnemyRange,
                flickAngle=CFG.flickAngle, flickSpeed=CFG.flickSpeed,
                autoLookRange=CFG.autoLookRange,
                killAuraRange=CFG.killAuraRange, autoKillRange=CFG.autoKillRange,
                tpKillRange=CFG.tpKillRange, snipeMaxDist=CFG.snipeMaxDist,
                tweenSpeed=CFG.tweenSpeed, walkspeedVal=CFG.walkspeedVal,
                jumpPowerVal=CFG.jumpPowerVal, fov=CFG.fov,
            })
            if writefile then writefile("vetrix62_v32.json",data); notify("Config","Saved","success") end
        end)
    end,"Writes CFG snapshot to vetrix62_v32.json.")
    makeButton(t,"Load Config",function()
        pcall(function()
            if not (isfile and isfile("vetrix62_v32.json")) then notify("Config","No file","warn"); return end
            local data=HttpService:JSONDecode(readfile("vetrix62_v32.json"))
            for k,v in pairs(data) do if CFG[k]~=nil then CFG[k]=v end end
            notify("Config","Loaded","success")
        end)
    end,"Reads config from vetrix62_v32.json.")
    makeDivider(t,"Status")
    makeLabel(t,"Game: "..GAME)
    makeLabel(t,"GiveTime bypass: ACTIVE")
    makeLabel(t,"Spoof hook: "..(getgenv()._v62_hook or "NONE"))
    makeLabel(t,"ABTB EquipSword: "..(GAME=="ABTB" and "PATCHED" or "N/A"))
end

-- SCRIPTS tab
do
    local t=makeTab("Scripts")
    makeButton(t,"Rejoin Server",rejoin,"Rejoins current JobId.")
    makeButton(t,"Join Smallest",joinSmallest,"Finds server with fewest players.")
    makeButton(t,"Join Best Ping",joinBestPing,"Finds server with lowest ping.")
end

-- THEMES tab + live palette switching
local function applyAstroTheme(presetName)
    local palettes={
        ["Astro Purple"]={bgDeep=Color3.fromRGB(9,7,23),bgPanel=Color3.fromRGB(17,13,38),bgPanel2=Color3.fromRGB(27,20,57),bgHover=Color3.fromRGB(48,34,88),bgSunken=Color3.fromRGB(12,9,29),accent=Color3.fromRGB(166,104,255),accent2=Color3.fromRGB(48,220,255),accentSoft=Color3.fromRGB(211,181,255),stroke=Color3.fromRGB(76,58,116),strokeHi=Color3.fromRGB(160,112,255),textDim=Color3.fromRGB(177,166,207),textMute=Color3.fromRGB(112,101,145)},
        ["Neon Blue"]={bgDeep=Color3.fromRGB(4,12,28),bgPanel=Color3.fromRGB(7,22,45),bgPanel2=Color3.fromRGB(10,37,68),bgHover=Color3.fromRGB(15,58,91),bgSunken=Color3.fromRGB(3,15,32),accent=Color3.fromRGB(0,170,255),accent2=Color3.fromRGB(0,245,255),accentSoft=Color3.fromRGB(135,220,255),stroke=Color3.fromRGB(28,105,155),strokeHi=Color3.fromRGB(0,190,255),textDim=Color3.fromRGB(165,205,230),textMute=Color3.fromRGB(95,145,180)},
        ["Neon Green"]={bgDeep=Color3.fromRGB(5,18,15),bgPanel=Color3.fromRGB(9,31,25),bgPanel2=Color3.fromRGB(14,49,38),bgHover=Color3.fromRGB(20,75,54),bgSunken=Color3.fromRGB(4,22,17),accent=Color3.fromRGB(0,235,145),accent2=Color3.fromRGB(145,255,65),accentSoft=Color3.fromRGB(160,255,205),stroke=Color3.fromRGB(35,115,82),strokeHi=Color3.fromRGB(0,240,155),textDim=Color3.fromRGB(165,220,195),textMute=Color3.fromRGB(95,155,125)},
        ["Neon Red"]={bgDeep=Color3.fromRGB(24,7,14),bgPanel=Color3.fromRGB(42,10,22),bgPanel2=Color3.fromRGB(62,17,32),bgHover=Color3.fromRGB(91,25,43),bgSunken=Color3.fromRGB(27,6,15),accent=Color3.fromRGB(255,55,105),accent2=Color3.fromRGB(255,130,65),accentSoft=Color3.fromRGB(255,175,190),stroke=Color3.fromRGB(130,43,67),strokeHi=Color3.fromRGB(255,65,115),textDim=Color3.fromRGB(230,170,185),textMute=Color3.fromRGB(165,105,120)},
        ["Sunset"]={bgDeep=Color3.fromRGB(24,12,9),bgPanel=Color3.fromRGB(43,20,14),bgPanel2=Color3.fromRGB(65,30,19),bgHover=Color3.fromRGB(91,43,24),bgSunken=Color3.fromRGB(29,13,8),accent=Color3.fromRGB(255,130,55),accent2=Color3.fromRGB(255,205,75),accentSoft=Color3.fromRGB(255,190,135),stroke=Color3.fromRGB(130,68,40),strokeHi=Color3.fromRGB(255,145,65),textDim=Color3.fromRGB(230,190,160),textMute=Color3.fromRGB(165,125,100)},
    }
    local nextPalette=palettes[presetName]
    if not nextPalette then return end
    local keys={"bgDeep","bgPanel","bgPanel2","bgHover","bgSunken","accent","accent2","accentSoft","stroke","strokeHi","textDim","textMute"}
    local remap={}
    for _,key in ipairs(keys) do remap[T[key]]=nextPalette[key] end
    local function recolor(root)
        if not root then return end
        local objects={root}
        for _,obj in ipairs(root:GetDescendants()) do table.insert(objects,obj) end
        for _,obj in ipairs(objects) do
            for _,prop in ipairs({"BackgroundColor3","TextColor3","ImageColor3","ScrollBarImageColor3","Color3"}) do
                pcall(function() local c=obj[prop]; if remap[c] then obj[prop]=remap[c] end end)
            end
            pcall(function()
                if obj:IsA("UIStroke") and remap[obj.Color] then obj.Color=remap[obj.Color] end
            end)
            pcall(function()
                if obj:IsA("UIGradient") then
                    local old=obj.Color.Keypoints; local points={}
                    for _,kp in ipairs(old) do table.insert(points,ColorSequenceKeypoint.new(kp.Time,remap[kp.Value] or kp.Value)) end
                    obj.Color=ColorSequence.new(points)
                end
            end)
        end
    end
    for _,key in ipairs(keys) do T[key]=nextPalette[key] end
    T.chrome1=T.bgPanel; T.chrome2=T.bgPanel2; T.chrome3=T.stroke
    T.bevelLight=T.strokeHi; T.bevelDark=T.bgDeep
    T.navy=T.accent; T.navy2=T.accentSoft; T.navy3=T.accent
    T.paper=T.bgPanel; T.paper2=T.bgPanel2; T.ink=T.text; T.inkMuted=T.textDim
    T.hover=T.bgHover; T.sunken=T.bgSunken
    recolor(Menu.gui)
    recolor(Menu.fab)
    if Menu.statusLabel then Menu.statusLabel.TextColor3=T.text end
    Menu.currentTheme=presetName
    notify("Themes",presetName.." theme applied","success")
end

do
    local t=makeTab("Themes")
    makeDivider(t,"Interface themes")
    makeLabel(t,"Choose an accent palette for the Astro Hub interface.")
    makeButton(t,"★  Astro Purple  ·  Default",function() applyAstroTheme("Astro Purple") end,"Original violet and cyan Astro colors.")
    makeButton(t,"✦  Neon Blue",function() applyAstroTheme("Neon Blue") end,"Electric blue with bright cyan highlights.")
    makeButton(t,"✦  Neon Green",function() applyAstroTheme("Neon Green") end,"Emerald green with lime highlights.")
    makeButton(t,"✦  Neon Red",function() applyAstroTheme("Neon Red") end,"Crimson red with hot orange highlights.")
    makeButton(t,"✦  Sunset",function() applyAstroTheme("Sunset") end,"Warm orange and gold neon palette.")
    makeDivider(t,"Active theme")
    makeLabel(t,"Current theme: Astro Purple (default)")
end

-- OTHERS tab
do
    local t=makeTab("Others")
    makeDivider(t,"Screen overlays")
    makeToggle(t,"Array List",CFG.showArrayList,function(v)
        CFG.showArrayList=v
        if Cache.arrayListFrame then Cache.arrayListFrame.Visible=v end
        if v and Cache.refreshArrayList then Cache.refreshArrayList() end
    end,"Shows enabled features in the top-right corner.")
    makeToggle(t,"Watermark",CFG.showWatermark,function(v)
        CFG.showWatermark=v
        if Cache.watermarkFrame then Cache.watermarkFrame.Visible=v end
    end,"Shows the Astro Hub watermark in the top-left corner.")
end

-- INFO tab
do
    local t=makeTab("Info")
    makeDivider(t,"Astro Hub · Neon Portal Edition")
    makeLabel(t,"Created by cooper2379cwD8")
    makeLabel(t,"Dual game: STFO + STFO:ABTB")
    makeLabel(t,"Auto-detects method by PlaceId")
    makeLabel(t,"Astro Hub violet-cyan interface")
    makeLabel(t,"Brew-style reach (three methods)")
    makeLabel(t,"No Tank — detected by anti-cheat")
    makeDivider(t,"Controls")
    makeLabel(t,"Toggle UI: Ctrl")
    makeLabel(t,"FAB reopens after close")
    makeLabel(t,"Search bar filters tabs")
    makeLabel(t,"Command palette: Ctrl+K")
    makeButton(t,"Copy Discord",function() setclipboard("https://discord.gg/z7sz4kQDa") end,"Copies invite link.")
end

-- ============================================================
-- [19b] COMMAND PALETTE (Ctrl+K overlay)
-- ============================================================
do
    local parent=getGuiParent()
    local gui=mk("ScreenGui",{Name="V62Palette",ResetOnSpawn=false,DisplayOrder=200,Parent=parent})
    local card=mk("Frame",{Size=UDim2.fromOffset(480,0),Position=UDim2.new(0.5,0,0.3,0),AnchorPoint=Vector2.new(0.5,0),
        BackgroundColor3=T.bgPanel,BackgroundTransparency=0.05,BorderSizePixel=0,ClipsDescendants=true,Visible=false,Parent=gui})
    corner(card,UDim.new(0,12))
    strokeOf(card,T.accent,1.5,0.1)
    local box=mk("TextBox",{Text="",PlaceholderText="Type a command...",Font=T.fontMed,TextSize=14,
        TextColor3=T.text,PlaceholderColor3=T.textMute,TextXAlignment=Enum.TextXAlignment.Left,
        BackgroundColor3=T.bgDeep,Position=UDim2.new(0,10,0,10),Size=UDim2.new(1,-20,0,36),
        BorderSizePixel=0,ClearTextOnFocus=false,ZIndex=6,Parent=card})
    corner(box,UDim.new(0,8)); pad(box,8)
    strokeOf(box,T.stroke,1,0.2)
    local list=mk("ScrollingFrame",{Position=UDim2.new(0,10,0,54),Size=UDim2.new(1,-20,0,0),
        BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,ScrollBarImageColor3=T.stroke,Parent=card})
    pad(list,4)
    mk("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder,Parent=list})
    local actions={
        {"Toggle Reach","reach"},{"Toggle Kill Aura","killaura"},{"Toggle Auto Kill","autokill"},
        {"Toggle ESP","esp"},{"Toggle Noclip","noclip"},{"Toggle Lock On","lockon"},
        {"Toggle Hitmarker","hitmarker"},{"Rejoin","rejoin"},
        {"Preset: Legit","preset_legit"},{"Preset: Rage","preset_rage"},{"Preset: Farm","preset_farm"},
    }
    local filtered={}
    local function rebuild(query)
        for _,c in ipairs(list:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        filtered={}
        for _,a in ipairs(actions) do
            if query=="" or a[1]:lower():find(query:lower(),1,true) then
                table.insert(filtered,a)
                local btn=mk("TextButton",{Text=a[1],Font=T.fontBold,TextSize=12,TextColor3=T.text,
                    BackgroundColor3=T.bgPanel2,BorderSizePixel=0,AutoButtonColor=false,
                    Size=UDim2.new(1,0,0,32),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6,Parent=list})
                corner(btn,UDim.new(0,6))
                pad(btn,10)
                btn.MouseEnter:Connect(function() btn.BackgroundColor3=T.bgHover end)
                btn.MouseLeave:Connect(function() btn.BackgroundColor3=T.bgPanel2 end)
                btn.MouseButton1Click:Connect(function()
                    local key=a[2]
                    if key=="reach" then CFG.reach=not CFG.reach; if CFG.reach then Combat.enableReach() else Combat.disableReach() end
                    elseif key=="killaura" then CFG.killAura=not CFG.killAura; if CFG.killAura then startKillAura() else stopKillAura() end
                    elseif key=="autokill" then CFG.autoKill=not CFG.autoKill; if CFG.autoKill then startAutoKill() else stopAutoKill() end
                    elseif key=="esp" then CFG.esp=not CFG.esp
                    elseif key=="noclip" then CFG.noclip=not CFG.noclip
                    elseif key=="lockon" then CFG.lockOn=not CFG.lockOn
                    elseif key=="hitmarker" then CFG.hitmarker=not CFG.hitmarker
                    elseif key=="rejoin" then rejoin()
                    elseif key=="preset_legit" then
                        CFG.reachSize=4; CFG.reachType="Wide"; CFG.reachMethodSpoof=true
                        CFG.reachMethodHitbox=false; CFG.reachMethodCFrame=false; CFG.damageAmp=false
                        if CFG.reach then Combat.enableReach() end
                    elseif key=="preset_rage" then
                        CFG.reachSize=15; CFG.reachType="Box"; CFG.reachMethodSpoof=true
                        CFG.reachMethodHitbox=true; CFG.damageAmp=true; CFG.killAura=true; CFG.autoKill=true
                        if not Cache.killAuraConn then startKillAura() end
                        if not Cache.autoKillConn then startAutoKill() end
                        if CFG.reach then Combat.enableReach() end
                    elseif key=="preset_farm" then
                        CFG.farmOrbs=true; CFG.farmLuckyBlocks=true; CFG.farmZones=true; CFG.orbHitbox=true
                        setOrbHitbox(true)
                    end
                    gui.Enabled=false
                    Cache.paletteVisible=false
                end)
            end
        end
        local rows=math.min(#filtered,8)
        local h=rows*34+16
        tw(card,{Size=UDim2.fromOffset(480,h+54)},T.twMed)
        tw(list,{Size=UDim2.new(1,-20,0,h)},T.twMed)
    end
    rebuild("")
    box:GetPropertyChangedSignal("Text"):Connect(function() rebuild(box.Text) end)
    UserInput.InputBegan:Connect(function(i,gp)
        if gp then return end
        if i.KeyCode==CFG.paletteKey and UserInput:IsKeyDown(Enum.KeyCode.LeftControl) then
            Cache.paletteVisible=not Cache.paletteVisible
            gui.Enabled=Cache.paletteVisible
            card.Visible=Cache.paletteVisible
            if Cache.paletteVisible then
                box.Text=""
                rebuild("")
                task.wait()
                box:CaptureFocus()
            end
        elseif i.KeyCode==Enum.KeyCode.Escape and Cache.paletteVisible then
            Cache.paletteVisible=false
            gui.Enabled=false
            card.Visible=false
        end
    end)
end

-- ============================================================
-- [20] CHARACTER REAPPLY
-- ============================================================
LP.CharacterAdded:Connect(function(c)
    task.wait(1.5)
    local h=c:FindFirstChildOfClass("Humanoid")
    if not h then return end
    if CFG.reach then Combat.enableReach() end
    if CFG.walkspeed then applyWS(CFG.walkspeedVal) end
    if CFG.jumpPower then applyJP(CFG.jumpPowerVal) end
    if CFG.freeze then
        local hrp=c:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.Anchored=true end
    end
    if CFG.sitWalk then Cache.sitWalkApplied=false end
    if CFG.autoKill then startAutoKill() end
    if CFG.flick then startFlick() end
    if CFG.killAura then startKillAura() end
    if CFG.symBan then startSymBan() end
    if CFG.autoEquip then task.delay(2,autoEquipBest) end
end)

-- ============================================================
-- [21] COMBAT LOG / KILL TRACKING
-- ============================================================
do
    local gui=mk("ScreenGui",{Name="V62Log",ResetOnSpawn=false,DisplayOrder=9,Parent=getGuiParent()})
    local f=mk("Frame",{Size=UDim2.fromOffset(280,150),Position=UDim2.new(0,20,1,-170),
        BackgroundColor3=T.bgPanel,BackgroundTransparency=0.1,BorderSizePixel=0,Visible=false,Parent=gui})
    corner(f,UDim.new(0,10))
    strokeOf(f,T.stroke,1,0.15)
    mk("TextLabel",{Text="COMBAT LOG",Font=T.fontBold,TextSize=11,TextColor3=T.accent,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        Position=UDim2.new(0,12,0,6),Size=UDim2.fromOffset(200,16),Parent=f})
    mk("Frame",{Size=UDim2.new(1,-24,0,1),Position=UDim2.new(0,12,0,24),
        BackgroundColor3=T.stroke,BorderSizePixel=0,Parent=f})
    local scroll=mk("ScrollingFrame",{Size=UDim2.new(1,-16,1,-34),Position=UDim2.new(0,8,0,30),
        BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=6,
        ScrollBarImageColor3=T.stroke,Parent=f})
    mk("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder,Parent=scroll})
    Cache.logFrame=f
    Cache.logScroll=scroll
end
local function logLine(text,color)
    if not Cache.logScroll then return end
    mk("TextLabel",{Text=text,Font=T.fontMed,TextSize=10,TextColor3=color or T.text,
        TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Size=UDim2.new(1,0,0,14),Parent=Cache.logScroll})
end
local function trackHP(plr)
    if plr==LP then return end
    local function bind()
        local c=plr.Character; if not c then return end
        local h=c:FindFirstChildOfClass("Humanoid"); if not h then return end
        local prev=h.Health
        h.HealthChanged:Connect(function(nh)
            if nh<=0 and prev>0 then
                local me=getHRP()
                local corpse=c:FindFirstChild("HumanoidRootPart")
                if me and corpse and (me.Position-corpse.Position).Magnitude<=60 then
                    if CFG.killSFX then
                        local s=SoundService:FindFirstChild("V62KillSFX")
                        if s then s.TimePosition=0; s.Volume=CFG.killSFXVol; s:Play() end
                    end
                    if CFG.killEffect=="oof" or CFG.killEffect=="both" then
                        pcall(function() local oof=Instance.new("Sound",SoundService); oof.SoundId="rbxassetid://5862378689"; oof.Volume=0.7; oof:Play(); task.delay(2,function() oof:Destroy() end) end)
                    end
                    if CFG.killEffect=="amongus" or CFG.killEffect=="both" then
                        pcall(function() local am=Instance.new("Sound",SoundService); am.SoundId="rbxassetid://5846432920"; am.Volume=0.6; am:Play(); task.delay(3,function() am:Destroy() end) end)
                    end
                    if CFG.hitmarker and Cache.hitmarkerFrame then
                        Cache.hitmarkerFrame.Visible=true
                        task.delay(0.15,function() Cache.hitmarkerFrame.Visible=false end)
                    end
                    Session.kills=Session.kills+1
                    logLine(string.format("KILL: %s",plr.Name),T.success)
                end
            end
            prev=nh
        end)
        h.Died:Connect(function() if plr==LP then Session.deaths=Session.deaths+1 end end)
    end
    if plr.Character then bind() end
    plr.CharacterAdded:Connect(function() task.wait(0.5); bind() end)
end
for _,p in ipairs(Players:GetPlayers()) do trackHP(p) end
Players.PlayerAdded:Connect(trackHP)

-- Hitmarker
do
    local gui=mk("ScreenGui",{Name="V62HM",ResetOnSpawn=false,DisplayOrder=100,Parent=getGuiParent()})
    local f=mk("Frame",{Size=UDim2.fromOffset(34,34),AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(0.5,0,0.5,0),BackgroundTransparency=1,Visible=false,Parent=gui})
    mk("Frame",{Size=UDim2.fromOffset(14,3),Position=UDim2.new(0.5,-10,0.5,0),AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=T.danger,BorderSizePixel=0,Parent=f})
    mk("Frame",{Size=UDim2.fromOffset(14,3),Position=UDim2.new(0.5,10,0.5,0),AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=T.danger,BorderSizePixel=0,Parent=f})
    mk("Frame",{Size=UDim2.fromOffset(3,14),Position=UDim2.new(0.5,0,0.5,-10),AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=T.danger,BorderSizePixel=0,Parent=f})
    mk("Frame",{Size=UDim2.fromOffset(3,14),Position=UDim2.new(0.5,0,0.5,10),AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=T.danger,BorderSizePixel=0,Parent=f})
    Cache.hitmarkerFrame=f
end

-- Safe zone vis
RunService.Heartbeat:Connect(function()
    if CFG.safeZoneVis and SafeMid and not Cache.safeVisSphere then
        Cache.safeVisSphere=mk("SelectionSphere",{Adornee=SafeMid,Color3=CFG.safeZoneColor,
            SurfaceTransparency=0.9,Transparency=0.3,Name="V62Safe",Parent=SafeMid})
    elseif not CFG.safeZoneVis and Cache.safeVisSphere then
        Cache.safeVisSphere:Destroy()
        Cache.safeVisSphere=nil
    end
end)

-- Auto KD Decrease loop
task.spawn(function()
    while task.wait(2) do
        if CFG.autoKDDecrease then
            spoofStat("Kills",0)
        end
    end
end)

-- ============================================================
-- [22] MAIN LOOP
-- ============================================================
RunService.RenderStepped:Connect(function()
    if CFG.autoClicker or CFG.swordSpam then
        local t=getTool()
        if t then pcall(function() t:Activate() end) end
    end
    if CFG.lockOn then
        local me=getHRP()
        local h=getHum()
        if me and h then
            local target=nearest(50,true)
            if target and target.Character then
                local part
                if CFG.lockOnMode=="Torso" then
                    part=target.Character:FindFirstChild("Torso") or target.Character:FindFirstChild("UpperTorso")
                elseif CFG.lockOnMode=="LeftHand" then
                    part=target.Character:FindFirstChild("LeftHand") or target.Character:FindFirstChild("Left Arm")
                elseif CFG.lockOnMode=="RightHand" then
                    part=target.Character:FindFirstChild("RightHand") or target.Character:FindFirstChild("Right Arm")
                else
                    part=target.Character:FindFirstChild("HumanoidRootPart")
                end
                if part then
                    local tgt=part.Position
                    if CFG.pred then
                        local trp=target.Character:FindFirstChild("HumanoidRootPart")
                        if trp then tgt=tgt+trp.Velocity*CFG.predOff end
                    end
                    if CFG.lockOnMode=="Strafe" then tgt=tgt+Vector3.new(math.sin(tick()*2)*3,0,0) end
                    if CFG.lockOnMode=="Flight" then tgt=tgt+Vector3.new(0,math.sin(tick()*2)*2,0) end
                    h.AutoRotate=false
                    local cur=me.CFrame
                    me.CFrame=cur:Lerp(CFrame.new(cur.Position,Vector3.new(tgt.X,cur.Position.Y,tgt.Z)),0.15)
                end
            end
        end
    end
    if CFG.autoHit or CFG.autoJump then
        local me=getHRP()
        local h=getHum()
        if me and h then
            local target=nearest(math.max(CFG.autoHitRange,CFG.autoJumpRange),true)
            if target then
                local tp=target.Character:FindFirstChild("HumanoidRootPart")
                if tp then
                    if CFG.autoHit then
                        local d=(me.Position-tp.Position).Magnitude
                        if d<=CFG.autoHitRange and tick()-Cache.lastHit>=0.1 then
                            Cache.lastHit=tick()
                            local wp=getWeaponPart()
                            if wp then
                                hitAll(wp,target.Character)
                                local t=getTool()
                                if t then pcall(function() t:Activate() end) end
                            end
                        end
                    end
                    if CFG.autoJump then
                        local d=(me.Position-tp.Position).Magnitude
                        if d<=CFG.autoJumpRange
                           and h:GetState()~=Enum.HumanoidStateType.Jumping
                           and h:GetState()~=Enum.HumanoidStateType.Freefall
                           and tick()-Cache.lastJump>=0.5 then
                            local rp=RaycastParams.new()
                            rp.FilterDescendantsInstances={getChar()}
                            rp.FilterType=Enum.RaycastFilterType.Blacklist
                            local r=WS:Raycast(me.Position,Vector3.new(0,15,0),rp)
                            if not r and math.abs(tp.Position.Y-me.Position.Y)<=15 then
                                h:ChangeState(Enum.HumanoidStateType.Jumping)
                                Cache.lastJump=tick()
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- [23] INIT
-- ============================================================
notify("Astro Hub",GAME.." detected · Neon Portal Edition loaded","success")
if CFG.autoEquip then task.delay(2,autoEquipBest) end
if Cache.watermarkFrame then Cache.watermarkFrame.Visible=CFG.showWatermark end
if Cache.arrayListFrame then Cache.arrayListFrame.Visible=CFG.showArrayList end

pcall(function()
    StarterGui:SetCore("SendNotification",{
        Title="Astro Hub",
        Text=GAME.." · Ctrl toggle · Ctrl+K palette",
        Duration=4,
    })
end)