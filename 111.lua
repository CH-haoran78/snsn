--[[
	NINJA HUB - Advanced Multi-Tab UI
	Features: Drag UI, Multi-Page Tabs (Main/ESP/AutoFarm/Settings),
	          ESP Box+Name+Distance, AutoCollect, Dropdown action switcher,
	          Fly / Noclip / WalkSpeed slider, Mouse teleport, Rebindable keys
	Author: Yuanbao (for the user's own private use)
	Note:   Client-side only. Use on alt + private server.
--]]

local Players = game:GetService("Players")
local RunSvc  = game:GetService("RunService")
local UIS     = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera  = Workspace.CurrentCamera

local LP = Players.LocalPlayer
local Character = LP.Character or LP.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- ==================== COLOR THEME ====================
local C = {
	bg       = Color3.fromRGB(18,20,28),
	panel    = Color3.fromRGB(26,29,40),
	tab      = Color3.fromRGB(34,38,52),
	tabAct   = Color3.fromRGB(56,130,210),
	accent   = Color3.fromRGB(66,153,255),
	accent2  = Color3.fromRGB(120,90,255),
	text     = Color3.fromRGB(235,238,245),
	sub      = Color3.fromRGB(160,166,180),
	good     = Color3.fromRGB(80,220,140),
	warn     = Color3.fromRGB(255,180,80),
	danger   = Color3.fromRGB(255,90,100),
	glass    = Color3.fromRGB(30,34,46),
}
local T = { -- text size scale
	title=20, head=15, body=13, small=11,
}

-- ==================== ROOT GUI ====================
local gui = Instance.new("ScreenGui")
gui.Name = "NinjaHubUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = LP:WaitForChild("PlayerGui")

-- ==================== MAIN FRAME (draggable) ====================
local M = Instance.new("Frame", gui)
M.Name = "Main"
M.Size = UDim2.new(0,460,0,360)
M.Position = UDim2.new(0.5,-230,0.5,-180)
M.BackgroundColor3 = C.panel
M.BorderSizePixel = 0
M.Active = true
Instance.new("UICorner",M).CornerRadius = UDim.new(0,12)
local stroke = Instance.new("UIStroke",M); stroke.Color=C.accent; stroke.Thickness=1; stroke.Transparency=0.55

-- Title bar
local TB = Instance.new("Frame",M); TB.Name="TitleBar"
TB.Size=UDim2.new(1,0,0,34); TB.Position=UDim2.new(0,0,0,0)
TB.BackgroundColor3=C.glass; TB.BorderSizePixel=0
Instance.new("UICorner",TB).CornerRadius=UDim.new(0,12)
local TBL = Instance.new("TextLabel",TB); TBL.Size=UDim2.new(1,-90,1,0); TBL.Position=UDim2.new(0,12,0,0)
TBL.BackgroundTransparency=1; TBL.Text="NINJA  HUB"; TBL.Font=Enum.Font.GothamBold; TBL.TextSize=T.title
TBL.TextColor3=C.text; TBL.TextXAlignment=Enum.TextXAlignment.Left
local TBS = Instance.new("TextLabel",TB); TBS.Size=UDim2.new(0,70,1,0); TBS.Position=UDim2.new(1,-82,0,0)
TBS.BackgroundTransparency=1; TBS.Text=""; TBS.Font=Enum.Font.Gotham; TBS.TextSize=T.small; TBS.TextColor3=C.good; TBS.TextXAlignment=Enum.TextXAlignment.Right
-- Status dot
local dot = Instance.new("Frame",TB); dot.Size=UDim2.new(0,9,0,9); dot.Position=UDim2.new(1,-12,0.5,-4.5); dot.BackgroundColor3=C.good; dot.BorderSizePixel=0
Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)

-- Drag
local drag,dx,dy do
	TB.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true;dx=i.Position.X-M.AbsolutePosition.X;dy=i.Position.Y-M.AbsolutePosition.Y end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
	UIS.InputChanged:Connect(function(i) if drag and i.UserInputType==Enum.UserInputType.MouseMovement then M.Position=UDim2.new(0,i.Position.X-dx,0,i.Position.Y-dy) end end)
end

-- ==================== TAB BAR ====================
local TabBar = Instance.new("Frame",M); TabBar.Name="TabBar"
TabBar.Size=UDim2.new(1,0,0,32); TabBar.Position=UDim2.new(0,0,0,34)
TabBar.BackgroundTransparency=1
local tabNames = {"主功能","ESP","自动收集","设置"}
local tabBtns = {}
local tabContents = {}
local function mkTabBtn(i,name)
	local b=Instance.new("TextButton",TabBar); b.AutoButtonColor=false
	b.Size=UDim2.new(0.25,0,1,0); b.Position=UDim2.new(0.25*(i-1),0,0,0)
	b.BackgroundColor3=(i==1 and C.tabAct or C.tab); b.BorderSizePixel=0
	b.Font=Enum.Font.Gotham; b.TextSize=T.body; b.TextColor3=(i==1 and Color3.new(1,1,1) or C.sub)
	b.Text=name; b.Name="Tab"..i
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
	tabBtns[i]=b; return b
end
for i,n in ipairs(tabNames) do mkTabBtn(i,n) end

-- Content area
local CA = Instance.new("Frame",M); CA.Name="Content"; CA.Size=UDim2.new(1,-16,1,-78); CA.Position=UDim2.new(0,8,0,72); CA.BackgroundTransparency=1
for i=1,#tabNames do
	local c=Instance.new("Frame",CA); c.Name="Page"..i; c.Size=UDim2.new(1,0,1,0); c.BackgroundTransparency=1; c.Visible=(i==1)
	tabContents[i]=c
	tabBtns[i].MouseButton1Click:Connect(function()
		for j,p in ipairs(tabContents) do p.Visible=(j==i) end
		for j,b in ipairs(tabBtns) do b.BackgroundColor3=(j==i and C.tabAct or C.tab); b.TextColor3=(j==i and Color3.new(1,1,1) or C.sub) end
	end)
end

-- ==================== UI HELPERS ====================
local yCursor = {0}
local function resetCursor() yCursor[1]=6 end
local function section(parent,title)
	resetCursor()
	local lab=Instance.new("TextLabel",parent); lab.Size=UDim2.new(1,-12,0,18); lab.Position=UDim2.new(0,6,yCursor[1]/600,0)
	lab.BackgroundTransparency=1; lab.Font=Enum.Font.GothamBold; lab.TextSize=T.head; lab.TextColor3=C.accent; lab.TextXAlignment=Enum.TextXAlignment.Left
	lab.Text=title; yCursor[1]+=22; return lab
end
local function rowY() local y=yCursor[1]; yCursor[1]=y+30; return y end
local function label(parent,text)
	local lab=Instance.new("TextLabel",parent); lab.Size=UDim2.new(1,-12,0,16); lab.Position=UDim2.new(0,6,rowY()/600,0)
	lab.BackgroundTransparency=1; lab.Font=Enum.Font.Gotham; lab.TextSize=T.body; lab.TextColor3=C.text; lab.TextXAlignment=Enum.TextXAlignment.Left; lab.Text=text
	return lab
end
local function toggle(parent,text,default,onChange)
	local row=Instance.new("Frame",parent); row.Size=UDim2.new(1,-12,0,26); row.Position=UDim2.new(0,6,rowY()/600,0); row.BackgroundTransparency=1
	local tx=Instance.new("TextLabel",row); tx.Size=UDim2.new(1,-56,1,0); tx.BackgroundTransparency=1; tx.Font=Enum.Font.Gotham; tx.TextSize=T.body; tx.TextColor3=C.text; tx.TextXAlignment=Enum.TextXAlignment.Left; tx.Text=text
	local tg=Instance.new("TextButton",row); tg.Size=UDim2.new(0,44,0,20); tg.Position=UDim2.new(1,-44,0.5,-10); tg.AutoButtonColor=false; tg.Font=Enum.Font.Gotham; tg.TextSize=T.small; tg.TextColor3=Color3.new(1,1,1)
	local st=Instance.new("UIStroke",tg); st.Thickness=1; st.Color=C.sub
	Instance.new("UICorner",tg).CornerRadius=UDim.new(0,10)
	local on=default or false
	local function paint() tg.BackgroundColor3=(on and C.accent or Color3.fromRGB(60,64,76)); tg.Text=(on and "ON" or "OFF"); tg.TextColor3=(on and Color3.new(1,1,1) or C.sub) end
	paint()
	tg.MouseButton1Click:Connect(function() on=not on; paint(); if onChange then onChange(on) end end)
	return {set=function(v) on=v; paint(); if onChange then onChange(on) end end, get=function() return on end}
end
local function slider(parent,text,minV,maxV,def,onChange)
	local row=Instance.new("Frame",parent); row.Size=UDim2.new(1,-12,0,40); row.Position=UDim2.new(0,6,rowY()/600,0); row.BackgroundTransparency=1
	local tx=Instance.new("TextLabel",row); tx.Size=UDim2.new(0.55,0,0,16); tx.Position=UDim2.new(0,0,0,0); tx.BackgroundTransparency=1; tx.Font=Enum.Font.Gotham; tx.TextSize=T.body; tx.TextColor3=C.text; tx.TextXAlignment=Enum.TextXAlignment.Left; tx.Text=text
	local val=Instance.new("TextLabel",row); val.Size=UDim2.new(0.4,0,0,16); val.Position=UDim2.new(0.6,0,0,0); val.BackgroundTransparency=1; val.Font=Enum.Font.Gotham; val.TextSize=T.small; val.TextColor3=C.accent; val.TextXAlignment=Enum.TextXAlignment.Right
	local tr=Instance.new("Frame",row); tr.Size=UDim2.new(1,0,0,6); tr.Position=UDim2.new(0,0,0,22); tr.BackgroundColor3=Color3.fromRGB(50,54,66); tr.BorderSizePixel=0; Instance.new("UICorner",tr).CornerRadius=UDim.new(0,3)
	local fill=Instance.new("Frame",tr); fill.BackgroundColor3=C.accent; fill.BorderSizePixel=0; Instance.new("UICorner",fill).CornerRadius=UDim.new(0,3)
	local v=def
	local function paint() local t=(v-minV)/(maxV-minV); fill.Size=UDim2.new(math.clamp(t,0,1),0,1,0); val.Text=tostring(math.floor(v+0.5)) end
	paint()
	local dragS=false
	tr.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragS=true end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragS=false end end)
	UIS.InputChanged:Connect(function(i) if dragS and i.UserInputType==Enum.UserInputType.MouseMovement then local p=(i.Position.X-tr.AbsolutePosition.X)/tr.AbsoluteSize.X; v=minV+(maxV-minV)*math.clamp(p,0,1); paint(); if onChange then onChange(v) end end end)
	return {set=function(nv) v=math.clamp(nv,minV,maxV); paint(); if onChange then onChange(v) end end, get=function() return v end}
end
local function dropdown(parent,text,options,defIdx,onChange)
	local row=Instance.new("Frame",parent); row.Size=UDim2.new(1,-12,0,46); row.Position=UDim2.new(0,6,rowY()/600,0); row.BackgroundTransparency=1
	local tx=Instance.new("TextLabel",row); tx.Size=UDim2.new(1,0,0,16); tx.BackgroundTransparency=1; tx.Font=Enum.Font.Gotham; tx.TextSize=T.body; tx.TextColor3=C.text; tx.TextXAlignment=Enum.TextXAlignment.Left; tx.Text=text
	local box=Instance.new("TextButton",row); box.Size=UDim2.new(1,0,0,24); box.Position=UDim2.new(0,0,0,18); box.AutoButtonColor=false; box.BackgroundColor3=C.glass; box.BorderSizePixel=0; box.Font=Enum.Font.Gotham; box.TextSize=T.small; box.TextColor3=C.text; box.TextXAlignment=Enum.TextXAlignment.Left; box.Text=options[defIdx].."  ▼"
	Instance.new("UICorner",box).CornerRadius=UDim.new(0,6); Instance.new("UIStroke",box).Thickness=1; (Instance.new("UIStroke",box)).Color=C.sub
	local list=Instance.new("Frame",row); list.Size=UDim2.new(1,0,0,#options*22); list.Position=UDim2.new(0,0,0,42); list.BackgroundColor3=C.glass; list.BorderSizePixel=0; list.Visible=false; list.ZIndex=20
	Instance.new("UICorner",list).CornerRadius=UDim.new(0,6); Instance.new("UIStroke",list).Thickness=1; (function()local s=Instance.new("UIStroke",list);s.Thickness=1;s.Color=C.sub end)()
	for i,opt in ipairs(options) do
		local o=Instance.new("TextButton",list); o.Size=UDim2.new(1,0,0,22); o.Position=UDim2.new(0,0,0,(i-1)*22); o.AutoButtonColor=false; o.BackgroundTransparency=0.7; o.BackgroundColor3=C.glass; o.Font=Enum.Font.Gotham; o.TextSize=T.small; o.TextColor3=C.text; o.Text=opt; o.ZIndex=21
		o.MouseButton1Click:Connect(function() box.Text=opt.."  ▼"; list.Visible=false; if onChange then onChange(i,opt) end end)
	end
	box.MouseButton1Click:Connect(function() list.Visible=not list.Visible end)
	return {set=function(i) if options[i] then box.Text=options[i].."  ▼"; if onChange then onChange(i,options[i]) end end end}
end
local function btn(parent,text,color,onClick)
	local row=Instance.new("Frame",parent); row.Size=UDim2.new(1,-12,0,26); row.Position=UDim2.new(0,6,rowY()/600,0); row.BackgroundTransparency=1
	local b=Instance.new("TextButton",row); b.Size=UDim2.new(1,0,1,0); b.AutoButtonColor=false; b.BackgroundColor3=(color or C.accent); b.BorderSizePixel=0; b.Font=Enum.Font.GothamBold; b.TextSize=T.body; b.TextColor3=Color3.new(1,1,1); b.Text=text
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
	b.MouseButton1Click:Connect(function() if onClick then onClick() end end)
	return b
end

-- ==================== PAGE 1: 主功能 ====================
do local p=tabContents[1]
	section(p,"移动 & 飞行")
	local flyT = toggle(p,"飞行 (F 键)",false,function(on) State.fly=on end)
	label(p,"空格=上升 | 左Shift=下降")
	local wsS = slider(p,"走路速度",16,120,Humanoid.WalkSpeed,function(v) Humanoid.WalkSpeed=v end)
	local ncT = toggle(p,"穿墙 (Noclip)",false,function(on) State.noclip=on end)
	section(p,"传送")
	label(p,"按住左Ctrl + 鼠标点击地面 → 传送")
	btn(p,"传送到出生点",C.accent2,function() pcall(function() HRP.CFrame=Workspace:WaitForChild("SpawnLocation").CFrame+Vector3.new(0,3,0) end) end)
end

-- Shared state
local State = {fly=false,noclip=false,esp=false,autofarm=false,flyUp=false,flyDown=false}
-- Patch flyT reference after Page1 built (forward ref via State)

-- ==================== PAGE 2: ESP ====================
do local p=tabContents[2]
	section(p,"方框透视 ESP")
	local espT = toggle(p,"启用 ESP (方框+名字+距离)",false,function(on) State.esp=on end)
	local teamC = toggle(p,"忽略队友",true,function(on) State.espIgnoreTeam=on end)
	dropdown(p,"ESP 模式",{"仅玩家","玩家+掉落物","全部实体"},1,function(i,opt) State.espMode=i end)
	State.espIgnoreTeam=true; State.espMode=1
	label(p,"绿色框=普通 | 黄色框=队友")
end

-- ==================== PAGE 3: 自动收集 ====================
do local p=tabContents[3]
	section(p,"自动收集")
	local afT = toggle(p,"启用自动收集",false,function(on) State.autofarm=on end)
	dropdown(p,"收集动作",{"靠近拾取","瞬移到物品","点击触发"},1,function(i,opt) State.afAction=i end)
	slider(p,"收集范围",10,200,60,function(v) State.afRange=v end)
	label(p,"动作说明：靠近拾取=走到物品旁 | 瞬移=直接TP | 点击触发=模拟点击")
	State.afAction=1; State.afRange=60
	btn(p,"立即收集一次 (手动)",C.accent2,function() doAutoFarmTick(true) end)
end

-- ==================== PAGE 4: 设置 ====================
do local p=tabContents[4]
	section(p,"热键设置")
	dropdown(p,"飞行切换键",{"F","E","Q","G"},1,function(i,opt) State.keyFly=opt end)
	dropdown(p,"传送键(鼠标点击)",{"LeftCtrl","LeftAlt","RightCtrl"},1,function(i,opt) State.keyTp=opt end)
	State.keyFly="F"; State.keyTp="LeftCtrl"
	section(p,"界面")
	btn(p,"重置面板位置",C.warn,function() M.Position=UDim2.new(0.5,-230,0.5,-180) end)
	btn(p,"销毁 UI (彻底关闭)",C.danger,function() gui:Destroy() end)
	label(p,"提示：销毁后需重新注入脚本")
end

-- ==================== ESP IMPLEMENTATION ====================
local espFolder = Instance.new("Folder",Workspace); espFolder.Name="NinjaESP"
local function clearESP() espFolder:ClearAllChildren() end
local function makeESPBox()
	local bb=Instance.new("BoxHandleAdornment"); bb.AlwaysOnTop=true; bb.ZIndex=10; bb.Size=Vector3.new(4,6,2); bb.Transparency=0.15; bb.Color3=C.good; bb.Adornee=nil; bb.Parent=espFolder
	local bbg=Instance.new("BillboardGui"); bbg.Size=UDim2.new(0,120,0,30); bbg.AlwaysOnTop=true; bbg.Adornee=nil; bbg.Parent=espFolder
	local lab=Instance.new("TextLabel",bbg); lab.Size=UDim2.new(1,0,1,0); lab.BackgroundTransparency=1; lab.Font=Enum.Font.GothamBold; lab.TextSize=11; lab.TextColor3=Color3.new(1,1,1); lab.Text=""
	return {box=bb,bbg=bbg,lab=lab}
end
local espEntries = {} -- player->entry
local function getCharRoot(char)
	local h=char:FindFirstChild("HumanoidRootPart") or char:PrimaryPart
	return h
end
RunSvc.RenderStepped:Connect(function()
	if not State.esp then
		for plr,e in pairs(espEntries) do if e.box then e.box:Destroy() end; if e.bbg then e.bbg:Destroy() end; espEntries[plr]=nil end
		return
	end
	local seen={}
	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LP and plr.Character and getCharRoot(plr.Character) then
			seen[plr]=true
			local root=getCharRoot(plr.Character)
			local teammate = State.espIgnoreTeam and plr.Team and plr.Team==LP.Team
			if not espEntries[plr] then espEntries[plr]=makeESPBox() end
			local e=espEntries[plr]
			e.box.Adornee=root; e.box.Visible=true; e.box.CFrame=CFrame.new(root.Position)
			e.bbg.Adornee=root; e.bbg.Enabled=true
			local dist=math.floor((root.Position-HRP.Position).Magnitude)
			local nm=plr.DisplayName or plr.Name
			e.lab.Text=string.format("%s [%dm]",nm,dist)
			e.box.Color3 = teammate and C.warn or C.good
			e.lab.TextColor3 = teammate and C.warn or Color3.new(1,1,1)
		end
	end
	for plr,_ in pairs(espEntries) do if not seen[plr] or not plr.Parent then local e=espEntries[plr]; if e.box then e.box:Destroy() end; if e.bbg then e.bbg:Destroy() end; espEntries[plr]=nil end end
end)

-- ==================== AUTO FARM ====================
local function tryCollectItem(item)
	if not item or not item:IsA("BasePart") then return false end
	local h=item:FindFirstChild("HumanoidRootPart") or item.PrimaryPart or item
	if not h then return false end
	local d=(h.Position-HRP.Position).Magnitude
	if d>State.afRange then return false end
	local act=State.afAction or 1
	if act==1 then -- walk near
		pcall(function() Humanoid:MoveTo(h.Position) end)
	elseif act==2 then -- teleport
		pcall(function() HRP.CFrame=CFrame.new(h.Position+Vector3.new(0,3,0)) end)
	elseif act==3 then -- click trigger (fires ClickDetector if any)
		local cd=item:FindFirstChildWhichIsA("ClickDetector")
		if cd then pcall(function() cd:Fire(LP) end); return true end
	end
	return true
end
local function doAutoFarmTick(manual)
	if not State.autofarm and not manual then return end
	local targets={}
	for _,obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name:lower():find("coin") or obj.Name:lower():find("gem") or obj.Name:lower():find("pickup") or obj.Name:lower():find("drop") or obj.Name:lower():find("collect") or obj.Name:lower():find("ore") then
			if obj:IsA("BasePart") then table.insert(targets,obj) end
		end
	end
	-- dedupe by name+pos cheap
	local done=0
	for _,t in ipairs(targets) do if tryCollectItem(t) then done=done+1 end end
	return done
end
RunSvc.Heartbeat:Connect(function()
	if State.autofarm then doAutoFarmTick(false) end
end)

-- ==================== FLY / NOCLIP / INPUT ====================
RunSvc.RenderStepped:Connect(function()
	if State.fly then
		if not HRP:FindFirstChild("NinjaFlyBG") then
			local bg=Instance.new("BodyGyro",HRP); bg.Name="NinjaFlyBG"; bg.MaxTorque=Vector3.new(9e9,9e9,9e9)
			local bv=Instance.new("BodyVelocity",HRP); bv.Name="NinjaFlyBV"; bv.MaxForce=Vector3.new(9e9,9e9,9e9)
		end
		local bg=HRP.NinjaFlyBG; local bv=HRP.NinjaFlyBV
		bg.CFrame=Camera.CFrame
		local lv=Camera.CFrame.LookVector; lv=Vector3.new(lv.X,0,lv.Z).Unit
		local v=lv*120
		if State.flyUp then v=v+Vector3.new(0,120,0) end
		if State.flyDown then v=v-Vector3.new(0,120,0) end
		bv.Velocity=v
	else
		if HRP:FindFirstChild("NinjaFlyBG") then HRP.NinjaFlyBG:Destroy() end
		if HRP:FindFirstChild("NinjaFlyBV") then HRP.NinjaFlyBV:Destroy() end
	end
	if State.noclip then
		for _,p in ipairs(Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
	else
		for _,p in ipairs(Character:GetDescendants()) do if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then p.CanCollide=true end end
	end
end)

UIS.InputBegan:Connect(function(i,proc)
	if proc then return end
	local k=i.KeyCode
	local flyKey = ({F=Enum.KeyCode.F,E=Enum.KeyCode.E,Q=Enum.KeyCode.Q,G=Enum.KeyCode.G})[State.keyFly or "F"] or Enum.KeyCode.F
	if k==flyKey then State.fly=not State.fly end
	if k==Enum.KeyCode.Space then State.flyUp=true end
	if k==Enum.KeyCode.LeftShift then State.flyDown=true end
	local tpKey = ({LeftCtrl=Enum.KeyCode.LeftControl,LeftAlt=Enum.KeyCode.LeftAlt,RightCtrl=Enum.KeyCode.RightControl})[State.keyTp or "LeftCtrl"] or Enum.KeyCode.LeftControl
	if k==tpKey and i.UserInputType==Enum.UserInputType.MouseButton1 then
		local hit=Camera:ScreenPointToRay(UIS:GetMouseLocation().X,UIS:GetMouseLocation().Y).Origin
		local r=Ray.new(Camera.CFrame.Position,(Camera:ScreenPointToRay(UIS:GetMouseLocation().X,UIS:GetMouseLocation().Y).Direction)*500)
		local p,n=Workspace:FindPartOnRayWithIgnoreList(r,{Character})
		if p then pcall(function() HRP.CFrame=CFrame.new(p.Position+Vector3.new(0,3,0)) end) end
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.KeyCode==Enum.KeyCode.Space then State.flyUp=false end
	if i.KeyCode==Enum.KeyCode.LeftShift then State.flyDown=false end
end)

-- ==================== CHARACTER RESPAWN REBIND ====================
LP.CharacterAdded:Connect(function(c)
	Character=c; HRP=c:WaitForChild("HumanoidRootPart"); Humanoid=c:WaitForChild("Humanoid")
end)

-- ==================== STATUS INDICATOR ====================
RunSvc.RenderStepped:Connect(function()
	local s=State
	if s.fly then dot.BackgroundColor3=C.accent; TBS.Text="● FLYING"
	elseif s.noclip then dot.BackgroundColor3=C.warn; TBS.Text="● NOCLIP"
	else dot.BackgroundColor3=C.good; TBS.Text=""
	end
end)

print("[Ninja Hub] UI loaded. Tabs: 主功能 / ESP / 自动收集 / 设置")
