local P,RU,WS,UI,LP=game:GetService("Players"),game:GetService("RunService"),game:GetService("Workspace"),game:GetService("UserInputService"),game.Players.LocalPlayer
local Cam=WS.CurrentCamera
local C={aim=false,vis=true,smooth=.25,fov=250,mel=false,mrange=12,esp={s=false,k=false,t=false,p=false,ht=false},col={s=Color3.fromRGB(170,0,255),k=Color3.fromRGB(255,40,40),t=Color3.fromRGB(255,220,0),p=Color3.fromRGB(0,200,255)},oc={s=Color3.fromRGB(170,0,255),k=Color3.fromRGB(255,40,40),t=Color3.fromRGB(255,220,0),p=Color3.fromRGB(0,200,255)},outline=true,mob=false}

local function getKiller()for _,p in ipairs(P:GetPlayers())do if p~=LP and p.Character then local t=(p.Team and p.Team.Name or ""):lower() if t:find("kill")or p.Character:GetAttribute("IsKiller")then return p end end end end
local function isSurv(p)if p==LP then return false end local t=(p.Team and p.Team.Name or ""):lower()return t:find("surv")~=nil end
local function vis(part)if not part then return false end local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances={LP.Character,Cam}local r=WS:Raycast(Cam.CFrame.Position,part.Position-Cam.CFrame.Position,rp)return not r or r.Instance:IsDescendantOf(part.Parent)end

-- AIM
RU.RenderStepped:Connect(function()
 if not C.aim then return end
 local k=getKiller()if not k or not k.Character then return end
 local h=k.Character:FindFirstChild("HumanoidRootPart")local hu=k.Character:FindFirstChildOfClass("Humanoid")
 if not h or not hu or hu.Health<=0 then return end
 if C.vis and not vis(h)then return end
 local sp,on=Cam:WorldToViewportPoint(h.Position)if not on then return end
 local c=Vector2.new(Cam.ViewportSize.X/2,Cam.ViewportSize.Y/2)
 if(Vector2.new(sp.X,sp.Y)-c).Magnitude<C.fov then
  Cam.CFrame=Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position,h.Position),math.clamp(C.smooth,.01,1))
 end
end)

-- MELEE
RU.Heartbeat:Connect(function()
 if not C.mel then return end
 local ch=LP.Character if not ch then return end
 local hrp=ch:FindFirstChild("HumanoidRootPart")local k=getKiller()
 if not hrp or not k or not k.Character then return end
 local kh=k.Character:FindFirstChild("HumanoidRootPart")if not kh then return end
 if(hrp.Position-kh.Position).Magnitude<=C.mrange then
  local d=kh.Position-hrp.Position
  hrp.CFrame=CFrame.new(hrp.Position,hrp.Position+Vector3.new(d.X,0,d.Z))
  local t=ch:FindFirstChildOfClass("Tool")if t then pcall(function()t:Activate()end)end
 end
end)

-- ESP
local E={}
local function mkESP(o,c,oc,l)
 if E[o]then return end
 local b=Instance.new("BillboardGui")b.Size=UDim2.new(0,200,0,50)b.AlwaysOnTop=true b.Adornee=o b.Parent=o
 local f=Instance.new("Frame")f.Size=UDim2.new(1,0,1,0)f.BackgroundTransparency=1 f.Parent=b
 if C.outline then local s=Instance.new("UIStroke")s.Color=oc s.Thickness=2 s.Parent=f end
 local t=Instance.new("TextLabel")t.Size=UDim2.new(1,0,1,0)t.BackgroundTransparency=1 t.Text=l t.TextColor3=c t.TextStrokeTransparency=0 t.TextScaled=true t.Font=Enum.Font.GothamBold t.Parent=f
 E[o]=b
end
local function rmESP(o)if E[o]then pcall(function()E[o]:Destroy()end)E[o]=nil end end

task.spawn(function()while task.wait(.3)do pcall(function()
 local k=getKiller()
 if k and k.Character then local h=k.Character:FindFirstChild("HumanoidRootPart")if h then if C.esp.k then mkESP(h,C.col.k,C.oc.k,C.esp.ht and""or"KILLER")else rmESP(h)end end end
 for _,p in ipairs(P:GetPlayers())do if isSurv(p)and p.Character then local h=p.Character:FindFirstChild("HumanoidRootPart")if h then if C.esp.s then mkESP(h,C.col.s,C.oc.s,C.esp.ht and""or"SURVIVOR")else rmESP(h)end end end end
 for _,o in ipairs(WS:GetDescendants())do if o:IsA("BasePart")then local n=o.Name:lower()
  if n:find("trap")then if C.esp.t then mkESP(o,C.col.t,C.oc.t,C.esp.ht and""or"TRAP")else rmESP(o)end
  elseif n:find("pallet")then if C.esp.p then mkESP(o,C.col.p,C.oc.p,C.esp.ht and""or"PALLET")else rmESP(o)end end
 end end
end)end end)

-- GUI
local sg=Instance.new("ScreenGui")sg.Name="VD"sg.ResetOnSpawn=false sg.IgnoreGuiInset=true sg.Parent=LP:WaitForChild("PlayerGui")
local M=Instance.new("Frame")M.Size=UDim2.new(0,300,0,400)M.Position=UDim2.new(.5,-150,.5,-200)M.BackgroundColor3=Color3.fromRGB(25,25,30)M.BorderSizePixel=0 M.Visible=false M.Active=true M.Draggable=true M.Parent=sg
Instance.new("UICorner",M).CornerRadius=UDim.new(0,10)
local T=Instance.new("TextLabel",M)T.Size=UDim2.new(1,0,0,36)T.BackgroundColor3=Color3.fromRGB(35,35,45)T.Text="  Violence District"T.TextColor3=Color3.fromRGB(220,220,255)T.Font=Enum.Font.GothamBold T.TextSize=15 T.TextXAlignment=Enum.TextXAlignment.Left
local X=Instance.new("TextButton",T)X.Size=UDim2.new(0,28,0,28)X.Position=UDim2.new(1,-32,0,4)X.BackgroundColor3=Color3.fromRGB(200,50,50)X.Text="×"X.TextColor3=Color3.new(1,1,1)X.Font=Enum.Font.GothamBold X.TextSize=16 X.MouseButton1Click:Connect(function()M.Visible=false end)
Instance.new("UICorner",X).CornerRadius=UDim.new(0,14)
local S=Instance.new("ScrollingFrame",M)S.Size=UDim2.new(1,-10,1,-46)S.Position=UDim2.new(0,5,0,40)S.BackgroundTransparency=1 S.BorderSizePixel=0 S.ScrollBarThickness=4 S.AutomaticCanvasSize=Enum.AutomaticSize.Y S.CanvasSize=UDim2.new()
local L=Instance.new("UIListLayout",S)L.Padding=UDim.new(0,4)L.SortOrder=Enum.SortOrder.LayoutOrder

local function sec(n)
 local f=Instance.new("Frame",S)f.Size=UDim2.new(1,-5,0,32)f.BackgroundColor3=Color3.fromRGB(40,40,55)
 Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)
 local l=Instance.new("TextLabel",f)l.Size=UDim2.new(1,-40,1,0)l.Position=UDim2.new(0,8,0,0)l.BackgroundTransparency=1 l.Text=n l.TextColor3=Color3.fromRGB(220,220,255)l.Font=Enum.Font.GothamBold l.TextSize=13 l.TextXAlignment=Enum.TextXAlignment.Left
 local p=Instance.new("TextButton",f)p.Size=UDim2.new(0,26,0,26)p.Position=UDim2.new(1,-31,0,3)p.BackgroundColor3=Color3.fromRGB(70,70,100)p.Text="+"p.TextColor3=Color3.new(1,1,1)p.Font=Enum.Font.GothamBold p.TextSize=17
 Instance.new("UICorner",p).CornerRadius=UDim.new(0,6)
 local c=Instance.new("Frame",S)c.Size=UDim2.new(1,-5,0,0)c.BackgroundTransparency=1 c.Visible=false
 Instance.new("UIListLayout",c).Padding=UDim.new(0,3)
 Instance.new("AutomaticSize",c)
 local function tg()c.Visible=not c.Visible p.Text=c.Visible and"−"or"+"end
 p.MouseButton1Click:Connect(tg)
 f.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton2 then tg()end end)
 return c
end

local function tgl(par,n,def,cb)
 local b=Instance.new("TextButton",par)b.Size=UDim2.new(1,-10,0,28)b.BackgroundColor3=Color3.fromRGB(32,32,42)b.Text=""
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
 local l=Instance.new("TextLabel",b)l.Size=UDim2.new(.7,0,1,0)l.Position=UDim2.new(0,6,0,0)l.BackgroundTransparency=1 l.Text=n l.TextColor3=Color3.fromRGB(200,200,220)l.Font=Enum.Font.Gotham l.TextSize=12 l.TextXAlignment=Enum.TextXAlignment.Left
 local i=Instance.new("Frame",b)i.Size=UDim2.new(0,34,0,16)i.Position=UDim2.new(1,-42,.5,-8)i.BackgroundColor3=def and Color3.fromRGB(80,200,120)or Color3.fromRGB(80,80,90)
 Instance.new("UICorner",i).CornerRadius=UDim.new(0,8)
 local k=Instance.new("Frame",i)k.Size=UDim2.new(0,12,0,12)k.Position=UDim2.new(0,def and 20 or 2,.5,-6)k.BackgroundColor3=Color3.new(1,1,1)
 Instance.new("UICorner",k).CornerRadius=UDim.new(0,6)
 local s=def b.MouseButton1Click:Connect(function()s=not s k.Position=UDim2.new(0,s and 20 or 2,.5,-6)i.BackgroundColor3=s and Color3.fromRGB(80,200,120)or Color3.fromRGB(80,80,90)if cb then cb(s)end end)
end

local function sld(par,n,mn,mx,def,cb)
 local f=Instance.new("Frame",par)f.Size=UDim2.new(1,-10,0,44)f.BackgroundColor3=Color3.fromRGB(32,32,42)
 Instance.new("UICorner",f).CornerRadius=UDim.new(0,5)
 local l=Instance.new("TextLabel",f)l.Size=UDim2.new(1,-10,0,20)l.Position=UDim2.new(0,6,0,0)l.BackgroundTransparency=1 l.Text=n..": "..string.format("%.2f",def)l.TextColor3=Color3.fromRGB(200,200,220)l.Font=Enum.Font.Gotham l.TextSize=12 l.TextXAlignment=Enum.TextXAlignment.Left
 local b=Instance.new("Frame",f)b.Size=UDim2.new(1,-16,0,6)b.Position=UDim2.new(0,8,1,-12)b.BackgroundColor3=Color3.fromRGB(60,60,75)
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,3)
 local fl=Instance.new("Frame",b)fl.Size=UDim2.new((def-mn)/(mx-mn),0,1,0)fl.BackgroundColor3=Color3.fromRGB(120,100,255)
 Instance.new("UICorner",fl).CornerRadius=UDim.new(0,3)
 local drg=false local function u(i)local r=math.clamp((i.Position.X-b.AbsolutePosition.X)/b.AbsoluteSize.X,0,1)fl.Size=UDim2.new(r,0,1,0)local v=mn+(mx-mn)*r l.Text=n..": "..string.format("%.2f",v)if cb then cb(v)end end
 b.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drg=true u(i)end end)
 UI.InputChanged:Connect(function(i)if drg then u(i)end end)
 UI.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drg=false end end)
end

local function cpick(par,n,def,cb)
 local f=Instance.new("Frame",par)f.Size=UDim2.new(1,-10,0,28)f.BackgroundColor3=Color3.fromRGB(32,32,42)
 Instance.new("UICorner",f).CornerRadius=UDim.new(0,5)
 local l=Instance.new("TextLabel",f)l.Size=UDim2.new(.7,0,1,0)l.Position=UDim2.new(0,6,0,0)l.BackgroundTransparency=1 l.Text=n l.TextColor3=Color3.fromRGB(200,200,220)l.Font=Enum.Font.Gotham l.TextSize=12 l.TextXAlignment=Enum.TextXAlignment.Left
 local b=Instance.new("TextButton",f)b.Size=UDim2.new(0,26,0,18)b.Position=UDim2.new(1,-34,.5,-9)b.BackgroundColor3=def b.Text=""
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,4)
 local pop=Instance.new("Frame",sg)pop.Size=UDim2.new(0,180,0,180)pop.Position=UDim2.new(.5,-90,.5,-90)pop.BackgroundColor3=Color3.fromRGB(20,20,28)pop.Visible=false pop.ZIndex=50
 Instance.new("UICorner",pop).CornerRadius=UDim.new(0,8)
 local g=Instance.new("ScrollingFrame",pop)g.Size=UDim2.new(1,-8,1,-40)g.Position=UDim2.new(0,4,0,30)g.BackgroundTransparency=1 g.ZIndex=51 g.ScrollBarThickness=3
 local gl=Instance.new("UIGridLayout",g)gl.CellSize=UDim2.new(0,24,0,24)gl.CellPadding=UDim2.new(0,4,0,4)
 for _,c in ipairs({Color3.fromRGB(255,40,40),Color3.fromRGB(255,140,0),Color3.fromRGB(255,220,0),Color3.fromRGB(80,220,80),Color3.fromRGB(0,200,255),Color3.fromRGB(120,100,255),Color3.fromRGB(170,0,255),Color3.fromRGB(255,105,180),Color3.fromRGB(255,255,255),Color3.fromRGB(150,150,150),Color3.fromRGB(0,0,0),Color3.fromRGB(0,255,180),Color3.fromRGB(255,0,150),Color3.fromRGB(100,200,255)})do
  local cb2=Instance.new("TextButton",g)cb2.BackgroundColor3=c cb2.Text=""cb2.ZIndex=52 cb2.BorderSizePixel=1 cb2.BorderColor3=Color3.fromRGB(80,80,100)
  Instance.new("UICorner",cb2).CornerRadius=UDim.new(0,4)
  cb2.MouseButton1Click:Connect(function()b.BackgroundColor3=c if cb then cb(c)end pop.Visible=false end)
 end
 b.MouseButton1Click:Connect(function()pop.Visible=not pop.Visible end)
end

-- Sections
local aS=sec("Aim Pistol (Killer)")
tgl(aS,"Enable Aimbot",false,function(v)C.aim=v end)
tgl(aS,"Visibility Check",true,function(v)C.vis=v end)
sld(aS,"Smoothness",.01,1,.25,function(v)C.smooth=v end)
sld(aS,"FOV",50,800,250,function(v)C.fov=v end)

local mS=sec("Auto Melee")
tgl(mS,"Enable Melee",false,function(v)C.mel=v end)
sld(mS,"Range",3,20,12,function(v)C.mrange=v end)

local eS=sec("ESP")
tgl(eS,"Survivor",false,function(v)C.esp.s=v end)
cpick(eS,"Survivor Color",C.col.s,function(v)C.col.s=v end)
cpick(eS,"Survivor Outline",C.oc.s,function(v)C.oc.s=v end)
tgl(eS,"Killer",false,function(v)C.esp.k=v end)
cpick(eS,"Killer Color",C.col.k,function(v)C.col.k=v end)
cpick(eS,"Killer Outline",C.oc.k,function(v)C.oc.k=v end)
tgl(eS,"BearTrap",false,function(v)C.esp.t=v end)
cpick(eS,"Trap Color",C.col.t,function(v)C.col.t=v end)
tgl(eS,"Pallet",false,function(v)C.esp.p=v end)
cpick(eS,"Pallet Color",C.col.p,function(v)C.col.p=v end)
tgl(eS,"Hide Text",false,function(v)C.esp.ht=v end)
tgl(eS,"Outline",true,function(v)C.outline=v end)

-- Mobile interface
local mobS=sec("Mobile Binds")
tgl(mobS,"Mobile Interface",false,function(v)
 C.mob=v
 for _,o in ipairs(sg:GetChildren())do if o.Name=="MobBind"then o.Visible=v end end
end)

-- Floating button (mobile)
local fb=Instance.new("TextButton",sg)
fb.Size=UDim2.new(0,50,0,50)fb.Position=UDim2.new(0,20,.5,-25)fb.BackgroundColor3=Color3.fromRGB(120,100,255)fb.Text="V"fb.TextColor3=Color3.new(1,1,1)fb.Font=Enum.Font.GothamBold fb.TextSize=20 fb.Draggable=true fb.Active=true
Instance.new("UICorner",fb).CornerRadius=UDim.new(0,25)
fb.MouseButton1Click:Connect(function()M.Visible=not M.Visible end)

-- PC hotkeys
UI.InputBegan:Connect(function(i,gp)
 if gp then return end
 if i.KeyCode==Enum.KeyCode.K then M.Visible=not M.Visible end
 if i.KeyCode==Enum.KeyCode.Q then C.aim=not C.aim end
 if i.KeyCode==Enum.KeyCode.E then C.mel=not C.mel end
end)

-- Mobile bind buttons (dynamically created, draggable)
local function mkMobBind(n,cb)
 local b=Instance.new("TextButton",sg)b.Name="MobBind"b.Size=UDim2.new(0,60,0,60)b.Position=UDim2.new(.5,0,.7,0)b.BackgroundColor3=Color3.fromRGB(30,30,40)b.Text=n b.TextColor3=Color3.new(1,1,1)b.Font=Enum.Font.GothamBold b.TextSize=12 b.Active=true b.Draggable=true b.Visible=false
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)
 local ln=Instance.new("Frame",b)ln.Size=UDim2.new(1,-8,0,3)ln.Position=UDim2.new(0,4,1,-6)ln.BackgroundColor3=Color3.fromRGB(80,80,90)
 Instance.new("UICorner",ln).CornerRadius=UDim.new(0,2)
 local on=false
 b.MouseButton1Click:Connect(function()on=not on ln.BackgroundColor3=on and Color3.fromRGB(80,200,120)or Color3.fromRGB(80,80,90)if cb then cb(on)end end)
end
mkMobBind("AIM",function(v)C.aim=v end)
mkMobBind("MELEE",function(v)C.mel=v end)
mkMobBind("ESP",function(v)C.esp.k=v C.esp.s=v end)
