if not game:IsLoaded()then game.Loaded:Wait()end
local CAPRI_VERSION="11.7"
local VERSION_URL="https://raw.githubusercontent.com/free111dsd/TEST-BF-/refs/heads/main/version.txt"
local SCRIPT_URL="https://raw.githubusercontent.com/free111dsd/TEST-BF-/refs/heads/main/test2_v9_update.lua"
local Players=game:GetService("Players")
local StarterGui=game:GetService("StarterGui")
local TeleportService=game:GetService("TeleportService")
local HttpService=game:GetService("HttpService")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Lighting=game:GetService("Lighting")
local player=Players.LocalPlayer
local okV,VIM=pcall(function()return game:GetService("VirtualInputManager")end)
if not okV then VIM=nil end
local env=(getgenv and getgenv())or _G
local function capriHex(s)
local out,acc,bits,n={},0,0,0
for i=1,#s do
local c=string.byte(s,i)
local v=c>=65 and c<=90 and c-65 or c>=97 and c<=122 and c-71 or c>=48 and c<=57 and c+4 or c==43 and 62 or c==47 and 63
if v then
acc,bits=(acc*64+v)%65536,bits+6
if bits>=8 then
bits-=8
n+=1
out[n]=string.format("%02x",acc//2^bits%256)
end
end
end
return table.concat(out)
end
if type(env.__TestHubStop)=="function" then
pcall(env.__TestHubStop)
env.__TestHubStop=nil
end
if type(env.__CapriStop)=="function" then
pcall(env.__CapriStop)
env.__CapriStop=nil
end
do
local roots={}
pcall(function()if gethui then roots[#roots+1]=gethui()end end)
pcall(function()roots[#roots+1]=game:GetService("CoreGui")end)
pcall(function()roots[#roots+1]=player:FindFirstChildOfClass("PlayerGui")end)
for _,r in ipairs(roots)do
for _,n in ipairs({"CapriUI","CapriGui","CapriScene","CapriFilm"})do
pcall(function()
for _,c in ipairs(r:GetChildren())do
if c.Name==n then c:Destroy()end
end
end)
end
end
end
local function toast(title,text)
pcall(function()StarterGui:SetCore("SendNotification",{Title=title,Text=tostring(text):sub(1,150),Duration=8})end)
end
local function fetch(url)
local ok,res=pcall(function()return game:HttpGet(url)end)
if ok and type(res)=="string" and#res>0 then return res end
local req=(syn and syn.request)or(http and http.request)or http_request or request or(fluxus and fluxus.request)
if req then
local ok2,r=pcall(req,{Url=url,Method="GET"})
if ok2 and r and r.Body and#r.Body>0 then return r.Body end
end
end
local function makeUI()
local UIS=game:GetService("UserInputService")
local R={}
local C3=Color3.fromRGB
local function pal(bg,card,hero,row,accent,alt,text,dim)
return{bg=bg,card=card,hero=hero,row=row,accent=accent,alt=alt,text=text,dim=dim}
end
local THEMES={
["Capri"]=pal(C3(16,10,22),C3(30,19,42),C3(8,5,12),C3(44,28,60),C3(235,40,115),C3(70,255,130),C3(245,240,250),C3(160,140,180)),
["Frost"]=pal(C3(212,214,220),C3(232,234,239),C3(14,16,26),C3(248,249,252),C3(158,102,32),C3(58,140,90),C3(20,24,36),C3(105,110,125)),
["Neon Night"]=pal(C3(8,12,24),C3(17,24,44),C3(3,6,14),C3(28,38,66),C3(0,170,255),C3(255,70,200),C3(235,245,255),C3(130,150,190)),
["Ocean"]=pal(C3(8,22,30),C3(14,36,48),C3(4,12,18),C3(22,52,68),C3(0,190,190),C3(120,220,255),C3(232,250,255),C3(120,160,175)),
["Sunset"]=pal(C3(32,16,18),C3(50,26,28),C3(18,8,12),C3(70,36,36),C3(255,120,50),C3(255,200,90),C3(255,242,232),C3(190,150,135)),
["Toxic"]=pal(C3(10,16,10),C3(18,30,18),C3(5,9,5),C3(28,46,26),C3(110,220,30),C3(220,255,60),C3(238,255,230),C3(135,165,125)),
["Crimson"]=pal(C3(20,8,10),C3(34,13,17),C3(10,3,5),C3(52,20,26),C3(220,30,50),C3(255,150,120),C3(255,236,238),C3(180,130,135)),
["Royal"]=pal(C3(18,14,38),C3(30,24,62),C3(9,7,22),C3(44,36,88),C3(140,100,255),C3(255,205,80),C3(240,236,255),C3(155,145,195)),
["Sakura"]=pal(C3(250,228,236),C3(255,240,245),C3(70,30,52),C3(255,250,252),C3(220,80,140),C3(255,170,200),C3(60,24,42),C3(150,105,125)),
["Gold"]=pal(C3(18,15,8),C3(32,27,14),C3(8,7,3),C3(48,40,20),C3(200,155,30),C3(255,225,120),C3(255,248,225),C3(170,155,115)),
["Mono"]=pal(C3(18,18,18),C3(30,30,30),C3(8,8,8),C3(46,46,46),C3(120,120,120),C3(200,200,200),C3(245,245,245),C3(150,150,150)),
}
local theme,pixel,size="Capri",true,"Normal"
local paints,conns={},{}
local gui,scale,toasts
local function paint(fn)paints[#paints+1]=fn fn(THEMES[theme])end
local function repaint()for _,fn in ipairs(paints)do pcall(fn,THEMES[theme])end end
local function mk(cls,props,parent)
local o=Instance.new(cls)
for k,v in pairs(props)do o[k]=v end
o.Parent=parent
return o
end
local function box(cls,props,parent,key,radius)
props.BorderSizePixel=0
local o=mk(cls,props,parent)
local c=mk("UICorner",{},o)
local s=mk("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border},o)
paint(function(t)
o.BackgroundColor3=t[key]
c.CornerRadius=UDim.new(0,pixel and 0 or(radius or 12))
s.Color,s.Thickness,s.Transparency=t.accent,pixel and 2 or 1,pixel and 0.35 or 0.8
end)
return o
end
local function text(cls,props,parent,key,px)
if props.BackgroundTransparency==nil then props.BackgroundTransparency=1 end
local o=mk(cls,props,parent)
paint(function(t)
o.TextColor3=t[key]
o.Font=pixel and Enum.Font.Arcade or Enum.Font.GothamMedium
o.TextSize=px or 13
end)
return o
end
local function list(parent,gap,dir)
return mk("UIListLayout",{Padding=UDim.new(0,gap),SortOrder=Enum.SortOrder.LayoutOrder,
FillDirection=dir or Enum.FillDirection.Vertical},parent)
end
local function isPress(i)
return i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch
end
local function rescale()
local v=workspace.CurrentCamera.ViewportSize
local fit=math.min(1,(v.X-20)/640,(v.Y-20)/420)
scale.Scale=fit*({Small=0.85,Normal=1,Large=1.15})[size]
end
function R:Notify(o)
if not toasts then return end
local f=box("TextLabel",{Size=UDim2.new(1,0,0,62),Text="",TextWrapped=true},toasts,"card")
paint(function(t)f.TextColor3,f.Font,f.TextSize=t.text,pixel and Enum.Font.Arcade or Enum.Font.Gotham,12 end)
f.Text=tostring(o.Title).."\n"..tostring(o.Content)
task.delay(o.Duration or 5,function()f:Destroy()end)
end
function R:Destroy()
for _,c in ipairs(conns)do c:Disconnect()end
if gui then gui:Destroy()end
if R.toggleGui then R.toggleGui:Destroy()end
end
function R:CreateWindow(o)
gui=mk("ScreenGui",{Name="Rayfield",ResetOnSpawn=false,DisplayOrder=50,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},o.Parent)
local main=box("Frame",{Name="Main",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(640,420),Active=true},gui,"bg",18)
scale=mk("UIScale",{},main)
rescale()
-- fade, grow and slide the window in
local revealId=0
function R:Reveal()
if not(gui and gui.Parent)then return end
revealId+=1
local mine=revealId
local tweens=game:GetService("TweenService")
local home=R.home or main.Position
R.home=home
rescale()
local full=scale.Scale
local old=main:FindFirstChild("RevealCover")
if old then old:Destroy()end
local cover=mk("Frame",{Name="RevealCover",Size=UDim2.fromScale(1,1),BorderSizePixel=0,ZIndex=100,
Active=false,BackgroundColor3=THEMES[theme].bg},main)
mk("UICorner",{CornerRadius=UDim.new(0,pixel and 0 or 18)},cover)
main.Position,scale.Scale=home+UDim2.fromOffset(0,36),full*0.86
gui.Enabled=true
local info=TweenInfo.new(0.55,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
tweens:Create(main,info,{Position=home}):Play()
tweens:Create(scale,info,{Scale=full}):Play()
tweens:Create(cover,TweenInfo.new(0.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{BackgroundTransparency=1}):Play()
task.delay(0.65,function()
if mine==revealId then R.home=nil cover:Destroy()end
end)
end
toasts=mk("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-10,0,10),Size=UDim2.fromOffset(250,400)},gui)
list(toasts,6)
local top=mk("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,44),Active=true},main)
text("TextLabel",{Position=UDim2.fromOffset(14,0),Size=UDim2.fromOffset(90,44),Text="CAPRI",TextXAlignment=Enum.TextXAlignment.Left},top,"accent",18)
local bar=mk("ScrollingFrame",{BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(100,7),Size=UDim2.new(1,-144,0,30),
ScrollBarThickness=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.X,ScrollingDirection=Enum.ScrollingDirection.X},top)
list(bar,4,Enum.FillDirection.Horizontal)
local toggleWindow
local close=text("TextButton",{Position=UDim2.new(1,-38,0,7),Size=UDim2.fromOffset(30,30),Text="X"},top,"text",14)
close.MouseButton1Click:Connect(function()toggleWindow(false)R:Notify({Title="Capri",Content="Tap the menu button or press K to bring it back."})end)
local hero=box("Frame",{Position=UDim2.fromOffset(10,48),Size=UDim2.new(1,-20,0,58)},main,"hero")
local title=mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(14,8),Size=UDim2.new(1,-120,0,24),TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Left,Text=""},hero)
local sub=text("TextLabel",{Position=UDim2.fromOffset(14,33),Size=UDim2.new(1,-28,0,16),Text="",TextXAlignment=Enum.TextXAlignment.Left},hero,"alt",12)
local clock=mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(1,-110,0,8),Size=UDim2.fromOffset(96,24),TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Right},hero)
paint(function()
local f=pixel and Enum.Font.Arcade or Enum.Font.GothamBold
title.Font,clock.Font=f,f
title.TextSize,clock.TextSize=20,16
end)
task.spawn(function()
while gui.Parent do clock.Text=os.date("%H:%M")sub.Text="choom, what are we doing today?" task.wait(1)end
end)
local drag,from,start
top.InputBegan:Connect(function(i)if isPress(i)then drag,from,start=true,i.Position,main.Position end end)
conns[#conns+1]=UIS.InputChanged:Connect(function(i)
if drag and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch)then
local d=i.Position-from
main.Position=start+UDim2.fromOffset(d.X,d.Y)
end
end)
local sliding
conns[#conns+1]=UIS.InputChanged:Connect(function(i)
if sliding and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch)then sliding(i.Position.X)end
end)
conns[#conns+1]=UIS.InputEnded:Connect(function(i)if isPress(i)then drag,sliding=false,nil end end)
conns[#conns+1]=UIS.InputBegan:Connect(function(i,gp)
if not gp and i.KeyCode==Enum.KeyCode.K then toggleWindow()end
end)
do
local tg=mk("ScreenGui",{Name="CapriToggle",ResetOnSpawn=false,DisplayOrder=60},o.Parent)
R.toggleGui=tg
local b=mk("TextButton",{Position=UDim2.new(0,10,0.5,-24),Size=UDim2.fromOffset(48,48),Text="",AutoButtonColor=false,
BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},tg)
mk("UICorner",{CornerRadius=UDim.new(0,16)},b)
mk("UIGradient",{Rotation=90,Color=ColorSequence.new(Color3.fromRGB(36,40,58),Color3.fromRGB(14,16,26))},b)
local ring=mk("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.new(1,1,1),Thickness=2},b)
mk("UIGradient",{Rotation=45,Color=ColorSequence.new(Color3.fromRGB(80,230,255),Color3.fromRGB(140,110,255))},ring)
local press=mk("UIScale",{},b)
-- three menu lines that fold into an X while the window is open
local bars={}
for n=1,3 do
bars[n]=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(22,3),BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(225,245,255)},b)
mk("UICorner",{CornerRadius=UDim.new(1,0)},bars[n])
end
local TweenService=game:GetService("TweenService")
local function ease(obj,time,goal,style,dir)
local t=TweenService:Create(obj,TweenInfo.new(time,style or Enum.EasingStyle.Quint,dir or Enum.EasingDirection.Out),goal)
t:Play()
return t
end
local function icon(open,time)
local mid=UDim2.fromScale(0.5,0.5)
ease(bars[1],time,{Position=open and mid or UDim2.new(0.5,0,0.5,-7),Rotation=open and 45 or 0})
ease(bars[2],time,{Position=mid,BackgroundTransparency=open and 1 or 0})
ease(bars[3],time,{Position=open and mid or UDim2.new(0.5,0,0.5,7),Rotation=open and-45 or 0})
end
icon(true,0)
b.MouseEnter:Connect(function()ease(press,0.2,{Scale=1.1})end)
b.MouseLeave:Connect(function()ease(press,0.2,{Scale=1})end)
local want,running,home,full,step=true,{},nil,nil,0
toggleWindow=function(open)
if #running==0 then want=gui.Enabled end
if open==nil then open=not want end
if open==want then return end
want=open
step+=1
local mine=step
local moving=#running>0
for _,t in ipairs(running)do t:Cancel()end
running={}
if not moving then
home=main.Position
rescale()
full=scale.Scale
end
local c=b.AbsolutePosition+b.AbsoluteSize/2
local corner=UDim2.fromOffset(c.X,c.Y)
if open and not moving then main.Position,scale.Scale=corner,0.02 end
if open then gui.Enabled=true end
icon(open,0.3)
local time=open and 0.38 or 0.26
local style=open and Enum.EasingStyle.Back or Enum.EasingStyle.Quint
local dir=open and Enum.EasingDirection.Out or Enum.EasingDirection.In
running={
ease(main,time,{Position=open and home or corner},Enum.EasingStyle.Quint,dir),
ease(scale,time,{Scale=open and full or 0.02},style,dir),
}
task.delay(time,function()
if mine~=step then return end
running={}
if not open then
gui.Enabled=false
main.Position,scale.Scale=home,full
end
end)
end
local held,at,origin,moved
b.InputBegan:Connect(function(i)if isPress(i)then held,at,origin,moved=i,i.Position,b.Position,false end end)
conns[#conns+1]=UIS.InputChanged:Connect(function(i)
if held and(i==held or i.UserInputType==Enum.UserInputType.MouseMovement)then
local d=i.Position-at
if math.abs(d.X)+math.abs(d.Y)>8 then moved=true end
if moved then b.Position=origin+UDim2.fromOffset(d.X,d.Y)end
end
end)
conns[#conns+1]=UIS.InputEnded:Connect(function(i)if isPress(i)then held=nil end end)
b.Activated:Connect(function()if not moved then toggleWindow()end moved=false end)
end
do
local function deco(cls,props,par,key,prop)
props.BorderSizePixel=0
local d=mk(cls,props,par or main)
if key then paint(function(t)d[prop or"BackgroundColor3"]=t[key]end)end
return d
end
for i,h in ipairs({12,18,26,34,26,18,12})do
local x=230+i*22
for r=1,3 do
local w,rh=18-(r-1)*6,h/3
deco("Frame",{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.fromOffset(x,-(r-1)*rh),Size=UDim2.fromOffset(w,math.ceil(rh))},main,i%2==0 and"alt"or"accent")
end
end
for _,c in ipairs({{0,0,"accent"},{1,0,"alt"},{0,1,"alt"},{1,1,"accent"}})do
local x,y=c[1],c[2]
for _,sz in ipairs({{34,4},{4,34}})do
deco("Frame",{AnchorPoint=Vector2.new(x,y),Position=UDim2.new(x,x==0 and-7 or 7,y,y==0 and-7 or 7),Size=UDim2.fromOffset(sz[1],sz[2]),ZIndex=5},main,c[3])
end
end
local stroke=main:FindFirstChildOfClass("UIStroke")
local grad=mk("UIGradient",{},stroke)
paint(function(t)
stroke.Color,stroke.Thickness,stroke.Transparency=Color3.new(1,1,1),3,0
grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,t.accent),ColorSequenceKeypoint.new(0.5,t.alt),ColorSequenceKeypoint.new(1,t.accent)})
end)
local tag=deco("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,4,1,8),Size=UDim2.fromOffset(300,18),Font=Enum.Font.Arcade,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Text=""},main,"alt","TextColor3")
local face=deco("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-4,1,8),Size=UDim2.fromOffset(140,18),Font=Enum.Font.Arcade,TextSize=14,TextXAlignment=Enum.TextXAlignment.Right,Text=""},main,"accent","TextColor3")
local lines={"// CAPRI.EXE ONLINE","// STAY SHARP, CHOOM","// CHROME POLISHED","// MOHAWK: MAXIMUM"}
local faces={"^ w ^","^ _ ;","> w <","* o *"}
task.spawn(function()
local n,t=0,0
while gui.Parent do
if gui.Enabled then
grad.Rotation=(grad.Rotation+4)%360
if t%80==0 then n=n%#lines+1 tag.Text,face.Text=lines[n],faces[n]end
t+=1
end
task.wait(0.05)
end
end)
end
local W,current={},nil
local Http=game:GetService("HttpService")
local SETTINGS="capri_settings.json"
local memory,restorers,pending={},{},false
pcall(function()
local data=Http:JSONDecode(readfile(SETTINGS))
if type(data)=="table"then memory=data end
end)
local function store()
pending=false
pcall(function()writefile(SETTINGS,Http:JSONEncode(memory))end)
end
local function remember(key,value)
memory[key]=value
if not pending then pending=true task.delay(0.5,store)end
end
local function onRestore(key,fn)restorers[#restorers+1]={key=key,fn=fn}end
-- write now instead of waiting, so a reload cannot miss the last change
function W:Save()store()end
-- call once every control exists, because some toggles switch others
function W:Remember()
for _,r in ipairs(restorers)do
local v=memory[r.key]
if v~=nil then
local ok,err=pcall(r.fn,v)
if not ok then warn("[Capri] could not restore "..r.key..": "..tostring(err))end
end
end
end
function W:CreateTab(name)
local T={}
local page=mk("ScrollingFrame",{BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(10,114),Size=UDim2.new(1,-20,1,-124),
CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,Visible=false},main)
local cols,count={},{0,0}
for i=1,2 do
cols[i]=mk("Frame",{BackgroundTransparency=1,Position=UDim2.new((i-1)*0.5,(i-1)*4+2,0,2),Size=UDim2.new(0.5,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y},page)
list(cols[i],8)
end
local tab=text("TextButton",{Size=UDim2.fromOffset(#name*8+18,28),Text=name,AutoButtonColor=false},bar,"text",13)
local corner=mk("UICorner",{},tab)
paint(function(t)
corner.CornerRadius=UDim.new(0,pixel and 0 or 10)
tab.BackgroundColor3=t.accent
tab.BackgroundTransparency=current==T and 0 or 1
tab.TextColor3=current==T and Color3.new(1,1,1)or t.text
end)
local function open()
if current then current.page.Visible=false end
current,T.page=T,page
page.Visible,title.Text=true,name
repaint()
end
T.page=page
tab.MouseButton1Click:Connect(open)
local card,col
local function newCard(label)
col=count[1]<=count[2]and 1 or 2
card=box("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y},cols[col],"card")
list(card,6)
mk("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)},card)
text("TextLabel",{Size=UDim2.new(1,0,0,18),Text=label,TextXAlignment=Enum.TextXAlignment.Left},card,"accent",14)
count[col]+=1
end
local function row(h,cls)
if not card then newCard(name)end
count[col]+=h/36
return box(cls or"Frame",{Size=UDim2.new(1,0,0,h)},card,"row",8)
end
local function label(parent,str,w)
return text("TextLabel",{Position=UDim2.fromOffset(8,0),Size=UDim2.new(1,-w,0,32),Text=str,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left},parent,"text",12)
end
function T:CreateSection(str)newCard(str)end
function T:CreateParagraph(p)
local f=row(56)
local l=label(f,p.Title.."\n"..p.Content,16)
l.Size=UDim2.new(1,-16,1,0)
return{Set=function(_,v)l.Text=p.Title.."\n"..v end}
end
function T:CreateLock(p)
local f=row(152)
local function holder()
return mk("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,12),Size=UDim2.fromOffset(66,80)},f)
end
-- smooth padlock
local smooth=holder()
local shackle=mk("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(17,9),Size=UDim2.fromOffset(32,44)},smooth)
mk("UICorner",{CornerRadius=UDim.new(0,16)},shackle)
local ring=mk("UIStroke",{Thickness=7},shackle)
local body=mk("Frame",{BorderSizePixel=0,Position=UDim2.fromOffset(2,34),Size=UDim2.fromOffset(62,46),ZIndex=2},smooth)
mk("UICorner",{CornerRadius=UDim.new(0,10)},body)
local hole=mk("Frame",{BorderSizePixel=0,Position=UDim2.fromOffset(24,10),Size=UDim2.fromOffset(14,14),ZIndex=2},body)
mk("UICorner",{CornerRadius=UDim.new(1,0)},hole)
local slot=mk("Frame",{BorderSizePixel=0,Position=UDim2.fromOffset(28,20),Size=UDim2.fromOffset(6,15),ZIndex=2},body)
-- pixel padlock, one letter per block
local blocky=holder()
local ART={"...wwwww...","..wwwwwww..","..ww...ww..","..ww...ww..","..ww...ww..",
"bbbbbbbbbbb","bbbbbbbbbbb","bbbbkkkbbbb","bbbbkkkbbbb","bbbbbkbbbbb","bbbbbkbbbbb","bbbbbbbbbbb","bbbbbbbbbbb"}
local pixels={}
for y,line in ipairs(ART)do
for x=1,#line do
local c=line:sub(x,x)
if c~="."then
pixels[#pixels+1]={mk("Frame",{BorderSizePixel=0,Position=UDim2.fromOffset((x-1)*6,(y-1)*6),Size=UDim2.fromOffset(6,6)},blocky),c}
end
end
end
text("TextLabel",{Position=UDim2.fromOffset(8,100),Size=UDim2.new(1,-16,0,18),Text=p.Title},f,"accent",15)
text("TextLabel",{Position=UDim2.fromOffset(8,118),Size=UDim2.new(1,-16,0,30),Text=p.Content,TextWrapped=true},f,"text",11)
-- runs again whenever the colors or Pixel style change
paint(function(t)
smooth.Visible,blocky.Visible=not pixel,pixel
ring.Color=t.text
body.BackgroundColor3=t.accent
hole.BackgroundColor3,slot.BackgroundColor3=t.bg,t.bg
for _,px in ipairs(pixels)do
px[1].BackgroundColor3=px[2]=="w"and t.text or px[2]=="b"and t.accent or t.bg
end
end)
end
function T:CreateButton(p)
local b=row(32,"TextButton")
b.Text=""
label(b,p.Name,30)
text("TextLabel",{Position=UDim2.new(1,-24,0,0),Size=UDim2.fromOffset(18,32),Text=">"},b,"accent")
b.MouseButton1Click:Connect(function()task.spawn(p.Callback)end)
end
function T:CreateToggle(p)
local f=row(32)
label(f,p.Name,54)
local b=mk("TextButton",{Text="",AutoButtonColor=false,BorderSizePixel=0,Position=UDim2.new(1,-44,0,7),Size=UDim2.fromOffset(36,18)},f)
local knob=mk("Frame",{BorderSizePixel=0,Size=UDim2.fromOffset(14,14),BackgroundColor3=Color3.new(1,1,1)},b)
local r1,r2=mk("UICorner",{},b),mk("UICorner",{},knob)
local E={CurrentValue=p.CurrentValue==true}
local function show(t)
t=t or THEMES[theme]
b.BackgroundColor3=E.CurrentValue and t.accent or t.dim
knob.Position=UDim2.fromOffset(E.CurrentValue and 20 or 2,2)
r1.CornerRadius=UDim.new(pixel and 0 or 1,0)
r2.CornerRadius=r1.CornerRadius
end
paint(show)
local key=name.."/"..p.Name
function E:Set(v)E.CurrentValue=v show()remember(key,v)task.spawn(p.Callback,v)end
onRestore(key,function(v)if v~=E.CurrentValue then E:Set(v==true)end end)
b.MouseButton1Click:Connect(function()E:Set(not E.CurrentValue)end)
return E
end
function T:CreateSlider(p)
local f=row(46)
local l=label(f,p.Name,16)
l.Size=UDim2.new(1,-16,0,26)
local track=mk("TextButton",{Text="",AutoButtonColor=false,BorderSizePixel=0,Position=UDim2.fromOffset(8,30),Size=UDim2.new(1,-16,0,8)},f)
local fill=mk("Frame",{BorderSizePixel=0},track)
local lo,hi,step=p.Range[1],p.Range[2],p.Increment or 1
local E={CurrentValue=p.CurrentValue or lo}
local function show()
local t=THEMES[theme]
track.BackgroundColor3,fill.BackgroundColor3=t.dim,t.accent
fill.Size=UDim2.fromScale(math.clamp((E.CurrentValue-lo)/(hi-lo),0,1),1)
l.Text=p.Name..": "..E.CurrentValue..(p.Suffix or"")
end
paint(show)
local key=name.."/"..p.Name
function E:Set(v)
v=math.clamp(lo+math.floor((v-lo)/step+0.5)*step,lo,hi)
if v==E.CurrentValue then return end
E.CurrentValue=v show()remember(key,v)task.spawn(p.Callback,v)
end
onRestore(key,function(v)E:Set(tonumber(v)or E.CurrentValue)end)
track.InputBegan:Connect(function(i)
if not isPress(i)then return end
sliding=function(x)E:Set(lo+(hi-lo)*math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1))end
sliding(i.Position.X)
end)
return E
end
function T:CreateMultiSearch(p)
local b=row(32,"TextButton")
b.Text=""
local head=label(b,p.Name,30)
local arrow=text("TextLabel",{Position=UDim2.new(1,-24,0,0),Size=UDim2.fromOffset(18,32),Text="v"},b,"accent")
local search=row(32,"TextBox")
search.Text,search.PlaceholderText,search.ClearTextOnFocus="",p.Placeholder or"Search: bandit, pirate, 700",false
paint(function(t)search.TextColor3,search.Font,search.TextSize=t.text,Enum.Font.GothamMedium,13 end)
local bulk=row(32)
local holder=row(180,"ScrollingFrame")
holder.ScrollBarThickness=4
holder.CanvasSize,holder.AutomaticCanvasSize=UDim2.new(),Enum.AutomaticSize.Y
list(holder,2)
search.Visible,bulk.Visible,holder.Visible=false,false,false
local picked,count,items={},0,{}
local function set(it,v)
if(picked[it.value]==true)==v then return end
picked[it.value]=v or nil
count+=v and 1 or-1
head.Text=p.Name..(count>0 and(" ("..count..")")or"")
it.show()
local key=name.."/"..p.Name
local all=type(memory[key])=="table"and memory[key]or{}
all[tostring(it.value)]=v or nil
remember(key,all)
p.Callback(it.value,v)
end
for _,o in ipairs(p.Options)do
local button=text("TextButton",{Size=UDim2.new(1,-6,0,26),TextXAlignment=Enum.TextXAlignment.Left},holder,"text",12)
local it={value=o.Value,key=o.Text:lower(),button=button}
function it.show()button.Text=(picked[o.Value]and" [x] "or" [ ] ")..o.Text end
it.show()
button.MouseButton1Click:Connect(function()set(it,not picked[it.value])end)
items[#items+1]=it
end
onRestore(name.."/"..p.Name,function(all)
for _,it in ipairs(items)do
if all[tostring(it.value)]then set(it,true)end
end
end)
-- commas separate search words; an enemy is shown if it matches any of them
local function filter()
local words={}
for w in search.Text:lower():gmatch("[^,]+")do
w=w:match("^%s*(.-)%s*$")
if w~=""then words[#words+1]=w end
end
for _,it in ipairs(items)do
local hit=#words==0
for _,w in ipairs(words)do
if it.key:find(w,1,true)then hit=true break end
end
it.button.Visible=hit
end
end
search:GetPropertyChangedSignal("Text"):Connect(filter)
local function action(x,name,fn)
local btn=text("TextButton",{Position=UDim2.fromScale(x,0),Size=UDim2.fromScale(0.5,1),Text=name},bulk,"accent",12)
btn.MouseButton1Click:Connect(fn)
end
action(0,"Select shown",function()
for _,it in ipairs(items)do if it.button.Visible then set(it,true)end end
end)
action(0.5,"Clear all",function()
for _,it in ipairs(items)do set(it,false)end
end)
b.MouseButton1Click:Connect(function()
local open=not holder.Visible
search.Visible,bulk.Visible,holder.Visible=open,open,open
arrow.Text=open and"^"or"v"
end)
end
function T:CreateDropdown(p)
local b=row(32,"TextButton")
b.Text=""
local i=table.find(p.Options,p.CurrentOption[1])or 1
local l=label(b,p.Name..": "..p.Options[i],16)
local E={CurrentOption={p.Options[i]}}
function E:Set(v)
i=table.find(p.Options,v[1])or i
E.CurrentOption={p.Options[i]}
l.Text=p.Name..": "..p.Options[i]
remember(name.."/"..p.Name,p.Options[i])
task.spawn(p.Callback,E.CurrentOption)
end
onRestore(name.."/"..p.Name,function(v)if table.find(p.Options,v)then E:Set({v})end end)
b.MouseButton1Click:Connect(function()E:Set({p.Options[i%#p.Options+1]})end)
return E
end
if not current then open()end
return T
end
function W:Appearance(tab)
local function save()
pcall(function()writefile("capri_look.txt",theme.."|"..tostring(pixel).."|"..size)end)
repaint()
rescale()
end
pcall(function()
local a,b,c=readfile("capri_look.txt"):match("^([^|]+)|(%a+)|(%a+)")
if THEMES[a]then theme,pixel,size=a,b=="true",c end
end)
tab:CreateSection("Window look")
tab:CreateDropdown({Name="Colors",Options={"Capri","Frost","Neon Night","Ocean","Sunset","Toxic","Crimson","Royal","Sakura","Gold","Mono"},CurrentOption={theme},Callback=function(v)theme=v[1]save()end})
tab:CreateToggle({Name="Pixel style",CurrentValue=pixel,Callback=function(v)pixel=v save()end})
tab:CreateDropdown({Name="Window size",Options={"Small","Normal","Large"},CurrentOption={size},Callback=function(v)size=v[1]save()end})
repaint()
rescale()
end
return W
end
return R
end
local function main()
local Rayfield=makeUI()
local X={}
local RUN,conns={on=true},{}
local function bind(signal,fn)
local c=signal:Connect(fn)
conns[#conns+1]=c
return c
end
local S={hud=false}
local startFov=workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
local function has(n,...)
for _,w in ipairs({...})do if n:find(w,1,true)then return true end end
return false
end
local function hum()local c=player.Character return c and c:FindFirstChildOfClass("Humanoid")end
local espContainer=Instance.new("Folder")
espContainer.Name="CapriGui"
do
local ok=pcall(function()espContainer.Parent=(gethui and gethui())or game:GetService("CoreGui")end)
if not ok or not espContainer.Parent then espContainer.Parent=player:WaitForChild("PlayerGui")end
end
local function makeTheme(c)
local h=c:ToHSV()
local function shade(sat,val)return Color3.fromHSV(h,sat,val)end
local _,_,v=c:ToHSV()
local light=Color3.fromRGB(240,240,245)
return{
TextColor=light,
Background=shade(0.45,0.13),Topbar=shade(0.45,0.19),Shadow=Color3.fromRGB(10,10,10),
NotificationBackground=shade(0.45,0.15),NotificationActionsBackground=c,
TabBackground=shade(0.4,0.22),TabStroke=shade(0.4,0.3),TabBackgroundSelected=c,
TabTextColor=light,SelectedTabTextColor=v>0.6 and Color3.fromRGB(20,20,25)or light,
ElementBackground=shade(0.4,0.17),ElementBackgroundHover=shade(0.4,0.22),
SecondaryElementBackground=shade(0.4,0.14),ElementStroke=shade(0.4,0.28),SecondaryElementStroke=shade(0.4,0.24),
SliderBackground=shade(0.6,0.45),SliderProgress=c,SliderStroke=c,
ToggleBackground=shade(0.4,0.14),ToggleEnabled=c,ToggleDisabled=Color3.fromRGB(110,110,120),
ToggleEnabledStroke=c,ToggleDisabledStroke=Color3.fromRGB(80,80,90),
ToggleEnabledOuterStroke=shade(0.5,0.35),ToggleDisabledOuterStroke=shade(0.4,0.25),
DropdownSelected=shade(0.4,0.25),DropdownUnselected=shade(0.4,0.17),
InputBackground=shade(0.4,0.14),InputStroke=shade(0.4,0.3),PlaceholderColor=Color3.fromRGB(160,160,170),
}
end

X.toggles,X.sliders={},{}
X.C={
on=true,chatter=true,chatterEvery=90,corner="Bottom right",
tabIcon=0,sleepAfter=240,affection=0,lastAct=os.clock(),
sheet="capri_sheet.png",sheetUrl="",
sheetScale=1,
poses={
wink={img="capri_wink.png",url=""},
sky={img="capri_sky.png",url=""},
screen={img="capri_screen.png",url=""},
hype={img="capri_hype.png",url=""},
think={img="capri_think.png",url=""},
happy={sheet=true,rect={790,470,185,200}},
chibi={sheet=true,rect={40,100,165,230}},
sleep={sheet=true,rect={445,110,160,235}},
heart={sheet=true,rect={310,460,175,230}},
poke={sheet=true,rect={60,450,185,250}},
laptop={sheet=true,rect={530,805,210,205}},
},
draw={
wink={l="open",r="wink",m="grin"},
sky={l="open",r="open",m="smile",look={0,-1}},
screen={l="open",r="open",m="smile",look={0,1},extra="01101"},
hype={l="open",r="open",m="open",arms=true,extra="!!"},
think={l="open",r="open",m="flat",look={1,-1},extra="?"},
happy={l="closed",r="closed",m="grin"},
chibi={l="open",r="open",m="smile"},
sleep={l="line",r="line",m="flat",extra="zzZ"},
heart={l="heart",r="heart",m="grin"},
poke={l="spiral",r="spiral",m="open",extra="?"},
laptop={l="open",r="open",m="grin",look={0,1},extra="10110"},
},
lines={
intro="Capri here, your resident glitch. Hit Search and tell me what you need!",
idle={
"Hey choom, how's your day going? Need a hand with anything?",
"Still kicking? Say the word and we'll play something.",
"Quiet in here... want me to dig up a switch for you?",
"Psst, try Search -> 'chess'. I dare you!",
"Hydrate, choom. Even netrunners need water.",
},
done={"Done and done, choom!","Easy peasy. What's next?","Flipped it! Anything else?"},
pet={"Hehe, careful, you'll scramble my pixels!","Aww, thanks choom!","Headpats accepted. Systems warm and fuzzy.","You're sweet, choom."},
poke={"Okay okay!! You're gonna make me dizzy!","Hey, hey! Too many pokes, choom!","Stop, stop, my pixels are spinning!"},
wake={"Huh?! I was just resting my optics...","Mmh... five more minutes... oh, hi choom!","I'm awake, I'm awake!"},
help="Need help? Hit Search and type what you want: 'chess', 'rps', 'dance'. Try 'joke' or just pet me. Press K to hide the hub!",
},
}
X.C.follow,X.C.canDrag,X.C.hotkey=true,true,true
X.C.animFps=20
X.C.poses.dance={img="capri_hype.png",url=""}
X.C.draw.dance={l="open",r="open",m="grin",arms=true,extra="~ ~ ~"}
X.C.faces={
angry={l="angryL",r="angryR",m="frown",extra="!"},
cry={l="cry",r="cry",m="frown",tears=true},
sad={l="line",r="line",m="frown",extra="..."},
shy={l="closed",r="closed",m="tiny",blush=true},
shock={l="shock",r="shock",m="open",extra="!?"},
star={l="star",r="star",m="big",arms=true},
money={l="money",r="money",m="big",extra="$$$"},
dead={l="dead",r="dead",m="flat",extra="RIP"},
smug={l="line",r="open",m="smile",look={1,0}},
laugh={l="angryL",r="angryR",m="big",extra="HA HA"},
pout={l="open",r="open",m="tiny",blush=true,look={-1,0}},
cool={l="line",r="line",m="grin",extra="B)"},
}
do
local F=X.C.faces
F.angry.brows={24,-24,0,0}
F.sad.brows,F.sad.l,F.sad.r,F.sad.look={-20,20,0,0},"open","open",{0,1}
F.cry.brows={-22,22,0,0}
F.joyful={l="closed",r="closed",m="big",blush=true,arms=true,extra="YAY!"}
F.excited={l="star",r="star",m="open",brows={-8,8,0.025,0.025},arms=true,extra="!!"}
F.worried={l="open",r="open",m="frown",brows={-16,16,0.01,0.01},look={-1,0},extra=";"}
F.confused={l="open",r="shock",m="tiny",brows={12,8,0,0.035},extra="??"}
F.silly={l="wink",r="dead",m="big",extra=":P"}
F.proud={l="closed",r="closed",m="smile",brows={-6,6,0.02,0.02},extra="*"}
F.sleepy={l="line",r="line",m="tiny",brows={-10,10,-0.01,-0.01},extra="z"}
F.serious={l="open",r="open",m="flat",brows={10,-10,-0.01,-0.01}}
X.C.draw.wink={l="open",r="wink",m="big",blush=true,brows={-6,-10,0,0.025},extra="*"}
X.C.draw.think={l="open",r="open",m="tiny",brows={10,-14,-0.01,0.035},look={1,-1},extra="..."}
X.C.draw.happy={l="closed",r="closed",m="grin",brows={-6,6,0.02,0.02}}
X.C.draw.wink.blush=nil
F.surprised={l="shock",r="shock",m="open",brows={-10,10,0.035,0.035},extra="!"}
F.unsure={l="open",r="line",m="tiny",brows={8,14,-0.005,0.035},look={-1,-0.5},extra="?.."}
F.impressed={l="open",r="open",m="open",brows={-8,8,0.03,0.03},stars=1,extra="ooh"}
F.amazed={l="star",r="star",m="open",brows={-12,12,0.035,0.035},stars=2}
F.embarrassed={l="angryL",r="angryR",m="tiny",brows={-16,16,0.01,0.01},blush=true,extra="///"}
F.stare={l="open",r="open",m="none",look={0,0},mask=Color3.fromRGB(245,245,250)}
F.hyped={l="star",r="star",m="big",brows={-8,8,0.03,0.03},arms=true,stars=3}
end
X.C.faces.bleh={l="angryL",r="angryR",m="grin",tongue=true}
X.C.faces.derp={l="open",r="open",m="grin",cross=true,tongue=true,brows={-14,-4,0.035,-0.005}}
X.C.faces.goofy={l="star",r="wink",m="big",tongue=true,brows={-10,10,0.03,0}}
X.C.faces.panicked={l="open",r="open",m="wobble",brows={-22,22,0.07,0.07},eyeScale=1.34,pixelEyes=true,look={0,0},sweat=true,extra="!!"}
X.C.lines.face_panicked={"Choom, the clock! The CLOCK!","No no no, we're running out of time!"}
for name,face in pairs(X.C.faces)do
X.C.poses[name]={img="capri_" .. name .. ".png",url=""}
X.C.draw[name]=face
end
X.C.lines.help="Type in Search: minigame, 8ball, 12*2, rps, compliment, compliment her, joke, riddle, dare, fact, dance, fps, bored, tip. Type 'tip' for more commands and ideas!"
X.C.lines.hair={"Hey! Hands off the spikes, choom!","Careful, the hair is sharp! ...and a little ticklish.","Mind the mohawk, it took ages to glitch into place!"}
X.C.lines.boop={"Boop! Right in the optics!","Hey, eyes are off limits, choom!","Ow-ow-ow, my pupils! ...okay that was kinda funny."}
X.C.lines.mouth={"Mmf! My smile is not a button, choom!","Hehe, careful, those teeth are pointy!","Boop on the grin! Rude, but cute."}
X.C.lines.drop={"New spot, who dis? Nice view!","Wheee! ...okay, set me down gently.","Moved by hand. Respect, choom."}
X.C.lines.jump={"Up we go!","Boing, boing, choom!","Wheee! Nice hops!"}
X.C.lines.ball={"It is certain, choom.","Ask again later, my cache is cold.","Don't count on it.","Signs point to yes.","Very doubtful.","Absolutely, no glitch.","Outlook hazy, try again."}
X.C.lines.compliment={"You've got great taste in sidekicks, choom.","Your moves are clean. Respect.","You make the grind look easy.","Best operator in the server, no contest."}
X.C.lines.fact={"Honey never spoils. Archaeologists have found edible honey in ancient tombs.","Octopuses have three hearts.","A day on Venus is longer than a year on Venus.","Wombat poop is cube-shaped.","Bananas are berries, but strawberries are not."}
do
local L=X.C.lines
local function more(name,list)
for _,v in ipairs(list)do L[name][#L[name]+1]=v end
end
more("idle",{
"Pro tip: Search -> 'panic' turns everything off if things get messy.",
"I've been counting pixels. Still a million. Probably.",
"You know you can drag me around, right? Hold and move!",
"Psst... type 'dance party' in Search. Trust me.",
"Stretch your hands, choom. Cyberware has limits, wrists don't.",
"I wonder what's in the next box... want me to find out?",
"Try 'riddle' in Search. Big brain time.",
"Boop my hair. I dare you.",
"Server's quiet. Perfect time to grind, choom.",
"If you get bored, type 'bored' and I'll find something.",
"Sitting here looking cute and glitchy. That's my whole job.",
"Did you know I can do math? Type 'calc 12*3' in Search.",
"My cube hands are floating again. Zero gravity, zero problems.",
"Sparkle check: all the white dots are still twinkling!",
"Press J and I'll listen. No need to hunt for the button.",
})
more("done",{"Boom, done, choom!","Another one bites the dust.","Consider it handled.","Smooth as fresh chrome.","Task complete. Cube-five!"})
more("pet",{"Mmm, right behind the spikes... perfect.","My circuits are purring.","Careful, I might start to like this.","Best operator, best headpats.","Pat accepted. Pixel happiness +1."})
more("poke",{"Eep! Okay, that one tickled!","Stop poking the glitch, choom!","Boop overload! Reboot required!","I'm gonna poke you back, just you wait."})
more("wake",{"Mmf... did somebody say game?","Rebooting... 98%... 99%... hi choom!","I wasn't sleeping, I was defragging!"})
more("hair",{"Not the sparkles! They took forever to place!","Careful, it's loaded with glitter, you'll never get it out.","Each spike has a name, you know.","You're petting a cyberpunk mohawk. Brave choom."})
more("boop",{"Beep boop, you found my optics!","Blink! Hey, warn a girl first!","Careful with the eyes, they're brand new chrome!","Hehe, stop, I can see my reflection in your cursor."})
more("mouth",{"Mmph! Teeth, choom, they're sharp!","That's my best zigzag grin, no touching!","Chomp! Just kidding. Mostly."})
more("drop",{"Ooh, I like it here. Cozy corner!","Dropped me like a hot packet!","New view unlocked, choom.","Landing complete, no scratches."})
more("jump",{"Hup! Nice air, choom!","Hop hop hop!","Boing! My hands floated up with you!"})
more("compliment",{"Your timing is flawless, choom.","Honestly? You're the reason this hub exists.","That grind energy is unmatched.","You'd make a great netrunner."})
more("fact",{"A group of flamingos is called a flamboyance.","Sharks are older than trees.","Your brain uses about twenty percent of your energy.","There are more stars out there than grains of sand on Earth.","A cloud can weigh over a million pounds."})
more("ball",{"Yes, definitely.","My sources say no.","Reply hazy, try again.","Without a doubt, choom."})
L.late={
"It's real late, choom. Sleep is also a stat boost.",
"The grind will still be here tomorrow. Probably.",
"Night owl mode: engaged. Mind the eye bags!",
"Even I'm getting sleepy, and I'm made of rectangles.",
}
L.boss={
"BOSS ALERT, choom!! %s just spawned. Let's gooo!",
"Big bad %s just showed up. Time to shine!",
"Ooh, %s is here! Heal up and go get it, choom!",
"Heads up, %s spawned. Don't die on me!",
}
L.lowhp={
"Careful, choom! Your HP is getting low!",
"Red bar alert! Heal up or back off!",
"HP critical! I need you alive, choom!",
}
L.died={
"Flatlined... don't worry, I'll be here when you respawn.",
"Ouch. Shake it off, choom, round two!",
"Respawn incoming. We learn, we adapt, we try again.",
}
L.join={
"New choom in the server: %s!",
"%s just dropped in. Say hi!",
"Look who joined: %s. Behave, everyone!",
}
L.back={"Miss me, choom?","I'm back! Did you miss the spikes?","Peekaboo, I'm up!","Ta-da! Ready when you are."}
L.dance={"Dance break, choom!","Cue the neon beats!","Watch these cubes float!","Feel the glitch groove!"}
L.thanks={"Anytime, choom! That's what I'm here for.","No sweat, that's what sidekicks do.","Aww, stop, you'll make my hair sparkle even more!","Always, choom."}
L.morning={"Good morning, choom! Coffee first, games second.","Rise and glitch! Big day ahead.","Morning! The sparkles are extra shiny today.","Gm, choom! Let's make today count."}
L.night={"Night, choom! Don't let the bugs byte.","Sleep tight, I'll guard the hub.","Powering down... sweet dreams, choom.","Rest up, we grind again tomorrow."}
L.love={"Aww, choom! My pixels are blushing.","Love you too, in a totally platonic, totally glitchy way.","My heart is just a sprite, but it skipped a frame.","Okay okay, stop, I'll short-circuit!"}
L.bored={
"Bored? Try 'riddle', 'dance', '8ball' or 'rps'!",
"Want a challenge? Type 'dare' and I'll give you one.",
"Chess is always fun. Check the Capri tab!",
"Let's play: type 'rps' and see if you can beat me.",
"Peekaboo time! Type 'peekaboo' and watch me hide.",
}
L.motivate={
"Every grind starts with one click. You've got this!",
"Small steps still move you forward, choom.",
"You don't need to be perfect, just persistent.",
"Bad run? Reset, reload, try again. That's the game.",
"Believe in your build. I certainly do!",
}
L.tip={
"Tip: type 'minigame' to open Fun Minigame and pick a game!",
"Tip: try 'tp cafe' or 'tp beach'. Save your own 'Cafe' spot in Misc and I'll use that exact one.",
"Tip: try 'chess', 'rps' or 'dance'.",
"Tip: 'speed 80' or 'jump 100' sets it and switches it on.",
"Tip: 'timer 30' or 'timer 5 min' and I'll yell when it's up.",
"Tip: ask me for a joke, a riddle or a fact.",
"Tip: 'panic' turns every switch off.",
"Tip: 'stats', 'status', 'time' or 'streak' for info.",
"Tip: 'face angry', 'peekaboo', 'dance party', 'sleep' or 'pet'.",
"Tip: 'motivate', 'sing', 'coin', 'dice' or 'good night'.",
}
L.dare={
"Dare: drink a glass of water. Right now. I'll wait.",
"Dare: stand up and stretch for ten seconds.",
"Dare: take a deep breath and relax your shoulders.",
"Dare: tell a friend something nice today.",
"Dare: do five jumps in game. Go!",
}
L.comfort={
"Hey, hey, I'm here, choom. Deep breath, you're doing fine.",
"Rough day? Take a break. Everything else can wait.",
"Be kind to yourself. Even legends need rest.",
"Want a joke or a headpat? Both are on the menu.",
}
L.hungry={
"Go grab a snack, choom! I'll hold down the fort.",
"Food break! Fuel up, then back to the grind.",
"I can't eat, but I fully support your snack decisions.",
}
L.sing={
"La la la... bzzt... okay I only know binary lullabies.",
"01001000 01101001! That's a song, I swear.",
"Dum dum dee... my singing voice is mostly static, choom.",
}
L.bye={
"See ya, choom! Come back soon!",
"Bye bye! I'll keep the hub warm.",
"Later, choom! Don't forget to hydrate.",
}
end
do
local L=X.C.lines
L.moved_surprised={"Whoa! Where are we going?!","Eep! A little warning next time!","Wait, what?! Did I just teleport?"}
L.moved_unsure={"Um... are you sure about this spot?","Hmm, not sure I like it here... maybe?","Is this where you want me? Really?"}
L.moved_impressed={"Ooh, nice pick! Great view from here.","Smooth drag, choom. Very professional.","Okay, you've got an eye for real estate!"}
L.moved_happy={"Yay, new spot! I love it.","This is comfy. I'm staying!","Wheee, that was fun! Do it again?"}
L.praise_embarrassed={"S-stop it, choom, you're making me blush!","W-what?! You can't just say that!","Aaa, don't look at me right now!"}
L.praise_impressed={"Ooh, smooth talker! I'm impressed.","Okay, that was a really good one.","Well said, choom. You practiced that, huh?"}
L.praise_amazed={"Wait, you really think so?! Wow!","No way... that's the nicest thing today!","My pixels can't even process that!"}
L.praise_hyped={"YESSS! Say it louder, choom!!","I'm SO hyped right now!","Star power activated! Let's gooo!"}
L.face_wink={"Wink! Did you catch that?","Just between us, choom."}
L.face_think={"Hmm, let me think...","Processing... processing..."}
L.face_happy={"I'm in a great mood!","Today's a good day, choom."}
L.face_joyful={"YAY! Best day ever!","I could float forever!"}
L.face_sad={"Aw... I'm a little blue.","Can I get a headpat?"}
L.face_angry={"Grr! Who touched my hair?!","I'm fuming, choom!"}
L.face_cry={"Waaah! My sparkles!","Sniff... I'm okay... sniff."}
L.face_surprised={"Eh?! Seriously?!","Didn't see that coming!"}
L.face_unsure={"Uhh... I don't know about that.","Maybe? Maybe not?"}
L.face_impressed={"Ooh, not bad at all!","Color me impressed."}
L.face_amazed={"Whoaaa, look at that!","That's incredible!"}
L.face_embarrassed={"Please forget you saw that...","My cheeks are overheating!"}
L.face_hyped={"LET'S GOOO!!","Power level rising!"}
L.face_excited={"I can't sit still!","Ooh ooh, what's next?"}
L.face_worried={"I have a bad feeling about this...","Stay safe out there, okay?"}
L.face_confused={"Wait, what just happened?","My logic chip says huh?"}
L.face_silly={"Bleh! Too serious in here.","Hehe, glitch face!"}
L.face_proud={"Nailed it. As expected.","Look how far we've come!"}
L.face_sleepy={"Five more minutes...","My eyes are buffering..."}
L.face_serious={"Focus time, choom.","No jokes. Mission mode."}
L.face_stare={"...","......I see you.","...standby mode..."}
L.rps_win={"No way, you got me!","Okay, okay, you win this one.","You read my circuits, didn't you?!"}
L.rps_lose={"Ha! Glitch wins again!","Too easy, choom. Want revenge?","My cube hands are undefeated!"}
L.rps_tie={"Great minds glitch alike!","A tie?! Stop copying me!","Same move... spooky."}
L.face_shy={"D-don't stare...","Hi..."}
end
local okCapri,errCapri=pcall(function()
local C,U,assets=X.C,{},{}
local D={}
C.U=U
local STOP={}
for w in("to the me my on off an of for and can you please want turn"):gmatch("%a+")do STOP[w]=true end
local JOKES={
"Why did the netrunner stay calm? Great firewall of patience, choom!",
"I told my code a joke. It threw an exception. Tough crowd.",
"Why was the game bot so happy? It loves a good grind. Ba-dum-tss!",
"What do you call a glitch with great style? Me, choom.",
"I'd tell you a UDP joke, but you might not get it.",
"Why do programmers prefer dark mode? Because light attracts bugs!",
"There are 10 kinds of people: those who get binary and those who don't.",
"I asked my cube hands for a high five. They floated off. Typical.",
"Why did the glitch cross the road? To get to the other pixel.",
"My hair has 28 sparkles. I counted. Twice.",
}
local function mk(cls,props,parent)
local ok,o=pcall(Instance.new,cls)
if not ok or not o then
warn("[Capri] could not create " .. tostring(cls))
return Instance.new("Frame")
end
for k,v in pairs(props)do
pcall(function()o[k]=v end)
end
if props.Font then
pcall(function()
o.Font=Enum.Font.Arcade
if o:IsA("TextButton")then o.TextTruncate=Enum.TextTruncate.AtEnd end
end)
end
pcall(function()o.Parent=parent end)
return o
end
local PINK,GREEN,DARK=Color3.fromRGB(235,40,115),Color3.fromRGB(70,255,130),Color3.fromRGB(16,10,22)
local MAG,BLACK,BLUE=Color3.fromRGB(190,30,95),Color3.fromRGB(10,8,14),Color3.fromRGB(40,110,255)
local WHITE=Color3.new(1,1,1)
C.voice=true
do
local rate,n,data=22050,1100,{}
for i=0,n-1 do
local wave=(i*660/rate)%1<0.25 and 1 or-1
data[#data+1]=string.char(math.floor(128+wave*(1-i/n)*60))
end
data=table.concat(data)
local wav="RIFF" .. string.pack("<I4",36+#data).. "WAVEfmt "
.. string.pack("<I4I2I2I4I4I2I2",16,1,1,rate,rate,1,8)
.. "data" .. string.pack("<I4",#data).. data
local SoundService=game:GetService("SoundService")
local old=SoundService:FindFirstChild("CapriBlip")
if old then old:Destroy()end
local snd=mk("Sound",{Name="CapriBlip",Volume=0.5},SoundService)
pcall(function()
writefile("capri_blip.wav",wav)
snd.SoundId=getcustomasset("capri_blip.wav")
end)
local PITCH={angry=0.7,sad=0.75,cry=0.8,sleep=0.65,dead=0.55,
shy=1.15,joyful=1.25,hype=1.3,excited=1.3,shock=1.4}
function C.blip(mood)
if C.voice and snd.SoundId~="" then
snd.PlaybackSpeed=(PITCH[mood]or 1)*(0.97+math.random()*0.06)
snd:Play()
end
end
end
function C.pick(kind)local t=C.lines[kind]return t[math.random(#t)]end
function C.touch()C.lastAct=os.clock()C.sleeping=false end
function C.resolve(src,download)
if not src or src=="" then return nil end
if src:find("^rbxasset")then return src end
local hit=assets[src]
if hit~=nil then return hit or nil end
if not(getcustomasset and isfile)then assets[src]=false return nil end
local file=src
if src:find("^https?://")then
file="CapriHub_" .. #src .. "_" .. src:gsub("%W",""):sub(-24).. ".png"
local okF,ex=pcall(isfile,file)
if not(okF and ex)then
if not(download and writefile)then return nil end
local body=fetch(src)
if not body then assets[src]=false return nil end
pcall(writefile,file,body)
end
end
local okF,ex=pcall(isfile,file)
if not(okF and ex)then assets[src]=false return nil end
local ok,a=pcall(getcustomasset,file)
if ok and a then assets[src]=a return a end
assets[src]=false
end
local function srcFor(p,download)
if p.sheet then return C.resolve(C.sheet,download)or C.resolve(C.sheetUrl,download)end
return C.resolve(p.img,download)or C.resolve(p.url,download)
end
function C.setIcons()
local p=C.poses.chibi
local src=p and srcFor(p)
for _,ic in ipairs(U.icons or{})do
if src then
local r,k=p.rect,C.sheetScale
ic.img.Image=src
ic.img.ImageRectOffset=Vector2.new(r[1]*k,r[2]*k)
ic.img.ImageRectSize=Vector2.new(r[3]*k,r[4]*k)
ic.img.Visible,ic.txt.Visible=true,false
else
ic.img.Visible,ic.txt.Visible=false,true
end
end
end
function C.preload()
task.spawn(function()
for _,p in pairs(C.poses)do
if not RUN.on then return end
srcFor(p,true)
task.wait(0.1)
end
pcall(C.setIcons)
if C.cur then pcall(C.pose,C.cur)end
end)
end
function C.reload()
for k in pairs(assets)do assets[k]=nil end
C.preload()
end
local EYE={closed="^",wink="^",line="-",heart="<3",spiral="@",
star="★",cry="T",angryL=">",angryR="<",dead="X",money="$",shock="O"}
local MOUTH={
smile={0.70,0.04,0.016,0.30,false},
grin={0.68,0.07,0.024,0.34,false},
open={0.66,0.05,0.014,0.32,true},
flat={0.72,0.00,0.010,0.26,false},
frown={0.76,-0.06,0.012,0.28,false},
tiny={0.72,0.02,0.008,0.14,false},
wobble={0.74,-0.04,0.030,0.30,false},
big={0.66,0.09,0.012,0.40,true},
}
function D.set(name)
local d=C.draw[name]or C.draw.chibi
D.look=d.look
for i,e in ipairs(D.eyes)do
local kind=(i==1)and d.l or d.r
local sym=EYE[kind]
local shut=kind=="wink" or kind=="closed"
local half=kind=="line"
if shut or half then sym=nil end
local alt=D.BIG[kind]
if alt then sym=nil end
for name,f in pairs(e.alt)do f.Visible=name==kind end
if alt and not e.alt[kind]then e.alt[kind]=D.bigEye(i,kind)end
if e.flat then e.flat.Visible=half end
if e.big then e.big.Visible=shut end
e.box.Visible=sym==nil and not shut and not half and not alt
e.sym.Visible=sym~=nil
if sym then
e.sym.Text=sym
e.sym.TextColor3=(kind=="heart")and PINK or(kind=="star")and Color3.fromRGB(255,225,60)or(kind=="cry")and WHITE or BLACK
e.sym.TextStrokeColor3=BLACK
e.sym.TextStrokeTransparency=(kind=="star")and 0 or 1
end
end
D.mouthSet(d.m)
for _,e in ipairs(D.eyes)do
local size,iris=0.25*(d.eyeScale or 1),0.128/0.25*(d.pupil or 1)
e.box.Size=UDim2.fromScale(size,size)
e.iris.Size=UDim2.fromScale(iris,iris)
end
for i,e in ipairs(D.eyes)do
if d.pixelEyes and not e.px then
e.px=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(i==1 and 0.29 or 0.71,0.5),
Size=UDim2.fromScale(0.29,0.29),BackgroundTransparency=1,ZIndex=7,Active=false},D.root)
for y,row in ipairs({"..#####..",".#ooooo#.","#ooooooo#","#ooooooo#","#ooooooo#","#ooooooo#","#ooooooo#",".#ooooo#.","..#####.."})do
local x=1
while x<=9 do
local c,n=row:sub(x,x),1
while x+n<=9 and row:sub(x+n,x+n)==c do n+=1 end
if c~="." then
mk("Frame",{Position=UDim2.fromScale((x-1)/9,(y-1)/9),Size=UDim2.fromScale(n/9+0.008,1/9+0.008),
BackgroundColor3=c=="o" and Color3.new(1,1,1)or Color3.fromRGB(14,10,22),BorderSizePixel=0,ZIndex=7},e.px)
end
x+=n
end
end
end
if e.px then e.px.Visible=d.pixelEyes==true end
if d.pixelEyes then e.box.Visible=false end
end
if D.mask then D.mask.paint(d.mask or GREEN)end
if d.mask then
D.cx,D.cy=0,0
for _,e in ipairs(D.eyes)do e.iris.Position=UDim2.fromScale(0.5,0.5)end
end
D.extra.Text=d.extra or ""
if d.sweat and not D.sweat then
D.sweat={}
for i,v in ipairs({{0.15,0.30,0.085},{0.85,0.36,0.10},{0.76,0.20,0.07}})do
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(v[1],v[2]),Size=UDim2.fromScale(v[3],v[3]*9/7),
BackgroundTransparency=1,ZIndex=13,Active=false},D.root)
local w={f=f,x=v[1],y=v[2],px={}}
for y,row in ipairs({"...#...","..#o#..","..#o#..",".#ooo#.","#owooo#","#owooo#","#ooooo#",".#ooo#.","..###.."})do
local x=1
while x<=7 do
local c,n=row:sub(x,x),1
while x+n<=7 and row:sub(x+n,x+n)==c do n+=1 end
if c~="." then
w.px[#w.px+1]=mk("Frame",{Position=UDim2.fromScale((x-1)/7,(y-1)/9),Size=UDim2.fromScale(n/7+0.01,1/9+0.01),
BackgroundColor3=c=="w" and Color3.new(1,1,1)or c=="o" and Color3.fromRGB(120,210,255)or Color3.fromRGB(30,90,190),
BorderSizePixel=0,ZIndex=13},f)
end
x+=n
end
end
D.sweat[i]=w
end
end
for _,w in ipairs(D.sweat or{})do w.f.Visible=d.sweat==true end
D.armsUp(d.arms)
for i,f in ipairs(D.brows or{})do
local b=d.brows
f.Visible=b~=nil
if b then
D.browSet[i](b[i])
f.Position=UDim2.fromScale(0.5+(i==1 and-0.21 or 0.21),0.355-b[i+2])
end
end
for i,st in ipairs(D.stars or{})do st.f.Visible=i<=(d.stars or 0)end
for _,f in ipairs(D.blush or{})do f.Visible=d.blush==true end
for _,f in ipairs(D.tears or{})do f.Visible=d.tears==true end
if D.tongue then D.tongue.Visible=d.tongue==true end
if d.cross then
for i,e in ipairs(D.eyes)do e.iris.Position=UDim2.fromScale(i==1 and 0.66 or 0.34,0.54)end
D.crossed=true
elseif D.crossed then
for _,e in ipairs(D.eyes)do e.iris.Position=UDim2.fromScale(0.5,0.5)end
D.crossed,D.px=false,nil
end
end
function C.pose(name)
if C.mini then name="chibi" end
if not C.poses[name]then name="chibi" end
C.cur=name
if not U.img then return end
local p=C.poses[name]
local src=srcFor(p)
if src then
U.img.Image=src
local r,k=p.rect,C.sheetScale
U.img.ImageRectOffset=r and Vector2.new(r[1]*k,r[2]*k)or Vector2.zero
U.img.ImageRectSize=r and Vector2.new(r[3]*k,r[4]*k)or Vector2.zero
D.root.Visible=false
else
U.img.Image=""
D.root.Visible=true
D.set(name)
end
end
function C.setMsg(text)
C.tok=(C.tok or 0)+1
U.msg.Text=text
U.msg.MaxVisibleGraphemes=-1
end
function C.say(text,pose,hold)
if not(U.gui and C.on)or(C.mini and not C.miniTalk)then return end
C.sleeping=false
C.tok=(C.tok or 0)+1
local my=C.tok
if pose then C.pose(pose)end
U.msg.Text=text
U.msg.MaxVisibleGraphemes=0
U.bubble.Visible=true
task.spawn(function()
for i=2,#text+1,2 do
if C.tok~=my then return end
U.msg.MaxVisibleGraphemes=i
if i%6==2 then C.blip(pose or C.cur)end
task.wait(0.03)
end
U.msg.MaxVisibleGraphemes=-1
task.wait(hold or(3+#text*0.05))
if C.tok==my and not C.searching then
U.bubble.Visible=false
C.pose("sky")
end
end)
end
function C.tg(prefix)
for n,t in pairs(X.toggles)do
if n:sub(1,#prefix)==prefix then return t end
end
end
local KEEP_ON={["Show Capri"]=true,["Random chatter"]=true,["Boss spawn alerts"]=true,
["NPC spawn / despawn alerts"]=true,["Outline glow (10 nearest)"]=true,
["Show status box (what you're doing + earnings)"]=true}
function C.cmds()
local list={}
local function add(label,keys,run,hype)
list[#list+1]={label=label,keys=keys,run=run,hype=hype}
end
add("Chess","chess play game board",function()C.extreme=false C.openChess()return "Set up the board!" end)
add("Chess (EXTREME)","chess extreme hard game",function()C.extreme=true C.openChess()return "No mercy, choom." end,true)
add("Rock Paper Scissors","rps rock paper scissors game",function()C.openRPS()return "Best of three!" end)
add("Fun Minigame","fun minigame game play",function()C.openFun()return "Game time!" end)
add("Tic-Tac-Toe","tic tac toe ttt game",function()C.openGame("ttt")return "Your move." end)
add("Dance","dance party",function()C.dance()return "Watch these moves!" end)
add("Pet Capri","pet headpat",function()C.petIt()return "Hehe, thanks!" end)
add("Replay cutscene","cutscene intro replay",function()task.spawn(C.cutscene)return "Rolling!" end)
add("Reset Capri position","reset position corner",function()C.setCorner(C.corner)return "Back to my corner." end)
return list
end
function C.cmdList()
if not C.cmdCache or os.clock()-(C.cmdAt or 0)>3 then
C.cmdCache,C.cmdAt=C.cmds(),os.clock()
end
return C.cmdCache
end
function C.suggest()
local out={}
for _,want in ipairs({"Chess","Rock Paper Scissors","Dance","Fun Minigame"})do
for _,c in ipairs(C.cmdList())do
if c.label==want then out[#out+1]=c break end
end
end
return out
end
function C.find(q)
q=q:lower()
local out,toks={},{}
for w in q:gmatch("%a+")do
if#w>=2 and not STOP[w]then toks[#toks+1]=w end
end
C.query=q
local GENERIC={go=true}
local SKIP={stop=true,start=true,enable=true,disable=true}
local words,specific={},false
for w in q:gmatch("%w+")do
if(#w>=2 or w:match("%d"))and not STOP[w]and not SKIP[w]then
words[#words+1]=w
if not GENERIC[w]then specific=true end
end
end
if#words==0 then return out end
local plain=table.concat(words,"")
for i,c in ipairs(C.cmdList())do
do
local hay=" " ..(c.label .. " " .. c.keys):lower():gsub("[^%w]+"," ").. " "
local s,hit=0,false
for _,t in ipairs(words)do
if hay:find(" " .. t,1,true)then
s+=1
if not GENERIC[t]then hit=true end
end
end
local name=c.label:lower():gsub("[^%w]","")
if name==plain then s+=100 hit=true end
if s>0 and(hit or not specific)then c.s,c.i=s,i out[#out+1]=c end
end
end
table.sort(out,function(a,b)
if a.s~=b.s then return a.s>b.s end
return(a.i or 0)<(b.i or 0)
end)
return out
end
function C.daily()
if not(isfile and readfile and writefile)then return false,0 end
local today=os.date("%Y-%m-%d")
local ok,raw=pcall(function()return isfile("CapriHub_daily.txt")and readfile("CapriHub_daily.txt")or "" end)
local d,n=tostring(ok and raw or ""):match("^(%d+%-%d+%-%d+)|(%d+)")
n=tonumber(n)or 0
if d==today then return false,n end
n=(d==os.date("%Y-%m-%d",os.time()-86400))and(n+1)or 1
pcall(writefile,"CapriHub_daily.txt",today .. "|" .. n)
return true,n
end
U.gui=mk("ScreenGui",{Name="CapriUI",ResetOnSpawn=false,DisplayOrder=60},espContainer.Parent)
U.root=mk("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-14,1,-14),
Size=UDim2.fromOffset(300,0),AutomaticSize=Enum.AutomaticSize.Y},U.gui)
U.list=mk("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,
HorizontalAlignment=Enum.HorizontalAlignment.Right,VerticalAlignment=Enum.VerticalAlignment.Bottom},U.root)
U.bubble=mk("Frame",{LayoutOrder=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
BackgroundColor3=DARK,BackgroundTransparency=0.08,BorderSizePixel=0,Visible=false},U.root)
mk("UICorner",{CornerRadius=UDim.new(0,10)},U.bubble)
mk("UIStroke",{Color=PINK,Thickness=1.5},U.bubble)
mk("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)},U.bubble)
mk("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},U.bubble)
U.msg=mk("TextLabel",{LayoutOrder=1,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamMedium,TextSize=13,
TextColor3=Color3.fromRGB(240,240,250),Text=""},U.bubble)
U.search=mk("TextBox",{LayoutOrder=2,Size=UDim2.new(1,0,0,30),BackgroundColor3=Color3.fromRGB(30,22,40),BorderSizePixel=0,
Font=Enum.Font.Gotham,TextSize=13,TextColor3=GREEN,PlaceholderText="tell me what you need, choom...",
PlaceholderColor3=Color3.fromRGB(150,140,165),Text="",ClearTextOnFocus=false,Visible=false},U.bubble)
mk("UICorner",{CornerRadius=UDim.new(0,6)},U.search)
mk("UIPadding",{PaddingLeft=UDim.new(0,8)},U.search)
U.results=mk("Frame",{LayoutOrder=3,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Visible=false},U.bubble)
mk("UIListLayout",{Padding=UDim.new(0,3)},U.results)
local function btn(text,parent)
local b=mk("TextButton",{Size=UDim2.new(1,0,0,26),BackgroundColor3=Color3.fromRGB(40,28,55),BorderSizePixel=0,
Font=Enum.Font.GothamBold,TextSize=12,TextColor3=Color3.fromRGB(240,240,250),Text=text,AutoButtonColor=true},parent)
mk("UICorner",{CornerRadius=UDim.new(0,6)},b)
return b
end
U.rows,U.hit,U.icons={},{},{}
for i=1,4 do
local b=btn("",U.results)
b.Visible=false
b.TextXAlignment=Enum.TextXAlignment.Left
mk("UIPadding",{PaddingLeft=UDim.new(0,30)},b)
local img=mk("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(22,22),Position=UDim2.new(0,-26,0.5,-11),
ScaleType=Enum.ScaleType.Fit,Visible=false,Active=false},b)
local txt=mk("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(22,22),Position=UDim2.new(0,-26,0.5,-11),
Font=Enum.Font.GothamBlack,TextSize=11,TextColor3=GREEN,Text=":3",Active=false},b)
U.icons[i]={img=img,txt=txt}
b.MouseButton1Click:Connect(function()C.run(U.hit[i])end)
U.rows[i]=b
end
local bar=mk("Frame",{LayoutOrder=4,BackgroundTransparency=1,Size=UDim2.new(1,0,0,26)},U.bubble)
mk("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5)},bar)
local bSearch,bHelp,bMin=btn("Search",bar),btn("Help",bar),btn("Minimize",bar)
for _,b in ipairs({bSearch,bHelp,bMin})do b.Size=UDim2.new(0.333,-4,1,0)b.TextColor3=GREEN end
U.img=mk("ImageButton",{LayoutOrder=2,Size=UDim2.fromOffset(130,130),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,
Image="",AutoButtonColor=false},U.root)
U.gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local RED,CYAN,CRIM=Color3.fromRGB(255,25,115),Color3.fromRGB(0,255,235),Color3.fromRGB(205,10,90)
local HEAD=Color3.fromRGB(14,10,22)
local function dbox(par,x,y,w,h,col,z,corner,rot)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=z,Rotation=rot or 0,Active=false},par)
if corner then mk("UICorner",{CornerRadius=UDim.new(corner,0)},f)end
return f
end
local STEP=0.018
local function shape(par,col,z,ox,oy,scale)
ox,oy,scale=ox or 0,oy or 0,scale or 1
local s={rows={},geo={},col=col}
function s.draw(p)
local top,bot=math.huge,-math.huge
for i=2,#p,2 do top,bot=math.min(top,p[i]),math.max(bot,p[i])end
local used,y=0,top+STEP/2
while y<bot do
local xs,jx,jy={},p[#p-1],p[#p]
for i=1,#p,2 do
local x2,y2=p[i],p[i+1]
if(y2>y)~=(jy>y)then xs[#xs+1]=x2+(y-y2)/(jy-y2)*(jx-x2)end
jx,jy=x2,y2
end
table.sort(xs)
for i=1,#xs-1,2 do
used+=1
local f=s.rows[used]
if not f then
f=mk("Frame",{BorderSizePixel=0,BackgroundColor3=s.col,ZIndex=z,Active=false},par)
s.rows[used]=f
end
f.Position=UDim2.fromScale((xs[i]-ox)/scale,(y-STEP/2-oy)/scale)
f.Size=UDim2.fromScale((xs[i+1]-xs[i])/scale,(STEP+0.006)/scale)
f.Visible=true
s.geo[used]={xs[i],xs[i+1],y-STEP/2}
end
y+=STEP
end
for i=used+1,#s.rows do s.rows[i].Visible=false end
end
function s.paint(c)for _,f in ipairs(s.rows)do f.BackgroundColor3=c end end
return s
end
U.list.Padding=UDim.new(0,62)
U.list.HorizontalAlignment=Enum.HorizontalAlignment.Center
U.list:GetPropertyChangedSignal("HorizontalAlignment"):Connect(function()
U.list.HorizontalAlignment=Enum.HorizontalAlignment.Center
end)
D.root=mk("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Active=false,Visible=false},U.img)
D.hair={}
local GHOST=Color3.fromRGB(120,60,255)
D.strands,D.flow,D.phase={},true,0
local function weight(x,y)
return math.max(math.min(math.sqrt((x-0.5)^2+(y-0.45)^2),1.2)-0.3,0)*1.35
end
local function track(s,seed)
for i,f in ipairs(s.rows)do
local x1,x2,y=s.geo[i][1],s.geo[i][2],s.geo[i][3]
local a,b=weight(x1,y),weight(x2,y)
if a>0 or b>0 then
D.strands[#D.strands+1]={f=f,x1=x1,x2=x2,y=y,a=a,b=b,p=seed+y*4}
end
end
end
local function addHair(pts,col,tip)
local h={col=col}
local seed=math.random()*10
if tip then
local ghost={}
for i=1,#pts,2 do ghost[i],ghost[i+1]=pts[i]+0.025,pts[i+1]-0.012 end
local g=shape(D.root,GHOST,0)
g.draw(ghost)
track(g,seed)
D.ghosts=D.ghosts or{}
D.ghosts[#D.ghosts+1]=g
end
h.s=shape(D.root,col,1)
h.s.draw(pts)
h.pts=pts
track(h.s,seed)
D.hair[#D.hair+1]=h
end
D.wind={bx=0,by=0,vx=0,vy=0,air=0,flutter=0}
function D.sway(phase,power)
local sin,cos,new,H=math.sin,math.cos,UDim2.fromScale,STEP+0.006
local W=D.wind
local bx,by,air,flutter=W.bx,W.by,W.air,W.flutter
local now,warp=os.clock()*13,(C.warp or 0)*0.22
for _,r in ipairs(D.strands)do
if not r.f.Visible or(not r.eye and r.f.BackgroundTransparency==1)then continue end
local p=phase+r.p
local dx,dy=sin(p)*0.03*power,cos(p*0.8)*0.016*power
local wave=flutter-((r.x1+r.x2)*0.5*bx+r.y*by)*9+r.p*0.35
local push=dx+math.sin(now+r.y*9)*warp+bx*0.11+sin(wave*0.7)*0.012*air
local lift=dy+by*0.08+sin(wave)*0.03*air
if r.eye then
r.f.Position=new(r.x1+push*r.a,r.y+lift*r.a)
else
local left,right=r.x1+push*r.a,r.x2+push*r.b
r.f.Position=new(left,r.y+lift*(r.a+r.b)*0.5)
r.f.Size=new(math.max(right-left,0.005),r.h or H)
end
end
end
function D.blow(step)
local W=D.wind
local size=D.root.AbsoluteSize
local width=math.max(size.X,1)
local centre=D.root.AbsolutePosition+size/2
local tx,ty,air=0,0,0
if W.last then
local v=(centre-W.last)/(step*width)
local speed=v.Magnitude
if speed>0.08 then
local k=math.min(speed/3,1)
tx,ty,air=-v.X/speed*k,-v.Y/speed*k,k
end
end
W.last=centre
local m=UIS:GetMouseLocation()-GuiService:GetGuiInset()
local rx,ry=(m.X-centre.X)/width,(m.Y-centre.Y)/width
local over=UIS.MouseEnabled and math.abs(rx)<0.8 and ry>-0.85 and ry<0.55
if over or U.img.GuiState==Enum.GuiState.Press then
local gust=0.75+math.sin(os.clock()*2.3)*0.18+math.sin(os.clock()*5.1)*0.07
local side=math.clamp(-rx*2.5,-1,1)
if math.abs(side)<0.35 then side=side<0 and-0.35 or 0.35 end
local swipe=W.mouse and math.clamp((m.X-W.mouse.X)/(step*width)*0.25,-0.7,0.7)or 0
tx+=side*0.6*gust+swipe
ty-=0.25*gust
air=math.max(air,gust)
end
W.mouse=m
local dt=math.min(step,0.05)
W.vx+=((math.clamp(tx,-1,1)-W.bx)*60-W.vx*9)*dt
W.vy+=((math.clamp(ty,-1,1)-W.by)*60-W.vy*9)*dt
W.bx=math.clamp(W.bx+W.vx*dt,-1.3,1.3)
W.by=math.clamp(W.by+W.vy*dt,-1.3,1.3)
W.air+=(air-W.air)*math.min(step*(air>W.air and 10 or 3),1)
W.flutter+=step*(6+W.air*10)
return W.air+math.abs(W.bx)+math.abs(W.by)+math.abs(W.vx)+math.abs(W.vy)
end
addHair({-0.52,0.2,-0.28,0.17,-0.36,-0.04,-0.1,0.04,-0.14,-0.22,0.1,-0.13,0.42,-0.38,0.4,-0.18,0.66,-0.27,0.63,-0.15,0.98,-0.3,0.9,-0.08,1.08,-0.1,1.18,-0.34,1.24,-0.05,1.46,-0.08,1.3,0.14,1.55,0.2,1.28,0.3,1.48,0.5,1.16,0.47,1.3,0.72,1,0.6,1.04,0.92,0.82,0.68,0.5,0.72,0.18,0.68,-0.02,0.96,0,0.64,-0.32,0.76,-0.14,0.5,-0.46,0.52,-0.24,0.34},RED,true)
for _,p in ipairs({
{-0.62,0.06,-0.48,0.14,-0.5,0.2},
{-0.66,0.42,-0.46,0.36,-0.52,0.46},
{-0.5,0.66,-0.36,0.6,-0.42,0.72},
{-0.3,0.9,-0.14,0.76,-0.18,0.88},
{1.62,0.08,1.46,0.18,1.5,0.24},
{1.66,0.44,1.48,0.38,1.53,0.49},
{1.5,0.7,1.34,0.62,1.4,0.76},
{1.28,0.92,1.14,0.76,1.17,0.9},
{0.14,-0.4,0.24,-0.26,0.16,-0.24},
{0.8,-0.46,0.84,-0.3,0.76,-0.32},
})do addHair(p,RED,true)end
addHair({.33,.36,.29,.02,.38,.14,.36,.20,.47,.33},HEAD)
addHair({.67,.36,.71,.01,.62,.14,.65,.20,.53,.33},HEAD)
D.spark={}
for i=1,16 do
local sz=0.012+math.random()*0.012
local x,y=-0.35+math.random()*1.70,-0.20+math.random()*0.55
D.spark[i]={f=dbox(D.root,x,y,sz,sz,WHITE,2,1),x=x,y=y,seed=math.random()*10}
end
shape(D.root,HEAD,3).draw({.11,.30,.89,.30,.92,.55,.80,.74,.50,.98,.20,.74,.08,.55})
D.mask=shape(D.root,GREEN,4)
D.mask.draw({.09,.31,.30,.33,.50,.56,.70,.33,.91,.31,.89,.57,.78,.69,.50,.73,.22,.69,.11,.57})
D.eyes={}
for i,sx in ipairs({-1,1})do
local ex,ey,size,e=0.5+sx*0.21,0.50,0.25,{alt={}}
e.box=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(ex,ey),Size=UDim2.fromScale(size,size),
BackgroundTransparency=1,BorderSizePixel=0,ZIndex=6,Active=false},D.root)
local pts={.34,.39,.21,.375,.07,.50,.045,.61,.12,.585,.20,.665,.215,.615,.31,.57,.385,.605,.345,.52,.37,.36}
for k=1,#pts,2 do pts[k]=0.5+sx*pts[k]end
shape(e.box,HEAD,1,ex-size/2,ey-size/2,size).draw(pts)
dbox(e.box,0.5,0.5,0.216/size,0.216/size,GREEN,2,1)
dbox(e.box,0.5,0.5,0.188/size,0.188/size,HEAD,3,1)
e.iris=dbox(e.box,0.5,0.5,0.128/size,0.128/size,BLUE,4,1)
dbox(e.iris,0.5,0.5,0.48,0.48,WHITE,1,1)
e.sym=mk("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(ex,ey),
Size=UDim2.fromScale(0.24,0.26),TextScaled=true,Font=Enum.Font.GothamBlack,TextColor3=HEAD,Text="",
ZIndex=10,Visible=false,Active=false},D.root)
e.big=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(ex,ey),Size=UDim2.fromScale(size,size),
BackgroundTransparency=1,BorderSizePixel=0,ZIndex=6,Visible=false,Active=false},D.root)
shape(e.big,HEAD,1,ex-size/2,ey-size/2,size).draw(pts)
local arc={.08,.68,.50,.22,.92,.68,.80,.80,.50,.50,.20,.80}
for k=1,#arc,2 do arc[k],arc[k+1]=ex+(arc[k]-0.5)*size,ey+(arc[k+1]-0.5)*size end
shape(e.big,GREEN,2,ex-size/2,ey-size/2,size).draw(arc)
e.flat=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(ex,ey),Size=UDim2.fromScale(size,size),
BackgroundTransparency=1,BorderSizePixel=0,ZIndex=6,Visible=false,Active=false},D.root)
shape(e.flat,HEAD,1,ex-size/2,ey-size/2,size).draw(pts)
local bar={.10,.44,.90,.36,.90,.54,.50,.66,.10,.62}
for k=1,#bar,2 do bar[k],bar[k+1]=ex+(bar[k]-0.5)*size,ey+(bar[k+1]-0.5)*size end
shape(e.flat,GREEN,2,ex-size/2,ey-size/2,size).draw(bar)
D.eyes[i]=e
end
D.wedge=shape(D.root,RED,7)
D.wedge.draw({.34,.27,.66,.27,.50,.55})
for _,p in ipairs({{.10,.29,.30,.27,.25,.43},{.25,.28,.40,.27,.39,.40},{.90,.29,.70,.27,.75,.43},{.75,.28,.60,.27,.61,.40}})do
shape(D.root,HEAD,7).draw(p)
end
do
local function mirror(p)
local q={}
for k=1,#p,2 do q[k],q[k+1]=1-p[k],p[k+1]end
return q
end
local function star(outer,inner)
local p={}
for k=0,9 do
local r,a=(k%2==0)and outer or inner,math.rad(k*36-90)
p[#p+1]=0.5+math.cos(a)*r
p[#p+1]=0.55+math.sin(a)*r
end
return p
end
local CHEV={.10,.24,.28,.14,.90,.46,.90,.60,.28,.92,.10,.82,.60,.53}
local SLASH={.12,.30,.28,.18,.88,.76,.72,.88}
local GOLD,PALE=Color3.fromRGB(255,225,60),Color3.fromRGB(255,250,190)
D.BIG={
angryL={{CHEV,GREEN}},
angryR={{mirror(CHEV),GREEN}},
dead={{SLASH,GREEN},{mirror(SLASH),GREEN}},
cry={{{.08,.26,.92,.26,.92,.46,.08,.46},WHITE},{{.39,.44,.61,.44,.61,.90,.39,.90},WHITE}},
star={{star(0.70,0.34),HEAD},{star(0.60,0.27),GOLD},{star(0.28,0.13),PALE}},
}
function D.bigEye(i,kind)
local sx=(i==1)and-1 or 1
local ex,ey,size=0.5+sx*0.21,0.50,0.25
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(ex,ey),Size=UDim2.fromScale(size,size),
BackgroundTransparency=1,BorderSizePixel=0,ZIndex=6,Active=false},D.root)
local function add(pts,col,z)
local p={}
for k=1,#pts,2 do p[k],p[k+1]=ex+(pts[k]-0.5)*size,ey+(pts[k+1]-0.5)*size end
shape(f,col,z,ex-size/2,ey-size/2,size).draw(p)
end
if kind~="star" then
local socket={.34,.39,.21,.375,.07,.50,.045,.61,.12,.585,.20,.665,.215,.615,.31,.57,.385,.605,.345,.52,.37,.36}
for k=1,#socket,2 do socket[k]=0.5+sx*socket[k]end
shape(f,HEAD,1,ex-size/2,ey-size/2,size).draw(socket)
end
for n,part in ipairs(D.BIG[kind])do add(part[1],part[2],n+1)end
return f
end
end
D.brows={}
do
local W,H,N=0.24,0.09,6
for i,sx in ipairs({-1,1})do
local brow=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5+sx*0.21,0.355),
Size=UDim2.fromScale(W,H),BackgroundTransparency=1,ZIndex=8,Visible=false,Active=false},D.root)
local px={}
for k=1,N do
px[k]={back=dbox(brow,0.5,0.5,0.050/W,0.054/H,HEAD,1),front=dbox(brow,0.5,0.5,0.040/W,0.034/H,WHITE,2)}
end
local bitA=dbox(brow,0.5,0.5,0.020/W,0.018/H,CYAN,3)
local bitB=dbox(brow,0.5,0.5,0.016/W,0.014/H,RED,3)
D.brows[i]=brow
D.browSet=D.browSet or{}
D.browSet[i]=function(deg)
local slope,ends=math.tan(math.rad(deg)),{}
for k=1,N do
local dx=(k-(N+1)/2)*0.039
local dy=math.floor(dx*slope/0.022+0.5)*0.022
local x,y=0.5+dx/W,0.5+dy/H
px[k].back.Position=UDim2.fromScale(x,y)
px[k].front.Position=UDim2.fromScale(x,y)
ends[k]=y
end
local out=(sx<0)and 1 or N
local ox=0.5+(out-(N+1)/2)*0.039/W
bitA.Position=UDim2.fromScale(ox+sx*0.030/W,ends[out]-0.024/H)
bitB.Position=UDim2.fromScale(ox+sx*0.044/W,ends[out]+0.006/H)
end
end
end
D.stars={}
for i,p in ipairs({{-0.30,-0.08,0.30},{1.30,-0.12,0.24},{1.44,0.56,0.18}})do
local st=mk("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(p[1],p[2]),
Size=UDim2.fromScale(p[3],p[3]),Font=Enum.Font.GothamBlack,TextScaled=true,Text="★",
TextColor3=Color3.fromRGB(255,225,60),TextStrokeColor3=WHITE,TextStrokeTransparency=0,
ZIndex=12,Visible=false,Active=false},D.root)
D.stars[i]={f=st,x=p[1],y=p[2]}
end
do
local PIXELS={
"########",
"#oooooo#",
"#ohodoo#",
"#ohodoo#",
"#ooodoo#",
"#oooooo#",
".#oooo#.",
"..####..",
}
local COLS={["#"]=HEAD,o=Color3.fromRGB(255,105,150),d=CRIM,h=Color3.fromRGB(255,190,210)}
local W,H=0.128,0.128
local t=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.57,0.85),
Size=UDim2.fromScale(W,H),BackgroundTransparency=1,ZIndex=9,Visible=false,Active=false},D.root)
for y,row in ipairs(PIXELS)do
local x=1
while x<=#row do
local c,n=row:sub(x,x),1
while row:sub(x+n,x+n)==c do n+=1 end
if COLS[c]then
dbox(t,(x-1+n/2)/8,(y-0.5)/8,n/8+0.01,1/8+0.01,COLS[c],1)
end
x+=n
end
end
D.tongue=t
end
D.blush,D.tears={},{}
for i,sx in ipairs({-1,1})do
D.blush[i]=dbox(D.root,0.5+sx*0.25,0.67,0.14,0.055,PINK,8,1)
D.tears[i]=dbox(D.root,0.5+sx*0.21,0.70,0.045,0.16,CYAN,8,1)
D.blush[i].Visible,D.tears[i].Visible=false,false
end
D.hands={}
for _,sx in ipairs({-1,1})do
local h={sx=sx,bx=0.5+sx*0.52,by=0.84,ph=math.random()*6}
h.f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(h.bx,h.by),Size=UDim2.fromScale(0.19,0.19),
BackgroundTransparency=1,ZIndex=9,Active=false,Rotation=sx*10},D.root)
local front=dbox(h.f,0.5,0.5,0.92,0.92,HEAD,1)
mk("UIStroke",{Color=GREEN,Thickness=2},front)
dbox(h.f,0.5,0.5,0.34,0.34,RED,2)
D.hands[#D.hands+1]=h
end
function D.armsUp(up)
for _,h in ipairs(D.hands)do
h.bx,h.by=0.5+h.sx*0.52,up and 0.18 or 0.84
h.f.Position=UDim2.fromScale(h.bx,h.by)
end
end
local NSEG=8
D.mouthA,D.mouthB={},{}
for _,set in ipairs({D.mouthA,D.mouthB})do
for i=1,NSEG do
set[i]=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=WHITE,BorderSizePixel=0,ZIndex=8,
Active=false,Size=UDim2.fromScale(0.05,0.014)},D.root)
end
end
local function layoutLine(set,y0,curve,amp,flip,width)
local pts={}
for i=0,NSEG do
local u=(i/NSEG-0.5)*2
local zig=((i%2==0)and-amp or amp)*flip
pts[i]=Vector2.new(0.5+u*width*0.4,y0+0.055+curve*(1-u*u)+zig-u*0.01)
end
for i=1,NSEG do
local a,b=pts[i-1],pts[i]
local d,f=b-a,set[i]
f.Position=UDim2.fromScale((a.X+b.X)/2,(a.Y+b.Y)/2)
f.Size=UDim2.fromScale(d.Magnitude+0.006,0.014)
f.Rotation=math.deg(math.atan2(d.Y,d.X))
end
end
local fill=shape(D.root,WHITE,8)
local FANGS={.30,.69,.37,.745,.41,.725,.46,.775,.54,.77,.60,.72,.64,.74,.71,.675,
.66,.775,.59,.845,.55,.835,.50,.885,.44,.85,.40,.855,.34,.785}
function D.mouthSet(kind)
if kind=="none" then
for i=1,NSEG do D.mouthA[i].Visible=false D.mouthB[i].Visible=false end
for _,f in ipairs(fill.rows)do f.Visible=false end
return
end
local m=MOUTH[kind]or MOUTH.smile
for i=1,NSEG do D.mouthA[i].Visible=not m[5]D.mouthB[i].Visible=false end
if m[5]then
local k,p=(kind=="big")and 1.18 or 1,{}
for i=1,#FANGS,2 do p[i],p[i+1]=0.5+(FANGS[i]-0.5)*k,0.76+(FANGS[i+1]-0.76)*k end
fill.draw(p)
return
end
for _,f in ipairs(fill.rows)do f.Visible=false end
layoutLine(D.mouthA,m[1],m[2],m[3],1,m[4])
end
D.extra=mk("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0),Position=UDim2.fromScale(0.5,0),
Size=UDim2.fromScale(0.7,0.2),Font=Enum.Font.GothamBlack,TextScaled=true,TextColor3=GREEN,TextStrokeColor3=PINK,
TextStrokeTransparency=0,Text="",ZIndex=11,Active=false},D.root)
D.slice=dbox(D.root,0.5,0.5,0.9,0.05,CYAN,12)
D.slice.BackgroundTransparency=0.45
D.slice.Visible=false
do
local NEON=Color3.fromRGB(0,180,255)
local EDGE=Color3.fromRGB(0,255,235)
local SCLERA,DEEP=Color3.fromRGB(70,255,130),Color3.fromRGB(0,40,110)
local CELL=0.036
local active,layer=false,nil
local function inside(x,y)
for _,h in ipairs(D.hair)do
local p,hit=h.pts,false
local jx,jy=p[#p-1],p[#p]
for i=1,#p,2 do
local px,py=p[i],p[i+1]
if(py>y)~=(jy>y)and x<px+(y-py)/(jy-py)*(jx-px)then hit=not hit end
jx,jy=px,py
end
if hit then return true end
end
return false
end
local function flow(x1,x2,y,col)
local f=mk("Frame",{Position=UDim2.fromScale(x1,y),Size=UDim2.fromScale(x2-x1,CELL+0.004),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=1,Active=false},layer)
local a,b=weight(x1,y),weight(x2,y)
if a>0 or b>0 then
D.strands[#D.strands+1]={f=f,x1=x1,x2=x2,y=y,a=a,b=b,p=y*4,h=CELL+0.004,pixel=true}
end
end
function C.digitalEye(f,side)
local rgb=Color3.fromRGB
local RIM,DARK1,IRIS,CORE=rgb(255,20,60),rgb(8,0,6),rgb(190,0,35),rgb(255,215,70)
local function open(c,r)
if c<0 or c>10 or r<0 or r>6 then return false end
local u,v=(c-5)/5.5,(r-3)/3.5
return math.abs(v)<=1-u*u and v>=-0.4+0.55*u*side
end
for r=0,6 do
local first,last
for c=0,11 do
local col
if c<11 and open(c,r)then
local d=math.sqrt((c-5)^2+(r-3)^2)
if not(open(c-1,r)and open(c+1,r)and open(c,r-1)and open(c,r+1))then col=RIM
elseif c==5 and math.abs(r-3)<=1 then col=DARK1
elseif d<1.5 then col=CORE
elseif d<2.5 then col=IRIS
else col=DARK1 end
end
if col~=last then
if last then
dbox(f,(first+c)/22,(r+0.5)/7,(c-first)/11+0.008,1/7+0.012,last,2)
end
first,last=c,col
end
end
end
dbox(f,-0.05,0.36,1/11,1/7,RIM,2)
dbox(f,1.08,0.64,1/11,1/7,rgb(0,240,255),2)
end
local function pixelEye(x,y,w,angle)
local COLS,ROWS=15,9
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(x,y),
Size=UDim2.fromScale(w,w*ROWS/COLS),Rotation=angle,BackgroundTransparency=1,ZIndex=2,Active=false},layer)
local a=weight(x,y)
D.strands[#D.strands+1]={f=f,x1=x,x2=x,y=y,a=a,b=a,p=y*4,eye=true,pixel=true}
for r=0,ROWS-1 do
local v=(r-4)/4.5
local first,last
for c=0,COLS do
local u=(c-7)/7.5
local col
if c<COLS and math.abs(v)<=1-u*u then
local d=math.sqrt((c-7)^2+(r-4)^2)
col=d<1 and DEEP or d<2 and SCLERA or d<3.2 and DEEP or SCLERA
end
if col~=last then
if last then
dbox(f,(first+c)/2/COLS,(r+0.5)/ROWS,(c-first)/COLS+0.008,1/ROWS+0.012,last,2)
end
first,last=c,col
end
end
end
end
local function build()
layer=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=2,Active=false},D.root)
for y=-0.48,1.06,CELL do
local start
for i=0,67 do
local x=-0.70+i*CELL
local on=i<67 and inside(x+CELL/2,y+CELL/2)
if on and not start then start=x
elseif not on and start then
flow(start,x+0.004,y,NEON)
start=nil
end
end
end
local function filled(i,j)
return inside(-0.70+(i+0.5)*CELL,-0.48+(j+0.5)*CELL)
end
for j=-1,44 do
local first
for i=-1,69 do
local edge=i<69 and not filled(i,j)and(filled(i-1,j)or filled(i+1,j)or filled(i,j-1)or filled(i,j+1))
if edge and not first then first=i
elseif not edge and first then
flow(-0.70+first*CELL,-0.70+i*CELL+0.004,-0.48+j*CELL,EDGE)
first=nil
end
end
end
local placed,tries={},0
while#placed<6 and tries<600 do
tries+=1
local w=0.13+math.random()*0.17
local x,y=-0.45+math.random()*1.9,-0.3+math.random()*1.15
local ok=inside(x,y)and inside(x-w*0.4,y)and inside(x+w*0.4,y)
and not(x+w/2>0.08 and x-w/2<0.92 and y+w*0.3>0.27)
for _,q in ipairs(placed)do
if math.sqrt((x-q[1])^2+(y-q[2])^2)<(w+q[3])*0.5 then ok=false break end
end
if ok then
placed[#placed+1]={x,y,w}
pixelEye(x,y,w,math.random(-40,40))
end
end
end
local function show(on)
for _,h in ipairs(D.hair)do for _,f in ipairs(h.s.rows)do f.BackgroundTransparency=on and 1 or 0 end end
for _,g in ipairs(D.ghosts or{})do for _,f in ipairs(g.rows)do f.BackgroundTransparency=on and 1 or 0 end end
for _,p in ipairs(D.spark)do p.f.Visible=not on end
D.wedge.paint(on and NEON or RED)
end
local baseMouth=D.mouthSet
function D.mouthSet(kind)
baseMouth(active and "none" or kind)
end
local function sad()
D.mouthSet("none")
for i=1,2 do D.brows[i].Visible=false D.tears[i].Visible=false end
end
local baseSet=D.set
function D.set(name)
baseSet(name)
if active then sad()end
end
C.stage2Eyes=function()
local list={}
for _,st in ipairs(D.strands)do if st.eye then list[#list+1]=st.f end end
return list
end
function D.glitchHair()
local rgb=Color3.fromRGB
local COLS={rgb(255,225,40),rgb(255,40,70),rgb(0,240,255),rgb(255,70,170),rgb(255,255,255),rgb(30,90,255),rgb(70,255,140)}
local strips={}
for _,st in ipairs(D.strands)do
if st.pixel and not st.eye then strips[#strips+1]={f=st.f,y=st.y,base=st.f.BackgroundColor3}end
end
if#strips==0 then return end
local chips={}
local function scatter(c)
c.Position=UDim2.fromScale(math.random()*0.85,math.random(-3,3)*0.1)
c.Size=UDim2.fromScale(0.05+math.random()*0.25,math.random()<0.25 and 0.4 or 1)
c.BackgroundColor3=COLS[math.random(#COLS)]
end
for i=1,40 do
chips[i]=mk("Frame",{BorderSizePixel=0,ZIndex=1,Active=false},strips[math.random(#strips)].f)
scatter(chips[i])
end
task.spawn(function()
local changed={}
while RUN.on and strips[1].f.Parent do
for _,s in ipairs(changed)do s.f.BackgroundColor3=s.base end
table.clear(changed)
if math.random()<0.6 then
local y,col=strips[math.random(#strips)].y,COLS[math.random(#COLS)]
for _,s in ipairs(strips)do
if math.abs(s.y-y)<0.05 then s.f.BackgroundColor3=col changed[#changed+1]=s end
end
end
for i=1,10 do
local s=strips[math.random(#strips)]
s.f.BackgroundColor3=COLS[math.random(#COLS)]
changed[#changed+1]=s
end
for i=1,14 do scatter(chips[math.random(#chips)])end
task.wait(0.12)
end
end)
end
C.stage2=function(on)
on=on==true
if on==active then return end
active=on
C.stage2On=on
if on then
build()
D.glitchHair()
show(true)
sad()
else
for i=#D.strands,1,-1 do
if D.strands[i].pixel then table.remove(D.strands,i)end
end
if layer then layer:Destroy()layer=nil end
show(false)
for i=1,2 do D.brows[i].Visible=false D.tears[i].Visible=false end
D.set(C.cur)
end
end
end
D.cx,D.cy,D.wx,D.wy=0,0,0,0
local animT0,animAcc,turn=os.clock(),0,0
bind(RunService.Heartbeat,function(dt)
C.fps=(C.fps or 60)*0.97+(1/math.max(dt,0.001))*0.03
animAcc+=dt
if animAcc<1/(C.stage2On and 20 or C.animFps or 30)-0.001 then return end
local step=math.min(animAcc,0.1)
animAcc=0
if not(RUN.on and C.on and D.root.Visible and U.root.Visible)then D.wind.last=nil return end
local resting=C.sleeping or C.mini
local wind=D.flow and D.blow(step)or 0
if C.busy or(C.sleeping and wind<0.02)then return end
local t=os.clock()-animT0
local wild=(C.dancing or C.cur=="dance" or C.cur=="hype")and 2 or 1
turn=1-turn
if D.flow then
D.phase+=step*1.7*wild
D.sway(D.phase,wild>1 and 1.4 or 1)
for _,s in ipairs(D.spark)do
s.f.Position=UDim2.fromScale(s.x+D.wind.bx*0.09,s.y+D.wind.by*0.06
+math.sin(D.wind.flutter+s.seed)*0.02*D.wind.air)
end
end
if resting then return end
if D.sweat and C.cur and C.draw[C.cur]and C.draw[C.cur].sweat then
for i,w in ipairs(D.sweat)do
local step=math.floor(((t*0.9+i*0.37)%1)*8)
w.f.Position=UDim2.fromScale(w.x,w.y+step*0.03)
if w.step~=step then
w.step=step
local fade=step>=7 and 0.7 or step>=6 and 0.35 or 0
for _,q in ipairs(w.px)do q.BackgroundTransparency=fade end
end
end
D.px=nil
for i,e in ipairs(D.eyes)do
if e.px then
e.px.Position=UDim2.fromScale((i==1 and 0.29 or 0.71)+(math.random()-0.5)*0.012,0.5+(math.random()-0.5)*0.012)
end
end
end
for i,st in ipairs(D.stars)do
if st.f.Visible then
st.f.Position=UDim2.fromScale(st.x+math.cos(t*2+i*2)*0.02,st.y+math.sin(t*3+i*2)*0.05)
st.f.Rotation=math.sin(t*2.5+i)*18
end
end
for i,s in ipairs(D.spark)do
if i%2==turn then
s.f.BackgroundTransparency=0.8-0.8*(0.5+0.5*math.sin(t*3+s.seed*3))
end
end
for _,h in ipairs(D.hands)do
h.f.Position=UDim2.fromScale(h.bx+math.sin(t*1.7+h.ph)*0.008,h.by+math.sin(t*2.2+h.ph)*0.02*wild)
h.f.Rotation=h.sx*10+math.sin(t*2+h.ph)*6*wild
end
local d=C.cur and C.draw[C.cur]
if d and d.l=="open" and not d.cross then
local gx,gy=0,0
if D.look then
gx,gy=D.look[1],D.look[2]
elseif C.follow then
local m=UIS:GetMouseLocation()
local c=U.img.AbsolutePosition+U.img.AbsoluteSize/2+GuiService:GetGuiInset()
local v=Vector2.new(m.X-c.X,m.Y-c.Y)
if v.Magnitude>4 then
local k=math.min(v.Magnitude/220,1)
gx,gy=v.Unit.X*k,v.Unit.Y*k
end
else
if math.random()<0.02 then D.wx,D.wy=(math.random()-0.5)*1.6,(math.random()-0.5)*1.2 end
gx,gy=D.wx,D.wy
end
D.cx+=(gx-D.cx)*0.3
D.cy+=(gy-D.cy)*0.3
if math.abs(D.cx-(D.px or 9))+math.abs(D.cy-(D.py or 9))>0.03 then
D.px,D.py=D.cx,D.cy
for _,e in ipairs(D.eyes)do
e.iris.Position=UDim2.fromScale(0.5+D.cx*0.08,0.5+D.cy*0.08)
end
end
end
if C.sparkle~=false and math.random()<0.008 then
D.slice.Position=UDim2.fromScale(0.5,0.2+math.random()*0.7)
D.slice.Visible=true
local h=D.hair[math.random(2,11)]
h.s.paint(CYAN)
task.delay(0.07,function()
D.slice.Visible=false
h.s.paint(h.col)
end)
end
end)
task.spawn(function()
while RUN.on do
task.wait(2.5+math.random()*3)
local d=C.cur and C.draw[C.cur]
if D.root.Visible and d and d.l=="open" and not d.mask and not d.eyeScale and not C.sleeping then
for _,e in ipairs(D.eyes)do if not e.big.Visible then e.box.Visible=false e.flat.Visible=true end end
task.wait(0.12)
D.set(C.cur)
end
end
end)
function C.setCorner(c)
local map={["Bottom right"]=Vector2.new(1,1),["Bottom left"]=Vector2.new(0,1),
["Top right"]=Vector2.new(1,0),["Top left"]=Vector2.new(0,0)}
local a=map[c]or map["Bottom right"]
C.corner=c
U.root.AnchorPoint=a
U.root.Position=UDim2.new(a.X,a.X==1 and-14 or 14,a.Y,a.Y==1 and-14 or 14)
U.list.VerticalAlignment=a.Y==1 and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
U.list.HorizontalAlignment=a.X==1 and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left
U.bubble.LayoutOrder=a.Y==1 and 1 or 3
end
function C.openSearch()
if not C.on then return end
C.touch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
C.searching=true
U.search.Visible,U.results.Visible=true,true
C.say("Whatcha lookin' for, choom? Try 'chess', 'dance', 'joke'...","screen",0)
C.showResults(C.suggest())
U.search:CaptureFocus()
end
function C.closeSearch()
C.searching=false
U.search.Text=""
U.search.Visible,U.results.Visible=false,false
C.showResults({})
end
function C.showResults(list)
for i,b in ipairs(U.rows)do
local c=list[i]
if c then
local t=c.state and C.tg(c.state)
b.Text=c.label ..(t and(t.CurrentValue and "   [ON]" or "   [OFF]")or "")
b.Visible=true
U.hit[i]=c
else
b.Visible=false
U.hit[i]=nil
end
end
end
function C.run(c)
if not c then return end
C.touch()
C.closeSearch()
local ok,reply=pcall(c.run)
if ok then
C.say(reply or C.pick("done"),c.hype and "hype" or "happy")
else
warn("[Capri] " .. tostring(reply))
C.say("Oof, glitch in the matrix. Try again, choom.","think")
end
end
local MILESTONE={
[10]="Okay okay, you're growing on me, choom.",
[25]="Twenty-five pets! I'm basically your sidekick now.",
[50]="Fifty pets. Best. Operator. Ever.",
[100]="A hundred! Legend status unlocked, choom!",
}
function C.petIt()
if C.sleeping then C.wake()return end
C.touch()
if C.mini then
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
end
local now=os.clock()
C.burst=(now-(C.lastPet or 0)<1.5)and((C.burst or 0)+1)or 1
C.lastPet=now
C.affection=C.affection+1
if C.burst>=5 then
C.burst=0
C.say(C.pick("poke"),"poke",4)
elseif MILESTONE[C.affection]then
C.say(MILESTONE[C.affection],"heart",6)
else
C.say(C.pick("pet"),"heart",4)
end
end
function C.sleep()
if C.mini then return end
C.sleeping=true
C.tok=(C.tok or 0)+1
U.bubble.Visible=false
C.pose(math.random()<0.5 and "stare" or "sleep")
end
function C.wake(line)
C.touch()
C.say(line or C.pick("wake"),"think",4)
end
local function says(q,...)
local padded=" " .. q .. " "
for _,w in ipairs({...})do
if padded:find("%f[%a]" .. w .. "%f[%A]")then return true end
end
return false
end
function C.chat(q)
q=q:lower()
local function say(t,p,h)C.closeSearch()C.say(t,p,h)return true end
if says(q,"thank","thanks","thx","ty")then
return say(C.pick("thanks"),"joyful")
elseif says(q,"who are you","intro")or(#q<=8 and says(q,"hi","hey","hello","hie"))then
return say("Heya, choom! " .. C.lines.intro,"wink",8)
elseif says(q,"help")then
return say(C.lines.help,"sky",9)
elseif says(q,"joke")then
return say(JOKES[math.random(#JOKES)],"laugh",8)
elseif says(q,"coin","flip")then
return say("Coin says: " ..(math.random(2)==1 and "HEADS" or "TAILS").. ", choom!","wink",4)
elseif says(q,"dice","roll")then
return say("Rolled a " .. math.random(6).. "!","hype",4)
elseif says(q,"headpat","headpats","pet","pat","pats")then
C.closeSearch()C.petIt()return true
elseif says(q,"sleep","nap")then
C.closeSearch()C.sleep()return true
elseif says(q,"hype","cheer")then
return say("LET'S GOOO, CHOOM!! You've got this!","hype",5)
elseif says(q,"time","clock")then
return say("It's " .. os.date("%H:%M").. " on your clock, choom.","sky",5)
elseif says(q,"streak","daily","affection")then
local _,n=C.daily()
return say("Check-in streak: " .. tostring(n).. " day(s). Pets so far: " .. C.affection .. ".","sky",6)
end
end
function C.react(kind,extra)
local L=C.lines
if kind=="boss" then
C.say(L.boss[math.random(#L.boss)]:format(tostring(extra)),"hype",6)
elseif kind=="lowhp" then
C.say(C.pick("lowhp"),"shock",4)
elseif kind=="died" then
C.say(C.pick("died"),"dead",5)
elseif kind=="join" then
if not U.bubble.Visible and not C.sleeping then
C.say(L.join[math.random(#L.join)]:format(tostring(extra)),"wink",4)
end
end
end
U.search:GetPropertyChangedSignal("Text"):Connect(function()
C.qtok=(C.qtok or 0)+1
local my=C.qtok
if#U.search.Text>=2 then C.pose("think")end
task.delay(0.3,function()
if my~=C.qtok or not C.searching then return end
local q=U.search.Text
if#q<2 then C.showResults(C.suggest())C.pose("screen")return end
local list=C.find(q)
C.showResults(list)
if#list==0 then
C.pose("think")
C.setMsg("Hmm... nothing matched. Try 'chess', 'dance' or 'joke'.")
else
C.pose("screen")
C.setMsg("Got some hits! Pick one, choom (Enter runs the top one).")
end
end)
end)
U.search.FocusLost:Connect(function(enter)
if not(enter and#U.search.Text>=2)then return end
local text=U.search.Text
local low=text:lower()
if C.chat(text)then return end
local top=C.find(text)[1]
if top then
C.run(top)
else
C.pose("think")
C.setMsg("Hmm... nothing matched. Try 'chess', 'dance' or 'joke'.")
end
end)
bSearch.MouseButton1Click:Connect(C.openSearch)
bHelp.MouseButton1Click:Connect(function()C.touch()C.closeSearch()C.say(C.lines.help,"sky",9)end)
bMin.MouseButton1Click:Connect(function()
C.touch()
C.closeSearch()
C.mini=true
U.bubble.Visible=false
U.img.Size=UDim2.fromOffset(64,64)
C.pose("chibi")
end)
KEEP_ON["Eyes follow cursor"]=true
KEEP_ON["Hair motion"]=true
KEEP_ON["Drag Capri (hold and move)"]=true
KEEP_ON["Hotkey J opens Capri"]=true
KEEP_ON["Capri voice"]=true
KEEP_ON["Capri jumpscares"]=true
KEEP_ON["Capri silly wandering"]=true
for _,n in ipairs({"Capri sparkles & glitches","Hair shadow layer","Game window effects","Performance mode (low lag)"})do
KEEP_ON[n]=true
end
local MOVES={
{name="Bounce",face="joyful",run=function(t)
local b=math.sin(t*8)
return b*4,0,-math.abs(b)*0.12,{-0.45,0.50-b*0.35},{1.45,0.50+b*0.35}
end},
{name="Sway",face="wink",run=function(t)
local s=math.sin(t*4)
return s*16,s*0.18,0,{-0.02+s*0.30,0.95},{1.02+s*0.30,0.95}
end},
{name="Spin",face="star",run=function(t)
local turn=(t%1.5)/1.5
local spin=turn<0.55 and(turn/0.55)*360 or 0
return spin,0,-math.sin(math.min(turn/0.55,1)*math.pi)*0.16,{-0.55,0.45},{1.55,0.45}
end},
{name="Robot",face="serious",run=function(t)
local k=math.floor(t*4)%4
local tilt=({-12,0,12,0})[k+1]
local x=({-0.08,0,0.08,0})[k+1]
return tilt,x,0,{-0.40,(k<2)and 0.15 or 0.85},{1.40,(k<2)and 0.85 or 0.15}
end},
{name="Orbit",face="happy",run=function(t)
local a=t*4.5
return math.sin(a)*6,math.cos(a)*0.08,math.sin(a)*0.08,
{0.5+math.cos(a)*0.95,0.5+math.sin(a)*0.62},{0.5-math.cos(a)*0.95,0.5-math.sin(a)*0.62}
end},
}
local function settle()
C.dancing=false
U.img.Rotation=0
D.root.Position=UDim2.fromScale(0,0)
local d=C.cur and C.draw[C.cur]
D.armsUp(d and d.arms)
end
function C.dance(pick)
if not(U.gui and C.on)then return end
C.touch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
local order
if pick=="all" then
order={1,2,3,4,5}
else
local i=MOVES[pick]and pick
if not i then
i=math.random(#MOVES)
if i==C.lastMove then i=i%#MOVES+1 end
end
order={i}
end
local each=(#order>1)and 3 or 4.5
C.dtok=(C.dtok or 0)+1
local my=C.dtok
C.dancing=true
task.spawn(function()
for _,i in ipairs(order)do
if not(RUN.on and C.dtok==my)or C.mini or C.sleeping then break end
local move=MOVES[i]
C.lastMove=i
C.say(C.pick("dance").. " (" .. move.name .. ")",move.face,each)
local t0=os.clock()
while RUN.on and C.dtok==my and not C.mini and not C.sleeping and os.clock()-t0<each do
C.touch()
local rot,x,y,left,right=move.run(os.clock()-t0)
U.img.Rotation=rot
D.root.Position=UDim2.fromScale(x,y)
for _,h in ipairs(D.hands)do
local p=h.sx<0 and left or right
h.bx,h.by=p[1],p[2]
h.f.Position=UDim2.fromScale(h.bx,h.by)
end
task.wait(0.033)
end
end
if C.dtok==my then settle()end
end)
end
C.scares=true
do
local count,ignored,warned,last=0,0,false,0
local REACT={
{"shock",{"EEP! Don't sneak up on me!","Gah! My pixels jumped!","W-whoa!! Warn a girl first!"}},
{"confused",{"Huh? Peeka... what?","Was that supposed to scare me?","Wait, where did you even come from?"}},
{"laugh",{"Pfft, that was your best boo?","Ha! I've seen scarier loading screens.","So scary. I'm trembling. Not."}},
}
local scream
pcall(function()
local rate,n,data=22050,15000,{}
for i=0,n-1 do
local f=300+900*i/n
local v=((i*f/rate)%1<0.5 and 60 or-60)+math.random(-50,50)
data[#data+1]=string.char(math.floor(128+v*(1-i/n)))
end
data=table.concat(data)
writefile("capri_scare.wav","RIFF" .. string.pack("<I4",36+#data).. "WAVEfmt "
.. string.pack("<I4I2I2I4I4I2I2",16,1,1,rate,rate,1,8).. "data" .. string.pack("<I4",#data).. data)
local ss=game:GetService("SoundService")
local old=ss:FindFirstChild("CapriScare")
if old then old:Destroy()end
scream=mk("Sound",{Name="CapriScare",SoundId=getcustomasset("capri_scare.wav")},ss)
end)
local function jumpscare(big)
local anchor,pos=U.root.AnchorPoint,U.root.Position
C.locked=true
C.dtok=(C.dtok or 0)+1
C.tok=(C.tok or 0)+1
local gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=59,IgnoreGuiInset=true,ResetOnSpawn=false},espContainer.Parent)
local ok,err=pcall(function()
U.bubble.Visible=false
local back=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0},gui)
task.wait(big and 1.6 or 0.7)
local cam=workspace.CurrentCamera
local h=cam and cam.ViewportSize.Y or 700
U.root.AnchorPoint=Vector2.new(0.5,0.5)
U.root.Position=UDim2.fromScale(0.5,0.5)
C.pose(big and "dead" or "stare")
if scream then
scream.Volume=big and 1 or 0.6
scream.PlaybackSpeed=big and 0.7 or 1
scream:Play()
end
local t0,length=os.clock(),big and 1.8 or 0.9
while RUN.on and os.clock()-t0<length do
local a=math.min((os.clock()-t0)/0.15,1)
local size=h*(big and 1.15 or 0.7)*(0.2+0.8*a)
local shake=big and 45 or 18
U.img.Size=UDim2.fromOffset(size,size)
U.img.Rotation=math.random(-shake,shake)/4
U.root.Position=UDim2.new(0.5,math.random(-shake,shake),0.5,math.random(-shake,shake))
if big then
back.BackgroundColor3=(os.clock()-t0)%0.5<0.25 and Color3.fromRGB(90,0,15)or Color3.new(0,0,0)
if os.clock()-t0>0.7 then C.pose("angry")end
end
task.wait(0.04)
end
end)
if not ok then warn("[Capri] jumpscare: " .. tostring(err))end
gui:Destroy()
U.root.AnchorPoint,U.root.Position=anchor,pos
U.img.Rotation,U.img.Size=0,UDim2.fromOffset(130,130)
C.locked=false
end
function C.peek()
if not(U.gui and C.on)or C.locked then return end
C.touch()
C.closeSearch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
if os.clock()-last>120 then count,ignored,warned=0,0,false end
last=os.clock()
if warned then
ignored+=1
if ignored<3 then
C.say(ignored==1 and "Hey. I told you NOT to do that." or "Last warning, choom. One more and you'll regret it.","angry",5)
return
end
count,ignored,warned=0,0,false
task.spawn(function()
local line,out
if C.scares then
jumpscare(true)
local h=hum()
if h then
C.locked=true
h.Health=0
pcall(function()player.Character:BreakJoints()end)
line,out=C.strike()
task.wait(0.5)
C.locked=false
end
end
C.say(line or "AHAHA! I warned you! Enjoy the respawn, choom!",line and "angry" or "laugh",7)
if out then
task.wait(5)
if RUN.on and C.kickOn then C.teach()end
end
end)
return
end
count+=1
if count>=8 then
warned=true
task.spawn(function()
if C.scares then jumpscare(false)end
C.say("BOO! AHAHA, your face! Now don't do that anymore, okay?","laugh",7)
end)
elseif count>=6 then
C.say(count==6 and "Okay, that's getting old..." or "Seriously. Stop it. I'm getting annoyed.","pout",5)
else
local r=REACT[math.random(#REACT)]
C.say(r[2][math.random(#r[2])],r[1],5)
end
end
end
function C.timer(n)
n=math.clamp(n,1,7200)
C.say("Timer set: " .. n .. " s. I'll yell when it's up!","laptop",4)
task.delay(n,function()
if not RUN.on then return end
C.touch()
if C.mini then C.mini=false U.img.Size=UDim2.fromOffset(130,130)end
C.say("TIME'S UP, choom!! (" .. n .. " s)","hype",8)
toast("Capri timer","Time's up! (" .. n .. " s)")
end)
end
function C.tap(pos)
if C.sleeping then C.wake()return end
if C.mini then
C.touch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
C.say(C.pick("back"),"happy",5)
return
end
local fy=(pos.Y-U.img.AbsolutePosition.Y)/math.max(U.img.AbsoluteSize.Y,1)
C.touch()
if fy<0.30 then
C.petIt()
elseif fy<0.62 then
C.affection+=1
C.say(C.pick("boop"),"poke",3)
elseif fy<0.80 then
C.affection+=1
C.say(C.pick("mouth"),"shy",4)
else
C.petIt()
end
end
local drag={}
local function isPress(i)
return i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch
end
U.img.InputBegan:Connect(function(i)
if isPress(i)then
drag.on,drag.moved=true,false
drag.start,drag.pos=i.Position,U.root.Position
end
end)
bind(UIS.InputChanged,function(i)
if not drag.on then return end
if i.UserInputType~=Enum.UserInputType.MouseMovement and i.UserInputType~=Enum.UserInputType.Touch then return end
local d=i.Position-drag.start
if not drag.moved and math.abs(d.X)+math.abs(d.Y)>10 then
drag.moved=true
if C.canDrag then C.touch()C.pose("hype")end
end
if drag.moved and C.canDrag then
U.root.Position=UDim2.new(drag.pos.X.Scale,drag.pos.X.Offset+d.X,drag.pos.Y.Scale,drag.pos.Y.Offset+d.Y)
end
end)
bind(UIS.InputEnded,function(i)
if not(drag.on and isPress(i))then return end
drag.on=false
if drag.moved then
if C.canDrag then
local face=({"surprised","unsure","impressed","happy"})[math.random(4)]
C.say(C.pick("moved_" .. face),face,4)
end
else
C.tap(drag.start)
end
end)
U.img.MouseEnter:Connect(function()
if C.on and not(C.sleeping or C.mini or C.searching or U.bubble.Visible)and math.random()<0.3 then
C.pose("wink")
task.delay(1.2,function()
if C.cur=="wink" and not U.bubble.Visible and not C.searching and not C.sleeping then C.pose("sky")end
end)
end
end)
bind(UIS.InputBegan,function(i,gp)
if gp or not(C.hotkey and C.on)then return end
if i.KeyCode==Enum.KeyCode.J then
C.openSearch()
task.delay(0.08,function()
if U.search.Text=="j" or U.search.Text=="J" then U.search.Text="" end
end)
end
end)
do
local IDLE=20
local last=os.clock()
C.antics=true
local ACTS={
{face="bleh",text="Bleeeh! Bet you can't catch me!",spin=0,wiggle=16,hops=3},
{face="derp",text="Uhh... which one of you is my operator?",spin=0,wiggle=28,hops=1},
{face="goofy",text="Wheee! Cartwheel time!",spin=360,wiggle=0,hops=1},
{face="bleh",text="Boing, boing, boing!",spin=0,wiggle=8,hops=5},
{face="derp",text="I meant to float over here. Totally.",spin=-360,wiggle=0,hops=2},
}
local function free()
return RUN.on and C.on and C.antics and U.gui.Enabled and U.root.Visible and U.img.Visible
and not(C.sleeping or C.yawning or C.mini or C.searching or C.playing or C.busy or C.dancing or C.locked or C.inScene or drag.on)
end
local function spot()
local screen=U.gui.AbsoluteSize
local here=U.img.AbsolutePosition+U.img.AbsoluteSize/2
local best,far=here,-1
for _=1,6 do
local v=Vector2.new(math.random(110,math.max(111,math.floor(screen.X)-110)),
math.random(190,math.max(191,math.floor(screen.Y)-100)))
local dist=(v-here).Magnitude
if dist>far then best,far=v,dist end
if dist>250 then break end
end
return best-here
end
local function act()
local a=ACTS[math.random(#ACTS)]
if a==C.lastAntic then a=ACTS[(table.find(ACTS,a)%#ACTS)+1]end
C.lastAntic=a
local mark=C.lastAct
C.say(a.text,a.face,3)
local from,move=U.root.Position,spot()
local t0,secs=os.clock(),1.6
while free()and C.lastAct==mark do
local k=math.min((os.clock()-t0)/secs,1)
local e=k*k*(3-2*k)
local hop=math.abs(math.sin(k*math.pi*a.hops))*45
U.root.Position=from+UDim2.fromOffset(move.X*e,move.Y*e-hop)
U.img.Rotation=a.spin*e+math.sin(k*math.pi*8)*a.wiggle*(1-k)
if k>=1 then break end
task.wait(0.033)
end
if not(C.dancing or C.inScene)then U.img.Rotation=0 end
end
task.spawn(function()
while RUN.on do
task.wait(0.5)
if free()and not U.bubble.Visible and os.clock()-math.max(C.lastAct,last)>=IDLE then
local ok,err=pcall(act)
if not ok then warn("[Capri] antics: " .. tostring(err))end
last=os.clock()
end
end
end)
end
local lastJump=0
bind(UIS.JumpRequest,function()
if C.on and C.chatter and not(C.sleeping or C.mini or C.searching or U.bubble.Visible)
and os.clock()-lastJump>25 and math.random()<0.2 then
lastJump=os.clock()
C.say(C.pick("jump"),"hype",2)
end
end)
local baseSleep=C.sleep
function C.sleep()
if C.mini or C.sleeping or C.yawning then return end
C.yawning=true
local mark=C.lastAct
C.say("*yaaawn* ...so sleepy, choom...","sleep",2)
task.delay(3.2,function()
C.yawning=false
if RUN.on and not C.mini and C.lastAct==mark then baseSleep()end
end)
end
function C.praised()
if not(U.gui and C.on)then return end
C.touch()
C.closeSearch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
local moods={"embarrassed","impressed","amazed","hyped"}
local i=math.random(#moods)
if i==C.lastPraise then i=i%#moods+1 end
C.lastPraise=i
C.affection+=1
C.say(C.pick("praise_" .. moods[i]),moods[i],5)
end
do
local ICONS={rock="✊",paper="✋",scissors="✌"}
local BEATS={rock="scissors",paper="rock",scissors="paper"}
local MOVES={"rock","paper","scissors"}
local LIMIT=10
local VIOLET=Color3.fromRGB(120,60,255)
local G,game_={},{token=0}
local function label(par,y,h,size,color,z)
return mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,12,0,y),Size=UDim2.new(1,-24,0,h),
Font=Enum.Font.GothamBlack,TextSize=size,TextColor3=color,TextWrapped=true,Text="",ZIndex=z or 23},par)
end
local function framed(b,color)
mk("UIStroke",{Color=color,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},b)
b.ZIndex=24
return b
end
local function build()
if G.panel then return end
G.panel=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.fromOffset(330,262),
BackgroundColor3=DARK,BorderSizePixel=0,Visible=false,Active=true,ZIndex=20},U.gui)
mk("UICorner",{CornerRadius=UDim.new(0,12)},G.panel)
mk("UIStroke",{Color=PINK,Thickness=2.5},G.panel)
for _,p in ipairs({{0,0,26,PINK},{1,0,20,GREEN},{0,1,20,GREEN},{1,1,26,PINK}})do
mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(p[1],0,p[2],0),Size=UDim2.fromOffset(p[3],p[3]),
Rotation=45,BackgroundColor3=p[4],BorderSizePixel=0,ZIndex=21},G.panel)
end
for _,p in ipairs({{0.08,0.14},{0.9,0.1},{0.95,0.55},{0.05,0.66},{0.82,0.93}})do
dbox(G.panel,p[1],p[2],0.012,0.015,WHITE,22,1)
end
G.slices={}
for i,col in ipairs({CYAN,PINK,VIOLET})do
G.slices[i]=mk("Frame",{Size=UDim2.fromOffset(60,3),Position=UDim2.new(0,-4,i*0.27,0),
BackgroundColor3=col,BackgroundTransparency=0.25,BorderSizePixel=0,ZIndex=22},G.panel)
end
G.ghosts={label(G.panel,8,20,16,CYAN,22),label(G.panel,8,20,16,PINK,22)}
G.title=label(G.panel,8,20,16,WHITE)
for _,t in ipairs({G.title,G.ghosts[1],G.ghosts[2]})do t.Text="ROCK // PAPER // SCISSORS" end
local back=mk("Frame",{Position=UDim2.new(0,18,0,36),Size=UDim2.new(1,-36,0,8),
BackgroundColor3=Color3.fromRGB(45,30,60),BorderSizePixel=0,ZIndex=23},G.panel)
G.fill=mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=GREEN,BorderSizePixel=0,ZIndex=24},back)
G.clock=label(G.panel,48,18,13,GREEN)
G.score=label(G.panel,68,16,12,Color3.fromRGB(190,175,215))
G.info=label(G.panel,88,62,18,WHITE)
G.moves={}
for i,move in ipairs(MOVES)do
local b=framed(btn(ICONS[move] .. "\n" .. move:upper(),G.panel),GREEN)
b.Size=UDim2.fromOffset(92,74)
b.Position=UDim2.new(0,18+(i-1)*101,0,160)
b.TextSize=15
b.MouseButton1Click:Connect(function()G.play(move)end)
G.moves[i]=b
end
local function option(text,color,fn)
local b=framed(btn(text,G.panel),color)
b.MouseButton1Click:Connect(fn)
return b
end
G.again=option("TRY AGAIN",GREEN,function()G.start(game_.best)end)
G.three=option("3 ROUNDS",CYAN,function()G.start(3)end)
G.stop=option("STOP PLAYING",PINK,function()G.close(true)end)
local x=mk("TextButton",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,8),Size=UDim2.fromOffset(20,20),
BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=14,TextColor3=PINK,Text="X",ZIndex=25},G.panel)
x.MouseButton1Click:Connect(function()G.close(true)end)
C.fx(G.panel)
end
local function showMoves(on)
for _,b in ipairs(G.moves)do b.Visible=on end
if on then G.again.Visible,G.three.Visible,G.stop.Visible=false,false,false end
end
local function showOptions(won)
showMoves(false)
local list=won and{G.again,G.three,G.stop}or{G.again,G.stop}
G.three.Visible=false
local w=(294-(#list-1)*8)/#list
for i,b in ipairs(list)do
b.Size=UDim2.fromOffset(w,44)
b.Position=UDim2.new(0,18+(i-1)*(w+8),0,176)
b.Visible=true
end
end
local function scoreText()
if game_.best==1 then return "single round" end
return("round %d of 3   |   you %d - %d Capri"):format(math.min(game_.you+game_.her+1,3),game_.you,game_.her)
end
local function countdown()
local LIMIT=({Easy=15,Normal=10,Hard=4})[C.diff]
game_.token+=1
local my=game_.token
game_.open=true
showMoves(true)
G.info.Text="Pick your move!"
G.score.Text=scoreText()
C.say("Rock, paper, scissors... choose, choom!","think",LIMIT)
task.spawn(function()
local t0,n=os.clock(),0
while RUN.on and game_.token==my and game_.open do
local left=LIMIT-(os.clock()-t0)
if left<=0 then G.play(nil)return end
n+=1
C.touch()
G.fill.Size=UDim2.new(left/LIMIT,0,1,0)
G.fill.BackgroundColor3=left>3 and GREEN or PINK
G.clock.Text=math.ceil(left).. "s"
local jolt=math.random()<0.15 and math.random(-4,4)or 1
G.ghosts[1].Position=UDim2.new(0,12-jolt,0,8)
G.ghosts[2].Position=UDim2.new(0,12+jolt,0,9)
if n%5==0 then
local s=G.slices[math.random(#G.slices)]
s.Size=UDim2.fromOffset(math.random(20,90),math.random(2,4))
s.Position=UDim2.new(0,math.random(-6,270),math.random(),0)
end
task.wait(0.1)
end
end)
end
function G.play(mine)
if not game_.open then return end
game_.open=false
C.touch()
local hers=MOVES[math.random(3)]
local result=(not mine and "lose")or(mine==hers and "tie")or(BEATS[mine]==hers and "win")or "lose"
local match=game_.best==3
if result=="win" then game_.you+=1 elseif result=="lose" then game_.her+=1 end
local shown=(mine and("You " .. ICONS[mine])or "Time's up!").. "   vs   " .. ICONS[hers] .. " Capri\n"
showMoves(false)
G.clock.Text=""
G.fill.Size=UDim2.new(0,0,1,0)
local over=not match or game_.you==2 or game_.her==2
if not over then
G.info.Text=shown ..(result=="win" and "Round to you!" or result=="lose" and "Round to Capri!" or "Tie, go again!")
G.score.Text=("you %d - %d Capri"):format(game_.you,game_.her)
local face=result=="win" and "surprised" or result=="lose" and "smug" or "confused"
C.say(C.pick("rps_" .. result),face,3)
local my=game_.token
task.delay(2,function()
if RUN.on and game_.token==my and G.panel.Visible then countdown()end
end)
return
end
if match then
result=game_.you>game_.her and "win" or "lose"
G.score.Text=("final:  you %d - %d Capri"):format(game_.you,game_.her)
end
G.info.Text=shown ..(result=="win" and "VICTORY!" or result=="lose" and "YOU LOSE..." or "IT'S A TIE!")
G.info.TextColor3=result=="win" and GREEN or result=="lose" and PINK or CYAN
local face=result=="win" and({"surprised","impressed","pout"})[math.random(3)]
or result=="lose" and({"smug","laugh","hyped"})[math.random(3)]or "confused"
C.say(C.pick("rps_" .. result),face,6)
showOptions(result=="win")
end
function G.start(best)
if not(U.gui and C.on)then return end
build()
C.touch()
C.closeSearch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
game_.best,game_.you,game_.her=best or 1,0,0
C.playing=true
G.info.TextColor3=WHITE
G.panel.Visible=true
countdown()
end
function G.close(talk)
game_.token+=1
game_.open=false
C.playing=false
if G.panel then G.panel.Visible=false end
if talk then C.say("Good game, choom! Rematch any time.","happy",4)end
end
C.openRPS=function()if C.closeFun then C.closeFun()end if C.closeGame then C.closeGame()end G.start(1)end
C.closeRPS=function()G.close(false)end
end
C.diff="Normal"
function C.fx(panel)
local tween=game:GetService("TweenService")
local scale=mk("UIScale",{Scale=1},panel)
local stroke,grad=panel:FindFirstChildOfClass("UIStroke"),nil
if stroke then
stroke.Color,stroke.Thickness=WHITE,3
grad=mk("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,PINK),
ColorSequenceKeypoint.new(0.5,CYAN),ColorSequenceKeypoint.new(1,GREEN)})},stroke)
end
local function piece(col,z)
return mk("Frame",{BackgroundColor3=col,BorderSizePixel=0,ZIndex=z,Active=false},panel)
end
local scan=piece(CYAN,30)
scan.Size,scan.BackgroundTransparency=UDim2.new(1,0,0,2),0.7
local stars={}
for i=1,10 do
stars[i]=mk("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(14,14),
Text="★",TextSize=14,TextColor3=({PINK,GREEN,WHITE})[i%3+1],ZIndex=31},panel)
end
local function border(u)
u=(u%1)*4
if u<1 then return UDim2.new(u,0,0,-10)
elseif u<2 then return UDim2.new(1,10,u-1,0)
elseif u<3 then return UDim2.new(3-u,0,1,10)end
return UDim2.new(0,-10,4-u,0)
end
local tok=0
panel:GetPropertyChangedSignal("Visible"):Connect(function()
tok+=1
if not panel.Visible then return end
local my=tok
local fancy=C.gameFx~=false
scan.Visible=fancy
for _,st in ipairs(stars)do st.Visible=fancy end
if not fancy then scale.Scale,panel.Rotation=1,0 return end
scale.Scale,panel.Rotation=0,-12
local info=TweenInfo.new(0.45,Enum.EasingStyle.Back)
tween:Create(scale,info,{Scale=1}):Play()
tween:Create(panel,info,{Rotation=0}):Play()
for i=1,8 do
local f=piece(({PINK,DARK,CYAN,DARK})[(i-1)%4+1],40)
local side=i%2
f.AnchorPoint=Vector2.new(side,0)
f.Position,f.Size=UDim2.fromScale(side,(i-1)/8),UDim2.fromScale(1,0.128)
task.delay(0.15+i*0.035,function()
tween:Create(f,TweenInfo.new(0.25),{Size=UDim2.fromScale(0,0.128)}):Play()
task.delay(0.3,function()f:Destroy()end)
end)
end
task.spawn(function()
while RUN.on and tok==my do
local t=os.clock()
if grad then grad.Rotation=(t*120)%360 end
scan.Position=UDim2.fromScale(0,(t*0.4)%1)
for i,st in ipairs(stars)do
st.Position=border(t*0.08+i/#stars)
st.TextTransparency=0.5+0.5*math.sin(t*5+i)
end
task.wait(0.05)
end
end)
end)
end
do
local G={token=0}
local DIM=Color3.fromRGB(40,28,55)
local function build()
if G.panel then return end
G.panel=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
Size=UDim2.fromOffset(300,350),BackgroundColor3=DARK,BorderSizePixel=0,Visible=false,
Active=true,ZIndex=20},U.gui)
mk("UIStroke",{Color=PINK,Thickness=2.5},G.panel)
local function label(y,color,size)
return mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(10,y),Size=UDim2.new(1,-20,0,20),
Font=Enum.Font.Arcade,TextSize=size,TextColor3=color,Text="",ZIndex=22},G.panel)
end
G.title,G.info=label(10,WHITE,16),label(34,GREEN,13)
G.board=mk("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(27,62),Size=UDim2.fromOffset(246,246),ZIndex=21},G.panel)
local function option(text,x,fn)
local b=btn(text,G.panel)
b.Position,b.Size,b.ZIndex=UDim2.fromOffset(x,316),UDim2.fromOffset(119,26),23
b.MouseButton1Click:Connect(fn)
end
option("RESTART",27,function()C.openGame(G.name)end)
option("QUIT",154,function()C.closeGame()C.say("Good game, choom!","happy",4)end)
C.fx(G.panel)
end
local function grid(cols,size,onClick)
local cells,my={},G.token
local gap=6
for i=1,size do
local side=(246-gap*(cols-1))/cols
local b=btn("",G.board)
b.Size=UDim2.fromOffset(side,side)
b.Position=UDim2.fromOffset(((i-1)%cols)*(side+gap),math.floor((i-1)/cols)*(side+gap))
b.TextSize,b.ZIndex,b.AutoButtonColor=30,22,false
b.MouseButton1Click:Connect(function()
if RUN.on and G.token==my then C.touch()onClick(i)end
end)
cells[i]=b
end
return cells
end
local function alive(my)return RUN.on and G.token==my end
local GAMES={}
GAMES.ttt={title="TIC-TAC-TOE",run=function(my)
local LINES={{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}
local board,over,busy,cells={},false,false,nil
local function won(m)
for _,l in ipairs(LINES)do
if board[l[1]]==m and board[l[2]]==m and board[l[3]]==m then return true end
end
end
local function put(i,m)
board[i]=m
cells[i].Text,cells[i].TextColor3=m,m=="X" and GREEN or PINK
end
local function check(m,text,face)
local full=true
for i=1,9 do if not board[i]then full=false end end
local win=won(m)
if not(win or full)then return false end
over=true
if not win then text,face="Draw! We're evenly matched.","confused" end
G.info.Text=win and(m=="X" and "You win!" or "Capri wins!")or "Draw!"
C.say(text,face,5)
return true
end
local function spot(m)
for i=1,9 do
if not board[i]then
board[i]=m
local w=won(m)
board[i]=nil
if w then return i end
end
end
end
local memo={}
local function solve(me,other)
local key=me
for i=1,9 do key ..=board[i]or "-" end
if memo[key]then return memo[key][1],memo[key][2]end
local best,moves=-100,{}
for i=1,9 do
if not board[i]then
board[i]=me
local free=0
for k=1,9 do if not board[k]then free+=1 end end
local v
if won(me)then v=1+free
elseif free==0 then v=0
else v=-solve(other,me)end
board[i]=nil
if v>best then best,moves=v,{i}
elseif v==best then moves[#moves+1]=i end
end
end
memo[key]={best,moves}
return best,moves
end
local function bestMove()
local _,moves=solve("O","X")
return moves[math.random(#moves)]
end
local function capriMove()
busy=true
G.info.Text="Capri is thinking..."
task.delay(0.5,function()
if not alive(my)then return end
local smart=({Easy=0.35,Normal=0.8,Hard=1})[C.diff]
local pick=(C.diff~="Easy" or math.random()<0.6)and spot("O")or nil
if not pick and math.random()<smart then pick=bestMove()end
if not pick then
local free={}
for k=1,9 do if not board[k]then free[#free+1]=k end end
pick=free[math.random(#free)]
end
put(pick,"O")
busy=false
if not check("O","Three in a row! Glitch wins.","smug")then G.info.Text="Your turn (X)" end
end)
end
cells=grid(3,9,function(i)
if over or busy or board[i]then return end
put(i,"X")
if check("X","You beat me! Well played.","impressed")then return end
capriMove()
end)
if math.random(2)==1 then
C.say("Coin toss says I start, choom!","smug",3)
capriMove()
else
C.say("Coin toss says you start!","happy",3)
G.info.Text="Your turn (X)"
end
end}
function C.closeGame()
G.token+=1
C.playing=false
if G.panel then G.panel.Visible=false end
end
function C.openGame(name)
local game_=GAMES[name]
if not(game_ and U.gui and C.on)then return end
if C.closeFun then C.closeFun()end
build()
C.closeRPS()
C.closeGame()
C.touch()
C.closeSearch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
for _,o in ipairs(G.board:GetChildren())do o:Destroy()end
G.name,C.playing=name,true
G.title.Text,G.info.Text=game_.title .. " - " .. C.diff:upper(),""
G.panel.Visible=true
C.say("Game on, choom!","excited",3)
game_.run(G.token)
end
end
do
local panel,title,ghosts,slices,tok=nil,nil,{},{},0
local VIOLET=Color3.fromRGB(120,60,255)
function C.closeFun()
tok+=1
if panel then panel.Visible=false end
end
local function build()
if panel then return end
panel=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
Size=UDim2.fromOffset(300,312),BackgroundColor3=DARK,BorderSizePixel=0,Visible=false,
Active=true,ZIndex=20},U.gui)
mk("UIStroke",{Color=PINK,Thickness=2.5},panel)
for _,c in ipairs({{0,0,PINK},{1,0,GREEN},{0,1,GREEN},{1,1,PINK}})do
mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(c[1],c[2]),Size=UDim2.fromOffset(20,20),
Rotation=45,BackgroundColor3=c[3],BorderSizePixel=0,ZIndex=21},panel)
end
for i,col in ipairs({CYAN,PINK,VIOLET})do
slices[i]=mk("Frame",{Position=UDim2.new(0,0,i*0.25,0),Size=UDim2.fromOffset(50,3),
BackgroundColor3=col,BackgroundTransparency=0.3,BorderSizePixel=0,ZIndex=21},panel)
end
local function text(col,z)
return mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,14),Size=UDim2.new(1,0,0,24),
Font=Enum.Font.Arcade,TextSize=20,TextColor3=col,Text="FUN MINIGAME",ZIndex=z},panel)
end
ghosts={text(CYAN,22),text(PINK,22)}
title=text(WHITE,23)
local function option(label,y,col,fn)
local b=btn(label,panel)
b.Position,b.Size,b.ZIndex,b.TextSize=UDim2.fromOffset(30,y),UDim2.fromOffset(240,34),24,15
b.TextColor3=col
mk("UIStroke",{Color=col,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},b)
b.MouseButton1Click:Connect(function()C.closeFun()C.touch()fn()end)
return b
end
option("✊ ROCK PAPER SCISSORS",52,GREEN,function()C.openRPS()end)
option("# TIC-TAC-TOE",94,WHITE,function()C.openGame("ttt")end)
local normal=option("♞ CHESS",140,Color3.fromRGB(255,205,60),function()C.extreme=false C.openChess()end)
normal.Size=UDim2.fromOffset(117,34)
local hardest=option("☠ EXTREME",140,Color3.fromRGB(255,60,80),function()C.extreme=true C.openChess()end)
hardest.Position,hardest.Size=UDim2.fromOffset(153,140),UDim2.fromOffset(117,34)
local level
level=btn("DIFFICULTY: " .. C.diff,panel)
level.Position,level.Size,level.ZIndex=UDim2.fromOffset(30,182),UDim2.fromOffset(240,30),24
level.TextColor3=Color3.fromRGB(255,225,60)
level.MouseButton1Click:Connect(function()
C.diff=({Easy="Normal",Normal="Hard",Hard="Easy"})[C.diff]
level.Text="DIFFICULTY: " .. C.diff
C.touch()
end)
option("☠ EXTREME TEST STAGE",224,Color3.fromRGB(0,255,235),function()
C.extreme,C.stageTest=true,true
C.openChess()
C.stageTest=nil
end)
option("CLOSE",266,PINK,function()C.say("Come back when you wanna play!","wink",4)end)
C.fx(panel)
end
function C.openFun()
if not(U.gui and C.on)then return end
build()
C.closeRPS()
C.closeGame()
C.closeFun()
C.touch()
C.closeSearch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
panel.Visible=true
C.say("Pick your game, choom!","excited",4)
local my=tok
task.spawn(function()
while RUN.on and tok==my do
local jolt=math.random()<0.2 and math.random(-6,6)or 1
ghosts[1].Position=UDim2.fromOffset(-jolt,14)
ghosts[2].Position=UDim2.fromOffset(jolt,15)
title.TextTransparency=math.random()<0.05 and 0.5 or 0
local sl=slices[math.random(#slices)]
sl.Size=UDim2.fromOffset(math.random(20,100),math.random(2,4))
sl.Position=UDim2.new(0,math.random(0,200),math.random(),0)
task.wait(0.12)
end
end)
end
end
do
local newState,inCheck,make,unmake,legal,analyse,VAL=(function()
local abs,floor=math.abs,math.floor
local VAL={100,320,330,500,900,0}
local LOSE={[61]=3,[64]=1,[57]=2,[5]=12,[8]=4,[1]=8}
local KNIGHT,KING,RAYS,PAWN={},{},{},{[1]={},[-1]={}}
do
local function at(r,c)if r>=0 and r<8 and c>=0 and c<8 then return r*8+c+1 end end
local function jumps(r,c,dirs)
local out={}
for _,d in ipairs(dirs)do out[#out+1]=at(r+d[1],c+d[2])end
return out
end
local KN={{-2,-1},{-2,1},{-1,-2},{-1,2},{1,-2},{1,2},{2,-1},{2,1}}
local ALL={{-1,-1},{-1,1},{1,-1},{1,1},{-1,0},{1,0},{0,-1},{0,1}}
for sq=1,64 do
local r,c=floor((sq-1)/8),(sq-1)%8
KNIGHT[sq],KING[sq],RAYS[sq]=jumps(r,c,KN),jumps(r,c,ALL),{}
PAWN[1][sq]=jumps(r,c,{{1,-1},{1,1}})
PAWN[-1][sq]=jumps(r,c,{{-1,-1},{-1,1}})
for k,d in ipairs(ALL)do
local ray,y,x={},r+d[1],c+d[2]
while at(y,x)do
ray[#ray+1]=at(y,x)
y,x=y+d[1],x+d[2]
end
RAYS[sq][k]=ray
end
end
end
local PST={}
for p=-6,6 do
if p~=0 then
local s,a,t=p>0 and 1 or-1,abs(p),{}
for i=1,64 do
local r,c=floor((i-1)/8),(i-1)%8
local centre=7-abs(r-3.5)-abs(c-3.5)
local bonus=0
if a==1 then bonus=(s==1 and 6-r or r-1)*6+centre*3
elseif a==2 or a==3 then bonus=centre*7
elseif a==6 then bonus=-centre*6 end
t[i]=s*(VAL[a]+bonus)
end
PST[p]=t
end
end
local CACHE={}
local function mv(from,to,kind)
local key=(kind*65+to)*65+from
local m=CACHE[key]
if not m then
m={from=from,to=to}
if kind==1 then m.dbl=true
elseif kind==2 then m.ep=true
elseif kind==3 then
m.castle=true
m.rf=to>from and from+3 or from-4
m.rt=to>from and from+1 or from-1
elseif kind>=4 then m.promo=kind-2 end
CACHE[key]=m
end
return m
end
local function newState()
local b={}
for i=1,64 do b[i]=0 end
for c,p in ipairs({4,2,3,5,6,3,2,4})do
b[c],b[8+c],b[48+c],b[56+c]=-p,-1,1,p
end
return{b=b,side=1,castle=15,ep=0,half=0,wk=61,bk=5,stack={},n=0}
end
local function copy(st)
return{b=table.clone(st.b),side=st.side,castle=st.castle,ep=st.ep,half=st.half,
wk=st.wk,bk=st.bk,stack={},n=0}
end
local function attacked(st,sq,by)
local b=st.b
for _,i in ipairs(PAWN[by][sq])do if b[i]==by then return true end end
local knight,king=2*by,6*by
for _,i in ipairs(KNIGHT[sq])do if b[i]==knight then return true end end
for _,i in ipairs(KING[sq])do if b[i]==king then return true end end
local rays,queen=RAYS[sq],5*by
for k=1,8 do
local slider=(k<=4 and 3 or 4)*by
for _,i in ipairs(rays[k])do
local p=b[i]
if p~=0 then
if p==queen or p==slider then return true end
break
end
end
end
return false
end
local function inCheck(st,side)
return attacked(st,side==1 and st.wk or st.bk,-side)
end
local function make(st,m)
local b,s,from,to=st.b,st.side,m.from,m.to
st.n+=1
local u=st.stack[st.n]
if not u then u={}st.stack[st.n]=u end
local p,cap=b[from],b[to]
u.p,u.cap,u.castle,u.ep,u.half=p,cap,st.castle,st.ep,st.half
st.half=(cap~=0 or p==s)and 0 or st.half+1
b[to],b[from]=m.promo and m.promo*s or p,0
if p==6 then st.wk=to elseif p==-6 then st.bk=to end
if m.ep then b[to+8*s]=0 end
if m.castle then b[m.rt],b[m.rf]=b[m.rf],0 end
st.ep=m.dbl and floor((from+to)/2)or 0
local lost=LOSE[from]
if lost then st.castle-=bit32.band(st.castle,lost)end
lost=LOSE[to]
if lost then st.castle-=bit32.band(st.castle,lost)end
st.side=-s
return u
end
local function unmake(st,m,u)
local b,s=st.b,-st.side
b[m.from],b[m.to]=u.p,u.cap
if u.p==6 then st.wk=m.from elseif u.p==-6 then st.bk=m.from end
if m.ep then b[m.to+8*s]=-s end
if m.castle then b[m.rf],b[m.rt]=b[m.rt],0 end
st.side,st.castle,st.ep,st.half=s,u.castle,u.ep,u.half
st.n-=1
end
local function addPawn(list,from,to,kind)
if to<=8 or to>=57 then
for piece=5,2,-1 do list[#list+1]=mv(from,to,piece+2)end
else
list[#list+1]=mv(from,to,kind)
end
end
local function pseudo(st,capturesOnly)
local b,s,list=st.b,st.side,{}
for from=1,64 do
local p=b[from]*s
if p==1 then
local one=from-8*s
if not capturesOnly and b[one]==0 then
addPawn(list,from,one,0)
local row=floor((from-1)/8)
if row==(s==1 and 6 or 1)and b[one-8*s]==0 then
list[#list+1]=mv(from,one-8*s,1)
end
end
for _,to in ipairs(PAWN[-s][from])do
if b[to]*s<0 then addPawn(list,from,to,0)
elseif to==st.ep then list[#list+1]=mv(from,to,2)end
end
elseif p==2 or p==6 then
for _,to in ipairs(p==2 and KNIGHT[from]or KING[from])do
local q=b[to]*s
if q<0 or(q==0 and not capturesOnly)then list[#list+1]=mv(from,to,0)end
end
if p==6 and not capturesOnly and from==(s==1 and 61 or 5)then
local k,q=s==1 and 1 or 4,s==1 and 2 or 8
local short=bit32.band(st.castle,k)~=0 and b[from+3]==4*s
and b[from+1]==0 and b[from+2]==0
local long=bit32.band(st.castle,q)~=0 and b[from-4]==4*s
and b[from-1]==0 and b[from-2]==0 and b[from-3]==0
if(short or long)and not attacked(st,from,-s)then
if short and not attacked(st,from+1,-s)then list[#list+1]=mv(from,from+2,3)end
if long and not attacked(st,from-1,-s)then list[#list+1]=mv(from,from-2,3)end
end
end
elseif p>0 then
local rays=RAYS[from]
for k=(p==4 and 5 or 1),(p==3 and 4 or 8)do
for _,to in ipairs(rays[k])do
local q=b[to]*s
if q>0 then break end
if q<0 or not capturesOnly then list[#list+1]=mv(from,to,0)end
if q<0 then break end
end
end
end
end
return list
end
local function legal(st)
local s,list=st.side,{}
for _,m in ipairs(pseudo(st))do
local u=make(st,m)
if not inCheck(st,s)then list[#list+1]=m end
unmake(st,m,u)
end
return list
end
local function evaluate(st)
local b,score=st.b,0
for i=1,64 do
local p=b[i]
if p~=0 then score+=PST[p][i]end
end
return score*st.side
end
local function order(b,list,killer)
local keys=table.create(#list,0)
for i=1,#list do
local m=list[i]
local victim=abs(b[m.to])
local key=victim>0 and(100+victim*10-abs(b[m.from]))or(m==killer and 50 or 0)
local j=i-1
while j>0 and keys[j]<key do
keys[j+1],list[j+1]=keys[j],list[j]
j-=1
end
keys[j+1],list[j+1]=key,m
end
end
local nodes,killers=0,{}
local function search(st,depth,alpha,beta,ply,pause)
nodes+=1
if pause and nodes%8==0 then pause()end
local quiet=depth<=0
if quiet then
local stand=evaluate(st)
if stand>=beta or ply>4 then return stand end
if stand>alpha then alpha=stand end
end
local b,s=st.b,st.side
local moves=pseudo(st,quiet)
order(b,moves,killers[ply])
local any=false
for _,m in ipairs(moves)do
local u=make(st,m)
if inCheck(st,s)then
unmake(st,m,u)
else
any=true
local v=-search(st,depth-1,-beta,-alpha,ply+1,pause)
unmake(st,m,u)
if v>=beta then
if b[m.to]==0 then killers[ply]=m end
return v
end
if v>alpha then alpha=v end
end
end
if not any and not quiet then
return inCheck(st,s)and(-100000+ply)or 0
end
return alpha
end
local function analyse(state,depth,pause,careful,deadline)
local st,out=copy(state),{}
table.clear(killers)
local function byScore(x,y)return x.v>y.v end
local function score(e,d,best)
local u=make(st,e.m)
local v=-search(st,d-1,-1000000,-math.max(best-320,-1000000),1,pause)
unmake(st,e.m,u)
return v
end
local best=-1000000
local root=legal(st)
order(st.b,root)
for _,m in ipairs(root)do
local e={m=m}
e.v=score(e,2,best)
best=math.max(best,e.v)
out[#out+1]=e
end
table.sort(out,byScore)
if careful and#out>0 then
local before,top=out[1].v,math.min(#out,12)
best=-1000000
local k=1
while k<=top do
if deadline and k>8 and os.clock()>=deadline then break end
out[k].v=score(out[k],3,best)
best=math.max(best,out[k].v)
if k==top and best<before-200 then top=#out end
k+=1
end
if k<=top then
for i=k,#out do out[i].v=math.min(out[i].v,best-1)end
else
local worst=1000000
for i=1,top do worst=math.min(worst,out[i].v)end
for i=top+1,#out do out[i].v=math.min(out[i].v,worst)end
end
table.sort(out,byScore)
return out
end
if depth>2 then
local top=math.min(#out,6)
best=-1000000
local done=0
for k=1,top do
if deadline and done>=3 and os.clock()>=deadline then break end
out[k].v=score(out[k],depth,best)
best=math.max(best,out[k].v)
done=k
end
local worst=1000000
for k=1,done do worst=math.min(worst,out[k].v)end
if done<top then worst-=1 end
for k=done+1,#out do out[k].v=math.min(out[k].v,worst)end
table.sort(out,byScore)
end
return out
end
return newState,inCheck,make,unmake,legal,analyse,VAL
end)()
local BOOK={
"e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6","e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 c2c3 g8f6",
"e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6","e2e4 c7c5 g1f3 b8c6 d2d4 c5d4 f3d4 g8f6",
"e2e4 e7e6 d2d4 d7d5 b1c3 g8f6","e2e4 c7c6 d2d4 d7d5 b1c3 d5e4",
"d2d4 d7d5 c2c4 e7e6 b1c3 g8f6 c1g5 f8e7","d2d4 d7d5 c2c4 c7c6 g1f3 g8f6",
"d2d4 g8f6 c2c4 g7g6 b1c3 f8g7 e2e4 d7d6","d2d4 g8f6 c2c4 e7e6 g1f3 b7b6",
"c2c4 e7e5 b1c3 g8f6","g1f3 d7d5 g2g3 g8f6",
}
local function coord(i)return string.sub("abcdefgh",(i-1)%8+1,(i-1)%8+1)..(8-math.floor((i-1)/8))end
local GOLD,GREY=Color3.fromRGB(255,205,60),Color3.fromRGB(200,195,215)
local MARK={
Brilliant={"!!",Color3.fromRGB(30,215,200)},Great={"!",Color3.fromRGB(92,139,217)},Best={"★",Color3.fromRGB(120,190,70)},
Excellent={"👍",Color3.fromRGB(120,190,70)},Good={"✔",Color3.fromRGB(130,165,110)},
Book={"📖",Color3.fromRGB(175,135,95)},Inaccuracy={"?!",GOLD},
Miss={"✖",Color3.fromRGB(255,120,110)},Mistake={"?",Color3.fromRGB(255,160,50)},
Blunder={"??",Color3.fromRGB(235,50,60)},
}
local function sacrificed(st,m)
local moved,won=math.abs(st.b[m.from]),math.abs(st.b[m.to])
if moved==1 or moved==6 or m.promo then return false end
local u=make(st,m)
local result=false
for _,reply in ipairs(legal(st))do
if reply.to==m.to then
local taker=math.abs(st.b[reply.from])
local net=VAL[won==0 and 6 or won]-VAL[moved]
local u2=make(st,reply)
for _,back in ipairs(legal(st))do
if back.to==m.to then net=net+VAL[taker==6 and 6 or taker]break end
end
unmake(st,reply,u2)
if net<=-150 then result=true break end
end
end
unmake(st,m,u)
return result
end
local function classify(st,list,m,history)
local line=table.concat(history," ")
line=(line=="" and "" or line .. " ").. coord(m.from).. coord(m.to)
for _,opening in ipairs(BOOK)do
if string.sub(opening .. " ",1,#line+1)==line .. " " then return "Book" end
end
local best,score=list[1].v,list[1].v
for _,e in ipairs(list)do
if e.m.from==m.from and e.m.to==m.to and e.m.promo==m.promo then score=e.v break end
end
local loss=best-score
if#history<12 and loss<=60 then
local piece=math.abs(st.b[m.from])
local row,file=math.floor((m.from-1)/8),(m.to-1)%8
local home=row==(st.side==1 and 7 or 0)
if m.castle or((piece==2 or piece==3)and home and file>0 and file<7)
or(piece==1 and#history<8 and file>=2 and file<=5 and st.b[m.to]==0)then
return "Book"
end
end
if loss<=25 and score>-60 and best<600 and sacrificed(st,m)then return "Brilliant" end
if loss<=5 and#list>1 then
local nextBest
for _,e in ipairs(list)do
if not(e.m.from==m.from and e.m.to==m.to)then nextBest=math.max(nextBest or e.v,e.v)end
end
local obvious=math.abs(st.b[m.to])>=math.abs(st.b[m.from])
if nextBest and score-nextBest>=150 and not obvious then return "Great" end
end
if loss<=5 or#list==1 then return "Best" end
if loss<=40 then return "Excellent" end
if loss<=90 then return "Good" end
if best>=250 and score>-100 then return "Miss" end
if loss<=160 then return "Inaccuracy" end
if loss<=300 then return "Mistake" end
return "Blunder"
end
local LIGHT,DARKSQ=Color3.fromRGB(140,115,165),Color3.fromRGB(65,45,90)
local panel,status,report,tally,badge
local cells,art,shown={},{},{}
local G={token=0}
local ART={
{"............","............",".....##.....","....####....","....#**#....",".....##.....","....####....",".....##.....",".....##.....","....####....","..########..",".##########."},
{"............",".....#.#....","....#####...","...##*####..","..#########.",".##########.",".####.#####.","......#####.",".....#####..","....######..","..########..",".##########."},
{".....**.....",".....##.....","....###.....","...###..#...","...##..##...","...#..###...","...######...","....####....",".....##.....","....####....","..########..",".##########."},
{"............",".##..##..##.",".##..##..##.",".##########.","..########..","...#*##*#...","...######...","...######...","...######...","..########..",".##########.",".##########."},
{"............",".*...**...*.",".#...##...#.",".##..##..##.",".##.####.##.",".##########.","..########..","..#*#**#*#..","...######...","...######...","..########..",".##########."},
{".....**.....","...******...",".....**.....","....####....",".##.####.##.","#####**#####","############",".##########.","..########..","...######...","..########..",".##########."},
}
local pieceImage=(function()
local images,crcTable={},{}
for n=0,255 do
local c=n
for _=1,8 do
c=bit32.band(c,1)==1 and bit32.bxor(0xEDB88320,bit32.rshift(c,1))or bit32.rshift(c,1)
end
crcTable[n]=c
end
local function chunk(kind,data)
local body,c=kind .. data,0xFFFFFFFF
for i=1,#body do
c=bit32.bxor(crcTable[bit32.band(bit32.bxor(c,string.byte(body,i)),255)],bit32.rshift(c,8))
end
return string.pack(">I4",#data).. body .. string.pack(">I4",bit32.bxor(c,0xFFFFFFFF))
end
local function makePNG(piece)
local N,px=38,{}
local white=piece>0
local body=white and{255,255,255}or{12,8,18}
local line=white and{20,10,30}or{235,40,115}
local accent=white and{235,40,115}or{70,255,130}
local function fill(x0,y0,side,col)
for y=y0,math.min(y0+side,N)-1 do
for x=x0,math.min(x0+side,N)-1 do px[y*N+x]=col end
end
end
for pass=1,2 do
for row,bits in ipairs(ART[math.abs(piece)])do
for col=1,12 do
local ch=string.sub(bits,col,col)
if ch~="." then
local x,y=(col-1)*3+1,(row-1)*3+1
if pass==1 then fill(x-1,y-1,5,line)
else fill(x,y,3,ch=="#" and body or accent)end
end
end
end
end
local raw={}
for y=0,N-1 do
raw[#raw+1]=string.char(0)
for x=0,N-1 do
local c=px[y*N+x]
raw[#raw+1]=c and string.char(c[1],c[2],c[3],255)or string.char(0,0,0,0)
end
end
raw=table.concat(raw)
local a,b=1,0
for i=1,#raw do
a=(a+string.byte(raw,i))%65521
b=(b+a)%65521
end
local zlib=string.char(120,1,1).. string.pack("<I2I2",#raw,65535-#raw).. raw
.. string.pack(">I4",b*65536+a)
return string.char(137,80,78,71,13,10,26,10)
.. chunk("IHDR",string.pack(">I4I4",N,N).. string.char(8,6,0,0,0))
.. chunk("IDAT",zlib).. chunk("IEND","")
end
return function(piece)
if images[piece]==nil then
local ok,asset=pcall(function()
local file="capri_piece_" .. piece .. ".png"
writefile(file,makePNG(piece))
return getcustomasset(file)
end)
images[piece]=ok and asset or false
end
return images[piece]
end
end)()
local function paint(parent,piece,size,x,y)
local asset=pieceImage(piece)
if asset then
local img=mk("ImageLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(x-1,y-1),
Size=UDim2.fromOffset(size+2,size+2),Image=asset,ZIndex=23,Active=false},parent)
pcall(function()img.ResampleMode=Enum.ResamplerMode.Pixelated end)
return img
end
local white=piece>0
local body=white and WHITE or Color3.fromRGB(12,8,18)
local line=white and Color3.fromRGB(20,10,30)or PINK
local jewel=white and PINK or GREEN
local holder=mk("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(x,y),
Size=UDim2.fromOffset(size,size),ZIndex=23,Active=false},parent)
local px=size/12
local function run(from,len,row,col,z,grow)
mk("Frame",{BorderSizePixel=0,BackgroundColor3=col,ZIndex=z,Active=false,
Position=UDim2.fromOffset((from-1)*px-grow,(row-1)*px-grow),
Size=UDim2.fromOffset(len*px+grow*2,px+grow*2)},holder)
end
for row,text in ipairs(ART[math.abs(piece)])do
for a,part in string.gmatch(text,"()([#*]+)")do run(a,#part,row,line,1,1.5)end
for a,part in string.gmatch(text,"()(#+)")do run(a,#part,row,body,2,0)end
for a,part in string.gmatch(text,"()(%*+)")do run(a,#part,row,jewel,3,0)end
end
return holder
end
local function draw()
local st=G.st
local targets={}
if G.sel then
for _,e in ipairs(G.list or{})do
if e.m.from==G.sel then targets[e.m.to]=true end
end
end
for i=1,64 do
local r,c=math.floor((i-1)/8),(i-1)%8
local col=(r+c)%2==0 and LIGHT or DARKSQ
if G.lastMove and(i==G.lastMove.from or i==G.lastMove.to)then col=col:Lerp(GOLD,0.45)end
if i==G.sel then col=PINK elseif targets[i]then col=col:Lerp(GREEN,0.6)end
if i==G.hintTo then col=GOLD end
local p=st.b[i]
cells[i].BackgroundColor3=col
cells[i].Text=(p==0 and targets[i])and "•" or ""
cells[i].TextColor3=WHITE
if shown[i]~=p then
if art[i]then art[i]:Destroy()art[i]=nil end
if p~=0 then art[i]=paint(cells[i],p,36,2,2)end
shown[i]=p
end
end
end
function G.kingSpot()
for i=1,64 do
if G.st.b[i]==6 then return cells[i],art[i],i end
end
end
function G.eatKing(i)
if art[i]then art[i]:Destroy()art[i]=nil end
shown[i]=false
end
G.redraw=draw
function G.pieceArt()
local list={}
for i=1,64 do if art[i]then list[#list+1]=art[i]end end
return list
end
local function mark(sq,kind)
local r,c=math.floor((sq-1)/8),(sq-1)%8
badge.Visible=true
badge.Position=UDim2.fromOffset(20+c*40+32,62+r*40+7)
badge.Text,badge.BackgroundColor3=MARK[kind][1],MARK[kind][2]
end
G.book={
{name="Ruy Lopez",line="The Ruy Lopez. A classic, choom!",
moves="e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6 e1g1 f8e7"},
{name="Italian Game",line="Italian Game. Elegant!",
moves="e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 c2c3 g8f6 d2d3 d7d6"},
{name="Scotch Game",line="Scotch! Straight into the centre.",
moves="e2e4 e7e5 g1f3 b8c6 d2d4 e5d4 f3d4 g8f6"},
{name="Petrov Defence",line="Petrov. I copy you, choom.",
moves="e2e4 e7e5 g1f3 g8f6 f3e5 d7d6 e5f3 f6e4"},
{name="Vienna Game",line="Vienna! Fancy.",
moves="e2e4 e7e5 b1c3 g8f6 f2f4 d7d5"},
{name="King's Gambit",line="King's Gambit? Brave!",
moves="e2e4 e7e5 f2f4 e5f4 g1f3 g7g5"},
{name="Sicilian Najdorf",line="Najdorf Sicilian. Sharp stuff!",
moves="e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6"},
{name="Alapin Sicilian",line="An Alapin, huh?",
moves="e2e4 c7c5 c2c3 d7d5 e4d5 d8d5 d2d4 g8f6"},
{name="French Defence",line="French Defence. Bonjour, choom!",
moves="e2e4 e7e6 d2d4 d7d5 b1c3 f8b4 e4e5 c7c5"},
{name="Scandinavian",line="Scandinavian! I strike first.",
moves="e2e4 d7d5 e4d5 d8d5 b1c3 d5a5 d2d4 g8f6"},
{name="Pirc Defence",line="Pirc time.",
moves="e2e4 d7d6 d2d4 g8f6 b1c3 g7g6 g1f3 f8g7"},
{name="Alekhine Defence",line="Come chase my knight!",
moves="e2e4 g8f6 e4e5 f6d5 d2d4 d7d6"},
{name="Queen's Gambit Declined",line="No gambit for me.",
moves="d2d4 d7d5 c2c4 e7e6 b1c3 g8f6 c1g5 f8e7"},
{name="Slav Defence",line="The Slav. Solid!",
moves="d2d4 d7d5 c2c4 c7c6 g1f3 g8f6 b1c3 d5c4"},
{name="Queen's Gambit Accepted",line="I'll take that pawn!",
moves="d2d4 d7d5 c2c4 d5c4 g1f3 g8f6 e2e3 e7e6"},
{name="London System",line="A London. I know this one.",
moves="d2d4 d7d5 c1f4 g8f6 e2e3 c7c5 c2c3 b8c6"},
{name="London vs Indian",line="A London setup!",
moves="d2d4 g8f6 c1f4 g7g6 g1f3 f8g7 e2e3 e8g8"},
{name="Nimzo-Indian",line="Nimzo-Indian. Pinned!",
moves="d2d4 g8f6 c2c4 e7e6 b1c3 f8b4 e2e3 e8g8"},
{name="Grunfeld Defence",line="Grunfeld! Strike the centre.",
moves="d2d4 g8f6 c2c4 g7g6 b1c3 d7d5 c4d5 f6d5"},
{name="Queen's Indian",line="Queen's Indian. Patient and sneaky.",
moves="d2d4 g8f6 c2c4 e7e6 g1f3 b7b6 g2g3 c8b7"},
{name="Benoni",line="Benoni! Messy and fun.",
moves="d2d4 g8f6 c2c4 c7c5 d4d5 e7e6 b1c3 e6d5"},
{name="Dutch Defence",line="Dutch Defence. Watch my f-pawn.",
moves="d2d4 f7f5 g2g3 g8f6 f1g2 e7e6"},
{name="English: Reversed Sicilian",line="English? I'll flip the Sicilian.",
moves="c2c4 e7e5 b1c3 g8f6 g1f3 b8c6"},
{name="English: Symmetrical",line="Mirror time.",
moves="c2c4 c7c5 b1c3 b8c6 g2g3 g7g6"},
{name="Reti Opening",line="Reti. Quiet, but I'm watching.",
moves="g1f3 d7d5 c2c4 e7e6 g2g3 g8f6"},
{name="King's Indian Attack",line="Fianchetto, huh?",
moves="g1f3 g8f6 g2g3 g7g6 f1g2 f8g7"},
{name="Bird's Opening",line="Bird's Opening! Rare one.",
moves="f2f4 d7d5 g1f3 g8f6 e2e3 g7g6"},
{name="Larsen's Opening",line="Larsen's b3. Sneaky!",
moves="b2b3 e7e5 c1b2 b8c6 e2e3 d7d5"},
{name="King's Fianchetto",line="g3, taking it slow?",
moves="g2g3 d7d5 f1g2 g8f6 g1f3 c7c6"},
{name="Sicilian Dragon",line="Sicilian Dragon time, choom!",
moves="e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 g7g6"},
{name="Caro-Kann",line="Caro-Kann. Try cracking this wall!",
moves="e2e4 c7c6 d2d4 d7d5 b1c3 d5e4 c3e4 c8f5"},
{name="King's Indian",line="King's Indian! Go ahead, take the center.",
moves="d2d4 g8f6 c2c4 g7g6 b1c3 f8g7 e2e4 d7d6"},
{name="Ruy Lopez: Berlin",line="The Berlin Wall. Stubborn!",
moves="e2e4 e7e5 g1f3 b8c6 f1b5 g8f6 e1g1 f6e4 d2d4 e4d6"},
{name="Ruy Lopez: Exchange",line="Trading on c6 already?",
moves="e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5c6 d7c6 e1g1 f7f6"},
{name="Italian: Two Knights",line="Two Knights! Fight me.",
moves="e2e4 e7e5 g1f3 b8c6 f1c4 g8f6 d2d3 f8c5 c2c3 d7d6"},
{name="Evans Gambit",line="Evans Gambit? Free pawn for me!",
moves="e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 b2b4 c5b4 c2c3 b4a5"},
{name="Four Knights",line="Four knights, full party.",
moves="e2e4 e7e5 g1f3 b8c6 b1c3 g8f6 f1b5 f8b4 e1g1 e8g8"},
{name="Ponziani Opening",line="Ponziani! Old school.",
moves="e2e4 e7e5 g1f3 b8c6 c2c3 g8f6 d2d4 f6e4"},
{name="Bishop's Opening",line="Bishop first? Cute.",
moves="e2e4 e7e5 f1c4 g8f6 d2d3 b8c6 g1f3 f8c5"},
{name="Center Game",line="Straight to the middle!",
moves="e2e4 e7e5 d2d4 e5d4 d1d4 b8c6 d4e3 g8f6"},
{name="Danish Gambit",line="Two pawns? Yes please.",
moves="e2e4 e7e5 d2d4 e5d4 c2c3 d4c3 f1c4 c3b2 c1b2 d7d5"},
{name="Sicilian: Sveshnikov",line="Sveshnikov. Spicy!",
moves="e2e4 c7c5 g1f3 b8c6 d2d4 c5d4 f3d4 g8f6 b1c3 e7e5 d4b5 d7d6"},
{name="Sicilian: Taimanov",line="Taimanov. Slippery me.",
moves="e2e4 c7c5 g1f3 e7e6 d2d4 c5d4 f3d4 b8c6 b1c3 d8c7"},
{name="Sicilian: Rossolimo",line="Rossolimo, huh?",
moves="e2e4 c7c5 g1f3 b8c6 f1b5 g7g6 e1g1 f8g7"},
{name="Closed Sicilian",line="Slow cooking, I see.",
moves="e2e4 c7c5 b1c3 b8c6 g2g3 g7g6 f1g2 f8g7 d2d3 d7d6"},
{name="Smith-Morra Gambit",line="Smith-Morra! I'll take it.",
moves="e2e4 c7c5 d2d4 c5d4 c2c3 d4c3 b1c3 b8c6 g1f3 d7d6"},
{name="French: Advance",line="You pushed. I poke back.",
moves="e2e4 e7e6 d2d4 d7d5 e4e5 c7c5 c2c3 b8c6 g1f3 d8b6"},
{name="French: Tarrasch",line="Tarrasch French. Careful one.",
moves="e2e4 e7e6 d2d4 d7d5 b1d2 g8f6 e4e5 f6d7 f1d3 c7c5"},
{name="French: Exchange",line="Symmetry. Boring... or is it?",
moves="e2e4 e7e6 d2d4 d7d5 e4d5 e6d5 g1f3 g8f6 f1d3 f8d6"},
{name="Caro-Kann: Advance",line="Caro-Kann, bishop out!",
moves="e2e4 c7c6 d2d4 d7d5 e4e5 c8f5 g1f3 e7e6 f1e2 c6c5"},
{name="Caro-Kann: Exchange",line="Fine, let's trade.",
moves="e2e4 c7c6 d2d4 d7d5 e4d5 c6d5 f1d3 b8c6 c2c3 g8f6"},
{name="Modern Defence",line="I'll hit your centre later.",
moves="e2e4 g7g6 d2d4 f8g7 b1c3 d7d6 g1f3 g8f6"},
{name="Nimzowitsch Defence",line="Knight first. Weird, right?",
moves="e2e4 b8c6 d2d4 d7d5 b1c3 d5e4 d4d5 c6e5"},
{name="Catalan Opening",line="Catalan. Long diagonal!",
moves="d2d4 g8f6 c2c4 e7e6 g2g3 d7d5 f1g2 f8e7 g1f3 e8g8"},
{name="Semi-Slav",line="Semi-Slav. Tangled and fun.",
moves="d2d4 d7d5 c2c4 c7c6 g1f3 g8f6 b1c3 e7e6 e2e3 b8d7"},
{name="Tarrasch Defence",line="c5! Open it up.",
moves="d2d4 d7d5 c2c4 e7e6 b1c3 c7c5 c4d5 e6d5 g1f3 b8c6"},
{name="Albin Countergambit",line="My gambit this time!",
moves="d2d4 d7d5 c2c4 e7e5 d4e5 d5d4 g1f3 b8c6"},
{name="Chigorin Defence",line="Chigorin. Knights rule.",
moves="d2d4 d7d5 c2c4 b8c6 b1c3 d5c4 g1f3 g8f6"},
{name="Colle System",line="Colle. Quiet and tidy.",
moves="d2d4 d7d5 g1f3 g8f6 e2e3 e7e6 f1d3 c7c5 c2c3 b8c6"},
{name="Trompowsky Attack",line="Early bishop? Rude.",
moves="d2d4 g8f6 c1g5 f6e4 g5f4 c7c5"},
{name="Torre Attack",line="Torre Attack, noted.",
moves="d2d4 g8f6 g1f3 e7e6 c1g5 c7c5 e2e3 f8e7"},
{name="Benko Gambit",line="Have a pawn, choom.",
moves="d2d4 g8f6 c2c4 c7c5 d4d5 b7b5 c4b5 a7a6"},
{name="Budapest Gambit",line="Budapest! Surprise!",
moves="d2d4 g8f6 c2c4 e7e5 d4e5 f6g4 g1f3 b8c6"},
{name="Old Indian",line="Old Indian. Vintage me.",
moves="d2d4 g8f6 c2c4 d7d6 b1c3 e7e5 g1f3 b8d7"},
{name="Bogo-Indian",line="Bogo-Indian. Check!",
moves="d2d4 g8f6 c2c4 e7e6 g1f3 f8b4 c1d2 d8e7"},
{name="English: Anglo-Indian",line="English again, huh?",
moves="c2c4 g8f6 b1c3 e7e6 g1f3 f8b4 d1c2 e8g8"},
{name="Reti: Gambit Accepted",line="I'll grab that c-pawn.",
moves="g1f3 d7d5 c2c4 d5c4 e2e3 g8f6 f1c4 e7e6"},
{name="Van't Kruijs",line="e3. Shy start?",
moves="e2e3 e7e5 d2d4 e5d4 e3d4 d7d5"},
{name="Queen's Knight Opening",line="Knight hops in.",
moves="b1c3 d7d5 e2e4 d5d4 c3e2 e7e5"},
}
for _,o in ipairs(G.book)do BOOK[#BOOK+1]=o.moves end
function G.findMate(real,pause)
local st={b=table.clone(real.b),side=real.side,castle=real.castle,ep=real.ep,half=real.half,wk=real.wk,bk=real.bk,stack={},n=0}
local stop=os.clock()+1
local function forced(n)
for _,m in ipairs(legal(st))do
pause()
if os.clock()>stop then return nil end
local u=make(st,m)
local win=false
if inCheck(st,st.side)then
local replies=legal(st)
win=#replies==0
if not win and n>1 then
win=true
for _,r in ipairs(replies)do
local u2=make(st,r)
local ok=forced(n-1)
unmake(st,r,u2)
if not ok then win=false break end
end
end
end
unmake(st,m,u)
if win then return m end
end
end
for n=1,3 do
local m=forced(n)
if m then return m end
end
end
function G.finisher(st,list)
local best,pick=-math.huge,nil
for _,e in ipairs(list)do
if list[1].v-e.v<=60 then
local m=e.m
local u=make(st,m)
local k=st.wk-1
local r,c=math.floor(k/8),k%8
local b=st.bk-1
local score=e.v+12*(math.abs(r-3.5)+math.abs(c-3.5))-5*(math.abs(r-math.floor(b/8))+math.abs(c-b%8))
if inCheck(st,st.side)then score+=15 end
if math.abs(st.b[m.to])==1 then score+=25 end
if#legal(st)==0 and not inCheck(st,st.side)then score-=100000 end
if G.seen[table.concat(st.b,",").. st.side .. st.castle]then score-=500 end
unmake(st,m,u)
if score>best then best,pick=score,m end
end
end
return pick
end
local function finishIfOver(list)
local st=G.st
local key=table.concat(st.b,",").. st.side .. st.castle
G.seen[key]=(G.seen[key]or 0)+1
local text
if#list==0 then
if inCheck(st,st.side)then
text=st.side==1 and "Checkmate! Capri wins." or "Checkmate! You win!"
local won,game=st.side~=1,G.token
task.spawn(function()
task.wait(0.6)
if G.token~=game then return end
if G.s2Finale then G.s2Finale(not won)end
if G.token~=game then return end
local YOU_CHANCE=0.5
if won and C.strings and Random.new():NextNumber()<YOU_CHANCE then
C.strings(true)
elseif C.checkmate then
C.checkmate(won and "You" or "Capri")
end
G.s2Return()
if G.token~=game then return end
C.say(won and "You got me! Amazing game." or "Checkmate, choom! GG.",won and "amazed" or "smug",6)
end)
else
text="Stalemate. It's a draw."
end
elseif st.half>=100 or G.seen[key]>=3 then
text="Draw (" ..(st.half>=100 and "50 moves" or "repetition").. ")."
end
if text then
status.Text,G.over=text,true
G.s2Keep()
G.panicStop()
if#list>0 or not inCheck(st,st.side)then task.spawn(G.s2Return)end
end
return text~=nil
end
G.names={"pawn","knight","bishop","rook","queen","king"}
G.openings={"Fight for the centre with your e or d pawn.","Bring your knights and bishops out early.",
"Castle soon to keep your king safe.","Don't bring the queen out too early.","Try not to move the same piece twice yet."}
function G.danger(st)
local best,worth=nil,50
for _,m in ipairs(legal(st))do
local victim,attacker=math.abs(st.b[m.to]),math.abs(st.b[m.from])
local u=make(st,m)
local replies=legal(st)
local mate=#replies==0 and inCheck(st,st.side)
local gain=victim>0 and VAL[victim]or 0
if gain>0 then
for _,back in ipairs(replies)do
if back.to==m.to then gain=gain-VAL[attacker]break end
end
end
unmake(st,m,u)
if mate then return m,true end
if gain>worth then best,worth=m,gain end
end
return best,false
end
function G.tip()
local st=G.st
local praise=G.praise or ""
G.praise=nil
local text,creepy
if inCheck(st,1)then
text="You're in check: move your king, block, or capture the attacker."
creepy="Check. Run, choom."
else
local side,ep=st.side,st.ep
st.side,st.ep=-1,0
local m,mate=G.danger(st)
st.side,st.ep=side,ep
if mate then
text="Careful, I'm threatening checkmate! Defend your king."
creepy="One move from the end. Can you see it?"
elseif m then
text="Heads up, your " .. G.names[math.abs(st.b[m.to])] .. " on " .. coord(m.to).. " is in danger."
creepy="Your " .. G.names[math.abs(st.b[m.to])] .. " on " .. coord(m.to).. ". I'm looking right at it."
elseif#G.history<10 then
local ideas={}
for _,o in ipairs(G.book)do
local moves=string.split(o.moves," ")
local match=moves[#G.history+1]~=nil
for i=1,#G.history do
if moves[i]~=G.history[i]then match=false break end
end
if match then ideas[#ideas+1]={o.name,moves[#G.history+1]}end
end
if#ideas>0 then
local idea=ideas[math.random(#ideas)]
text="Opening idea, "..idea[1]..": "..idea[2]:sub(1,2).." to "..idea[2]:sub(3,4).."."
else
text=G.openings[math.floor(#G.history/2)%#G.openings+1]
end
end
end
if#G.history==2 and G.opening then return end
if G.s2shown then if creepy then C.say(creepy,"stare",7)end
elseif text or praise~="" then C.say(praise ..(text or ""),"think",7)end
end
function G.closePrompt()
if G.prompt then G.prompt:Destroy()G.prompt=nil end
end
function G.ask(kind,list,snap)
local st,my=G.st,G.token
local threat,mate=G.danger(st)
local reason
if mate then
reason="it lets me checkmate you."
elseif threat then
reason="I can win your " .. G.names[math.abs(st.b[threat.to])] .. " on " .. coord(threat.to).. "."
else
reason="you had a much stronger move."
end
G.closePrompt()
status.Text="Coach: retry or continue?"
G.prompt=mk("Frame",{Position=UDim2.fromOffset(20,384),Size=UDim2.fromOffset(320,58),
BackgroundColor3=DARK,BorderSizePixel=0,Active=true,ZIndex=35},panel)
mk("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,30),TextSize=12,TextWrapped=true,
TextColor3=MARK[kind][2],Text=kind .. ": " .. reason,ZIndex=36},G.prompt)
local function choice(text,x,fn)
local b=btn(text,G.prompt)
b.Position,b.Size,b.ZIndex=UDim2.fromOffset(x,32),UDim2.fromOffset(156,24),36
b.MouseButton1Click:Connect(function()
if G.token~=my or not G.prompt then return end
G.closePrompt()
C.touch()
fn()
end)
end
choice("RETRY",0,function()
for i=1,64 do st.b[i]=snap.b[i]end
st.side,st.castle,st.ep,st.half=snap.side,snap.castle,snap.ep,snap.half
st.wk,st.bk,st.n=snap.wk,snap.bk,snap.n
while#G.history>snap.moves do table.remove(G.history)end
G.count,G.lastMove,G.list=snap.count,snap.last,list
report[1].Text,report[1].TextColor3=snap.r1,snap.c1
report[2].Text,report[2].TextColor3=snap.r2,snap.c2
tally.Text,badge.Visible=snap.tally,false
G.tries=(G.tries or 0)+1
local best=list[1].m
local piece=G.names[math.abs(st.b[best.from])]
G.sel=best.from
local hint="Take another look at your " .. piece .. " on " .. coord(best.from).. "."
if G.tries>1 then hint="Try your " .. piece .. " from " .. coord(best.from).. " to " .. coord(best.to).. "." end
status.Text="Your turn - try again"
draw()
C.say(hint,"wink",8)
end)
choice("CONTINUE",164,function()
G.tries=0
G.turn()
end)
G.mood("Hold on, choom: " .. reason .. " Want to retry?","worried",8,"Wrong. Rewind it... if you dare.")
end
function G.song()
local file="capri_chess_song_v3.ogg"
if not(writefile and isfile and getcustomasset)then return nil end
if not isfile(file)then
local data= [[
T2dnUwACAAAAAAAAAAAAAAAAAAAAAFjJCl0BHgF2b3JiaXMAAAAAAYA+AAD/////gD4AAP////+qAU9nZ1MAAAAAAAAAAAAAAAAAAAEAAACJmqbgDjD/////
//////////+aA3ZvcmJpcwYAAABmZm1wZWcBAAAAFgAAAGVuY29kZXI9TGF2YyBsaWJ2b3JiaXMBBXZvcmJpcyJCQ1YBAAgAAIAgChnGgNCQVQAAEAAAQohG
xlCnlASXgoUQR8RQh5DzUGrpIHhKYcmY9BRrEEII33vPvffeeyA0ZBUAAAQAQBgFDmLgMQlCCKEYxQlRnCkIQghhOQmWch46CUL3IIQQLufecu699x4IDVkF
AAACADAIIYQQQgghhBBCCimlFFKKKaaYYsoxxxxzzDHIIIMMOuikk04yqaSTjjLJqKPUWkotxRRTbLnFWGutNefca1DKGGOMMcYYY4wxxhhjjDHGCEJDVgEA
IAAAhEEGGWQQQgghhRRSiimmHHPMMceA0JBVAAAgAIAAAAAAR5EUyZEcyZEkSbIkS9Ikz/Isz/IsTxM1UVNFVXVV27V925d923d12bd92XZ1WZdlWXdtW5d1
V9d1Xdd1Xdd1Xdd1Xdd1Xdd1IDRkFQAgAQCgIzmOIzmOIzmSIymSAoSGrAIAZAAABADgKI7iOJIjOZZjSZakSZrlWZ7laZ4maqIHhIasAgAAAQAEAAAAAACg
KIriKI4jSZalaZrnqZ4oiqaqqqJpqqqqmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmkBoyCoAQAIAQMdxHMdRHMdxHMmRJAkIDVkFAMgAAAgA
wFAUR5Ecy7EkzdIsz/I00TM9V5RN3dRVGwgNWQUAAAIACAAAAAAAwPEcz/EcT/Ikz/Icz/EkT9I0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0
TdM0TdM0TdOA0JBVAAACAAAgiEKGMSA0ZBUAAAQAgBCikTHUKSXBpWAhxBEx1CHkPJRaOgieUlgyJj3FGoQQwvfec++99x4IDVkFAAABABBGgYMYeEyCEEIo
RnFCFGcKghBCWE6CpZyHToLQPQghhMu5t5x7770HQkNWAQCAAAAMQgghhBBCCCGEkEJKKYWUYooppphyzDHHHHMMMsgggw466aSTTCrppKNMMuootZZSSzHF
FFtuMdZaa8059xqUMsYYY4wxxhhjjDHGGGOMMYLQkFUAAAgAAGGQQQYZhBBCSCGFlGKKKcccc8wxIDRkFQAACAAgAAAAwFEkRXIkR3IkSZIsyZI0ybM8y7M8
y9NETdRUUVVd1XZt3/Zl3/ZdXfZtX7ZdXdZlWdZd29Zl3dV1Xdd1Xdd1Xdd1Xdd1Xdd1HQgNWQUASAAA6EiO40iO40iO5EiKpAChIasAABkAAAEAOIqjOI7k
SI7lWJIlaZJmeZZneZqniZroAaEhqwAAQAAAAQAAAAAAKIqiOIrjSJJlaZrmeaoniqKpqqpomqqqqqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZp
miYQGrIKAJAAANBxHMdxFMdxHEdyJEkCQkNWAQAyAAACADAUxVEkx3IsSbM0y7M8TfRMzxVlUzd11QZCQ1YBAIAAAAIAAAAAAHA8x3M8x5M8ybM8x3M8yZM0
TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0IDRkJQAABACAIMe0gyQJhKCC5BnEHMSkGYWgguQ6BiXF5CGnoGLkOcmYQeSC0kWm
IggNWREARAEAAMYgxhBzyDknpZMUOeekdFIaCKGljlJnqbRaYswoldpSrQ2EjlJILaNUYi2tdtRKrSW2AgAAAhwAAAIshEJDVgQAUQAAhDFIKaQUYow5yBxE
jDHoGGSGMQYhc05BxxyFVCoHHXVQUsMYc45BqKCDVDpHlYNQUkedAACAAAcAgAALodCQFQFAnACAQZI0zdI0z7M0z/M8UVRVTxRV1RI90/RMU1U901RVUzVl
V1RNWbY80TQ901RVzzRVVTRV2TVN1XU9VbVl01V1WXRV3XZt2bddWRZuT1VlW1RdWzdVV9ZVWbZ9V7ZtXxJFVRVV1XU9VXVd1XV123RdXfdUVXZN15Vl03Vt
2XVlW1dlWfg1VZVl03Vt2XRd2XZlV7dVWdZt0XV9XZVl4Tdl2fdlW9d9WbeVYXRd21dlWfdNWRZ+2ZaF3dV1X5hEUVU9VZVdUVVd13RdW1dd17Y11ZRd03Vt
2VRdWVZlWfddV9Z1TVVl2ZRl2zZdV5ZVWfZ1V5Z1W3RdXTdlWfhVV9Z1V7eNY7ZtXxhdV/dNWdZ9VZZ1X9Z1YZh129c1VdV9U3Z94XRlXdh93xhmXReOz3V9
X5Vt4Vhl2fh14ReWW9eF33NdX1dt2RhW2TaG3feNYfZ941h12xhmWze6uk4YfmE4bt84qrYtdHVbWF7dNurGT7iN36ipqq+brmv8piz7uqzbwnD7vnJ8ruv7
qiwbvyrbwm/runLsvk/5XNcXVlkWhtWWhWHWdWHZhWGp2royvLpvHK+tK8PtC43fV4aqbRvLq9vCMPu28NvCbxy7sTMGAAAMOAAABJhQBgoNWREAxAkAWCTJ
8yzLEkXLskRRNEVVFUVRVS1NM01N80xT0zzTNE1TdUXTVF1L00xT8zTT1DzNNE3VdFXTNGVTNE3XNVXTdkVVlWXVlWVZdV1dFk3TlUXVdGXTVF1ZdV1XVl1X
liVNM03N80xT8zzTNFXTlU1TdV3L81RT80TT9URRVVVTVV1TVWVX8zxT9URPNT1RVFXTNWXVVFVZNlXTlk1TlWXTVW3ZVWVXll3Ztk1VlWVTNV3ZdF3Xdl3X
dl3ZFXZJ00xT8zzT1DxPNU1TdV1TVV3Z8jzV9ERRVTVPNFVVVV3XNFVXtjzPVD1RVFVN1FTTdF1ZVlVTVkXVtGVVVXXZNFVZdmXZtl3VdWVTVV3ZVF1ZNlVT
dl1XtrmyKqueacqyqaq2bKqq7Mq2beuu6+q2qJqya5qqbKuqqruya+u+LMu2LKqq65quKsumqsq2LMu6Lsu2sKuua9um6sq6K8t0WbVd3/Ztuuq6tq/Krq+7
smzrru3qsm7bvu+ZpiybqinbpqrKsiy7tm3Lsi+Mpunapqvasqm6su26rq7LsmzbomnKsqm6rm2qpizLsmz7sizbturKuuzasu27rizbsm0Lu+wKs6+6sq27
sm0Lq6vatuzbPltXdVUAAMCAAwBAgAlloNCQlQBAFAAAYAxjjEFolHLOOQiNUs45ByFzDkIIqWTOQQihpMw5CKWklDkHoZSUQgilpNRaCKGUlForAACgwAEA
IMAGTYnFAQoNWQkApAIAGBxH00zTdWXZGBbLEkVVlWXbNobFskRRVWXZtoVjE0VVlWXb1nU0UVRVWbZt3VeOU1Vl2bZ9XTgyVVWWbVvXfSNVlm1b14WhkirL
tm3rvlFJtm1dN4bjqCTbtu77vnEs8YWhsCyV8JVfOCqBAADwBAcAoAIbVkc4KRoLLDRkJQCQAQAAGKSUUUopo5RSSinGlFKMCQAAGHAAAAgwoQwUGrIiAIgC
AACcc84555xzzjnnnHPOOeecc8455xhjjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYY4wxxgQA7EQ4AOxEWAiFhqwEAMIBAACEFIKSUimllBI556SUUkoppZTI
QQillFJKKaVE0kkppZRSSimlcVBKKaWUUkopoZRSSimllFJKCaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRS
SimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSgEAJg8OAFAJNs6wknRWOBpcaMhKACA3AABQijnGJJSQSkglhBBK5RiEzkkJKbVWQgqthAo6aJ2jkFJL
rZWUSkmZhBBCKKGEUlopJbVSMgihhFBKCCGlUkoJoWVQQgollJRSSS20VErJIIRQWgmpldRaCiWVlEEpqYSSUiqttZRKSq2D0lIprbXWSkohlZZSB6WkllIp
pbUWSmuttU5SKS2k1lJrrZVWSimdpZRKSa21llprKaVWQimttNJaKSW11lJrLZXUWkutpdZSa62l1kopJaWWWmuttZZaKim1lEIppZWSQmqppdZKKi2E0FJJ
pZVWWmsppZRKKCWVlFoqqbWWUmilhdJKSSWllkoqKaXUUiqhlBJSKqGV1FJrqaWWSiottdRSK6mUlkpKqRQAAHTgAAAQYESlhdhpxpVH4IhChgkoAAAQBAAY
iJCZQKAACgxkAMABQoIUAFBYYChd6IIQIkgXQRYPXDhx44kbTujQBgAYiJCZAKEYIiRkA8AERYV0ALC4wChd6IIQIkgXQRYPXDhx44kbTujQAgEAAAAAoAEA
HwAABwYQEdFchsYGR4fHB0iICAAAAAAAAAAAAAAAgE9nZ1MAAAA+AAAAAAAAAAAAAAIAAABDAxjFIE9QSUJGSk1MTUVHTVBMTEhOSEpKS0tOTU9STUpHTlRN
RqOei11xkg5nVIC2TUoqZ90c/zi6b6+l80vjfuW/c0nBGilbf9WKNU5ZU6U4Hwu+WPlTsjrsjUEoFwmrLHyO7zRat7CfmAQ4JhaaseE6D4avWKrDRBVACe4l
5bI5u/C////mveK/+bR1qp8qx//3OoOhriPt/fMj1umUxT/Np8FcmgkHrS1eIJ7uIX8wL3qd4jM1iIXP+ezPwMXPNyF1xrcdOAFADM+OHJC1yWVVMb/qu7/L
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
Gktv8wMAAAAAAAA=
]]
local letters="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local value={}
for i=1,64 do value[letters:byte(i)]=i-1 end
local out,acc,bits={},0,0
for i=1,#data do
local v=value[data:byte(i)]
if v then
acc,bits=acc*64+v,bits+6
if bits>=8 then
bits=bits-8
out[#out+1]=string.char(math.floor(acc/2^bits))
acc=acc%2^bits
end
end
end
writefile(file,table.concat(out))
end
return getcustomasset(file)
end
function G.actor(parent)
local ink={K=Color3.fromRGB(12,10,18),W=Color3.new(1,1,1)}
local body=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,ZIndex=5},parent)
local function sprite(par,map,x0,y0,cw,ch,z)
for r,row in ipairs(map)do
local c=1
while c<=#row do
local key,last=row:sub(c,c),c
while row:sub(last+1,last+1)==key do last=last+1 end
if ink[key]then
mk("Frame",{Position=UDim2.fromScale(x0+(c-1)*cw,y0+(r-1)*ch),
Size=UDim2.fromScale((last-c+1)*cw+0.001,ch+0.001),
BackgroundColor3=ink[key],BorderSizePixel=0,ZIndex=z},par)
end
c=last+1
end
end
end
local CELL=0.95/31
local function layer(map,z)
local f=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=z},body)
sprite(f,map,0.025,0,CELL,CELL,z)
return f
end
layer({
"........KKKKKKKKKKKKKKK........",
".....KKKKWWWWWWWWWWWWWKKKK.....",
"....KKWWWWWWWWWWWWWWWWWWWKK....",
"...KKWWWWWWWWWWWWWWWWWWWWWKK...",
"..KKWWWWWWWWWWWWWWWWWWWWWWWKK..",
".KKWWWWWWWWWWWWWWWWWWWWWWWWWKK.",
".KWWWWWWWWWWWWWWWWWWWWWWWWWWWK.",
"KKWWWWWWWWWWWWWWWWWWWWWWWWWWWKK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KWWWWWWWWWWWWWWWWWWWWWWWWWWWWWK",
"KKWWWWWWWWWWWWWWWWWWWWWWWWWWWKK",
".KWWWWWWWWWWWWWWWWWWWWWWWWWWWK.",
".KWWWWWWWWWWWWWWWWWWWWWWWWWWWK.",
".KKWWWWWWWWWWWWWWWWWWWWWWWWWKK.",
"..KKWWWWWWWWWWWWWWWWWWWWWWWKK..",
"...KKWWWWWWWWWWWWWWWWWWWWWKK...",
"....KKKWWWWWWWWWWWWWWWWWKKK....",
"......KKWWWWWWWWWWWWWWWKK......",
".......KKKWWWWWWWWWWWKKK.......",
".........KKKKWWWWWKKKK.........",
"............KKKKKKK............",
},3)
layer({
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
".......K...K..KKK..K...K.......",
"........K.K..K...K.K...K.......",
".........K...K...K.K...K.......",
".........K...K...K.K...K.......",
".........K....KKK...KKK........",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
},4)
local calm=layer({
"...............................",
"...............................",
".............KKKKK.............",
"...............................",
"..............KKK..............",
"...............................",
"...........KKK...KKK...........",
"........KKKKK.....KKKKK........",
".....KKKK.............KKKK.....",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...................KK..........",
"............KKKKKKKK...........",
"...........KK..................",
"..........KK...................",
"...............................",
"..............KKKK.............",
"...............................",
"...............................",
},4)
local grimace=layer({
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
".......KKKK....................",
".....KKKKKKKK..................",
"..........KKKK.................",
"..............K.K......KKK.....",
"..............K.K..KKKKKKK.....",
".................KKKKK.........",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"...............................",
"................KKKK...........",
".............KKKWWWWK..........",
"...........KKWWWKKKKKK.........",
"..........KKKKKKKK..KK.........",
".........KK....................",
"...............................",
"...............................",
"...............................",
"...............................",
},4)
local hands={}
for _,sx in ipairs({-1,1})do
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5+sx*0.52,0.95),
Size=UDim2.fromScale(0.28,0.28),BackgroundTransparency=1,ZIndex=6},body)
sprite(f,{
"...KKKKK...",
"..KWWWWWK..",
".KWWWWWWWK.",
"KWWWWWWWWWK",
"KWWWWWWWWWK",
"KWWWWWWWWWK",
"KWWWWWWWWWK",
"KWWWWWWWWWK",
".KWWWWWWWK.",
"..KWWWWWK..",
"...KKKKK...",
},0,0,1/11,1/11,6)
hands[#hands+1]={sx=sx,f=f,bx=0.5+sx*0.52,by=0.95}
end
local function face(worried)
calm.Visible,grimace.Visible=not worried,worried
end
face(false)
return body,hands,face
end
function G.capriEdit(gui,isPlayer)
local cam=workspace.CurrentCamera
local view=cam and cam.ViewportSize or Vector2.new(1280,720)
local long=math.max(view.X,view.Y)
local big=math.clamp(math.min(view.X,view.Y)*0.48,150,420)
local inset=GuiService:GetGuiInset()
local over=mk("ScreenGui",{Name="CapriScene",DisplayOrder=61,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local music
local ok,err=pcall(function()
local function box(par,color,z,x,y,w,h,round)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(x,y),
Size=UDim2.fromScale(w,h),BackgroundColor3=color,BorderSizePixel=0,ZIndex=z},par)
if round then mk("UICorner",{CornerRadius=UDim.new(1,0)},f)end
return f
end
local function checker(par,color,alpha)
local side,n=long*1.6,10
local turn=box(par,color,2,0.5,0.5,0,0)
turn.Size,turn.Rotation,turn.BackgroundTransparency=UDim2.fromOffset(side,side),45,1
for i=0,n*n-1 do
local c,r=i%n,math.floor(i/n)
if(c+r)%2==0 then
box(turn,color,2,(c+0.5)/n,(r+0.5)/n,1/n,1/n).BackgroundTransparency=alpha
end
end
end
local bgA=box(gui,Color3.fromRGB(30,170,205),1,0.5,0.5,1,1)
checker(bgA,WHITE,0.55)
local bgB=box(gui,Color3.new(0,0,0),1,0.5,0.5,1,1)
for i=1,6 do
local g=box(bgB,Color3.fromRGB(0,190,170),2,0.5,0.52,0,0,true)
g.Size,g.BackgroundTransparency=UDim2.fromOffset(big*(2.3-i*0.2),big*(2.3-i*0.2)),0.9
end
local bgC=box(gui,Color3.fromRGB(12,14,30),1,0.5,0.5,1,1)
checker(bgC,Color3.fromRGB(90,90,130),0.82)
for _=1,60 do
local st=box(bgC,WHITE,3,math.random(),math.random(),0,0,true)
local d=math.random(2,4)
st.Size=UDim2.fromOffset(d,d)
end
local earth=box(bgC,WHITE,4,0.15,0.3,0,0)
earth.BackgroundTransparency,earth.Size=1,UDim2.fromOffset(big*0.8,big*0.8)
do
local ink={R=Color3.fromRGB(0,255,235),O=Color3.fromRGB(30,110,220),D=Color3.fromRGB(18,62,150),L=Color3.fromRGB(70,255,130),G=Color3.fromRGB(30,170,100),I=Color3.fromRGB(225,250,255)}
local map={
"........RRRRRR........",
".....RRRIIIIIIRRR.....",
"....RRIIIIIIIIIIRR....",
"...RROLGOOOOLGOOORR...",
"..RROLLLLOLLGLLOOORR..",
".RROLLGLLLLLLGGLOOORR.",
".ROLLLGLLLGOLLLLGLLOR.",
".ROOLLGLGLLLLLLLLLLDR.",
"ROOOLGGGLLLLGLLGLGLDDR",
"ROOOOOLGLLGLLLLLLGDDDR",
"ROOOOOOLGGOOOOLLLGDDDR",
"ROOOOOOOLLLOOGLLLLDDDR",
"ROOOOOOOLGLOOLGGLLDDDR",
"ROOOOOOLLLGOOLLLLLDDDR",
".ROOOOOGGLLODDLGLGDDR.",
".ROOOOOOLLLDDDDDDDDDR.",
".RROOOOOGLLDDDDDDDDRR.",
"..RROOOOOLLDDDDDDDRR..",
"...RROOODDDDDDDDDRR...",
"....RRIIIIIIIIIIRR....",
".....RRRIIIIIIRRR.....",
"........RRRRRR........",
}
for r,row in ipairs(map)do
local c=1
while c<=#row do
local key,last=row:sub(c,c),c
while row:sub(last+1,last+1)==key do last=last+1 end
if ink[key]then
mk("Frame",{Position=UDim2.fromScale((c-1)/22,(r-1)/22),
Size=UDim2.fromScale((last-c+1)/22+0.001,1/22+0.001),
BackgroundColor3=ink[key],BorderSizePixel=0,ZIndex=5},earth)
end
c=last+1
end
end
for i=1,10 do
local y=(i*2-0.5)/22
local half=math.sqrt(math.max(0.25-(y-0.5)^2,0))
box(earth,Color3.fromRGB(12,14,30),6,0.5,y,half*1.9,0.008).BackgroundTransparency=0.45
end
end
local skip=false
local catch=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",ZIndex=20},over)
catch.MouseButton1Click:Connect(function()skip=true end)
local function piece(kind,size)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(size,size),
BackgroundTransparency=1,ZIndex=3,Visible=false},over)
paint(f,kind,size,0,0)
return f
end
local rook=piece(4,math.floor(big*0.34))
local rookScale=mk("UIScale",{Scale=1},rook)
local rookBack=piece(4,math.floor(big*0.34))
local backScale=mk("UIScale",{Scale=1},rookBack)
rookBack.Parent,rookBack.ZIndex,rook.ZIndex=gui,4,4
local function fader(f)
local parts={}
for _,o in ipairs(f:GetDescendants())do
if o:IsA("ImageLabel")then parts[#parts+1]={o,"ImageTransparency"}
elseif o:IsA("Frame")and o.BackgroundTransparency<1 then parts[#parts+1]={o,"BackgroundTransparency"}end
end
return function(alpha)
f.Visible=alpha>0.01
for _,p in ipairs(parts)do p[1][p[2]]=1-alpha end
end
end
local frontAlpha,backAlpha=fader(rook),fader(rookBack)
local white,black=piece(1,math.floor(big*0.3)),piece(-1,math.floor(big*0.3))
local flyer=piece(-2,math.floor(big*0.18))
local tint=box(over,Color3.fromRGB(150,20,190),4,0.5,0.5,1,1)
tint.BackgroundTransparency=1
local flash=box(over,WHITE,8,0.5,0.5,1,1)
local mosaic=box(over,WHITE,7,0.5,0.5,0,0)
local pastel={Color3.fromRGB(255,215,235),Color3.fromRGB(215,255,230),Color3.fromRGB(220,225,255),
Color3.fromRGB(255,250,215),Color3.fromRGB(245,245,250)}
for i=0,143 do
box(mosaic,pastel[math.random(#pastel)],7,(i%12+0.5)/12,(math.floor(i/12)+0.5)/12,1/12+0.001,1/12+0.001)
end
mosaic.BackgroundTransparency=1
local tiles,delays=mosaic:GetChildren(),{}
for i=1,#tiles do delays[i]=math.random()*0.12 end
local circle=box(over,WHITE,9,0.5,0.5,0,0,true)
local root,img,hands,setFace=U.root,U.img,D.hands,nil
if isPlayer then
img,hands,setFace=G.actor(gui)
root=img
end
C.mini,C.sleeping=false,false
root.AnchorPoint=Vector2.new(0.5,0.5)
root.Position=UDim2.fromScale(0.5,0.54)
img.Size=UDim2.fromOffset(big,big)
if not isPlayer then C.pose("unsure")end
task.wait()
local echo=img:Clone()
echo.AnchorPoint,echo.Active,echo.ZIndex=Vector2.new(0.5,0.5),false,3
local list=echo:GetDescendants()
for _,o in ipairs(list)do
if o:IsA("Frame")then o.BackgroundTransparency=math.max(o.BackgroundTransparency,0.72)
elseif o:IsA("TextLabel")then o.TextTransparency,o.TextStrokeTransparency=0.75,1
elseif o:IsA("ImageLabel")then o.ImageTransparency=0.72
elseif o:IsA("UIStroke")then o.Transparency=0.75 end
end
if not isPlayer then echo.ImageTransparency=0.72 end
echo.Parent=gui
root.Visible=true
local glows=bgB:GetChildren()
local GOLD,PINK,MINT=Color3.fromRGB(255,215,80),Color3.fromRGB(255,70,160),Color3.fromRGB(120,255,225)
local COLORS={WHITE,GOLD,MINT,PINK}
local function sized(par,color,z,x,y,w,ht,round)
local o=box(par,color,z,x,y,0,0,round)
o.Size=UDim2.fromOffset(w,ht)
return o
end
local rays={}
for i=1,8 do
rays[i]=sized(bgA,WHITE,2,0.5,0.52,long*1.8,big*0.09)
rays[i].BackgroundTransparency=0.8
end
local marks,sparks={},{}
for i=1,8 do
local m=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(big*0.22,big*0.22),
BackgroundTransparency=1,Text="!!",Font=Enum.Font.Arcade,TextScaled=true,
TextColor3=COLORS[i%#COLORS+1],TextStrokeTransparency=0,ZIndex=2},bgA)
marks[i]={f=m,x=(i-0.5)/8,y=math.random(),v=0.07+math.random()*0.08}
end
for i=1,12 do
local o=sized(bgA,COLORS[i%#COLORS+1],2,math.random(),math.random(),8,8)
o.Rotation=45
sparks[i]=o
end
local bursts={}
for i=1,3 do
local o=sized(bgB,WHITE,2,0.5,0.52,0,0)
o.BackgroundTransparency,o.Rotation=1,45
bursts[i]={f=o,line=mk("UIStroke",{Color=COLORS[i+1],Thickness=5},o)}
end
local twinkles,comets={},{}
for i=1,10 do
local o=sized(bgC,COLORS[i%#COLORS+1],3,math.random(),math.random(),7,7)
o.Rotation=45
twinkles[i]=o
end
for i=1,3 do
local o=sized(bgC,COLORS[i],3,0,0,big*0.5,3)
o.Rotation=25
mk("UIGradient",{Transparency=NumberSequence.new(1,0)},o)
comets[i]=o
end
local function decorate(time,mix,nod)
if bgA.Visible and mix<1 then
for i,r in ipairs(rays)do r.Rotation=i*22.5+time*14 end
for i,m in ipairs(marks)do
m.f.Position=UDim2.fromScale(m.x,1.1-((m.y+time*m.v)%1)*1.2)
m.f.Rotation=math.sin(time*2+i)*18
end
for i,o in ipairs(sparks)do
local d=4+12*math.abs(math.sin(time*3+i))+4*nod
o.Size=UDim2.fromOffset(d,d)
end
end
if mix>0 then
for i,b in ipairs(bursts)do
local q=(time*0.9+i/3)%1
local d=big*(0.6+2.2*q)
b.f.Size=UDim2.fromOffset(d,d)
b.line.Transparency=1-(1-q)*mix
end
end
if bgC.Visible then
for i,o in ipairs(twinkles)do
o.BackgroundTransparency=0.5+0.5*math.sin(time*4+i*1.7)
end
for i,o in ipairs(comets)do
local q=(time*0.55+i*0.37)%1
o.Position=UDim2.fromScale(-0.2+q*1.4,i*0.17-0.1+q*0.45)
end
end
end
bgB.ZIndex=2
local ghost={}
local function note(o)
local function keep(prop)
if o[prop]<1 then ghost[#ghost+1]={o,prop,o[prop]}end
end
if o:IsA("UIStroke")then keep("Transparency")return end
if not o:IsA("GuiObject")then return end
keep("BackgroundTransparency")
if o:IsA("ImageLabel")or o:IsA("ImageButton")then keep("ImageTransparency")end
if o:IsA("TextLabel")or o:IsA("TextButton")or o:IsA("TextBox")then
keep("TextTransparency")keep("TextStrokeTransparency")
end
end
note(echo)
for _,o in ipairs(echo:GetDescendants())do note(o)end
local lastMix
local function smooth(x)
x=math.clamp(x,0,1)
return x*x*(3-2*x)
end
local function blackout(mix)
if mix==lastMix then return end
lastMix=mix
bgB.Visible=mix>0
bgB.BackgroundTransparency=1-mix
for _,g in ipairs(glows)do
if g:IsA("GuiObject")then g.BackgroundTransparency=1-0.1*mix end
end
for _,e in ipairs(ghost)do e[1][e[2]]=e[3]+(1-e[3])*mix end
end
local shot
local function setShot(name)
if shot==name then return end
shot=name
bgA.Visible,bgC.Visible=name~="C",name=="C"
echo.Visible=name~="C"
white.Visible,black.Visible,flyer.Visible=name=="C",name=="C",name=="C"
if isPlayer then setFace(name=="C")else C.pose(name=="C" and "worried" or "unsure")end
end
pcall(function()
local id=G.song()
if id then
music=mk("Sound",{SoundId=id,Volume=0.41},game:GetService("SoundService"))
music:Play()
end
end)
local t0=os.clock()
while RUN.on and not skip do
local t=os.clock()-t0
if t>=14.7 then break end
C.touch()
local second=t>=7.25
local u=second and t-7.25 or t
setShot(u<1.75 and "A" or u<2.75 and "B" or u<3.75 and "A" or "C")
tint.BackgroundTransparency=second and 0.72 or 1
blackout(smooth((u-1.55)/0.35)*(1-smooth((u-2.6)/0.45)))
local zoom=shot=="C" and 1+0.06*math.min((u-3.75)/3,1)or 1+0.07*math.min(u/3.5,1)
local beat=0.453
local song=(music and music.IsPlaying and music.TimePosition>0)and music.TimePosition or t
local function bop(at)
local p=((at-0.07)%beat)/beat
local x=p<0.22 and p/0.22 or 1-(p-0.22)/0.78
return x*x*(3-2*x)
end
local nod=bop(song)
local sway=math.sin((song-0.07)/(beat*4)*math.pi*2)
local punch=smooth((u-1.9)/0.45)*(1-smooth((u-2.55)/0.65))
local cam=1+0.28*punch
local plain=big*zoom
zoom=zoom*cam
local keep=isPlayer and 0 or(big*zoom-plain)/2
img.Size=UDim2.fromOffset(big*zoom,big*zoom*(1-0.035*nod))
img.Rotation=sway*3+nod*2
local slide=shot=="C" and 0.5 or 0.55-0.05*smooth((u-1.55)/0.35)*(1-smooth((u-2.55)/0.65))
root.Position=UDim2.new(slide+sway*0.006,keep,0.54,(nod-0.5)*big*0.075+punch*big*0.06)
for _,h in ipairs(hands)do
local bx,by=0.52,0.84
if shot=="C" then bx,by=0.36,1.02 end
if isPlayer and shot~="C" then by=0.95 end
local turn=math.sin((song-0.07)/(beat*2)*math.pi*2)*h.sx
h.bx=0.5+h.sx*bx
h.by=by-(nod-0.5)*0.075+bop(song-0.06)*0.05+turn*0.04
h.f.Position=UDim2.fromScale(h.bx,h.by)
h.f.Rotation=h.sx*10+turn*8
end
echo.Size=UDim2.fromOffset(big*zoom*1.15,big*zoom*1.15)
echo.Position=UDim2.new(0.4+sway*0.015,0,0.46,bop(song-0.1)*big*0.04)
local head=img.AbsolutePosition+inset+img.AbsoluteSize/2
local env=shot=="B" and math.clamp(math.min((u-1.84)/0.15,(2.75-u)/0.15),0,1)or 0
local a=(u-1.98)/0.453*math.pi*2
local depth=math.sin(a)
local at=UDim2.fromOffset(head.X-math.cos(a)*big*0.72*(1+0.14*punch),head.Y-big*0.08*cam+depth*big*0.14*cam)
local front=math.clamp((depth+0.3)/0.6,0,1)
front=front*front*(3-2*front)
rook.Position,rookBack.Position=at,at
rookScale.Scale=(1+0.25*depth)*cam
backScale.Scale=rookScale.Scale
rook.Rotation=-math.cos(a)*12
rookBack.Rotation=rook.Rotation
frontAlpha(env*front)
backAlpha(env)
if shot=="C" then
local k=math.clamp((u-3.75)/3.25,0,1)
earth.Position=UDim2.fromScale(0.12+0.76*k,0.3)
for i,f in ipairs({white,black})do
local h=hands[i].f
local at=h.AbsolutePosition+inset+h.AbsoluteSize/2
f.Position=UDim2.fromOffset(at.X,at.Y-0.13*big)
f.Rotation=math.sin(t*4+i)*8
end
flyer.Position=UDim2.fromScale(1.05-1.1*((k*1.4)%1),0.6)
flyer.Rotation=t*240
end
local alpha=1
if t<0.3 then alpha=t/0.3
elseif u>=3.45 and u<3.75 then alpha=1-(u-3.45)/0.3
elseif u>=3.75 and u<4.15 then alpha=(u-3.75)/0.4 end
flash.BackgroundTransparency=math.clamp(alpha,0,1)
local grow=t<8.05 and smooth((t-6.75)/0.5)or 0
mosaic.Visible=grow>0
mosaic.Size=UDim2.fromOffset(long*1.4*grow,long*1.4*grow)
mosaic.Rotation=(1-grow)*70
if mosaic.Visible then
for i,f in ipairs(tiles)do
f.BackgroundTransparency=smooth((t-7.3-delays[i])/0.6)
end
end
decorate(t,lastMix or 0,nod)
local c=math.clamp((t-14.15)/0.45,0,1)
circle.Size=UDim2.fromOffset(long*1.8*c,long*1.8*c)
RunService.RenderStepped:Wait()
end
bgA:Destroy()bgB:Destroy()bgC:Destroy()echo:Destroy()
root.Visible=false
rook:Destroy()rookBack:Destroy()white:Destroy()black:Destroy()flyer:Destroy()
tint.BackgroundTransparency,mosaic.Visible=1,false
circle.Size=UDim2.fromScale(0,0)
flash.BackgroundTransparency=skip and 1 or 0
game:GetService("TweenService"):Create(flash,TweenInfo.new(0.45),{BackgroundTransparency=1}):Play()
task.wait(0.5)
end)
if not ok then warn("[Capri] edit: " .. tostring(err))end
D.armsUp(false)
if music then music:Destroy()end
over:Destroy()
end
function G.brilliant(who,square)
if C.locked or C.inScene or not(U.gui and C.on)then return end
local TEAL=Color3.fromRGB(30,215,200)
local mine=who=="You"
local tween=game:GetService("TweenService")
local function move(o,secs,props,style)
tween:Create(o,TweenInfo.new(secs,style or Enum.EasingStyle.Sine),props):Play()
end
local anchor,pos,size=U.root.AnchorPoint,U.root.Position,U.img.Size
local wasMini,canDrag,boardOpen=C.mini,C.canDrag,panel~=nil and panel.Visible
C.locked,C.inScene,C.canDrag=true,true,false
C.dtok=(C.dtok or 0)+1
C.tok=(C.tok or 0)+1
U.bubble.Visible=false
local rf
pcall(function()
local g=espContainer.Parent:FindFirstChild("Rayfield")
if g and g.Enabled then rf=g g.Enabled=false end
end)
local gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=59,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local ok,err=pcall(function()
local skip=false
local function pause(secs)
local t0=os.clock()
while RUN.on and not skip and os.clock()-t0<secs do
C.touch()
task.wait()
end
end
local dim=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundColor3=DARK,
BackgroundTransparency=1,Text="",AutoButtonColor=false,BorderSizePixel=0},gui)
dim.MouseButton1Click:Connect(function()skip=true end)
local function bar(y)
return mk("Frame",{AnchorPoint=Vector2.new(0,y),Position=UDim2.fromScale(0,y),
Size=UDim2.fromScale(1,0),BackgroundColor3=Color3.new(0,0,0),
BorderSizePixel=0,ZIndex=5},gui)
end
local top,bottom=bar(0),bar(1)
local function label(y,h,color,text)
return mk("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),
Position=UDim2.fromScale(0.5,y),Size=UDim2.fromScale(0.9,h),Font=Enum.Font.Arcade,
TextScaled=true,TextColor3=color,TextStrokeColor3=Color3.new(0,0,0),
TextStrokeTransparency=0,TextTransparency=1,Text=text,ZIndex=6},gui)
end
if not mine then
local pictures={}
C.mini=false
for _,name in ipairs({"worried","unsure"})do
C.pose(name)
if U.img.Image~="" then pictures[#pictures+1]=U.img.Image end
end
if#pictures>0 then
task.spawn(function()
pcall(function()game:GetService("ContentProvider"):PreloadAsync(pictures)end)
end)
end
end
move(dim,0.5,{BackgroundTransparency=0.12})
move(top,0.5,{Size=UDim2.fromScale(1,0.11)})
move(bottom,0.5,{Size=UDim2.fromScale(1,0.11)})
local mark=label(0.5,0.3,TEAL,"!!")
move(mark,0.25,{TextTransparency=0})
pause(0.35)
if panel then panel.Visible=false end
U.root.Visible=false
move(mark,0.45,{Position=UDim2.fromScale(0.5,0.055),Size=UDim2.fromScale(0.3,0.08)},
Enum.EasingStyle.Back)
local title=label(0.945,0.055,WHITE,
(mine and "YOUR" or "CAPRI'S").. " BRILLIANT MOVE on " .. square .. "!!")
move(title,0.4,{TextTransparency=0})
mark.Visible,title.Visible,top.Visible,bottom.Visible=false,false,false,false
G.capriEdit(gui,mine)
move(mark,0.3,{TextTransparency=1,TextStrokeTransparency=1})
move(title,0.3,{TextTransparency=1,TextStrokeTransparency=1})
move(top,0.4,{Size=UDim2.fromScale(1,0)})
move(bottom,0.4,{Size=UDim2.fromScale(1,0)})
task.wait(0.4)
move(dim,0.4,{BackgroundTransparency=1})
end)
if not ok then warn("[Capri] brilliant scene: " .. tostring(err))end
U.root.AnchorPoint,U.root.Position,U.root.Visible=anchor,pos,true
U.img.Size,U.img.Rotation=size,0
C.mini,C.canDrag,C.locked,C.inScene=wasMini,canDrag,false,false
if panel then panel.Visible=boardOpen end
if rf and rf.Parent then rf.Enabled=true end
C.pose(wasMini and "chibi" or "happy")
task.wait(0.4)
gui:Destroy()
end
C.brilliant=G.brilliant
function G.mateSong()
local file="capri_checkmate_8bit_v3.ogg"
if not(writefile and isfile and getcustomasset)then return nil end
if not isfile(file)then
local data= [[
T2dnUwACAAAAAAAAAAAAAAAAAAAAAFjJCl0BHgF2b3JiaXMAAAAAAYA+AAD/////gD4AAP////+qAU9nZ1MAAAAAAAAAAAAAAAAAAAEAAACJmqbgDjD/////
//////////+aA3ZvcmJpcwYAAABmZm1wZWcBAAAAFgAAAGVuY29kZXI9TGF2YyBsaWJ2b3JiaXMBBXZvcmJpcyJCQ1YBAAgAAIAgChnGgNCQVQAAEAAAQohG
xlCnlASXgoUQR8RQh5DzUGrpIHhKYcmY9BRrEEII33vPvffeeyA0ZBUAAAQAQBgFDmLgMQlCCKEYxQlRnCkIQghhOQmWch46CUL3IIQQLufecu699x4IDVkF
AAACADAIIYQQQgghhBBCCimlFFKKKaaYYsoxxxxzzDHIIIMMOuikk04yqaSTjjLJqKPUWkotxRRTbLnFWGutNefca1DKGGOMMcYYY4wxxhhjjDHGCEJDVgEA
IAAAhEEGGWQQQgghhRRSiimmHHPMMceA0JBVAAAgAIAAAAAAR5EUyZEcyZEkSbIkS9Ikz/Isz/IsTxM1UVNFVXVV27V925d923d12bd92XZ1WZdlWXdtW5d1
V9d1Xdd1Xdd1Xdd1Xdd1Xdd1IDRkFQAgAQCgIzmOIzmOIzmSIymSAoSGrAIAZAAABADgKI7iOJIjOZZjSZakSZrlWZ7laZ4maqIHhIasAgAAAQAEAAAAAACg
KIriKI4jSZalaZrnqZ4oiqaqqqJpqqqqmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmkBoyCoAQAIAQMdxHMdRHMdxHMmRJAkIDVkFAMgAAAgA
wFAUR5Ecy7EkzdIsz/I00TM9V5RN3dRVGwgNWQUAAAIACAAAAAAAwPEcz/EcT/Ikz/Icz/EkT9I0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0
TdM0TdM0TdOA0JBVAAACAAAgiEKGMSA0ZBUAAAQAgBCikTHUKSXBpWAhxBEx1CHkPJRaOgieUlgyJj3FGoQQwvfec++99x4IDVkFAAABABBGgYMYeEyCEEIo
RnFCFGcKghBCWE6CpZyHToLQPQghhMu5t5x7770HQkNWAQCAAAAMQgghhBBCCCGEkEJKKYWUYooppphyzDHHHHMMMsgggw466aSTTCrppKNMMuootZZSSzHF
FFtuMdZaa8059xqUMsYYY4wxxhhjjDHGGGOMMYLQkFUAAAgAAGGQQQYZhBBCSCGFlGKKKcccc8wxIDRkFQAACAAgAAAAwFEkRXIkR3IkSZIsyZI0ybM8y7M8
y9NETdRUUVVd1XZt3/Zl3/ZdXfZtX7ZdXdZlWdZd29Zl3dV1Xdd1Xdd1Xdd1Xdd1Xdd1HQgNWQUASAAA6EiO40iO40iO5EiKpAChIasAABkAAAEAOIqjOI7k
SI7lWJIlaZJmeZZneZqniZroAaEhqwAAQAAAAQAAAAAAKIqiOIrjSJJlaZrmeaoniqKpqqpomqqqqqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZp
miYQGrIKAJAAANBxHMdxFMdxHEdyJEkCQkNWAQAyAAACADAUxVEkx3IsSbM0y7M8TfRMzxVlUzd11QZCQ1YBAIAAAAIAAAAAAHA8x3M8x5M8ybM8x3M8yZM0
TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0IDRkJQAABACAIMe0gyQJhKCC5BnEHMSkGYWgguQ6BiXF5CGnoGLkOcmYQeSC0kWm
IggNWREARAEAAMYgxhBzyDknpZMUOeekdFIaCKGljlJnqbRaYswoldpSrQ2EjlJILaNUYi2tdtRKrSW2AgAAAhwAAAIshEJDVgQAUQAAhDFIKaQUYow5yBxE
jDHoGGSGMQYhc05BxxyFVCoHHXVQUsMYc45BqKCDVDpHlYNQUkedAACAAAcAgAALodCQFQFAnACAQZI0zdI0z7M0z/M8UVRVTxRV1RI90/RMU1U901RVUzVl
V1RNWbY80TQ901RVzzRVVTRV2TVN1XU9VbVl01V1WXRV3XZt2bddWRZuT1VlW1RdWzdVV9ZVWbZ9V7ZtXxJFVRVV1XU9VXVd1XV123RdXfdUVXZN15Vl03Vt
2XVlW1dlWfg1VZVl03Vt2XRd2XZlV7dVWdZt0XV9XZVl4Tdl2fdlW9d9WbeVYXRd21dlWfdNWRZ+2ZaF3dV1X5hEUVU9VZVdUVVd13RdW1dd17Y11ZRd03Vt
2VRdWVZlWfddV9Z1TVVl2ZRl2zZdV5ZVWfZ1V5Z1W3RdXTdlWfhVV9Z1V7eNY7ZtXxhdV/dNWdZ9VZZ1X9Z1YZh129c1VdV9U3Z94XRlXdh93xhmXReOz3V9
X5Vt4Vhl2fh14ReWW9eF33NdX1dt2RhW2TaG3feNYfZ941h12xhmWze6uk4YfmE4bt84qrYtdHVbWF7dNurGT7iN36ipqq+brmv8piz7uqzbwnD7vnJ8ruv7
qiwbvyrbwm/runLsvk/5XNcXVlkWhtWWhWHWdWHZhWGp2royvLpvHK+tK8PtC43fV4aqbRvLq9vCMPu28NvCbxy7sTMGAAAMOAAABJhQBgoNWREAxAkAWCTJ
8yzLEkXLskRRNEVVFUVRVS1NM01N80xT0zzTNE1TdUXTVF1L00xT8zTT1DzNNE3VdFXTNGVTNE3XNVXTdkVVlWXVlWVZdV1dFk3TlUXVdGXTVF1ZdV1XVl1X
liVNM03N80xT8zzTNFXTlU1TdV3L81RT80TT9URRVVVTVV1TVWVX8zxT9URPNT1RVFXTNWXVVFVZNlXTlk1TlWXTVW3ZVWVXll3Ztk1VlWVTNV3ZdF3Xdl3X
dl3ZFXZJ00xT8zzT1DxPNU1TdV1TVV3Z8jzV9ERRVTVPNFVVVV3XNFVXtjzPVD1RVFVN1FTTdF1ZVlVTVkXVtGVVVXXZNFVZdmXZtl3VdWVTVV3ZVF1ZNlVT
dl1XtrmyKqueacqyqaq2bKqq7Mq2beuu6+q2qJqya5qqbKuqqruya+u+LMu2LKqq65quKsumqsq2LMu6Lsu2sKuua9um6sq6K8t0WbVd3/Ztuuq6tq/Krq+7
smzrru3qsm7bvu+ZpiybqinbpqrKsiy7tm3Lsi+Mpunapqvasqm6su26rq7LsmzbomnKsqm6rm2qpizLsmz7sizbturKuuzasu27rizbsm0Lu+wKs6+6sq27
sm0Lq6vatuzbPltXdVUAAMCAAwBAgAlloNCQlQBAFAAAYAxjjEFolHLOOQiNUs45ByFzDkIIqWTOQQihpMw5CKWklDkHoZSUQgilpNRaCKGUlForAACgwAEA
IMAGTYnFAQoNWQkApAIAGBxH00zTdWXZGBbLEkVVlWXbNobFskRRVWXZtoVjE0VVlWXb1nU0UVRVWbZt3VeOU1Vl2bZ9XTgyVVWWbVvXfSNVlm1b14WhkirL
tm3rvlFJtm1dN4bjqCTbtu77vnEs8YWhsCyV8JVfOCqBAADwBAcAoAIbVkc4KRoLLDRkJQCQAQAAGKSUUUopo5RSSinGlFKMCQAAGHAAAAgwoQwUGrIiAIgC
AACcc84555xzzjnnnHPOOeecc8455xhjjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYY4wxxgQA7EQ4AOxEWAiFhqwEAMIBAACEFIKSUimllBI556SUUkoppZTI
QQillFJKKaVE0kkppZRSSimlcVBKKaWUUkopoZRSSimllFJKCaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRS
SimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSgEAJg8OAFAJNs6wknRWOBpcaMhKACA3AABQijnGJJSQSkglhBBK5RiEzkkJKbVWQgqthAo6aJ2jkFJL
rZWUSkmZhBBCKKGEUlopJbVSMgihhFBKCCGlUkoJoWVQQgollJRSSS20VErJIIRQWgmpldRaCiWVlEEpqYSSUiqttZRKSq2D0lIprbXWSkohlZZSB6WkllIp
pbUWSmuttU5SKS2k1lJrrZVWSimdpZRKSa21llprKaVWQimttNJaKSW11lJrLZXUWkutpdZSa62l1kopJaWWWmuttZZaKim1lEIppZWSQmqppdZKKi2E0FJJ
pZVWWmsppZRKKCWVlFoqqbWWUmilhdJKSSWllkoqKaXUUiqhlBJSKqGV1FJrqaWWSiottdRSK6mUlkpKqRQAAHTgAAAQYESlhdhpxpVH4IhChgkoAAAQBAAY
iJCZQKAACgxkAMABQoIUAFBYYChd6IIQIkgXQRYPXDhx44kbTujQBgAYiJCZAKEYIiRkA8AERYV0ALC4wChd6IIQIkgXQRYPXDhx44kbTujQAgEAAAAAoAEA
HwAABwYQEdFchsYGR4fHB0iICAAAAAAAAAAAAAAAgE9nZ1MAAAA+AAAAAAAAAAAAAAIAAABGS5RJIAo9QiMKCgpLUkxQTU1TUk5QT1JOVlBRU09SUk5OTEQ/
Gktv8wMAAAAAACpNO1M285Q3C0d7KtkCRCu751ZKjs+dq9yvs67r2u3c9dRX/mLwP04JZWghju8/6mAF4KPcOBoE8L/nCQcmZ6Gl2705RbrJ9rSSMr2Xz6qm
3vPv0tZ5qqo3rgfnF1sYJB4zA4lqtuYGgFdAAs6tx924Y0UqFcs0QAczGk0SdwEaS6/yB9CAKQWzIgPmLQnm5eENAMCNC4Br82YfxR41XALgABpLb/MDAAAA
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
j3MeoFoKgAGA7YXEdgrwNQ==
]]
local letters="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local value={}
for i=1,64 do value[letters:byte(i)]=i-1 end
local out,acc,bits={},0,0
for i=1,#data do
if i%12000==0 then task.wait()end
local v=value[data:byte(i)]
if v then
acc,bits=acc*64+v,bits+6
if bits>=8 then
bits=bits-8
out[#out+1]=string.char(math.floor(acc/2^bits))
acc=acc%2^bits
end
end
end
writefile(file,table.concat(out))
end
return getcustomasset(file)
end
function G.mateArt()
if G.artBusy then
G.artBudget=0.012
while G.artBusy do task.wait()end
end
if G.art then return G.art end
G.artBusy=true
local slice=os.clock()
local function breathe()
if os.clock()-slice>(G.artBudget or 0.003)then
task.wait()
slice=os.clock()
end
end
local ok,result=pcall(function()
for piece=1,6 do
pieceImage(piece)
breathe()
pieceImage(-piece)
breathe()
end
local crcT={}
for n=0,255 do
local c=n
for _=1,8 do
c=bit32.band(c,1)==1 and bit32.bxor(0xEDB88320,bit32.rshift(c,1))or bit32.rshift(c,1)
end
crcT[n]=c
end
local function chunk(kind,data)
local body,c=kind .. data,0xFFFFFFFF
for i=1,#body do
c=bit32.bxor(crcT[bit32.band(bit32.bxor(c,string.byte(body,i)),255)],bit32.rshift(c,8))
if i%512==0 then breathe()end
end
return string.pack(">I4",#data).. body .. string.pack(">I4",bit32.bxor(c,0xFFFFFFFF))
end
local function png(name,w,h,shader)
local ok,asset=pcall(function()
local file="capri_fx_" .. name .. "_v2.png"
if not(isfile and isfile(file))then
local rows={}
for j=0,h-1 do
local row={string.char(0)}
for i=0,w-1 do
if i%16==0 then breathe()end
local r,g,b,a=shader((i+0.5)/w,(j+0.5)/h)
row[#row+1]=string.char(r,g,b,a)
end
rows[#rows+1]=table.concat(row)
breathe()
end
local raw=table.concat(rows)
local s1,s2=1,0
for i=1,#raw do
s1=(s1+string.byte(raw,i))%65521
s2=(s2+s1)%65521
if i%1024==0 then breathe()end
end
local z={string.char(120,1)}
for at=1,#raw,65535 do
local part=string.sub(raw,at,at+65534)
z[#z+1]=string.char(at+65535>#raw and 1 or 0).. string.pack("<I2I2",#part,65535-#part).. part
end
z[#z+1]=string.pack(">I4",s2*65536+s1)
writefile(file,string.char(137,80,78,71,13,10,26,10)
.. chunk("IHDR",string.pack(">I4I4",w,h).. string.char(8,6,0,0,0))
.. chunk("IDAT",table.concat(z)).. chunk("IEND",""))
end
return getcustomasset(file)
end)
return ok and asset or nil
end
local function clamp01(x)return math.clamp(x,0,1)end
local function hash(n)return(math.sin(n*12.9898)*43758.5453)%1 end
local function noise(x,y)
local ix,iy=math.floor(x),math.floor(y)
local fx,fy=x-ix,y-iy
local a,b=hash(ix+iy*57),hash(ix+1+iy*57)
local c,d=hash(ix+(iy+1)*57),hash(ix+1+(iy+1)*57)
fx,fy=fx*fx*(3-2*fx),fy*fy*(3-2*fy)
return(a+(b-a)*fx)*(1-fy)+(c+(d-c)*fx)*fy
end
local function spikes(n,seed,lo,hi)
local list={}
for i=0,n-1 do
list[i+1]={a=i/n*math.pi*2+(hash(seed+i)-0.5)*0.22,
l=lo+(hi-lo)*hash(seed+i+50)^1.3,w=0.05+0.1*hash(seed+i+90)}
end
return list
end
local BIG,SMALL=spikes(30,1,0.2,0.62),spikes(16,200,0.08,0.34)
local function reach(list,th,core)
local R=core
for _,s in ipairs(list)do
local diff=math.abs((th-s.a+math.pi)%(math.pi*2)-math.pi)
if diff<s.w*2.2 then
R=math.max(R,core+(s.l-core)*(1-diff/(s.w*2.2))^1.7)
end
end
return R
end
local BLOTS={{0.4*1.28,0.54,BIG,0.12},{0.97*1.28,0.08,SMALL,0.05}}
local function splash(x,y)
local X=x*1.28
local wx=(noise(X*11,y*11)-0.5)*0.085+(noise(X*29+5,y*29)-0.5)*0.035
local wy=(noise(X*11+9,y*11+4)-0.5)*0.085+(noise(X*29,y*29+8)-0.5)*0.035
local grit=(noise(X*55,y*55)-0.5)*0.035
local r,g,b,a=0,0,0,0
for _,blot in ipairs(BLOTS)do
local dx,dy=X+wx-blot[1],y+wy-blot[2]
local d,th=math.sqrt(dx*dx+dy*dy)+grit,math.atan2(dy,dx)
local R=d<0.75 and reach(blot[3],th,blot[4])or 0
if d<R then
r,g,b,a=3,2,4,math.floor(255*clamp01((R-d)/0.006))
local white=reach(blot[3],th+0.14,blot[4])*0.52
if d<white and noise(X*24+7,y*24+3)+0.35*(1-d/white)>0.68 then
r,g,b,a=255,255,255,255
end
end
end
return r,g,b,a
end
local function glow(x,y)
local d=math.sqrt((x-0.5)^2+(y-0.5)^2)*2
return 255,250,244,math.floor(255*clamp01(1-d)^1.35)
end
local function vignette(x,y)
local d=math.sqrt(((x-0.45)*1.28)^2+(y-0.52)^2)
return 0,0,0,math.floor(235*clamp01((d-0.22)/0.55))
end
return{glow=png("glow",96,96,glow),splash=png("splash",192,150,splash),
vignette=png("vignette",96,75,vignette)}
end)
G.art,G.artBusy=ok and result or{},false
return G.art
end
function G.mateIntro(playerWon)
return G.introRun(63,3.6,function(K)
local rgb,S,box,text=Color3.fromRGB,K.S,K.box,K.text
local white,black,gold=rgb(255,255,255),Color3.new(0,0,0),rgb(255,210,110)
local aura=playerWon and rgb(80,225,255)or rgb(255,25,115)
local tiles,cell={},S*0.12
for r=0,3 do
for c=-4,3 do
local w=cell*(1+r*0.28)
local f=box(0.5,0.6,0,0,(r+c)%2==0 and white or rgb(30,18,44),2)
f.Position=UDim2.new(0.5,(c+0.5)*w,0.6,r*cell*0.55*(1+r*0.14))
tiles[#tiles+1]={f=f,w=w,h=cell*0.55*(1+r*0.28),d=r*0.08+math.abs(c+0.5)*0.05}
end
end
local H=S*0.34
local king=box(0.5,0.45,H*0.6,H,black,5)
king.BackgroundTransparency=1
for _,p in ipairs({{0.5,0.07,0.1,0.14},{0.5,0.07,0.3,0.05},{0.5,0.22,0.5,0.14},{0.5,0.36,0.72,0.09},
{0.5,0.58,0.44,0.36},{0.5,0.81,0.72,0.1},{0.5,0.93,0.98,0.14}})do
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(p[1],p[2]),Size=UDim2.fromScale(p[3],p[4]),
BackgroundColor3=gold,BorderSizePixel=0,ZIndex=5},king)
mk("UIStroke",{Color=black,Thickness=2},f)
end
local ring=box(0.5,0.6,0,0,white,4,1)
ring.BackgroundTransparency=1
local edge=mk("UIStroke",{Color=aura,Thickness=S*0.012,Transparency=1},ring)
local check=text("CHECK",0.5,-0.3,S*0.62,S*0.2,white,9)
local mate=text("MATE",0.5,1.3,S*0.62,S*0.22,aura,9)
local sub=text(playerWon and "YOU WIN"or "CAPRI WINS",0.5,0.86,S*0.6,S*0.075,gold,9)
local shards={}
for i=1,40 do
local d=S*(0.012+(i%4)*0.008)
local f=box(0.5,0.6,d,d,i%3==0 and aura or(i%3==1 and gold or white),7)
f.Visible=false
shards[i]={f=f,a=i*2.39996,v=S*(0.35+(i*29%40)/60)}
end
local vig={}
for i,v in ipairs({{0.5,0,1,0.3,90},{0.5,1,1,0.3,270},{0,0.5,0.25,1,0},{1,0.5,0.25,1,180}})do
local f=box(v[1],v[2],K.view.X*v[3],K.view.Y*v[4],aura,3)
mk("UIGradient",{Rotation=v[5],Transparency=NumberSequence.new(0,1)},f)
vig[i]=f
end
local cover=box(0.5,0.5,0,0,black,20)
cover.BackgroundTransparency,cover.Size=1,UDim2.fromScale(1,1)
local halves={}
for i,side in ipairs({-1,1})do
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(K.view.Magnitude*1.5,K.view.Magnitude),
BackgroundColor3=black,BorderSizePixel=0,Rotation=-24,ZIndex=21},cover)
halves[i]={f=f,side=side}
end
local slash=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(0,6),
BackgroundColor3=white,BorderSizePixel=0,Rotation=-24,ZIndex=22},cover)
local function ease(x)x=math.clamp(x,0,1)return x*x*(3-2*x)end
local function step(t)
for _,tl in ipairs(tiles)do
local q=ease((t-tl.d)/0.35)
tl.f.Size=UDim2.fromOffset(tl.w*q+1,tl.h*q+1)
tl.f.BackgroundTransparency=0.25
end
local angle=0
if t>0.6 and t<1.4 then angle=math.sin((t-0.6)*16)*14*(t-0.6)
elseif t>=1.4 then angle=math.sin(0.8*16)*11.2+(90-math.sin(0.8*16)*11.2)*math.clamp((t-1.4)/0.45,0,1)^2 end
local rad=math.rad(angle)
king.Rotation=angle
king.Position=UDim2.new(0.5,math.sin(rad)*H/2,0.6,-math.cos(rad)*H/2)
local beat=t<1.85 and math.exp(-((t%0.6))*8)or 0
for _,f in ipairs(vig)do f.BackgroundTransparency=0.85-0.7*beat end
local since=t-1.85
local shake=since>0 and math.exp(-since*6)or 0
local q=math.clamp(since/0.6,0,1)
ring.Size=UDim2.fromOffset(S*1.8*q,S*0.6*q)
edge.Transparency=since<0 and 1 or q
for _,p in ipairs(shards)do
p.f.Visible=since>0
local u=math.max(since,0)
p.f.Position=UDim2.new(0.5,math.cos(p.a)*p.v*u,0.6,math.sin(p.a)*p.v*u*0.6-S*0.5*u+S*0.7*u*u)
p.f.Rotation=u*400+p.a*50
end
local k=math.clamp((t-1.95)/0.22,0,1)^3
local jolt=t>2.17 and math.exp(-(t-2.17)*9)*S*0.03 or 0
check.Position=UDim2.new(0.5,math.sin(t*80)*jolt,-0.3+0.55*k,0)
mate.Position=UDim2.new(0.5,-math.sin(t*80)*jolt,1.3-0.89*k,0)
local p=ease((t-2.4)/0.25)
sub.TextTransparency,sub.TextStrokeTransparency=1-p,1-p
slash.Size=UDim2.fromOffset(K.view.Magnitude*1.2*ease((t-2.9)/0.18),6)
local close=ease((t-3.15)/0.35)
local gap=K.view.Magnitude*(0.5+1.0*(1-close))
for _,h in ipairs(halves)do
local r=math.rad(-24)
h.f.Visible=t>3.15
h.f.Position=UDim2.new(0.5,-math.sin(r)*gap*h.side,0.5,math.cos(r)*gap*h.side)
end
local drop=ease(t/1.8)
K.grade.Saturation=-0.7*ease(t/1.5)+(since>0 and 0.9 or 0)
K.grade.Contrast=0.25
K.grade.TintColor=white:Lerp(aura,since>0 and 0.25 or 0)
local cf=K.start:Lerp(K.spot(70*(1-drop),12-5*drop,11*(1-drop)+0.2),ease(t/0.6))
*CFrame.new((math.random()-0.5)*shake,(math.random()-0.5)*shake,0)
*CFrame.Angles(0,0,math.rad(since>0 and-11*(1-shake*0.5)or 0))
local fov=K.fov+(55-25*drop-K.fov)*ease(t/0.6)-(since>0 and 10*shake or 0)
return cf,fov
end
return step,cover
end)
end
function G.checkmate(who)
if C.locked or C.inScene or not(U.gui and C.on)then return end
local SYNC=0
local playerWon=who=="You"
local anchor,pos,size=U.root.AnchorPoint,U.root.Position,U.img.Size
local wasMini,canDrag,boardOpen=C.mini,C.canDrag,panel~=nil and panel.Visible
C.locked,C.inScene,C.canDrag=true,true,false
C.dtok,C.tok=(C.dtok or 0)+1,(C.tok or 0)+1
local rf,gui,wipe,music,intro
local restored=false
local function restore()
if restored then return end
restored=true
pcall(function()RunService:Set3dRenderingEnabled(true)end)
U.root.AnchorPoint,U.root.Position,U.root.Visible=anchor,pos,true
U.img.Size,U.img.Rotation=size,0
D.armsUp(false)
C.mini,C.canDrag,C.inScene=wasMini,canDrag,false
if panel then panel.Visible=boardOpen end
if rf and rf.Parent then rf.Enabled=true end
C.pose(wasMini and "chibi" or "happy")
end
local ok,err=pcall(function()
local rgb,new2,fs,fp=Color3.fromRGB,UDim2.new,UDim2.fromScale,UDim2.fromOffset
local BLACKC,GOLD=Color3.new(0,0,0),rgb(255,210,110)
local AURA=playerWon and rgb(80,225,255)or PINK
U.bubble.Visible,U.root.Visible=false,false
if panel then panel.Visible=false end
local rg=espContainer.Parent:FindFirstChild("Rayfield")
if rg and rg.Enabled then rf=rg rg.Enabled=false end
intro=G.mateIntro(playerWon)
local function screen(order)
return mk("ScreenGui",{Name="CapriScene",DisplayOrder=order,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
end
gui,wipe=screen(59),screen(62)
local skip=false
local back=mk("TextButton",{Size=fs(1,1),BackgroundColor3=BLACKC,BorderSizePixel=0,
Text="",AutoButtonColor=false},gui)
back.MouseButton1Click:Connect(function()skip=true end)
pcall(function()RunService:Set3dRenderingEnabled(false)end)
local cam=workspace.CurrentCamera
local view=cam and cam.ViewportSize or Vector2.new(1280,720)
local S=math.min(view.Y,view.X/1.28)
local SW=S*1.28
local stage=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),
Size=fp(SW,S),BackgroundTransparency=1,ClipsDescendants=true},back)
local slice=os.clock()
local function make(class,props,par)
if os.clock()-slice>0.03 then
task.wait()
slice=os.clock()
end
local o=mk(class,props,par)
if props.Font then o.Font=props.Font end
return o
end
local function box(par,x,y,w,h,color,z,round)
local f=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(x,y),
Size=fp(S*w,S*h),BackgroundColor3=color,BorderSizePixel=0,ZIndex=z or 2},par)
if round then make("UICorner",{CornerRadius=UDim.new(1,0)},f)end
return f
end
local function group(z)
return make("Frame",{Size=fs(1,1),BackgroundTransparency=1,Visible=false,ZIndex=z or 1},stage)
end
local function label(par,x,y,w,h,str,color,z)
return make("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(x,y),Size=fs(w,h),
BackgroundTransparency=1,Text=str,TextColor3=color,TextScaled=true,
Font=Enum.Font.Arcade,TextStrokeTransparency=0,ZIndex=z or 6},par)
end
local function sprite(par,piece,z)
local holder=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,ZIndex=z or 3},par)
local asset=pieceImage(piece)
if asset then
local img=make("ImageLabel",{BackgroundTransparency=1,Size=fs(1,1),Image=asset,ZIndex=z or 3},holder)
pcall(function()img.ResampleMode=Enum.ResamplerMode.Pixelated end)
return holder,function(a)img.ImageTransparency=a end
end
local white,parts=piece>0,{}
local body=white and WHITE or rgb(12,8,18)
local jewel=white and PINK or GREEN
local line=white and rgb(20,10,30)or PINK
for pass=1,2 do
for r,row in ipairs(ART[math.abs(piece)])do
for c=1,12 do
local ch=row:sub(c,c)
if ch~="." then
local grow=pass==1 and 0.025 or 0
parts[#parts+1]=make("Frame",{Position=fs((c-1)/12-grow,(r-1)/12-grow),
Size=fs(1/12+grow*2,1/12+grow*2),BorderSizePixel=0,ZIndex=(z or 3)+pass-1,
BackgroundColor3=pass==1 and line or(ch=="#" and body or jewel)},holder)
end
end
end
end
return holder,function(a)for _,p in ipairs(parts)do p.BackgroundTransparency=a end end
end
local function piece(par,p,x,y,h,z)
local f,alpha=sprite(par,p,z)
f.Position,f.Size=fs(x,y),fp(S*h,S*h)
return f,alpha
end
local function board(par,x,y,side,middle,z,dim)
local b=box(par,x,y,side,side,WHITE,z)
local code={p=1,n=2,b=3,r=4,q=5,k=6}
local rows=middle and{"r..qkb.r",".b.n.pp.","p.npp..p",".p......","...NP.PP","..N.BP..","PPPQ....","..KR.B.R"}
or{"rnbqkbnr","pppppppp","........","........","........","........","PPPPPPPP","RNBQKBNR"}
for r=1,8 do
for c=1,8 do
local light=(r+c)%2==0
local v=dim and(light and 110 or 60)or(light and 225 or 140)
local sq=make("Frame",{Position=fs((c-1)/8,(r-1)/8),Size=fs(1/8,1/8),
BackgroundColor3=rgb(v,v,v+15),BorderSizePixel=0,ZIndex=z},b)
local ch=rows[r]:sub(c,c)
if ch~="." then
local n=code[ch:lower()]
local f=sprite(sq,ch==ch:upper()and n or-n,z+1)
f.Position,f.Size=fs(0.5,0.5),fs(0.95,0.95)
end
end
end
return b
end
local g1=group()
local shotA=board(g1,0.5,0.5,0.4,false,2)
local shotB=box(g1,0.5,0.5,0.4,0.4,WHITE)
for row=0,4 do
for i=0,row*2 do
local n=make("Frame",{AnchorPoint=Vector2.new(0.5,0),Position=fs(0.5+(i-row)*0.105,0.1+row*0.19),
Size=fs(0.08,0.06),BackgroundColor3=rgb(80,80,90),BorderSizePixel=0,ZIndex=3},shotB)
if row<4 then
make("Frame",{Position=fs(0.45,1),Size=fs(0.08,2.1),BackgroundColor3=rgb(140,140,150),
BorderSizePixel=0,ZIndex=3},n)
end
end
end
local shotC=board(g1,0.5,0.5,0.4,true,2)
local shotD=board(g1,0.5,0.5,0.4,false,2,true)
local shotE=box(g1,0.5,0.5,0.4,0.4,WHITE)
for r=1,8 do
for c=1,8 do
local v=(r+c)%2==0 and 225 or 145
make("TextLabel",{Position=fs((c-1)/8,(r-1)/8),Size=fs(1/8,1/8),BackgroundColor3=rgb(v,v,v),
BorderSizePixel=0,Text=("abcdefgh"):sub(c,c)..(9-r),TextColor3=rgb(40,40,40),TextSize=math.max(6,math.floor(S*0.018)),
Font=Enum.Font.Code,ZIndex=2},shotE)
end
end
local OPEN={{0,shotA},{0.333,shotE},{0.4,shotB},{0.5,shotD},{0.533,shotA},{0.6,shotC},
{0.7,shotE},{0.733,shotB},{0.8,shotD}}
local g2=group()
local halos={}
for i=1,8 do
halos[i]=box(g2,0.3,0.52,0.85-i*0.08,0.85-i*0.08,WHITE,1,true)
halos[i].BackgroundTransparency=0.93
end
local rays={}
for i=1,48 do
local a,len=i*2.39996,0.12+(i*29%23)/80
local f=box(g2,0.36,0.52,len,0.008+(i%3)*0.006,i%7==0 and GOLD or WHITE,2)
f.Rotation=math.deg(a)
rays[i]={f=f,a=a,len=len}
end
for i=1,60 do
local a=i/60*math.pi*2
box(g2,0.52+math.cos(a)*0.32,0.5+math.sin(a)*0.24+math.cos(a)*0.08,0.008,0.008,rgb(150,150,150),2)
end
board(g2,0.87,0.34,0.36,true,3,true).Rotation=8
board(g2,0.16,0.1,0.3,false,3,true).Rotation=-38
local burstPawn=piece(g2,1,0.56,0.52,0.44,6)
local burstKnight=piece(g2,2,0.87,0.82,0.56,4)
for i,p in ipairs({{0.44,0.34},{0.36,0.45},{0.5,0.57},{0.4,0.68}})do
label(g2,p[1],p[2],0.14,0.024,"x " ..(i*317).. "  y " ..(i*209),GOLD,9)
end
local tags={}
for i=1,10 do
local f=box(g2,0.42+(i*0.618%1)*0.16,0.36+(i*0.377%1)*0.3,0.09,0.03,BLACKC,8)
f.BackgroundTransparency,f.Visible=1,false
make("UIStroke",{Color=GOLD,Thickness=1},f)
tags[i]={f=f,x=f.Position.X.Scale,y=f.Position.Y.Scale}
end
local burst=G.mateArt()
local fxImages={}
local function picture(par,asset,z)
local img=make("ImageLabel",{BackgroundTransparency=1,Size=fs(1,1),Image=asset or "",ZIndex=z},par)
fxImages[#fxImages+1]=img
return img
end
local splashImg,glowImg
if burst.glow and burst.splash then
glowImg=picture(g2,burst.glow,1)
glowImg.AnchorPoint,glowImg.Position,glowImg.Size=Vector2.new(0.5,0.5),fs(0.24,0.58),fp(S*1.15,S*1.15)
splashImg=picture(g2,burst.splash,2)
splashImg.AnchorPoint,splashImg.Position=Vector2.new(0.4,0.54),fs(0.4,0.54)
for _,r in ipairs(rays)do r.f.Visible=false end
for _,h in ipairs(halos)do h.Visible=false end
end
if burst.vignette then picture(g2,burst.vignette,5)end
local streak=box(g2,0.49,0.52,0.012,0.34,WHITE,7)
local flash=make("Frame",{Size=fs(1,1),BackgroundColor3=WHITE,BackgroundTransparency=1,
BorderSizePixel=0,ZIndex=20},g2)
local g3=group()
local words={"THE KING HAS NO SQUARE LEFT. EVERY DIAGONAL IS WATCHED AND EVERY FILE IS CLOSED. ",
"A QUIET PAWN WALKED THE WHOLE BOARD, ONE SQUARE AT A TIME, AND NOBODY LOOKED TWICE. ",
"THE ROOK HOLDS THE LAST RANK. THE BISHOP KEEPS THE LONG ROAD. THE KNIGHT JUMPS. ",
"THERE IS NO BLOCK, NO ESCAPE AND NO CAPTURE. THE GAME IS DECIDED. "}
local lines={}
for i=1,24 do
lines[i]=make("TextLabel",{Position=fs(-((i*37)%30)/100,(i-1)*0.042),Size=fs(2.4,0.042),
BackgroundTransparency=1,Text=words[i%4+1] .. words[(i+1)%4+1],TextColor3=WHITE,
TextSize=math.max(8,math.floor(S*0.032)),Font=Enum.Font.Oswald,
TextXAlignment=Enum.TextXAlignment.Left,Visible=false,ZIndex=2},g3)
end
local smear=(function()
local LIE={{0,0},{0.012,0.06},{0.04,0.105},{0.09,0.14},{0.13,0.148},{0.18,0.135},{0.22,0.095},
{0.245,0.175},{0.29,0.175},{0.315,0.105},{0.38,0.115},{0.48,0.19},{0.56,0.255},{0.66,0.295},
{0.93,0.295},{1,0.27}}
local EDGE={{-1,-0.9},{-0.6,-0.6},{-0.2,-0.42},{0.1,-0.55},{0.5,-0.98},{0.75,-0.97},{1,-0.7}}
local NR,NL,LEN,WIDE,RMAX=18,8,0.31,0.46,0.295
local LW,HALF=LEN*S/SW,RMAX*WIDE
local PL,PR=LEN*S,HALF*S
local function along(list,x)
for i=1,#list-1 do
local a,b=list[i],list[i+1]
if x>=a[1]and x<=b[1]then return a[2]+(b[2]-a[2])*(x-a[1])/(b[1]-a[1])end
end
return x<list[1][1]and list[1][2]or list[#list][2]
end
local function hash(n)return(math.sin(n*12.9898)*43758.5453)%1 end
local function holder(z)
return make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,
Size=fp(PL,PR*2),ZIndex=z},g3)
end
local function silhouette(z,color,grow,clear)
local f,rows=holder(z),{}
local g=math.floor(S*grow+0.5)
for k=1,NR do
local v=math.abs((k-0.5)/NR*2-1)*RMAX
local row=make("Frame",{Size=fs(1,1),BackgroundTransparency=1,ZIndex=z},f)
local from
for i=0,60 do
local d=i/60
local inside=i<60 and along(LIE,d)>=v
if inside and not from then from=d end
if not inside and from then
make("Frame",{Position=new2(1-d,-g,(k-1)/NR,-g),Size=new2(d-from,g*2,1/NR,g*2+1),
BackgroundColor3=color,BackgroundTransparency=clear or 0,BorderSizePixel=0,ZIndex=z},row)
from=nil
end
end
rows[k]=row
end
return{f=f,rows=rows}
end
local ghosts={}
for i=4,1,-1 do ghosts[i]=silhouette(2,Color3.fromHSV((0.95-i*0.14)%1,1,1),0,0.15+i*0.12)end
local red=silhouette(3,rgb(255,0,60),0.004,0.2)
local cyan=silhouette(4,rgb(0,220,255),0.004,0.2)
local rim=silhouette(5,rgb(255,40,150),0.0043)
local front=silhouette(6,rgb(5,3,8),0)
local trail={}
for i=1,NL do
trail[i]={}
for k=1,NR do
trail[i][k]=make("Frame",{BorderSizePixel=0,ZIndex=6+i,Visible=false,
BackgroundColor3=Color3.fromHSV((0.93-(i-1)*0.13)%1,1,1)},g3)
end
end
local bits,clusters=holder(23),{}
for c=1,14 do
local f=make("Frame",{BackgroundTransparency=1,Size=fs(0,0),ZIndex=23},bits)
local blocks={}
for j=1,6 do
local q=math.max(2,math.floor(S*(6+hash(c*13+j)*6)/576+0.5))
blocks[j]=make("Frame",{Size=fp(q,q),BorderSizePixel=0,ZIndex=23,
Position=fp((math.floor(hash(c*31+j*7)*4)-1.5)*q*0.8,
(math.floor(hash(c*17+j*11)*4)-1.5)*q*0.8)},f)
end
clusters[c]={f=f,blocks=blocks}
end
local bars,dust={},{}
for i=1,6 do bars[i]=box(g3,0.5,0.5,0.2,0.006,WHITE,24)end
for i=1,14 do dust[i]=box(g3,0,0,0.014,0.014,i%2==0 and WHITE or rgb(255,40,150),25)end
local tags={}
for i=1,2 do
tags[i]=label(g3,0,0,0.13,0.022,"",rgb(230,230,230),26)
tags[i].TextScaled,tags[i].TextSize=false,math.max(8,math.floor(S*0.022))
end
local HEAD={{2.2,0.27},{2.27,0.3},{2.4,0.38},{2.53,0.42},{2.73,0.49},{2.93,0.53},{3.13,0.56},
{3.33,0.58},{3.73,0.59}}
local TAIL={{2.2,0.55},{2.73,0.5},{2.93,0.42},{3.13,0.36},{3.33,0.31},{3.73,0.27}}
local HITS={2.2,2.7,3.2,3.55}
local LAND=2.7
local function angle(t)
if t<LAND then
local f=math.clamp((t-2.25)/(LAND-2.25),0,1)
return-90+90*f*f
end
local b=(t-LAND)/0.2
return b<1 and-11*math.sin(b*math.pi)or 0
end
local function pose(f,t,shift)
local a=math.rad(angle(t))
local up=math.clamp(-angle(t)/90,0,1)
local px=(along(HEAD,t)-LW)*SW+up*S*0.24
local py=(0.53+HALF)*S
local ox,oy=PL/2,-PR
f.Position=fp(px+ox*math.cos(a)-oy*math.sin(a)+(shift or 0)*SW,
py+ox*math.sin(a)+oy*math.cos(a))
f.Rotation=math.deg(a)
end
return function(t)
local u=t-2.2
local hit=0
for _,b in ipairs(HITS)do if t>=b then hit=math.exp(-(t-b)*9)end end
local head,len=along(HEAD,t),along(TAIL,t)
local step=math.floor(t*15)
local tear={}
for k=1,NR do
local jump=hash(step*7+math.floor((k-1)/2))
tear[k]=jump>0.75-0.3*hit and(hash(step+k/2)-0.5)*(0.01+0.07*hit)or 0
end
for n,s in ipairs({red,cyan,rim,front})do
pose(s.f,t,n==1 and-(0.008+0.022*hit)or n==2 and(0.008+0.022*hit)or 0)
for k,row in ipairs(s.rows)do row.Position=fs(tear[k]/LW,0)end
end
pose(bits,t)
for i,s in ipairs(ghosts)do
s.f.Visible=t<LAND+0.15
if s.f.Visible then pose(s.f,t-i*0.045)end
end
local grown=math.clamp((t-(LAND-0.12))/0.2,0,1)
local spread=math.max(0,len-0.62*LW)*grown
local x0=head-LW*0.6-(len-LW*0.6)*grown-0.05*grown
for i=1,NL do
local back=i==1 and 0 or(0.16+0.84*(i-2)/(NL-2))*spread
for k=1,NR do
local f=trail[i][k]
local v=(k-0.5)/NR*2-1
local x1=head+(along(EDGE,v)+math.sin(v*4-t*9+i*0.4)*0.03)*LW-back+tear[k]*0.7
f.Visible=grown>0 and x1>x0
if f.Visible then
f.Position=fs(x0,0.53-HALF+(k-1)/NR*HALF*2)
f.Size=new2(x1-x0,0,HALF*2/NR,1)
end
end
end
if step~=C.smearStep then
C.smearStep=step
for c,cl in ipairs(clusters)do
local d=c<=10 and(0.5+hash(c+3)*0.45)or hash(c+3)*0.3
local v=(hash(c+71+(step%6)*0.37)*2-1)*math.max(0,along(LIE,d)-0.04)
cl.f.Visible=(grown<1 or-d>=along(EDGE,v/RMAX)+0.02)and hash(c*5+step)>0.15
cl.f.Position=fs(1-d+(hash(step+c*3)-0.5)*0.04,0.5+v*WIDE/(HALF*2))
for j,p in ipairs(cl.blocks)do
p.BackgroundColor3=hash(c+j*3+step)>0.3 and WHITE or rgb(5,3,8)
end
end
for i,p in ipairs(bars)do
p.Visible=hash(step*3+i)<0.1+0.75*hit
p.Position=fs(head-len*hash(step+i*11)*0.8,0.53+(hash(step*5+i)-0.5)*HALF*2.5)
p.Size=fp(S*(0.04+hash(step+i)*0.22),math.max(1,S*(0.002+hash(i+step*2)*0.008)))
p.BackgroundColor3=i%3==0 and rgb(0,220,255)or i%3==1 and rgb(255,40,150)or WHITE
end
for i,tag in ipairs(tags)do
local x,y=math.max(head-LW*(i==1 and 1 or 0.2),0.07),0.53-HALF-0.02
tag.Position=fs(x,y)
tag.Text="x: " .. math.floor(x*1230+step%7).. "  y: " .. math.floor(y*1100+i*3)
end
end
local burstAge=(t-LAND)/0.45
for i,p in ipairs(dust)do
p.Visible=burstAge>0 and burstAge<1
if p.Visible then
local side=(i-7.5)/7
p.Position=fs(head-LW*0.55+side*(0.08+0.16*burstAge),
0.53+HALF-math.sin(burstAge*math.pi)*(0.03+i%4*0.03))
p.BackgroundTransparency=burstAge
end
end
local shake=t>LAND and math.exp(-(t-LAND)*10)or 0
g3.Position=fp(math.sin(t*80)*S*0.012*shake,math.cos(t*63)*S*0.018*shake)
end
end)()
local g4=group()
local flat=piece(g4,5,0.5,0.6,0.6,4)
local cell=S*0.74/24
local qf=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.52),
Size=fp(cell*24,cell*24),BackgroundTransparency=1},g4)
local dots={}
for r=1,24 do
local row=ART[5][math.ceil(r/2)]
for c=1,24 do
if row:sub(math.ceil(c/2),math.ceil(c/2))~="." then
dots[#dots+1]=make("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),
Position=fp((c-0.5)*cell,(r-0.5)*cell),BorderSizePixel=0,Text="",
Font=Enum.Font.Code,TextSize=math.max(6,math.floor(cell*0.9)),ZIndex=3},qf)
end
end
end
local CUTS={{3.8,"bars"},{4.0,"tiles"},{4.2,"dots"},{4.4,"signs"},{4.6,"mosaic"},{4.8,"pink"},
{5.0,"solid"},{5.2,"bars"},{5.4,"tiles"},{5.6,"dots"},{5.8,"signs"},{6.033,"mosaic"},{6.233,"pink"},
{6.433,"solid"},{6.633,"none"}}
local signs,shown={"\u{2659}","\u{2658}","\u{2657}","\u{2656}","\u{2655}","\u{2654}"},nil
local rounds={}
for i,p in ipairs(dots)do
rounds[i]=make("UICorner",{CornerRadius=UDim.new(0,0)},p)
end
local function restyle(style,step)
qf.Visible=style~="none" and style~="flat"
flat.Visible=style=="flat"
if not qf.Visible then return end
for i,p in ipairs(dots)do
local n=(i*97+step*31)%170
local w,h,color,clear,str,tc,round=1,1,WHITE,0,"",BLACKC,0
if style=="bars" then
w,color=0.34,rgb(90+n*0.7,85+n*0.6,80+n*0.55)
elseif style=="tiles" then
local v=190+n%60
w,h,color,str,tc=0.86,0.86,rgb(v,v,v),"+",rgb(70,70,70)
elseif style=="dots" then
local v=90+n
w,h,color,round=0.6,0.6,rgb(v,v,v),1
elseif style=="signs" then
clear,str,tc=1,signs[(i+step)%#signs+1],rgb(150+n%70,170+n%60,40)
elseif style=="mosaic" then
color,str,tc=rgb(40+n*0.8,38+n*0.75,36+n*0.7),(i+step)%5==0 and "*" or "",WHITE
elseif style=="pink" then
color,str,tc=rgb(110+n*0.6,30+n%40,90+n*0.3),"o",rgb(255,150,205)
elseif style=="solid" then
color=rgb(255,250,240)
if(i+step)%7==0 then color=Color3.fromHSV((i*0.031+step*0.09)%1,0.25,1)end
w,h=1.05,1.05
end
p.Size,p.BackgroundColor3,p.BackgroundTransparency=fp(cell*w+0.5,cell*h+0.5),color,clear
p.Text,p.TextColor3=str,tc
rounds[i].CornerRadius=UDim.new(round*0.5,0)
end
end
local g5=group()
local tail={}
for i=1,16 do tail[i]=box(g5,0.5,0.8,0.13,0.026,WHITE,2)end
local riseKing=piece(g5,-6,0.5,0.8,0.36,5)
local kingTag=label(g5,0.6,0.8,0.14,0.026,"",rgb(200,200,200),7)
kingTag.TextScaled,kingTag.TextSize=false,math.max(8,math.floor(S*0.024))
local hands,grain={},{}
;(function()
local SPEC={
{x=0.13,y=0.56,w=0.27,h=0.33,at=7.13,wrist={0.02,0.305},palm={0.11,0.195},arm=0.08,fingers={
{{0.12,0.14},-55,{0.06,0.045,0.035},{35,45}},
{{0.14,0.165},-38,{0.06,0.045,0.035},{35,45}},
{{0.155,0.198},-20,{0.06,0.045,0.035},{32,42}},
{{0.15,0.228},-2,{0.045,0.035,0.028},{30,40}},
{{0.11,0.225},30,{0.055,0.04,0.03},{-30,-35}}}},
{x=0.85,y=0.2,w=0.42,h=0.28,at=7,wrist={0.39,0.055},palm={0.27,0.095},arm=0.08,fingers={
{{0.23,0.078},180,{0.075,0.055,0.04},{-35,-45}},
{{0.228,0.108},160,{0.075,0.055,0.04},{-35,-45}},
{{0.25,0.133},137,{0.065,0.045,0.03},{-30,-35}},
{{0.285,0.135},112,{0.05,0.035,0.026},{-25,-30}},
{{0.29,0.07},215,{0.05,0.035,0.025},{-30,-35}}}},
{x=0.84,y=0.8,w=0.38,h=0.4,at=7.2,wrist={0.295,0.375},palm={0.22,0.265},arm=0.115,fingers={
{{0.17,0.22},-128,{0.075,0.055,0.04},{-30,-38}},
{{0.213,0.205},-107,{0.075,0.055,0.04},{-30,-38}},
{{0.26,0.212},-85,{0.072,0.052,0.038},{-30,-38}},
{{0.295,0.245},-60,{0.058,0.042,0.032},{-30,-35}},
{{0.18,0.29},-165,{0.065,0.048,0.034},{28,30}}}}}
local THICK={0.044,0.035,0.027}
local function capsule(par)
local f=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=rgb(205,205,210),
BorderSizePixel=0,ZIndex=4},par)
make("UICorner",{CornerRadius=UDim.new(1,0)},f)
return f
end
local function place(f,a,b,thick)
local dx,dy=(b[1]-a[1])*S,(b[2]-a[2])*S
f.Position=fp((a[1]+b[1])*S/2,(a[2]+b[2])*S/2)
f.Size=fp(math.sqrt(dx*dx+dy*dy)+thick*S,thick*S)
f.Rotation=math.deg(math.atan2(dy,dx))
end
local function speckle(f,count)
for i=1,count do
local n=#grain+1
grain[n]=make("Frame",{Position=fs(0.12+(i*0.618+n*0.07)%0.72,0.14+(i*0.377)%0.6),
Size=fp(math.max(1,S*0.006),math.max(1,S*0.006)),
BackgroundColor3=rgb(120,120,130),BorderSizePixel=0,ZIndex=5},f)
end
end
for i,sp in ipairs(SPEC)do
local f=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(sp.x,sp.y),
Size=fp(sp.w*S,sp.h*S),BackgroundColor3=BLACKC,BackgroundTransparency=1,ZIndex=3},g5)
f.Visible=false
make("UIStroke",{Color=rgb(150,150,150),Thickness=1},f)
local scale=make("UIScale",{Scale=1},f)
local arm,palm=capsule(f),capsule(f)
place(arm,sp.wrist,sp.palm,sp.arm)
place(palm,sp.palm,sp.palm,sp.arm*1.35)
speckle(arm,26)
speckle(palm,18)
local bones={}
for j,fg in ipairs(sp.fingers)do
local web=capsule(f)
place(web,sp.palm,fg[1],sp.arm*0.66)
speckle(web,6)
bones[j]={capsule(f),capsule(f),capsule(f)}
for _,b in ipairs(bones[j])do speckle(b,5)end
end
local function pose(g)
for j,fg in ipairs(sp.fingers)do
local p,ang=fg[1],fg[2]
for k=1,3 do
if k>1 then ang=ang+fg[4][k-1]*(0.3+0.7*g)end
local q={p[1]+math.cos(math.rad(ang))*fg[3][k],p[2]+math.sin(math.rad(ang))*fg[3][k]}
place(bones[j][k],p,q,THICK[k])
p=q
end
end
end
pose(0)
local tag=label(f,0.5,-0.07,1,0.1,"",rgb(200,200,200),6)
tag.TextScaled,tag.TextSize=false,math.max(8,math.floor(S*0.022))
hands[i]={f=f,x=sp.x,y=sp.y,at=sp.at,tag=tag,pose=pose,scale=scale}
end
end)()
local g6=group()
local FONT={C=".####,##...,##...,##...,##...,##...,.####",H="##.##,##.##,##.##,#####,##.##,##.##,##.##",
E="#####,##...,##...,####.,##...,##...,#####",K="##.##,##.##,####.,###..,####.,##.##,##.##",
M="#...#,##.##,#####,#.#.#,#...#,#...#,#...#",A=".###.,##.##,##.##,#####,##.##,##.##,##.##",
T="#####,..#..,..#..,..#..,..#..,..#..,..#.."}
local cw,chh=SW*0.84/53,S*0.52/7
local function title(z)
local f=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.54,0.38),
Size=fp(cw*53,chh*7),BackgroundTransparency=1,ZIndex=z},g6)
local parts,n={},0
for letter in("CHECKMATE"):gmatch(".")do
local r=0
for row in FONT[letter]:gmatch("[^,]+")do
local at=1
while true do
local a,b=row:find("#+",at)
if not a then break end
parts[#parts+1]=make("Frame",{Position=fp((n*6+a-1)*cw,r*chh),
Size=fp((b-a+1)*cw+1,chh+1),BackgroundColor3=WHITE,
BorderSizePixel=0,ZIndex=z},f)
at=b+1
end
r=r+1
end
n=n+1
end
return f,parts
end
local ghosts={}
for i=1,4 do
local f,parts=title(2)
for _,p in ipairs(parts)do p.BackgroundTransparency=0.8 end
ghosts[i]=f
end
local _,sharpParts=title(3)
local softKings={}
for i=1,4 do
local f,alpha=piece(g6,-6,0.25,0.8,0.9,7)
alpha(0.72)
f.Visible=false
softKings[i]=f
end
local bigKing,bigAlpha=piece(g6,-6,0.25,0.8,0.9,9)
local g7=group()
local army={}
for i,a in ipairs({{1,0.09,0.2,9.4},{4,0.24,0.25,9.733},{6,0.41,0.36,10.267},
{5,0.57,0.32,10.7},{3,0.73,0.28,11.1},{2,0.9,0.25,11.5}})do
local f=piece(g7,a[1],a[2],0.74,a[3],4)
army[i]={f=f,x=a[2],h=a[3],at=a[4]}
end
local g8=group(2)
local halo,rings,streaks,orbit={},{},{},{}
for i=1,4 do
halo[i]=box(g8,0.5,0.48,1.0-i*0.17,1.0-i*0.17,AURA,2,true)
halo[i].BackgroundTransparency=1
end
for i=1,3 do
local f=box(g8,0.5,0.48,0.4,0.4,AURA,3,true)
f.BackgroundTransparency=1
rings[i]={f=f,s=make("UIStroke",{Color=AURA,Thickness=3,Transparency=1},f)}
end
for i=1,22 do
local f=box(g8,0.5,1.2,0.008+(i%3)*0.004,0.05+(i%5)*0.03,i%4==0 and WHITE or AURA,4)
streaks[i]={f=f,x=0.5+((i*0.618)%1-0.5)*0.7,speed=0.5+(i%7)*0.12,ph=(i*0.377)%1}
end
for i=1,6 do
local f,a=sprite(g8,(i%2==0)and i or-i,5)
orbit[i]={f=f,a=a}
end
local quote=label(g8,0.5,0.86,0.9,0.065,"",WHITE,8)
local MOCKS=playerWon and{
"Okay. Enjoy your ONE win.",
"I was going easy on you. Obviously.",
"Screenshot it. It won't happen again.",
"Rematch. Right now. Unless you're scared?",
}or{
"...wait. That was your whole plan?",
"I saw that coming ten moves ago, choom.",
"Your king called. He wants a new player.",
"Don't cry. The pawns are watching.",
}
local POSES=playerWon and{"pout","smug","angry","cool"}or{"smug","laugh","cool","laugh"}
local g9=group(3)
box(g9,0.5,0.78,1.0,0.008,AURA,2)
local fallKing=piece(g9,playerWon and-6 or 6,0.5,0.58,0.4,4)
local dust={}
for i=1,24 do dust[i]=box(g9,0.5,0.78,0.018,0.018,i%2==0 and WHITE or AURA,5)end
local tiles={}
for r=0,7 do
for c=0,11 do
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs((c+0.5)/12,(r+0.5)/8),
Size=fs(0,0),BorderSizePixel=0,ZIndex=2,
BackgroundColor3=(r+c)%2==0 and rgb(140,115,165)or rgb(65,45,90)},wipe)
tiles[#tiles+1]={f=f,d=(c+r)/18}
end
end
local hopper=sprite(wipe,playerWon and 2 or-2,4)
hopper.Visible=false
local score=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),Size=fs(0.7,0.2),
BackgroundTransparency=1,TextScaled=true,Font=Enum.Font.Arcade,TextColor3=WHITE,
TextStrokeTransparency=0,TextStrokeColor3=BLACKC,Text=playerWon and "1 - 0" or "0 - 1",
Visible=false,ZIndex=5},wipe)
local scoreScale=mk("UIScale",{Scale=1},score)
local groups={g1,g2,g3,g4,g5,g6,g7,g8,g9}
pcall(function()
local id=G.mateSong()
if id then
music=mk("Sound",{SoundId=id,Volume=4.3},game:GetService("SoundService"))
local began=os.clock()
pcall(function()game:GetService("ContentProvider"):PreloadAsync({music})end)
while not music.IsLoaded and os.clock()-began<4 do task.wait()end
end
end)
pcall(function()game:GetService("ContentProvider"):PreloadAsync(fxImages)end)
local cover=mk("Frame",{Size=fs(1,1),BackgroundColor3=BLACKC,BorderSizePixel=0,ZIndex=50},stage)
restyle("tiles",0)
for _,g in ipairs(groups)do
g.Visible=true
task.wait()
g.Visible=false
end
C.mini,C.sleeping=false,false
C.pose("smug")
cover:Destroy()
local function clamp01(x)return math.clamp(x,0,1)end
local function ease(x)x=clamp01(x)return x*x*(3-2*x)end
local function snap(x)x=clamp01(x)return 1-(1-x)^3 end
local ends={0.867,2.2,3.733,6.633,8.0,9.4,12.0,18.4,1e9}
local current
G.introFade(intro)
local start=os.clock()
if music then
music:Play()
while RUN.on and not skip and music.TimePosition<=0 and os.clock()-start<3 do
C.touch()
RunService.RenderStepped:Wait()
end
start=os.clock()-(music.TimePosition+SYNC)
else
start=os.clock()
end
local t,tick30=0,-1
while RUN.on and not skip do
local now=os.clock()
if music and music.IsPlaying and music.TimePosition>0 then
local drift=(music.TimePosition+SYNC)-(now-start)
if math.abs(drift)>0.2 then start=start-drift else start=start-drift*0.08 end
end
t=math.max(t,now-start)
if t>=20.2 then break end
C.touch()
local frame30=math.floor(t*30)
if frame30==tick30 then
RunService.RenderStepped:Wait()
continue
end
tick30=frame30
local n=1
while t>=ends[n]do n=n+1 end
if n~=current then
current=n
for i,g in ipairs(groups)do g.Visible=i==n or(i==7 and n==8 and t<13)end
end
if n==1 then
local pick
for _,o in ipairs(OPEN)do if t>=o[1]then pick=o[2]end end
for _,shot in ipairs({shotA,shotB,shotC,shotD,shotE})do shot.Visible=shot==pick end
elseif n==2 then
local k=(t-0.867)/1.333
local out=snap(k*3)
for _,r in ipairs(rays)do
local mid=r.len*out/2+k*0.03
r.f.Position=fs(0.36+math.cos(r.a)*mid/1.28,0.52+math.sin(r.a)*mid)
r.f.Size=fp(S*r.len*out,r.f.Size.Y.Offset)
end
local slide=ease((k-0.8)/0.2)*0.1
local flip=0.12+0.88*snap((t-0.867)/0.12)
burstPawn.Position=fs(0.49+slide,0.54-0.02*snap(k*2))
burstPawn.Size=fp(S*0.44*flip,S*0.44)
streak.Visible=t<0.95
local shine=0
for _,b in ipairs({0.867,1.37,1.73})do if t>=b then shine=math.exp(-(t-b)*8)end end
flash.BackgroundTransparency=1-shine*(t<1.2 and 0.55 or 0.22)
if splashImg then
local open=0.62+0.38*snap((t-0.867)/0.22)+0.06*k+0.025*shine
splashImg.Size=fs(open,open)
local wide=S*(1.1+0.18*shine+0.02*math.sin(t*37))
glowImg.Size=fp(wide,wide)
glowImg.ImageTransparency=0.06+0.06*math.sin(t*23)*(1-shine)
end
for i,tag in ipairs(tags)do
local step=math.floor(t*12)
tag.f.Visible=t>1.0+i*0.07 and(i+step)%6~=0
tag.f.Position=fs(tag.x+((i*13+step)%5-2)*0.004,tag.y)
end
g2.Position=fs(0.85*clamp01((t-1.93)/0.27)^2,0)
burstKnight.Position=fs(0.9-0.05*ease(k)+slide,0.86-0.08*ease(k))
elseif n==3 then
local u=t-2.2
for i,l in ipairs(lines)do
local chars=math.floor((u-i*0.028)*260)
l.Visible=chars>0
l.MaxVisibleGraphemes=math.clamp(chars,0,#l.Text)
end
smear(t)
elseif n==4 then
local style="flat"
for _,c in ipairs(CUTS)do if t>=c[1]then style=c[2]end end
local step=math.floor(t*15)
if style .. step~=shown then shown=style .. step restyle(style,step)end
if style=="flat" then
local k=clamp01((t-3.733)/0.067)
flat.Size=fp(S*(1.5-0.5*k),S*(0.45+0.2*k))
end
elseif n==5 then
local u=math.max(t-6.73,0)
local y=1.3-0.56*snap(u/0.8)
riseKing.Visible=t>=6.73
riseKing.Position=fs(0.5-0.01*u,y)
riseKing.Rotation=-4+12*ease(u/1.2)
local lean=math.rad(riseKing.Rotation)
for i,f in ipairs(tail)do
f.Visible=riseKing.Visible
f.Position=fs(0.5-0.01*u-math.sin(lean)*i*0.022+math.sin(t*9+i*0.7)*0.006,
y+0.14+i*0.022)
f.Size=fp(S*(0.1+i*0.006),S*0.026)
f.Rotation=riseKing.Rotation
f.BackgroundColor3=Color3.fromHSV((i*0.055-t*0.9)%1,1,1)
end
kingTag.Visible=riseKing.Visible
kingTag.Position=fs(0.6,y)
if tick30%4==0 then kingTag.Text="x " .. math.floor(893+u*40).. "  y " .. math.floor(y*1440)end
for _,h in ipairs(hands)do
h.f.Visible=t>=h.at
local k=snap((t-h.at)/0.5)
local g=ease((t-h.at-0.25)/0.6)
local side=h.x<0.5 and-1 or 1
local x=h.x+side*0.2*(1-k)-side*0.09*g
local hy=h.y+(0.68-h.y)*0.22*g
h.f.Position=fs(x,hy)
h.scale.Scale=0.82+0.18*k+0.08*g
if h.f.Visible then h.pose(g)end
if tick30%4==0 then h.tag.Text="x: " .. math.floor(x*1900).. "  y: " .. math.floor(hy*1400)end
end
local step=math.floor(t*8)
if step~=C.grainStep then
C.grainStep=step
for i,g in ipairs(grain)do
local v=110+(i*53+step*97)%140
g.BackgroundColor3=rgb(v,v,v+5)
end
end
elseif n==6 then
local u=t-8.0
local focus=ease((t-8.1)/0.9)
for i,g in ipairs(ghosts)do
local dx,dy=(i<=2 and-1 or 1),(i%2==0 and-1 or 1)
g.Position=fs(0.54+dx*0.022*(1-focus),0.38+dy*0.02*(1-focus))
g.Visible=focus<0.98
end
for _,p in ipairs(sharpParts)do p.BackgroundTransparency=1-focus end
local k=ease(u/1.4)
local rot,x,y=24-6*k,0.22+0.03*k,0.8+0.04*k
local soft=ease((t-8.53)/0.35)
bigKing.Rotation,bigKing.Position=rot,fs(x,y)
bigAlpha(soft)
for i,f in ipairs(softKings)do
local dx,dy=(i<=2 and-1 or 1),(i%2==0 and-1 or 1)
f.Visible=soft>0.05
f.Rotation=rot
f.Position=fs(x+dx*0.012*soft,y+dy*0.012*soft)
end
end
if n==7 or(n==8 and t<13)then
for i,a in ipairs(army)do
a.f.Visible=t>=a.at
local pop=snap((t-a.at)/0.16)
local blast=ease((t-12.1)/0.8)
local side=a.x<0.5 and-1 or 1
a.f.Position=fs(a.x+side*blast*0.7,0.74-a.h/2+(1-pop)*0.03-blast*(0.2+i%3*0.12))
a.f.Size=fp(S*a.h*(0.85+0.15*pop),S*a.h*(0.85+0.15*pop))
a.f.Rotation=side*blast*260
end
end
if n==8 then
local u=t-12.0
local k=ease(u/0.9)
for i,h in ipairs(halo)do h.BackgroundTransparency=1-k*(0.085+math.sin(t*5+i)*0.02)end
for i,r in ipairs(rings)do
local p=(u*0.8+i/3)%1
r.f.Size=fp(S*(0.3+p*0.9),S*(0.3+p*0.9))
r.s.Transparency=1-k*(1-p)*0.85
end
for _,s in ipairs(streaks)do
local p=(u*s.speed+s.ph)%1
s.f.Position=fs(s.x+math.sin(t*2+s.ph*9)*0.012,1.15-p*1.3)
s.f.BackgroundTransparency=1-k*math.sin(p*math.pi)
end
for i,o in ipairs(orbit)do
local ang=u*1.1+i*math.pi/3
local depth=math.sin(ang)
o.f.Position=fs(0.5+math.cos(ang)*0.38,0.48+depth*0.1)
o.f.Size=fp(S*(0.11+0.03*depth),S*(0.11+0.03*depth))
o.a(1-k*(0.65+0.35*depth))
end
local line=math.floor((u-1)/1.3)+1
if line>=1 then
line=math.min(line,#MOCKS)
local lt=u-1-(line-1)*1.3
if quote.Text~=MOCKS[line]then
quote.Text=MOCKS[line]
C.pose(POSES[line])
end
quote.MaxVisibleGraphemes=math.floor(lt*45)
if lt*45<#MOCKS[line]then
local tick=math.floor(t*14)
if tick%2==0 and tick~=C.mateTick then C.mateTick=tick C.blip(POSES[line])end
end
end
local lt=math.max(u-1,0)%1.3
local bounce=u>1 and math.exp(-lt*8)or 0
local z=S*0.4*(0.6+0.4*snap(u/0.7))*(1+0.12*ease((u-1)/5)+0.07*bounce)
U.root.Visible=u>0.1
U.root.AnchorPoint=Vector2.new(0.5,0.5)
U.root.Position=fs(0.5,0.48+math.sin(t*1.8)*0.01+(1-snap(u/0.8))*0.5-bounce*0.025)
U.img.Size=fp(z,z)
U.img.Rotation=-6*k+math.sin(t*1.3)*3
for _,h in ipairs(D.hands)do
if h.sx>0 then
h.bx,h.by=0.95+math.sin(t*9)*0.04,0.55
else
h.bx,h.by=-0.04,0.95
end
end
elseif n==9 then
local u=t-18.4
U.root.Position=fs(0.82,0.55)
local z=S*0.26
U.img.Size,U.img.Rotation=fp(z,z),math.sin(t*6)*4
if C.cur~="laugh" and C.cur~="pout" then C.pose(playerWon and "pout" or "laugh")end
local wobble=math.sin(u*22)*7*clamp01(1-u/0.5)
local fall=clamp01((u-0.45)/0.6)^2
local ang=math.rad(wobble+90*fall)
local half=S*0.2
fallKing.Rotation=math.deg(ang)
fallKing.Position=new2(0.5,math.sin(ang)*half,0.78,-math.cos(ang)*half)
for i,d in ipairs(dust)do
local k=clamp01((u-1.05)/0.6)
local a=i/#dust*math.pi
d.Visible=k>0 and k<1
d.Position=fs(0.62+math.cos(a)*0.3*snap(k),0.78-math.sin(a)*(0.08+i%4*0.03)*snap(k))
d.BackgroundTransparency=k
end
local shake=u>1.05 and math.exp(-(u-1.05)*8)or 0
stage.Position=new2(0.5,math.sin(t*70)*12*shake,0.5,math.cos(t*55)*9*shake)
end
RunService.RenderStepped:Wait()
end
local function sweep(closing)
local began=os.clock()
while RUN.on do
local e=os.clock()-began
for _,tile in ipairs(tiles)do
local k=ease((e-tile.d*0.42)/0.28)
if not closing then k=1-k end
tile.f.Size=new2(k/12,k>0 and 1 or 0,k/8,k>0 and 1 or 0)
tile.f.Rotation=(1-k)*90
end
if e>=0.72 then break end
RunService.RenderStepped:Wait()
end
end
sweep(true)
U.root.Visible,gui.Enabled=false,false
if not skip then
local path={{0.08,0.82},{0.28,0.7},{0.36,0.34},{0.56,0.22},{0.5,0.3}}
local side=view.Y*0.16
hopper.Visible,hopper.Size=true,fp(side,side)
for i=1,#path-1 do
local a,b,began=path[i],path[i+1],os.clock()
while RUN.on do
local k=clamp01((os.clock()-began)/0.22)
local e=ease(k)
hopper.Position=fs(a[1]+(b[1]-a[1])*e,a[2]+(b[2]-a[2])*e-math.sin(k*math.pi)*0.14)
if k>=1 then break end
RunService.RenderStepped:Wait()
end
end
score.Visible=true
local began=os.clock()
while RUN.on do
local e=os.clock()-began
scoreScale.Scale=1+2*(1-snap(e/0.25))
score.Rotation=-8*snap(e/0.25)
if e>=0.9 then break end
RunService.RenderStepped:Wait()
end
end
score.Visible,hopper.Visible=false,false
restore()
sweep(false)
end)
if not ok then warn("[Capri] checkmate scene: " .. tostring(err))end
if music then music:Destroy()end
if gui then gui:Destroy()end
if wipe then wipe:Destroy()end
if intro then intro:Destroy()end
restore()
C.locked=false
end
C.checkmate=G.checkmate
task.delay(3,function()
while RUN.on and not C.introDone do task.wait(0.5)end
if not RUN.on then return end
pcall(G.mateSong)
local ok,art=pcall(G.mateArt)
if ok and type(art)=="table" then
local images={}
for _,v in pairs(art)do
if type(v)=="string" then
local img=Instance.new("ImageLabel")
img.Image=v
images[#images+1]=img
end
end
pcall(function()game:GetService("ContentProvider"):PreloadAsync(images)end)
end
end)
function G.stringsSong()
if not(writefile and isfile and readfile and getcustomasset)then return nil end
local ok,id=pcall(function()
local file="capri_strings_song_v3.ogg"
if not isfile(file)or#readfile(file)~=50482 then
local SONG= [==[
T2dnUwACAAAAAAAAAAAAAAAAAAAAAFjJCl0BHgF2b3JiaXMAAAAAAYA+AAD/////gD4AAP////+qAU9nZ1MAAAAAAAAAAAAAAAAAAAEAAACJmqbgDjD/////
//////////+aA3ZvcmJpcwYAAABmZm1wZWcBAAAAFgAAAGVuY29kZXI9TGF2YyBsaWJ2b3JiaXMBBXZvcmJpcyJCQ1YBAAgAAIAgChnGgNCQVQAAEAAAQohG
xlCnlASXgoUQR8RQh5DzUGrpIHhKYcmY9BRrEEII33vPvffeeyA0ZBUAAAQAQBgFDmLgMQlCCKEYxQlRnCkIQghhOQmWch46CUL3IIQQLufecu699x4IDVkF
AAACADAIIYQQQgghhBBCCimlFFKKKaaYYsoxxxxzzDHIIIMMOuikk04yqaSTjjLJqKPUWkotxRRTbLnFWGutNefca1DKGGOMMcYYY4wxxhhjjDHGCEJDVgEA
IAAAhEEGGWQQQgghhRRSiimmHHPMMceA0JBVAAAgAIAAAAAAR5EUyZEcyZEkSbIkS9Ikz/Isz/IsTxM1UVNFVXVV27V925d923d12bd92XZ1WZdlWXdtW5d1
V9d1Xdd1Xdd1Xdd1Xdd1Xdd1IDRkFQAgAQCgIzmOIzmOIzmSIymSAoSGrAIAZAAABADgKI7iOJIjOZZjSZakSZrlWZ7laZ4maqIHhIasAgAAAQAEAAAAAACg
KIriKI4jSZalaZrnqZ4oiqaqqqJpqqqqmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmkBoyCoAQAIAQMdxHMdRHMdxHMmRJAkIDVkFAMgAAAgA
wFAUR5Ecy7EkzdIsz/I00TM9V5RN3dRVGwgNWQUAAAIACAAAAAAAwPEcz/EcT/Ikz/Icz/EkT9I0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0
TdM0TdM0TdOA0JBVAAACAAAgiEKGMSA0ZBUAAAQAgBCikTHUKSXBpWAhxBEx1CHkPJRaOgieUlgyJj3FGoQQwvfec++99x4IDVkFAAABABBGgYMYeEyCEEIo
RnFCFGcKghBCWE6CpZyHToLQPQghhMu5t5x7770HQkNWAQCAAAAMQgghhBBCCCGEkEJKKYWUYooppphyzDHHHHMMMsgggw466aSTTCrppKNMMuootZZSSzHF
FFtuMdZaa8059xqUMsYYY4wxxhhjjDHGGGOMMYLQkFUAAAgAAGGQQQYZhBBCSCGFlGKKKcccc8wxIDRkFQAACAAgAAAAwFEkRXIkR3IkSZIsyZI0ybM8y7M8
y9NETdRUUVVd1XZt3/Zl3/ZdXfZtX7ZdXdZlWdZd29Zl3dV1Xdd1Xdd1Xdd1Xdd1Xdd1HQgNWQUASAAA6EiO40iO40iO5EiKpAChIasAABkAAAEAOIqjOI7k
SI7lWJIlaZJmeZZneZqniZroAaEhqwAAQAAAAQAAAAAAKIqiOIrjSJJlaZrmeaoniqKpqqpomqqqqqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZp
miYQGrIKAJAAANBxHMdxFMdxHEdyJEkCQkNWAQAyAAACADAUxVEkx3IsSbM0y7M8TfRMzxVlUzd11QZCQ1YBAIAAAAIAAAAAAHA8x3M8x5M8ybM8x3M8yZM0
TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0IDRkJQAABACAIMe0gyQJhKCC5BnEHMSkGYWgguQ6BiXF5CGnoGLkOcmYQeSC0kWm
IggNWREARAEAAMYgxhBzyDknpZMUOeekdFIaCKGljlJnqbRaYswoldpSrQ2EjlJILaNUYi2tdtRKrSW2AgAAAhwAAAIshEJDVgQAUQAAhDFIKaQUYow5yBxE
jDHoGGSGMQYhc05BxxyFVCoHHXVQUsMYc45BqKCDVDpHlYNQUkedAACAAAcAgAALodCQFQFAnACAQZI0zdI0z7M0z/M8UVRVTxRV1RI90/RMU1U901RVUzVl
V1RNWbY80TQ901RVzzRVVTRV2TVN1XU9VbVl01V1WXRV3XZt2bddWRZuT1VlW1RdWzdVV9ZVWbZ9V7ZtXxJFVRVV1XU9VXVd1XV123RdXfdUVXZN15Vl03Vt
2XVlW1dlWfg1VZVl03Vt2XRd2XZlV7dVWdZt0XV9XZVl4Tdl2fdlW9d9WbeVYXRd21dlWfdNWRZ+2ZaF3dV1X5hEUVU9VZVdUVVd13RdW1dd17Y11ZRd03Vt
2VRdWVZlWfddV9Z1TVVl2ZRl2zZdV5ZVWfZ1V5Z1W3RdXTdlWfhVV9Z1V7eNY7ZtXxhdV/dNWdZ9VZZ1X9Z1YZh129c1VdV9U3Z94XRlXdh93xhmXReOz3V9
X5Vt4Vhl2fh14ReWW9eF33NdX1dt2RhW2TaG3feNYfZ941h12xhmWze6uk4YfmE4bt84qrYtdHVbWF7dNurGT7iN36ipqq+brmv8piz7uqzbwnD7vnJ8ruv7
qiwbvyrbwm/runLsvk/5XNcXVlkWhtWWhWHWdWHZhWGp2royvLpvHK+tK8PtC43fV4aqbRvLq9vCMPu28NvCbxy7sTMGAAAMOAAABJhQBgoNWREAxAkAWCTJ
8yzLEkXLskRRNEVVFUVRVS1NM01N80xT0zzTNE1TdUXTVF1L00xT8zTT1DzNNE3VdFXTNGVTNE3XNVXTdkVVlWXVlWVZdV1dFk3TlUXVdGXTVF1ZdV1XVl1X
liVNM03N80xT8zzTNFXTlU1TdV3L81RT80TT9URRVVVTVV1TVWVX8zxT9URPNT1RVFXTNWXVVFVZNlXTlk1TlWXTVW3ZVWVXll3Ztk1VlWVTNV3ZdF3Xdl3X
dl3ZFXZJ00xT8zzT1DxPNU1TdV1TVV3Z8jzV9ERRVTVPNFVVVV3XNFVXtjzPVD1RVFVN1FTTdF1ZVlVTVkXVtGVVVXXZNFVZdmXZtl3VdWVTVV3ZVF1ZNlVT
dl1XtrmyKqueacqyqaq2bKqq7Mq2beuu6+q2qJqya5qqbKuqqruya+u+LMu2LKqq65quKsumqsq2LMu6Lsu2sKuua9um6sq6K8t0WbVd3/Ztuuq6tq/Krq+7
smzrru3qsm7bvu+ZpiybqinbpqrKsiy7tm3Lsi+Mpunapqvasqm6su26rq7LsmzbomnKsqm6rm2qpizLsmz7sizbturKuuzasu27rizbsm0Lu+wKs6+6sq27
sm0Lq6vatuzbPltXdVUAAMCAAwBAgAlloNCQlQBAFAAAYAxjjEFolHLOOQiNUs45ByFzDkIIqWTOQQihpMw5CKWklDkHoZSUQgilpNRaCKGUlForAACgwAEA
IMAGTYnFAQoNWQkApAIAGBxH00zTdWXZGBbLEkVVlWXbNobFskRRVWXZtoVjE0VVlWXb1nU0UVRVWbZt3VeOU1Vl2bZ9XTgyVVWWbVvXfSNVlm1b14WhkirL
tm3rvlFJtm1dN4bjqCTbtu77vnEs8YWhsCyV8JVfOCqBAADwBAcAoAIbVkc4KRoLLDRkJQCQAQAAGKSUUUopo5RSSinGlFKMCQAAGHAAAAgwoQwUGrIiAIgC
AACcc84555xzzjnnnHPOOeecc8455xhjjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYY4wxxgQA7EQ4AOxEWAiFhqwEAMIBAACEFIKSUimllBI556SUUkoppZTI
QQillFJKKaVE0kkppZRSSimlcVBKKaWUUkopoZRSSimllFJKCaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRS
SimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSgEAJg8OAFAJNs6wknRWOBpcaMhKACA3AABQijnGJJSQSkglhBBK5RiEzkkJKbVWQgqthAo6aJ2jkFJL
rZWUSkmZhBBCKKGEUlopJbVSMgihhFBKCCGlUkoJoWVQQgollJRSSS20VErJIIRQWgmpldRaCiWVlEEpqYSSUiqttZRKSq2D0lIprbXWSkohlZZSB6WkllIp
pbUWSmuttU5SKS2k1lJrrZVWSimdpZRKSa21llprKaVWQimttNJaKSW11lJrLZXUWkutpdZSa62l1kopJaWWWmuttZZaKim1lEIppZWSQmqppdZKKi2E0FJJ
pZVWWmsppZRKKCWVlFoqqbWWUmilhdJKSSWllkoqKaXUUiqhlBJSKqGV1FJrqaWWSiottdRSK6mUlkpKqRQAAHTgAAAQYESlhdhpxpVH4IhChgkoAAAQBAAY
iJCZQKAACgxkAMABQoIUAFBYYChd6IIQIkgXQRYPXDhx44kbTujQBgAYiJCZAKEYIiRkA8AERYV0ALC4wChd6IIQIkgXQRYPXDhx44kbTujQAgEAAAAAoAEA
HwAABwYQEdFchsYGR4fHB0iICAAAAAAAAAAAAAAAgE9nZ1MAAAA+AAAAAAAAAAAAAAIAAABA64vUIAEBAQFMUFVQTktKSU1OU01UUVBPSUhOSUxJTExSSUZS
AAAAAF6HO71alSSCaLVQxROgZMjC1pX86Jezu8U/3bLQP5M/Rouvak3+JsT+JtZgHKcWGHzrAoUFeNgK/Y3hqgKmbAL+UApon2+VA46DCQC2radIfYwTbcIZ
lVYi8JJczqbq/3+6TlP/9E9H6xWb8YEARmp1WMetx7g2LzkGNcgmPle+ONOC6/ChqdMYg5MKK30AC5NaHRzZp+R8Re6nBaKt+4wzadPWKeIzE90GCDNuJgvv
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]==]
local A="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local V={}
for i=1,64 do V[A:byte(i)]=i-1 end
local out,acc,bits={},0,0
for i=1,#SONG do
local v=V[SONG:byte(i)]
if v then
acc,bits=acc*64+v,bits+6
if bits>=8 then
bits-=8
local div=2^bits
out[#out+1]=string.char(math.floor(acc/div))
acc=acc%div
end
end
if i%20000==0 then task.wait()end
end
writefile(file,table.concat(out))
end
return getcustomasset(file)
end)
return ok and id or nil
end
G.YOU_HEAD={{0.297,0.107,0.407,0.027,0},{0.216,0.134,0.569,0.027,0},{0.189,0.161,0.650,0.027,0},{0.161,0.188,0.705,0.027,0},{0.134,0.216,0.732,0.027,0},{0.107,0.242,0.786,0.027,0},{0.107,0.270,0.813,0.027,0},{0.080,0.297,0.840,0.325,0},{0.107,0.622,0.813,0.054,0},{0.107,0.676,0.786,0.027,0},{0.134,0.703,0.732,0.027,0},{0.161,0.730,0.678,0.027,0},{0.189,0.758,0.623,0.027,0},{0.242,0.784,0.515,0.027,0},{0.270,0.812,0.461,0.027,0},{0.324,0.839,0.352,0.027,0},{0.405,0.866,0.217,0.027,0},{0.297,0.107,0.407,0.027,1},{0.676,0.134,0.108,0.027,1},{0.216,0.134,0.109,0.027,1},{0.189,0.161,0.054,0.027,1},{0.758,0.161,0.081,0.027,1},{0.161,0.188,0.054,0.027,1},{0.812,0.188,0.054,0.027,1},{0.134,0.216,0.054,0.027,1},{0.839,0.216,0.027,0.027,1},{0.839,0.242,0.054,0.027,1},{0.107,0.242,0.054,0.027,1},{0.107,0.270,0.027,0.027,1},{0.866,0.270,0.054,0.027,1},{0.080,0.297,0.054,0.027,1},{0.080,0.324,0.027,0.271,1},{0.080,0.595,0.054,0.027,1},{0.893,0.297,0.027,0.352,1},{0.107,0.622,0.027,0.054,1},{0.866,0.649,0.054,0.027,1},{0.107,0.676,0.054,0.027,1},{0.839,0.676,0.054,0.027,1},{0.812,0.703,0.054,0.027,1},{0.134,0.703,0.054,0.027,1},{0.161,0.730,0.054,0.027,1},{0.784,0.730,0.054,0.027,1},{0.731,0.758,0.081,0.027,1},{0.189,0.758,0.081,0.027,1},{0.242,0.784,0.054,0.027,1},{0.703,0.784,0.054,0.027,1},{0.649,0.812,0.082,0.027,1},{0.270,0.812,0.081,0.027,1},{0.324,0.839,0.108,0.027,1},{0.595,0.839,0.081,0.027,1},{0.405,0.866,0.217,0.027,1}}
G.YOU_HANDS={{{0.273,0.001,0.453,0.091,0},{0.182,0.092,0.727,0.091,0},{0.091,0.184,0.818,0.091,0},{0.000,0.275,1.000,0.453,0},{0.000,0.728,0.909,0.091,0},{0.091,0.819,0.818,0.091,0},{0.365,0.910,0.453,0.089,0},{0.273,0.001,0.453,0.091,1},{0.182,0.092,0.182,0.091,1},{0.635,0.092,0.273,0.091,1},{0.091,0.184,0.182,0.091,1},{0.818,0.184,0.091,0.091,1},{0.818,0.275,0.182,0.091,1},{0.000,0.275,0.182,0.091,1},{0.909,0.366,0.091,0.271,1},{0.000,0.366,0.091,0.362,1},{0.818,0.637,0.182,0.091,1},{0.818,0.728,0.091,0.091,1},{0.000,0.728,0.182,0.091,1},{0.091,0.819,0.365,0.091,1},{0.727,0.819,0.182,0.091,1},{0.365,0.910,0.453,0.089,1}},
{{0.416,0.000,0.251,0.084,0},{0.168,0.084,0.664,0.084,0},{0.085,0.167,0.831,0.167,0},{0.001,0.334,0.998,0.332,0},{0.001,0.666,0.914,0.167,0},{0.001,0.833,0.831,0.084,0},{0.085,0.916,0.666,0.084,0},{0.416,0.000,0.251,0.084,1},{0.584,0.084,0.248,0.084,1},{0.168,0.084,0.332,0.084,1},{0.751,0.167,0.165,0.084,1},{0.085,0.167,0.167,0.084,1},{0.832,0.251,0.084,0.084,1},{0.085,0.251,0.084,0.084,1},{0.001,0.334,0.167,0.084,1},{0.832,0.334,0.167,0.084,1},{0.915,0.418,0.084,0.165,1},{0.832,0.582,0.167,0.084,1},{0.832,0.666,0.084,0.084,1},{0.001,0.418,0.084,0.415,1},{0.751,0.749,0.165,0.084,1},{0.001,0.833,0.167,0.084,1},{0.667,0.833,0.165,0.084,1},{0.085,0.916,0.666,0.084,1}}}
function G.stringsIntro()
local cam=workspace.CurrentCamera
if not cam then return nil end
local rgb,fs,fp=Color3.fromRGB,UDim2.fromScale,UDim2.fromOffset
local white,black=rgb(255,255,255),rgb(0,0,0)
local oldType,oldCF,oldFov=cam.CameraType,cam.CFrame,cam.FieldOfView
local who=game:GetService("Players").LocalPlayer.Character
local head=who and who:FindFirstChild("Head")
local gui=mk("ScreenGui",{Name="CapriStringsIntro",DisplayOrder=62,IgnoreGuiInset=true,ResetOnSpawn=false},espContainer.Parent)
local tint
local ok,err=pcall(function()
local skip=false
local veil=mk("TextButton",{Size=fs(1,1),BackgroundColor3=black,BackgroundTransparency=1,BorderSizePixel=0,Text="",AutoButtonColor=false},gui)
veil.MouseButton1Click:Connect(function()skip=true end)
local view=cam.ViewportSize
local S=math.min(view.X,view.Y)
local function box(w,h,col,z)
return mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Size=fp(w,h),BackgroundColor3=col,BorderSizePixel=0,ZIndex=z},veil)
end
local function ease(x)x=math.clamp(x,0,1)return x*x*(3-2*x)end
local tiles={}
for c=0,11 do
for r=0,1 do
local f=box(view.X/12+1,S*0.06,(c+r)%2==0 and rgb(190,190,190)or rgb(40,40,44),2)
tiles[#tiles+1]={f=f,x=(c+0.5)/12,r=r,d=c*0.04}
end
end
local hands,lines={},{}
for i=1,2 do
local h=box(S*0.13,S*0.13,rgb(95,95,98),6)
mk("UIStroke",{Color=rgb(215,215,215),Thickness=3},h)
local core=box(S*0.045,S*0.045,rgb(170,170,170),7)
core.Parent,core.Position=h,fs(0.5,0.5)
hands[i]=h
end
for i=1,8 do lines[i]=box(0,0,white,5)end
local function line(f,a,b)
local d=b-a
f.Position=fp((a.X+b.X)/2,(a.Y+b.Y)/2)
f.Size=fp(d.Magnitude,math.max(2,S/300))
f.Rotation=math.deg(math.atan2(d.Y,d.X))
end
local bars={box(view.X,0,black,10),box(view.X,0,black,10)}
bars[1].AnchorPoint,bars[1].Position=Vector2.new(0.5,0),fs(0.5,0)
bars[2].AnchorPoint,bars[2].Position=Vector2.new(0.5,1),fs(0.5,1)
local title=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.2),Size=fs(0.8,0.13),BackgroundTransparency=1,
Text="CHECKMATE",TextColor3=white,TextStrokeTransparency=1,TextScaled=true,Font=Enum.Font.Arcade,TextTransparency=1,ZIndex=11},veil)
local sub=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.8),Size=fs(0.8,0.055),BackgroundTransparency=1,
Text="",TextColor3=white,TextStrokeTransparency=0,TextScaled=true,Font=Enum.Font.Arcade,ZIndex=11},veil)
tint=mk("ColorCorrectionEffect",{Name="CapriStringsTint"},game:GetService("Lighting"))
local goal=oldCF
if head then
local look=head.CFrame.LookVector
look=Vector3.new(look.X,0,look.Z)
look=look.Magnitude>0.1 and look.Unit or Vector3.new(0,0,-1)
goal=CFrame.lookAt(head.Position+look*7+Vector3.new(0,0.4,0),head.Position)
cam.CameraType=Enum.CameraType.Scriptable
end
local words="somebody's pulling my strings"
local began=os.clock()
local stamp=C.camStamp
while RUN.on and not skip and C.camStamp==stamp do
local t=os.clock()-began
if t>=4 then break end
local a,b,c=ease((t-0.2)/0.25),ease((t-1.3)/0.25),ease((t-2.4)/0.25)
local zoom=(a+b+c)/3
if head then cam.CFrame=oldCF:Lerp(goal,ease(t/1.4))end
cam.FieldOfView=oldFov+(22-oldFov)*zoom-ease((t-3)/1)*6
local jolt=0
for _,at in ipairs({0.2,1.3,2.4})do
if t>=at then jolt=math.max(jolt,1-(t-at)/0.35)end
end
tint.Saturation=-ease(t/1.2)
tint.Contrast=0.25*zoom
tint.Brightness=jolt*0.18
local at=Vector2.new(view.X/2,view.Y/2)
if head then
local p=cam:WorldToViewportPoint(head.Position)
if p.Z>0 then at=Vector2.new(p.X,p.Y)end
end
local drop=ease(t/1)
for i,h in ipairs(hands)do
local side=i==1 and-1 or 1
local pos=Vector2.new(view.X/2+side*S*0.32,-S*0.15+S*0.27*drop-jolt*S*0.05+math.sin(t*4+i*3)*S*0.008)
h.Position,h.Rotation=fp(pos.X,pos.Y),side*(10+jolt*14)
for j=1,4 do
local from=pos+Vector2.new((j-2.5)*S*0.028,S*0.06)
local to=at+Vector2.new(side*S*(0.015+j*0.022),(j-2)*S*0.045)
line(lines[(i-1)*4+j],from,from:Lerp(to,ease((t-0.15*j)/0.7)))
end
end
for _,q in ipairs(tiles)do
local rise=ease((t-q.d)/0.6)
q.f.Position=fp(q.x*view.X,view.Y*(1.1-0.1*rise)-(1-q.r)*S*0.06-view.Y*0.06*rise)
end
for _,bar in ipairs(bars)do bar.Size=fp(view.X,view.Y*(0.06+0.08*zoom)*ease(t/0.5))end
title.TextTransparency=1-ease((t-2.4)/0.15)
title.TextStrokeTransparency=title.TextTransparency
title.Rotation=math.sin(t*40)*jolt*3
sub.Text=string.sub(words,1,math.floor(math.clamp((t-0.6)*18,0,#words)))
veil.BackgroundTransparency=1-ease((t-3.35)/0.55)
for _,o in ipairs(veil:GetDescendants())do
if o:IsA("Frame")and o.ZIndex<10 then o.Visible=t<3.75 end
end
RunService.RenderStepped:Wait()
end
veil.BackgroundTransparency=0
end)
cam.CameraType,cam.CFrame,cam.FieldOfView=oldType,oldCF,oldFov
if tint then tint:Destroy()end
if not ok then warn("[Capri] strings intro: "..tostring(err))gui:Destroy()return nil end
return gui
end
function G.strings(you)
if C.locked or C.inScene or not(U.gui and C.on)then return end
C.locked,C.inScene=true,true
local wasRoot,boardOpen=U.root.Visible,panel~=nil and panel.Visible
local gui,music,rf
local ok,err=pcall(function()
local rgb,fs,fp=Color3.fromRGB,UDim2.fromScale,UDim2.fromOffset
local black,white=rgb(0,0,0),rgb(255,255,255)
local function clamp01(x)return math.clamp(x,0,1)end
local function ease(x)x=clamp01(x)return x*x*(3-2*x)end
local skip=false
gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=61,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local back=mk("TextButton",{Size=fs(1,1),BackgroundColor3=black,BorderSizePixel=0,
Text="",AutoButtonColor=false},gui)
back.MouseButton1Click:Connect(function()skip=true end)
local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
local S=math.floor(math.min(view.X,view.Y))
local stage=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),
Size=fp(S,S),BackgroundColor3=black,BorderSizePixel=0,ClipsDescendants=true},back)
local function box(par,x,y,w,h,col,z,round,rot)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(x,y),Size=fs(w,h),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=z or 1,Rotation=rot or 0},par)
if round then mk("UICorner",{CornerRadius=UDim.new(round,0)},f)end
return f
end
local function word(par,str,x,y,w,h,col,z,rot)
return mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(x,y),Size=fs(w,h),
BackgroundTransparency=1,Text=str,TextColor3=col,TextScaled=true,
Font=Enum.Font.Arcade,ZIndex=z or 1,Rotation=rot or 0},par)
end
local function line(f,ax,ay,bx,by)
local dx,dy=(bx-ax)*S,(by-ay)*S
f.Position=fs((ax+bx)/2,(ay+by)/2)
f.Size=fp(math.sqrt(dx*dx+dy*dy),math.max(2,S/260))
f.Rotation=math.deg(math.atan2(dy,dx))
end
local function scene(col)
local f=mk("Frame",{Size=fs(1,1),BackgroundColor3=col,BorderSizePixel=0,
Visible=false,ClipsDescendants=true},stage)
return f
end
local YOU_HEAD,YOU_HANDS=G.YOU_HEAD,G.YOU_HANDS
local function blocks_of(f,data)
for _,r in ipairs(data)do
local b=box(f,r[1]+r[3]/2,r[2]+r[4]/2,r[3]+0.002,r[4]+0.002,
r[5]==1 and black or white,r[5]==1 and 3 or 2)
b.Name="px"
end
end
local function holder(par,z)
return mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Size=fs(0.4,0.4),ZIndex=z},par)
end
local function capri(par,l,r,mouth,z,mood)
if you then
local f=holder(par,z or 4)
blocks_of(f,YOU_HEAD)
for _,side in ipairs({-1,1})do
for i=0,4 do
box(f,0.5+side*(0.3-i*0.042),0.36+i*0.018,0.046,0.036,black,5)
end
end
local FONT={{"x.x","x.x",".x.",".x.",".x."},{"xxx","x.x","x.x","x.x","xxx"},{"x.x","x.x","x.x","x.x","xxx"}}
for n,letter in ipairs(FONT)do
for row,str in ipairs(letter)do
for c=1,3 do
if str:sub(c,c)=="x" then
box(f,0.335+(n-1)*0.12+(c-1)*0.03+0.015,0.495+(row-1)*0.022+0.011,0.03,0.022,black,5)
end
end
end
end
G.youMouth(mood or "flat",function(x,y,w,h,col,layer)box(f,x,y,w,h,col,layer)end)
local dark=box(f,0.5,0.36,0.74,0.34,black,10)
mk("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.3),
NumberSequenceKeypoint.new(0.6,0.55),NumberSequenceKeypoint.new(1,1)})},dark)
return f
end
local shut=l=="closed"
if shut then l,r="line","line" end
mouth="frown"
C.draw._strings={l=l,r=r,m=mouth}
D.set("_strings")
local head=D.root:Clone()
for _,o in ipairs(head:GetChildren())do
for _,h in ipairs(D.hands)do
if o:IsA("Frame")and o.Position==h.f.Position and o.ZIndex==h.f.ZIndex then o:Destroy()break end
end
end
head.AnchorPoint,head.Visible,head.ZIndex=Vector2.new(0.5,0.5),true,z or 4
local dark=box(head,0.5,0.43,0.76,0.26,black,10)
mk("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.25),
NumberSequenceKeypoint.new(0.6,0.55),NumberSequenceKeypoint.new(1,1)})},dark)
for _,side in ipairs({-1,1})do
local x=0.5+side*0.21
if shut then
box(head,x,0.5,0.21,0.17,rgb(14,10,22),11)
box(head,x,0.52,0.17,0.026,rgb(40,225,130),12)
end
end
do
for _,side in ipairs({-1,1})do
for i=0,5 do
local x=0.5+side*(0.335-i*0.043)
local y=0.31+math.floor((i+1)/2)*0.028
box(head,x,y,0.05,0.058,rgb(14,10,22),8)
box(head,x,y,0.046,0.034,rgb(255,255,255),9)
end
end
end
head.Parent=par
return head
end
local function hand(par,i,size,z)
if you then
local f=holder(par,z or 6)
f.Size=fs(size,size)
blocks_of(f,YOU_HANDS[i])
return f
end
local h=D.hands[i].f:Clone()
h.Size,h.ZIndex,h.Visible=fs(size,size),z or 6,true
h.Parent=par
return h
end
local function board(par,y,z)
for c=0,9 do
for r=0,2 do
box(par,0.05+c*0.1,y+r*0.07,0.1,0.07,(c+r)%2==0 and rgb(190,190,190)or rgb(60,60,60),z)
end
end
end
local anim={}
local function piece(par,n,x,y,size,z,rot)
local f=mk("ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(x,y),Size=fs(size,size),
BackgroundTransparency=1,Image=pieceImage(n)or "",ZIndex=z or 1,Rotation=rot or 0},par)
pcall(function()f.ResampleMode=Enum.ResamplerMode.Pixelated end)
if f.Image=="" then paint(f,n,math.floor(size*S),0,0)end
return f
end
local s1=scene(black)
local flag=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Size=fs(0.42,0.26),
BackgroundTransparency=1},s1)
for i=0,12 do
box(flag,0.5,(i+0.5)/13,1,1/13+0.004,i%2==0 and rgb(200,200,200)or rgb(80,80,80))
end
local canton=box(flag,0.2,7/26,0.4,7/13,rgb(45,45,55),2)
for r=0,3 do
for c=0,4 do word(canton,"★",0.1+c*0.2,0.14+r*0.24,0.18,0.24,white,3)end
end
local top={hand(s1,1,0.2),hand(s1,2,0.2)}
for _,h in ipairs(top)do
for _,o in ipairs(h:GetDescendants())do
if o:IsA("UIStroke")then o.Color=rgb(215,215,215)
elseif o:IsA("Frame")then o.BackgroundColor3=o.ZIndex==2 and rgb(170,170,170)or rgb(95,95,98)end
end
end
do
local beams,motes,curtain={},{},{}
for i=1,2 do
beams[i]=box(s1,i==1 and 0.2 or 0.8,0.35,0.17,1.3,white,0,nil,i==1 and-24 or 24)
beams[i].BackgroundTransparency=0.9
end
for side=0,1 do
for i=0,3 do
curtain[#curtain+1]={side=side,i=i,f=box(s1,0,0.5,0.045,1.1,i%2==0 and rgb(48,48,52)or rgb(26,26,30),1)}
end
end
for i,p in ipairs({{-6,0.14,0.64},{6,0.86,0.64},{-2,0.3,0.8},{2,0.7,0.8},{-4,0.5,0.74}})do
piece(s1,p[1],p[2],p[3],0.2,0).ImageTransparency=0.65
end
for c=0,11 do
for r=0,1 do
box(s1,(c+0.5)/12,0.93+r*0.06,1/12,0.06,(c+r)%2==0 and rgb(70,70,74)or rgb(22,22,24),1)
end
end
for i=1,26 do motes[i]=box(s1,0,0,0.008,0.008,rgb(200,200,205),1)end
anim[1]=function(u,t)
local open=ease(u/0.8)
for _,c in ipairs(curtain)do
local edge=0.48*(1-open)+0.02+c.i*0.04*(0.2+0.8*(1-open)*3)
c.f.Position=fs(c.side==0 and edge or 1-edge,0.5)
end
for i,b in ipairs(beams)do b.Rotation=(i==1 and-1 or 1)*(24+math.sin(t*2.2+i)*12)end
for i,m in ipairs(motes)do
m.Position=fs((i*0.381)%1+math.sin(t+i)*0.015,(i*0.618+t*(0.05+i%4*0.03))%1)
m.BackgroundTransparency=0.2+0.6*math.abs(math.sin(t*3+i))
end
end
end
local drops={}
for i=1,6 do drops[i]=box(s1,0,0,0,0,white,2)end
task.wait()
local s2=scene(rgb(18,18,20))
for i=0,11 do
piece(s2,-(i%6+1),0.12+(i%4)*0.26,0.14+math.floor(i/4)*0.3,0.2,1,(i%3-1)*8).ImageTransparency=0.55
end
local puppet=capri(s2,"closed","closed","flat",4)
local held={hand(s2,1,0.14),hand(s2,2,0.14)}
local strings={}
for i=1,8 do strings[i]=box(s2,0,0,0,0,white,i%2==0 and 3 or 5)end
task.wait()
local s3=scene(rgb(4,4,8))
for i=1,70 do
box(s3,(i*0.618)%1,(i*0.381+i*i*0.013)%1,0.004+(i%3)*0.002,0.004+(i%3)*0.002,
rgb(170,170,180),1,1)
end
local paper=scene(rgb(215,212,205))
paper.Parent,paper.Visible,paper.BackgroundTransparency=s3,true,1
local notes={}
for i=1,12 do
notes[i]=word(paper,({"RULES OF CHESS","1. e4 e5","En Passant","Qh5 Nc6"})[i%4+1],
0.18+(i%3)*0.32,0.07+i*0.075,0.3,0.05,rgb(50,50,50),2,(i%5-2)*3)
notes[i].TextTransparency=1
end
local globe=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),
BackgroundTransparency=1,ZIndex=3},s3)
do
local N,cells,marks,stars,rings=20,{},{},{},{}
local SEA,SEA2=rgb(232,236,242),rgb(206,214,228)
local USA,USA2=rgb(48,100,190),rgb(32,72,148)
local USSR,USSR2=rgb(208,34,40),rgb(150,20,34)
local function near(a,b)return math.abs((a-b+math.pi)%(math.pi*2)-math.pi)end
for cy=0,N-1 do
for cx=0,N-1 do
local x,y=(cx+0.5)/N*2-1,(cy+0.5)/N*2-1
local r=math.sqrt(x*x+y*y)
if r<=1 then
cells[#cells+1]={r=r,a=math.atan2(y,x),dark=r>0.86 or x+y>0.75,
f=box(globe,(cx+0.5)/N,(cy+0.5)/N,1/N+0.004,1/N+0.004,SEA,1)}
end
end
end
local function pixels(map,ink,r,a)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Size=fs(0.24,0.24),BackgroundTransparency=1,ZIndex=3},globe)
for row,str in ipairs(map)do
for col=1,#str do
local k=ink[str:sub(col,col)]
if k then box(f,(col-0.5)/#str,(row-0.5)/#map,1/#str+0.01,1/#map+0.01,k)end
end
end
marks[#marks+1]={f=f,r=r,a=a}
end
pixels({"bbbbrrrr","bwbbwwww","bbbbrrrr","wwwwwwww","rrrrrrrr","wwwwwwww"},
{b=rgb(24,40,100),r=rgb(215,40,50),w=white},0.55,2.7)
pixels({"...yyy..","..y..yy.","......y.",".y...yy.","..yyyy..",".yy..yy.","yy....y."},
{y=rgb(255,215,60)},0.55,-0.9)
for i=1,3 do
local ring=box(s3,0.5,0.5,0.5,0.5,black,1,1)
ring.BackgroundTransparency=1
rings[i]={f=ring,s=mk("UIStroke",{Color=i==2 and rgb(208,34,40)or rgb(60,130,220),Thickness=3},ring)}
end
for i=1,40 do stars[i]=box(s3,0,0,0.009,0.009,white,1)end
piece(s3,6,0.09,0.82,0.2,2)
piece(s3,-6,0.91,0.82,0.2,2)
for i=1,3 do
piece(s3,1,0.05+i*0.07,0.93,0.09,2)
piece(s3,-1,0.95-i*0.07,0.93,0.09,2)
end
local last=-1
anim[3]=function(u,t)
for i,st in ipairs(stars)do
st.Position=fs((i*0.618+t*0.02*(i%3+1))%1,(i*0.273)%1)
st.BackgroundTransparency=0.6*math.abs(math.sin(t*2+i))
end
for i,g in ipairs(rings)do
local p=(u*0.45+i/3)%1
g.f.Size=fs(0.3+p*1.1,0.3+p*1.1)
g.s.Transparency=0.25+0.75*p
end
local tick=math.floor(u*10)
if tick==last then return end
last=tick
local spin=tick/10*0.75
for _,c in ipairs(cells)do
local a=c.a-spin
local jag=math.sin(a*7+c.r*11)*0.16+math.sin(a*17-c.r*23)*0.09
local col=c.dark and SEA2 or SEA
if near(a,-0.9)+jag<1.15 and c.r+jag*0.4>0.22 and c.r<0.9 then col=c.dark and USSR2 or USSR
elseif near(a,2.7)+jag<0.8 and c.r+jag*0.5>0.3 and c.r<0.86 then col=c.dark and USA2 or USA end
if c.last~=col then c.last,c.f.BackgroundColor3=col,col end
end
for _,m in ipairs(marks)do
m.f.Position=fs(0.5+math.cos(m.a+spin)*m.r/2,0.5+math.sin(m.a+spin)*m.r/2)
end
end
end
task.wait()
local s4=scene(rgb(208,208,204))
box(s4,0.5,0.2,1,0.42,rgb(96,100,98),1)
box(s4,0.5,0.415,1,0.012,rgb(235,235,230),2)
local chalk={"e2-e4","c7-c5","♜","Ng1-f3","♞","d7-d6","CHESS","♝","d2-d4","c5xd4","♛","a7-a6"}
local drawn={["♜"]=4,["♞"]=2,["♝"]=3,["♛"]=5}
for i,str in ipairs(chalk)do
local x,y=0.12+((i-1)%4)*0.25,0.07+math.floor((i-1)/4)*0.12
if drawn[str]then
piece(s4,drawn[str],x,y,0.1,3,(i%3-1)*6).ImageTransparency=0.2
else
word(s4,str,x,y,0.2,0.065,rgb(228,228,222),3,(i%3-1)*6)
end
end
box(s4,0.5,0.86,1,0.28,rgb(140,138,134),1)
box(s4,0.46,0.84,0.6,0.05,rgb(90,88,86),2,1)
local tired=capri(s4,"line","line","flat",4,"frown")
local rest={hand(s4,1,0.1),hand(s4,2,0.1)}
task.wait()
local s5=scene(rgb(20,20,22))
local marquee={}
for i,y in ipairs({0.11,0.36,0.62})do
marquee[i]=word(s5,"CHECKMATE   CHECKMATE",0.5,y,2.1,0.17,rgb(70,70,74),1)
end
local halo=box(s5,0.5,0.45,0.66,0.66,white,2,1)
halo.BackgroundTransparency=0.82
local think=capri(s5,"line","line","frown",4,"frown")
board(s5,0.8,5)
for i,n in ipairs({4,-1,6,-1,-5,2,1,-3})do
piece(s5,n,0.09+(i-1)*0.118,0.79+(i%2)*0.03,0.13,7)
end
local temple,lean=hand(s5,2,0.13,8),hand(s5,1,0.13,8)
s5.AnchorPoint,s5.Position=Vector2.new(0.55,0.47),fs(0.55,0.47)
local close=mk("UIScale",{Scale=1},s5)
anim[5]=function(u)
close.Scale=1+0.25*ease(u/0.6)+0.6*ease((u-0.6)/1.9)
end
task.wait()
local s6=scene(rgb(3,2,6))
do
local beam=box(s6,0.5,0.26,0.42,0.95,rgb(120,130,170),1)
mk("UIGradient",{Rotation=90,Transparency=NumberSequence.new(0.65,1)},beam)
local ticks={}
for i=1,24 do
local a=i/24*math.pi*2
ticks[i]=box(s6,0.5+math.cos(a)*0.39,0.45+math.sin(a)*0.39,0.018,0.018,rgb(90,90,100),2)
end
local needle=box(s6,0.5,0.45,0.36,0.008,rgb(255,25,115),2)
local asleep=capri(s6,"closed","closed","flat",4)
local awake=capri(s6,"open","open","frown",4,"grit")
local shade=box(s6,0.5,0.45,0.62,0.72,black,5)
local fade=box(s6,0.5,0.5,1,1,black,12)
board(s6,0.8,7)
for i,n in ipairs({1,4,2,6,3,1})do piece(s6,n,0.08+(i-1)*0.17,0.8,0.12,8)end
anim[6]=function(u,t)
local open=u>0.85
asleep.Visible,awake.Visible=not open,open
local z=0.42+0.14*ease(u/1.5)
for _,head in ipairs({asleep,awake})do head.Position,head.Size=fs(0.5,0.47),fs(z,z)end
shade.BackgroundTransparency=0.3+0.35*ease((u-0.85)/0.25)
fade.BackgroundTransparency=ease(u/0.75)
local at=math.floor(u*10)/24*math.pi*4-math.pi/2
needle.Position=fs(0.5+math.cos(at)*0.18,0.45+math.sin(at)*0.18)
needle.Rotation=math.deg(at)
for i,k in ipairs(ticks)do k.BackgroundColor3=i<=(u/1.5)*24 and rgb(255,25,115)or rgb(90,90,100)end
end
end
task.wait()
local s7=scene(rgb(16,0,8))
do
local rays,embers,bolts,army={},{},{},{}
for i=1,12 do rays[i]=box(s7,0.5,0.45,1.8,0.03,rgb(120,0,40),1,nil,i*15)end
local head=capri(s7,"open","open","frown",2,"grit")
for i=1,8 do bolts[i]=box(s7,0,0,0,0,rgb(190,230,255),3)end
for i=1,8 do
army[i]=piece(s7,({1,2,3,4,4,3,2,1})[i],0.06+(i-1)*0.126,0.9,0.14,5)
end
local aura=box(s7,0.5,0.6,0.3,0.3,rgb(255,25,115),3,1)
local queen=piece(s7,you and 5 or-5,0.5,0.8,0.3,6)
local grip={hand(s7,1,0.14,7),hand(s7,2,0.14,7)}
for i=1,30 do embers[i]=box(s7,0,0,0.012,0.012,i%2==0 and rgb(255,25,115)or rgb(255,150,60),4)end
anim[7]=function(u,t)
local rise=ease(u/0.9)
for i,r in ipairs(rays)do r.Rotation=i*15+t*14 end
head.Position,head.Size=fs(0.5,0.33),fs(0.62,0.62)
local y=0.92-0.34*rise
queen.Position=fs(0.5,y)
queen.Size=fs(0.24+0.1*rise,0.24+0.1*rise)
aura.Position,aura.BackgroundTransparency=fs(0.5,y),0.7+math.sin(t*20)*0.1
grip[1].Position=fs(0.5-0.3+0.08*rise,y+0.02)
grip[2].Position=fs(0.5+0.3-0.08*rise,y+0.02)
for i,e in ipairs(embers)do
e.Position=fs((i*0.618)%1+math.sin(t*3+i)*0.02,1-(u*(0.5+i%5*0.12)+i*0.097)%1)
end
for i,a in ipairs(army)do a.Position=fs(0.06+(i-1)*0.126,0.9+math.sin(t*60+i)*0.008*rise)end
local seed=math.floor(t*14)
local x,by=seed%2==0 and 0.14 or 0.86,0
for i,b in ipairs(bolts)do
local nx=x+(((seed*31+i*17)%11)-5)*0.018
line(b,x,by,nx,by+0.09)
b.Visible=seed%5<2
x,by=nx,by+0.09
end
end
end
task.wait()
local s8=scene(black)
do
local world=mk("Frame",{Size=fs(1,1),BackgroundTransparency=1},s8)
local rings,bits={},{}
for i=1,3 do
local ring=box(world,0.5,0.72,0,0,black,1,1)
ring.BackgroundTransparency=1
rings[i]={f=ring,s=mk("UIStroke",{Color=i==2 and white or rgb(255,25,115),Thickness=4},ring)}
end
local head=capri(world,"line","line","frown",2,"shout")
board(world,0.76,3)
local king=piece(world,you and-6 or 6,0.5,0.66,0.26,4)
local queen=piece(world,you and 5 or-5,0.5,-0.2,0.36,5)
local fist=hand(world,2,0.2,6)
local other=hand(world,1,0.14,6)
for i=1,48 do bits[i]=box(world,0,0,0.012+i%3*0.008,0.012+i%3*0.008,i%4==0 and rgb(235,40,115)or white,7)end
local beam=box(s8,0.5,0.5,1,0.01,white,10)
anim[8]=function(u,t)
local fall=clamp01(u/0.16)^2
local qy=-0.2+0.86*fall
queen.Position=fs(0.5,qy)
fist.Position=fs(0.66+0.08*ease((u-0.4)/0.5),qy-0.17-0.1*ease((u-0.4)/0.5))
other.Position=fs(0.18,0.62)
local hit=math.max(u-0.16,0)
king.Visible=u<0.16
for i,b in ipairs(bits)do
local a,v=i*2.39996,0.25+(i*29%60)/100
b.Visible=u>=0.16
b.Position=fs(0.5+math.cos(a)*v*hit,0.68+(math.sin(a)*v-0.35)*hit+0.55*hit*hit)
b.Rotation=i*20+hit*300
end
for i,g in ipairs(rings)do
local p=clamp01((hit-(i-1)*0.12)/0.6)
g.f.Size=fs(p*1.8,p*0.8)
g.s.Transparency=(u<0.16 or p<=0)and 1 or p
end
local z=0.4+0.12*ease((u-0.3)/1)
head.Position,head.Size=fs(0.5,0.34),fs(z,z)
local off=ease((u-1.35)/0.28)
local dot=ease((u-1.68)/0.2)
world.Visible=off<0.8
world.Size,world.Position=fs(1,1-off),fs(0,off/2)
beam.Visible=u>1.45 and u<1.95
beam.Size=fs(1-dot,math.max(0.006,0.05*(1-off)))
end
end
C.pose(C.cur)
local scenes={s1,s2,s3,s4,s5,s6,s7,s8}
local cam=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),Size=fs(1,1),
BackgroundTransparency=1},stage)
local zoom=mk("UIScale",{Scale=1},cam)
for _,f in ipairs(scenes)do f.Parent=cam end
local NEON={rgb(255,25,115),rgb(0,255,235),white}
local PX=math.max(4,math.floor(S/70))
for i=0,math.floor(S/PX)do
for _,size in ipairs({{UDim2.new(1,0,0,1),fp(0,i*PX)},{UDim2.new(0,1,1,0),fp(i*PX,0)}})do
mk("Frame",{Size=size[1],Position=size[2],BackgroundColor3=black,BackgroundTransparency=0.72,
BorderSizePixel=0,ZIndex=18},stage)
end
end
local speed={}
for i=1,24 do speed[i]=box(stage,0.5,0.5,0,0,white,16)end
local glitch={}
for i=1,10 do glitch[i]=box(stage,0.5,0.5,0,0,NEON[i%3+1],17)end
local blocks={}
for i=0,99 do
local f=box(stage,(i%10)*0.1+0.05,math.floor(i/10)*0.1+0.05,0.101,0.101,NEON[i%3+1],19)
if i%4~=0 then f.BackgroundColor3=black end
f.Visible=false
blocks[i+1]={f=f,at=((i*37)%100)/100}
end
local blackin=box(stage,0.5,0.5,1,1,black,19)
local bars={box(stage,0.5,0,1,0,black,20),box(stage,0.5,1,1,0,black,20)}
local HITS={{0.30,14},{0.60,6},{1.51,14},{1.81,6},{2.43,6},{2.73,14},{3.04,6},{3.94,14},{4.24,6},{4.85,6},{5.16,14},{5.46,6},{6.37,14},{6.68,6},{7.29,6},{7.59,14},{7.89,6},{8.80,14},{9.11,6},{9.72,6},{10.02,14},{10.32,6},{11.24,14},{11.55,6},{12.15,6},{12.46,14},{12.76,6},{13.67,14},{13.98,6},{14.58,6},{14.89,14},{15.19,6},{16.10,14},{16.40,6},{17.02,6},{17.32,14},{17.62,6},{18.52,6},{18.84,6},{19.14,6}}
local dust={}
for i=1,8 do dust[i]=box(stage,0,0,0.008,0.006,rgb(30,30,30),21,1)end
local flash=box(stage,0.5,0.5,1,1,white,22)
local LINES={{0.6,"somebody's pulling my strings"},{2.6,"eyes shut... not my move"},
{5.0,"two giants, one little board"},{10.0,"too tired to sit still"},
{12.2,"think. think. THINK."},{14.8,"oh. there it is."},{17.0,"no more strings."}}
local id=G.stringsSong()
if id then
music=mk("Sound",{SoundId=id,Volume=0.47},game:GetService("SoundService"))
pcall(function()game:GetService("ContentProvider"):PreloadAsync({music})end)
end
U.bubble.Visible,U.root.Visible=false,false
if panel then panel.Visible=false end
local rg=espContainer.Parent:FindFirstChild("Rayfield")
if rg and rg.Enabled then rf=rg rg.Enabled=false end
gui.Enabled=false
local intro=G.stringsIntro()
gui.Enabled=true
if intro then intro:Destroy()end
pcall(function()RunService:Set3dRenderingEnabled(false)end)
local cuts={0,2.4,4.9,9.8,12.1,14.7,16.1,17.16,19.34}
local function place(o,x,y,size)
o.Position=fs(x,y)
if size then o.Size=fs(size,size)end
end
if music then
music:Play()
local asked=os.clock()
while music.TimePosition<=0 and os.clock()-asked<2 do task.wait()end
end
local began=os.clock()-(music and music.TimePosition or 0)
while RUN.on and not skip do
local t=os.clock()-began
if t>=19.34 then break end
local n=1
while t>=cuts[n+1]do n+=1 end
for i,f in ipairs(scenes)do f.Visible=i==n end
local u=t-cuts[n]
if n==1 then
local k=ease(u/0.9)
flag.Position=fs(0.5,-0.2+0.44*ease((u-0.3)/0.9)+math.sin(t*3)*0.008)
flag.Rotation=math.sin(t*2)*3
for i,h in ipairs(top)do
local x,y=(i==1 and 0.22 or 0.78),1.15-0.55*k+math.sin(t*4+i*3)*0.02
place(h,x,y)
for j=1,3 do
local ox=(j-2)*0.06
line(drops[(i-1)*3+j],x+ox,y+0.05,x+ox*1.4,1.1)
end
end
elseif n==2 then
local rise=1-ease(u/1.1)
local bob=math.sin(t*2.6)*0.012
local x,y,z=0.5,0.57+rise*0.6+bob,0.5-0.06*ease((u-1)/1.5)
place(puppet,x,y,z)
puppet.Rotation=math.sin(t*1.8)*4
for i,h in ipairs(held)do
local side=i==1 and-1 or 1
local hx,hy=0.5+side*0.33,0.66+rise*0.5+math.sin(t*3+i*2)*0.035
place(h,hx,hy)
line(strings[(i-1)*4+1],hx,hy,hx+side*0.1,-0.05)
line(strings[(i-1)*4+2],x+side*z*0.3,y-z*0.35,0.5+side*0.1,-0.05)
line(strings[(i-1)*4+3],x+side*z*0.45,y,0.5+side*0.45,-0.05)
line(strings[(i-1)*4+4],x+side*z*0.15,y-z*0.45,0.5+side*0.03,-0.05)
end
elseif n==3 then
local grow=0.24+0.14*ease(u/1.8)+0.42*ease((u-1.9)/2)
local g=math.floor(S*grow/6)*6
if globe.Size.X.Offset~=g then globe.Size=fp(g,g)end
local page=ease((u-3.2)/1.1)
paper.BackgroundTransparency=1-page
for _,note in ipairs(notes)do note.TextTransparency=1-page end
elseif n==4 then
local k=ease(u/0.5)
place(tired,0.4,0.62+0.05*(1-k)+math.sin(t*1.5)*0.008,0.34)
tired.Rotation=-17+math.sin(t*1.2)*2
place(rest[1],0.21,0.82)
place(rest[2],0.7+0.02*ease(u),0.8+math.sin(t*1.4)*0.006)
s4.Position=fs(-0.5*ease((u-2.05)/0.25),0)
elseif n==5 then
for i,m in ipairs(marquee)do
m.Position=fs(0.5+(i%2==0 and-1 or 1)*(u*0.07-0.1),m.Position.Y.Scale)
end
local push=1+0.06*ease(u/2.6)
place(think,0.5,0.52+math.sin(t*1.3)*0.006,0.5*push)
think.Rotation=9
place(temple,0.76,0.43+math.sin(t*5)*0.004)
place(lean,0.24,0.78)
end
if anim[n]then anim[n](u,t)end
local step=math.floor(t*12)
for i,d in ipairs(dust)do
d.Position=fs(((i*37+step*53)%101)/101,((i*71+step*29)%97)/97)
end
local lit=0
for _,at in ipairs({17.32})do
if t>=at then lit=math.max(lit,1-(t-at)/0.3)end
end
flash.BackgroundTransparency=1-0.85*clamp01(lit)
local amp=0
for _,hit in ipairs(HITS)do
if t>=hit[1]then amp+=hit[2]*math.exp(-(t-hit[1])*11)end
end
cam.Position=fs(0.5+math.sin(t*91)*amp*0.003,0.5+math.cos(t*73)*amp*0.0025)
local want=math.floor((1+0.008*amp)*33+0.5)/33
if zoom.Scale~=want then zoom.Scale=want end
for i,g in ipairs(glitch)do
local v=(i*47+step*31)%101
g.Visible=amp>1.5 and v%3~=0
g.Position=fs(v/101,((v*7+i*13)%97)/97)
g.Size=fs(0.1+(v%50)/100,0.006+(v%3)*0.008)
g.BackgroundTransparency=0.25
end
local tense=n==5 or n==6 or n==7
for i,l in ipairs(speed)do
l.Visible=tense
if tense then
local a=i/#speed*math.pi*2+(step%3)*0.07
local r=0.52+((i*7+step)%5)*0.025
l.Position=fs(0.5+math.cos(a)*r,0.5+math.sin(a)*r)
l.Size=fs(0.14+(i%3)*0.05+amp*0.006,0.004)
l.Rotation=math.deg(a)
l.BackgroundTransparency=0.45
end
end
blackin.BackgroundTransparency=ease(u/(n==8 and 0.12 or 0.55))
local wipe=1
for _,b in ipairs(blocks)do b.f.Visible=wipe<1 and b.at>wipe end
local squeeze=t<17.32 and 0.17*ease((t-12.1)/4.5)or 0.04
for _,bar in ipairs(bars)do bar.Size=fs(1,0.05+squeeze)end
task.wait(1/30)
end
pcall(function()RunService:Set3dRenderingEnabled(true)end)
if RUN.on and not skip then
stage.Visible=false
local card=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),Size=fs(0.7,0.09),
BackgroundTransparency=1,Text="I Hate Chess.",TextColor3=white,TextScaled=true,
Font=Enum.Font.Arcade,TextTransparency=1,ZIndex=30},back)
local from=os.clock()
while RUN.on and not skip do
local e=os.clock()-from
if e>=4 then break end
local out=ease((e-2.6)/1.4)
card.TextTransparency=1-ease((e-0.25)/0.8)*(1-ease((e-2.3)/0.8))
card.Position=fs(0.5,0.5-0.02*ease(e/3.2))
back.BackgroundTransparency=out
RunService.RenderStepped:Wait()
end
end
end)
pcall(function()RunService:Set3dRenderingEnabled(true)end)
C.draw._strings=nil
if music then pcall(function()music:Destroy()end)end
if gui then gui:Destroy()end
if rf and rf.Parent then rf.Enabled=true end
if panel then panel.Visible=boardOpen end
U.root.Visible=wasRoot
C.locked,C.inScene=false,false
C.pose(C.cur)
if not ok then warn("[Capri] strings scene: " .. tostring(err))end
end
C.strings=G.strings
task.delay(6,function()
while RUN.on and not C.introDone do task.wait(0.5)end
if RUN.on then G.stringsSong()end
end)
do
local SONG= [[
T2dnUwACAAAAAAAAAAAAAAAAAAAAAFjJCl0BHgF2b3JiaXMAAAAAAYA+AAD/////gD4AAP////+qAU9nZ1MAAAAAAAAAAAAAAAAAAAEAAACJmqbgDjD/////
//////////+aA3ZvcmJpcwYAAABmZm1wZWcBAAAAFgAAAGVuY29kZXI9TGF2YyBsaWJ2b3JiaXMBBXZvcmJpcyJCQ1YBAAgAAIAgChnGgNCQVQAAEAAAQohG
xlCnlASXgoUQR8RQh5DzUGrpIHhKYcmY9BRrEEII33vPvffeeyA0ZBUAAAQAQBgFDmLgMQlCCKEYxQlRnCkIQghhOQmWch46CUL3IIQQLufecu699x4IDVkF
AAACADAIIYQQQgghhBBCCimlFFKKKaaYYsoxxxxzzDHIIIMMOuikk04yqaSTjjLJqKPUWkotxRRTbLnFWGutNefca1DKGGOMMcYYY4wxxhhjjDHGCEJDVgEA
IAAAhEEGGWQQQgghhRRSiimmHHPMMceA0JBVAAAgAIAAAAAAR5EUyZEcyZEkSbIkS9Ikz/Isz/IsTxM1UVNFVXVV27V925d923d12bd92XZ1WZdlWXdtW5d1
V9d1Xdd1Xdd1Xdd1Xdd1Xdd1IDRkFQAgAQCgIzmOIzmOIzmSIymSAoSGrAIAZAAABADgKI7iOJIjOZZjSZakSZrlWZ7laZ4maqIHhIasAgAAAQAEAAAAAACg
KIriKI4jSZalaZrnqZ4oiqaqqqJpqqqqmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmkBoyCoAQAIAQMdxHMdRHMdxHMmRJAkIDVkFAMgAAAgA
wFAUR5Ecy7EkzdIsz/I00TM9V5RN3dRVGwgNWQUAAAIACAAAAAAAwPEcz/EcT/Ikz/Icz/EkT9I0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0
TdM0TdM0TdOA0JBVAAACAAAgiEKGMSA0ZBUAAAQAgBCikTHUKSXBpWAhxBEx1CHkPJRaOgieUlgyJj3FGoQQwvfec++99x4IDVkFAAABABBGgYMYeEyCEEIo
RnFCFGcKghBCWE6CpZyHToLQPQghhMu5t5x7770HQkNWAQCAAAAMQgghhBBCCCGEkEJKKYWUYooppphyzDHHHHMMMsgggw466aSTTCrppKNMMuootZZSSzHF
FFtuMdZaa8059xqUMsYYY4wxxhhjjDHGGGOMMYLQkFUAAAgAAGGQQQYZhBBCSCGFlGKKKcccc8wxIDRkFQAACAAgAAAAwFEkRXIkR3IkSZIsyZI0ybM8y7M8
y9NETdRUUVVd1XZt3/Zl3/ZdXfZtX7ZdXdZlWdZd29Zl3dV1Xdd1Xdd1Xdd1Xdd1Xdd1HQgNWQUASAAA6EiO40iO40iO5EiKpAChIasAABkAAAEAOIqjOI7k
SI7lWJIlaZJmeZZneZqniZroAaEhqwAAQAAAAQAAAAAAKIqiOIrjSJJlaZrmeaoniqKpqqpomqqqqqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZp
miYQGrIKAJAAANBxHMdxFMdxHEdyJEkCQkNWAQAyAAACADAUxVEkx3IsSbM0y7M8TfRMzxVlUzd11QZCQ1YBAIAAAAIAAAAAAHA8x3M8x5M8ybM8x3M8yZM0
TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0IDRkJQAABACAIMe0gyQJhKCC5BnEHMSkGYWgguQ6BiXF5CGnoGLkOcmYQeSC0kWm
IggNWREARAEAAMYgxhBzyDknpZMUOeekdFIaCKGljlJnqbRaYswoldpSrQ2EjlJILaNUYi2tdtRKrSW2AgAAAhwAAAIshEJDVgQAUQAAhDFIKaQUYow5yBxE
jDHoGGSGMQYhc05BxxyFVCoHHXVQUsMYc45BqKCDVDpHlYNQUkedAACAAAcAgAALodCQFQFAnACAQZI0zdI0z7M0z/M8UVRVTxRV1RI90/RMU1U901RVUzVl
V1RNWbY80TQ901RVzzRVVTRV2TVN1XU9VbVl01V1WXRV3XZt2bddWRZuT1VlW1RdWzdVV9ZVWbZ9V7ZtXxJFVRVV1XU9VXVd1XV123RdXfdUVXZN15Vl03Vt
2XVlW1dlWfg1VZVl03Vt2XRd2XZlV7dVWdZt0XV9XZVl4Tdl2fdlW9d9WbeVYXRd21dlWfdNWRZ+2ZaF3dV1X5hEUVU9VZVdUVVd13RdW1dd17Y11ZRd03Vt
2VRdWVZlWfddV9Z1TVVl2ZRl2zZdV5ZVWfZ1V5Z1W3RdXTdlWfhVV9Z1V7eNY7ZtXxhdV/dNWdZ9VZZ1X9Z1YZh129c1VdV9U3Z94XRlXdh93xhmXReOz3V9
X5Vt4Vhl2fh14ReWW9eF33NdX1dt2RhW2TaG3feNYfZ941h12xhmWze6uk4YfmE4bt84qrYtdHVbWF7dNurGT7iN36ipqq+brmv8piz7uqzbwnD7vnJ8ruv7
qiwbvyrbwm/runLsvk/5XNcXVlkWhtWWhWHWdWHZhWGp2royvLpvHK+tK8PtC43fV4aqbRvLq9vCMPu28NvCbxy7sTMGAAAMOAAABJhQBgoNWREAxAkAWCTJ
8yzLEkXLskRRNEVVFUVRVS1NM01N80xT0zzTNE1TdUXTVF1L00xT8zTT1DzNNE3VdFXTNGVTNE3XNVXTdkVVlWXVlWVZdV1dFk3TlUXVdGXTVF1ZdV1XVl1X
liVNM03N80xT8zzTNFXTlU1TdV3L81RT80TT9URRVVVTVV1TVWVX8zxT9URPNT1RVFXTNWXVVFVZNlXTlk1TlWXTVW3ZVWVXll3Ztk1VlWVTNV3ZdF3Xdl3X
dl3ZFXZJ00xT8zzT1DxPNU1TdV1TVV3Z8jzV9ERRVTVPNFVVVV3XNFVXtjzPVD1RVFVN1FTTdF1ZVlVTVkXVtGVVVXXZNFVZdmXZtl3VdWVTVV3ZVF1ZNlVT
dl1XtrmyKqueacqyqaq2bKqq7Mq2beuu6+q2qJqya5qqbKuqqruya+u+LMu2LKqq65quKsumqsq2LMu6Lsu2sKuua9um6sq6K8t0WbVd3/Ztuuq6tq/Krq+7
smzrru3qsm7bvu+ZpiybqinbpqrKsiy7tm3Lsi+Mpunapqvasqm6su26rq7LsmzbomnKsqm6rm2qpizLsmz7sizbturKuuzasu27rizbsm0Lu+wKs6+6sq27
sm0Lq6vatuzbPltXdVUAAMCAAwBAgAlloNCQlQBAFAAAYAxjjEFolHLOOQiNUs45ByFzDkIIqWTOQQihpMw5CKWklDkHoZSUQgilpNRaCKGUlForAACgwAEA
IMAGTYnFAQoNWQkApAIAGBxH00zTdWXZGBbLEkVVlWXbNobFskRRVWXZtoVjE0VVlWXb1nU0UVRVWbZt3VeOU1Vl2bZ9XTgyVVWWbVvXfSNVlm1b14WhkirL
tm3rvlFJtm1dN4bjqCTbtu77vnEs8YWhsCyV8JVfOCqBAADwBAcAoAIbVkc4KRoLLDRkJQCQAQAAGKSUUUopo5RSSinGlFKMCQAAGHAAAAgwoQwUGrIiAIgC
AACcc84555xzzjnnnHPOOeecc8455xhjjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYY4wxxgQA7EQ4AOxEWAiFhqwEAMIBAACEFIKSUimllBI556SUUkoppZTI
QQillFJKKaVE0kkppZRSSimlcVBKKaWUUkopoZRSSimllFJKCaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRS
SimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSgEAJg8OAFAJNs6wknRWOBpcaMhKACA3AABQijnGJJSQSkglhBBK5RiEzkkJKbVWQgqthAo6aJ2jkFJL
rZWUSkmZhBBCKKGEUlopJbVSMgihhFBKCCGlUkoJoWVQQgollJRSSS20VErJIIRQWgmpldRaCiWVlEEpqYSSUiqttZRKSq2D0lIprbXWSkohlZZSB6WkllIp
pbUWSmuttU5SKS2k1lJrrZVWSimdpZRKSa21llprKaVWQimttNJaKSW11lJrLZXUWkutpdZSa62l1kopJaWWWmuttZZaKim1lEIppZWSQmqppdZKKi2E0FJJ
pZVWWmsppZRKKCWVlFoqqbWWUmilhdJKSSWllkoqKaXUUiqhlBJSKqGV1FJrqaWWSiottdRSK6mUlkpKqRQAAHTgAAAQYESlhdhpxpVH4IhChgkoAAAQBAAY
iJCZQKAACgxkAMABQoIUAFBYYChd6IIQIkgXQRYPXDhx44kbTujQBgAYiJCZAKEYIiRkA8AERYV0ALC4wChd6IIQIkgXQRYPXDhx44kbTujQAgEAAAAAoAEA
HwAABwYQEdFchsYGR4fHB0iICAAAAAAAAAAAAAAAgE9nZ1MAAAA+AAAAAAAAAAAAAAIAAADSrK5HIAFCUlNMTEpCTEhKVkxISExIUlNVUk5USk5MSUxMS05K
ACpDXx0xCRxmXopyBvxKaWvwZ1ICLjYoFxserAtmuJ76bbM/OnQ9eWq12R8FgFlws4AND3LYGgCMFP1kg6rLKR6LAZapnSdNhKuAWu/xtk0g/qI8GXNv6vev
qDn6+/2S5xyHuc+di3nOWalu8bMxpybu37fAELA3fNpYh8+ursIKOFaisQbHH4KDajOYMtDrwgS9tQC+rVvSiaaACIFnDapDQqlp0pk5sqv+RxKu1O5bDKbK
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
]]
function G.filmSong()
local file="capri_film_song_v3.ogg"
if not(writefile and isfile and getcustomasset)then return nil end
local ok,id=pcall(function()
if not isfile(file)or#readfile(file)~=24929 then
local A="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local V={}
for i=1,64 do V[A:byte(i)]=i-1 end
local out,acc,bits={},0,0
for i=1,#SONG do
local v=V[SONG:byte(i)]
if v then
acc,bits=acc*64+v,bits+6
if bits>=8 then
bits-=8
local div=2^bits
out[#out+1]=string.char(math.floor(acc/div))
acc=acc%div
end
end
if i%20000==0 then task.wait()end
end
writefile(file,table.concat(out))
end
return getcustomasset(file)
end)
return ok and id or nil
end
end
function G.glassSound()
local file="capri_glass.wav"
if not(writefile and isfile and getcustomasset)then return nil end
local ok,id=pcall(function()
if not isfile(file)then
local rate,rng=22050,Random.new(7)
local n=math.floor(rate*1.1)
local mix=table.create(n,0)
local last=0
for i=1,n do
local white=rng:NextNumber(-1,1)
mix[i]=(white-last)*0.45*math.exp(-(i/rate)*14)
last=white
if i%4000==0 then task.wait()end
end
for _=1,45 do
local from=math.floor(rng:NextNumber(0,0.55)^1.6*rate)
local freq,amp=rng:NextNumber(2200,8500),rng:NextNumber(0.05,0.2)
for i=0,math.floor(rate*0.18)do
local at=from+i+1
if at>n then break end
mix[at]+=math.sin(i/rate*freq*math.pi*2)*amp*math.exp(-(i/rate)*30)
end
task.wait()
end
local data=table.create(n)
for i=1,n do data[i]=string.pack("<i2",math.floor(math.clamp(mix[i],-1,1)*32000))end
local pcm=table.concat(data)
writefile(file,"RIFF" .. string.pack("<I4",36+#pcm).. "WAVEfmt "
.. string.pack("<I4I2I2I4I4I2I2",16,1,1,rate,rate*2,2,16)
.. "data" .. string.pack("<I4",#pcm).. pcm)
end
return getcustomasset(file)
end)
return ok and id or nil
end
function G.laughSound()
local file="capri_laugh.wav"
if not(writefile and isfile and getcustomasset)then return nil end
local ok,id=pcall(function()
if not isfile(file)then
local rate,out=11025,{}
for n,pitch in ipairs({720,660,700,610,540})do
local len,phase=math.floor(rate*0.1),0
for i=0,len-1 do
local k=i/len
phase+=pitch*(1.18-0.35*k)/rate
local v=((phase%1)<0.3 and 1 or-1)*55*math.sin(math.pi*k)^0.6
out[#out+1]=string.char(math.floor(128+v))
end
out[#out+1]=string.rep(string.char(128),math.floor(rate*(n==4 and 0.07 or 0.04)))
task.wait()
end
local pcm=table.concat(out)
writefile(file,"RIFF" .. string.pack("<I4",36+#pcm).. "WAVEfmt "
.. string.pack("<I4I2I2I4I4I2I2",16,1,1,rate,rate,1,8)
.. "data" .. string.pack("<I4",#pcm).. pcm)
end
return getcustomasset(file)
end)
return ok and id or nil
end
do
local plain,last=C.pose,0
C.pose=function(name,...)
local fresh=name=="laugh" and C.cur~="laugh" and os.clock()-last>1.2
if fresh then last=os.clock()end
plain(name,...)
if fresh and C.on then
task.spawn(function()
local id=G.laughSound()
if not id then return end
local sound=mk("Sound",{SoundId=id,Volume=0.7},game:GetService("SoundService"))
sound:Play()
game:GetService("Debris"):AddItem(sound,3)
end)
end
end
end
function G.shatter(filmGui)
local fs,fp,rgb=UDim2.fromScale,UDim2.fromOffset,Color3.fromRGB
local anchor,pos,size,rot=U.root.AnchorPoint,U.root.Position,U.img.Size,U.img.Rotation
local back,top,snd
local ok,err=pcall(function()
local function screen(order)
return mk("ScreenGui",{Name="CapriScene",DisplayOrder=order,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
end
back,top=screen(59),screen(62)
local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
local cell=math.ceil(math.max(view.X,view.Y)/7)
local shards,rng={},Random.new()
local CUT=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.499,0),
NumberSequenceKeypoint.new(0.501,1),NumberSequenceKeypoint.new(1,1)})
for cx=0,math.ceil(view.X/cell)-1 do
for cy=0,math.ceil(view.Y/cell)-1 do
for half=0,1 do
local x,y=(cx+0.5)*cell,(cy+0.5)*cell
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fp(x,y),
Size=fp(cell+1,cell+1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0},back)
mk("UIGradient",{Rotation=45+half*180,Transparency=CUT},f)
local dx,dy=x-view.X/2,y-view.Y/2
local far=math.max(1,math.sqrt(dx*dx+dy*dy))
shards[#shards+1]={f=f,x=x,y=y,vx=dx/far*rng:NextNumber(60,380),
vy=dy/far*rng:NextNumber(60,300)-150,spin=rng:NextNumber(-260,260),
wait=math.min(far/view.X,1)*0.18}
end
end
end
if filmGui then filmGui.Enabled=false end
local id=G.glassSound()
if id then
snd=mk("Sound",{SoundId=id,Volume=1},game:GetService("SoundService"))
pcall(function()game:GetService("ContentProvider"):PreloadAsync({snd})end)
end
local function animate(long,step)
local began=os.clock()
while RUN.on do
local k=math.min((os.clock()-began)/long,1)
step(k,os.clock()-began)
if k>=1 then break end
RunService.RenderStepped:Wait()
end
end
local S=math.min(view.X,view.Y)
C.mini,C.sleeping=false,false
C.pose("smug")
U.bubble.Visible,U.root.Visible=false,true
U.root.AnchorPoint,U.root.Position=Vector2.new(0.5,0.5),fs(0.5,0.5)
animate(0.35,function(k)
local z=S*0.38*(1-(1-k)^3)
U.img.Size=fp(z,z)
end)
task.wait(0.15)
C.pose("laugh")
animate(0.14,function(k)
local z=S*(0.38+0.24*k*k)
U.img.Size,U.img.Rotation=fp(z,z),-8*k
end)
if snd then snd:Play()end
local cracks={}
for i=1,14 do
local a=i/14*math.pi*2+rng:NextNumber(-0.15,0.15)
local x,y=view.X/2,view.Y/2
for seg=1,4 do
local len,turn=S*rng:NextNumber(0.1,0.22),a+rng:NextNumber(-0.45,0.45)
local nx,ny=x+math.cos(turn)*len,y+math.sin(turn)*len
cracks[#cracks+1]=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fp((x+nx)/2,(y+ny)/2),
Size=fp(len+2,math.max(1,5-seg)),Rotation=math.deg(turn),BorderSizePixel=0,
BackgroundColor3=rgb(215,240,255)},top)
x,y=nx,ny
end
end
local flash=mk("Frame",{Size=fs(1,1),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,
BackgroundTransparency=0.25},top)
animate(0.3,function(k)
flash.BackgroundTransparency=0.25+0.75*k
U.root.Position=UDim2.new(0.5,math.sin(k*40)*9*(1-k),0.5,0)
end)
for _,c in ipairs(cracks)do c:Destroy()end
for _,s in ipairs(shards)do
mk("UIStroke",{Color=rgb(170,215,255),Thickness=1,Transparency=0.7},s.f)
end
animate(1,function(k,e)
for _,s in ipairs(shards)do
local u=math.max(e-s.wait,0)
s.f.Position=fp(s.x+s.vx*u,s.y+s.vy*u+view.Y*1.8*u*u)
s.f.Rotation=s.spin*u
s.f.BackgroundTransparency=math.clamp((u-0.45)/0.5,0,1)
end
local z=S*(0.62-0.4*k)
U.img.Size,U.img.Rotation=fp(z,z),-8*(1-k)
end)
back:Destroy()
back=nil
C.pose("happy")
local fromSize=U.img.Size
animate(0.8,function(k)
local e=k*k*(3-2*k)
local hop=math.sin(k*math.pi)*S*0.12
U.root.AnchorPoint=Vector2.new(0.5,0.5):Lerp(anchor,e)
local p=fs(0.5,0.5):Lerp(pos,e)
U.root.Position=UDim2.new(p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset-hop)
U.img.Size=fromSize:Lerp(size,e)
U.img.Rotation=math.sin(k*math.pi*2)*7*(1-k)
end)
animate(0.16,function(k)
local q=math.sin(k*math.pi)*0.08
U.img.Size=UDim2.new(size.X.Scale*(1+q),size.X.Offset*(1+q),size.Y.Scale*(1-q),size.Y.Offset*(1-q))
end)
end)
U.root.AnchorPoint,U.root.Position=anchor,pos
U.img.Size,U.img.Rotation=size,rot
if back then back:Destroy()end
if top then top:Destroy()end
if snd then game:GetService("Debris"):AddItem(snd,1)end
if not ok then error(err)end
end
G.YOU_EYE={half=capriHex"AABCAgIrAgEBBSwCAgECJQIBAQI0AgEBBCQCAQEELwIFAQImAgIBBSgCAwECLgIBAQUAAiQBAjUCDQECJAMEAQUtAwQBBSMDAQEEIQMBAQI+AwQBAisDAgEEPAMCAQUxAwQBBCgDAQECNQMDAQIpAwIBBToDAQECIgMBAQU5AwEBBBwDBQEFAAMcAQI4AwEBBTsDAQEENAQCAQIoBAIBBSAEAwEEPAQBAQQrBAUBBSoEAQEEAAQVAQIXBAIBAhkEAQEFGwQFAQU7BAEBBSMEBAEFFQQCAQQaBAEBAjgEAwEENgQCAQUwBAQBBCcEAQEEPQQFAgISBQIBBTYFBAEEKgUFAQU1BQEBBSkFAQEEIAUEAQUvBQEBBB8FAQEEOwUCAQQXBQgBBRQFAgEEOgUBAQUABRIBAjAFAwEFFgUBAQIkBQMBBDMFAgECJwUCAQUqBgEBBS4GAgEFMwYGAQUcBgEBAiYGAQEFKwYDAQInBgIBBDkGAwEEIwYDAQQNBgEBBBEGAgEFGgYCAQQ8BgYBAhYGBAEFDgYBAQUVBgEBAh8GAgEFMAYDAQIhBgEBAg8GAgECKQYBAQITBgIBBAAGDQECHQYCAQQiBgECBTUHAQEFDwcBAQQXBwMBBRoHAQEECwcEAQUbBwcBAgoHAQEENAcBAQQjBw8BAhIHAQECFQcCAQQTBwIBBRAHAgEFMgcCAQU2BwwBAgAHCgECFwgBAQIOCAcBBQ0IAQEECwgCAQUICAMBBBYIAQEFGAgTAQEACAgBAhUIAQEEKwgXAQIHCQIBBC4JFAECDAkBAQQRCQQBAg0JBAEFFQkZAQEACQcBAgkJAwEFMQoRAQIJCgIBBQsKAwECAAoJAQIQCgIBAhIKHwEBDgoCAQUiCwQBAyYLDQEBEAsSAQEzCw8BAgALEAECDgwNAQEADA4BAhsMEQEDLAwJAQE1DA0BAi8NCAEBIQ0FAQEmDQkBAxgNCQEDAA0MAQI3DQsBAgwNDAEBCw4KAQEVDgYBAxsOEQEBOA4KAQIyDgYBAQAOCwECLA4GAQMvDwQBAzkPCQECEw8FAQMYDxcBAQAPCgECMw8GAQEKDwkBATIQAwEDCBAJAQEREAQBAxUQHQEBNRAGAQE7EAcCAgAQCAICMxEDAQMTESABATYRBQEBEBEDAQMIEQgBATcSBQEBERIRAQEnEg4BATUSAgEDPBIGAQIHEggBAQASBwECDxICAQMwEwYBAScTBAEBNhMCAQMOEwIBAysTAQEGOBMFAQE9EwUBAhATDgEBABMGAQIGEwgBAS8TAQIGLBMDAgEZFAEBBhYUAwEBDxQGAQENFAIBAyoUAgEGNxQCAQMFFAgBATMUAgEGGhQEAQE1FAIBATAUAwIBPhQEAgI5FAUCAQAUBQICDhUHAQEzFQEBBjQVBAEBDBUCAQMuFQIBBjgVAQEGBRUHAQEjEgMFASISAQUGJhIBBQYfEwMEARUUAQMGJxQDAwErFQMCARsVAwIBKhUBAgYWFQQCAS4WAQEGOhYFAQENFgQBAS8WAwEBNxYCAQYyFgIBBgQWBwEBNBYDAQELFgIBAx4TAQUGGhUBAwY/FgMCAhEWAQIGEhYDAgE5FgECAwAWBAICChcCAQMtFwIBBgQXBgEBHxcDAQIXFwMBARsXAwECNhcCAQY4FwEBATwXAQEGOhcCAQEiFwkBBj0XAgEBLxcCAQIrFwIBAgwXAgEGMhcBAQYzFwMBATEXAQEBFRcCAQYOFwMCATUYAgEGOxgBAQYWGAEBBhkYGgEGCxgCAQEKGAEBAxMYAgEBFRgBAQIzGAIBAhEYAgEGFxgCAQIDGAcBATcYBAEBPBgEAgENGAECBggZAQEGEhkBAQYKGQMBAQkZAQEDDhkEAQETGQIBAjoZAgEGNhkCAQI4GQIBARUZBwEGHhkYAQYDGQUCARwZAgIOChoEAQEeGhMBBTEaCQEGDxoCAQIbGgEBBQgaAgEGDhoBAQYRGgoBBgkbAgEGHxsHAQY1GwUBBgwbAgECCxsBAQEOGwcBBiwbCQEFFRsKAQUDGwYBASwcBwEIEhwGAQUYHAUBCjMcBQEFOBwCAQYKHAgBBgMcBwEBJhsGAwodHAkCBi0dCgEINx0BAQUsHQEBBxQdAwEIOB0CAQkPHQUBBQodBQEGCR0BAQIXHQYBCjoaBgUBOB4CAQMqHgIBChceBAEKDB4EAQUJHgMBBhseAgELHR4BAQ0lHgUBCzEeBQEINh4CAQkQHgcBCB4eBwEGLB4FAQcnHwIBCx0fAQELHh8BAQwZHwEBDDMfAwEJMR8CAQglHwEBDAkfAQEGKh8BAQoKHwQBBTkfBwEBEx8FAQcmHwEBDRwfAQENKR8BAQwYHwEBCg4fBQEINh8DAQMkHwEBDR8fBQEGGh8CAgsrHwYCBykgAgEKJSABAQ0mIAMBDDQgAwEDDCAGAQgJIAMBCSAgAgELGCACAQoxIAMBCRIgBgEHJCABAQsiIAIBDAMdBgUBHiABAgs4IAgCAR8gAQINHCACAgwJIQIBAy0hBAEJCyEEAQkzIQIBBCQhBAELDyEDAQgoIQIBCiohAwEHGyEBAQsZIQIBCiAhAQEMIyEBAQwxIQIBAxIhBwEHQBgCCwIAGAMLAiIhAQINISEBAgsZIgMBCgoiBAEDIyICAQwlIgIBCxMiBgEHICIBAQ0nIgIBCjQiAgEEDiIFAQkdIgIBCwMiBwEBHyIBAQwpIgUBCS4iBAEDHCIBAQw3IgkBAR0jAwELEiMKAQkEIwgBARwjAQEKLiMCAQQ1IwEBBA0jBQEDKiMEAQMgIwoBCTcjCAEBPyMDAgIAIwQCAgQkCQEBEyQGAQM2JAkBASMkBwEDESQCAQQQJAEBAyokAQEEGSQKAQkrJAEBAzAkAQIEGCUDAQMhJQQBAzYlCAEBKiUCAQQVJQEBAwUlCAEBGyUCAQQdJQMBAyYlAQEDESUBAQQWJQIBBD4lBAICACUFAgIFJgkBASsmAQEENSYJAQEQJgIBBCAlAQMEJSUBAwQWJgECBBsmAQIENCcJAQE9JwUBAgYnCQEBACcGAQIAKAcBAgcoCgEBMigKAQE8KAYBAjEpCgEBCCkKAQE7KQcCAgApCAICLyoMAQEIKgwBAQArCgECOSsJAQItKwwBAQorDAEBKywNAQELLA0BAQAsCwECOCwKAQIALQwBAiYtEQEBNy0LAQIMLREBATUuDQECDi4nAQEALg4BAjMvDwECEC8jAQEALxABAhIwHwEBADASAQIxMBEBAi4xFAECFTEZAQEAMRUBAgAyGAECGDITAQErMhcBAgAzQgMC",
open=capriHex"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"}
function G.youMouth(kind,put)
local black,white,red=Color3.new(0,0,0),Color3.new(1,1,1),Color3.fromRGB(200,45,70)
if kind=="flat" then
put(0.5,0.72,0.18,0.026,black,11)
elseif kind=="frown" then
put(0.5,0.7,0.14,0.028,black,11)
for _,s in ipairs({-1,1})do
put(0.5+s*0.09,0.718,0.05,0.028,black,11)
put(0.5+s*0.125,0.742,0.035,0.035,black,11)
end
elseif kind=="grit" then
put(0.5,0.725,0.3,0.11,black,11)
put(0.5,0.725,0.26,0.072,white,12)
put(0.5,0.725,0.26,0.012,black,13)
for i=-2,2 do put(0.5+i*0.048,0.725,0.01,0.072,black,13)end
elseif kind=="shout" then
put(0.5,0.735,0.2,0.15,black,11)
put(0.5,0.735,0.26,0.09,black,11)
put(0.5,0.675,0.14,0.022,white,12)
put(0.5,0.785,0.13,0.04,red,12)
elseif kind=="smirk" then
for i=0,5 do put(0.39+i*0.044,0.745-math.max(i-2,0)*0.022,0.048,0.028,black,11)end
put(0.625,0.655,0.028,0.035,black,11)
elseif kind=="grin" then
put(0.5,0.71,0.34,0.05,black,11)
put(0.5,0.75,0.26,0.05,black,11)
put(0.5,0.71,0.28,0.028,white,12)
put(0.5,0.755,0.13,0.026,red,12)
end
end
function G.youSprite(name,make,w,h,ax,ay,PX)
local MOOD={calm="shut",frown="mad",walk="mad",intense="wide",smirk="sly",proud="wide",
silA="dark",silB="glow",eyeHalf="half",eyeOpen="open"}
local hand=(name=="cubeL" and 1)or((name=="cubeR" or name=="cube")and 2)
local mood=MOOD[name]
if not(mood or hand)then return nil end
if not make then return true end
local black,white=Color3.new(0,0,0),Color3.new(1,1,1)
local t=make("Frame",{Size=UDim2.fromOffset(w*PX,h*PX),BackgroundTransparency=1})
local side,cx,cy=76,ax,ay-10
if hand then side,cx,cy=w,w/2,h/2 end
local function block(x,y,bw,bh,col,z)
make("Frame",{Position=UDim2.fromOffset((cx+(x-0.5)*side)*PX,(cy+(y-0.5)*side)*PX),
Size=UDim2.fromOffset(math.ceil(bw*side*PX),math.ceil(bh*side*PX)),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=z or 2},t)
end
local function mid(x,y,bw,bh,col,z)block(x-bw/2,y-bh/2,bw,bh,col,z)end
if mood=="half" or mood=="open" then
local pal={Color3.fromRGB(246,240,236),Color3.fromRGB(226,214,212),Color3.fromRGB(198,180,182),Color3.fromRGB(160,136,142),Color3.fromRGB(108,84,92),Color3.fromRGB(52,34,40),Color3.fromRGB(14,9,12),Color3.fromRGB(238,236,240),Color3.fromRGB(204,200,212),Color3.fromRGB(196,122,122),Color3.fromRGB(66,34,22),Color3.fromRGB(120,66,32),Color3.fromRGB(172,106,48),Color3.fromRGB(214,154,76),Color3.fromRGB(255,255,255)}
local data=G.YOU_EYE[mood]
block(-0.4,-0.3,1.8,1.6,pal[1],1)
for n=1,#data,10 do
local x,y,rw,rh,c=tonumber(data:sub(n,n+1),16),tonumber(data:sub(n+2,n+3),16),
tonumber(data:sub(n+4,n+5),16),tonumber(data:sub(n+6,n+7),16),tonumber(data:sub(n+8,n+9),16)
make("Frame",{Position=UDim2.fromOffset((x*2)*PX,(y*2)*PX),Size=UDim2.fromOffset(rw*2*PX,rh*2*PX),
BackgroundColor3=pal[c+1],BorderSizePixel=0,ZIndex=3},t)
end
return t
end
local dim=mood=="dark" or mood=="glow"
for _,r in ipairs(hand and G.YOU_HANDS[hand]or G.YOU_HEAD)do
local col=r[5]==1 and black or white
if dim then col=r[5]==1 and white or Color3.fromRGB(22,14,34)end
block(r[1],r[2],r[3]+0.004,r[4]+0.004,col,r[5]==1 and 3 or 2)
end
if hand then return t end
for _,s in ipairs({-1,1})do
if not dim then
for i=0,4 do
local y=0.36+i*0.018
if mood=="shut" then y=0.39 elseif mood=="sly" and s==1 then y=0.33-i*0.006 end
mid(0.5+s*(0.3-i*0.042),y,0.046,0.036,black,4)
end
end
end
if not dim then
local KIND={calm="flat",frown="frown",walk="shout",intense="grit",smirk="smirk",proud="grin"}
G.youMouth(KIND[name],mid)
end
if not dim then
local FONT={{"x.x","x.x",".x.",".x.",".x."},{"xxx","x.x","x.x","x.x","xxx"},{"x.x","x.x","x.x","x.x","xxx"}}
for n,letter in ipairs(FONT)do
for row,str in ipairs(letter)do
for c=1,3 do
if str:sub(c,c)=="x" then block(0.335+(n-1)*0.12+(c-1)*0.03,0.495+(row-1)*0.022,0.03,0.022,black,4)end
end
end
end
end
return t
end
function G.youOutro(filmGui)
local fs,fp,rgb=UDim2.fromScale,UDim2.fromOffset,Color3.fromRGB
local black,white,teal,mint,gold=rgb(0,0,0),rgb(255,255,255),rgb(27,190,170),rgb(120,255,225),rgb(255,205,55)
local gui,snd
local ok,err=pcall(function()
gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=61,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
local S=math.min(view.X,view.Y)
local rng=Random.new()
local function clamp01(x)return math.clamp(x,0,1)end
local function ease(x)x=clamp01(x)return x*x*(3-2*x)end
local function pop(x)x=clamp01(x)-1 return 1+x*x*(2.7*x+1.7)end
local function at(o,x,y)o.Position=UDim2.new(0.5,x*S,0.5,y*S)end
local function box(par,x,y,w,h,col,z)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Size=fp(w*S,h*S),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=z or 1},par)
at(f,x,y)
return f
end
local function clear(f)f.BackgroundTransparency=1 return f end
local function words(par,str,x,y,w,h,col,z)
local l=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Size=fp(w*S,h*S),BackgroundTransparency=1,
Text=str,TextColor3=col,TextScaled=true,Font=Enum.Font.Arcade,ZIndex=z,
TextStrokeColor3=black,TextStrokeTransparency=0},par)
at(l,x,y)
return l
end
mk("Frame",{Size=fs(1,1),BackgroundColor3=rgb(6,8,14),BorderSizePixel=0},gui)
local world=mk("Frame",{Size=fs(1,1),BackgroundTransparency=1,ZIndex=2},gui)
if filmGui then filmGui.Enabled=false end
local rays={}
for i=1,14 do
rays[i]=box(world,0,-0.02,2.6,0.04,i%2==0 and teal or mint,1)
rays[i].Visible=false
end
local red=rgb(255,40,90)
local grid={}
for i=1,8 do grid[i]=box(world,0,0.2,2.4,0.005,teal,2)end
for i=-6,6 do box(world,i*0.13,0.36,0.004,0.42,teal,2).Rotation=-i*8 end
local head=clear(box(world,-0.08,-0.2,0.46,0.46,black,3))
local function put(par,x,y,w,h,col,z)
return mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(x,y),Size=fs(w,h),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=z},par)
end
local function blocks(par,data)
for _,r in ipairs(data)do
put(par,r[1]+r[3]/2,r[2]+r[4]/2,r[3]+0.004,r[4]+0.004,r[5]==1 and black or white,r[5]==1 and 2 or 1)
end
end
blocks(head,G.YOU_HEAD)
for _,s in ipairs({-1,1})do
for i=0,4 do put(head,0.5+s*(0.3-i*0.042),0.36+i*0.018,0.046,0.036,black,5)end
end
words(head,"YOU",0,0,0,0,black,5).Size=fs(0.36,0.15)
head:FindFirstChildOfClass("TextLabel").Position=fs(0.5,0.54)
head:FindFirstChildOfClass("TextLabel").TextStrokeTransparency=1
local mouth={}
local function face(kind)
for _,f in ipairs(mouth)do f:Destroy()end
mouth={}
G.youMouth(kind,function(x,y,w,h,col,z)mouth[#mouth+1]=put(head,x,y,w,h,col,z)end)
end
face("flat")
local lines={}
for i=1,12 do
local a=(i/12)*math.pi*2+0.2
local x,y=math.cos(a)*0.46,-0.06+math.sin(a)*0.4
lines[i]={a=a,x=x,y=y,f=box(world,0,0,0,0.008,mint,4),
node=box(world,x,y,0.05,0.05,black,5),
mark=words(world,i==10 and "!" or "X",x,y,0.06,0.07,white,6)}
end
local note=words(world,"",0,0.42,0.9,0.07,mint,8)
local NOTES={"calculating...","Nf6?  no.","Qh5?  no.","Bxc4?  no.","...wait.","THERE."}
local shade=put(head,0.5,0.36,0.74,0.34,black,10)
mk("UIGradient",{Rotation=90,Transparency=NumberSequence.new(0.15,1)},shade)
local aura={}
for i=1,36 do aura[i]=box(world,0,0,0.022,0.05,i%2==0 and teal or mint,2)end
local dim=mk("Frame",{Size=fs(1,1),BackgroundColor3=black,BackgroundTransparency=1,BorderSizePixel=0},gui)
dim.ZIndex=1
local rings={}
for i=1,3 do
local ring=clear(box(world,0,0,0,0,black,3))
rings[i]={f=ring,s=mk("UIStroke",{Color=i==2 and white or mint,Thickness=5,Transparency=1},ring)}
end
local badge=box(world,0,-1.2,0.001,0.001,teal,11)
mk("UICorner",{CornerRadius=UDim.new(1,0)},badge)
mk("UIStroke",{Color=white,Thickness=math.max(3,S/120)},badge)
words(badge,"!!",0,0,0,0,white,8).Size=fs(0.8,0.8)
badge:FindFirstChildOfClass("TextLabel").Position=fs(0.5,0.5)
local letters={}
for i=1,9 do
letters[i]=words(world,("BRILLIANT"):sub(i,i),(i-5)*0.105,-0.41,0.11,0.15,mint,8)
letters[i].Visible=false
end
local trail={}
for i=1,6 do trail[i]=box(world,0,-1.2,0.2-i*0.026,0.2,i%2==0 and mint or white,7)end
local bolts={}
for i=1,14 do bolts[i]=box(world,0,0,0,0.012,white,3)end
local bits={}
for i=1,44 do
bits[i]={f=box(world,0,0,0.016,0.016,({white,teal,mint,gold})[i%4+1],7),
a=i*2.39996,v=rng:NextNumber(0.3,1.1)}
end
local flash=mk("Frame",{Size=fs(1,1),BackgroundColor3=white,BackgroundTransparency=1,
BorderSizePixel=0,ZIndex=9},gui)
local id=G.glassSound()
if id then snd=mk("Sound",{SoundId=id,Volume=0.8},game:GetService("SoundService"))end
local SLAM=1.9
local function line(o,ax,ay,bx,by,thick)
local dx,dy=bx-ax,by-ay
at(o,(ax+bx)/2,(ay+by)/2)
o.Size=fp(math.sqrt(dx*dx+dy*dy)*S,thick*S)
o.Rotation=math.deg(math.atan2(dy,dx))
end
local veil=mk("Frame",{Size=fs(1,1),BackgroundColor3=black,BorderSizePixel=0,ZIndex=30},gui)
local began,hit,grinning=os.clock(),false,false
while RUN.on do
local t=os.clock()-began
if t>=3.9 then break end
veil.BackgroundTransparency=ease(t/0.6)
local after=math.max(t-SLAM,0)
if t>=SLAM and not hit then
hit=true
if snd then snd:Play()end
face("shout")
end
if after>0.5 and not grinning then grinning=true face("grin")end
local beat=not hit and math.max(0,math.sin(t*t*6))^8 or 0
local size=0.34+0.14*ease(t/SLAM)+0.025*beat+(hit and 0.04*math.exp(-after*6)or 0)
head.Size=fp(size*S,size*S)
at(head,0,-0.06+(hit and 0.04*ease(after/0.3)or 0))
shade.BackgroundTransparency=hit and ease(after/0.2)or 0
for i,l in ipairs(lines)do
local grow=ease((t-0.2-i*0.08)/0.18)
local dead=i~=10 and t>0.5+i*0.09
local last=i==10 and t>1.55
local on=not hit and grow>0 and not(i~=10 and t>1.6)
l.f.Visible,l.node.Visible,l.mark.Visible=on,on and grow>=1,on and(dead or last)
line(l.f,0,-0.06,l.x*grow,-0.06+(l.y+0.06)*grow,last and 0.022 or 0.007)
l.f.BackgroundColor3=dead and red or(last and white or mint)
l.node.BackgroundColor3=dead and red or teal
end
note.Visible=not hit
note.Text=NOTES[math.clamp(math.floor(t/SLAM*#NOTES)+1,1,#NOTES)]
for i,g in ipairs(grid)do
local p=((i/8+t*(hit and 1.4 or 0.35))%1)^2
at(g,0,0.16+p*0.42)
end
local fall=clamp01((t-1.62)/(SLAM-1.62))^2
local by=-1.1+0.84*fall
local bx=0.55-0.3*fall
local z=hit and 0.24*(1+0.5*math.exp(-after*8)*math.cos(after*26))or 0.34
badge.Visible=t>1.62
badge.Size=fp(z*S,z*S)
at(badge,bx,hit and-0.26+math.sin(t*6)*0.008 or by)
badge.Rotation=hit and math.sin(t*5)*9 or-20
for i,r in ipairs(trail)do
r.Visible=t>1.62 and not hit
at(r,bx+i*0.035,by-i*0.085)
r.Rotation=20
r.BackgroundTransparency=i*0.13
end
local shake=hit and math.exp(-after*5)*0.055 or beat*0.006
world.Position=fp(math.sin(t*93)*shake*S,math.cos(t*71)*shake*S)
flash.BackgroundColor3=(hit and after<0.07)and white or teal
flash.BackgroundTransparency=hit and math.min(after*3.5,1)or 1-0.12*beat
for i,r in ipairs(rays)do
r.Visible=hit
r.Rotation=i*180/14+t*45
r.BackgroundTransparency=0.72
end
local seed=math.floor(t*16)
for side=0,1 do
local x,y=side==0 and-0.42 or 0.42,-0.55
for i=1,7 do
local nx,ny=x+(((seed*31+i*17+side*5)%9)-4)*0.028,y+0.14
local bolt=bolts[side*7+i]
bolt.Visible=hit and after<1.3 and seed%4<3
line(bolt,x,y,nx,ny,0.014-i*0.0012)
x,y=nx,ny
end
end
for i,a in ipairs(aura)do
local ang=i/#aura*math.pi*2
local lick=(t*2.2+i*0.37)%1
local rad=size*0.5+lick*0.12
a.Visible=hit
at(a,math.cos(ang)*rad,0.04-0.06+math.sin(ang)*rad-lick*0.08)
a.BackgroundTransparency=lick
end
for i,g in ipairs(rings)do
local p=clamp01((after-(i-1)*0.1)/0.55)
g.f.Size=fp(p*2.4*S,p*2.4*S)
g.s.Transparency=(p<=0 or not hit)and 1 or p
end
for i,l in ipairs(letters)do
local p=clamp01((after-0.15-i*0.05)/0.12)
l.Visible=p>0
local big=3.5-2.5*p
l.Size=fp(0.11*S*big,0.17*S*big)
at(l,(i-5)*0.108,0.34+(p>=1 and math.sin(t*11-i*0.7)*0.016 or 0))
l.TextColor3=(math.floor(t*12)+i)%5==0 and white or mint
end
for _,p in ipairs(bits)do
p.f.Visible=hit and after<1.6
at(p.f,0.25+math.cos(p.a)*p.v*after,-0.26+math.sin(p.a)*p.v*after+0.6*after*after)
p.f.Rotation=after*400*p.v
end
RunService.RenderStepped:Wait()
end
local from=os.clock()
badge.ZIndex=8
local reach=Vector2.new(view.X,view.Y).Magnitude*2.2
local start=badge.Position
while RUN.on do
local k=clamp01((os.clock()-from)/0.4)
local z=0.25*S+(reach-0.25*S)*k*k
badge.Size=fp(z,z)
badge.Position=start:Lerp(fs(0.5,0.5),k)
badge.Rotation=0
if k>=1 then break end
RunService.RenderStepped:Wait()
end
for _,o in ipairs(gui:GetChildren())do o:Destroy()end
local cell=math.ceil(math.max(view.X,view.Y)/16)
local wall={}
for cx=0,math.ceil(view.X/cell)-1 do
for cy=0,math.ceil(view.Y/cell)-1 do
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fp((cx+0.5)*cell,(cy+0.5)*cell),
Size=fp(cell+1,cell+1),BackgroundColor3=teal,BorderSizePixel=0},gui)
wall[#wall+1]={f=f,wait=(cx*cell/view.X+cy*cell/view.Y)*0.28,mint=(cx+cy)%2==0}
end
end
local mark=words(gui,"!!",0,0,0.5,0.5,white,3)
local goal=U.root.AbsolutePosition+U.root.AbsoluteSize/2
from=os.clock()
while RUN.on do
local e=os.clock()-from
for _,w in ipairs(wall)do
local p=clamp01((e-0.2-w.wait)/0.3)
w.f.Size=fp((cell+1)*(1-p),(cell+1)*(1-p))
w.f.Rotation=90*p
w.f.BackgroundColor3=(p>0 and w.mint)and mint or teal
end
local m=ease((e-0.25)/0.65)
mark.Position=UDim2.new(0.5,(goal.X-view.X/2)*m,0.5,(goal.Y-view.Y/2)*m)
mark.Size=fp(0.5*S*(1-m),0.5*S*(1-m))
mark.Visible=m<0.98
if e>=1.1 then break end
RunService.RenderStepped:Wait()
end
end)
if gui then gui:Destroy()end
if snd then game:GetService("Debris"):AddItem(snd,1)end
if not ok then error(err)end
end
function G.introRun(order,length,build)
local cam=workspace.CurrentCamera
if not cam then return end
local oldType,oldCF,oldFov=cam.CameraType,cam.CFrame,cam.FieldOfView
local skip,gui,grade,keep=false,nil,nil,nil
local ok,err=pcall(function()
gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=order,IgnoreGuiInset=true,ResetOnSpawn=false,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
grade=mk("ColorCorrectionEffect",{Name="CapriIntroGrade"},Lighting)
local catch=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",ZIndex=1},gui)
catch.MouseButton1Click:Connect(function()skip=true end)
local view=cam.ViewportSize
local K={view=view,S=math.min(view.X,view.Y),grade=grade}
function K.box(x,y,w,h,color,z,round)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(x,y),Size=UDim2.fromOffset(w,h),
BackgroundColor3=color,BorderSizePixel=0,ZIndex=z},gui)
if round then mk("UICorner",{CornerRadius=UDim.new(round,0)},f)end
return f
end
function K.text(str,x,y,w,h,color,z,font)
return mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(x,y),Size=UDim2.fromOffset(w,h),
BackgroundTransparency=1,Text=str,TextColor3=color,TextStrokeColor3=Color3.new(0,0,0),TextStrokeTransparency=0,
TextScaled=true,Font=font or Enum.Font.Arcade,ZIndex=z},gui)
end
local head=player.Character and player.Character:FindFirstChild("Head")
local look
if head then
look=head.CFrame.LookVector
look=Vector3.new(look.X,0,look.Z)
look=look.Magnitude>0.01 and look.Unit or Vector3.new(0,0,-1)
cam.CameraType=Enum.CameraType.Scriptable
end
function K.spot(angle,dist,height)
if not head then return oldCF end
local dir=CFrame.Angles(0,math.rad(angle),0):VectorToWorldSpace(look)
return CFrame.lookAt(head.Position+dir*dist+Vector3.new(0,height,0),head.Position)
end
K.start,K.fov=oldCF,oldFov
local step,cover=build(K)
local t0=os.clock()
local stamp=C.camStamp
while RUN.on and not skip and C.camStamp==stamp do
local t=os.clock()-t0
if t>=length then break end
local cf,fov=step(t)
if head then cam.CFrame=cf end
cam.FieldOfView=fov
C.touch()
RunService.RenderStepped:Wait()
end
for _,o in ipairs(gui:GetChildren())do
if o~=cover then o:Destroy()end
end
cover.Visible=true
keep=cover
end)
if not ok then warn("[Capri] intro: "..tostring(err))end
cam.CameraType,cam.CFrame,cam.FieldOfView=oldType,oldCF,oldFov
if grade then grade:Destroy()end
if not keep and gui then gui:Destroy()gui=nil end
return gui
end
function G.introFade(gui)
if not gui then return end
local tween=game:GetService("TweenService")
for _,o in ipairs(gui:GetDescendants())do
if o:IsA("Frame")then
local goal={BackgroundTransparency=1}
if o.Name=="Tile" then goal={Size=UDim2.fromOffset(0,0),Rotation=90}end
tween:Create(o,TweenInfo.new(0.5),goal):Play()
end
end
task.delay(0.55,function()gui:Destroy()end)
end
function G.filmIntro()
return G.introRun(63,3.2,function(K)
local rgb,S,box,text=Color3.fromRGB,K.S,K.box,K.text
local white,red,black,cyan=rgb(255,255,255),rgb(255,25,115),Color3.new(0,0,0),rgb(60,240,255)
local holes={}
for _,y in ipairs({0.05,0.95})do
box(0.5,y,K.view.X,K.view.Y*0.1,black,6)
for i=0,15 do holes[#holes+1]={f=box(0,y,S*0.035,S*0.045,white,7,0.25),i=i,y=y}end
end
local ring=box(0.5,0.5,S*0.5,S*0.5,white,3,1)
ring.BackgroundTransparency=1
local edge=mk("UIStroke",{Color=white,Thickness=math.max(3,S*0.01)},ring)
local hand=box(0.5,0.5,S*0.008,S*0.5,white,3)
mk("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
NumberSequenceKeypoint.new(0.5,0),NumberSequenceKeypoint.new(0.51,1),NumberSequenceKeypoint.new(1,1)})},hand)
local num=text("3",0.5,0.5,S*0.3,S*0.3,white,4)
local blots={}
for i=1,22 do
local a,r=i*2.39996,S*(0.22+(i*37%17)/90)
local d=S*(0.02+(i*13%7)/160)
local f=box(0.5,0.45,d,d,i%3==0 and black or red,8,i%2==0 and 1 or 0.3)
f.Position=UDim2.new(0.5,math.cos(a)*r,0.45,math.sin(a)*r)
f.Visible=false
blots[i]=f
end
local stamp=box(0.5,0.45,0,0,red,9,0.08)
mk("UIStroke",{Color=white,Thickness=math.max(3,S*0.012)},stamp)
local mark=text("!!",0.5,0.45,0,0,white,10)
local ghostA=text("",0.5,0.76,S*0.9,S*0.13,cyan,10)
local ghostB=text("",0.5,0.76,S*0.9,S*0.13,red,10)
local title=text("",0.5,0.76,S*0.9,S*0.13,white,11)
local scratch,glitch={},{}
for i=1,3 do scratch[i]=box(0,0.5,2,K.view.Y,white,12)end
for i=1,7 do glitch[i]=box(0.5,0,0,0,i%2==0 and cyan or red,12)end
local off=box(0.5,0.5,0,0,black,20)
off.Size,off.Visible=UDim2.fromScale(1,1),false
local line=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
Size=UDim2.fromScale(0,0),BackgroundColor3=white,BorderSizePixel=0,ZIndex=21},off)
K.grade.Saturation,K.grade.Contrast=-1,0.3
local cuts={{80,14,3},{-50,10,-2},{0,6,0.3}}
local function step(t)
local n=math.min(3,math.floor(t/0.45)+1)
local counting=t<1.35
local u=(t%0.45)/0.45
ring.Visible,hand.Visible,num.Visible=counting,counting,counting
num.Text=tostring(4-n)
num.Size=UDim2.fromOffset(S*0.3*(1.3-0.3*u),S*0.3*(1.3-0.3*u))
hand.Rotation=u*360
edge.Transparency=u*0.5
for _,h in ipairs(holes)do
h.f.Position=UDim2.new(((h.i/16+t*0.5)%1),0,h.y,0)
end
for _,l in ipairs(scratch)do
l.Visible=math.random()<0.4
l.Position=UDim2.fromScale(math.random(),0.5)
l.BackgroundTransparency=0.5
end
local slam=math.clamp((t-1.35)/0.14,0,1)
local d=slam>0 and S*0.34*(1+2.5*(1-slam)^2)or 0
stamp.Size,stamp.Rotation=UDim2.fromOffset(d,d),-9
mark.Size,mark.Rotation=UDim2.fromOffset(d*0.75,d*0.75),-9
for _,b in ipairs(blots)do b.Visible=slam>=1 end
local shown=("BRILLIANT"):sub(1,math.clamp(math.floor((t-1.6)/0.06),0,9))
title.Text,ghostA.Text,ghostB.Text=shown,shown,shown
local jitter=math.random(-1,1)*S*0.012
ghostA.Position=UDim2.new(0.5,-S*0.008+jitter,0.76,0)
ghostB.Position=UDim2.new(0.5,S*0.008-jitter,0.76,0)
local broken=(t>1.35 and t<1.6)or(t>2.4 and t<2.75)
for _,g in ipairs(glitch)do
g.Visible=broken
g.Position=UDim2.fromScale(0.5,math.random())
g.Size=UDim2.fromOffset(K.view.X*math.random(),math.random(3,14))
g.BackgroundTransparency=0.3
end
if t>=2.75 then
local q=math.clamp((t-2.75)/0.4,0,1)
off.Visible=true
off.BackgroundTransparency=math.min(q*4,1)<1 and 1-math.min(q*4,1)or 0
line.Size=UDim2.new(q<0.5 and 1 or math.max(0,1-(q-0.5)*2),0,0,math.max(3,K.view.Y*math.max(0,0.5-q)))
line.Visible=q<0.98
end
K.grade.TintColor=t<1.35 and rgb(255,225,190)or rgb(255,190,215)
local c=counting and cuts[n]or cuts[3]
local push=counting and u*0.8 or math.min(t-1.35,1.4)*0.9
local shake=(t>=1.35 and math.exp(-(t-1.35)*7)or 0)*0.5
local cf=K.spot(c[1],c[2]-push,c[3])*CFrame.new((math.random()-0.5)*shake,(math.random()-0.5)*shake,0)
*CFrame.Angles(0,0,math.rad(counting and(n-2)*8 or-9))
return cf,counting and 45-n*4 or 30
end
return step,off
end)
end
function G.headbopIntro()
return G.introRun(63,3.3,function(K)
local rgb,S,box,text=Color3.fromRGB,K.S,K.box,K.text
local white,black,mint,pink=rgb(255,255,255),Color3.new(0,0,0),rgb(120,255,225),rgb(255,90,180)
local cols={mint,pink,rgb(255,220,80),rgb(150,130,255)}
local BEAT=0.45
local bars={}
for i=1,24 do
bars[i]=box((i-0.5)/24,1,K.view.X/30,0,cols[i%4+1],3,0.2)
bars[i].AnchorPoint=Vector2.new(0.5,1)
end
local disc=box(0.5,0.42,0,0,rgb(18,18,24),5,1)
local grooves={}
for i,k in ipairs({0.85,0.68,0.52})do
local g=box(0.5,0.42,0,0,white,6,1)
g.BackgroundTransparency=1
mk("UIStroke",{Color=rgb(70,70,90),Thickness=2},g)
grooves[i]={f=g,k=k}
end
local label=box(0.5,0.42,0,0,mint,7,1)
local dot=box(0.5,0.42,0,0,white,8,1)
local mark=text("!!",0.5,0.42,0,0,white,9)
local notes={}
for i=1,10 do
notes[i]=text(i%2==0 and "♪" or "♫",0,0,S*0.09,S*0.09,cols[i%4+1],4,Enum.Font.GothamBold)
end
local letters={}
for i=1,9 do letters[i]=text(("BRILLIANT"):sub(i,i),0.5,0.76,S*0.1,S*0.14,white,10)end
local cover=box(0.5,0.5,0,0,black,20)
cover.BackgroundTransparency,cover.Size=1,UDim2.fromScale(1,1)
local tiles,cell={},K.view.X/10
for row=0,math.ceil(K.view.Y/cell)-1 do
for col=0,9 do
local f=mk("Frame",{Name="Tile",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset((col+0.5)*cell,(row+0.5)*cell),
Size=UDim2.fromOffset(0,0),BackgroundColor3=(row+col)%2==0 and black or rgb(12,30,32),BorderSizePixel=0,ZIndex=21},cover)
tiles[#tiles+1]={f=f,d=(row+col)*0.02}
end
end
local function step(t)
local beat=t/BEAT
local hit=math.exp(-(beat%1)*5)
local n=math.floor(beat)
local side=n%2==0 and 1 or-1
local col=cols[n%4+1]
local arrive=math.clamp(t/0.5,0,1)
arrive=1-(1-arrive)^3
for i,b in ipairs(bars)do
b.Size=UDim2.fromOffset(K.view.X/30,S*(0.04+0.2*math.abs(math.sin(t*7+i*1.7))*(0.4+hit))*arrive)
end
local d=S*0.42*arrive*(1+0.1*hit)
disc.Size=UDim2.fromOffset(d,d)
for _,g in ipairs(grooves)do g.f.Size=UDim2.fromOffset(d*g.k,d*g.k)end
label.Size,label.BackgroundColor3=UDim2.fromOffset(d*0.4,d*0.4),col
dot.Size=UDim2.fromOffset(d*0.04,d*0.04)
dot.Position=UDim2.new(0.5,math.cos(t*6)*d*0.34,0.42,math.sin(t*6)*d*0.34)
mark.Size,mark.Rotation=UDim2.fromOffset(d*0.34,d*0.34),side*12*hit
for i,o in ipairs(notes)do
local q=(t*0.45+i*0.137)%1
o.Position=UDim2.fromScale((i-0.5)/10+math.sin(t*3+i)*0.03,1-q)
o.Rotation=math.sin(t*4+i)*25
o.Visible=t>0.4
end
for i,l in ipairs(letters)do
local p=math.clamp((t-0.9-i*0.07)/0.2,0,1)
l.TextTransparency,l.TextStrokeTransparency=1-p,1-p
l.TextColor3=cols[(i+n)%4+1]
l.Position=UDim2.new(0.5,(i-5)*S*0.098,0.76,-math.abs(math.sin((beat-i*0.08)*math.pi))*S*0.05)
end
for _,tl in ipairs(tiles)do
local q=math.clamp((t-2.6-tl.d)/0.2,0,1)
tl.f.Size=UDim2.fromOffset(cell*q+2,cell*q+2)
tl.f.Visible=q>0
end
K.grade.TintColor=white:Lerp(col,0.35*hit)
K.grade.Saturation=0.4
local zoom=math.clamp(t/0.5,0,1)
zoom=zoom*zoom*(3-2*zoom)
local cf=K.start:Lerp(K.spot(side*18,9-n*0.45,0.4-hit*0.5),zoom)*CFrame.Angles(0,0,math.rad(side*9*hit))
return cf,K.fov+(45-K.fov)*zoom-10*hit
end
return step,cover
end)
end
function G.filmBuild(you)
local key=you and "you" or "capri"
local prep={go=false}
G.films[key]=prep
local wasMini,canDrag,boardOpen,wasRoot
local gui,music,rf
local playing=false
local function finish(good)
if not playing then return end
playing=false
if music then pcall(function()music:Stop()end)end
if good and RUN.on and not prep.skipped then
local done,why=pcall(you and G.youOutro or G.shatter,gui)
if not done then warn("[Capri] shatter: " .. tostring(why))end
end
if gui then gui.Enabled=false end
if rf and rf.Parent then rf.Enabled=true end
if panel then panel.Visible=boardOpen end
U.root.Visible=wasRoot
C.mini,C.canDrag,C.locked,C.inScene=wasMini,canDrag,false,false
C.pose(wasMini and "chibi" or "happy")
end
local ok,err=pcall(function()
local rgb,fs,fp=Color3.fromRGB,UDim2.fromScale,UDim2.fromOffset
local floor,max,min,sin,cos,exp=math.floor,math.max,math.min,math.sin,math.cos,math.exp
local function clamp01(x)return math.clamp(x,0,1)end
local function ease(x)x=clamp01(x)return x*x*(3-2*x)end
local function back(x)x=clamp01(x)-1 return 1+x*x*(2.7*x+1.7)end
local PAL={rgb(255,255,255),rgb(0,0,0),rgb(22,14,34),rgb(42,28,62),rgb(70,46,98),rgb(108,72,140),rgb(160,112,188),rgb(255,25,115),rgb(120,0,55),rgb(205,10,90),rgb(255,80,145),rgb(20,130,80),rgb(40,225,130),rgb(0,255,235),rgb(0,130,150),rgb(27,172,166),rgb(150,150,160),rgb(215,215,222),rgb(14,10,22),rgb(70,255,130),rgb(255,25,115),rgb(46,106,255),rgb(120,60,255),rgb(8,8,12),rgb(20,18,28),rgb(36,32,48),rgb(56,50,72),rgb(86,78,108)}
local SPR={
calm={130,81,64,56,capriHex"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"},
frown={129,82,64,56,capriHex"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"},
walk={128,85,64,56,capriHex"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"},
smirk={129,81,63,55,capriHex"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"},
intense={127,86,64,56,capriHex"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"},
silA={127,86,64,56,capriHex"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"},
silB={127,86,64,56,capriHex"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"},
proud={130,82,63,55,capriHex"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"},
sad={126,86,64,56,capriHex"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"},
kingB={40,68,20,36,capriHex"EQAGARMXAQECExABAQITEQEGAxIXAwQBEw0DBAETDQQOBRIMBAEFExsEAQUTFwkEARMNCQQBExcKAQETEAoBARMRCQYEEhcLCAITCQsIAhMJDRYDEh8NAgMTBw0CAxMeEAEFEwkQAQUTChAUBRIcFQIDEwwVEAMSChUCAxMeGAEGEwkYAQYTChgUBhINHg4BEhseAwETCh4DARMQHwMGEAwfBAYSEx8JBhIcHwIHEwofAgcTDCUCARIRJQsBEh4mAQcTCSYBBxMRJg0HEgomBAcSDiUDCxARLQ4DEgktBQMSHy0CCBMHLQIIExAwDwUSCTAEBRINMAMGEAc1BgESEDURARIGNQEBEyE1AQETBDYDARMHNhoBEiE2AwETBDcgAhIiOQIBEgY5HAETBDkCARIkNwEFEwM3AQUTBDogAxIkPAIBEwI8AgETAj0kBhIAPQIGEyY9AgYTAkMkARM="},
queenW={40,65,20,33,capriHex"EwACARMRAQIDExMBAgMRFQECAxMGAwEBEyEDAQETBwQCAhMfBAICEwYEAQIRIQQBAhERBAYDERAEAQMTBAQCAxMXBAEDEyIEAgMTHgYBARMJBgEBEwYGAwERHwYDAREYBwIBEwcHAwERHgcDAREOBwIBEwoHAwETGwcDARMQBwgDERgIAwITBwgGAhEbCAYCEQ0IAwITIQcBBBMGBwEEEwcKGgERHwsCAxMJCxYDEQcLAgMTHg4BBBMJDgEEEwoOFAQRHBICAxMMEhADEQoSAgMTHhUBBhMJFQEGEwoVFAYRDRsOAREbGwMBEwobAwETExwJBhEQHAMGEAwcBAYRHBwCBxMKHAIHExEiCwERDCICAREeIwEHEwkjAQcTESMNBxEKIwQHEQ4iAwsQESoOAxEJKgUDER8qAggTByoCCBMQLQ8FEQktBAURDS0DBhAHMgYBERAyEQERBjIBARMhMgEBEwQzAwETITMDARMHMxoBEQQ0IAIRBDYCAREiNgIBEQY2HAETJDQBBRMDNAEFEwQ3IAMRJDkCARMCOQIBEwI6JAYRADoCBhMmOgIGEwJAJAET"},
cubeL={26,26,13,13,[==[14000201130e0108011309020d01130f0306011203030c0113000409011309040c0112030512031215030206130f0801011403080c0112100805011201050205130309060112010a030113160902051309090806141109050612160e030113040a050612020b020513120f050112090f090114051005011210100701120a10060114170f020513051112031205141101121614040113031002061310150a011305150b01120a160c01130616040112041602011304170c011304180701130419010113]==]},
cubeR={26,26,13,13,[==[0400010113040107011304020c01130a030c0113050305011210040a011305040b01120505110112160503011303030206130506120312170602041309090701141009070112160a03011302090205130409050612090a080514010e030113110a050612160b020513080f090114030f0501120910070114031006011210100502120f1101011403110c0112010f020513031212031200140301131510020613001509011309150c011214160201130f1605011203160c011309170d01130e180801131419020113]==]},
cube={22,22,11,11,[==[00001602130202120512020705081207070808140f0705081214020212130002021213020f1205120014160213]==]},
kingW={40,68,20,36,capriHex"EQAGARMXAQECExABAQITEQEGAxEXAwQBEw0DBAETDAQBBRMbBAEFEw0EDgURFwkEARMNCQQBExcKAQETEAoBARMRCQYEERcLCAITCQsIAhMfDQIDEwkNFgMRBw0CAxMeEAEFEwkQAQUTChAUBREcFQIDEwwVEAMRChUCAxMeGAEGEwkYAQYTChgUBhENHg4BERseAwETCh4DARMTHwkGERAfAwYQDB8EBhEcHwIHEwofAgcTESULAREMJQIBER4mAQcTCSYBBxMRJg0HEQomBAcRDiUDCxARLQ4DEQktBQMRHy0CCBMHLQIIExAwDwURCTAEBRENMAMGEAc1BgEREDURAREGNQEBEyE1AQETBDYDARMhNgMBEwc2GgERBDcgAhEEOQIBESI5AgERBjkcARMkNwEFEwM3AQUTBDogAxEkPAIBEwI8AgETAj0kBhEAPQIGEyY9AgYTAkMkARM="},
eyeHalf={133,80,65,40,capriHex"NwABARM2AQEBEzgBAgETNwEBARI2AgQBEjoCAQETNQIBARM1AwYBEjQDAQETOwMCARNcAwEBEzQECQESXAQBARJZBAMBEz0EAQETMwQBARNdBAECE1YFAwETWQUEARIyBQEBEzMFCwESPgUCARMyBg4BElYGCAESQAYCARNTBgMBEzEGAQITUAcDARMyBxABEkIHAQETUwcLARIxCBIBEk0IAwETMAgBARNDCAIBE1AIDgESXgYBBBNFCQEBExUJAQETTQkRARIwCRUBEkoJAwETLwkBARMuCgEBE0oKFQESLwoXARJGCgQBExUKAQESFgoIARMuCzEBEhULCQESHgsHARMtCwEBE18KAQMTFQwQARItDDIBEiUMCAETFAoBBBMVDUsBEmANAQQTFg5KAxJhEQEBExYRSwISYRIYARMWE2MBEnkTAQETFQ4BBxN4FAEBExYUYgESdxUBAhMXFWACEhYVAQMTdhcBARMXF18BEnUYAQETOBgTARMXGCEBEksYKgESExgEARMxGSEBExMZHgESDhkFARNSGSIBEnQZAQITVxodARIKGgQBEywaDQETShoNARM5GhEBEg4aHgESKRsJARNRGwkBEzIbHwEScxsBARMFGwUBEwobHwESWhsZARIuHCcBEgUcIQESARwEARMmHAgBE1UcCAETXRwVARJyHAEBEwAdAQETWB0HARNfHRIBEgEdIwESJB0HARMrHS0BEnEdAQITAR4BARNhHhABEgIeIAESKR4RARIiHgcBE1oeBwETOh4PARVJHhEBEjUfGQEVTh8OARIgHwcBE1wfBwETYx8NARIEHxwBEnAfAgETJx8OARICHwIBEx8gBgETBSAaARJOIAUBAGQgDgESMiAcARVyIAIBEyUgDQESBCABARNTIAsBEl4gBgETJCEMARJfIQYBE1QhCwESBiEYARIeIQYBE2UhDwESMCEdARUFIQEBE3QhAwETTSEHAgAGIgIBEx0iBgETZiIRARIIIhUBElUiCwESLiIfARVgIgYBEyMiCwESdyICARNUIgEBFVMjAwEVTiMFAQAiIwsBEggjAQETRiMIARVnIxIBEj0jCQEAHCMGARMJIxMBEnkjAgETLSMQARVhIwYBE1YjCwESISQLARILJBABElckCwESOSQRAQBKJA0BFXskAgETaCQTARIsJA0BFQkkAgETYiQGAhMbJAYCEyslDQEVCyUBARN9JQMBEzglEwEADCUPARJYJQoBEmglFQESSyUNARUhJQoBEiomDQEVDCYBARM3JhUBAEwmDQEVgCYCARMNJg0BEmkmFwESDycLARKCJwIBEw0nAgETaScZARJNJwwCFSonDAIVNicXAgAPKAEBE2koGwESECgKARKEKAEBE1kmCgQSGiYGBBNjJgYEEyAmCgQSgSkDARMPKQsBEiopDQEVDSkCARM3KRUBAEwpDQEVaSkYARIrKg0BFQwqAQETOCoTAQBoKhcBElgqCgESfyoCARMNKg4BEksqDQEVISoKARJiKgYCExsqBgITISsLARJXKwsBEnwrAwETOSsRAQBKKw0BFWgrFAESCisCARMMKw8BEiwrDQEVIiwLARI9LAkBAGcsEwESCSwBARMcLAYBEwosEgESLSwQARVhLAYBE3osAgETViwLARJGLBABFR0tBgETZi0RARIuLScBFQctAgETVS0LARJgLQYBEyMtCwESCS0UARJ3LQMBEyQuDAESXy4GARN1LgIBEx4uBgETBy4XARJlLhABElMuDAESMC4jARUGLgEBEwQvAgETHy8GARNyLwMBE2QvDgESBi8ZARIlLw0BEjIvHwEVUS8NARJeLwYBEzUwGQEVTjAOARIgMAcBEwMwAQETXDAHARNjMA0BEgQwHAEScDACARMnMA4BEmExEAESATECARMDMR8BEikxEQESIjEHARNaMQcBEzoxDwEVSTERARJxMQECEwAyAQETWDIHARNfMhIBEgEyIwESJDIHARMrMi0BEi4zJwESBTMhARIBMwQBEyYzCAETVTMIARNdMxUBEnIzAQETKTQJARNRNAkBEzI0HwESczQBARMFNAUBEwo0HwESWjQZARJXNR0BEgo1BAETLDUNARNKNQ0BEzk1EQESDjUeARJ0NQECEzE2IQETEzYeARIONgUBE1I2IgESdTcBARM4NxMBExc3IQESSzcqARITNwQBE3Y4AQETFzhfARIWOAEDE3c5AQITFzlgAhJ4OwEBExY7YgESFjxjARJ5PAEBE2E9GAETFj1LAhJhPgEBExU7AQcTFj9KAxJgPwEEExVCSwESFUMQARItQzIBEiVDCAETLkQxARIVRAkBEh5EBwETLUQBARMUQgEEE19DAQMTLkUBARNKRRUBEi9FFwESRkUEARMVRQEBEhZFCAETRUYBARMVRgEBE01GEQESMEYVARJKRgMBEy9GAQETMUcSARJNRwMBEzBHAQETQ0cCARNQRw4BElBIAwETMkgQARJCSAEBE1NICwESXkYBBBMxSAECEzJJDgESVkkIARJASQIBE1NJAwETVkoDARNZSgQBEjJKAQETM0oLARI+SgIBE11KAQITNEsJARJcSwEBEllLAwETPUsBARMzSwEBEzVMBgESNEwBARM7TAIBE1xMAQETNk0EARI6TQEBEzVNAQETNk4BARM4TgIBEzdOAQESN08BARM="},
eyeOpen={133,108,65,54,capriHex"NwABARM2AQEBEzgBAQETNwEBARI5AgEBEzYCAwESNQIBAhM2AwQBEjoDAQETNQQGARI0BAEBEzsEAgETXAQBARM0BQkBElwFAQESPQUBARNaBQIBEzMFAQITWgYDARI0BgoBEj4GAQETWAYCARNdBQEDEz8HAQETVgcCARMyBwEBE1gHBQESMwcMARJACAEBEzIIDgESVggIARJUCAIBEzEIAQITVAkKARJSCQIBEzIJDwESQQkBARMxChEBEkIKAQETTwoDARNSCgwBEjAKAQITMQsSARJPCw8BEkMLAgETTQsCARNeCAEFE0UMAQETSwwCARMVDAEBE00MEQESMAwVARIvDAEBE0kNAgETLw0XARIWDQUBExUNAQESRg0BARNLDRQBEi4NAQITFQ4GARIbDgQBE0cOAgETSQ4WARIvDhgBEh8PBQETOw8NARNIDxcBEhUPCgESLg8NARItDwEBE18NAQQTFRAPARIsEAEBEzcQFQETJBAEARNMEBMBEi0QCgESFA0BBRMoEQUBExUREwESNBEbARNPEREBEi0RBwESMRIhARMWEhsBElISDgESLxMlARMWExkBElQTDAESVRQLARIWFBgBEi4UJwETYBEBBRMsFRABE1cVCQESPBULARJHFRABExYVFgESOBYTARIWFhUBElgWCQESSxYNARMrFg0BE2EWAQITNRcZARIpFwwBE1oXBwESFhcTARJOFwwBE2EYGAETWxgGARIzGB0BElAYCwETFhgSARIoGAsBEzEZIQESUhkKARN5GQEBExYZEQESJxkKARNcGR0BEiYaCQETFhoQARIvGiUBEl0aGwESVBoJARMVEgEKE3gaAQITLhsnARJeGxoBElUbCQETFhsPARIlGwkBE1YcCQETFxwNARIkHAkBEy0cKQESXxwYARJ3HAECExcdDAESIx0IARNgHRcBElgdCAETKx0tARJZHggBEyIeCAETKh4vARIWHAEEE2EeFQISdh4BAhMXHgsCEkYfFAESKR8UARI9HwkBFSIfBwETWh8HARMXIAoBElsgBwETSiARARIoIBEBEmIgEwESOSARARUUIAMBEyEgBwETdSABAhMUIQwBEkwhDwESICEIARMRIQMBEyghDwESYyESARJbIQgBEzchFQEVDiIDARNjIhEBEjUiGQEVESIPARJOIg4BEiAiBwETXCIHARMnIg4BEnQiAQITNCMbARUOIxEBEmQjEAESHyMHARMKIwQBEyYjDgESTyMOARJdIwcBEwokFAESJSQOARJPJAMBAFIkDAESMyQcARUHJAMBE14kBwITZSQOAhJzJAECEx4kBwITTiUFAQAxJR0BFSUlDAESByUXARIEJQMBE1MlCwESBCYZARIBJgMBEyQmDAISZiYMAhJfJgcCE1QmCwISHSYHAhMwJh0CFXImAQITACcBARMBJxwBEk0mBwMAHSgGARMBKAEBE1QoDAESLygeARUCKBsBEmYoCwESYCgGARMjKAwBEnEoAQITZykKARJOKQUBABwpBwETVSkLARICKQEBEwMpGQESIykLARJgKQcBE1MpAgEVLikgARVPKgMBAC0qIgEVAyoBARNSKgQBFXAqAgETZyoJARIEKhgBEiIqCwISHCoGAhNhKgYCE1YqCwISZysLARItKxEBFQUrFwESRSsRARUEKwEBEz4rBwEAcisBARM8LAsBAEcsEAEVYSwHARNoLAsBEgYsFQESVywKARIiLAoBEiwsEAEVcywCARMbLAcBEwUsAQETOy0NAQAHLRQBEiEtCwESSC0PARVXLQsBEnUtAgETaC0NARIGLQEBEywtDwEVCC4TARJoLg8BEgcuAQETdy4BARNiLQYDExstBgMTOS4RAgArLg4CFUouDgIVCC8BARNoLxABEngvAgETCS8SARJYLgoDEiEuCgMSYjAHARMrMA0BFTgwEwEACTABARMaMAcBE2kwEQESejACARNLMA0BFQowEAESfDEBARMgMQsBEgsxDwESKzEMARUKMQEBE0wxDAEVWDELARJpMRMBEjcxFQIAKjINARUMMg4BEkwyDQEVfTICARNpMhQBEgsyAQETDDMBARNpMxYBEg0zDQESfzMCAROBNAEBEw40DAESaTQYARINNAEBEw81CwESgjUCARNpNRkBEg41AQETDzYBARNpNhsBEhA2CgEShDYBARMPNwsBEoI3AgETaTcZARIONwEBEw44DAESgDgCARNpOBcBEg04AQETTTMMBxUqMwwHFTYzFwcAfzkBARMMOQEBE2k5FgESDTkNARJZMgoJEiAyCgkSKjoNARUMOg4BEkw6DQEVfToCARNpOhQBEgs6AQETGjEGCxNjMQYLEzc6FQIAezsCARMgOwsBEgs7DwESKzsMARUKOwEBE0w7DAEVWDsLARJpOxIBEmI8BwETKzwNARU4PBMBAAk8AQETaTwQARIaPAcBE3k8AgETSzwNARUKPBABEmg9DwESBz0CARMJPRIBEnc9AgETWDwKAxIhPAoDEjk9EQIAKz0OAhVKPQ4CFQc+FAESdT4CARNoPg0BEgY+AQETYj0GAxMbPQYDEzs/DQEAIT8LARJXPwsBEkg/DwEVaD8MARIGPxUBEnQ/AQETBT8BARMsPw8BFQVAFgESPEALAQBHQBABFWFABwETV0AKARIiQAoBEnJAAgETLEAQARUEQAEBE2hACgESG0AHARNwQQIBEy1BEQEVA0EBARNFQREBFT5BBwEAZ0EJARIEQRgBEiJBCwISHEEGAhNhQQYCE1ZBCwISAkIBARMDQhkBEi1CKQEVZ0IKAhJxQgECEy5DJwEVAUMBARMcQwcBE1VDCwESAkMaARIjQwsBEmBDBwETHUQGARMARAEBE1REDAESL0QlARVgRAYBEyNEDAESAUQcARJmRAwCEnJEAQITBEUZARIBRQMBEyRFDAISX0UHAhMwRSMCFR1FBwITU0UMAhJmRg0BEgRGAwETB0YWARJzRgECEwpHFAESMUchARVSRwwBEiVHDAESZUcOARIHRwMBE15HBwITHkcHAhMOSBABEiVIDgESM0gdARUKSAQBE2VIDwESUEgOARJ0SAECEzRJGwEVDkkDARMRSQ4BEmRJEAESH0kHARMmSQ4BEk9JDgESXUkHARM1ShkBFU5KDgESIEoHARNcSgcBExFKAwETFEoMARInSg4BEnVKAQITY0oSAhJbSwgBE0xLDwESIEsIARMoSw8BEhRLAwETN0sVARUXSwkBEhdMCgESW0wHARNiTBQBEkpMEQESKEwRARI5TBEBFSFMBwETdkwBAhNGTRQBEmFNFQESKU0UARI9TQkBFSJNBwETWk0HARMXTQsCEllOCAETIk4IARNhThYBEipOLwESFkwBBBN3TgECExdPDAESI08IARNgTxcBElhPCAETK08tARJWUAkBE19QGQESJFAJARMWUA4BEi1QKQESeFABAhMuUScBEl5RGgESVVEJARMWUQ8BEiVRCQETXVIcARImUgkBExZSEAESeVIBARMvUiUBElRSCQETYVMYARMxUyEBElJTCgETFlMRARInUwoBE1xTBQESW1QGARIzVB0BElBUCwETFlQSARIoVAsBE2FUAQITNVUZARIpVQwBE1pVBwESFlUTARJOVQwBEzhWEwESFlYVARJYVggBEktWDQETK1YNARMsVxABE1dXCQESPFcLARJHVxABExZXFgESVVgLARIWWBgBEi5YJwETFVABChMvWSUBExZZGQESVFkMARJgVgEFEzFaIQETKFoFARMVWhMBElJaDgESLVoEARIVWw8BEixbAQETNFsbARNPWxABEiRbBAETLVsHARIfXAUBExVcCgESN1wVARNMXBMBEi1cAQETLlwJARIVXQYBEhtdBAETO10OARMvXQwBEkldFgESFFoBBRNfWwEEEy5dAQITSV4CARMvXhcBEhZeBQETFV4BARJGXgIBE0teFAESRV8BARNLXwIBExVfAQETTV8RARIwXxUBEi9fAQETMWASARJPYA8BEkNgAgETTWACARMwYAECEzFhEQESQmEBARNPYQMBE1JhDAESVGIKARJSYgIBEzJiDwESQWIBARNeXwEFEzFiAQITQGMBARMyYw4BElZjCAESVGMCARM/ZAEBE1ZkAgETMmQBARNYZAUBEjNkDAESWmUDARI0ZQoBEj5lAQETWGUCARNdZAEDEzNlAQITNGYJARJcZgEBEj1mAQETWmYCARM1ZwYBEjRnAQETO2cCARNcZwEBEzZoBAESOmgBARM1aAECEzlpAQETNmkDARI2agEBEzhqAQETN2oBARI3awEBEw=="},
badge={47,47,23,23,capriHex"EwAJAQAOARMCAAsDCAEAEwMJAQ8cAwgBACEEBAIADgQTAg8KBAQCAA0GFQEPIgYGAQAHBgYBAAoHGwIPBgcEAgAlBwQCAAYJAwEAJgkDAQAJCR0BDygKAwEABAoDAQAiCgYDDwcKBwMPAwsEAgAoCwQCACINBwEPKQ0DAQADDQMBAAYNCAEPBA4KBQ8iDgkFDwEOAwUAKw4DBQAVCgYSDxsKBxIADgoHEgAAEwMJACITCgkPAxMLCQ8sEwMJAAQcJwMPARwDBQArHAMFAAQfCgIPIh8JAg8iIQcBDykhAwEAAyEDAQAGIQgBDwMiBAIAKCIEAgAiIgYDDwciBwMPKCQDAQAEJAMBABUfBgcPGx8HBwAOHwcHAAYlAwEAJiUDAQAiJQQBDwklBQEPCiYbAg8GJgQCACUmBAIADSgVAQ8iKAYBAAcoBgEAISkEAgAOKRMCDwopBAIACysIAQATKwkBDxwrCAEADiwTAgATLgkBAA=="},
}
gui=mk("ScreenGui",{Name="CapriFilm",Enabled=false,DisplayOrder=59,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local skip=false
local cover=mk("TextButton",{Size=fs(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,
Text="",AutoButtonColor=false},gui)
cover.MouseButton1Click:Connect(function()skip=true prep.skipped=true end)
local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
local G0=160
local K=G0/112
local PX=max(2,floor(min(view.X,view.Y)/G0))
local Q=PX*K
local stage=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),Size=fp(G0*PX,G0*PX),
BackgroundTransparency=1,ClipsDescendants=true},cover)
local slice=os.clock()
local function make(class,props,par)
if os.clock()-slice>(prep.go and 0.03 or 0.004)then task.wait()slice=os.clock()end
local o=mk(class,props,par)
if props.Font then o.Font=props.Font end
return o
end
local function rect(par,x,y,w,h,col,z)
return make("Frame",{Position=fp(floor(x*Q),floor(y*Q)),Size=fp(math.ceil(w*Q),math.ceil(h*Q)),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=z or 1},par)
end
local built={}
local function sprite(par,name,z,flip,tint)
local d=SPR[name]
local w,h,ax,ay,data=d[1],d[2],d[3],d[4],d[5]
if flip then ax=w-ax end
local key=name ..(flip and "F" or "")
if not built[key]and you and G.youSprite(name)then
built[key]=G.youSprite(name,make,w,h,ax,ay,PX)
end
if not built[key]then
local t=make("Frame",{Size=fp(w*PX,h*PX),BackgroundTransparency=1})
for i=1,#data,10 do
local x,y,rw,rh,c=tonumber(data:sub(i,i+1),16),tonumber(data:sub(i+2,i+3),16),
tonumber(data:sub(i+4,i+5),16),tonumber(data:sub(i+6,i+7),16),tonumber(data:sub(i+8,i+9),16)
make("Frame",{Position=fp((flip and w-x-rw or x)*PX,y*PX),Size=fp(rw*PX,rh*PX),
BackgroundColor3=PAL[c+1],BorderSizePixel=0,ZIndex=1},t)
end
built[key]=t
end
local f=built[key]:Clone()
f.AnchorPoint,f.ZIndex=Vector2.new(ax/w,ay/h),z or 3
if tint then
for _,p in ipairs(f:GetChildren())do p.BackgroundColor3,p.BackgroundTransparency=tint,0.35 end
end
f.Parent=par
local scale=make("UIScale",{Scale=1},f)
local o={f=f,scale=scale}
function o.at(x,y)f.Position=fp(floor(x*K+0.5)*PX,floor(y*K+0.5)*PX)end
function o.show(v)f.Visible=v end
return o
end
local function text(par,str,x,y,w,h,col,z)
return make("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=fp(x*Q,y*Q),
Size=fp(w*Q,h*Q),BackgroundTransparency=1,Text=str,TextColor3=col,
TextScaled=true,Font=Enum.Font.Arcade,ZIndex=z},par)
end
local shots={}
local function shot(from,to,bg,jolt)
local f=make("Frame",{Size=fs(1,1),BackgroundColor3=bg,BorderSizePixel=0,
Visible=false,ClipsDescendants=true},stage)
local cam=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),Size=fs(1,1),
BackgroundTransparency=1,ZIndex=2},f)
local zoom=make("UIScale",{Scale=1},cam)
local s={from=from,to=to,f=f,cam=cam,zoom=zoom,jolt=jolt,update=function()end}
shots[#shots+1]=s
return s,cam
end
local rng=Random.new(7)
local function collage(par)
local holder=make("Frame",{Size=fs(1,1),BackgroundTransparency=1,ZIndex=1},par)
for r=-1,5 do
for c=-1,5 do
local v=rng:NextInteger(18,48)
rect(holder,c*24,r*24,23,23,rgb(v,v,v),1)
if(r+c)%2==0 then
for i=0,15 do
if(floor(i/4)+i)%2==0 then
rect(holder,c*24+4+(i%4)*4,r*24+4+floor(i/4)*4,4,4,rgb(v+35,v+35,v+35),2)
end
end
else
rect(holder,c*24+8,r*24+17,9,3,rgb(v+40,v+40,v+40),2)
rect(holder,c*24+10,r*24+8,5,9,rgb(v+40,v+40,v+40),2)
rect(holder,c*24+9,r*24+4,7,4,rgb(v+40,v+40,v+40),2)
end
end
end
return function(x,y)holder.Position=fp(floor(x)*PX,floor(y)*PX)end
end
local PINKT,CYANT=rgb(255,25,115),rgb(0,255,235)
local function still(from,to,bg,jolt,list,decorate)
local s,cam=shot(from,to,bg,jolt)
if decorate then decorate(cam,s)end
local head=list[1]
local ghosts={}
for i,col in ipairs({PINKT,CYANT})do
local g=sprite(cam,head[1],head[4]-1,head[6],col)
g.scale.Scale=head[5]or 1
ghosts[i]=g
end
for _,p in ipairs(list)do
local o=sprite(cam,p[1],p[4],p[6])
o.at(p[2],p[3])
o.scale.Scale=p[5]or 1
end
s.split=function(off)
ghosts[1].at(head[2]-off,head[3])
ghosts[2].at(head[2]+off,head[3])
ghosts[1].show(off>0.4)
ghosts[2].show(off>0.4)
end
return s,cam
end
local function speedlines(cam)
for i=1,36 do
local a=i/36*math.pi*2
local len=24+(i*37%29)
local f=rect(cam,0,0,len,1+i%3,PAL[1],1)
f.AnchorPoint=Vector2.new(0.5,0.5)
f.Position=fp((56+cos(a)*66)*Q,(56+sin(a)*66)*Q)
f.Rotation,f.BackgroundTransparency=math.deg(a),0.45
end
end
local function words(cam,str,col)
for i=1,11 do text(cam,str,56+(i%2)*14,i*10,160,7,col,1)end
end
do
local s,cam=shot(0,0.22,rgb(0,0,0),4)
local bars={}
for i=1,9 do
bars[i]=rect(cam,0,-14,2+(i%3)*3,150,i%3==0 and PAL[20]or PAL[1],2)
bars[i].Rotation=24
end
s.update=function(t)
for i,b in ipairs(bars)do b.Position=fp(floor(i*17-40+t*(190+i*22))*Q,-14*Q)end
end
end
still(0.22,0.75,rgb(12,12,12),5,{{"frown",56,48,3},{"cubeL",27,90,7,1.4},{"cubeR",85,90,7,1.4},
{"kingB",27,73,6},{"queenW",85,73,6}},
function(cam)words(cam,you and "BRILLIANT  YOU  BRILLIANT" or "BRILLIANT  CAPRI  BRILLIANT",rgb(52,52,52))end)
still(0.75,1.2,rgb(12,12,12),7,{{"frown",56,50,3,1.9}},speedlines)
do
local s,cam=shot(1.2,2.25,rgb(30,150,90),3)
speedlines(cam)
local half,open=sprite(cam,"eyeHalf",3),sprite(cam,"eyeOpen",3)
half.at(56,56)
open.at(56,56)
local badge=sprite(cam,"badge",10)
badge.at(56,56)
local word=text(cam,"BRILLIANT",56,96,92,14,PAL[1],11)
word.TextStrokeColor3,word.TextStrokeTransparency=PAL[16],0
s.update=function(t)
half.show(t<0.14)
open.show(t>=0.14)
local z=1.05+0.45*ease(t/0.9)
half.scale.Scale,open.scale.Scale=z,z
local pop,gone=t-0.48,ease((t-0.85)/0.2)
badge.show(pop>0)
badge.scale.Scale=max(back(pop/0.18),0)*(0.75+gone*gone*8)
word.Visible=pop>0.12 and gone<0.3
end
end
local function board3d(cam)
local mid=rect(cam,-8,62,128,60,rgb(18,14,30),1)
for i=0,6 do
local y0,y1=62+56*(i/7)^1.6,62+56*((i+1)/7)^1.6
local w=6+i*4.5
local n=math.ceil(64/w)+1
for c=-n,n-1 do
if(c+i)%2==0 then rect(cam,56+c*w,y0,w,y1-y0,i<2 and PAL[17]or PAL[18],1)end
end
end
rect(cam,-8,61,128,1,PAL[20],2)
end
local function sunburst(cam,col)
for i=1,18 do
local a=i/18*math.pi*2
local f=rect(cam,0,0,90,5,col,1)
f.AnchorPoint=Vector2.new(0.5,0.5)
f.Position,f.Rotation=fp((56+cos(a)*45)*Q,(46+sin(a)*45)*Q),math.deg(a)
end
end
still(2.25,2.7,rgb(0,0,0),5,{{"calm",56,42,3,0.95},{"cubeL",16,18,6,1.7},{"cubeR",96,18,6,1.7}},
function(cam)sunburst(cam,rgb(70,8,45))board3d(cam)end)
do
local s=still(2.7,3.25,rgb(0,0,0),9,{{"intense",56,38,3,1.1},{"cubeL",21,91,8,2.1},{"cubeR",91,91,8,2.1}},
function(cam)sunburst(cam,rgb(110,12,65))board3d(cam)end)
local split=s.update
local rings,flying={},{}
for i,x in ipairs({21,91})do
local ring=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fp(x*Q,96*Q),
BackgroundTransparency=1,ZIndex=7},s.cam)
local stroke=make("UIStroke",{Color=PAL[20],Thickness=2*PX},ring)
rings[i]={f=ring,s=stroke}
end
for i,p in ipairs({{"kingB",30,-26},{"queenW",82,26},{"queenW",8,-40},{"kingW",106,40}})do
flying[i]={o=sprite(s.cam,p[1],6),x=p[2],vx=p[3]}
flying[i].o.scale.Scale=0.7
end
s.update=function(t)
split(t)
for _,g in ipairs(rings)do
g.f.Size=fp((12+t*190)*Q,(4+t*55)*Q)
g.s.Transparency=clamp01(t/0.45)
end
for i,p in ipairs(flying)do
p.o.at(p.x+p.vx*t,82-(130-i*12)*t+160*t*t)
p.o.f.Rotation=p.vx*t*9
end
end
end
still(3.45,4.45,rgb(14,14,14),3,{{"smirk",56,45,3},{"cube",56,64,6,1.1},{"cubeR",94,88,6,1.3}},function(cam)
text(cam,"CHECKMATE",56,16,124,22,rgb(52,52,52),1)
for i,n in ipairs({"XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"})do
local a=i/12*math.pi*2-math.pi/2-math.pi/6
text(cam,n,56+cos(a)*48,50+sin(a)*45,14,9,PAL[18],2)
end
end)
still(4.45,5.0,rgb(20,20,20),6,{{"intense",50,45,3},{"cubeL",17,36,5,1.3},{"cubeR",84,88,7,2.8}},
function(cam)collage(cam)end)
still(5.0,5.25,rgb(0,0,0),5,{{"silA",56,52,3,1.15}})
still(5.25,5.5,rgb(0,0,0),8,{{"silB",56,52,3,1.35}},speedlines)
still(5.5,6.2,rgb(16,16,16),7,{{"kingB",58,58,6,1.9}},function(cam)
collage(cam)
text(cam,"CHESS",56,52,108,42,PAL[18],4)
end)
still(6.2,6.75,rgb(16,16,16),4,{{"proud",66,38,3},{"cubeL",31,91,5,2},{"kingB",31,66,7,1.15},{"cubeR",98,76,5,1.3}},
function(cam)collage(cam)end)
do
local s,cam=still(6.75,7.3,rgb(10,8,18),4,{{"intense",56,36,3,1.15}},
function(cam)sunburst(cam,rgb(60,6,40))board3d(cam)end)
local king=sprite(cam,"kingW",7)
local left,right=sprite(cam,"cubeL",8),sprite(cam,"cubeR",8)
king.scale.Scale,left.scale.Scale,right.scale.Scale=1.4,2,2
local split=s.update
s.update=function(t)
split(t)
local k=ease(t/0.5)^2
local shiver=floor(t*30)%2*k*2
king.at(56+shiver,83)
left.at(-8+49*k,83)
right.at(120-49*k,83)
end
end
do
local s,cam=still(7.3,8.1,rgb(0,0,0),11,{{"walk",56,38,3,1.2},{"cubeL",27,86,8,2},{"cubeR",85,86,8,2}},speedlines)
local bits={}
for i=1,46 do
local a,v=i*2.39996,35+(i*29%60)
bits[i]={f=rect(cam,0,0,2+i%4,2+i%4,i%4==0 and PAL[20]or PAL[1],9),vx=cos(a)*v,vy=sin(a)*v-25}
end
local word=text(cam,"CHECKMATE",56,97,108,22,PAL[1],10)
word.TextStrokeColor3,word.TextStrokeTransparency=PAL[20],0
local wscale=make("UIScale",{Scale=1},word)
local split=s.update
s.update=function(t)
split(t)
for _,b in ipairs(bits)do
b.f.Position=fp(floor(56+b.vx*t*1.6)*Q,floor(83+b.vy*t*1.6+90*t*t)*Q)
end
word.Visible=t>0.1
wscale.Scale=1+2.2*(1-ease((t-0.1)/0.16))
end
end
do
local s,cam=shot(8.1,8.7,rgb(0,0,0),0)
local beam=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=fs(0.5,0.5),
BackgroundColor3=PAL[20],BorderSizePixel=0,ZIndex=5},cam)
s.update=function(t)
local shrink=ease(t/0.25)
beam.Size=UDim2.new(1-shrink,3*PX,0,max(PX,floor(60*(1-ease(t/0.1)))*PX))
beam.Visible=t<0.38
end
end
local fx=make("Frame",{Size=fs(1,1),BackgroundTransparency=1,ZIndex=20},stage)
for i=0,G0-1,3 do
make("Frame",{Position=fp(0,i*PX),Size=fp(G0*PX,PX),BackgroundColor3=Color3.new(0,0,0),
BackgroundTransparency=0.78,BorderSizePixel=0,ZIndex=2},fx)
end
local glitch={}
for i=1,9 do
glitch[i]=make("Frame",{BackgroundColor3=i%3==0 and PINKT or(i%3==1 and CYANT or PAL[20]),
BorderSizePixel=0,Visible=false,ZIndex=3},fx)
end
local flash=make("Frame",{Size=fs(1,1),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,
BorderSizePixel=0,ZIndex=4},fx)
local id=G.filmSong()
if id then
music=mk("Sound",{SoundId=id,Volume=0.64},game:GetService("SoundService"))
pcall(function()game:GetService("ContentProvider"):PreloadAsync({music})end)
local began=os.clock()
while not music.IsLoaded and os.clock()-began<4 do task.wait()end
end
local HITS={{0.5,5},{0.72,3},{1.68,6},{2.05,4},{2.7,4},{3.7,3},{4.6,4},{5.25,6},{5.95,7},{7.3,9}}
while RUN.on and gui.Parent do
while not prep.go do
if not RUN.on or not gui.Parent then return end
task.wait()
end
playing=true
G.filmPending=false
wasMini,canDrag,boardOpen,wasRoot=C.mini,C.canDrag,panel~=nil and panel.Visible,U.root.Visible
C.locked,C.inScene,C.canDrag=true,true,false
U.bubble.Visible,U.root.Visible=false,false
if panel then panel.Visible=false end
local rg=espContainer.Parent:FindFirstChild("Rayfield")
if rg and rg.Enabled then rf=rg rg.Enabled=false end
local cover=G.filmIntro()
gui.Enabled=true
G.introFade(cover)
if music then music:Play()end
local start=os.clock()
while not skip and gui.Parent do
local t=os.clock()-start
if t>=8.7 then break end
if music then
local k=clamp01((t-6.9)/1.8)
music.PlaybackSpeed=1-0.4*k
music.Volume=0.64*(1-k)^1.5
end
local amp=0
for _,hit in ipairs(HITS)do
if t>=hit[1]then amp+=hit[2]*exp(-(t-hit[1])*12)end
end
local tick=floor(t*15)
local hard=amp
for _,s in ipairs(shots)do
local on=t>=s.from and t<s.to
if on then
local u=t-s.from
s.update(u)
local punch=s.jolt*exp(-u*11)
hard+=punch
local a=amp+punch+0.6
local dx=floor(sin(t*91)*a+sin(t*13)*0.6+0.5)
local dy=floor(cos(t*73)*a*0.8+0.5)
s.cam.Position=UDim2.new(0.5,dx*PX,0.5,dy*PX)
if s.split then
s.zoom.Scale=1+0.07*u+0.22*exp(-u*14)
s.split(hard*0.9)
end
end
s.f.Visible=on
end
for i,g in ipairs(glitch)do
local v=(i*47+tick*31)%101
g.Visible=hard>2 and v%3~=0
g.Position=fp((v*3%70-15)*Q,((v*7+i*13)%112)*Q)
g.Size=fp((12+v%60)*Q,(1+v%3)*PX)
end
local lit=max(t>=2.2 and 1-(t-2.2)/0.15 or 0,t>=5.5 and 1-(t-5.5)/0.15 or 0,
t>=7.3 and 1-(t-7.3)/0.15 or 0)
flash.BackgroundTransparency=1-0.5*clamp01(lit)
task.wait()
end
finish(true)
prep.go,prep.skipped,skip=false,false,false
if music then
music.TimePosition,music.PlaybackSpeed,music.Volume=0,1,0.64
end
end
end)
finish(false)
if music then pcall(function()music:Destroy()end)end
if gui then gui:Destroy()end
if G.films[key]==prep then G.films[key]=nil end
G.filmPending=false
if not ok then warn("[Capri] film scene: " .. tostring(err))end
end
G.films={}
function G.filmPrep()
if RUN.on and U.gui and not G.films.capri then G.filmBuild(false)end
end
function G.film(you)
if C.locked or C.inScene or G.filmPending or not(U.gui and C.on)then return end
local key=you and "you" or "capri"
G.filmPending=true
if G.films[key]then
G.films[key].go=true
else
task.spawn(G.filmBuild,you)
if G.films[key]then G.films[key].go=true end
end
end
function G.worldSong()
if G.worldId then return G.worldId end
if not(writefile and isfile and getcustomasset)then return nil end
local file="capri_world_8bit_v1.mp3"
if not isfile(file)then
local data= [==[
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
]==]
data=data:gsub("%s","")
local value,abc={},"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
for i=1,#abc do value[abc:byte(i)]=i-1 end
local out={}
for i=1,#data,4 do
local a,b,c,d=data:byte(i,i+3)
local n=value[a]*262144+value[b]*4096+(value[c]or 0)*64+(value[d]or 0)
local size=(c==61 and 1)or(d==61 and 2)or 3
out[#out+1]=string.char(math.floor(n/65536),math.floor(n/256)%256,n%256):sub(1,size)
if i%4000==1 then task.wait()end
end
writefile(file,table.concat(out))
end
G.worldId=getcustomasset(file)
return G.worldId
end
function G.magArt(chin)
if not(writefile and isfile and getcustomasset)then return nil end
local file="capri_magnus_pixel_v4_" .. tostring(chin or false).. ".png"
if not isfile(file)then
local data
if chin=="arm" then data= [==[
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
]==]
elseif chin then data= [==[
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
i0OP0gAAAABJRU5ErkJggg==
]==]
else data= [==[
iVBORw0KGgoAAAANSUhEUgAAAYAAAAGACAQAAAAOzn00AAASKElEQVR42u2dvW4cRxKAiwcHeoKNFko2ZUQ7VybIkZ3wBQwwMJz5EgEXG3BylwkKBOgFmPgi
6zZjft5o0014G80TKNsLWrTLLlarpqdnODv9fYEwaA5nenvZqE/VfyIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAdFzTB
9Hx7+uP6Q+D+j3xLo/E3mgDoAAAoENTTm6OIiKzNT4+mpCt6S4cmEQEA6AAAg/iCJhguPB5ahLxrzV5ERFaB99p7uhNSRAQAoAMAoEBPLDwSkB97vepZn3R/
5/3u6Y+fIkVEAAA6AMCfISiGtGcjIiIHR3iGX0tYnOLsTAk6RAQAoAMAoECf1R4ZTXjsddKVeBaoG/wZ0SEiAAAdAFAg+J2/n0Qey/Zo1lXL+8pPX73pss9H
hIgAgAIBoEDIj4w51OVda0WJD3Xlh9IskYnWXZMiRAQAFAgABWqQ5ycRkasJhcfKz1VYY/qyNsoUGT5rTYSIAIACAaBADcrPtYiI3D2R/CRWjoSUlXdZsbl0
ntM1LEJEAECBAFCgpkjDXlZ+NGOUW/npstf6zr7DZJLVrbg4LVuEiACAAgGgQI0w/WqvY1Y8vOurgN54WFnKT7r2JK0FESICAAoEgAItHj3zZ57yYwWm7hyh
/Oowe2cLIkQEABQIoFWa2B362WzkR4z82GxPfiPEsg0V4yq1dkQo1fmeCABABwBYCE1kgezKr75SUVY+XrYnPy9o+B5EdmhsqTsIEQEABQJAgRZJyv/8ICLT
7vmzy8rPCxF5mIxdJjxlA2TxgTArTvoJKBAAHQAABZo5U87/sZpRV36OgedLUXlfEbpHgQDoAAAo0LzR67+e9pwvT37yw2ri/LSM/H5EcRFaUi6ICAAoEECr
LHY69LOs/NQt94a90vW1Iz8RvclnfvpeDye/jxARAIAOAHA+LDYLNM0QWF5+rsKqY1kX/VaEIVKkP/U9WSAAOgDAGbPYLNDKKETdOT95+VkNkB/7W7Xm/NTN
3qQ827kPhxEBAAUCaJXFZoHSLKAkKrUOQo2LxzorYBIoH49aQ2Pp9HkUCIAOAIACzYSUnbBbEU5zttcYYlNrLpDNAg0RIRQIAAUCOGea2B267qnukbO9ynZm
zsuP9LzuzHPqtiQRAIAOAIACzZbVhPKTrncjfIq+c372Tnnd+hABAOgAACjQbMlnZrwVXlaiPBHKC5KmbBguP2+n1uaHRAAAOgBAezAX6BF5mMM+PHtT/7xo
Ddn2sO/9+tQw5gIB0AEAzpOms0CdEYzhUiQDRMgeSBrRlS5bUisjZLNk7A4NQAcAQIFmSxKAD460rAK/O3zV1XDt6XqWy2AZk6L6EAEA6AAAKNAMRUh6ykBk
zo8t95TDZp/KZGmItDBHiAgAQAcAaEqBhohTfNgrryv7GXyishPkl7cQnggAQAcAWKQCfZqjcqopDF2RzCxpwKhbaAcgAgAKBIACLYzhQz9lw1VLaqtUviYC
ANABAFCg86FMfvYNfOVJbC6N/ET2IFrGoRhEAAA6AMCCj0m1uwPZgD7GERLnroj5dW3L2AuICABABwBocDp0O8NbQAQAoAMAoEDwqApGNlrU5R8XlzUkAgAK
BIACLQy7LozMj4Y9gogAAHQAQIEWDFsC0jJEAAA6AECDCgS1ZOnjQifOEwEABQJAgRYfxAGIAAB0AIBGFCjlLp6d+KKBCABABwBoSIEQoSGk7NkrERH5hQgA
QAcAQIGgHquAhOS3KxxbfogAAHQAABTorJlbLmhlrvPHVUwvQi9FRGRLBACgAwCgQMslck6Wpev5/HzJlbpOh5MezbtWA+oQJ50gtjF1IAIA0AEAUKDFy0/f
ISovS+PJj3cCexKPQ/aezql/38/r/fSFqsOy19MRAQAFAkCBmpWfxKW6XoefkO5MA0Y/Z8Vp5Tx/48jPJlyHsk0OPfH7TtVBUCAAFAgABVqu/ETkRHMw8pNI
w1i7rGDk5cd7b1yKup7Co3lt3pVmAS11U0QiAAAdAFCgxhUorz2ekLzM3nlUUiRh1RkiPxFsfV6oz7I179oRAQDoAAAo0LLoqz0RvDk8kedvAs/0yocLkpa6
g9Kh+4vl/yUQAQAFAkCBGiQ+FCVKDDbhZ0rP58efeehZHpe3xAciAAAdAAAFakOBInLiDYHFn7CpWvODcx3BZn4SaVL3x4tW/gaIAIACAaBAjfApuJ/K5WFj
RGI81emrcBFB8ur8XkTaGPwiAgDQAQDYF6hYVw4z/iyHwPUbEfnzgNfHixa/fSIAoEAAKFBT2BVbu4DweHv4zFnqvDq3KTxEAAA6AEDjCrRX2nOl/t1lFWie
HALCpssP/NUTAQDoAACtKpCeERTXjO/P5NPl5wjdiYjIVycRkf82nwsiAgAdAAAFapC3IiLy7mzrfzDX+WXyes+iVLI/KSEkAgDQAQBQoDaIn4GuD4x4acrn
MLQU2Y/oELifCABABwBAgRaPnRHkkbTnrSM8OtMyjVoczHu9+ljl0ztXp4NC7okAAHQAABSoJdIA0Pb0eQXSIuStDptSfiT7Rlu+NfIDRAAAOgCgQI0TH8bS
qhOfe7OpWs++781vitgRAegAQAcAaBR2h/nEf045nbAiFBEem7HJS1H+Cfk7+z4h3fOjiDAdGoAOANAiZIE+Yac69x1yKjsR/hB4V/6k+Ei5FaRt8/JDBACg
AwAKBPKwW07kPPeD+TdNM06DSlfmCRvnd9M07DQheW0EzBObSG7K0x797x1fOREAgA4AKBA8bBK4Pon8eQvEpBBbR1o2Rl3sXj1aNvRv5Tda9Pb88fJF3v1H
R5D2fOVEAAA6AKBA8Jh+aG2I7wu9qfR2ey2OCOVrvg7/LhEAgA4AgAI1yy8XIiKbU02libMNS44EZCb/BGYBEQEA6ACAAsFfSENXdnhrExCS/LydTfae+HL7
uDLZ5+z4gokAAHQAABbF+3yr5gVFVofltccTm224Pvo5ByVpW+cer7ZvRIQsEBEAgA4AKBAEROiloxNlmx8eAvpkZcau7Tr01K1U/gvfOREAgA4AwEDY5/hg
xEOyyhGXovw2hlZv9PEc256fIr3llq+TCABABwD4BBmBEM/VOWLfD3hOfNNCrT2eFOWFx/JGXTMQRgQAoAMACgS9FCjttPPCUZT88RneoJVky/suY7cKdKfq
nPgn3zwRAIAOAE3DQFiITgmP3vAwDS1dO+LhCUz+wNNt1Zqnen6n6plWhN2eRETuOSCDP26gAwA0CrmAECkLZFXHOyZDs1LX69FqqHNTeflJuayfRYTVYUQA
QIEAUCDIys9vIiJyoxTImwg95d7Ltiae/Hh8LSIPh4MQAQDoAAAtwUCYy7OTiMhrVfJOiZA4ImSnNI8tP2Lk5ycRecj27LLXSZP2p8+/camZIiIAoEAArUIW
yOWrk4jIr85Pb4yEePvwDM8LRd5i5SfOjZKiNGzXmWsx18tQIyIAoEAAKBDIQ+Yn8e+ATtihMSsnfVd45YUnIj+7outv1JNX5nqpUkQEABQIAAVqVnVs0E9i
8C78ND00FjlZbDg6v/R9QNUifKmeY6d2rwJP6M5QiogAgAIBoECNqI4nPDrovyuSinxGqK781Mr8pOu0tP+9iDy2Zi21zN60m5cdymeK5qZDRABAgQBQoIUJ
z8oRHjHBeq2k5aAUqIwkQi9Hk5+6mZ+dqvNV+H7bql2gnbtZ6hARAFAgABRoYcLTBa5TZuOVCu5p/df14LrVFSFPfnaDr9PKtTulghH0HkR3WeHJ081AhIgA
gAIBoEBnLTx9sVkgUWLwW6U6DxchPXH6ddX27Jv/0WyM/ORZK3Gy84v2qmR6HSICAAoEgALNXHs8+enC11p+Lk2AFhWmX1RVjjIR2irZeKlEZVfp+kZ93rI9
q4+BNr8y92v26rvQw2RTihARAFAgABRohtrjZXjyc05suebKCf06szFkUvRwEdLy83qEFh6S//Fkxra/zbMdnad12fKxdYgIACgQAAo0Q+2xgbVv5mflPGdt
REhPh9bB+teqnzQvQp781Mr8pOt/GP2LkGp12/O7sNopMxMhIgCgQAAo0Ey0x0MH8eHzfzwREiMetSZI62e+NSK0VSXXo7V5EpifVXvG5eduQJtfqyfYNtfX
u8lFiAgAKBAACjRb+REnt1CWBdLzT6wI2VVO6f7ITtF9RUhnY14q2fDEb8h1Iu3//Kqn/ByMfPadf5WfEeQJj1dSV4SIAIACAaBAE2jPKqs0efmJBM34HCFP
hMQJ1rVE6MbRAF3PyAnvfXXrRj1/XfSE/DeSb39Pgbw5Qt4KssQ9CgRABwA4BwWy8pMPmparAVmIIRkhG4jTv/8brCJ5YUhZmlr7/9yYkjJsO8TnaOWFJyK3
tqRWLogIACgQAAo0qvyssgG0rwLVRWcqjlkR0srUd5q0nocTYfh6tPTGH1Wd11XbLZIdsi0sgXaOzBGqJUJEAECBAFCgkeTHhq2+GjNeFsgqWT5rYWcixUVI
Z2MidUufWs8R6psFujFtOB75c8RS+Q8iUjqt2v791NpQkQgAKBAAClRdfuKzfSIKdMxKVLxca09kCCyfkYicKX9j6h//1HpCcuRcMD3RWh//MQ3eZon2e/Qk
M1K+MyKEAgHQAQCeXIGen+pXsVa2x9Oqdc9rMRkPT4T0LkBJY24DwpbETE+K1mJjy6/MGz+Yuo3NLvB9RXYHirM3zy8TISIAoEAAKFAV+amV+RFHEsoCZVm2
JyJC+pMmLXmtVMTmbZICbY02aDHLZ3vSk+32iXau0VPJT57x2r9MhIgAgAIBoEDFeDN/ainQkL2AdHC8DATlvuXe7JefHPl5b57m1Tm/JaN+WnrXN+o5ZYvf
83ir5PLfWtlO0XFQIAAUCKCUL+ZcuXVWciRcfql0pW5GSJy3exmYvVNnW37Itsy1uucb87t18z8b9e+dEY9r9dP3ARHaOO1ZJqWPvOXUT4SIAIACAaBABTw7
5SSkFrXmAl0a2RhDhBK3Sg9E6Uq8zodAy9yqz6X3FKorP3q47c5onv7pe0cLO9MO4khOWTkRAIAOANCfwoGw8Qa/rPyMgR1cqzVHRYd+vWQ+zdJ5I5+XRi0z
77LyM/bMH/t2fcbZO6dW77NtXlc+7Uq9vivFiACAAgGgQLOSHx00L52sQt2VYvYTDVmynZ78LxF5yAXptVoSqFt+36Faez6LIzlDjueInyY/ttxGZgcRAQAF
AmiVHgNhU8qP1ZIhc4EiRznokiEZCb054VbpxCYsBp0RkitTklTq1Wht/kbJ55BvLS88ZZIp5qfe/ZHZQUQAQIEAWiWUBSrb7bnWAvkxMj+RvYOGD9kkXXmt
dCi+O3TCHpPxtZGBWthDQMZu8zie/HjETxYjAgAKBIACPao94mQD4ie8R5ZRx7MK0+At4h4iQjo7lBdIXa6Xxt+M9nl3E7Z2WbbNqlp8XpDGzhEiAgAKBIAC
ZeQnP2zUV2PiIjTNXKC+ewr1Hb7RwbdvHX5QIjRG/ieyq/NTZYH6Zn7yuuWdL0YEABQIAAUS/4SvMoHxRMg7+zuuT0POCCsrH76n0L5INvTRG1+qkiHYjNyU
7ellgTz5Eac9I/KZf3tHBACgA0DTfBGRny4Q7OL/K9fb9+2K/hc//fWlo39xEeqKPlfittKX7cnPU2V+juE65+8/Bv6KvM9LBAAUCKBVLqz8REJJLeJTplez
abKyPYUS+4AY2KXx+QxJhN0MWnLsfYHybX5JBACgAwA8pkCR+TZj7+jiBc2nmgu0CrfJpRN8baAvGw5bDVCgXVY757DabnplJQsEgAIBiFx8dYpmJPZPmkOI
Z06mL9fkV5B5K8Ii56CVyc982i2fBZKRy725T0QAQIEAmlWg56eS/8VP+f/3yMaGc7iOiJAYmYyLUGQi9PR7+wzfhXv6vyWyQAAoEMDvWaBI+HhaVmfVrPmM
RxfOnEhYgY7Z351/m4x9TRYIAAUC+IsCRbJATzsEZkWom/21DvrexpJ9V2Z5x2HszqR9nlZlvflIRABAgQCaVaDIXKA5MOe5QH3nwIgRy/geQXH5mX87TDkX
yKsnEQBQIIBmFSifBcoHuGn+5z7nFWGR66QuH1S5t84uMhdoDnv7TH9GWN2/KN1uRABAgQAaVyDJ/i/+aVmdeRPrtWARAfA2ZnxaHa0rIX3PCKu1RxBZIAAU
COCB/wODoFgVm9AqCAAAAABJRU5ErkJggg==
]==]
end
data=data:gsub("%s","")
local value,abc={},"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
for i=1,#abc do value[abc:byte(i)]=i-1 end
local out={}
for i=1,#data,4 do
local a,b,c,d=data:byte(i,i+3)
local n=value[a]*262144+value[b]*4096+(value[c]or 0)*64+(value[d]or 0)
local size=(c==61 and 1)or(d==61 and 2)or 3
out[#out+1]=string.char(math.floor(n/65536),math.floor(n/256)%256,n%256):sub(1,size)
end
writefile(file,table.concat(out))
end
return getcustomasset(file)
end
G.WORLDMAP= capriHex"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAzMwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMzMzMwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAMzMzMwAAAAAAAAAAAAEREREREREQAAAAAAARERERERERERAAAzMzAAAAAAERERERERERERERERERERERAAAREREREREREREAAzAAAAAAARERERERERERERERERERERAAAAAAAREREREREREQAAAAAAAAAREREREREREREREREREREAAAAAAAAAERERERERERAAAAAAABAREREREREREREREREREQAAAAAAAAAAABEREREREQAAAAAAABERERERERERERERERERAAAAAAAAAAAAABEREREREAAAAAAAARERERERERIiIiIiIREQAAAAAAAAAAAAABEiIRERAAAAAAAAAREAAAAAERERIiEREREAEAAAAAAAAAAAAAEiIREQAAAAAAAAAREREQAAAREREREREREBAAAAAAAAAAAAAAASIREQAAAAAAAAIiIiIiIiIBERERERERAAAAAAAAAAAAAAAAABEQAAAAAAAAAAIiIiIiICIiAREREREAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAIiIiIhESIAAAERAREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAERERERERAAAAEQARAAAAAAAAAAAAAAAAAAAAAAABEREAAAAAAREREREREAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEREQAAAAAAABERERAAAAAAAREREAAAAAAAAAAAAAAAAAAAABEREREAAAAAABERERAAAAAAABEREQAAAAAAAAAAAAAAAAAAABEREREQAAAAABERERAAAAAAAAAAABEAAAAAAAAAAAAAAAAAAAEREREQAAAAABEREQAAAAAAAAAAABEQAAAAAAAAAAAAAAAAAAAREREAAAAAABEREQAAAAAAAAAAEREQAAAAAAAAAAAAAAAAAAAREREAAAAAAAEREAAAAAAAAAABIiIRAAAAAAAAAAAAAAAAAAARERAAAAAAAAERAAAAAAAAAAABIiIREAAAAAAAAAAAAAAAAAEREAAAAAAAAAAQAAAAAAAAAAABEBERAAAAAAAAAAAAAAAAAAERAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMzMz"
function G.simpleGlobe(parent,x,y,d)
local N,rgb=28,Color3.fromRGB
local e=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(d,d),
BackgroundTransparency=1,ZIndex=3},parent)
local base={[0]={28,82,170},{62,128,62},{186,158,98},{228,236,244}}
local cells,cache={},{}
for gy=0,N-1 do
for gx=0,N-1 do
local nx,ny=(gx+0.5)/N*2-1,1-(gy+0.5)/N*2
local r=nx*nx+ny*ny
if r<=1 then
local nz=math.sqrt(1-r)
local light=math.clamp(0.2+0.95*(nx*-0.5+ny*0.45+nz*0.74),0.12,1.1)
local f=mk("Frame",{Position=UDim2.fromScale(gx/N,gy/N),Size=UDim2.fromScale(1/N+0.003,1/N+0.003),
BorderSizePixel=0},e)
cells[#cells+1]={f=f,lon=math.atan2(nx,nz)/(math.pi*2)*72,
row=math.clamp(math.floor((0.5-math.asin(ny)/math.pi)*36),0,35),
shade=math.floor(light*8),rim=1-nz}
end
end
end
local function color(kind,cloud,shade,rim)
local key=kind+cloud*4+shade*16+rim*256
local c=cache[key]
if not c then
local b,l,haze=base[kind],shade/8,rim*0.18
local function mix(v,sky)
v=v+(245-v)*cloud*0.33
return math.min(255,(v+(sky-v)*haze)*l)
end
local v=mix(b[1],120)*0.3+mix(b[2],180)*0.59+mix(b[3],255)*0.11
v=math.clamp((v-100)*1.5+165,0,255)
c=rgb(v,v,v)
cache[key]=c
end
return c
end
local function spin(t)
local turn,drift=t*16,t*21
for _,p in ipairs(cells)do
local col=math.floor(p.lon+turn)%72
local i=p.row*72+col+1
local u=(p.lon+drift)/72*math.pi*2
local n=math.sin(u*3+p.row*0.55)+math.sin(u*7-p.row*0.9)+math.sin(u*2+p.row*0.31)
local c=color(string.byte(G.WORLDMAP,i)-48,n>1.8 and 2 or(n>1.1 and 1 or 0),p.shade,p.rim>0.55 and 2 or 0)
if p.c~=c then
p.c=c
p.f.BackgroundColor3=c
end
end
end
spin(0)
return e,spin
end
function G.earthSheet()
if G.earthAsset then return G.earthAsset end
if not(writefile and getcustomasset)then return nil end
local ok,asset=pcall(function()
local file="capri_earth_hd_v3.png"
if isfile and isfile(file)then return getcustomasset(file)end
local F,COLS,ROWS=160,6,4
local floor,sqrt,clamp,char=math.floor,math.sqrt,math.clamp,string.char
local seed=12345
local function rnd()seed=(seed*1103+12345)%65536 return seed/65536 end
local NS=256
local noise={}
for i=1,NS*NS do noise[i]=0 end
for _,o in ipairs({{8,0.5},{16,0.27},{32,0.15},{64,0.08}})do
local n,a=o[1],o[2]
local g={}
for i=0,n*n-1 do g[i]=rnd()end
for y=0,NS-1 do
local fy=y/NS*n
local y0=floor(fy)
local ty=fy-y0
ty=ty*ty*(3-2*ty)
for x=0,NS-1 do
local fx=x/NS*n
local x0=floor(fx)
local tx=fx-x0
tx=tx*tx*(3-2*tx)
local p,q=(y0%n)*n,((y0+1)%n)*n
local top=g[p+x0%n]*(1-tx)+g[p+(x0+1)%n]*tx
local bot=g[q+x0%n]*(1-tx)+g[q+(x0+1)%n]*tx
local k=y*NS+x+1
noise[k]=noise[k]+(top*(1-ty)+bot*ty)*a
end
end
end
local function N(u,v)return noise[(floor(v)%NS)*NS+floor(u)%NS+1]end
local map=G.WORLDMAP
local function at(c,r)
r=r<0 and 0 or(r>35 and 35 or r)
return string.byte(map,r*72+c%72+1)-48
end
local R=F/2/1.09
local pts={}
for y=0,F-1 do
for x=0,F-1 do
local nx,ny=(x+0.5-F/2)/R,(F/2-y-0.5)/R
local r=nx*nx+ny*ny
local i=y*F+x
if r<=1 then
local nz=sqrt(1-r)
local lit=clamp(nx*-0.5+ny*0.42+nz*0.76,0,1)
pts[i]={lon=math.atan2(nx,nz)/(math.pi*2)*72,row=(0.5-math.asin(ny)/math.pi)*36,
light=0.2+1.02*lit,spec=math.max(0,lit)^18*110,haze=(1-nz)^2.5}
elseif r<1.18 then
local k=1-(sqrt(r)-1)/0.087
if k>0 then
local side=clamp((nx*-0.55+ny*0.5)/sqrt(r)+0.55,0.12,1)
pts[i]=char(235,floor(k*k*170*side))
end
end
end
end
local clear=char(0,0)
local sheet={}
for n=0,COLS*ROWS-1 do
local turn,drift=n*0.95,n*1.35
local out={}
for y=0,F-1 do
local row={}
for x=0,F-1 do
local p=pts[y*F+x]
if type(p)~="table" then
row[x+1]=p or clear
else
local col,lat=p.lon+turn,p.row
local c0,r0=floor(col-0.5),floor(lat-0.5)
local tx,ty=col-0.5-c0,lat-0.5-r0
local a,b,c,d=at(c0,r0),at(c0+1,r0),at(c0,r0+1),at(c0+1,r0+1)
local wa,wb,wc,wd=(1-tx)*(1-ty),tx*(1-ty),(1-tx)*ty,tx*ty
local land=(a>0 and wa or 0)+(b>0 and wb or 0)+(c>0 and wc or 0)+(d>0 and wd or 0)
local u,v=col/72*NS,lat/36*128
local fine=N(u*4,v*4)
land=land+(N(u*2+37,v*2+91)-0.5)*1.1+(fine-0.5)*0.35
local shade
if land>0.5 then
local kind,best=1,0
if a>0 and wa>best then kind,best=a,wa end
if b>0 and wb>best then kind,best=b,wb end
if c>0 and wc>best then kind,best=c,wc end
if d>0 and wd>best then kind,best=d,wd end
shade=kind==3 and 244 or(kind==2 and 212 or 172)
shade=shade+(N(u*3+11,v*3+5)-0.5)*210+(fine-0.5)*100
if land<0.58 then shade=shade+45 end
else
shade=66+(land>0.3 and(land-0.3)*190 or 0)+(fine-0.5)*34
end
local cu=(p.lon+drift)/72*NS
local cloud=(N(cu+N(u,v*2)*40,v*2.6+60)*0.7+N(cu*3,v*5)*0.3-0.54)*4.0
cloud=clamp(cloud,0,0.95)
shade=shade+(250-shade)*cloud
shade=shade*p.light+(land>0.5 and 0 or p.spec*(1-cloud))
shade=shade+(225-shade)*p.haze*math.min(1,p.light)
row[x+1]=char(floor(clamp(shade,0,255)),255)
end
end
out[y+1]=table.concat(row)
end
sheet[n+1]=out
task.wait()
end
local lines={}
for gy=0,ROWS-1 do
for y=1,F do
local parts={"\0"}
for gx=0,COLS-1 do parts[#parts+1]=sheet[gy*COLS+gx+1][y]end
lines[#lines+1]=table.concat(parts)
end
task.wait()
end
local raw=table.concat(lines)
local a,b=1,0
for i=1,#raw,4096 do
for _,v in ipairs({string.byte(raw,i,math.min(i+4095,#raw))})do
a=a+v
b=b+a
end
a,b=a%65521,b%65521
end
local zip={char(120,1)}
for i=1,#raw,65535 do
local part=string.sub(raw,i,i+65534)
zip[#zip+1]=char(i+65535>#raw and 1 or 0)..string.pack("<I2I2",#part,65535-#part)..part
end
zip[#zip+1]=string.pack(">I4",b*65536+a)
task.wait()
local crc={}
for n=0,255 do
local c=n
for _=1,8 do c=bit32.band(c,1)==1 and bit32.bxor(0xEDB88320,bit32.rshift(c,1))or bit32.rshift(c,1)end
crc[n]=c
end
local function chunk(kind,data)
local body,c=kind .. data,0xFFFFFFFF
for i=1,#body do
c=bit32.bxor(crc[bit32.band(bit32.bxor(c,string.byte(body,i)),255)],bit32.rshift(c,8))
if i%400000==0 then task.wait()end
end
return string.pack(">I4",#data)..body .. string.pack(">I4",bit32.bxor(c,0xFFFFFFFF))
end
writefile(file,char(137,80,78,71,13,10,26,10)
.. chunk("IHDR",string.pack(">I4I4",F*COLS,F*ROWS)..char(8,4,0,0,0))..chunk("IDAT",table.concat(zip))..chunk("IEND",""))
return getcustomasset(file)
end)
if ok then G.earthAsset=asset else warn("[Capri] earth: " .. tostring(asset))end
return G.earthAsset
end
function G.pixelGlobe(parent,x,y,d)
local sheet=G.earthSheet()
if not sheet then return G.simpleGlobe(parent,x,y,d)end
local e=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(d,d),
BackgroundTransparency=1,ZIndex=3},parent)
local layers={}
for i=1,2 do
layers[i]=mk("ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(1.09,1.09),
BackgroundTransparency=1,Image=sheet,ImageRectSize=Vector2.new(160,160),ZIndex=i},e)
end
local function frame(o,n)o.ImageRectOffset=Vector2.new(n%6*160,math.floor(n/6)*160)end
local function spin(t)
local f=math.clamp(t*9.5,0,22.999)
local n=math.floor(f)
frame(layers[1],n)frame(layers[2],n+1)
layers[2].ImageTransparency=1-(f-n)
end
spin(0)
return e,spin
end
G.PIECEART={
{"............","............",".....##.....","....####....","....#**#....",".....##.....","....####....",".....##.....",".....##.....","....####....","..########..",".##########."},
{"............",".....#.#....","....#####...","...##*####..","..#########.",".##########.",".####.#####.","......#####.",".....#####..","....######..","..########..",".##########."},
{".....**.....",".....##.....","....###.....","...###..#...","...##..##...","...#..###...","...######...","....####....",".....##.....","....####....","..########..",".##########."},
{"............",".##..##..##.",".##..##..##.",".##########.","..########..","...#*##*#...","...######...","...######...","...######...","..########..",".##########.",".##########."},
{"............",".*...**...*.",".#...##...#.",".##..##..##.",".##.####.##.",".##########.","..########..","..#*#**#*#..","...######...","...######...","..########..",".##########."},
{".....**.....","...******...",".....**.....","....####....",".##.####.##.","#####**#####","############",".##########.","..########..","...######...","..########..",".##########."},
}
G.FILMEYE= capriHex"NwABARM2AQEBEzgBAQETNwEBARI5AgEBEzYCAwESNQIBAhM2AwQBEjoDAQETNQQGARI0BAEBEzsEAgETXAQBARM0BQkBElwFAQESPQUBARNaBQIBEzMFAQITWgYDARI0BgoBEj4GAQETWAYCARNdBQEDEz8HAQETVgcCARMyBwEBE1gHBQESMwcMARJACAEBEzIIDgESVggIARJUCAIBEzEIAQITVAkKARJSCQIBEzIJDwESQQkBARMxChEBEkIKAQETTwoDARNSCgwBEjAKAQITMQsSARJPCw8BEkMLAgETTQsCARNeCAEFE0UMAQETSwwCARMVDAEBE00MEQESMAwVARIvDAEBE0kNAgETLw0XARIWDQUBExUNAQESRg0BARNLDRQBEi4NAQITFQ4GARIbDgQBE0cOAgETSQ4WARIvDhgBEh8PBQETOw8NARNIDxcBEhUPCgESLg8NARItDwEBE18NAQQTFRAPARIsEAEBEzcQFQETJBAEARNMEBMBEi0QCgESFA0BBRMoEQUBExUREwESNBEbARNPEREBEi0RBwESMRIhARMWEhsBElISDgESLxMlARMWExkBElQTDAESVRQLARIWFBgBEi4UJwETYBEBBRMsFRABE1cVCQESPBULARJHFRABExYVFgESOBYTARIWFhUBElgWCQESSxYNARMrFg0BE2EWAQITNRcZARIpFwwBE1oXBwESFhcTARJOFwwBE2EYGAETWxgGARIzGB0BElAYCwETFhgSARIoGAsBEzEZIQESUhkKARN5GQEBExYZEQESJxkKARNcGR0BEiYaCQETFhoQARIvGiUBEl0aGwESVBoJARMVEgEKE3gaAQITLhsnARJeGxoBElUbCQETFhsPARIlGwkBE1YcCQETFxwNARIkHAkBEy0cKQESXxwYARJ3HAECExcdDAESIx0IARNgHRcBElgdCAETKx0tARJZHggBEyIeCAETKh4vARIWHAEEE2EeFQISdh4BAhMXHgsCEkYfFAESKR8UARI9HwkBFSIfBwETWh8HARMXIAoBElsgBwETSiARARIoIBEBEmIgEwESOSARARUUIAMBEyEgBwETdSABAhMUIQwBEkwhDwESICEIARMRIQMBEyghDwESYyESARJbIQgBEzchFQEVDiIDARNjIhEBEjUiGQEVESIPARJOIg4BEiAiBwETXCIHARMnIg4BEnQiAQITNCMbARUOIxEBEmQjEAESHyMHARMKIwQBEyYjDgESTyMOARJdIwcBEwokFAESJSQOARJPJAMBAFIkDAESMyQcARUHJAMBE14kBwITZSQOAhJzJAECEx4kBwITTiUFAQAxJR0BFSUlDAESByUXARIEJQMBE1MlCwESBCYZARIBJgMBEyQmDAISZiYMAhJfJgcCE1QmCwISHSYHAhMwJh0CFXImAQITACcBARMBJxwBEk0mBwMAHSgGARMBKAEBE1QoDAESLygeARUCKBsBEmYoCwESYCgGARMjKAwBEnEoAQITZykKARJOKQUBABwpBwETVSkLARICKQEBEwMpGQESIykLARJgKQcBE1MpAgEVLikgARVPKgMBAC0qIgEVAyoBARNSKgQBFXAqAgETZyoJARIEKhgBEiIqCwISHCoGAhNhKgYCE1YqCwISZysLARItKxEBFQUrFwESRSsRARUEKwEBEz4rBwEAcisBARM8LAsBAEcsEAEVYSwHARNoLAsBEgYsFQESVywKARIiLAoBEiwsEAEVcywCARMbLAcBEwUsAQETOy0NAQAHLRQBEiEtCwESSC0PARVXLQsBEnUtAgETaC0NARIGLQEBEywtDwEVCC4TARJoLg8BEgcuAQETdy4BARNiLQYDExstBgMTOS4RAgArLg4CFUouDgIVCC8BARNoLxABEngvAgETCS8SARJYLgoDEiEuCgMSYjAHARMrMA0BFTgwEwEACTABARMaMAcBE2kwEQESejACARNLMA0BFQowEAESfDEBARMgMQsBEgsxDwESKzEMARUKMQEBE0wxDAEVWDELARJpMRMBEjcxFQIAKjINARUMMg4BEkwyDQEVfTICARNpMhQBEgsyAQETDDMBARNpMxYBEg0zDQESfzMCAROBNAEBEw40DAESaTQYARINNAEBEw81CwESgjUCARNpNRkBEg41AQETDzYBARNpNhsBEhA2CgEShDYBARMPNwsBEoI3AgETaTcZARIONwEBEw44DAESgDgCARNpOBcBEg04AQETTTMMBxUqMwwHFTYzFwcAfzkBARMMOQEBE2k5FgESDTkNARJZMgoJEiAyCgkSKjoNARUMOg4BEkw6DQEVfToCARNpOhQBEgs6AQETGjEGCxNjMQYLEzc6FQIAezsCARMgOwsBEgs7DwESKzsMARUKOwEBE0w7DAEVWDsLARJpOxIBEmI8BwETKzwNARU4PBMBAAk8AQETaTwQARIaPAcBE3k8AgETSzwNARUKPBABEmg9DwESBz0CARMJPRIBEnc9AgETWDwKAxIhPAoDEjk9EQIAKz0OAhVKPQ4CFQc+FAESdT4CARNoPg0BEgY+AQETYj0GAxMbPQYDEzs/DQEAIT8LARJXPwsBEkg/DwEVaD8MARIGPxUBEnQ/AQETBT8BARMsPw8BFQVAFgESPEALAQBHQBABFWFABwETV0AKARIiQAoBEnJAAgETLEAQARUEQAEBE2hACgESG0AHARNwQQIBEy1BEQEVA0EBARNFQREBFT5BBwEAZ0EJARIEQRgBEiJBCwISHEEGAhNhQQYCE1ZBCwISAkIBARMDQhkBEi1CKQEVZ0IKAhJxQgECEy5DJwEVAUMBARMcQwcBE1VDCwESAkMaARIjQwsBEmBDBwETHUQGARMARAEBE1REDAESL0QlARVgRAYBEyNEDAESAUQcARJmRAwCEnJEAQITBEUZARIBRQMBEyRFDAISX0UHAhMwRSMCFR1FBwITU0UMAhJmRg0BEgRGAwETB0YWARJzRgECEwpHFAESMUchARVSRwwBEiVHDAESZUcOARIHRwMBE15HBwITHkcHAhMOSBABEiVIDgESM0gdARUKSAQBE2VIDwESUEgOARJ0SAECEzRJGwEVDkkDARMRSQ4BEmRJEAESH0kHARMmSQ4BEk9JDgESXUkHARM1ShkBFU5KDgESIEoHARNcSgcBExFKAwETFEoMARInSg4BEnVKAQITY0oSAhJbSwgBE0xLDwESIEsIARMoSw8BEhRLAwETN0sVARUXSwkBEhdMCgESW0wHARNiTBQBEkpMEQESKEwRARI5TBEBFSFMBwETdkwBAhNGTRQBEmFNFQESKU0UARI9TQkBFSJNBwETWk0HARMXTQsCEllOCAETIk4IARNhThYBEipOLwESFkwBBBN3TgECExdPDAESI08IARNgTxcBElhPCAETK08tARJWUAkBE19QGQESJFAJARMWUA4BEi1QKQESeFABAhMuUScBEl5RGgESVVEJARMWUQ8BEiVRCQETXVIcARImUgkBExZSEAESeVIBARMvUiUBElRSCQETYVMYARMxUyEBElJTCgETFlMRARInUwoBE1xTBQESW1QGARIzVB0BElBUCwETFlQSARIoVAsBE2FUAQITNVUZARIpVQwBE1pVBwESFlUTARJOVQwBEzhWEwESFlYVARJYVggBEktWDQETK1YNARMsVxABE1dXCQESPFcLARJHVxABExZXFgESVVgLARIWWBgBEi5YJwETFVABChMvWSUBExZZGQESVFkMARJgVgEFEzFaIQETKFoFARMVWhMBElJaDgESLVoEARIVWw8BEixbAQETNFsbARNPWxABEiRbBAETLVsHARIfXAUBExVcCgESN1wVARNMXBMBEi1cAQETLlwJARIVXQYBEhtdBAETO10OARMvXQwBEkldFgESFFoBBRNfWwEEEy5dAQITSV4CARMvXhcBEhZeBQETFV4BARJGXgIBE0teFAESRV8BARNLXwIBExVfAQETTV8RARIwXxUBEi9fAQETMWASARJPYA8BEkNgAgETTWACARMwYAECEzFhEQESQmEBARNPYQMBE1JhDAESVGIKARJSYgIBEzJiDwESQWIBARNeXwEFEzFiAQITQGMBARMyYw4BElZjCAESVGMCARM/ZAEBE1ZkAgETMmQBARNYZAUBEjNkDAESWmUDARI0ZQoBEj5lAQETWGUCARNdZAEDEzNlAQITNGYJARJcZgEBEj1mAQETWmYCARM1ZwYBEjRnAQETO2cCARNcZwEBEzZoBAESOmgBARM1aAECEzlpAQETNmkDARI2agEBEzhqAQETN2oBARI3awEBEw=="
function G.drawFilmEye(parent)
local greys={255,0,19,36,59,90,135,104,42,77,140,92,159,176,93,128,151,216,13,186,104,104,99,8,20,35,54,84}
local d=G.FILMEYE
for i=1,#d,10 do
local x,y,w,h,c=tonumber(d:sub(i,i+1),16),tonumber(d:sub(i+2,i+3),16),tonumber(d:sub(i+4,i+5),16),
tonumber(d:sub(i+6,i+7),16),tonumber(d:sub(i+8,i+9),16)
local v=greys[c+1]
mk("Frame",{Position=UDim2.fromScale(x/133,y/108),Size=UDim2.fromScale(w/133+0.002,h/108+0.002),
BackgroundColor3=Color3.fromRGB(v,v,v),BorderSizePixel=0,ZIndex=2},parent)
end
end
function G.drawPiece(parent,n,x,y,size,z)
local holder=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(x,y),
Size=UDim2.fromScale(size,size),BackgroundTransparency=1,ZIndex=z},parent)
for pass=1,2 do
local grow=pass==1 and 0.03 or 0
for r,row in ipairs(G.PIECEART[n])do
for first,after in row:gmatch("()[#*]+()")do
mk("Frame",{Position=UDim2.fromScale((first-1)/12-grow,(r-1)/12-grow),
Size=UDim2.fromScale((after-first)/12+grow*2,1/12+grow*2),BorderSizePixel=0,ZIndex=pass,
BackgroundColor3=pass==1 and Color3.new(1,1,1)or Color3.new(0,0,0)},holder)
end
end
end
return holder
end
G.SHOCKFACE= capriHex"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"
function G.shockImage(mode)
if not(writefile and getcustomasset)then return nil end
local ok,asset=pcall(function()
local PAL={{255,255,255},{0,0,0},{22,14,34},{42,28,62},{70,46,98},{108,72,140},{160,112,188},{255,25,115},{120,0,55},{205,10,90},{255,80,145},{20,130,80},{40,225,130},{0,255,235},{0,130,150},{27,172,166},{150,150,160},{215,215,222},{14,10,22},{70,255,130},{255,25,115},{46,106,255},{120,60,255},{8,8,12},{20,18,28},{36,32,48},{56,50,72},{86,78,108}}
local W,H,d,px=130,81,G.SHOCKFACE,{}
for i=1,#d,10 do
local x,y,w,h,c=tonumber(d:sub(i,i+1),16),tonumber(d:sub(i+2,i+3),16),tonumber(d:sub(i+4,i+5),16),
tonumber(d:sub(i+6,i+7),16),tonumber(d:sub(i+8,i+9),16)
local p=PAL[c+1]
local v=math.floor(p[1]*0.3+p[2]*0.59+p[3]*0.11)
if mode== "white" then v=255 elseif mode== "black" then v=0 end
for yy=y,math.min(y+h,H)-1 do
for xx=x,math.min(x+w,W)-1 do px[yy*W+xx]=string.char(v,v,v,255)end
end
end
local raw={}
for y=0,H-1 do
raw[#raw+1]=string.char(0)
for x=0,W-1 do raw[#raw+1]=px[y*W+x]or string.char(0,0,0,0)end
end
raw=table.concat(raw)
local a,b=1,0
for i=1,#raw do
a=(a+string.byte(raw,i))%65521
b=(b+a)%65521
end
local crcTable={}
for n=0,255 do
local c=n
for _=1,8 do c=bit32.band(c,1)==1 and bit32.bxor(0xEDB88320,bit32.rshift(c,1))or bit32.rshift(c,1)end
crcTable[n]=c
end
local function chunk(kind,data)
local body,c=kind .. data,0xFFFFFFFF
for i=1,#body do
c=bit32.bxor(crcTable[bit32.band(bit32.bxor(c,string.byte(body,i)),255)],bit32.rshift(c,8))
end
return string.pack(">I4",#data) .. body .. string.pack(">I4",bit32.bxor(c,0xFFFFFFFF))
end
local zlib=string.char(120,1,1) .. string.pack("<I2I2",#raw,65535-#raw) .. raw .. string.pack(">I4",b*65536+a)
local file= "capri_shock_v6_" .. mode .. ".png"
writefile(file,string.char(137,80,78,71,13,10,26,10)
.. chunk("IHDR",string.pack(">I4I4",W,H) .. string.char(8,6,0,0,0)) .. chunk("IDAT",zlib) .. chunk("IEND", ""))
return getcustomasset(file)
end)
return ok and asset or nil
end
function G.shockFace(parent,mode,z)
local holder=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,ZIndex=z},parent)
local asset=G.shockImage(mode)
local img
if asset then
img=mk("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=asset},holder)
pcall(function()img.ResampleMode=Enum.ResamplerMode.Pixelated end)
end
return holder,img
end
G.FILMHALF= capriHex"NwABARM2AQEBEzgBAgETNwEBARI2AgQBEjoCAQETNQIBARM1AwYBEjQDAQETOwMCARNcAwEBEzQECQESXAQBARJZBAMBEz0EAQETMwQBARNdBAECE1YFAwETWQUEARIyBQEBEzMFCwESPgUCARMyBg4BElYGCAESQAYCARNTBgMBEzEGAQITUAcDARMyBxABEkIHAQETUwcLARIxCBIBEk0IAwETMAgBARNDCAIBE1AIDgESXgYBBBNFCQEBExUJAQETTQkRARIwCRUBEkoJAwETLwkBARMuCgEBE0oKFQESLwoXARJGCgQBExUKAQESFgoIARMuCzEBEhULCQESHgsHARMtCwEBE18KAQMTFQwQARItDDIBEiUMCAETFAoBBBMVDUsBEmANAQQTFg5KAxJhEQEBExYRSwISYRIYARMWE2MBEnkTAQETFQ4BBxN4FAEBExYUYgESdxUBAhMXFWACEhYVAQMTdhcBARMXF18BEnUYAQETOBgTARMXGCEBEksYKgESExgEARMxGSEBExMZHgESDhkFARNSGSIBEnQZAQITVxodARIKGgQBEywaDQETShoNARM5GhEBEg4aHgESKRsJARNRGwkBEzIbHwEScxsBARMFGwUBEwobHwESWhsZARIuHCcBEgUcIQESARwEARMmHAgBE1UcCAETXRwVARJyHAEBEwAdAQETWB0HARNfHRIBEgEdIwESJB0HARMrHS0BEnEdAQITAR4BARNhHhABEgIeIAESKR4RARIiHgcBE1oeBwETOh4PARVJHhEBEjUfGQEVTh8OARIgHwcBE1wfBwETYx8NARIEHxwBEnAfAgETJx8OARICHwIBEx8gBgETBSAaARJOIAUBAGQgDgESMiAcARVyIAIBEyUgDQESBCABARNTIAsBEl4gBgETJCEMARJfIQYBE1QhCwESBiEYARIeIQYBE2UhDwESMCEdARUFIQEBE3QhAwETTSEHAgAGIgIBEx0iBgETZiIRARIIIhUBElUiCwESLiIfARVgIgYBEyMiCwESdyICARNUIgEBFVMjAwEVTiMFAQAiIwsBEggjAQETRiMIARVnIxIBEj0jCQEAHCMGARMJIxMBEnkjAgETLSMQARVhIwYBE1YjCwESISQLARILJBABElckCwESOSQRAQBKJA0BFXskAgETaCQTARIsJA0BFQkkAgETYiQGAhMbJAYCEyslDQEVCyUBARN9JQMBEzglEwEADCUPARJYJQoBEmglFQESSyUNARUhJQoBEiomDQEVDCYBARM3JhUBAEwmDQEVgCYCARMNJg0BEmkmFwESDycLARKCJwIBEw0nAgETaScZARJNJwwCFSonDAIVNicXAgAPKAEBE2koGwESECgKARKEKAEBE1kmCgQSGiYGBBNjJgYEEyAmCgQSgSkDARMPKQsBEiopDQEVDSkCARM3KRUBAEwpDQEVaSkYARIrKg0BFQwqAQETOCoTAQBoKhcBElgqCgESfyoCARMNKg4BEksqDQEVISoKARJiKgYCExsqBgITISsLARJXKwsBEnwrAwETOSsRAQBKKw0BFWgrFAESCisCARMMKw8BEiwrDQEVIiwLARI9LAkBAGcsEwESCSwBARMcLAYBEwosEgESLSwQARVhLAYBE3osAgETViwLARJGLBABFR0tBgETZi0RARIuLScBFQctAgETVS0LARJgLQYBEyMtCwESCS0UARJ3LQMBEyQuDAESXy4GARN1LgIBEx4uBgETBy4XARJlLhABElMuDAESMC4jARUGLgEBEwQvAgETHy8GARNyLwMBE2QvDgESBi8ZARIlLw0BEjIvHwEVUS8NARJeLwYBEzUwGQEVTjAOARIgMAcBEwMwAQETXDAHARNjMA0BEgQwHAEScDACARMnMA4BEmExEAESATECARMDMR8BEikxEQESIjEHARNaMQcBEzoxDwEVSTERARJxMQECEwAyAQETWDIHARNfMhIBEgEyIwESJDIHARMrMi0BEi4zJwESBTMhARIBMwQBEyYzCAETVTMIARNdMxUBEnIzAQETKTQJARNRNAkBEzI0HwESczQBARMFNAUBEwo0HwESWjQZARJXNR0BEgo1BAETLDUNARNKNQ0BEzk1EQESDjUeARJ0NQECEzE2IQETEzYeARIONgUBE1I2IgESdTcBARM4NxMBExc3IQESSzcqARITNwQBE3Y4AQETFzhfARIWOAEDE3c5AQITFzlgAhJ4OwEBExY7YgESFjxjARJ5PAEBE2E9GAETFj1LAhJhPgEBExU7AQcTFj9KAxJgPwEEExVCSwESFUMQARItQzIBEiVDCAETLkQxARIVRAkBEh5EBwETLUQBARMUQgEEE19DAQMTLkUBARNKRRUBEi9FFwESRkUEARMVRQEBEhZFCAETRUYBARMVRgEBE01GEQESMEYVARJKRgMBEy9GAQETMUcSARJNRwMBEzBHAQETQ0cCARNQRw4BElBIAwETMkgQARJCSAEBE1NICwESXkYBBBMxSAECEzJJDgESVkkIARJASQIBE1NJAwETVkoDARNZSgQBEjJKAQETM0oLARI+SgIBE11KAQITNEsJARJcSwEBEllLAwETPUsBARMzSwEBEzVMBgESNEwBARM7TAIBE1xMAQETNk0EARI6TQEBEzVNAQETNk4BARM4TgIBEzdOAQESN08BARM="
function G.eyeImage(name,d,H)
if not(writefile and getcustomasset)then return nil end
local ok,asset=pcall(function()
local PAL={{255,255,255},{0,0,0},{22,14,34},{42,28,62},{70,46,98},{108,72,140},{160,112,188},{255,25,115},{120,0,55},{205,10,90},{255,80,145},{20,130,80},{40,225,130},{0,255,235},{0,130,150},{27,172,166},{150,150,160},{215,215,222},{14,10,22},{70,255,130},{255,25,115},{46,106,255},{120,60,255},{8,8,12},{20,18,28},{36,32,48},{56,50,72},{86,78,108}}
local W,px=133,{}
for i=1,#d,10 do
local x,y,w,h,c=tonumber(d:sub(i,i+1),16),tonumber(d:sub(i+2,i+3),16),tonumber(d:sub(i+4,i+5),16),
tonumber(d:sub(i+6,i+7),16),tonumber(d:sub(i+8,i+9),16)
local p=PAL[c+1]
local v=math.floor(p[1]*0.3+p[2]*0.59+p[3]*0.11)
local s=string.char(v,v,v,255)
for yy=y,math.min(y+h,H)-1 do
for xx=x,math.min(x+w,W)-1 do px[yy*W+xx]=s end
end
end
local raw={}
for y=0,H-1 do
raw[#raw+1]=string.char(0)
for x=0,W-1 do raw[#raw+1]=px[y*W+x]or string.char(0,0,0,0)end
end
raw=table.concat(raw)
local a,b=1,0
for i=1,#raw do
a=(a+string.byte(raw,i))%65521
b=(b+a)%65521
end
local crcTable={}
for n=0,255 do
local c=n
for _=1,8 do c=bit32.band(c,1)==1 and bit32.bxor(0xEDB88320,bit32.rshift(c,1))or bit32.rshift(c,1)end
crcTable[n]=c
end
local function chunk(kind,data)
local body,c=kind .. data,0xFFFFFFFF
for i=1,#body do
c=bit32.bxor(crcTable[bit32.band(bit32.bxor(c,string.byte(body,i)),255)],bit32.rshift(c,8))
end
return string.pack(">I4",#data) .. body .. string.pack(">I4",bit32.bxor(c,0xFFFFFFFF))
end
local zlib=string.char(120,1,1) .. string.pack("<I2I2",#raw,65535-#raw) .. raw .. string.pack(">I4",b*65536+a)
local file= "capri_" .. name .. "_v1.png"
writefile(file,string.char(137,80,78,71,13,10,26,10)
.. chunk("IHDR",string.pack(">I4I4",W,H) .. string.char(8,6,0,0,0)) .. chunk("IDAT",zlib) .. chunk("IEND", ""))
return getcustomasset(file)
end)
return ok and asset or nil
end
function G.brilliantIntro(order)
local rgb,fs,V2=Color3.fromRGB,UDim2.fromScale,Vector2.new
local white,teal,ink=rgb(255,255,255),rgb(30,215,200),rgb(8,40,48)
local cam=workspace.CurrentCamera
if not cam then return end
local oldType,oldCF,oldFov=cam.CameraType,cam.CFrame,cam.FieldOfView
local view=cam.ViewportSize
local S=math.min(view.X,view.Y)
local rng=Random.new()
local skip,gui,grade=false,nil,nil
local function clamp(x)return math.clamp(x,0,1)end
local function ease(x)x=clamp(x)return x*x*(3-2*x)end
local function out(x)return 1-(1-clamp(x))^3 end
local function back(x)x=clamp(x)-1 return 1+2.7*x^3+1.7*x^2 end
local ok,err=pcall(function()
gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=order,IgnoreGuiInset=true,ResetOnSpawn=false,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
grade=mk("ColorCorrectionEffect",{Name="CapriIntroGrade"},Lighting)
local catch=mk("TextButton",{Size=fs(1,1),BackgroundTransparency=1,Text="",ZIndex=1},gui)
catch.MouseButton1Click:Connect(function()skip=true end)
local function box(w,h,color,z,round)
local f=mk("Frame",{AnchorPoint=V2(0.5,0.5),Position=fs(0.5,0.45),Size=UDim2.fromOffset(w,h),
BackgroundColor3=color,BorderSizePixel=0,ZIndex=z},gui)
if round then mk("UICorner",{CornerRadius=UDim.new(round,0)},f)end
return f
end
local top,bottom=box(0,0,Color3.new(0,0,0),8),box(0,0,Color3.new(0,0,0),8)
top.AnchorPoint,top.Position=V2(0.5,0),fs(0.5,0)
bottom.AnchorPoint,bottom.Position=V2(0.5,1),fs(0.5,1)
local lines={}
for i=1,36 do
local f=box(10,2,i%3==0 and teal or white,2)
mk("UIGradient",{Transparency=NumberSequence.new(1,0)},f)
lines[i]={f=f,a=i/36*math.pi*2+rng:NextNumber(-0.08,0.08),o=rng:NextNumber()}
end
local rings={}
for i=1,3 do
local f=box(0,0,white,3,1)
f.BackgroundTransparency=1
rings[i]={f=f,s=mk("UIStroke",{Color=i==2 and white or teal,Thickness=S*0.014/i,Transparency=1},f)}
end
local badge=box(0,0,teal,4,0.22)
local rim=mk("UIStroke",{Color=white,Thickness=math.max(3,S*0.012)},badge)
mk("UIGradient",{Rotation=90,Color=ColorSequence.new(white,rgb(140,190,190))},badge)
local mark=mk("TextLabel",{AnchorPoint=V2(0.5,0.5),Position=fs(0.5,0.5),Size=fs(0.7,0.7),
BackgroundTransparency=1,Text="!!",TextColor3=white,TextStrokeColor3=ink,TextStrokeTransparency=0,
TextScaled=true,Font=Enum.Font.Arcade,ZIndex=5},badge)
local letters={}
for i=1,9 do
letters[i]=mk("TextLabel",{AnchorPoint=V2(0.5,0.5),Size=UDim2.fromOffset(S*0.1,S*0.14),
BackgroundTransparency=1,Text=("BRILLIANT"):sub(i,i),TextColor3=white,TextStrokeColor3=ink,
TextStrokeTransparency=0,TextTransparency=1,TextScaled=true,Font=Enum.Font.Arcade,ZIndex=6},gui)
end
local gems={}
for i=1,14 do gems[i]=box(S*0.018,S*0.018,i%2==0 and white or teal,5)end
local flash=box(0,0,white,20)
flash.Size,flash.Position,flash.BackgroundTransparency=fs(1,1),fs(0.5,0.5),1
local head=player.Character and player.Character:FindFirstChild("Head")
local goal=oldCF
if head then
local look=head.CFrame.LookVector
look=Vector3.new(look.X,0,look.Z)
look=look.Magnitude>0.01 and look.Unit or Vector3.new(0,0,-1)
goal=CFrame.lookAt(head.Position+look*9+Vector3.new(0,0.8,0),head.Position)
cam.CameraType=Enum.CameraType.Scriptable
end
local t0=os.clock()
local stamp=C.camStamp
while RUN.on and not skip and C.camStamp==stamp do
local t=os.clock()-t0
if t>=2.6 then break end
local zoom=ease(t/0.7)
local hit=t>=0.7 and math.exp(-(t-0.7)*7)or 0
local dive=clamp((t-2.05)/0.55)^3
if head then
local shake=hit*0.4
cam.CFrame=oldCF:Lerp(goal,zoom)*CFrame.new(rng:NextNumber(-shake,shake),rng:NextNumber(-shake,shake),-dive*5)
*CFrame.Angles(0,0,math.rad(math.sin(zoom*math.pi)*9+dive*25))
end
cam.FieldOfView=oldFov+(40-oldFov)*zoom-12*hit-22*dive
grade.Saturation=-ease((t-0.9)/1.4)
grade.Contrast=0.35*ease((t-0.9)/1.4)
local bar=view.Y*0.11*out(t/0.35)
top.Size,bottom.Size=UDim2.new(1,0,0,bar),UDim2.new(1,0,0,bar)
for _,l in ipairs(lines)do
local q=(t*1.8+l.o)%1
local r=S*(1.05-0.6*q)
l.f.Position=UDim2.new(0.5,math.cos(l.a)*r,0.45,math.sin(l.a)*r)
l.f.Size=UDim2.fromOffset(S*(0.08+0.22*q),2)
l.f.Rotation=math.deg(l.a)+180
l.f.BackgroundTransparency=t<0.7 and 0.1 or 0.55
end
local slam=clamp((t-0.55)/0.15)
local d=S*0.3*(1+3*(1-slam)^2+0.18*hit+9*dive)
badge.Visible=slam>0
badge.Size=UDim2.fromOffset(d,d)
badge.Rotation=45*(1-back((t-0.55)/0.4))+math.sin(t*5)*3+dive*90
rim.Transparency=dive
mark.TextTransparency,mark.TextStrokeTransparency=dive,dive
for i,r in ipairs(rings)do
local q=clamp((t-0.7-(i-1)*0.12)/0.7)
local w=S*(0.3+1.3*out(q))
r.f.Size=UDim2.fromOffset(w,w)
r.s.Transparency=q<=0 and 1 or q
end
for i,l in ipairs(letters)do
local p=clamp((t-0.95-i*0.05)/0.25)
l.Position=UDim2.new(0.5,(i-5)*S*0.098,0.74,-S*0.25*(1-back(p))+math.sin(t*10-i*0.8)*S*0.008)
l.TextTransparency=math.max(1-p,dive)
l.TextStrokeTransparency=l.TextTransparency
local shine=math.abs(t*11-13-i)<0.8
l.TextColor3=shine and teal or white
end
for i,g in ipairs(gems)do
local q=out((t-0.7)/0.6)
local a=i/14*math.pi*2+t*1.6
local r=S*(0.34+0.04*math.sin(t*6+i))*q
g.Position=UDim2.new(0.5,math.cos(a)*r,0.45,math.sin(a)*r*0.75)
g.Rotation=45+t*200
g.BackgroundTransparency=t<0.7 and 1 or dive
end
flash.BackgroundTransparency=math.min(1-0.8*hit,1-ease((t-2.25)/0.3))
C.touch()
RunService.RenderStepped:Wait()
end
for _,o in ipairs(gui:GetChildren())do
if o~=flash then o:Destroy()end
end
flash.BackgroundTransparency=0
end)
if not ok then warn("[Capri] brilliant intro: "..tostring(err))end
cam.CameraType,cam.CFrame,cam.FieldOfView=oldType,oldCF,oldFov
if grade then grade:Destroy()end
return gui
end
function G.worldCut()
if C.locked or C.inScene or not(U.gui and C.on)then return end
local ART={
rim="iVBORw0KGgoAAAANSUhEUgAAAKgAAACQCAQAAAA2a+j/AAACiUlEQVR42u3d0ZaCMAxFUS+r///LmbdxDYOQlrSm5eRZRTZJ0yKI7EVExgYBoIACSgAKKKAEoIACSgAKKKCAEoAC+pAoy+zJ/zPlIkMp+cT5CegayCXBbir7uDhbU7IDJpuz4LN0+T2pJa2YScfQqS8VKGkQ1YxpmQ5cSZSXCt/F91BS1wq1Ami/UreRW5t76WlfO0jLgaZtXAXK2JCN2GVNNylqbkvboKyyX0i9lo4ysBxtfc7xY+jyF0xzghnQ3JUEKBkKKKDE89byI9qS3Ks/QPt1+hK2MXEEYjOUm0abQGGjywMKKAEooMlCgA7h3E+bmK53n4caqAdJZp/TzlPyxnTev7jZ3B9iDAHRXZ5M7TBtMnI0eh5KljKxB3QZUMbH8AyFNLzkIQ0fQyGlKWUHJUfDMxTSxji7aYE1kcOPMbQr5/VtNWRpBaYnQxlLK10KuRnBeF7yUN6g/QsK5W1WLri9Ewe/szFtimIFdOzSkwAUUEAJQAEFlDhZKbX//xxxsvSE9c7y3uEG7YXhVYYSTZSAhkL6QSn4S0T/GApmNSrz0Jpw3GUAaDAqoG2ogLKWB5QAFNDZQblULDxDIQ0veYEaP4ZC6vZoezCALY5l7clFlz9KFrUPf4B668/ZS1qfBWLJi/buN0z+LJCRDU8hnzv1/9gr8eFJBSr3a2LmuvtPeeDDphW4+8qRr5m6vDq8V+uAquEV6rAtPSVDFXTm4PodQ0nLlwr3PKcsfGuWHVSds9eCv4U+/jdqMLW6Hjq7AWFfPqhpSj6K4fysT9oTiltSzmSToSwl32fYSH26W1xgt+5KCVACUEABBZQAFFBACUABBZQAFFBACUABBRRQAlBAASXq4weEGmZZyOHp4gAAAABJRU5ErkJggg==",
spark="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",
boom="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",
streak="iVBORw0KGgoAAAANSUhEUgAAAgAAAAAYCAQAAAAma42uAAACMklEQVR42u2c25LCIBBESdX+YvuR9ke6D6tbksxwE2JCuh8sL0hMoA8zOrg8giRJV9WPLsEkQvSIiRbM9EJdTAFAOrKlsbm1RbcvboyOgGcrPl9v+cQvgAgiJ9GiFKCLSdmpH5iGHaOXUWEe71ZxTvg3v9W/DTWsMEVBQwA4nrmRmJpYTXomYdCygn9br1gAxqf1oos+ULKuYi/YKuWZGACommop28O0gm19aVyMYo8rI1jEgGI2nliPMZsSlxFAEgAyloa5QsANZEdMSFn/PPigY/025HizshwgOBoyxgMAze+BDClNAB0LPEy2PiUA9lqFJWnudCf3HUjXxKMdACgOqyRJ+gwKKGhjP8M6AJzl+2lJkupAYkYWywMyvCRdMrJgCMvjng0yJEmaNLmIUwA4mb7gIEmTpgBlXVggoDAhSbva2KprYNlab6t/HQAK26D4pAUWaeY1OeecodUC36wEhAkCuxo8rjKI26gCQTqDwYtX5T01416AfjCgu4VH2tdK7/f88a2vDM2V2+R/Zz+4wa8GAD/RQLX1c9tJUjlY63HPb1cmrhcaemN2fL14MVfzrw3IQduBbUNzSO+fRxB/hkC4V4WhSKyXzFpla29vBS77BwEURmi3DqNgH0nGFwAOE5ugyvqxjdK2pms8GslNHgLbDdHvG2JZvZU2FcjLogLA5WIPP3XwDPFu27Yd7aEQKUz+ewI/Onts3i/zCwBSBT7YsTdssmrZUQCQJGlO/QKL+MoIQj4w5gAAAABJRU5ErkJggg==",
cocky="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",
glare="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",
joy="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",
shock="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",
sil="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",
tired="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",
}
local img={}
local ready=pcall(function()
local A="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local V={}
for i=1,64 do V[A:byte(i)]=i-1 end
for name,data in pairs(ART)do
local file="capri_px_"..name.."_v12.png"
if not isfile(file)then
local out,acc,bits={},0,0
for i=1,#data do
local v=V[data:byte(i)]
if v then
acc,bits=acc*64+v,bits+6
if bits>=8 then
bits=bits-8
local div=2^bits
out[#out+1]=string.char(math.floor(acc/div))
acc=acc%div
end
end
if i%20000==0 then task.wait()end
end
writefile(file,table.concat(out))
end
img[name]=getcustomasset(file)
end
end)
if C.locked or C.inScene then return end
G.earthSheet()
if C.locked or C.inScene then return end
C.locked,C.inScene=true,true
C.dtok,C.tok=(C.dtok or 0)+1,(C.tok or 0)+1
local wasVisible=U.root.Visible
local panelOpen=panel~=nil and panel.Visible
local gui,music,rf
local ok,err=pcall(function()
local fs,V2,rgb=UDim2.fromScale,Vector2.new,Color3.fromRGB
local black,white,grey=rgb(0,0,0),rgb(255,255,255),rgb(120,120,120)
U.bubble.Visible,U.root.Visible=false,false
if panel then panel.Visible=false end
local r=espContainer.Parent:FindFirstChild("Rayfield")
if r and r.Enabled then rf=r r.Enabled=false end
gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=61,IgnoreGuiInset=true,ResetOnSpawn=false,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local skip=false
local back=mk("TextButton",{Size=fs(1,1),BackgroundColor3=black,BorderSizePixel=0,Text="",AutoButtonColor=false,Visible=false},gui)
back.MouseButton1Click:Connect(function()skip=true end)
local view=workspace.CurrentCamera.ViewportSize
local S=math.floor(math.min(view.X,view.Y))
local stage=mk("Frame",{AnchorPoint=V2(0.5,0.5),Position=fs(0.5,0.5),Size=UDim2.fromOffset(S,S),
BackgroundColor3=black,BorderSizePixel=0,ClipsDescendants=true},back)
local function box(par,x,y,w,h,col,z,round,rot)
local f=mk("Frame",{AnchorPoint=V2(0.5,0.5),Position=fs(x,y),Size=fs(w,h),BackgroundColor3=col,
BorderSizePixel=0,ZIndex=z or 1,Rotation=rot or 0},par)
if round then mk("UICorner",{CornerRadius=UDim.new(round,0)},f)end
return f
end
local function word(par,str,x,y,w,h,col,z)
return mk("TextLabel",{AnchorPoint=V2(0.5,0.5),Position=fs(x,y),Size=fs(w,h),BackgroundTransparency=1,
Text=str,TextColor3=col,TextScaled=true,Font=Enum.Font.Arcade,ZIndex=z or 1},par)
end
local function group(par,x,y,w,h,z)
return mk("Frame",{AnchorPoint=V2(0.5,0.5),Position=fs(x,y),Size=fs(w,h),BackgroundTransparency=1,ZIndex=z or 2},par)
end
local function gray(c)
local v=c.R*0.3+c.G*0.59+c.B*0.11
v=v>0.12 and math.min(1,v*1.25+0.15)or v
return Color3.new(v,v,v)
end
pcall(D.set,"chibi")
local function head(par,x,y,size,z,pose)
local asset=img[pose or "cocky"]
if asset then
local o=mk("ImageLabel",{AnchorPoint=V2(0.5,0.665),Position=fs(x,y),Size=fs(size*1.96,size*1.96*128/152),
BackgroundTransparency=1,Image=asset,ZIndex=z or 4},par)
pcall(function()o.ResampleMode=Enum.ResamplerMode.Pixelated end)
return o
end
local h=D.root:Clone()
for _,o in ipairs(h:GetDescendants())do
if o:IsA("UIStroke")then o.Color=gray(o.Color)
elseif o:IsA("GuiObject")then
o.BackgroundColor3=gray(o.BackgroundColor3)
if o:IsA("TextLabel")then o.TextColor3=gray(o.TextColor3)end
end
end
h.AnchorPoint,h.Position,h.Size=V2(0.5,0.5),fs(x,y),fs(size,size)
h.Visible,h.ZIndex,h.Parent=true,z or 4,par
return h
end
local function hand(par,x,y,size,rot,z)
local h=D.hands[2].f:Clone()
for _,o in ipairs(h:GetDescendants())do
if o:IsA("UIStroke")then o.Color=white
elseif o:IsA("GuiObject")then o.BackgroundColor3=gray(o.BackgroundColor3)end
end
h.AnchorPoint,h.Position,h.Size,h.Rotation,h.ZIndex,h.Visible,h.Parent=V2(0.5,0.5),fs(x,y),fs(size,size),rot or 0,z or 6,true,par
return h
end
local function pointer(par,x,y,size,z)
local h=group(par,x,y,size,size*1.57,z or 7)
local edge,t,ty=rgb(205,205,205),0.035,0.022
box(h,0.215,0.2,0.43,0.4,edge,1)
box(h,0.5,0.6815,1,0.637,edge,1)
box(h,0.215,(0.363+ty*2)/2,0.43-t*2,0.363,black,2)
box(h,0.5,0.6815,1-t*2,0.637-ty*2,black,2)
box(h,0.5,0.6815,0.424,0.27,rgb(120,120,120),3)
return h
end
local function stars(f)
local rnd=Random.new(7)
for _=1,45 do
local d=rnd:NextNumber(0.004,0.012)
box(f,rnd:NextNumber(),rnd:NextNumber(),d,d,white,1,1)
end
end
local globe=G.pixelGlobe
local function board(f,z)
for row=0,4 do
local y,w=0.7+row*0.07,0.11+row*0.035
for c=-6,6 do
box(f,0.5+c*w,y+0.05,w,0.071,(c+row)%2==0 and rgb(175,175,175)or rgb(15,15,15),z or 1)
end
end
end
local function clock(f)
local face=group(f,0.5,0.5,1.25,1.25,1)
box(face,0.5,0.5,1,1,rgb(230,230,230),1,1)
box(face,0.5,0.5,0.62,0.62,black,2,1)
box(face,0.5,0.5,0.6,0.6,rgb(215,215,215),3,1)
local nums={"XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"}
for i,n in ipairs(nums)do
local a=math.rad((i-1)*30)
local l=word(face,n,0.5+math.sin(a)*0.4,0.5-math.cos(a)*0.4,0.11,0.08,black,4)
l.Rotation=(i-1)*30
end
box(face,0.5,0.5,0.025,0.6,black,5,nil,35)
box(face,0.5,0.5,0.035,0.4,black,5,nil,-70)
return face
end
local function ease(x)x=math.clamp(x,0,1)return x*x*(3-2*x)end
local function out(x)return 1-(1-math.clamp(x,0,1))^3 end
local function lerp(a,b,k)return a+(b-a)*k end
local function sticker(par,x,y,size,z,pose)
local top=head(par,x,y,size,z,pose)
return function(nx,ny,rot)top.Position,top.Rotation=fs(nx,ny),rot or 0 end
end
local function magnus(f,x,y,k,z,chin)
local m=group(f,x,y,k,k,z)
local ok,art=pcall(G.magArt,chin)
if ok and art then
local pic=mk("ImageLabel",{BackgroundTransparency=1,Size=fs(1,1),Image=art,ScaleType=Enum.ScaleType.Fit,ZIndex=3},m)
pcall(function()pic.ResampleMode=Enum.ResamplerMode.Pixelated end)
return m
end
box(m,0.5,0.92,0.9,0.42,rgb(225,225,225),1,0.3)
box(m,0.5,0.64,0.2,0.2,grey,2)
box(m,0.5,0.42,0.44,0.52,rgb(175,175,175),3,0.4)
box(m,0.52,0.2,0.52,0.2,rgb(55,55,55),4,0.4,-6)
box(m,0.39,0.4,0.11,0.025,black,5,nil,8)
box(m,0.6,0.4,0.11,0.025,black,5,nil,-8)
box(m,0.5,0.56,0.16,0.018,black,5)
return m
end
local list={}
local function shot(t0,t1,bg,kind)
task.wait()
local g=mk("Frame",{Size=fs(1,1),BackgroundColor3=bg or black,BorderSizePixel=0,Visible=false,ZIndex=#list+1},stage)
local cam=group(g,0.5,0.5,1,1,1)
list[#list+1]={t0=t0,t1=t1,g=g,f=cam,kind=kind or "fade"}
return list[#list]
end
local s=shot(0,0.25,white)
local drop=box(s.f,0.8,0.9,0.03,0.09,black,2,1,-30)
s.up=function(u)drop.Position=fs(0.85-u*0.15,1.05-u*0.3)end
s=shot(0.25,2.5,rgb(25,25,25),"cut")
do
local cam=s.f
local table_=group(cam,0.5,0.5,1,1,8)
box(table_,0.5,0.93,1.1,0.16,rgb(70,70,70),8)
for i,n in ipairs({4,2,3,5,6,3,2,4})do G.drawPiece(table_,n,0.1+i*0.09,0.83,0.085,9)end
local speed=group(cam,0.5,0.5,1,1,2)
for i=0,27 do
local a=i/28*math.pi*2
local len=0.26+(i*7%5)*0.05
box(speed,0.5+math.cos(a)*0.62,0.5+math.sin(a)*0.62,len,0.006+(i%3)*0.005,rgb(215,215,215),2,nil,math.deg(a))
end
local who=head(cam,0.5,0.45,0.42,3,"glare")
local shotBg=s.g
local room=group(cam,0.5,0.5,1.2,1.2,1)
do
box(room,0.5,0.5,1.5,1.5,rgb(150,150,150),1)
box(room,0.5,0.87,1.5,0.76,rgb(32,32,32),2)
box(room,0.5,0.49,1.5,0.025,rgb(70,70,70),3)
for i=0,5 do
local panel=box(room,0.08+i*0.17,0.7,0.13,0.32,rgb(45,45,45),3)
mk("UIStroke",{Color=rgb(18,18,18),Thickness=math.max(2,S*0.006)},panel)
end
for _,p in ipairs({{0.2,0.22,0.27,0.3},{0.79,0.2,0.3,0.26}})do
box(room,p[1],p[2],p[3],p[4],rgb(20,20,20),4)
box(room,p[1],p[2],p[3]-0.03,p[4]-0.03,rgb(205,205,205),5)
for i=0,3 do box(room,p[1]-p[3]*0.3+i*p[3]*0.2,p[2],p[3]*0.12,p[4]*0.55,rgb(120,120,120),6)end
end
end
local grip=group(cam,0.76,0.66,0.2,0.2,10)
G.drawPiece(grip,4,0.5,0.38,0.85,2)
hand(grip,0.5,0.82,0.55,0,3)
local halfAsset=G.eyeImage("eyehalf",G.FILMHALF,80)
local openAsset=G.eyeImage("eyeopen",G.FILMEYE,108)
local function picture(asset,z,color)
local o=mk("ImageLabel",{BackgroundTransparency=1,AnchorPoint=V2(65/133,0.5),Position=fs(0.5,0.5),
Image=asset or "",ImageColor3=color or white,Visible=false,ZIndex=z},cam)
pcall(function()o.ResampleMode=Enum.ResamplerMode.Pixelated end)
return o
end
local pink,cyan=picture(openAsset,10,rgb(150,150,150)),picture(openAsset,10,rgb(90,90,90))
local half,open=picture(halfAsset,11),picture(openAsset,12)
local drawn
if not openAsset then
drawn=group(cam,0.5,0.5,1,1,12)
drawn.AnchorPoint=V2(65/133,0.5)
G.drawFilmEye(drawn)
end
local rings={}
for i=1,3 do
local f=box(cam,0.5,0.5,0,0,white,13,1)
f.BackgroundTransparency=1
rings[i]={f,mk("UIStroke",{Color=white,Thickness=math.max(2,S*0.008),Transparency=1},f)}
end
local bang=word(cam,"!!",0.5,0.5,0.1,0.13,black,13)
local bars={box(cam,0.5,0,1.2,0,black,15),box(cam,0.5,1,1.2,0,black,15)}
local portal=box(cam,0.5,0.5,0,0,black,16,1)
local pop=box(cam,0.5,0.5,1.3,1.3,white,17)
local steps={{0.25,0.42,0},{0.85,1,0.4},{1.36,2.7,1}}
s.up=function(u)
local t=0.25+u*2.25
local i=t>=1.36 and 3 or(t>=0.85 and 2 or 1)
local a,b=steps[math.max(1,i-1)],steps[i]
local age=t-b[1]
local k=out(age/0.14)
local z=a[2]*(b[2]/a[2])^k*(1+age*0.09)
local aim=lerp(a[3],b[3],k)
local kick=0
for _,h in ipairs({0.25,0.72,1.2,1.66})do
if t>=h then kick=math.max(kick,1-(t-h)/0.22)end
end
local jx,jy=math.sin(t*95)*0.04*kick,math.cos(t*77)*0.04*kick
cam.Position=fs(0.5+jx,0.5+jy)
cam.Rotation=math.sin(t*60)*3*kick
who.Size=fs(z*1.12,z*1.12*128/152)
local px,py=0.5+0.21*z*1.12*aim,lerp(0.45,0.5,aim)
who.Position=fs(px,py)
who.Visible=t<1.56
local zoom=1+(z-0.42)*0.35
room.Size=fs(1.2*zoom,1.2*zoom)
room.Visible=t<1.56
local hold=math.min(0.34*z,0.32)
grip.Size=fs(hold,hold)
grip.Position=fs(math.min(px+0.6*z,0.8),math.min(py+0.5*z,0.74)+math.sin(t*6)*0.006)
grip.Visible=t<1.56
table_.Visible=i==1
speed.Visible=kick>0 or t>=1.75
speed.Rotation=math.floor(t*20)%2*6
pop.BackgroundTransparency=1-0.55*kick*kick
local bar=0.16*out((t-0.25)/0.2)
for _,o in ipairs(bars)do o.Size=fs(1.2,bar)end
local grow=ease((t-1.36)/0.18)
local w=lerp(0.3,1.55,grow)+math.max(0,t-2.05)*0.12+0.07*kick*grow
local pos=fs(0.5,0.5)
local lift=ease((t-1.62)/0.16)
if openAsset then
half.Visible,open.Visible=grow>0 and lift<1,lift>0
half.ImageTransparency,open.ImageTransparency=1-grow,1-lift
half.Size,half.Position=fs(w,w*80/133),pos
open.Size,open.Position=fs(w,w*108/133),pos
local split=t>=2.01 and math.max(0,1-(t-2.01)/0.22)or 0
for n,g in ipairs({pink,cyan})do
g.Visible=split>0
g.ImageTransparency=0.45
g.Size,g.Position=open.Size,fs(0.5+(n==1 and-0.05 or 0.05)*split,0.5)
end
else
drawn.Visible=t>=1.56
drawn.Size=fs(w,w*108/133)
end
for i,r in ipairs(rings)do
local q=(t-1.95-i*0.09)/0.35
r[2].Transparency=(q>0 and q<1)and q or 1
r[1].Size=fs(math.max(0,q)*1.3,math.max(0,q)*1.3)
end
shotBg.BackgroundColor3=grow>0.5 and rgb(205,205,205)or rgb(25,25,25)
local m=out((t-2.08)/0.14)
bang.Visible=t>=2.08
local big=2.2-1.2*m
bang.Size=fs(0.17*big,0.16*big)
local dive=ease((t-2.3)/0.2)
portal.Visible=dive>0
portal.Size=fs(dive*1.6,dive*1.6)
end
end
local function space(par)
local list,rnd={},Random.new(5)
for i=1,48 do
local layer=i%3+1
local d=0.003+layer*0.0025
list[i]={box(par,0,0,d,d,white,1,1),rnd:NextNumber(0,1.2),rnd:NextNumber(0,1),d,0.4+layer*0.3}
end
return function(T)
local a,b,c=math.clamp(T-2.8,0,0.5),math.clamp(T-3.3,0,0.4),math.clamp(T-3.7,0,0.5)
local move=0.12*math.min(T-2.5,0.3)+0.12*a+1.78*a*a+1.9*b+1.9*c-1.4*c*c+0.5*math.max(0,T-4.2)
local speed=T<3.7 and 0.12+3.56*a or 1.9-2.8*c
for _,o in ipairs(list)do
o[1].Position=fs((o[2]-move*o[5])%1.2-0.1,o[3])
o[1].Size=fs(o[4]+math.max(0,speed-0.12)*0.05*o[5],o[4])
end
end
end
s=shot(2.5,3.3)
do
local fly=space(s.f)
local e,spin3=globe(s.f,0.5,0.5,0.4)
s.up=function(u)
local d=0.4+0.08*ease(u)
e.Size=fs(d,d)
fly(2.5+u*0.8)
spin3(u*1.1)
end
end
local function fx(par,name,z)
if img[name]then
return mk("ImageLabel",{AnchorPoint=V2(0.5,0.5),Position=fs(0.5,0.5),Size=fs(0,0),BackgroundTransparency=1,Image=img[name],ZIndex=z},par)
end
return box(par,0.5,0.5,0,0,white,z,1)
end
local function clear(o,v)pcall(function()o.ImageTransparency=v end)end
s=shot(3.3,3.72,black,"cut")
do
local cam=group(s.f,0.5,0.5,1,1,1)
local fly=space(cam)
local e,spin=globe(cam,0.5,0.5,0.35)
local h,v,core=fx(cam,"streak",4),fx(cam,"streak",4),fx(cam,"spark",5)
v.Rotation=90
local main=head(cam,0,0.56,0.55,6,"sil")
s.up=function(u)
fly(3.3+u*0.42)
spin(u*1.2)
local d=0.35+0.22*ease(u)
e.Size=fs(d,d)
local q=math.clamp((u-0.16)/0.5,0,1)
local grow=1-(1-q)^4
local calm=ease((u-0.55)/0.4)
local c=0.12*ease(u/0.2)+1.35*grow-0.35*calm+2.6*ease((u-0.7)/0.3)^2
core.Size,core.Rotation=fs(c,c),u*35
local thick=0.11*grow*(1-0.75*calm)
h.Size,v.Size=fs(2.6*grow,thick),fs(2.6*grow,thick*0.8)
local w=0.5+0.1*ease(u)
main.Size=fs(w,w*128/152)
local x=u<0.275 and lerp(-0.4,0.5,out(u/0.275))or 0.5+0.2*((u-0.275)/0.725)^2
main.Position=fs(x,0.56)
local shake=0.014*math.max(0,1-math.abs(u-0.33)/0.3)
cam.Position=fs(0.5+math.sin(u*40)*shake,0.5+math.cos(u*33)*shake)
end
end
s=shot(3.72,5.0,black,"cut")
do
local rows={}
for i=0,11 do rows[i]=word(s.f,"BRILLIANT  BRILLIANT  BRILLIANT",0.5,0.04+i*0.085,1.7,0.075,rgb(75,75,75),1)end
local fly=space(s.f)
local h=head(s.f,0.5,0.25,0.3,3,"cocky")
local _,spin=globe(s.f,0.5,0.64,0.42)
local a,b=hand(s.f,0.4,0.45,0.17,-20,6),hand(s.f,0.65,0.85,0.19,20,6)
s.up=function(u)
local t=u*1.28
spin(t*1.1+1)
local k,wob=out(u*3),math.sin(t*5)*0.012
for i,r in pairs(rows)do r.Position=fs(0.5+(i%2==0 and 1 or-1)*t*0.03,0.04+i*0.085)end
h.Position=fs(0.5,0.25+wob)
a.Position,b.Position=fs(lerp(-0.1,0.4,k),0.45+wob),fs(lerp(1.1,0.65,k),0.85-wob)
fly(3.72+t)
end
end
s=shot(5.0,5.45,white,"cut")
do
local rnd=Random.new(11)
local blots={}
for n,c in ipairs({{0.7,0.25,0},{0.24,0.68,0.12},{0.82,0.8,0.24},{0.2,0.2,0.34},{0.52,0.5,0.46}})do
for i=1,14 do
local a=rnd:NextNumber(0,math.pi*2)
local r=i<5 and rnd:NextNumber(0,0.05)or rnd:NextNumber(0.07,0.24)
local d=i<5 and rnd:NextNumber(0.12,0.22)or rnd:NextNumber(0.015,0.06)
local f=box(s.f,c[1]+math.cos(a)*r,c[2]+math.sin(a)*r,d,d,black,n==5 and 6 or 2,1)
blots[#blots+1]={f,d,c[3],n==5 and 7 or 1}
end
end
local h=head(s.f,0.5,0.55,0.7,4,"sil")
local tiles={}
for c=0,5 do for r2=0,5 do
tiles[#tiles+1]={box(s.f,(c+0.5)/6,(r2+0.5)/6,0,0,(c+r2)%2==0 and black or rgb(120,120,120),10),(c+r2)/10}
end end
s.up=function(u)
for _,b in ipairs(blots)do
local q=out((u-b[3])*6)
local d=b[2]*q*(1+math.max(0,u-0.6)*b[4])
b[1].Size=fs(d,d)
end
h.Visible=u>0.3
local w=1.2-0.45*out((u-0.3)*3)
h.Size=fs(w,w*128/152)
for _,t in ipairs(tiles)do
local q=math.clamp((u-0.7-t[2]*0.18)*8,0,1)
t[1].Size=fs(q/6+0.002*q,q/6+0.002*q)
end
end
end
local function am(t,keys)
local i=2
while i<#keys and t>keys[i][1]do i=i+1 end
local a,b=keys[i-1],keys[i]
local p=math.clamp((t-a[1])/(b[1]-a[1]),0,1)
local c=b[5]
local e=c=="out" and 1-(1-p)^5 or c=="in" and p^4 or p*p*(3-2*p)
local blur=c=="out" and(1-p)^3 or c=="in" and p^3 or 0
return lerp(a[2],b[2],e),lerp(a[3],b[3],e),lerp(a[4],b[4],e),blur
end
local function fade(o)pcall(function()o.ImageTransparency=0.7 end)end
s=shot(5.45,6.4,rgb(45,45,45),"cut")
do
local lens=group(s.f,0.5,0.5,1,1,1)
local h5=head(lens,0.5,0.55,0.66,2,"tired")
local blurs={head(lens,0.5,0.55,0.66,2,"tired"),head(lens,0.5,0.55,0.66,2,"tired")}
for _,o in ipairs(blurs)do fade(o)end
local boards={}
for i=0,8 do
local b=group(lens,0.5,0.5,0.4,0.4,8)
for c=0,3 do for r2=0,3 do
box(b,(c+0.5)/4,(r2+0.5)/4,0.25,0.25,(c+r2)%2==0 and white or black,1).BackgroundTransparency=0.82
end end
boards[i]=b
end
s.up=function(u)
local z,r,x,blur=am(u*0.95,{{0,1.9,-22,0.18},{0.26,1.2,-4,0,"out"},{0.68,1.34,8,0},{0.95,2.2,20,-0.16,"in"}})
lens.Size,lens.Rotation,lens.Position=fs(z,z),r,fs(0.5+x,0.5)
h5.Position=fs(0.5,0.55+math.sin(u*7)*0.008)
for i,o in ipairs(blurs)do
local w=0.66*(1+i*0.16*blur)
o.Visible=blur>0.04
o.Size,o.Position=fs(w,w*128/152),fs(0.5+i*0.05*blur,0.55)
end
for i,b in pairs(boards)do
local col,row=i%3,math.floor(i/3)
b.Position=fs(0.08+col*0.42,(row*0.5+col*0.17-u*0.8)%1.5-0.25)
end
end
end
s=shot(6.4,7.22,black,"cut")
do
local lens=group(s.f,0.5,0.5,1,1,1)
local CX,CY,N=0.36,0.5,72
local roman={"XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"}
local seg,num={},{}
for i=0,N-1 do
local v=215+math.floor(math.sin(i*math.pi/8)*40)
seg[i]={box(lens,0,0,0.1,0.1,rgb(v,v,v),2),box(lens,0,0,0.1,0.01,black,3),box(lens,0,0,0.1,0.01,rgb(150,150,150),3)}
if i%2==0 then
num[i]=word(lens,roman[(i/2)%12+1],0,0,0.1,0.1,black,4)
num[i].Font=Enum.Font.Bodoni
end
end
local gears={}
for gi,gd in ipairs({{0.86,0.12,0.24,1},{0.99,0.4,0.15,-1.6}})do
local g=group(lens,gd[1],gd[2],gd[3]*2,gd[3]*2,1)
box(g,0.5,0.5,0.82,0.82,rgb(125,125,125),1,1)
box(g,0.5,0.5,0.66,0.66,black,2,1)
for t=0,23 do
local a=math.rad(t*15)
box(g,0.5+math.cos(a)*0.43,0.5+math.sin(a)*0.43,0.075,0.04,rgb(125,125,125),1,nil,t*15)
end
for t=0,2 do box(g,0.5,0.5,0.05,0.8,rgb(190,190,190),3,nil,t*60)end
gears[gi]={g,gd[4]}
end
local long=group(lens,CX,CY,0.9,0.9,5)
box(long,0.5,0.28,0.016,0.44,black,5)
local short=group(lens,CX,CY,0.6,0.6,5)
box(short,0.5,0.3,0.028,0.4,black,5)
local who=sticker(lens,0.55,0.5,0.4,8,"cocky")
local mitt=hand(lens,0.82,0.8,0.2,15,9)
local blurs={head(lens,0.55,0.5,0.4,7,"cocky"),head(lens,0.55,0.5,0.4,7,"cocky")}
for _,o in ipairs(blurs)do fade(o)end
local odd=false
local function spiral(t)
for i=0,N-1 do
local n=(i-t*30)%N
local r=0.78*0.5^(n/24)
local deg=n*15+t*40
local a=math.rad(deg-90)
local ca,sa=math.cos(a),math.sin(a)
local function put(f,rad,w,h)
f.Position,f.Size,f.Rotation=fs(CX+ca*rad,CY+sa*rad),fs(w,h),deg
end
local len=r*0.29
put(seg[i][1],r,len,r*0.3)
put(seg[i][2],r*1.15,len*1.16,r*0.035)
put(seg[i][3],r*0.86,len*0.87,r*0.018)
if num[i]then put(num[i],r,r*0.22,r*0.2)end
end
end
spiral(0)
s.up=function(u)
local t=u*1.1
local z,r,x,blur=am(u*0.82,{{0,1.7,20,0.1},{0.3,1.1,0,0,"out"},{0.6,1.18,-4,0},{0.82,1.6,14,-0.06,"in"}})
lens.Size,lens.Rotation,lens.Position=fs(z,z),r,fs(0.5+x,0.5)
for i,o in ipairs(blurs)do
o.Visible=blur>0.04
o.Position,o.Rotation=fs(0.52+u*0.05+i*0.06*blur,0.52),i*9*blur
end
odd=not odd
if odd then spiral(t)end
for _,g in ipairs(gears)do g[1].Rotation=t*90*g[2]end
long.Rotation,short.Rotation=t*420,-t*160
local k=out(u*1.5)
who(0.52+u*0.05,0.52+math.sin(u*5)*0.008,k*12-4)
mitt.Position=fs(0.82+u*0.05,0.8-k*0.04)
end
end
s=shot(7.22,7.95,black,"cut")
do
local cam=group(s.f,0.5,0.5,1,1,1)
local lines={}
for i=1,10 do
lines[i]=fx(cam,"streak",2)
lines[i].Rotation=90
clear(lines[i],0.35)
end
local boom,glint=fx(cam,"boom",4),fx(cam,"spark",5)
local needle=fx(cam,"streak",3)
local fall=head(cam,0.5,0,0.5,6,"sil")
local close=head(cam,0.5,0.55,0.6,7,"joy")
s.up=function(u)
local q=math.clamp(u/0.68,0,1)
local k=math.clamp((u-0.68)/0.32,0,1)
local pop=1-(1-k)^4
for i,f in ipairs(lines)do
local len=0.3+(i*7%5)*0.09
f.Size=fs(len,0.012+(i%3)*0.008)
f.Position=fs((i*0.618)%1,(i*0.37-q*q*2.4)%1.6-0.3)
f.Visible=k==0
end
fall.Visible,close.Visible=k<0.12,k>=0.12
local w=lerp(0.6,0.36,q)
fall.Size=fs(w,w*128/152)
fall.Position=fs(0.5,lerp(-0.2,0.55,q*q))
fall.Rotation=lerp(-35,8,ease(q))
local b=pop*1.5+ease((u-0.86)/0.14)*2.5
boom.Size,boom.Rotation=fs(b,b),-10+18*ease(k)
local g=0.14*q*q+1.1*pop*(1-ease(k))
glint.Size,glint.Rotation=fs(g,g),u*60
needle.Size=fs(2.6*pop,0.07*(1-ease(k)))
local c=lerp(0.95,0.6,pop)
close.Size=fs(c,c*128/152)
local shake=0.022*(1-k)^2*(k>0 and 1 or 0)
cam.Position=fs(0.5+math.sin(k*30)*shake,0.5+math.cos(k*26)*shake)
end
end
s=shot(7.95,9.35,rgb(232,232,232),"cut")
do
local CX,CY=0.45,0.52
local function ring(d,thick,z)
local f=box(s.f,CX,CY,d,d,white,z,1)
f.BackgroundTransparency=1
mk("UIStroke",{Color=rgb(20,20,20),Thickness=math.max(1,S*thick)},f)
end
ring(1.34,0.008,2)ring(1.24,0.004,2)ring(0.9,0.004,2)ring(0.82,0.012,2)ring(0.48,0.008,2)ring(0.43,0.003,2)
local orbit={}
local function ride(f,r,deg)orbit[#orbit+1]={f,r,deg}end
for i=0,71 do
local tick=box(s.f,0,0,i%6==0 and 0.012 or 0.005,0.045,black,3)
ride(tick,0.645,i*5)
if i%2==0 then ride(box(s.f,0,0,0.005,0.03,black,3),0.432,i*5)end
end
local roman={"XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"}
local wide={I=0.22,V=0.42,X=0.42}
for n,str in ipairs(roman)do
local g=group(s.f,0,0,0.17,0.13,4)
local total=0
for ch in str:gmatch(".")do total=total+wide[ch]end
local x=0.5-total/2
for ch in str:gmatch(".")do
local w=wide[ch]
local mid=x+w/2
if ch=="I" then box(g,mid,0.5,0.085,0.9,black,4)
else
local lean=math.deg(math.atan(w*0.6*0.17/(0.9*0.13)))
if ch=="V" then
box(g,mid-w*0.17,0.5,0.095,0.92,black,4,nil,-lean*0.55)
box(g,mid+w*0.17,0.5,0.04,0.92,black,4,nil,lean*0.55)
else
box(g,mid,0.5,0.095,0.98,black,4,nil,-lean)
box(g,mid,0.5,0.04,0.98,black,4,nil,lean)
end
end
x=x+w
end
box(g,0.5,0.04,total+0.06,0.06,black,4)box(g,0.5,0.96,total+0.06,0.06,black,4)
ride(g,0.535,(n-1)*30)
end
local function needle(len,thick)
local g=group(s.f,CX,CY,len*2,len*2,5)
box(g,0.5,0.3,thick/(len*2),0.42,black,5)
for _,c in ipairs({{0.5,0.16,0.09},{0.45,0.21,0.065},{0.55,0.21,0.065}})do
local o=box(g,c[1],c[2],c[3],c[3],white,6,1)
o.BackgroundTransparency=1
mk("UIStroke",{Color=black,Thickness=math.max(2,S*0.01)},o)
end
box(g,0.5,0.57,thick*1.6/(len*2),0.14,black,5)
return g
end
local long,short=needle(0.6,0.02),needle(0.42,0.028)
box(s.f,CX,CY,0.07,0.07,black,6,1)
local pcs={}
for i=1,14 do
local a=i/14*math.pi*2+(i%3)*0.2
pcs[i]={G.drawPiece(s.f,(i%6)+1,CX,CY,0.1+(i%3)*0.035,i%4==0 and 11 or 6),a,0.3+(i*5%7)*0.035,(i%2==0 and 1 or-1)*(90+i*13)}
end
local chips={}
for i=1,30 do chips[i]=box(s.f,CX,CY,0.008+(i%4)*0.007,0.008+(i%3)*0.005,i%2==0 and black or rgb(90,90,90),7,nil,i*29)end
local boom=box(s.f,CX,CY,0,0,white,12,1)
boom.BackgroundTransparency=1
local boomEdge=mk("UIStroke",{Color=black,Thickness=math.max(3,S*0.02)},boom)
local ghostA,ghostB=head(s.f,0.5,0.5,0.38,8,"sil"),head(s.f,0.5,0.5,0.38,8,"sil")
ghostA.ImageTransparency,ghostB.ImageTransparency=0.65,0.65
local face=head(s.f,0.5,0.5,0.38,9,"joy")
local function who(x,y,rot,split)
face.Position,face.Rotation=fs(x,y),rot
for i,g in ipairs({ghostA,ghostB})do
g.Visible=split>0
g.Position,g.Rotation=fs(x+(i==1 and-0.09 or 0.09)*split,y),rot
end
end
local mitt=hand(s.f,0.3,0.7,0.11,35,10)
local mitt2=hand(s.f,0.76,0.2,0.11,-25,10)
s.up=function(u)
local t=u*1.4
local tc=math.floor(t*8)/8
for _,o in ipairs(orbit)do
local deg=o[3]-tc*36
local a=math.rad(deg-90)
o[1].Position,o[1].Rotation=fs(CX+math.cos(a)*o[2],CY+math.sin(a)*o[2]),deg
end
long.Rotation,short.Rotation=-30+tc*300,100+tc*60
local w=math.sin(t*2.4)*0.012
local k=1-(1-u)^4
for _,p in ipairs(pcs)do
local r=p[3]*k+0.05*u
p[1].Position=fs(CX+math.cos(p[2])*r,CY+math.sin(p[2])*r+0.07*u*u)
p[1].Rotation=p[4]*(k+u*0.3)
end
for i,c in ipairs(chips)do
local a,r=i*2.4,k*(0.15+(i%9)*0.05)+u*0.04
c.Position=fs(CX+math.cos(a)*r,CY+math.sin(a)*r+0.1*u*u)
c.Rotation=i*29+k*200
end
local b=out(u*3)
boom.Size=fs(b*1.5,b*1.5)
boomEdge.Transparency=math.clamp(u*2.5,0,1)
who(0.55+w*0.5,0.46+w,48-t*5,math.max(0,1-t/0.35))
local rot=48-t*5
local c,sn=math.cos(math.rad(rot)),math.sin(math.rad(rot))
local fx,fy=0.55+w*0.5,0.46+w
for i,m in ipairs({mitt,mitt2})do
local dx,dy=(i==1 and-0.24 or 0.24),0.13+w
m.Position,m.Rotation=fs(fx+dx*c-dy*sn,fy+dx*sn+dy*c),rot+(i==1 and-10 or 10)
end
end
end
s=shot(9.35,10.75)
local s10=sticker(s.f,0.36,0.34,0.32,5,"cocky")
local p=pointer(s.f,0.62,0.6,0.08,7)
p.Rotation=90
s.up=function(u)
local k=out(u*2.2)
local bob=math.sin(u*5)*0.006
s10(lerp(0.28,0.36,k),0.34+bob,k*4)
p.Position=fs(lerp(0.45,0.64,k),0.6-bob)
end
s=shot(10.75,11.9)
local mg=magnus(s.f,1,0.56,0.68,2)
local lift=group(s.f,0.5,0.5,1,1,4)
local ok,art=pcall(G.magArt,"arm")
if ok and art then
local pic=mk("ImageLabel",{BackgroundTransparency=1,AnchorPoint=V2(0.5,0.5),Position=fs(0.395,0.89),
Size=fs(0.75,0.375),Image=art,ScaleType=Enum.ScaleType.Fit,ZIndex=3},lift)
pcall(function()pic.ResampleMode=Enum.ResamplerMode.Pixelated end)
else
box(lift,0.2,0.83,0.36,0.09,rgb(175,175,175),3,0.5,6)
end
local s11=sticker(lift,0.19,0.57,0.17,6,"cocky")
pointer(lift,0.37,0.64,0.06,7).Rotation=68
s.up=function(u)
mg.Position=fs(lerp(1.3,0.73,out(u*1.7)),0.56)
lift.Position=fs(0.5,0.5+(1-out(u*2))*0.45+math.sin(u*6)*0.008)
s11(0.19,0.59)
end
s=shot(11.9,14.25)
do
local roll=group(s.f,0.5,0.5,1,1,1)
local names={"Fischer","Kasparov","Capablanca","CHESS","Tal"}
for r=-1,3 do
for c=0,2 do
local n=(r+1)*3+c
local cell=group(roll,0.17+c*0.33,0.135+r*0.27+(c==1 and 0.05 or 0),0.32,0.26,1)
box(cell,0.5,0.5,1,1,rgb(18+(n*17)%30,18+(n*17)%30,18+(n*17)%30),1)
local kind=n%4
if kind==0 then
for a=0,3 do for b=0,3 do
if(a+b)%2==0 then box(cell,(a+0.5)/4,(b+0.5)/4,0.25,0.25,rgb(120,120,120),2)end
end end
elseif kind==1 then
G.drawPiece(cell,(n%6)+1,0.5,0.5,0.85,2)
elseif kind==2 then
for line=1,5 do word(cell,names[(n+line)%5+1],0.5,line*0.18-0.04,0.9,0.16,rgb(150,150,150),2)end
else
G.drawPiece(cell,((n+2)%6)+1,0.3,0.6,0.6,2)
G.drawPiece(cell,((n+4)%6)+1,0.72,0.4,0.55,2)
end
end
end
local veil=box(roll,0.5,0.405,1.1,1.45,black,8)
veil.BackgroundTransparency=0.45
local front=group(s.f,0.5,0.5,1,1,10)
local rim=head(front,0.5,0.36,0.34,4,"sil")
if img.rim then
rim.Image,rim.AnchorPoint=img.rim,V2(0.5,(0.665*128+8)/144)
rim.Size=fs(rim.Size.X.Scale*168/152,rim.Size.Y.Scale*144/128)
else
rim.Visible=false
end
local rimB,rimO=box(front,0.68,0.72,0.1,0.1,white,6,0.12),box(front,0.3,0.7,0.09,0.09,white,3,0.12)
local s12=sticker(front,0.5,0.36,0.34,5,"joy")
local bc=hand(front,0.68,0.72,0.09,0,7)
local other=hand(front,0.3,0.7,0.08,0,4)
local function smooth(x)x=math.clamp(x,0,1)return x*x*x*(x*(x*6-15)+10)end
s.up=function(u)
local k=ease((u-0.05)*2.2)
local y=0.36+k*0.14
s12(0.5-k*0.04,y,-k*18)
bc.Position,bc.Rotation=fs(0.68-k*0.16,0.72+k*0.04),-k*30
other.Position=fs(0.3-k*0.03,0.7+k*0.03)
rim.Position,rim.Rotation=fs(0.5-k*0.04,y),-k*18
rimB.Position,rimB.Rotation,rimO.Position=bc.Position,bc.Rotation,other.Position
local out_=smooth((u-0.08)/0.62)
local z=lerp(2.3,1,out_)
front.Size=fs(z,z)
front.Position=fs(0.5,lerp(0.5,y,out_)-(y-0.5)*z)
local down=smooth((u-0.14)/0.66)
roll.Position=fs(0.5,0.5-1.45*(1-down)+0.07*u)
end
end
local function portrait(f,x,y,w)
local fr=group(f,x,y,w,w*1.4,2)
box(fr,0.5,0.5,1,1,rgb(205,175,90),1)
local inner=box(fr,0.5,0.5,0.975,0.982,rgb(20,20,20),2)
inner.ClipsDescendants=true
magnus(inner,0.5,0.56,1,3,true).Size=fs(1.3,0.93)
return fr
end
s=shot(14.4,15.7)
local f13=portrait(s.f,0.5,0.48,0.38)
s.up=function(u)local w=0.4-ease(u)*0.09 f13.Size=fs(w,w*1.4)end
s=shot(15.7,19.15,black,"cut")
local cam=group(s.f,0.5,0.5,1,1,1)
local floor=group(cam,0.5,0.5,1,1,1)
board(floor,1)
local f14=portrait(cam,0.5,0.48,0.31)
local s14=sticker(cam,0.66,1.35,0.34,5,"tired")
local reach=hand(cam,0.85,1.3,0.2,0,8)
s.up=function(u)
local t=u*3.45
local k=out(t/1.4)
local fw=0.31-k*0.07
f14.Position,f14.Size=fs(0.5,0.48-k*0.28),fs(fw,fw*1.4)
floor.Position=fs(0.5,0.5+(1-out(t/1.8))*0.4)
s14(0.66,1.35-k*0.76+math.sin(t*2)*0.006,-k*6)
local g=ease((t-0.5)/1.1)
local d=0.16+g*0.22
reach.Size=fs(d,d)
reach.Position=fs(lerp(0.92,0.82,g),lerp(1.3,0.6,out((t-0.2)/1.2)))
reach.Rotation=20-g*30
local e=math.clamp((t-1.75)/1.15,0,1)
e=e*e*e*(e*(e*6-15)+10)
local z=1+1.5*e
local fx,fy=0.66,1.35-k*0.76
reach.Position=fs(lerp(0.92,0.82,g)+0.3*e,lerp(1.3,0.6,out((t-0.2)/1.2))+0.2*e)
cam.Size=fs(z,z)
cam.Position=fs(lerp(fx,0.5,e)-(fx-0.5)*z,lerp(fy,0.5,e)-(fy-0.5)*z)
end
for _,m in ipairs({{-1,0},{1,0},{0,-1},{0,1}})do
mk("Frame",{AnchorPoint=V2(0.5,0.5),Position=UDim2.new(0.5,m[1]*S,0.5,m[2]*S),Size=UDim2.fromOffset(S,S),
BackgroundColor3=black,BorderSizePixel=0,ZIndex=200},back)
end
local dim=box(stage,0.5,0.5,1,1,black,90)
dim.BackgroundTransparency=0.84
for i,v in ipairs({{0.5,0.15,1,0.3,90},{0.5,0.85,1,0.3,270},{0.15,0.5,0.3,1,0},{0.85,0.5,0.3,1,180}})do
local edge=box(stage,v[1],v[2],v[3],v[4],black,91)
mk("UIGradient",{Rotation=v[5],Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.1),
NumberSequenceKeypoint.new(0.5,0.7),NumberSequenceKeypoint.new(1,1)})},edge)
end
local grain,scratch={},{}
for i=1,24 do
local v=i%2==0 and white or black
grain[i]=box(stage,0,0,0.004,0.004,v,92)
grain[i].BackgroundTransparency=0.45
end
for i=1,2 do scratch[i]=box(stage,0,0.5,0.0015,1,white,92)scratch[i].BackgroundTransparency=0.7 end
local nextGrain=0
local function film(t)
if t<nextGrain then return end
nextGrain=t+1/12
for _,g in ipairs(grain)do g.Position=fs(math.random(),math.random())end
for _,l in ipairs(scratch)do l.Visible=math.random()<0.3 l.Position=fs(math.random(),0.5)end
dim.BackgroundTransparency=0.82+math.random()*0.05
end
local sweep
do
local deck=group(stage,1.75,0.5,1,1,95)
for i,v in ipairs({{"A","♠"},{"K","♥"},{"Q","♣"},{"J","♦"},{"A","♠"}})do
local c=box(deck,0.5+(i-3)*0.27,0.5+(i%2==0 and 0.02 or-0.02),0.36,1.4,white,i,0.06,6)
mk("UIStroke",{Color=black,Thickness=math.max(2,S*0.008)},c)
word(c,v[1],0.2,0.14,0.3,0.09,black,2)
word(c,v[2],0.5,0.5,0.8,0.22,black,2)
word(c,v[1],0.8,0.86,0.3,0.09,black,2).Rotation=180
end
deck.Visible=false
sweep=function(t)
local q=(t-6.18)/0.44
deck.Visible=q>0 and q<1
if deck.Visible then deck.Position=fs(1.75-2.5*ease(q),0.5)end
end
end
local wash
do
local w=box(stage,0.5,0.5,1,1,white,96)
wash=function(t)
local a=0
for _,c in ipairs({{3.72,0.1,0.34},{7.22,0.08,0.24},{7.95,0.1,0.34}})do
local d=t-c[1]
local v=d<0 and 1+d/c[2]or 1-d/c[3]
a=math.max(a,ease(math.clamp(v,0,1)))
end
w.BackgroundTransparency=1-a
end
end
local flash=mk("Frame",{Size=fs(1,1),BackgroundColor3=white,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=100},stage)
local shade=mk("Frame",{Size=fs(1,1),BackgroundColor3=black,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=101},stage)
task.wait(0.2)
pcall(function()
local id=G.worldSong()
if id then
music=mk("Sound",{Name="CapriWorld",SoundId=id,Volume=0.26},game:GetService("SoundService"))
local waited=os.clock()
while not music.IsLoaded and os.clock()-waited<3 do task.wait()end
end
end)
local cover=G.brilliantIntro(62)
back.Visible=true
if cover then
local f=cover:FindFirstChildOfClass("Frame")
if f then game:GetService("TweenService"):Create(f,TweenInfo.new(0.6),{BackgroundTransparency=1}):Play()end
task.delay(0.7,function()cover:Destroy()end)
end
if music then pcall(function()music:Play()end)end
pcall(function()game:GetService("RunService"):Set3dRenderingEnabled(false)end)
local start,synced,last=os.clock(),false,0
while RUN.on and not skip do
if music and music.IsPlaying and music.TimePosition>0 then
local real=os.clock()-music.TimePosition
if not synced or math.abs(real-start)>0.08 then start,synced=real,true end
end
local t=os.clock()-start
if t>=19.15 then break end
film(t)
sweep(t)
wash(t)
local flashAt,dip=1,1
for _,sh in ipairs(list)do
local on=t>=sh.t0 and t<sh.t1
sh.g.Visible=on
if on then
local age=t-sh.t0
local fade=sh.kind=="fade" or sh.kind=="zoom"
if fade then dip=math.min(dip,ease(age/0.22))end
if sh.up then sh.up(math.clamp(age/(sh.t1-sh.t0),0,1))end
local punch=sh.kind=="cut" and 0 or(sh.kind=="zoom" and 0.35 or 0.08)
local z=1+punch*(1-out(age/0.35))
if sh.z~=z then sh.z=z sh.f.Size=fs(z,z)end
if sh.kind=="flash" then flashAt=math.min(flashAt,ease(age/0.28))end
end
end
flash.BackgroundTransparency=flashAt
shade.BackgroundTransparency=math.min(dip,1-ease((t-18.45)/0.65))
if music and t>18.2 then
local k=math.clamp((t-18.2)/1.02,0,1)
music.Volume=0.26*(1-k*k)
end
C.touch()
repeat RunService.RenderStepped:Wait()until os.clock()-last>=1/31
last=os.clock()
end
end)
if not ok then warn("[Capri] world scene: " .. tostring(err))end
pcall(function()game:GetService("RunService"):Set3dRenderingEnabled(true)end)
if music then music:Destroy()end
if gui then gui:Destroy()end
if rf and rf.Parent then rf.Enabled=true end
if panel then panel.Visible=panelOpen end
pcall(D.set,C.cur)
U.root.Visible=wasVisible
C.locked,C.inScene=false,false
end
C.worldCut=G.worldCut
function G.headbopSong()
local file="capri_headbop_small_hq.ogg"
if not(writefile and isfile and getcustomasset)then return nil end
local ok,id=pcall(function()
if not isfile(file)or#readfile(file)~=34634 then
local A="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local V={}
for i=1,64 do V[A:byte(i)]=i-1 end
local out,acc,bits={},0,0
local data= [[
T2dnUwACAAAAAAAAAAAjdXBEAAAAAACRrIcBHgF2b3JiaXMAAAAAAUAfAAD/////sDYAAP////+ZAU9nZ1MAAAAAAAAAAAAAI3VwRAEAAACuyuVUC0D///////////+1A3ZvcmJpcw0AAABMYXZmNjAuMTYuMTAwAQAAAB8AAABlbmNvZGVyPUxhdmM2MC4zMS4xMDIg
bGlidm9yYmlzAQV2b3JiaXMSQkNWAQAAAQAMUhQhJRlTSmMIlVJSKQUdY1BbRx1j1DlGIWQQU4hJGaV7TyqVWErIEVJYKUUdU0xTSZVSlilFHWMUU0ghU9YxZaFzFEuGSQklbE2udBZL6JljljFGHWPOWkqdY9YxRR1jUlJJoXMYOmYlZBQ6RsXoYnwwOpWiQii+x95S
6S2FiluKvdcaU+sthBhLacEIYXPttdXcSmrFGGOMMcbF4lMogtCQVQAAAQAAQAQBQkNWAQAKAADCUAxFUYDQkFUAQAYAgAAURXEUx3EcR5IkywJCQ1YBAEAAAAIAACiO4SiSI0mSZFmWZVmWpnmWqLmqL/uuLuuu7eq6DoSGrAQAyAAAGIYhh95JzJBTkEkmKVXMOQih
9Q455RRk0lLGmGKMUc6QUwwxBTGG0CmFENROOaUMIghDSJ1kziBLPejgYuc4EBqyIgCIAgAAjEGMIcaQcwxKBiFyjknIIETOOSmdlExKKK20lkkJLZXWIueclE5KJqW0FlLLpJTWQisFAAAEOAAABFgIhYasCACiAAAQg5BSSCnElGJOMYeUUo4px5BSzDnFmHKMMegg
VMwxyByESCnFGHNOOeYgZAwq5hyEDDIBAAABDgAAARZCoSErAoA4AQCDJGmapWmiaGmaKHqmqKqiKKqq5Xmm6ZmmqnqiqaqmqrquqaqubHmeaXqmqKqeKaqqqaqua6qq64qqasumq9q26aq27MqybruyrNueqsq2qbqybqqubbuybOuuLNu65Hmq6pmm63qm6bqq69qy
6rqy7Zmm64qqK9um68qy68q2rcqyrmum6bqiq9quqbqy7cqubbuyrPum6+q26sq6rsqy7tu2rvuyrQu76Lq2rsqurquyrOuyLeu2bNtCyfNU1TNN1/VM03VV17Vt1XVtWzNN1zVdV5ZF1XVl1ZV1XXVlW/dM03VNV5Vl01VlWZVl3XZlV5dF17VtVZZ9XXVlX5dt3fdl
Wdd903V1W5Vl21dlWfdlXfeFWbd93VNVWzddV9dN19V9W9d9YbZt3xddV9dV2daFVZZ139Z9ZZh1nTC6rq6rtuzrqizrvq7rxjDrujCsum38rq0Lw6vrxrHrvq7cvo9q277w6rYxvLpuHLuwG7/t+8axqaptm66r66Yr67ps675v67pxjK6r66os+7rqyr5v67rw674v
DKPr6roqy7qw2rKvy7ouDLuuG8Nq28Lu2rpwzLIuDLfvK8evC0PVtoXh1XWjq9vGbwvD0jd2vgAAgAEHAIAAE8pAoSErAoA4AQAGIQgVYxAqxiCEEFIKIaRUMQYhYw5KxhyUEEpJIZTSKsYgZI5JyByTEEpoqZTQSiilpVBKS6GU1lJqLabUWgyhtBRKaa2U0lpqKbbU
UmwVYxAy56RkjkkopbRWSmkpc0xKxqCkDkIqpaTSSkmtZc5JyaCj0jlIqaTSUkmptVBKa6GU1kpKsaXSSm2txRpKaS2k0lpJqbXUUm2ttVojxiBkjEHJnJNSSkmplNJa5pyUDjoqmYOSSimplZJSrJiT0kEoJYOMSkmltZJKK6GU1kpKsYVSWmut1ZhSSzWUklpJqcVQ
SmuttRpTKzWFUFILpbQWSmmttVZrai22UEJroaQWSyoxtRZjba3FGEppraQSWympxRZbja21WFNLNZaSYmyt1dhKLTnWWmtKLdbSUoyttZhbTLnFWGsNJbQWSmmtlNJaSq3F1lqtoZTWSiqxlZJabK3V2FqMNZTSYikptZBKbK21WFtsNaaWYmyx1VhSizHGWHNLtdWU
WouttVhLKzXGGGtuNeVSAADAgAMAQIAJZaDQkJUAQBQAAGAMY4xBaBRyzDkpjVLOOSclcw5CCCllzkEIIaXOOQiltNQ5B6GUlEIpKaUUWyglpdZaLAAAoMABACDABk2JxQEKDVkJAEQBACDGKMUYhMYgpRiD0BijFGMQKqUYcw5CpRRjzkHIGHPOQSkZY85BJyWEEEIp
pYQQQiillAIAAAocAAACbNCUWByg0JAVAUAUAABgDGIMMYYgdFI6KRGETEonpZESWgspZZZKiiXGzFqJrcTYSAmthdYyayXG0mJGrcRYYioAAOzAAQDswEIoNGQlAJAHAEAYoxRjzjlnEGLMOQghNAgx5hyEECrGnHMOQggVY845ByGEzjnnIIQQQueccxBCCKGDEEII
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
]]
for i=1,#data do
local v=V[data:byte(i)]
if v then
acc,bits=acc*64+v,bits+6
if bits>=8 then
bits-=8
out[#out+1]=string.char(math.floor(acc/2^bits))
acc%=2^bits
end
end
if i%20000==0 then task.wait()end
end
writefile(file,table.concat(out))
end
return getcustomasset(file)
end)
return ok and id or nil
end
function G.headbop()
if C.locked or C.inScene or G.bopping or not(U.gui and U.img and C.on)then return end
G.bopping=true
local rgb,fs,fp,v2=Color3.fromRGB,UDim2.fromScale,UDim2.fromOffset,Vector2.new
local black,white,mint=rgb(0,0,0),rgb(255,255,255),rgb(120,255,225)
local wasRoot,wasBoard,wasMini,wasDrag=U.root.Visible,panel~=nil and panel.Visible,C.mini,C.canDrag
local gui,music,rf,cover
local ok,err=pcall(function()
local song=G.headbopSong()
C.locked,C.inScene,C.canDrag=true,true,false
local hud=espContainer.Parent:FindFirstChild("Rayfield")
local hudOn=hud and hud.Enabled
if hud then hud.Enabled=false end
if panel then panel.Visible=false end
U.root.Visible=false
cover=G.headbopIntro()
if hud then hud.Enabled=hudOn end
if panel then panel.Visible=wasBoard end
U.root.Visible=wasRoot
C.pose("happy")
local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or v2(1280,720)
local S=math.min(view.X,view.Y)
local function clamp01(x)return math.clamp(x,0,1)end
local function ease(x)x=clamp01(x)return x*x*(3-2*x)end
gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=62,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local function frame(par,col,z,props)
local f=mk("Frame",{AnchorPoint=v2(0.5,0.5),Position=fs(0.5,0.5),Size=fs(1,1),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=z},par)
for k,v in pairs(props or{})do f[k]=v end
return f
end
local function at(o,x,y)o.Position=UDim2.new(0.5,x*S,0.5,y*S)end
local function round(o)mk("UICorner",{CornerRadius=UDim.new(1,0)},o)end
local function words(par,str,col,z,w,h)
local l=mk("TextLabel",{AnchorPoint=v2(0.5,0.5),Position=fs(0.5,0.5),Size=fp(w*S,h*S),
BackgroundTransparency=1,Text=str,TextColor3=col,TextScaled=true,Font=Enum.Font.Arcade,
ZIndex=z,TextStrokeColor3=black,TextStrokeTransparency=0},par)
return l
end
frame(gui,black,1)
local stage=frame(gui,black,2,{BackgroundTransparency=1,Size=fs(1.1,1.1)})
local sky=frame(stage,rgb(30,30,44),2)
local rays={}
for i=1,10 do
rays[i]=frame(stage,rgb(12,12,20),3,{Size=fp(view.Magnitude*1.3,0.085*S)})
at(rays[i],0,-0.08)
end
local tiles={}
for row=0,5 do
local h=0.028+row*0.014
local y=0.2+row*0.028+row*(row-1)*0.007
local w=0.1+row*0.045
local n=math.ceil(view.X/S/w/2)+1
for col=-n,n do
local t=frame(stage,white,4,{Size=fp(w*S+1,h*S+1)})
at(t,col*w,y+h/2)
tiles[#tiles+1]={f=t,dark=(col+row)%2==0}
end
end
local painted
local function paintBack(a,b)
if painted==a then return end
painted=a
sky.BackgroundColor3=a
for _,r in ipairs(rays)do r.BackgroundColor3=b end
for _,t in ipairs(tiles)do t.f.BackgroundColor3=t.dark and b or a:Lerp(white,0.45)end
end
C.mini=false
C.pose("happy")
for _,h in ipairs(D.hands)do h.f.Name="CapriHand" end
local function copyCapri(par)
local body=U.img:Clone()
for _,o in ipairs(body:GetDescendants())do
if o.Name=="CapriHand" then o:Destroy()end
end
body.AnchorPoint,body.Position,body.Rotation=v2(0.5,0.5),fs(0.5,0.5),0
body.Visible,body.Active,body.Parent=true,false,par
return body
end
local walker=copyCapri(stage)
walker.Size,walker.ZIndex=fp(130,130),7
local walkerScale=mk("UIScale",{Scale=1},walker)
U.root.Visible=false
if panel then panel.Visible=false end
local rg=espContainer.Parent:FindFirstChild("Rayfield")
if rg and rg.Enabled then rf=rg rg.Enabled=false end
local shade=frame(stage,black,9,{BackgroundTransparency=0.6})
local head=frame(stage,black,12,{BackgroundTransparency=1,Visible=false,Size=fp(S*0.62,S*0.62)})
local faces={}
for i,mood in ipairs({"wink","star","sad"})do
C.pose(mood)
faces[i]=copyCapri(head)
faces[i].Size,faces[i].ZIndex,faces[i].Visible=fs(0.95,0.95),2,false
end
local paws={}
for i,sx in ipairs({-1,1})do
local f=D.hands[i].f:Clone()
f.Name,f.Visible,f.Parent="Paw",true,stage
local puff=frame(stage,white,8,{BackgroundTransparency=1,Visible=false})
round(puff)
paws[i]={f=f,sx=sx,puff=puff,line=mk("UIStroke",{Color=mint,Thickness=3},puff)}
end
local function walk(beat,x,y,size,reach,z)
for _,h in ipairs(paws)do
local lift=math.max(0,math.sin(beat*math.pi)*-h.sx)
local k=size*(1+0.22*lift)
h.f.Size,h.f.ZIndex=fp(k,k),z
at(h.f,x+h.sx*(reach-0.035*lift),y-0.11*lift)
h.f.Rotation=h.sx*(8-26*lift)
local age=(beat-(h.sx<0 and 1 or 0))%2
h.puff.Visible=age<0.6
if h.puff.Visible then
local q=age/0.6
h.puff.Size=fp(size*(0.7+1.1*q),size*(0.2+0.3*q))
at(h.puff,x+h.sx*reach,y+size/S*0.5)
h.line.Transparency,h.puff.ZIndex=q,z-1
end
end
end
local queen=frame(stage,black,14,{BackgroundTransparency=1,Visible=false})
local CROWN={".....##.....",".#...##...#.",".##..##..##.",".##.####.##.",".##########.","..########..",
"...######...","...######...","..########..",".##########."}
for pass=1,2 do
local grow=pass==1 and 0.05 or 0
for y,row in ipairs(CROWN)do
for first,after in row:gmatch("()#+()")do
local w=after-first
frame(queen,pass==1 and black or white,pass,{Position=fs((first-1+w/2)/12,(y-0.5)/10),
Size=fs(w/12+grow,1/10+grow)})
end
end
end
local badge=frame(stage,mint,14,{Visible=false})
round(badge)
local mark=words(badge,"!!",white,2,0.1,0.1)
mark.Size=fs(0.75,0.75)
local echo=words(stage,"!!",white,13,0.6,0.45)
echo.TextStrokeTransparency=1
queen.Size,badge.Size=fp(0.2*S,0.18*S),fp(0.15*S,0.15*S)
local bar=frame(gui,rgb(20,20,20),16,{AnchorPoint=v2(0,0.5),Position=UDim2.new(0,14,0.5,0),
Size=UDim2.new(0,14,0.9,0),Visible=false})
local fill=frame(bar,white,17,{AnchorPoint=v2(0.5,1),Position=fs(0.5,1),Size=fs(1,0.5)})
local pixels={}
local COLS=8
local cell=view.X/COLS
local ROWS=math.ceil(view.Y/cell)+1
local BURST={rgb(255,25,115),rgb(0,255,235),white,rgb(130,80,255)}
for r=0,ROWS-1 do
for c=0,COLS-1 do
local x,y=(c+0.5)*cell,(r+0.5)*cell
local p=frame(gui,BURST[(c+r*3)%#BURST+1],20,{Position=fp(x,y),Visible=false})
pixels[#pixels+1]={f=p,d=math.min((v2(x,y)-view/2).Magnitude/(view.Magnitude/2),1)}
end
end
local rings={}
for i=1,3 do
local r=frame(stage,white,6,{BackgroundTransparency=1,Visible=false})
round(r)
rings[i]={f=r,line=mk("UIStroke",{Color=BURST[i],Thickness=6},r)}
end
local bits={}
for i=1,14 do
bits[i]={f=frame(stage,white,6,{Visible=false}),x=math.random(),y=math.random(),v=0.6+math.random()*0.8}
end
local glitch={}
for i=1,7 do glitch[i]=frame(stage,i%2==0 and rgb(255,25,115)or rgb(0,255,235),18,{Visible=false})end
local flash=frame(gui,rgb(215,245,255),21,{BackgroundTransparency=1})
local curtain=frame(gui,black,25)
local finale=words(gui,"BRILLIANT !!",mint,26,0.95,0.17)
finale.TextTransparency,finale.TextStrokeTransparency=1,1
local skip=false
local button=mk("TextButton",{Size=fs(1,1),BackgroundTransparency=1,Text="",ZIndex=30},gui)
button.MouseButton1Click:Connect(function()skip=true end)
if song then
music=mk("Sound",{SoundId=song,Volume=0.93},game:GetService("SoundService"))
local asked=os.clock()
while not music.IsLoaded and os.clock()-asked<4 do task.wait()end
music:Play()
end
local PHASES={
[0]={a=rgb(34,32,50),b=rgb(12,11,20)},
{from=4.2,a=rgb(140,170,115),b=rgb(52,60,80),mark="!!",col=rgb(30,215,190),eval=0.45},
{from=8.4,a=rgb(70,200,195),b=rgb(14,80,105),mark="!!",col=rgb(30,215,190),eval=0.97},
{from=12.4,a=rgb(215,110,100),b=rgb(85,25,50),mark="??",col=rgb(215,40,45),eval=0.04},
}
local BEAT,END=0.52,16.7
local phase,wiping=nil,false
local DROPS={
{at=4.15,power=0.035,len=0.7},
{at=8.35,power=0.025,len=0.45},
{at=12.45,power=0.03,len=0.5},
}
pcall(function()RunService:Set3dRenderingEnabled(false)end)
G.introFade(cover)
local began=os.clock()
while RUN.on and gui.Parent and not skip do
local t=os.clock()-began
if t>=END+0.9 then break end
local beat=t/BEAT
local hit=math.exp(-(beat%1)*4)
local swing=math.sin(beat*math.pi)
for i,r in ipairs(rays)do r.Rotation=i*18+t*9 end
if t<4.2 then
paintBack(PHASES[0].a,PHASES[0].b)
local near=ease(t/3.6)
local size=S*(0.28+0.42*near)
local x,y=swing*0.07*(1-0.4*near),-0.08-math.abs(math.cos(beat*math.pi))*0.035
at(walker,x,y)
walkerScale.Scale=size/130
walker.Rotation=swing*9
walk(beat,x,y+size/S*0.46,size*0.22,size/S*0.42,8)
curtain.BackgroundTransparency=ease(t/0.7)
else
local index=t<8.4 and 1 or(t<12.4 and 2 or 3)
local p=PHASES[index]
if phase~=index then
phase=index
walker.Visible,shade.Visible=false,false
head.Visible,queen.Visible,badge.Visible,bar.Visible=true,true,true,true
for i,f in ipairs(faces)do f.Visible=i==index end
mark.Text,echo.Text,badge.BackgroundColor3=p.mark,p.mark,p.col
end
paintBack(p.a,p.b)
local into=t-p.from
local bob=index==3 and 0.6 or 1
at(head,swing*0.075*bob,-0.02+hit*0.035*bob+(index==3 and 0.04 or 0))
head.Rotation=swing*11*bob
walk(beat,swing*0.02*bob,0.3+(index==3 and 0.03 or 0),0.14*S,0.27,13)
local a=t*math.pi*2/2.2
for i,o in ipairs({queen,badge})do
local ang=a+(i-1)*math.pi
local depth=math.cos(ang)
local z=depth>0 and 14 or 11
o.ZIndex=z
at(o,math.sin(ang)*0.4,0.04+depth*0.05)
end
echo.TextTransparency=1-(index>1 and 0.3*hit or 0)
local from=index==1 and 0.5 or PHASES[index-1].eval
local value=from+(p.eval-from)*ease(into/0.45)
fill.Size=fs(1,value)
curtain.BackgroundTransparency=1
end
local wipe=t>3.7 and t<4.8
if wipe or wiping then
wiping=wipe
for _,p in ipairs(pixels)do
local k=0
if t<4.22 then k=ease((t-3.75-p.d*0.2)/0.22)
else k=1-ease((t-4.25-p.d*0.3)/0.22)end
p.f.Visible=k>0.01
if p.f.Visible then
p.f.Size=fp(cell*k+1,cell*k+1)
p.f.Rotation=(1-k)*90
end
end
end
local since=t>=12.4 and t-12.4 or(t>=8.4 and t-8.4 or t-4.25)
for i,r in ipairs(rings)do
local q=(since-(i-1)*0.1)/0.65
r.f.Visible=q>0 and q<1
if r.f.Visible then
local d=S*(0.2+1.6*ease(q))
r.f.Size=fp(d,d)
at(r.f,0,-0.02)
r.line.Transparency=q
end
end
for i,b in ipairs(bits)do
b.f.Visible=t>=4.25
if b.f.Visible then
if t>=12.4 then
b.f.Size=fp(2,S*0.05)
b.f.Position=fs(b.x,(b.y+t*b.v*1.3)%1)
b.f.BackgroundColor3,b.f.Rotation=rgb(170,200,255),0
elseif t>=8.4 then
b.f.Size=fp(S*0.018,S*0.01)
b.f.Position=fs((b.x+math.sin(t*2+i)*0.03)%1,(b.y+t*b.v*0.35)%1)
b.f.BackgroundColor3,b.f.Rotation=BURST[i%#BURST+1],t*200*b.v+i*30
else
local d=S*0.012*b.v
b.f.Size=fp(d,d)
b.f.Position=fs(b.x,(b.y-t*b.v*0.12)%1)
b.f.BackgroundColor3,b.f.Rotation=white,45
end
end
end
local broken=t>=12.4 and t<12.9
for i,g in ipairs(glitch)do
g.Visible=broken
if broken then
local rnd=Random.new(math.floor(t*20)*10+i)
g.Position=fs(rnd:NextNumber(0.3,0.7),rnd:NextNumber(0,1))
g.Size=fs(rnd:NextNumber(0.3,1),rnd:NextNumber(0.005,0.03))
g.BackgroundTransparency=0.35
end
end
local amp=0
for _,d in ipairs(DROPS)do
local q=(t-d.at)/d.len
if q>=0 and q<1 then amp=math.max(amp,d.power*(1-q))end
end
stage.Position=UDim2.new(0.5,math.sin(t*90)*amp*S,0.5,math.cos(t*70)*amp*S)
local light=math.max(t>=8.4 and 0.7*(1-ease((t-8.4)/0.4))or 0,
t>=12.4 and 0.7*(1-ease((t-12.4)/0.4))or 0)
flash.BackgroundTransparency=1-light
if t>END-1.4 then
local dark=ease((t-(END-1.4))/1.2)
local out=ease((t-(END+0.25))/0.65)
curtain.BackgroundTransparency=math.max(1-dark,out)
finale.TextTransparency=math.max(1-ease((t-(END-1))/0.7),out)
finale.TextStrokeTransparency=finale.TextTransparency
if out>0 then
pcall(function()RunService:Set3dRenderingEnabled(true)end)
for _,o in ipairs(gui:GetChildren())do
if o~=curtain and o~=finale and o~=button then o.Visible=false end
end
end
end
if t<4.8 then RunService.RenderStepped:Wait()else task.wait(1/30)end
end
end)
pcall(function()RunService:Set3dRenderingEnabled(true)end)
if music then pcall(function()music:Destroy()end)end
if gui then gui:Destroy()end
if cover then cover:Destroy()end
if rf and rf.Parent then rf.Enabled=true end
if panel then panel.Visible=wasBoard end
U.root.Visible=wasRoot
C.mini,C.canDrag,C.locked,C.inScene=wasMini,wasDrag,false,false
C.pose(wasMini and "chibi" or "happy")
G.bopping=false
if not ok then warn("[Capri] headbop: " .. tostring(err))end
end
C.headbop=G.headbop
C.film=G.film
task.spawn(function()
while RUN.on and not C.introDone do task.wait(0.5)end
if not RUN.on then return end
task.wait(2)
G.glassSound()G.filmPrep()
pcall(G.mateSong)
pcall(G.mateArt)
end)
local function play(m,list)
local st=G.st
local who=st.side==1 and "You" or "Capri"
local kind=classify(st,list,m,G.history)
local snap
if who=="You" and C.coach then
snap={b=table.clone(st.b),side=st.side,castle=st.castle,ep=st.ep,half=st.half,
wk=st.wk,bk=st.bk,n=st.n,moves=#G.history,count=table.clone(G.count),last=G.lastMove,
r1=report[1].Text,c1=report[1].TextColor3,r2=report[2].Text,c2=report[2].TextColor3,
tally=tally.Text}
end
G.history[#G.history+1]=coord(m.from).. coord(m.to)
make(st,m)
G.endedAt=nil
if#legal(st)==0 then G.endedAt=#G.history G.s2Keep()G.panicStop()end
G.sel,G.lastMove,G.list=nil,m,nil
G.hintTo,G.hintStep=nil,0
if who=="You" then G.count[kind]=(G.count[kind]or 0)+1 end
draw()
mark(m.to,kind)
report[2].Text,report[2].TextColor3=report[1].Text,report[1].TextColor3
report[1].Text=who .. ": " .. coord(m.from).. "-" .. coord(m.to).. "  " .. MARK[kind][1] .. " " .. kind
report[1].TextColor3=MARK[kind][2]
local parts={}
for _,k in ipairs({"Brilliant","Great","Best","Excellent","Good","Book","Inaccuracy","Miss","Mistake","Blunder"})do
if G.count[k]then parts[#parts+1]=MARK[k][1] .. " " .. G.count[k]end
end
tally.Text="Your moves:  " .. table.concat(parts,"   ")
if kind=="Brilliant" then
local match=G.token
G.brilliant(who,coord(m.to))
if G.token~=match then return end
end
if who=="You" and kind=="Brilliant" then G.mood("BRILLIANT!! Did you see that sacrifice?!","star",4,"...that was not in my code.")
elseif who=="You" and kind=="Great" then G.mood("Great move! That was the one to find.","amazed",4,"Hm. You're still fighting.")
elseif who=="You" and kind=="Blunder" and not snap then G.mood("Ooh... are you sure about that one?","worried",4,"Mistake. I saw it from every eye.")end
if snap then
if kind=="Mistake" or kind=="Blunder" then
G.ask(kind,list,snap)
return
end
G.tries=0
if kind=="Best" or kind=="Excellent" or kind=="Great" or kind=="Brilliant" then G.praise="Nice move! " end
end
G.turn()
end
function C.slow()
local input=game:GetService("UserInputService")
return(C.animFps or 30)<=15 or(C.fps or 60)<40 or(input.TouchEnabled and not input.KeyboardEnabled)
end
G.turn=function()
local my,st=G.token,G.st
local mine=st.side==1
status.Text=mine and "Reading the board - your clock is paused" or "Capri is thinking..."
task.spawn(function()
local started=os.clock()
local stamp=os.clock()
local rage=C.extreme and G.s2shown==true
local slow=C.slow()
local cap,slice=nil,rage and 0.028 or mine and 0.012 or 0.022
if slow then slice=mine and 0.008 or 0.014 end
local function pause()
if cap and os.clock()>cap then error("CAP",0)end
if os.clock()-stamp>slice then
task.wait()
stamp=os.clock()
if G.token~=my then coroutine.yield()end
C.touch()
end
end
local READ_TIME,MOVE_TIME=4.5,1
local full=C.extreme and 150 or({Easy=600,Normal=420,Hard=300})[C.diff]
local left=G.time and G.time[-1]or full
local delay=MOVE_TIME
local function posKey(p)return table.concat(p.b,",").."|"..tostring(p.castle).."|"..tostring(p.ep)end
local function within(till,fn)
cap=till
local ok,err=pcall(fn)
cap=nil
if not ok and err~="CAP" then error(err,0)end
return ok
end
local function hold()
local rest=math.min(delay-(os.clock()-started),left-1)
local till=os.clock()+rest
while os.clock()<till do
task.wait(0.1)
if G.token~=my then return false end
C.touch()
end
return RUN.on and G.token==my and not G.over
end
task.wait(0.05)
C.busy=true
local depth=(C.extreme or C.diff=="Hard")and 3 or 2
local list,kill
if mine then
list=analyse(st,depth,pause,true,started+2)
if not(RUN.on and G.token==my)then
if G.token==my then C.busy=false end
return
end
if finishIfOver(list)then C.busy=false return end
local ready,positions={},{}
for _,e in ipairs(list)do
local p={b=table.clone(st.b),side=st.side,castle=st.castle,ep=st.ep,half=st.half,wk=st.wk,bk=st.bk,stack={},n=0}
make(p,e.m)
positions[#positions+1]=p
end
local stop=started+READ_TIME
slice=slow and 0.014 or 0.022
within(stop,function()
for _,p in ipairs(positions)do
ready[posKey(p)]={list=analyse(p,2,pause,false)}
end
for _,p in ipairs(positions)do
local deep=analyse(p,depth,pause,true,stop)
ready[posKey(p)]={list=deep,kill=G.findMate(p,pause),deep=true}
end
end)
while os.clock()<stop and G.token==my do task.wait(0.1)C.touch()end
if G.token==my then C.busy=false end
if not(RUN.on and G.token==my)then return end
G.ready,G.list=ready,list
status.Text=inCheck(st,1)and "CHECK! Your turn." or "Your turn (white)"
draw()
if C.coach then G.tip()end
return
end
local entry=G.ready and G.ready[posKey(st)]
if entry and entry.deep then
list,kill=entry.list,entry.kill
else
within(started+MOVE_TIME-0.2,function()
list=analyse(st,depth,pause,true,started+0.5)
kill=G.findMate(st,pause)
end)
if not list then list=entry and entry.list or analyse(st,2,pause,false)end
kill=kill or(entry and entry.kill)
end
if G.token==my then C.busy=false end
if not(RUN.on and G.token==my)then return end
if finishIfOver(list)then return end
G.list=list
if kill then
if not hold()then return end
play(kill,list)
return
end
local found={}
for _,o in ipairs(G.book)do
local moves=string.split(o.moves," ")
local n,match=#G.history,true
for i=1,n do
if moves[i]~=G.history[i]then match=false break end
end
if match and moves[n+1]then
for _,e in ipairs(list)do
if coord(e.m.from).. coord(e.m.to)==moves[n+1]then
found[#found+1]={m=e.m,o=o}
end
end
end
end
if#found>0 and not rage then
if not hold()then return end
local pick=found[math.random(#found)]
if#G.history==1 then
G.opening=pick.o.name
C.say(pick.o.line,"wink",7)
end
play(pick.m,list)
return
end
local lead=0
for i=1,64 do
local p=st.b[i]
if p~=0 then lead+=(p<0 and 1 or-1)*VAL[math.abs(p)]end
end
if lead>=400 and not rage then
local move=G.finisher(st,list)
if move then
if not hold()then return end
play(move,list)
return
end
end
local slack=C.extreme and 0 or({Easy=50,Normal=15,Hard=0})[C.diff]
local pool={}
for _,e in ipairs(list)do
if list[1].v-e.v<=slack then pool[#pool+1]=e.m end
end
local chance=C.extreme and 0 or({Easy=0.04,Normal=0.01,Hard=0})[C.diff]
if list[1].v<50000 and math.random()<chance then
local slips={}
for _,e in ipairs(list)do
local loss=list[1].v-e.v
if loss>slack and loss<=(C.diff=="Easy" and 450 or 300)then slips[#slips+1]=e.m end
end
if#slips>0 then pool=slips end
end
if not hold()then return end
play(pool[math.random(#pool)],list)
end)
end
local picker
local function choosePromotion(options)
if picker then picker:Destroy()end
picker=mk("Frame",{Position=UDim2.fromOffset(40,182),Size=UDim2.fromOffset(280,100),
BackgroundColor3=DARK,BorderSizePixel=0,Active=true,ZIndex=35},panel)
mk("UIStroke",{Color=GREEN,Thickness=2},picker)
local title=mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,6),Size=UDim2.new(1,0,0,20),
TextSize=14,TextColor3=WHITE,Text="Promote your pawn to:",ZIndex=36},picker)
title.Font=Enum.Font.GothamBold
local names,my={[5]="Queen",[4]="Rook",[3]="Bishop",[2]="Knight"},G.token
for k,m in ipairs(options)do
local b=btn("",picker)
b.Position,b.Size,b.ZIndex=UDim2.fromOffset(10+(k-1)*66,32),UDim2.fromOffset(62,58),36
paint(b,m.promo,36,13,3)
local name=mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,41),Size=UDim2.new(1,0,0,15),
TextSize=11,TextColor3=WHITE,Text=names[m.promo],ZIndex=37},b)
name.Font=Enum.Font.GothamBold
b.MouseButton1Click:Connect(function()
if G.token~=my or not picker then return end
picker:Destroy()
picker=nil
C.touch()
play(m,G.list)
end)
end
end
local function click(i)
local st=G.st
if picker or G.over or not G.list or st.side~=1 then return end
C.touch()
if G.sel then
local found={}
for _,e in ipairs(G.list)do
if e.m.from==G.sel and e.m.to==i then found[#found+1]=e.m end
end
if#found>1 then
table.sort(found,function(x,y)return x.promo>y.promo end)
choosePromotion(found)
return
elseif found[1]then
play(found[1],G.list)
return
end
end
G.sel=st.b[i]>0 and i or nil
draw()
end
function G.hint()
local st=G.st
if picker or G.prompt or G.over or not G.list or not G.list[1]or st.side~=1 then return end
C.touch()
local best=G.list[1]
G.hintStep=(G.hintStep or 0)+1
if G.hintStep==1 or not G.hintPick or G.hintPick.ply~=#G.history then
local found={}
for _,o in ipairs(G.book)do
local moves=string.split(o.moves," ")
local match=moves[#G.history+1]~=nil
for i=1,#G.history do
if moves[i]~=G.history[i]then match=false break end
end
if match then
for _,e in ipairs(G.list)do
if coord(e.m.from).. coord(e.m.to)==moves[#G.history+1]and best.v-e.v<=60 then
found[#found+1]={e=e,name=o.name}
end
end
end
end
G.hintPick={ply=#G.history,book=#found>0 and found[math.random(#found)]or nil}
end
local book=G.hintPick.book
if book then best=book.e end
local m=best.m
local piece=G.names[math.abs(st.b[m.from])]
G.sel=m.from
if G.hintStep==1 then
G.hintTo=nil
G.mood((book and book.name .. ". " or "") .. "Hint: look at your " .. piece .. " on " .. coord(m.from).. ".","wink",8,
"Fine. Your " .. piece .. " on " .. coord(m.from).. ". It won't save you.")
else
G.hintTo=m.to
local text=(book and book.name .. " move: " or "Best move: ") .. piece .. " " .. coord(m.from).. " to " .. coord(m.to).. "."
local other=G.list[2]
if not book and other and best.v-other.v<=30 then
text=text .. " Also good: " .. coord(other.m.from).. " to " .. coord(other.m.to).. "."
end
G.mood(text,"happy",9,"You want it? " .. coord(m.from).. " to " .. coord(m.to).. ". I already saw it.")
end
draw()
end
function G.s2ClockGlitch()
if G.s2ClockOn then return end
G.s2ClockOn=true
local my,rgb=G.token,Color3.fromRGB
task.spawn(function()
local parts={}
for side,l in pairs(G.clockLabels)do
local p={l=l,side=side,ghosts={}}
for i,col in ipairs({rgb(255,30,90),rgb(0,240,255)})do
p.ghosts[i]=mk("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Font=l.Font,TextSize=l.TextSize,
TextScaled=l.TextScaled,TextXAlignment=l.TextXAlignment,TextColor3=col,TextTransparency=0.55,ZIndex=l.ZIndex},l)
end
p.bar=mk("Frame",{BorderSizePixel=0,BackgroundTransparency=1,ZIndex=l.ZIndex},l)
parts[#parts+1]=p
end
local SIGNS={"#","%","&","?","!","0","1"}
while RUN.on and G.s2shown and not G.over and G.token==my do
for _,p in ipairs(parts)do
local t=math.max(0,math.ceil(G.time[p.side]))
local clock=string.format("%d:%02d",math.floor(t/60),t%60)
local name=p.side==1 and "YOU" or "CAPRI"
if math.random()<0.35 then
local i=math.random(#name)
name=name:sub(1,i-1)..SIGNS[math.random(#SIGNS)]..name:sub(i+1)
end
local jump=math.random()<0.15 and 5 or 1.5
p.l.Text=name.." "..clock
p.l.TextColor3=t<=30 and rgb(255,60,140)or(math.random()<0.2 and rgb(70,255,140)or rgb(255,255,255))
for i,g in ipairs(p.ghosts)do
g.Text=p.l.Text
g.Position=UDim2.fromOffset((i==1 and-1 or 1)*(jump+math.random()*2),math.random(-1,1))
end
p.bar.Position=UDim2.fromScale(math.random()*0.7,math.random()*0.9)
p.bar.Size=UDim2.new(0.1+math.random()*0.3,0,0,2)
p.bar.BackgroundColor3=math.random()<0.5 and rgb(0,240,255)or rgb(255,225,40)
p.bar.BackgroundTransparency=math.random()<0.5 and 0.2 or 1
end
task.wait(0.09)
end
for _,p in ipairs(parts)do
for _,g in ipairs(p.ghosts)do g:Destroy()end
p.bar:Destroy()
end
G.s2ClockOn=nil
G.showClock()
end)
end
function G.showClock()
for side,l in pairs(G.clockLabels)do
local t=math.ceil(G.time[side])
l.Text=(side==1 and "YOU " or "CAPRI ").. string.format("%d:%02d",math.floor(t/60),t%60)
l.TextColor3=t<=30 and PINK or WHITE
end
if G.s2shown and not G.over and G.s2ClockGlitch then G.s2ClockGlitch()end
end
function G.panicAsset()
if G.panicId then return G.panicId end
if not(writefile and isfile and getcustomasset)then error("this executor cannot load custom audio")end
local file="capri_orange_v8.ogg"
if not isfile(file)then error("put "..file.." in your executor workspace folder")end
G.panicId=getcustomasset(file)
return G.panicId
end
function G.beatStop()
if not G.s2hold then
if C.stage2 then C.stage2(false)end
if G.s2Clean then G.s2Clean()end
end
local RS=game:GetService("RunService")
if G.beatUndo then
RS:UnbindFromRenderStep("CapriBeatUndo")
RS:UnbindFromRenderStep("CapriBeatApply")
G.beatUndo()
G.beatUndo=nil
end
if G.dramaGui then G.dramaGui:Destroy()G.dramaGui=nil end
if G.dramaGrade then G.dramaGrade:Destroy()G.dramaGrade=nil end
end
function G.dramaBuild()
local rgb,fs,V2=Color3.fromRGB,UDim2.fromScale,Vector2.new
local gui=mk("ScreenGui",{Name="CapriDrama",DisplayOrder=61,IgnoreGuiInset=true,ResetOnSpawn=false,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Enabled=false},espContainer.Parent)
local function box(ax,ay,x,y,w,h,color,z)
return mk("Frame",{AnchorPoint=V2(ax,ay),Position=fs(x,y),Size=fs(w,h),BackgroundColor3=color,
BorderSizePixel=0,ZIndex=z},gui)
end
local D={gui=gui,edges={}}
for i,v in ipairs({{0.5,0,0.5,0,1,0.22,90},{0.5,1,0.5,1,1,0.22,270},{0,0.5,0,0.5,0.16,1,0},{1,0.5,1,0.5,0.16,1,180}})do
local f=box(v[1],v[2],v[3],v[4],v[5],v[6],rgb(220,0,35),1)
mk("UIGradient",{Rotation=v[7],Transparency=NumberSequence.new(0,1)},f)
D.edges[i]=f
end
D.top=box(0.5,0,0.5,0,1,0,Color3.new(0,0,0),2)
D.bottom=box(0.5,1,0.5,1,1,0,Color3.new(0,0,0),2)
D.flash=box(0,0,0,0,1,1,rgb(255,60,80),3)
D.title=mk("TextLabel",{AnchorPoint=V2(0.5,0.5),Position=fs(0.5,0.13),Size=fs(0.8,0.09),
BackgroundTransparency=1,Text="TIME IS RUNNING OUT",Font=Enum.Font.Arcade,TextScaled=true,
TextColor3=Color3.new(1,1,1),TextStrokeColor3=rgb(160,0,25),TextStrokeTransparency=0,ZIndex=4},gui)
D.scale=mk("UIScale",{Scale=1},D.title)
D.lines,D.slices={},{}
for i=1,14 do
local f=box(0.5,0.5,0.5,0.5,0,0,Color3.new(1,1,1),2)
mk("UIGradient",{Transparency=NumberSequence.new(1,0)},f)
f.Visible=false
D.lines[i]=f
end
for i=1,3 do
D.slices[i]=box(0.5,0.5,0.5,0.5,0,0,i%2==0 and rgb(60,240,255)or rgb(255,30,70),3)
D.slices[i].Visible=false
end
D.count=mk("TextLabel",{AnchorPoint=V2(0.5,0.5),Position=fs(0.5,0.86),Size=fs(0.5,0.12),
BackgroundTransparency=1,Text="",Font=Enum.Font.Arcade,TextScaled=true,TextColor3=Color3.new(1,1,1),
TextStrokeColor3=rgb(160,0,25),TextStrokeTransparency=0,ZIndex=4,Visible=false},gui)
D.countScale=mk("UIScale",{Scale=1},D.count)
return D
end
function G.beatStart(my,snd,limit)
G.beatStop()
local RS=game:GetService("RunService")
local FIRST,BEAT,DROP=0.662,0.6668,20.6
local POWER=1
local cam,before,after,addedFov,D,started,finalAt
local rng=Random.new()
local function undo()
if cam then
if cam.CFrame==after then cam.CFrame=before end
if addedFov then cam.FieldOfView+=addedFov end
end
cam,before,after,addedFov=nil,nil,nil,nil
end
G.beatUndo=undo
local function hide()
if D then D.gui.Enabled=false end
if G.dramaGrade then G.dramaGrade.Enabled=false end
end
local function apply()
if G.token~=my or G.over or G.panicSnd~=snd or not RUN.on then G.beatStop()return end
if C.inScene or not snd.IsPlaying or G.time[1]>limit or G.time[-1]>limit then hide()return end
if not D then
D=G.dramaBuild()
G.dramaGui=D.gui
G.dramaGrade=mk("ColorCorrectionEffect",{Name="CapriDramaGrade"},Lighting)
started=os.clock()
end
D.gui.Enabled,G.dramaGrade.Enabled=true,true
local age=os.clock()-started
local t=snd.TimePosition
local since=(t-FIRST)%BEAT
local power=t>=DROP and 1 or t>=10 and 0.8 or 0.6
local hit=t>=FIRST and math.exp(-since*8)*power or 0
local urgency=1-math.clamp(math.min(G.time[1],G.time[-1])/math.max(limit,1),0,1)
local punch=math.exp(-age*2.5)
local q=math.clamp(age/1.2,0,1)
q=q*q*(3-2*q)
for _,e in ipairs(D.edges)do e.BackgroundTransparency=math.clamp(0.6-0.45*hit-0.2*urgency,0,1)end
D.top.Size,D.bottom.Size=UDim2.fromScale(1,0.06*q),UDim2.fromScale(1,0.06*q)
D.flash.BackgroundTransparency=1-0.55*math.exp(-age*6)
local fade=math.clamp((age-3)/0.6,0,1)
D.title.TextTransparency,D.title.TextStrokeTransparency=fade,fade
D.title.Position=UDim2.new(0.5,rng:NextNumber(-6,6)*(punch+hit*0.4),0.13,0)
D.scale.Scale=1+1.5*math.exp(-age*9)+0.08*hit
G.dramaGrade.Saturation=-0.45*q-0.25*urgency
G.dramaGrade.Contrast=0.2*q+0.15*hit
G.dramaGrade.TintColor=Color3.new(1,1,1):Lerp(Color3.fromRGB(255,150,160),0.3*q+0.4*hit)
local last=G.time[1]<=limit*5/12 and G.time[-1]<=limit*5/12
if last and not finalAt then finalAt=os.clock()end
if last and C.extreme and not G.s2done and G.stage2Scene and G.st.side==1 and G.list and not G.prompt then
task.spawn(G.stage2Scene,my)
end
if C.stage2 then C.stage2(last and C.extreme and G.s2shown==true)end
local slam,throb,sway=0,0,0
for _,l in ipairs(D.lines)do l.Visible=last end
D.count.Visible=last
if last then
local f=os.clock()-finalAt
slam=math.exp(-f*2.5)
local p=os.clock()%0.8
throb=math.exp(-p*14)+(p>0.22 and 0.7*math.exp(-(p-0.22)*14)or 0)
sway=math.sin(os.clock()*2.2)*4
local low=math.max(0,math.min(G.time[1],G.time[-1]))
D.title.Text="FINAL MOMENTS"
D.title.TextColor3=Color3.new(1,1,1):Lerp(Color3.fromRGB(255,40,60),throb)
D.title.TextTransparency,D.title.TextStrokeTransparency=0,0
D.scale.Scale=1+2*math.exp(-f*9)+0.16*throb
D.count.Text=string.format("%d:%02d",math.floor(low/60),math.floor(low%60))
D.countScale.Scale=1+0.35*throb+2*math.exp(-f*9)
local view=D.gui.AbsoluteSize
for i,l in ipairs(D.lines)do
local a=i/14*math.pi*2+rng:NextNumber(-0.05,0.05)
local q=(os.clock()*1.6+i*0.137)%1
local reach=0.62-0.2*q
l.Position=UDim2.new(0.5,math.cos(a)*view.X*reach,0.5,math.sin(a)*view.Y*reach)
l.Size=UDim2.fromOffset(view.Magnitude*(0.05+0.12*q),2+throb*2)
l.Rotation=math.deg(math.atan2(math.sin(a)*view.Y,math.cos(a)*view.X))+180
l.BackgroundTransparency=0.55-0.3*throb
end
D.flash.BackgroundTransparency=math.min(D.flash.BackgroundTransparency,1-0.6*math.exp(-f*5),1-0.1*throb)
D.top.Size=UDim2.fromScale(1,0.06+0.025*throb)
D.bottom.Size=D.top.Size
for _,e in ipairs(D.edges)do e.BackgroundTransparency=math.clamp(0.35-0.35*throb,0,1)end
G.dramaGrade.Saturation=-0.85+0.3*throb
G.dramaGrade.Contrast=0.35+0.2*throb
else
D.title.Text="TIME IS RUNNING OUT"
D.title.TextColor3=Color3.new(1,1,1)
end
local broken=last and(slam>0.15 or os.clock()%1.6<0.12)
for _,g in ipairs(D.slices)do
g.Visible=broken
g.Position=UDim2.fromScale(0.5+rng:NextNumber(-0.2,0.2),rng:NextNumber(0,1))
g.Size=UDim2.fromScale(rng:NextNumber(0.2,0.9),rng:NextNumber(0.004,0.02))
g.BackgroundTransparency=0.45
end
do
local X=D.fx
if not X then
X={flames={},embers={},rain={},blocks={},ghosts={}}
D.fx=X
local function bit(z,col)
return mk("Frame",{BorderSizePixel=0,BackgroundColor3=col,ZIndex=z,Active=false},D.gui)
end
for i=1,20 do
local f=bit(i%2==0 and 3 or 2,Color3.new(1,1,1))
f.AnchorPoint=Vector2.new(0.5,1)
local g=mk("UIGradient",{Rotation=90,Transparency=NumberSequence.new(1,0)},f)
X.flames[i]={f=f,g=g}
end
for i=1,12 do X.embers[i]=bit(3,Color3.new(1,1,1))end
for i=1,9 do
X.rain[i]=mk("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0),Size=UDim2.fromScale(0.03,0.45),
Font=Enum.Font.Code,TextScaled=true,ZIndex=2,Text="",Active=false},D.gui)
end
for i=1,8 do X.blocks[i]=bit(3,Color3.new(1,1,1))end
for i,col in ipairs({Color3.fromRGB(0,180,255),Color3.fromRGB(255,25,115)})do
local g=D.title:Clone()
for _,c in ipairs(g:GetChildren())do c:Destroy()end
g.TextColor3,g.ZIndex,g.TextStrokeTransparency=col,D.title.ZIndex-1,1
g.Parent=D.gui
X.ghosts[i]=g
end
end
local now=os.clock()
if now>=(X.next or 0)then
X.next=now+1/30
local hot=last and ColorSequence.new(Color3.fromRGB(0,255,235),Color3.fromRGB(0,60,255))
or ColorSequence.new(Color3.fromRGB(255,230,80),Color3.fromRGB(230,20,10))
for i,v in ipairs(X.flames)do
local n=math.noise(i*0.7,now*(last and 6 or 3))+0.5
local h=(0.07+0.2*math.clamp(n,0,1))*(1+0.5*hit+0.4*urgency)
if last then h=math.floor(h*30)/30 end
v.f.Position=UDim2.fromScale((i-0.5)/20+math.noise(now*2,i)*0.02,1)
v.f.Size=UDim2.fromScale(0.07,h)
if X.stage~=last then v.g.Color=hot end
end
for i,e in ipairs(X.embers)do
local q=(now*(0.25+i%5*0.07)+i*0.137)%1
local sz=math.floor((1-q)*7)+2
e.Position=UDim2.fromScale((i*0.618)%1+math.sin(now*3+i)*0.015,1-q*0.8)
e.Size=UDim2.fromOffset(sz,sz)
e.BackgroundColor3=last and Color3.fromRGB(0,255,235)or Color3.fromRGB(255,150,30)
e.BackgroundTransparency=q
end
local tick=math.floor(now*5)
for i,r in ipairs(X.rain)do
r.Visible=last
if last then
if X.tick~=tick then
local t={}
for k=1,14 do t[k]=math.random(0,1)end
r.Text=table.concat(t,"\n")
end
r.Position=UDim2.fromScale((i-0.5)/9,((now*(0.35+i%4*0.15)+i*0.29)%1.5)-0.45)
r.TextColor3=i%3==0 and Color3.fromRGB(70,255,130)or Color3.fromRGB(0,180,255)
r.TextTransparency=0.25
end
end
local jolt=last and(now%0.9<0.18 or hit>0.6)
for _,b in ipairs(X.blocks)do
b.Visible=jolt
if jolt and X.tick~=tick then
b.Position=UDim2.fromScale(rng:NextNumber(-0.1,0.95),rng:NextNumber(0,1))
b.Size=UDim2.fromScale(rng:NextNumber(0.03,0.3),rng:NextNumber(0.005,0.04))
b.BackgroundColor3=rng:NextInteger(1,2)==1 and Color3.fromRGB(0,180,255)or Color3.fromRGB(70,255,130)
b.BackgroundTransparency=0.35
end
end
for i,g in ipairs(X.ghosts)do
g.Visible=last
g.Text=D.title.Text
local off=(i==1 and-1 or 1)*(jolt and rng:NextInteger(6,18)or 3)
g.Position=D.title.Position+UDim2.fromOffset(off,0)
end
X.tick,X.stage=tick,last
end
end
cam=workspace.CurrentCamera
if not cam then return end
local shake=(0.05+0.12*urgency+0.55*hit+1.1*punch+(last and 0.1 or 0)+0.45*throb+1.4*slam)*POWER
local function r(k)return rng:NextNumber(-k,k)end
before=cam.CFrame
cam.CFrame=before*CFrame.new(r(shake),r(shake),0)
*CFrame.Angles(math.rad(r(shake*1.5)),math.rad(r(shake*1.5)),math.rad(r(shake*6)+sway*POWER))
after=cam.CFrame
local fov=cam.FieldOfView
local zoom=(16*q+10*urgency+14*hit+18*punch+(last and 6 or 0)+12*throb+22*slam)*POWER
cam.FieldOfView=math.max(math.min(fov,25),fov-zoom)
addedFov=fov-cam.FieldOfView
end
RS:BindToRenderStep("CapriBeatUndo",Enum.RenderPriority.Camera.Value-1,undo)
RS:BindToRenderStep("CapriBeatApply",Enum.RenderPriority.Camera.Value+1,apply)
end
function G.panicSong(my,seconds)
local FULL,FADE=0.81,6
task.spawn(function()
local ok,id=pcall(G.panicAsset)
if not(ok and id)then
warn("[Capri] chess song could not load: " .. tostring(id))
C.say("I couldn't load the chess song. Check F9, choom.","worried",8)
return
end
if G.token~=my then return end
local snd,level=nil,0
local limit=seconds*0.6
while RUN.on and G.token==my and not G.over do
local dt=task.wait(0.1)
if G.token~=my or G.over then break end
local ended=G.endedAt==#G.history
if snd and G.panicSnd~=snd then snd,level=nil,0 end
if not snd and not ended and(G.time[1]<=limit or G.time[-1]<=limit)then
snd=mk("Sound",{Name="CapriChessPanic",SoundId=id,Volume=0,Looped=true},game:GetService("SoundService"))
G.panicSnd=snd
snd:Play()
G.beatStart(my,snd,limit)
C.say("Time's running low... here comes the song!","panicked",6)
local check=snd
task.delay(5,function()
if G.panicSnd==check and check.TimeLength==0 then
C.say("The song was made but Roblox won't play it, choom.","worried",8)
end
end)
end
if snd then
if C.inScene then
if snd.IsPlaying then snd:Pause()end
else
if not snd.IsPlaying then snd:Resume()end
level=math.min(1,level+dt/FADE)
snd.Volume=FULL*level
end
end
end
if G.token==my or not RUN.on then G.panicStop()end
end)
end
function G.panicStop()
if G.beatStop then G.beatStop()end
local snd=G.panicSnd
if snd then
G.panicSnd=nil
snd:Stop()
snd:Destroy()
end
end
function G.alarmRun(my,seconds)
local ORANGE=Color3.fromRGB(255,120,0)
local TS=game:GetService("TweenService")
task.spawn(function()
local made,edges,sign,scale,hand,text={},{},nil,nil,nil,nil
local nextBeat,beats=0,0
local function build()
local solid=NumberSequence.new(0,1)
for _,e in ipairs({{0,0,1,0.16,90},{0,0.84,1,0.16,270},{0,0,0.11,1,0},{0.89,0,0.11,1,180}})do
local f=mk("Frame",{Position=UDim2.fromScale(e[1],e[2]),Size=UDim2.fromScale(e[3],e[4]),BackgroundColor3=ORANGE,
BackgroundTransparency=1,BorderSizePixel=0,Active=false,ZIndex=18},U.gui)
mk("UIGradient",{Rotation=e[5],Transparency=solid},f)
edges[#edges+1],made[#made+1]=f,f
end
sign=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,-36),Size=UDim2.fromOffset(150,58),
BackgroundColor3=Color3.fromRGB(45,14,0),BorderSizePixel=0,Visible=false,ZIndex=40},panel)
made[#made+1]=sign
mk("UICorner",{CornerRadius=UDim.new(0,14)},sign)
mk("UIStroke",{Color=ORANGE,Thickness=3},sign)
scale=mk("UIScale",{Scale=0},sign)
local face=mk("Frame",{Position=UDim2.fromOffset(9,9),Size=UDim2.fromOffset(40,40),BackgroundColor3=Color3.new(1,1,1),
BorderSizePixel=0,ZIndex=41},sign)
mk("UICorner",{CornerRadius=UDim.new(1,0)},face)
mk("UIStroke",{Color=ORANGE,Thickness=3},face)
hand=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(4,32),
BackgroundTransparency=1,ZIndex=42},face)
mk("Frame",{Size=UDim2.new(1,0,0.55,0),BackgroundColor3=Color3.fromRGB(200,40,0),BorderSizePixel=0,ZIndex=43},hand)
text=mk("TextLabel",{Position=UDim2.fromOffset(54,4),Size=UDim2.new(1,-58,1,-8),BackgroundTransparency=1,
Font=Enum.Font.GothamBlack,TextSize=17,TextColor3=Color3.fromRGB(255,190,90),ZIndex=41},sign)
text.Font=Enum.Font.GothamBlack
end
while RUN.on and G.token==my and not G.over do
local side=G.st.side
local left=G.time[side]
local low=left<=seconds*0.4 and not(C.inScene or G.prompt)
if low then
if not sign then build()end
sign.Visible=true
local heat=math.clamp(1-left/(seconds*0.4),0,1)
if os.clock()>=nextBeat then
local gap=1-0.55*heat
nextBeat=os.clock()+gap
beats+=1
local m,sec=math.floor(left/60),math.floor(left%60)
text.Text=(side==1 and "YOU\n" or "CAPRI\n").. string.format("%d:%02d",m,sec)
for _,f in ipairs(edges)do
f.BackgroundTransparency=1
TS:Create(f,TweenInfo.new(gap*0.45,Enum.EasingStyle.Sine,Enum.EasingDirection.Out,0,true),
{BackgroundTransparency=0.5-0.45*heat}):Play()
end
scale.Scale=0.6
TS:Create(scale,TweenInfo.new(0.28,Enum.EasingStyle.Back),{Scale=1+0.25*heat}):Play()
sign.Rotation=(beats%2==0 and 1 or-1)*(6+10*heat)
TS:Create(sign,TweenInfo.new(0.35,Enum.EasingStyle.Elastic),{Rotation=0}):Play()
TS:Create(hand,TweenInfo.new(0.2),{Rotation=beats*45}):Play()
end
elseif sign then
sign.Visible,nextBeat=false,0
for _,f in ipairs(edges)do f.Visible=false end
end
if low then for _,f in ipairs(edges)do f.Visible=true end end
task.wait(0.1)
end
for _,o in ipairs(made)do o:Destroy()end
end)
end
function G.startClock()
local seconds=C.extreme and 150 or({Easy=600,Normal=420,Hard=300})[C.diff]
local test=C.stageTest and C.extreme
C.stageTest=nil
local start=test and seconds*0.6-1 or seconds
G.time={[1]=start,[-1]=start}
G.showClock()
local my=G.token
G.panicSong(my,seconds)
G.alarmRun(my,seconds)
if test then
task.spawn(function()
local waited=0
while RUN.on and G.token==my and not G.over and not G.s2done do
local dt=task.wait(0.1)
if not C.inScene then waited+=dt end
if waited>=6 and G.st.side==1 and G.list and not G.prompt and not C.locked and not C.inScene then
for _,side in ipairs({1,-1})do G.time[side]=math.min(G.time[side],seconds*0.24)end
G.showClock()
if G.stage2Scene then task.spawn(G.stage2Scene,my)end
end
end
end)
end
task.spawn(function()
local last=os.clock()
while RUN.on and G.token==my and not G.over do
task.wait(0.1)
local now=os.clock()
local passed=now-last
last=now
if G.token~=my or G.over then return end
if not(G.prompt or C.inScene or C.locked or(G.st.side==1 and not G.list))then
local side=G.st.side
G.time[side]=math.max(0,G.time[side]-passed)
G.showClock()
if G.time[side]<=0 then
local pieces=0
for i=1,64 do
if G.st.b[i]*side<0 then pieces+=1 end
end
G.over,G.list,G.sel,G.hintTo=true,nil,nil,nil
G.s2Keep()
G.panicStop()
G.token+=1
C.busy=false
if picker then picker:Destroy()picker=nil end
draw()
if pieces<=1 then
status.Text="Time out - draw (only a king left to win with)."
else
status.Text=side==1 and "Time's up! Capri wins." or "Capri ran out of time! You win!"
end
C.say(status.Text,side==1 and "wink" or "star",6)
local drawn,capriWon,game=pieces<=1,side==1,G.token
task.delay(1.2,function()
if G.token~=game then return end
if not drawn and G.s2Finale and G.s2Finale(capriWon)then
if G.token==game and C.checkmate then C.checkmate(capriWon and "Capri" or "You")end
else
G.s2Return()
end
end)
return
end
end
end
end)
end
local function build()
if panel then return end
panel=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
Size=UDim2.fromOffset(360,476),BackgroundColor3=DARK,BorderSizePixel=0,Visible=false,
Active=true,ZIndex=20},U.gui)
mk("UIStroke",{Color=PINK,Thickness=2.5},panel)
local function label(y,h,color,size)
local l=mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(12,y),Size=UDim2.new(1,-24,0,h),
Font=Enum.Font.GothamBold,TextSize=size,TextColor3=color,Text="",TextWrapped=true,ZIndex=22},panel)
l.Font=Enum.Font.GothamBold
return l
end
label(10,22,WHITE,17).Text="CAPRI CHESS"
G.clockLabels={[1]=label(10,22,WHITE,13),[-1]=label(10,22,WHITE,13)}
for side,l in pairs(G.clockLabels)do
l.Size=UDim2.fromOffset(100,22)
l.Position=UDim2.fromOffset(side==1 and 12 or 248,10)
end
status=label(36,18,GREEN,13)
for i=1,64 do
local b=btn("",panel)
b.Size=UDim2.fromOffset(40,40)
b.Position=UDim2.fromOffset(20+((i-1)%8)*40,62+math.floor((i-1)/8)*40)
b.Font,b.TextSize,b.ZIndex,b.AutoButtonColor=Enum.Font.GothamBold,32,22,false
b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,0)
b.MouseButton1Click:Connect(function()click(i)end)
cells[i]=b
end
badge=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(22,22),TextSize=13,
TextColor3=WHITE,Visible=false,ZIndex=26},panel)
badge.Font=Enum.Font.GothamBlack
mk("UICorner",{CornerRadius=UDim.new(1,0)},badge)
report={label(386,17,WHITE,13),label(404,16,GREY,12)}
tally=label(422,16,GREY,11)
local function option(text,x,fn)
local b=btn(text,panel)
b.Position,b.Size,b.ZIndex=UDim2.fromOffset(x,444),UDim2.fromOffset(78,24),23
b.TextSize=11
b.MouseButton1Click:Connect(fn)
return b
end
option("RESTART",20,function()C.openChess()end)
local coach
coach=option(C.coach and "COACH: ON" or "COACH: OFF",101,function()
C.coach=not C.coach
coach.Text=C.coach and "COACH: ON" or "COACH: OFF"
C.touch()
C.say(C.coach and "Coach mode on! I'll warn you and let you retry bad moves." or "Coach mode off. You're on your own, choom!","wink",5)
end)
option("HINT",182,function()G.hint()end)
option("QUIT",263,function()C.closeChess()C.say("Good game, choom!","happy",4)end)
C.fx(panel)
end
function C.closeChess()
G.s2hold=nil
if G.panicStop then G.panicStop()end
G.endedAt=nil
G.token=G.token+1
C.busy=false
if panel and panel.Visible then
panel.Visible=false
C.playing=false
end
end
function C.openChess()
if not(U.gui and C.on)then return end
build()
if C.closeFun then C.closeFun()end
C.closeRPS()
C.closeGame()
C.touch()
C.closeSearch()
C.mini=false
U.img.Size=UDim2.fromOffset(130,130)
G.st,G.history,G.count,G.seen=newState(),{},{},{}
G.sel,G.lastMove,G.list,G.over=nil,nil,nil,false
G.opening=nil
G.s2done,G.s2shown=nil,nil
G.hintTo,G.hintStep=nil,0
if picker then picker:Destroy()picker=nil end
G.closePrompt()
G.tries,G.praise=0,nil
report[1].Text,report[2].Text,tally.Text,badge.Visible="","","",false
C.playing=true
panel.Visible=true
draw()
C.say(C.extreme and "EXTREME chess. Half the Hard clock. No mercy, choom." or "Chess time! You're white, choom.","serious",4)
G.startClock()
G.turn()
end
do
local NEON,SCL,HOT=Color3.fromRGB(0,180,255),Color3.fromRGB(70,255,130),Color3.fromRGB(255,25,115)
local BLACK=Color3.new(0,0,0)
local LINES={"I can see you from every eye now.","tick. t1ck. t!ck. Your move, choom.",
"Don't look at the clock. Look at ME.","ERR0R: mercy.dll not found.","You broke time... so I broke too.",
"01000111 00100000 01000111. Hurry up."}
local CODE={"ERROR: time.exe stopped responding","FATAL 0xC4PR1: out of time","board[64] = nil  -- oops",
"while true do corrupt() end","WARNING: hope not found","stack overflow in CAPRI.stage2",
"01000011 01001000 01001111 01001111 01001101","syntax error near 'your king'"}
local function bits(n)local t={}for i=1,n do t[i]=math.random(0,1)end return table.concat(t)end
local function screechAsset()
if G.screechId then return G.screechId end
if not(writefile and getcustomasset)then return nil end
pcall(function()
local RATE,LEN=22050,1.7
local data,phase,held,rng={},0,0,Random.new(7)
for i=0,math.floor(RATE*LEN)-1 do
if i%1500==0 then task.wait()end
local t=i/RATE
local f=700+1500*math.sin(t*19)^2+(math.floor(t*29)%3)*650
phase=phase+f/RATE
if i%3==0 then
local v=(math.sin(phase*6.283)>0 and 0.4 or-0.4)+((phase*1.51)%1-0.5)*0.6+rng:NextNumber(-0.45,0.45)
held=math.floor(v*6+0.5)/6
end
local gate=(math.floor(t*23)%7==3)and 0 or 1
local env=math.min(1,t*40)*math.clamp((LEN-t)*3,0,1)
data[#data+1]=string.pack("<i2",math.floor(math.clamp(held*gate*env,-1,1)*27000))
end
local d=table.concat(data)
writefile("capri_screech_v1.wav","RIFF"..string.pack("<I4",36+#d).."WAVEfmt "
..string.pack("<I4I2I2I4I4I2I2",16,1,1,RATE,RATE*2,2,16).."data"..string.pack("<I4",#d)..d)
G.screechId=getcustomasset("capri_screech_v1.wav")
end)
return G.screechId
end
local function box(parent,x,y,w,h,color,z,alpha)
return mk("Frame",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color,
BackgroundTransparency=alpha or 0,BorderSizePixel=0,ZIndex=z},parent)
end
local function text(parent,str,size,color,z)
return mk("TextLabel",{BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=size,TextColor3=color,
TextStrokeColor3=BLACK,TextStrokeTransparency=0,Text=str,ZIndex=z},parent)
end
local function corruptAsset()
if G.corruptId then return G.corruptId end
if not(writefile and getcustomasset)then return nil end
pcall(function()
local RATE,LEN=22050,1.4
local data,phase,held,rng={},0,0,Random.new(11)
for i=0,math.floor(RATE*LEN)-1 do
if i%1500==0 then task.wait()end
local t=i/RATE
local thud=math.sin(6.283*(90*t-40*t*t))*math.exp(-t*7)*0.8
local crack=rng:NextNumber(-1,1)*math.exp(-t*22)*0.7
phase=phase+(1800*math.exp(-t*2)+(math.floor(t*37)%4)*230)/RATE
if i%5==0 then
held=(math.sin(phase*6.283)>0 and 0.3 or-0.3)+rng:NextNumber(-0.15,0.15)
end
local gate=(math.floor(t*31)%5==2)and 0 or 1
local v=thud+crack+held*gate*math.min(1,t*12)*math.clamp((LEN-t)*2.5,0,1)
data[#data+1]=string.pack("<i2",math.floor(math.clamp(v,-1,1)*28000))
end
local d=table.concat(data)
writefile("capri_corrupt_v1.wav","RIFF"..string.pack("<I4",36+#d).."WAVEfmt "
..string.pack("<I4I2I2I4I4I2I2",16,1,1,RATE,RATE*2,2,16).."data"..string.pack("<I4",#d)..d)
G.corruptId=getcustomasset("capri_corrupt_v1.wav")
end)
return G.corruptId
end
task.delay(8,function()screechAsset()corruptAsset()end)
function G.s2Clean()
if G.s2Folder then G.s2Folder:Destroy()G.s2Folder=nil end
if G.s2Stroke then G.s2Stroke.Color=HOT G.s2Stroke=nil end
end
function G.s2Corrupt()
if G.s2Folder or not panel then return end
local folder=mk("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=30},panel)
G.s2Folder=folder
task.spawn(function()
local id=corruptAsset()
if id and folder.Parent then
local sound=mk("Sound",{Name="CapriCorrupt",SoundId=id,Volume=1.5},game:GetService("SoundService"))
sound:Play()
game:GetService("Debris"):AddItem(sound,3)
end
end)
G.s2Stroke=panel:FindFirstChildOfClass("UIStroke")
if G.s2Stroke then G.s2Stroke.Color=NEON end
local blocks={}
for i=1,22 do blocks[i]=box(folder,0,0,8,4,NEON,31,0.15)end
local scan=box(folder,0,60,360,2,SCL,32,0.55)
local ticker=text(folder,"",10,SCL,33)
ticker.Position,ticker.Size=UDim2.fromOffset(0,465),UDim2.fromOffset(360,12)
task.spawn(function()
local nextLine=os.clock()+9
while folder.Parent and RUN.on do
for i,b in ipairs(blocks)do
local x=i%2==0 and math.random(-14,8)or math.random(340,362)
b.Position=UDim2.fromOffset(x,math.random(0,470))
b.Size=UDim2.fromOffset(math.random(6,26),math.random(2,9))
b.BackgroundColor3=({NEON,SCL,HOT})[math.random(3)]
end
scan.Position=UDim2.fromOffset(0,math.random(60,384))
ticker.Text=math.random()<0.5 and CODE[math.random(#CODE)]or bits(48)
if os.clock()>nextLine and G.st.side==1 and not(C.inScene or G.over)then
nextLine=os.clock()+10
C.say(LINES[math.random(#LINES)],"stare",4)
end
task.wait(0.14)
end
end)
end
function G.s2Backdrop(gui,W,H)
local rgb,off=Color3.fromRGB,UDim2.fromOffset
local COLS={rgb(0,200,255),rgb(0,235,230),rgb(255,40,90),rgb(255,120,170),rgb(60,255,140),rgb(10,20,60)}
local function make(cls,z)
return mk(cls,{BorderSizePixel=0,BackgroundTransparency=1,ZIndex=z},gui)
end
local blocks,stripes,bits={},{},{}
for i=1,18 do blocks[i]=make("Frame",2)end
for i=1,16 do stripes[i]=make("Frame",2)end
for i=1,16 do
local t=make("TextLabel",3)
t.Font,t.TextSize,t.Size=Enum.Font.Code,math.clamp(math.floor(H/34),11,20),off(W*0.3,H/30)
bits[i]=t
end
local function number()
local s={}
for i=1,math.random(9,24)do s[i]=math.random(0,1)end
return table.concat(s)
end
task.spawn(function()
local tick=0
while gui.Parent and RUN.on do
local lv,now=G.s2Level or 0,os.clock()
tick+=1
for i,s in ipairs(stripes)do
local y=(i-1)/16
s.Size=off(W*0.34,H/34)
s.Position=off(W*0.33+math.sin(now*3+y*14)*W*0.07*lv,H*(0.12+y*0.76))
s.BackgroundColor3=i%2==0 and rgb(235,235,235)or(i%6==1 and COLS[3]or rgb(8,8,12))
s.BackgroundTransparency=1-0.55*lv
end
if true then
for _,b in ipairs(blocks)do
if math.random()<0.3 then
local edge=math.random()<0.5 and math.random()*0.28 or 0.72+math.random()*0.28
b.Position=off(W*edge-W*0.06,H*math.random())
b.Size=off(W*(0.02+math.random()*0.18),H*(0.006+math.random()^2*0.12))
b.BackgroundColor3=COLS[math.random(#COLS)]
end
b.BackgroundTransparency=1-lv*(math.random()<0.1 and 0.2 or 0.75)
end
for i,t in ipairs(bits)do
if t.Text=="" or math.random()<0.15 then
t.Text=number()
t.Position=off(((i*0.381)%1)*W*0.85,((i-1)/16)*H)
end
local bright=math.random()<0.25
t.TextColor3=bright and rgb(150,255,255)or rgb(0,140,190)
t.TextTransparency=1-lv*(bright and 1 or 0.55)
t.TextStrokeColor3=rgb(0,200,255)
t.TextStrokeTransparency=1-lv*(bright and 0.45 or 0)
end
end
task.wait(C.slow()and 1/8 or 1/15)
end
end)
end
function G.s2Warp(run,gui,img,secs,from,to)
local off=UDim2.fromOffset
local s=img.Size.X.Offset
local cx,cy=img.Position.X.Offset,img.Position.Y.Offset
local base=img:Clone()
for _,o in ipairs(base:GetDescendants())do
if o:IsA("GuiObject")then
if o.Visible then o.Rotation,o.Active=0,false else o:Destroy()end
end
end
base.AnchorPoint,base.Size,base.Rotation,base.Active=Vector2.new(0,0),off(s,s),0,false
local lite=C.slow()
local N=lite and 5 or 9
local top,tall=cy-s*1.05,s*1.7
local band=tall/N
local function copy(parent,x,y)
local c=base:Clone()
c.Position,c.ZIndex=off(x,y),5
c.Parent=parent
return c
end
local ghosts={}
for i,col in ipairs(lite and{}or{Color3.fromRGB(255,30,80),Color3.fromRGB(0,230,255)})do
local g=copy(gui,cx-s/2,cy-s/2)
g.ZIndex,g.ImageColor3,g.ImageTransparency=4,col,0.6
for _,o in ipairs(g:GetDescendants())do
if o:IsA("GuiObject")then
o.BackgroundColor3=col
if o.BackgroundTransparency<1 then o.BackgroundTransparency=0.72 end
end
end
ghosts[i]=g
end
local slices={}
for i=1,N do
local f=mk("Frame",{BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,ZIndex=5,
Size=off(s*2.5,band+1),Position=off(cx-s*1.25,top+(i-1)*band)},gui)
copy(f,s*0.75,s*0.55-(i-1)*band)
slices[i]=f
end
base:Destroy()
local bars={}
local COLS={Color3.fromRGB(0,240,255),Color3.fromRGB(255,30,90),Color3.fromRGB(255,225,40),Color3.new(1,1,1)}
for i=1,12 do
bars[i]=mk("Frame",{BorderSizePixel=0,BackgroundTransparency=1,ZIndex=6},gui)
end
img.Visible=false
local last=0
run(secs,function(_,k)
local p=from+(to-from)*k
local t=os.clock()
for i,f in ipairs(slices)do
local dx=math.sin(t*13+i*0.85)*p*s*0.3
if math.random()<p*0.12 then dx+=math.random(-1,1)*s*0.45 end
local dy=(i-(N+1)/2)*math.sin(t*8)*p*s*0.035
f.Position=off(cx-s*1.25+dx,top+(i-1)*band+dy)
end
for i,g in ipairs(ghosts)do
local side=i==1 and-1 or 1
g.Position=off(cx-s/2+side*p*s*0.32+math.random(-4,4)*p,cy-s/2+side*math.sin(t*6)*p*s*0.12)
end
if t-last>0.06 then
last=t
for _,b in ipairs(bars)do
b.Position=off(cx-s*(0.5+math.random()*0.8),cy+(math.random()-0.5)*s*1.5)
b.Size=off(s*(0.3+math.random()*1.3),math.random(2,math.max(3,math.floor(s*0.05))))
b.BackgroundColor3=COLS[math.random(#COLS)]
b.BackgroundTransparency=math.random()<p*0.7 and 0.25 or 1
end
end
end)
for _,f in ipairs(slices)do f:Destroy()end
for _,g in ipairs(ghosts)do g:Destroy()end
for _,b in ipairs(bars)do b:Destroy()end
img.Visible=true
end
function G.s2Shatter(gui,x,y,R)
local TS=game:GetService("TweenService")
local off=UDim2.fromOffset
local rgb=Color3.fromRGB
local YEL,RED,CYAN=rgb(255,225,40),rgb(255,40,70),rgb(0,230,255)
local function info(secs,delay)return TweenInfo.new(secs,Enum.EasingStyle.Quart,Enum.EasingDirection.Out,0,false,delay or 0)end
local function line(ax,ay,bx,by,thick,col,delay)
local dx,dy=bx-ax,by-ay
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=off(ax,ay),Size=off(0,thick),
Rotation=math.deg(math.atan2(dy,dx)),BackgroundColor3=col,BorderSizePixel=0,ZIndex=17},gui)
TS:Create(f,info(0.18,delay),{Position=off((ax+bx)/2,(ay+by)/2),Size=off(math.sqrt(dx*dx+dy*dy),thick)}):Play()
TS:Create(f,info(0.6,1+delay),{BackgroundTransparency=1}):Play()
game:GetService("Debris"):AddItem(f,2.5)
end
for i=1,10 do
local a=i*math.pi/5+math.random()*0.35
local mx,my=x+math.cos(a)*R*0.4,y+math.sin(a)*R*0.4
local b=a+math.random()*0.4-0.2
line(x,y,mx,my,6,i%2==0 and YEL or RED,0)
line(mx,my,mx+math.cos(b)*R*0.8,my+math.sin(b)*R*0.8,3,i%2==0 and rgb(255,255,255)or YEL,0.12)
line(mx,my,mx+math.cos(a+0.9)*R*0.22,my+math.sin(a+0.9)*R*0.22,2,CYAN,0.2)
end
for i=1,18 do
local a=math.random()*math.pi*2
local d=math.random(6,20)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=off(x,y),Size=off(d,d*1.6),Rotation=math.random(0,360),
BackgroundColor3=({YEL,RED,CYAN})[i%3+1],BorderSizePixel=0,ZIndex=17},gui)
TS:Create(f,info(1),{Position=off(x+math.cos(a)*R*(0.5+math.random()*0.6),y+math.sin(a)*R*(0.5+math.random()*0.6)),
Rotation=f.Rotation+360,BackgroundTransparency=1}):Play()
game:GetService("Debris"):AddItem(f,1.2)
end
end
function G.s2Rings(gui,x,y,size)
local TS=game:GetService("TweenService")
for i,col in ipairs({Color3.fromRGB(0,230,255),Color3.fromRGB(255,30,110),Color3.fromRGB(70,255,140)})do
task.delay((i-1)*0.14,function()
if not gui.Parent then return end
local r=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(20,20),
BackgroundTransparency=1,ZIndex=16},gui)
mk("UICorner",{CornerRadius=UDim.new(0.5,0)},r)
local edge=mk("UIStroke",{Color=col,Thickness=10},r)
local info=TweenInfo.new(0.7,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
TS:Create(r,info,{Size=UDim2.fromOffset(size,size)}):Play()
TS:Create(edge,info,{Transparency=1,Thickness=1}):Play()
end)
end
end
function G.stage2Scene(my)
if G.s2done or C.inScene or C.locked or not(C.on and U.gui and U.img and panel and panel.Visible)then return end
G.s2done=true
C.inScene,C.locked,C.searching,C.mini=true,true,false,false
C.tok=(C.tok or 0)+1
U.bubble.Visible=false
local canDrag=C.canDrag
C.canDrag=false
local img=U.img
local saved={img.Parent,img.Size,img.Position,img.AnchorPoint,img.Rotation,img.Visible}
local RS=game:GetService("RunService")
local song=G.panicSnd
local paused=song and song.IsPlaying
if paused then song:Pause()end
local gui,snd,skip=nil,nil,false
local ok,err=pcall(function()
img.Visible,img.Rotation=true,0
C.pose("stare")
gui=mk("ScreenGui",{Name="CapriStage2",DisplayOrder=62,IgnoreGuiInset=true,ResetOnSpawn=false,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local dim=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(14,6,24),BackgroundTransparency=1,
Text="",AutoButtonColor=false,BorderSizePixel=0,ZIndex=1},gui)
local opened,tapped=os.clock(),0
dim.MouseButton1Click:Connect(function()
local now=os.clock()
if now-opened>2 and now-tapped<0.5 then skip=true end
tapped=now
end)
task.wait()
task.wait()
local origin,view=dim.AbsolutePosition,dim.AbsoluteSize
local W,H=view.X,view.Y
local home=img.AbsolutePosition+img.AbsoluteSize/2-origin
local homeSize=img.AbsoluteSize.X
img.Parent,img.ZIndex,img.AnchorPoint=gui,5,Vector2.new(0.5,0.5)
local x,y,s=home.X,home.Y,homeSize
local function place(dx,dy)
img.Position=UDim2.fromOffset(x+(dx or 0),y+(dy or 0))
img.Size=UDim2.fromOffset(s,s)
end
place()
local top=box(gui,0,0,W,0,BLACK,20)
local bottom=box(gui,0,H,W,0,BLACK,20)
bottom.AnchorPoint=Vector2.new(0,1)
bottom.Position=UDim2.fromOffset(0,H)
local flash=box(gui,0,0,W,H,Color3.new(1,1,1),18,1)
local caption=text(gui,"",math.clamp(math.floor(H/32),14,26),SCL,25)
caption.AnchorPoint,caption.Position,caption.Size=Vector2.new(0.5,1),UDim2.fromOffset(W/2,H*0.97),UDim2.fromOffset(W*0.9,H*0.09)
caption.TextWrapped=true
local slices,rain={},{}
for i=1,14 do slices[i]=box(gui,0,0,10,4,i%2==0 and NEON or HOT,15,1)end
for i=1,16 do
rain[i]=text(gui,"",14,i%3==0 and SCL or NEON,3)
rain[i].Size=UDim2.fromOffset(16,H*0.5)
rain[i].TextTransparency=1
end
local function glitch(power)
for _,f in ipairs(slices)do
f.BackgroundTransparency=math.random()<power and 0.35 or 1
f.Position=UDim2.fromOffset(math.random(-40,math.floor(W)),math.random(0,math.floor(H)))
f.Size=UDim2.fromOffset(math.random(30,math.floor(W*0.45)),math.random(2,14))
end
end
local function fall(alpha)
for i,r in ipairs(rain)do
r.TextTransparency=alpha
if alpha<1 then
r.Text=table.concat(string.split(bits(14),""),"\n")
r.Position=UDim2.fromOffset((i-0.5)*W/16,((os.clock()*(0.3+i%4*0.12)+i*0.21)%1.4-0.4)*H)
end
end
end
local function run(secs,fn)
local t0=os.clock()
while true do
if G.token~=my or not RUN.on then error("closed",0)end
local k=skip and 1 or math.clamp((os.clock()-t0)/secs,0,1)
local e=k*k*(3-2*k)
if fn then fn(e,k)end
C.touch()
if k>=1 then break end
RS.RenderStepped:Wait()
end
end
local function line(str,hold)
caption.Text=str
caption.MaxVisibleGraphemes=0
local n=0
run(#str*0.028,function(_,k)
local m=math.floor(k*#str)
if m>n then n=m caption.MaxVisibleGraphemes=m if m%4==0 then C.blip("stare")end end
end)
caption.MaxVisibleGraphemes=-1
run(hold or 0.6)
end
local function move(secs,tx,ty,ts,extra)
local x0,y0,s0=x,y,s
run(secs,function(e,k)
x,y,s=x0+(tx-x0)*e,y0+(ty-y0)*e,s0+(ts-s0)*e
place()
if extra then extra(e,k)end
end)
end
move(1,W/2,H*0.5,H*0.4,function(e)
dim.BackgroundTransparency=1-0.95*e
top.Size,bottom.Size=UDim2.fromOffset(W,H*0.11*e),UDim2.fromOffset(W,H*0.11*e)
end)
line("...we're out of time.")
G.s2Level=0
G.s2Backdrop(gui,W,H)
local s0=s
run(1.6,function(e)
s=s0+(H*0.78-s0)*e
place(math.random(-1,1)*e*9,math.random(-1,1)*e*9)
glitch(e*e*0.5)
G.s2Level=e*0.6
end)
line("something is s-splitting me open--",0.3)
G.s2Level=1
place()
G.s2Warp(run,gui,img,1.8,0.1,1.2)
flash.BackgroundTransparency=0
if C.stage2 then C.stage2(true)end
G.s2shown=true
local eyes=C.stage2Eyes and C.stage2Eyes()or{}
local sizes,labels={},{}
for i,f in ipairs(eyes)do
sizes[i]=f.Size
f.Visible=false
local l=text(f,"",10,Color3.new(1,1,1),3)
l.Size,l.TextScaled,l.TextTransparency,l.TextStrokeTransparency=UDim2.fromScale(1,1),true,0.45,1
labels[i]=l
end
s=H*0.5
place()
caption.Text=""
G.s2Rings(gui,x,y,H*1.3)
G.s2Shatter(gui,x,y,H*0.75)
G.s2Warp(run,gui,img,1.5,1.2,0)
run(0.35,function(e)flash.BackgroundTransparency=e end)
local shown=0
run(#eyes*0.17+0.3,function(_,k)
local m=math.min(#eyes,math.floor(k*(#eyes+1.5)))
while shown<m do
shown=shown+1
eyes[shown].Visible=true
labels[shown].Text=bits(5).."\n"..bits(5)
C.blip("shock")
end
for i=1,shown do
local grow=(i==shown)and 1.45 or 1
eyes[i].Size=UDim2.fromScale(sizes[i].X.Scale*grow,sizes[i].Y.Scale*grow)
end
place(math.random(-4,4),math.random(-4,4))
glitch(0.15)
end)
for i,f in ipairs(eyes)do f.Visible=true f.Size=sizes[i]labels[i].Text=bits(5).."\n"..bits(5)end
local id=not skip and screechAsset()
if id then
snd=mk("Sound",{Name="CapriScreech",SoundId=id,Volume=2},game:GetService("SoundService"))
snd:Play()
end
caption.Text,caption.TextColor3,caption.MaxVisibleGraphemes="SKRRR##!!EEEE--01101--EEK!!",HOT,-1
local tick=0
run(1.7,function(_,k)
local power=1-k*0.6
s=H*(0.5+0.22*power+math.random()*0.03)
place(math.random(-30,30)*power,math.random(-22,22)*power)
local now=math.floor(os.clock()*16)
if now~=tick then
tick=now
glitch(0.85*power)
fall(0.3)
for i=1,#labels do labels[i].Text=bits(5).."\n"..bits(5)end
end
flash.BackgroundTransparency=(k<0.1)and 0.3+k*7 or 1
end)
glitch(0)
s=H*0.5
place()
caption.TextColor3=SCL
line("...oh. there's so much MORE of me now.",0.8)
line("I can see every second you wasted.",0.8)
caption.Text=""
move(1.5,home.X,home.Y,homeSize*1.15,function(e)
dim.BackgroundTransparency=0.05+0.95*e
G.s2Level=1-e
fall(0.3+0.7*e)
end)
run(0.4)
local pp=panel.AbsolutePosition-origin
local ps=panel.AbsoluteSize
local right=home.X>pp.X+ps.X/2
local tx=right and math.min(pp.X+ps.X+homeSize*0.55,W-homeSize*0.4)or math.max(pp.X-homeSize*0.55,homeSize*0.4)
local ty=pp.Y+ps.Y*0.55
local x0,y0=x,y
local step=0
run(3.2,function(_,k)
x,y=x0+(tx-x0)*k,y0+(ty-y0)*k
local swing=math.sin(k*math.pi*7)
img.Rotation=swing*5
place(0,-math.abs(swing)*homeSize*0.09)
local m=math.floor(k*7)
if m>step then
step=m
local foot=text(gui,bits(4),13,NEON,4)
foot.AnchorPoint,foot.Position,foot.Size=Vector2.new(0.5,0.5),UDim2.fromOffset(x,y+s*0.55),UDim2.fromOffset(60,14)
foot.TextTransparency=0.25
C.blip("stare")
end
end)
img.Rotation=0
line("this little window of yours...",0.4)
local edge=right and pp.X+ps.X or pp.X
move(0.22,edge,ty,homeSize*1.35)
flash.BackgroundTransparency=0.35
G.s2Corrupt()
move(0.3,tx,ty,homeSize*1.15,function(e)flash.BackgroundTransparency=0.35+0.65*e end)
caption.Text="...is MINE now."
local popups,made,last={},0,0
run(2.6,function(_,k)
local want=math.floor(math.min(1,k*1.25)*9)
while made<want do
made=made+1
local p=text(gui,CODE[(made-1)%#CODE+1],12,made%2==0 and SCL or Color3.new(1,1,1),12)
p.BackgroundTransparency,p.BackgroundColor3=0.1,made%3==0 and Color3.fromRGB(120,0,50)or Color3.fromRGB(0,25,70)
p.AutomaticSize,p.Size=Enum.AutomaticSize.X,UDim2.fromOffset(0,20)
p.AnchorPoint=Vector2.new(0.5,0.5)
p.Position=UDim2.fromOffset(pp.X+ps.X*(0.2+math.random()*0.6),pp.Y+ps.Y*(made-0.5)/9)
popups[#popups+1]=p
C.blip("shock")
end
if os.clock()-last>0.07 then
last=os.clock()
glitch(0.5*(1-k))
for _,p in ipairs(popups)do p.TextTransparency=math.random()<0.08 and 0.7 or 0 end
end
end)
local from={}
for i,p in ipairs(popups)do from[i]=p.Position end
local sx,sy,ss=x,y,s
run(1.3,function(e)
glitch(0.25*(1-e))
for i,p in ipairs(popups)do
p.Position=from[i]:Lerp(UDim2.fromOffset(pp.X+ps.X/2,pp.Y+ps.Y/2),e)
p.TextTransparency,p.TextStrokeTransparency,p.BackgroundTransparency=e,e,0.1+0.9*e
end
x,y,s=sx+(home.X-sx)*e,sy+(home.Y-sy)*e,ss+(homeSize-ss)*e
place(0,-math.sin(e*math.pi)*homeSize*0.35)
top.Size,bottom.Size=UDim2.fromOffset(W,H*0.11*(1-e)),UDim2.fromOffset(W,H*0.11*(1-e))
caption.TextTransparency,caption.TextStrokeTransparency=e,e
end)
end)
C.warp=0
if not ok and err~="closed" then warn("[Capri stage 2] "..tostring(err))end
img.Parent,img.Size,img.Position,img.AnchorPoint,img.Rotation,img.Visible=unpack(saved,1,6)
if gui then gui:Destroy()end
if snd then task.delay(2,function()snd:Destroy()end)end
C.inScene,C.locked,C.canDrag=false,false,canDrag
if G.token==my and not G.over then
if C.stage2 then C.stage2(true)end
G.s2shown=true
G.s2Corrupt()
if paused and song.Parent then song:Resume()end
C.say("Tick, t1ck... your move, choom. All my eyes are watching.","stare",6)
if not ok then C.say("Stage 2 error: "..tostring(err),"worried",20)end
end
end
local plainPose=C.pose
C.pose=function(name,...)
if G.s2shown and panel and panel.Visible and(not G.over or G.s2hold)then name="stare" end
return plainPose(name,...)
end
function G.mood(str,pose,hold,creepy)
if G.s2shown and not G.over then C.say(creepy,"stare",hold)
else C.say(str,pose,hold)end
end
function G.s2Keep()
if G.s2shown then G.s2hold=true end
end
local function revert()
G.s2hold,G.s2shown=nil,nil
if C.stage2 then C.stage2(false)end
G.s2Clean()
end
local function deathAsset()
if G.deathId then return G.deathId end
if not(writefile and getcustomasset)then return nil end
pcall(function()
local RATE,LEN=22050,2.6
local data,phase,held,rng={},0,0,Random.new(23)
for i=0,math.floor(RATE*LEN)-1 do
if i%1500==0 then task.wait()end
local t=i/RATE
local f=1900-520*t+900*math.sin(t*41)^2+(math.floor(t*19)%4)*480
phase=phase+f/RATE
if i%4==0 then
local v=math.sin(phase*6.283)+((phase*0.503)%1-0.5)*1.4+rng:NextNumber(-0.7,0.7)
held=math.floor(math.clamp(v*2.5,-1,1)*3+0.5)/3
end
local stutter=(t>1.5 and math.floor(t*28)%3==0)and 0 or 1
local env=math.min(1,t*60)*math.clamp((LEN-t)*2,0,1)
data[#data+1]=string.pack("<i2",math.floor(held*stutter*env*32000))
end
local d=table.concat(data)
writefile("capri_death_screech_v1.wav","RIFF"..string.pack("<I4",36+#d).."WAVEfmt "
..string.pack("<I4I2I2I4I4I2I2",16,1,1,RATE,RATE*2,2,16).."data"..string.pack("<I4",#d)..d)
G.deathId=getcustomasset("capri_death_screech_v1.wav")
end)
return G.deathId
end
task.delay(12,deathAsset)
function G.s2Mosh(parent,W,H)
local rgb,off=Color3.fromRGB,UDim2.fromOffset
local lite=C.slow()
local CYAN,PINK,GREY,RED,YEL=rgb(0,200,240),rgb(245,130,140),rgb(125,125,130),rgb(235,25,55),rgb(255,230,40)
local COLS={CYAN,CYAN,CYAN,PINK,GREY,RED,Color3.new(1,1,1),Color3.new(0,0,0)}
local layer=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=3},parent)
local fxs={level=0,layer=layer}
local blocks,smears,stripes,pixels,codes={},{},{},{},{}
for i=1,(lite and 8 or 18)do blocks[i]=box(layer,0,0,10,10,COLS[i%#COLS+1],1,1)end
for i=1,(lite and 14 or 34)do
local f=box(layer,0,0,W*0.22,H*0.014,i%2==0 and Color3.new(1,1,1)or BLACK,2,1)
f.Rotation=-14
mk("UIStroke",{Color=RED,Thickness=1,Transparency=1},f)
stripes[i]=f
end
for i=1,(lite and 6 or 14)do smears[i]=box(layer,0,0,10,4,COLS[i%#COLS+1],3,1)end
for i=1,(lite and 20 or 60)do pixels[i]=box(layer,0,0,8,8,i%5==0 and YEL or RED,4,1)end
for i=1,(lite and 4 or 10)do
codes[i]=text(layer,"",13,i%2==0 and YEL or rgb(255,120,60),5)
codes[i].Size,codes[i].TextTransparency,codes[i].TextStrokeTransparency=off(W*0.3,16),1,1
end
task.spawn(function()
local tick=0
while layer.Parent and RUN.on do
local lv,now=fxs.level,os.clock()
tick+=1
for i,f in ipairs(blocks)do
if math.random()<0.25 then
f.Position=off(math.random()*W*0.95-W*0.05,math.random()*H)
f.Size=off(W*(0.04+math.random()*0.2),H*(0.01+math.random()^2*0.18))
end
f.BackgroundTransparency=lv<0.05 and 1 or 1-lv*0.75
end
local n=#stripes
for i,f in ipairs(stripes)do
local col=(i-1)%2
local y=(i-1)/n
f.Position=off(W*(0.2+col*0.38)+math.sin(now*6+i*0.55)*W*0.05,H*(0.08+y*0.8))
f.BackgroundTransparency=1-lv*0.7
f:FindFirstChildOfClass("UIStroke").Transparency=1-lv*0.8
end
for _,f in ipairs(smears)do
f.Position=off(math.random(-60,math.floor(W*0.7)),math.random(0,math.floor(H)))
f.Size=off(W*(0.15+math.random()*0.6),math.random(1,7))
f.BackgroundTransparency=math.random()<lv*0.7 and 0.15 or 1
end
for i,f in ipairs(pixels)do
if math.random()<0.15 then
local d=math.random(6,20)
local x,y=math.random()^2*W*0.3,math.random()^2*H*0.3
f.Position,f.Size=off(i%2==0 and x or W-x-d,i%4<2 and y or H-y-d),off(d,d)
end
f.BackgroundTransparency=1-lv
end
if tick%2==0 then
for i,t in ipairs(codes)do
t.Text=string.format("#%04X%04X %d%d%d%d%d%d%d%d",math.random(0,65535),math.random(0,65535),math.random(0,1),math.random(0,1),
math.random(0,1),math.random(0,1),math.random(0,1),math.random(0,1),math.random(0,1),math.random(0,1))
t.Position=off((i%2==0 and 0.02 or 0.68)*W,H*(0.1+0.8*((i*0.618)%1)))
t.TextTransparency=1-lv
end
end
task.wait(lite and 0.14 or 0.07)
end
end)
return fxs
end
function G.s2Cracks(parent,x,y,R)
local rgb,off=Color3.fromRGB,UDim2.fromOffset
local TS=game:GetService("TweenService")
local lite=C.slow()
local CYAN,YEL,RED=rgb(0,230,255),rgb(255,230,40),rgb(255,30,70)
local layer=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=4},parent)
local function line(ax,ay,bx,by,thick,col,z,delay)
local dx,dy=bx-ax,by-ay
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=off(ax,ay),Size=off(0,thick),
Rotation=math.deg(math.atan2(dy,dx)),BackgroundColor3=col,BorderSizePixel=0,ZIndex=z},layer)
TS:Create(f,TweenInfo.new(0.25,Enum.EasingStyle.Quart,Enum.EasingDirection.Out,0,false,delay),
{Position=off((ax+bx)/2,(ay+by)/2),Size=off(math.sqrt(dx*dx+dy*dy),thick)}):Play()
end
for i=1,(lite and 6 or 12)do
local side=i%2==0 and 1 or-1
local y1=y+((i*0.618)%1-0.5)*R
local x1,x2=x+side*R*0.22,x+side*R*(0.45+0.3*((i*0.381)%1))
local y2=y1+((i%3)-1)*R*0.18
line(x1,y1,x2,y1,3,CYAN,1,0)
line(x2,y1,x2+side*math.abs(y2-y1),y2,3,CYAN,1,0.1)
local node=box(layer,x2+side*math.abs(y2-y1),y2,10,10,BLACK,2)
node.AnchorPoint=Vector2.new(0.5,0.5)
mk("UICorner",{CornerRadius=UDim.new(1,0)},node)
mk("UIStroke",{Color=CYAN,Thickness=3},node)
end
for i=1,(lite and 5 or 8)do
local a=i*math.pi*2/(lite and 5 or 8)+math.random()*0.4
local px,py=x,y
for seg=1,(lite and 4 or 6)do
local d=R*seg/(lite and 4 or 6)
local nx,ny=x+math.cos(a)*d+math.random(-12,12),y+math.sin(a)*d+math.random(-12,12)
line(px,py,nx,ny,7,seg%3==0 and YEL or seg%2==0 and Color3.new(1,1,1)or BLACK,4,seg*0.04)
line(px+4,py+4,nx+4,ny+4,3,RED,3,seg*0.04)
if seg==2 or seg==3 then
local b=a+math.pi*2/(lite and 5 or 8)
line(nx,ny,x+math.cos(b)*d*0.9,y+math.sin(b)*d*0.9,2,Color3.new(1,1,1),5,0.3)
end
px,py=nx,ny
end
end
return layer
end
function G.s2ErrorWindow(parent,warn,x,y,w,h,z)
local rgb,off=Color3.fromRGB,UDim2.fromOffset
local BLUE,WHITE,GREY,DARKG=rgb(35,70,160),Color3.new(1,1,1),rgb(190,190,190),rgb(90,90,95)
local f=box(parent,x,y,w,h,warn and rgb(247,246,240)or rgb(234,234,214),z)
mk("UIStroke",{Color=DARKG,Thickness=2},f)
box(f,4,h,w,4,DARKG,0)
box(f,w,4,4,h,DARKG,0)
local function label(par,str,size,col,px,py,pw,ph,bg)
local t=text(par,str,size,col,3)
t.Font,t.TextStrokeTransparency=Enum.Font.Arcade,1
t.Position,t.Size=off(px,py),off(pw,ph)
if bg then t.BackgroundTransparency,t.BackgroundColor3=0,bg end
return t
end
box(f,2,2,w-4,20,BLUE,1)
label(f,"system error",12,WHITE,8,2,w-60,20).TextXAlignment=Enum.TextXAlignment.Left
label(f,"X",12,WHITE,w-20,4,16,16,warn and DARKG or rgb(205,35,50))
if warn then
label(f,"?",12,BLACK,w-39,4,16,16,GREY)
for i=0,7 do box(f,26-i*2.5,30+i*4,5+i*5,4,rgb(255,220,20),2)end
box(f,26,39,5,12,BLACK,3)
box(f,26,54,5,5,BLACK,3)
else
local dot=box(f,12,31,32,32,rgb(215,30,45),2)
mk("UICorner",{CornerRadius=UDim.new(1,0)},dot)
for _,rot in ipairs({45,-45})do
local bar=box(dot,16,16,22,6,WHITE,1)
bar.AnchorPoint,bar.Rotation=Vector2.new(0.5,0.5),rot
end
end
label(f,warn and"Warning!"or"Error!",16,BLACK,54,27,w-58,18).TextXAlignment=Enum.TextXAlignment.Left
local msg=label(f,warn and"CAPRI IS SPLITTING.\nPLEASE CHECK YOUR KING."or"KING.EXE HAS WON.\nPLEASE TRY AGAIN LATER.",10,BLACK,54,46,w-58,26)
msg.TextXAlignment,msg.TextScaled=Enum.TextXAlignment.Left,true
box(f,w/2-34,h-24,70,20,DARKG,1)
label(f,warn and"OK"or"CANCEL",12,BLACK,w/2-36,h-26,69,19,GREY)
return f
end
function G.s2Finale(capriWon)
local my=G.token
while RUN.on and G.token==my and(C.locked or C.inScene)do task.wait(0.1)end
if G.token~=my or not RUN.on then return false end
if not(G.s2shown and C.on and U.gui and U.img and panel and panel.Visible)then return false end
C.inScene,C.locked,C.searching,C.mini=true,true,false,false
C.tok=(C.tok or 0)+1
U.bubble.Visible=false
local canDrag=C.canDrag
C.canDrag=false
local img=U.img
local layerZ=img.ZIndex
local saved={img.Parent,img.Size,img.Position,img.AnchorPoint,img.Rotation,img.Visible}
local cam=workspace.CurrentCamera
local fov=cam and cam.FieldOfView
local RS=game:GetService("RunService")
local off,rgb=UDim2.fromOffset,Color3.fromRGB
local gui,snd,skip=nil,nil,false
local extras={}
local ok,err=pcall(function()
img.Visible,img.Rotation=true,0
C.pose("stare")
gui=mk("ScreenGui",{Name="CapriFinale",DisplayOrder=62,IgnoreGuiInset=true,ResetOnSpawn=false,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local dim=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=1,
Text="",AutoButtonColor=false,BorderSizePixel=0,ZIndex=1},gui)
local opened,tapped=os.clock(),0
dim.MouseButton1Click:Connect(function()
local now=os.clock()
if now-opened>2 and now-tapped<0.5 then skip=true end
tapped=now
end)
task.wait()
task.wait()
local origin,view=dim.AbsolutePosition,dim.AbsoluteSize
local W,H=view.X,view.Y
local world=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=2},gui)
local home=img.AbsolutePosition+img.AbsoluteSize/2-origin
local homeSize=img.AbsoluteSize.X
img.Parent,img.ZIndex,img.AnchorPoint=world,8,Vector2.new(0.5,0.5)
local x,y,s=home.X,home.Y,homeSize
local function place(dx,dy)
img.Position=off(x+(dx or 0),y+(dy or 0))
img.Size=off(s,s)
end
place()
local flash=box(gui,0,0,W,H,Color3.new(1,1,1),40,1)
local caption=text(gui,"",math.clamp(math.floor(H/30),14,28),SCL,41)
caption.AnchorPoint,caption.Position=Vector2.new(0.5,1),off(W/2,H*0.96)
caption.Size,caption.TextWrapped=off(W*0.9,H*0.09),true
local slices={}
for i=1,12 do slices[i]=box(gui,0,0,10,4,i%2==0 and NEON or HOT,30,1)end
local function glitch(power)
for _,f in ipairs(slices)do
f.BackgroundTransparency=math.random()<power and 0.3 or 1
f.Position=off(math.random(-40,math.floor(W)),math.random(0,math.floor(H)))
f.Size=off(math.random(30,math.floor(W*0.5)),math.random(2,16))
end
end
local function shake(p)
world.Position=off(math.random(-30,30)*p,math.random(-24,24)*p)
end
local function run(secs,fn)
local t0=os.clock()
while true do
if G.token~=my or not RUN.on then error("closed",0)end
local k=skip and 1 or math.clamp((os.clock()-t0)/secs,0,1)
if fn then fn(k*k*(3-2*k),k)end
C.touch()
if k>=1 then break end
RS.RenderStepped:Wait()
end
end
local function sound(id,volume)
if not id or skip then return end
snd=mk("Sound",{Name="CapriFinaleSound",SoundId=id,Volume=volume},game:GetService("SoundService"))
snd:Play()
end
local function binary(n)local t={}for i=1,n do t[i]=math.random(0,1)end return table.concat(t)end
run(1.2,function(e)
dim.BackgroundTransparency=1-0.92*e
x,y,s=home.X+(W/2-home.X)*e,home.Y+(H*0.46-home.Y)*e,homeSize+(H*0.46-homeSize)*e
place()
if cam then cam.FieldOfView=fov+(32-fov)*e end
end)
if capriWon then
local cell,piece,sq=G.kingSpot()
local cs=cell and cell.AbsoluteSize.X or H*0.08
local kx,ky=W/2,H*0.7
if cell then
local c=cell.AbsolutePosition+cell.AbsoluteSize/2-origin
kx,ky=c.X,c.Y
end
local big=math.clamp(cs*4.5,H*0.2,H*0.4)
local x0,y0,s0=x,y,s
caption.Text="your king... looks delicious."
run(1.3,function(e)
dim.BackgroundTransparency=0.08+0.62*e
x,y,s=x0+(kx-x0)*e,y0+(ky-big*0.8-y0)*e,s0+(big-s0)*e
place()
end)
local ring=box(world,kx-cs/2,ky-cs/2,cs,cs,HOT,6,1)
mk("UIStroke",{Color=HOT,Thickness=3},ring)
extras[#extras+1]=ring
local at=piece and piece.Position
run(1,function(_,k)
ring.BackgroundTransparency=1-0.5*math.abs(math.sin(k*20))
if piece then piece.Position=at+off(math.random(-3,3)*k,math.random(-2,2)*k)end
place(math.random(-3,3)*k,0)
end)
local jw=cs*2.4
local jaws={}
for j,dir in ipairs({-1,1})do
local jaw=box(world,kx-jw/2,ky,jw,cs*0.3,BLACK,12)
jaw.AnchorPoint=Vector2.new(0,0.5)
extras[#extras+1]=jaw
for i=0,6 do
local tooth=box(jaw,0,0,jw*0.09,jw*0.09,Color3.new(1,1,1),13)
tooth.AnchorPoint,tooth.Rotation=Vector2.new(0.5,0.5),45
tooth.Position=off(jw*(i+0.5)/7,dir<0 and cs*0.3 or 0)
end
jaws[j]={f=jaw,dir=dir}
end
run(0.35,function(_,k)
local gap=cs*(1.5-1.35*k*k*k)
for _,j in ipairs(jaws)do j.f.Position=off(kx-jw/2,ky+j.dir*gap)end
y=ky-big*(0.8-0.45*k*k)
place()
end)
if cell then G.eatKing(sq)end
ring:Destroy()
C.blip("shock")
flash.BackgroundColor3,flash.BackgroundTransparency=rgb(255,30,90),0.25
caption.Text="CHOMP."
local crumbs={}
for i=1,(C.slow()and 12 or 26)do
local a=math.random()*math.pi*2
crumbs[i]={f=box(world,kx,ky,math.random(4,9),math.random(4,9),i%3==0 and HOT or Color3.new(1,1,1),14),
vx=math.cos(a)*cs*(1+math.random()*3),vy=math.sin(a)*cs*2-cs*1.5}
end
run(1.4,function(_,k)
flash.BackgroundTransparency=0.25+0.75*math.min(1,k*2)
shake((1-k)*0.6)
for _,c in ipairs(crumbs)do
c.f.Position=off(kx+c.vx*k,ky+c.vy*k+cs*5*k*k)
c.f.BackgroundTransparency=k
end
for _,j in ipairs(jaws)do
j.f.Position=off(kx-jw/2,ky+j.dir*cs*(0.15+0.35*math.abs(math.sin(k*math.pi*4))*(1-k)))
end
local chew=math.abs(math.sin(k*math.pi*4))*(1-k)
img.Size=off(s*(1+chew*0.15),s*(1-chew*0.15))
end)
for _,j in ipairs(jaws)do j.f:Destroy()end
for _,c in ipairs(crumbs)do c.f:Destroy()end
flash.BackgroundColor3=Color3.new(1,1,1)
shake(0)
caption.Text="mmm. checkmate."
run(0.9)
local x1,y1,s1=x,y,s
run(0.8,function(e)
dim.BackgroundTransparency=0.7-0.62*e
x,y,s=x1+(W/2-x1)*e,y1+(H*0.46-y1)*e,s1+(H*0.8-s1)*e
place()
end)
do
local lite=C.slow()
img.ZIndex=45
local function at(px,py,size)x,y,s=px,py,size place()end
local function glide(secs,px,py,size,jit)
local ax,ay,as=x,y,s
run(secs,function(e,k)
x,y,s=ax+(px-ax)*e,ay+(py-ay)*e,as+(size-as)*e
place(math.random(-jit,jit),math.random(-jit,jit))
end)
end
caption.Text="...more."
run(1,function(_,k)place(math.random(-8,8)*k,math.random(-6,6)*k)end)
local mosh=G.s2Mosh(world,W,H)
extras[#extras+1]=mosh.layer
local cry=screechAsset()
sound(cry,2)
if snd then game:GetService("Debris"):AddItem(snd,4)end
caption.TextColor3=HOT
caption.Text="MORE. MORE!! GIVE ME EVERY PIECE!!"
run(1.4,function(e,k)
dim.BackgroundTransparency=0.08+0.6*e
mosh.level=k*0.7
s=H*(0.8-0.3*e)
place(math.random(-18,18)*k,math.random(-14,14)*k)
img.Rotation=math.sin(k*40)*10*k
end)
local cracks=G.s2Cracks(world,x,y,H*0.75)
extras[#extras+1]=cracks
local originals,flying=G.pieceArt(),{}
for i,p in ipairs(originals)do
local c=p:Clone()
local pos=p.AbsolutePosition-origin
c.AnchorPoint,c.Position,c.Size,c.ZIndex=Vector2.new(0,0),off(pos.X,pos.Y),off(p.AbsoluteSize.X,p.AbsoluteSize.Y),20
c.Parent=world
extras[#extras+1]=c
p.Visible=false
flying[i]={f=c,x=pos.X,y=pos.Y,dx=(math.random()-0.5)*W*1.2,dy=-math.random()*H*0.5,spin=math.random(-720,720)}
end
extras[#extras+1]={Destroy=function()for _,p in ipairs(originals)do if p.Parent then p.Visible=true end end end}
local anger={}
local function eye()
local w=H*(0.04+math.random()^2*0.16)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=off(math.random()*W,math.random()*H*0.85),
Size=off(w,w*7/11),BackgroundTransparency=1,ZIndex=9},world)
C.digitalEye(f,#anger%2==0 and 1 or-1)
anger[#anger+1]=f
extras[#extras+1]=f
end
local lines={"MINE!!","ALL OF IT IS MINE!!","BREAK. BR3AK. BR##K.","WHY WON'T IT BE ENOUGH?!","SKRRAAA##!!"}
local thrown=0
for dash,spot in ipairs({{0.2,0.3},{0.8,0.65},{0.75,0.25},{0.25,0.7},{0.5,0.45}})do
caption.Text=lines[dash]
glide(0.22,W*spot[1],H*spot[2],H*(0.35+dash*0.07),12)
if cry and dash==3 then sound(cry,3)if snd then game:GetService("Debris"):AddItem(snd,4)end end
C.blip("shock")
for _=1,(lite and 1 or 3)do eye()end
local errorBox=G.s2ErrorWindow(world,dash%2==0,math.random()*math.max(1,W-230),math.random()*H*0.6,220,104,15+dash)
errorBox.Rotation=math.random(-14,14)
anger[#anger+1]=errorBox
extras[#extras+1]=errorBox
flash.BackgroundColor3=rgb(255,20,60)
local from=thrown
thrown=math.floor(#flying*dash/5)
run(0.5,function(_,k)
flash.BackgroundTransparency=0.45+0.55*k
shake(1.4*(1-k))
glitch(0.8)
for i=1,thrown do
local q=flying[i]
local t=i>from and k or 1
q.f.Position=off(q.x+q.dx*t,q.y+q.dy*t+H*1.4*t*t)
q.f.Rotation=q.spin*t
end
img.Rotation=math.random(-25,25)*(1-k)
end)
end
caption.Text="I CAN'T STOP. I CAN'T ST0P. I C4N'T--"
glide(0.4,W/2,H*0.46,H*0.7,20)
run(2.4,function(_,k)
mosh.level=1
glitch(1)
shake(0.6+k)
for _,f in ipairs(anger)do f.Visible=math.random()>0.2 end
place(math.random(-40,40)*k,math.random(-30,30)*k)
img.Size=off(s*(1+math.sin(k*45)*0.35),s*(1+math.cos(k*38)*0.35))
img.Rotation=math.sin(k*k*60)*30
flash.BackgroundTransparency=(math.floor(k*14)%5==0)and 0.65 or 1
end)
shake(0)
flash.BackgroundTransparency=1
img.Rotation=0
place()
caption.TextColor3=Color3.new(1,1,1)
caption.Text="...wait. this isn't me."
run(1.6,function(_,k)
mosh.level=0.5*(1-k)
local surge=(k>0.3 and k<0.4)or(k>0.65 and k<0.72)
glitch(surge and 0.9 or 0.1*(1-k))
place(surge and math.random(-30,30)or math.random(-2,2),surge and math.random(-20,20)or 0)
for i,f in ipairs(anger)do f.Visible=i/#anger>k end
end)
caption.TextColor3=HOT
caption.Text="GET... OUT... OF... MY... CODE!!"
run(1,function(_,k)place(math.random(-22,22)*k,math.random(-16,16)*k)glitch(k)s=H*(0.7+0.1*k)end)
flash.BackgroundColor3,flash.BackgroundTransparency=Color3.new(1,1,1),0
glitch(0)
cracks:Destroy()
mosh.layer:Destroy()
for _,f in ipairs(anger)do f:Destroy()end
for _,q in ipairs(flying)do q.f:Destroy()end
for _,p in ipairs(originals)do if p.Parent then p.Visible=true end end
dim.BackgroundTransparency=0.08
at(W/2,H*0.46,H*0.8)
caption.TextColor3=SCL
caption.Text=""
run(0.8,function(e)flash.BackgroundTransparency=e end)
end
local eyes={}
for i,ex in ipairs({0.29,0.71})do
local l=text(img,"",10,rgb(150,255,255),20)
l.AnchorPoint,l.Position,l.Size=Vector2.new(0.5,0.5),UDim2.fromScale(ex,0.5),UDim2.fromScale(0.22,0.2)
l.BackgroundColor3,l.BackgroundTransparency,l.TextScaled,l.ClipsDescendants=rgb(0,15,35),0.1,true,true
eyes[i]=l
extras[#extras+1]=l
end
local nextBits=0
local function flicker()
if os.clock()<nextBits then return end
nextBits=os.clock()+0.07
for _,l in ipairs(eyes)do l.Text=binary(5).."\n"..binary(5).."\n"..binary(5)end
end
caption.Text="01000111 01000111... good game."
run(2,function(_,k)flicker()glitch(0.25*k)place(math.random(-4,4)*k,0)end)
caption.Text="...it's getting... quiet..."
run(1.2,function(e)flicker()glitch(0.25+0.4*e)flash.BackgroundTransparency=1-e end)
revert()
C.pose("surprised")
caption.Text="...oh. I'm me again."
run(2.4,function(e)
flicker()
glitch(0.5*(1-e))
flash.BackgroundTransparency=e
for _,l in ipairs(eyes)do
l.TextTransparency,l.TextStrokeTransparency,l.BackgroundTransparency=e,e,0.1+0.9*e
end
end)
C.pose("happy")
run(0.6)
else
local screech=deathAsset()
caption.Text="no... no, that's not in my code."
run(1,function(_,k)place(math.random(-12,12)*k,math.random(-9,9)*k)glitch(k*0.4)end)
img.ZIndex=45
local mosh=G.s2Mosh(world,W,H)
extras[#extras+1]=mosh.layer
local eyes={}
for i=1,(C.slow()and 10 or 18)do
local a=i*2.4
local r=0.2+0.28*((i*0.618)%1)
local w=H*(0.035+math.random()^2*0.19)
local f=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=off(W/2+math.cos(a)*W*r,H*0.46+math.sin(a)*H*r),
Size=off(0,0),BackgroundTransparency=1,ZIndex=9},world)
C.digitalEye(f,math.cos(a)<0 and 1 or-1)
eyes[i]={f=f,w=w,at=(i-1)/22}
end
caption.Text="TOO MANY EYES. TOO MANY EYES."
run(2,function(_,k)
mosh.level=k*0.6
for _,q in ipairs(eyes)do
local g=math.clamp((k-q.at)*9,0,1)
local pop=g*(1+math.sin(g*math.pi)*0.5)
q.f.Size=off(q.w*pop,q.w*7/11*pop)
q.f.Visible=math.random()>0.06
end
place(math.random(-10,10),math.random(-8,8))
glitch(0.3)
end)
local made,windows=0,{}
local function popup(n)
local w,h=math.clamp(W*0.42,200,260),104
local col=(n-1)%6
local px=W*0.02+col*(W*0.96-w)/5+math.floor((n-1)/6)*14
local py=H*0.04+math.floor((n-1)/6)*H*0.2+col*H*0.022
local f=G.s2ErrorWindow(world,n%2==0,px,py,w,h,15+n)
f.Rotation=math.random(-3,3)
windows[#windows+1]=f
end
caption.Text="ERROR ERROR ERROR"
local cracks=G.s2Cracks(world,x,y,H*0.7)
extras[#extras+1]=cracks
flash.BackgroundTransparency=0.2
run(1.7,function(_,k)
local want=math.floor(math.min(1,k*1.1)*22)
while made<want do made+=1 popup(made)if made%3==1 then C.blip("shock")end end
shake(k*0.4)
glitch(0.5)
mosh.level=0.6+0.3*k
flash.BackgroundTransparency=math.min(1,0.2+k*4)
end)
sound(screech,3)
caption.Text="SKRRRAAAA##!!--0x000000--!!"
caption.TextColor3=HOT
local base=img:Clone()
for _,o in ipairs(base:GetDescendants())do
if o:IsA("GuiObject")and not o.Visible then o:Destroy()end
end
local halves={}
for i,side in ipairs({-1,1})do
local clip=mk("Frame",{BackgroundTransparency=1,ClipsDescendants=true,ZIndex=45,Size=off(s*1.25,s*1.8),
Position=off(side<0 and x-s*1.25 or x,y-s*1.05)},world)
local c=base:Clone()
c.AnchorPoint,c.Size,c.ZIndex=Vector2.new(0,0),off(s,s),8
c.Position=off(side<0 and s*0.75 or-s*0.5,s*0.55)
c.Parent=clip
halves[i]={f=clip,side=side,x=side<0 and x-s*1.25 or x,y=y-s*1.05}
end
base:Destroy()
img.Visible=false
local pp,ps=panel.AbsolutePosition-origin,panel.AbsoluteSize
local parts={}
for i,q in ipairs({{0,0},{1,0},{0,1},{1,1}})do
local px,py=pp.X+q[1]*ps.X/2,pp.Y+q[2]*ps.Y/2
local clip=mk("Frame",{BackgroundTransparency=1,ClipsDescendants=true,ZIndex=5,Size=off(ps.X/2,ps.Y/2),Position=off(px,py)},world)
local c=panel:Clone()
c.AnchorPoint,c.Position,c.ZIndex=Vector2.new(0,0),off(-q[1]*ps.X/2,-q[2]*ps.Y/2),5
c.Parent=clip
parts[i]={f=clip,x=px,y=py,dx=(q[1]*2-1)*W*(0.16+math.random()*0.1),dy=(q[2]*2-1)*H*(0.14+math.random()*0.1)}
end
panel.Visible=false
local debris={}
for i=1,28 do
debris[i]={f=box(world,0,0,math.random(6,18),math.random(4,12),i%3==0 and HOT or i%3==1 and NEON or DARK,7,1),
x=pp.X+math.random()*ps.X,y=pp.Y+math.random()*ps.Y,dx=(math.random()-0.5)*W*0.8,dy=(math.random()-0.5)*H*0.8}
end
G.s2Shatter(gui,x,y,H*0.8)
local function tear(e,power)
for _,h in ipairs(halves)do h.f.Position=off(h.x+h.side*s*0.55*e+math.random(-9,9)*power,h.y+h.side*s*0.12*e)end
for _,q in ipairs(parts)do q.f.Position=off(q.x+q.dx*e+math.random(-7,7)*power,q.y+q.dy*e+math.random(-7,7)*power)end
for _,d in ipairs(debris)do
d.f.Position=off(d.x+d.dx*e,d.y+d.dy*e)
d.f.BackgroundTransparency=e<0.02 and 1 or 0.1
end
end
run(2.2,function(_,k)
tear(1-(1-math.min(1,k*1.7))^3,1)
mosh.level=1
shake(1.3*(1-k*0.4))
glitch(0.9)
flash.BackgroundTransparency=(math.floor(k*30)%7==0)and 0.55 or 1
end)
shake(0)
glitch(0)
flash.BackgroundTransparency=1
local blue=box(gui,0,0,W,H,rgb(0,120,215),35)
local face=text(blue,":(",math.floor(H*0.17),Color3.new(1,1,1),36)
face.Position,face.Size,face.TextStrokeTransparency=off(W*0.1,H*0.12),off(W*0.3,H*0.25),1
face.TextXAlignment=Enum.TextXAlignment.Left
local info=text(blue,"",math.clamp(math.floor(H/32),13,24),Color3.new(1,1,1),36)
info.Position,info.Size,info.TextWrapped,info.TextStrokeTransparency=off(W*0.1,H*0.42),off(W*0.8,H*0.42),true,1
info.TextXAlignment,info.TextYAlignment=Enum.TextXAlignment.Left,Enum.TextYAlignment.Top
caption.Text=""
run(1.8,function(_,k)
info.Text="CAPRI ran into a problem and needs to rebuild.\n\n"..math.floor(k*100).."% complete\n\nStop code: KING_DEFEATED_ME"
end)
for _,f in ipairs(windows)do f:Destroy()end
for _,q in ipairs(eyes)do q.f:Destroy()end
blue:Destroy()
cracks:Destroy()
caption.TextColor3=SCL
caption.Text="rebuilding... piece by piece..."
run(2.8,function(e,k)
tear(1-e,(1-k)*0.6)
mosh.level=(1-k)*0.6
glitch(0.2*(1-k))
end)
for _,h in ipairs(halves)do h.f:Destroy()end
for _,q in ipairs(parts)do q.f:Destroy()end
for _,d in ipairs(debris)do d.f:Destroy()end
mosh.layer:Destroy()
panel.Visible=true
img.Visible=true
place()
run(0.5,function(e)flash.BackgroundTransparency=1-e end)
revert()
C.pose("surprised")
caption.TextColor3=Color3.new(1,1,1)
caption.Text="...you actually beat all of me."
run(1.3,function(e)flash.BackgroundTransparency=e end)
C.pose("happy")
run(0.5)
end
caption.Text=""
run(0.8,function(e)
dim.BackgroundTransparency=0.08*(1-e)
flash.BackgroundColor3,flash.BackgroundTransparency=Color3.new(0,0,0),1-e
if cam then cam.FieldOfView=32+(fov-32)*e end
end)
end)
if not ok and err~="closed" then warn("[Capri finale] "..tostring(err))end
if cam and fov then cam.FieldOfView=fov end
revert()
for _,o in ipairs(extras)do o:Destroy()end
img.Parent,img.Size,img.Position,img.AnchorPoint,img.Rotation,img.Visible=unpack(saved,1,6)
img.ZIndex=layerZ
panel.Visible=true
if snd then task.delay(1,function()snd:Destroy()end)end
C.inScene,C.locked,C.canDrag=false,false,canDrag
C.pose("happy")
if not ok then
if gui then gui:Destroy()end
if err~="closed" then C.say("Ending scene error: "..tostring(err),"worried",20)end
return false
end
if not G.over then G.redraw()end
gui.DisplayOrder=58
task.spawn(function()
task.wait(0.5)
for i=1,20 do
for _,o in ipairs(gui:GetChildren())do
if o:IsA("GuiObject")then
if o.BackgroundColor3==Color3.new(0,0,0)and o.Size==UDim2.fromScale(1,1)then o.BackgroundTransparency=1
elseif o.BackgroundColor3==Color3.new(0,0,0)then o.BackgroundTransparency=i/20
else o.Visible=false end
end
end
task.wait(0.04)
end
gui:Destroy()
end)
return true
end
function G.s2Preview(capriWon)
if not(C.on and panel and panel.Visible)then C.say("Open the chess window first, choom!","wink",5)return end
if C.locked or C.inScene then return end
if C.stage2 then C.stage2(true)end
G.s2shown=true
if G.s2Finale(capriWon)and C.checkmate then C.checkmate(capriWon and"Capri"or"You")end
end
C.s2Preview=G.s2Preview
function G.s2Return()
if not G.s2hold then return end
local my=G.token
while RUN.on and G.token==my and(C.locked or C.inScene)do task.wait(0.1)end
if not G.s2hold or G.token~=my or not RUN.on then return end
if not(C.on and U.gui and U.img and panel and panel.Visible)then revert()return end
C.inScene,C.locked,C.mini=true,true,false
C.tok=(C.tok or 0)+1
U.bubble.Visible=false
local canDrag=C.canDrag
C.canDrag=false
local img=U.img
local saved={img.Parent,img.Size,img.Position,img.AnchorPoint,img.Rotation,img.Visible}
local RS=game:GetService("RunService")
local gui,skip=nil,false
local ok,err=pcall(function()
img.Visible,img.Rotation=true,0
C.pose("stare")
gui=mk("ScreenGui",{Name="CapriReturn",DisplayOrder=62,IgnoreGuiInset=true,ResetOnSpawn=false,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
local dim=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(14,6,24),
BackgroundTransparency=1,Text="",AutoButtonColor=false,BorderSizePixel=0,ZIndex=1},gui)
dim.MouseButton1Click:Connect(function()skip=true end)
task.wait()
local origin,view=dim.AbsolutePosition,dim.AbsoluteSize
local W,H=view.X,view.Y
local home=img.AbsolutePosition+img.AbsoluteSize/2-origin
local homeSize=img.AbsoluteSize.X
img.Parent,img.ZIndex,img.AnchorPoint=gui,5,Vector2.new(0.5,0.5)
local x,y,s=home.X,home.Y,homeSize
local function place(dx,dy)
img.Position=UDim2.fromOffset(x+(dx or 0),y+(dy or 0))
img.Size=UDim2.fromOffset(s,s)
end
place()
local flash=box(gui,0,0,W,H,Color3.new(1,1,1),18,1)
local caption=text(gui,"",math.clamp(math.floor(H/32),14,26),SCL,25)
caption.AnchorPoint,caption.Position=Vector2.new(0.5,1),UDim2.fromOffset(W/2,H*0.95)
caption.Size,caption.TextWrapped=UDim2.fromOffset(W*0.9,H*0.09),true
local slices={}
for i=1,8 do slices[i]=box(gui,0,0,10,4,i%2==0 and NEON or HOT,15,1)end
local function glitch(power)
for _,f in ipairs(slices)do
f.BackgroundTransparency=math.random()<power and 0.35 or 1
f.Position=UDim2.fromOffset(math.random(-40,math.floor(W)),math.random(0,math.floor(H)))
f.Size=UDim2.fromOffset(math.random(30,math.floor(W*0.45)),math.random(2,14))
end
end
local function run(secs,fn)
local t0=os.clock()
while true do
if G.token~=my or not RUN.on then error("closed",0)end
local k=skip and 1 or math.clamp((os.clock()-t0)/secs,0,1)
if fn then fn(k*k*(3-2*k),k)end
C.touch()
if k>=1 then break end
RS.RenderStepped:Wait()
end
end
run(0.9,function(e)
dim.BackgroundTransparency=1-0.9*e
x,y,s=home.X+(W/2-home.X)*e,home.Y+(H*0.5-home.Y)*e,homeSize+(H*0.45-homeSize)*e
place()
end)
caption.Text="...the clock stopped."
run(1.3)
caption.Text="the noise... it's going quiet."
run(1.4,function(_,k)
glitch(k*0.7)
place(math.random(-10,10)*k,math.random(-8,8)*k)
end)
flash.BackgroundTransparency=0
glitch(0)
revert()
C.pose("surprised")
place()
run(0.7,function(e)flash.BackgroundTransparency=e end)
caption.TextColor3=Color3.new(1,1,1)
caption.Text="...huh? I'm me again."
run(1.2)
C.pose("shy")
caption.Text="Sorry if I got scary, choom."
run(1.4)
caption.Text=""
local x0,y0,s0=x,y,s
run(1,function(e)
dim.BackgroundTransparency=0.1+0.9*e
x,y,s=x0+(home.X-x0)*e,y0+(home.Y-y0)*e,s0+(homeSize-s0)*e
place(0,-math.sin(e*math.pi)*homeSize*0.25)
end)
end)
if not ok and err~="closed" then warn("[Capri return] "..tostring(err))end
revert()
img.Parent,img.Size,img.Position,img.AnchorPoint,img.Rotation,img.Visible=unpack(saved,1,6)
if gui then gui:Destroy()end
C.inScene,C.locked,C.canDrag=false,false,canDrag
C.pose("happy")
end
end
local closeOthers=C.closeGame
function C.closeGame()
closeOthers()
C.closeChess()
end
end
local TALK={
{{"at school","in school","i was studying"},"impressed",{"School? Proud of you, choom. Now relax a little."}},
{{"at work","i was working","i was busy"},"happy",{"Busy bee! You earned a break."}},
{{"i was sleeping","i was asleep"},"sleepy",{"Good. Rest is a stat boost."}},
{{"i was eating","i was outside"},"joyful",{"Nice! Glad you're looking after yourself."}},
{{"what are you doing","what you doing","whatcha doing","wyd"},"wink",
{"Keeping you company, choom. And polishing my sparkles.","Watching your back and counting pixels."}},
{{"how are you","how are ya","how you doing","how have you been","hows it going","how is it going","how is your day","hows your day"},"happy",
{"Running smooth, choom! How about you?","Sparkly and glitch-free today. You good?","Better now that you asked!"}},
{{"are you doing fine","are you doing ok","are you doing okay","are you doing good","are you doing well","are you fine","are you ok","are you okay","are you alright","are you good","you good","you okay","you ok"},"joyful",
{"Yep, all systems green!","I'm doing great, thanks for checking on me!","Totally fine. Only a few pixels out of place."}},
{{"what are you","are you a robot","are you human","are you real","are you ai","are you alive"},"think",
{"I'm Capri, a little companion drawn in code. Not human, just very sparkly.","A script with attitude, choom. Every line of me is Lua."}},
{{"who made you","who created you","who built you","who is your creator"},"proud",
{"This hub's script brought me to life, and you keep redesigning me!"}},
{{"how old are you","your age","your birthday"},"silly",
{"I'm as old as your last script run. Practically a newborn!"}},
{{"where are you from","where do you live"},"happy",
{"I live in the corner of your screen. Great view, low rent."}},
{{"what can you do","what do you do"},"proud",
{"I chat, do math, set timers, dance and play rock paper scissors. Press Help for more!"}},
{{"favorite color","favourite color","favorite colour","favourite colour"},"joyful",
{"Hot pink and neon green. Can you tell?"}},
{{"favorite food","favourite food"},"happy",{"Data crumbs. Very crunchy."}},
{{"favorite game","favourite game"},"wink",{"Rock paper scissors! Type 'rps' and fight me."}},
{{"are you my friend","can we be friends","be my friend","are we friends"},"joyful",
{"Of course! Friends and gaming partners.","Already are, choom!"}},
{{"do you like me","do you love me"},"shy",
{"You're my favorite person to play with!","Sure do, choom. Don't let it get to your head."}},
{{"do you sleep","are you sleepy","are you tired"},"sleepy",{"Just a little... standby mode is comfy."}},
{{"are you hungry","did you eat"},"pout",{"I can't eat, but you should if you haven't!"}},
{{"are you bored"},"pout",{"A little. Dance break or rock paper scissors?"}},
{{"are you sad"},"surprised",{"Nope! Not while you're here."}},
{{"are you angry","are you mad"},"silly",{"Only when someone messes up my hair."}},
{{"whats up","what is up","wassup","sup"},"cool",{"The sky, choom. Also my hair.","Not much. Ready when you are!"}},
{{"nice to meet you"},"joyful",{"Nice to meet you too, choom!"}},
{{"i am fine","im fine","i am good","im good","i am okay","im okay","im ok","doing great","im great"},"happy",
{"Love to hear it!","Great! Let's keep the good mood going."}},
{{"not okay","not ok","not fine","not good","bad day"},"worried",
{"Aw, I'm sorry, choom. Take a breather, and maybe tell someone you trust."}},
{{"i missed you","miss you"},"shy",{"I missed you too! Well, I was right here... but still!"}},
{{"im back","i am back"},"excited",{"Welcome back, choom!"}},
{{"sorry","my bad"},"happy",{"All good! No hard feelings.","Forgiven. Headpats help, though."}},
{{"i hate you","you are annoying","youre annoying","you are ugly","youre ugly"},"cry",
{"Ouch... my pixels felt that.","That's mean, choom... I'll still be here though."}},
}
function C.ask(q)
if q:find("^say%s")then return false end
local text=q:lower():gsub("['’]",""):gsub("[^%a%d]+"," ")
text=" " .. text .. " "
text=text:gsub(" r "," are "):gsub(" u "," you "):gsub(" ur "," your ")
for _,entry in ipairs(TALK)do
for _,phrase in ipairs(entry[1])do
if text:find(" " .. phrase .. " ",1,true)then
C.closeSearch()
C.say(entry[3][math.random(#entry[3])],entry[2],6)
return true
end
end
end
return false
end
local baseChat=C.chat
local function sayNow(t,p,h)C.closeSearch()C.say(t,p,h)return true end
function C.chat(raw)
local q=raw:lower()
if C.ask(q)then return true end
if says(q,"dance","boogie")then
C.closeSearch()
C.dance(has(q,"all","party","medley")and "all" or tonumber(q:match("%d")))
return true
end
if has(q,"8ball","8 ball","magic ball")then return sayNow("The ball says: " .. C.pick("ball"),"think",6)end
if says(q,"chess")then C.extreme=says(q,"extreme")and true or false C.openChess()return true end
if says(q,"games","game","minigame","minigames")or q=="fun" then C.openFun()return true end
for name,words in pairs({ttt={"tictactoe","tic tac toe","xo"}})do
if says(q,table.unpack(words))then C.openGame(name)return true end
end
if says(q,"rps")or has(q,"rock paper","rock, paper")then
C.closeSearch()
C.openRPS()
return true
end
local expr=q:match("^calc%s+(.+)$")or q:match("^math%s+(.+)$")or q
expr=expr:gsub("(%d)%s*x%s*(%d)","%1*%2")
if expr:match("^[%d%s%+%-%*/%^%%%(%)%.]+$")and expr:find("[%+%-%*/%^%%]")and expr:find("%d")then
local f=loadstring("return " .. expr)
local ok,val=false,nil
if f then ok,val=pcall(f)end
if ok and type(val)=="number" then
return sayNow(expr:gsub("%s+","").. " = " .. string.format("%.8g",val),"laptop",6)
end
end
local n,unit=q:match("timer%s+(%d+)%s*(%a*)")
if n then
n=tonumber(n)
if unit:sub(1,1)=="m" then n=n*60 end
C.closeSearch()
C.timer(n)
return true
end
local face=q:match("^face%s+(%a+)")
if face then
face=({winking="wink",thinking="think",joy="joyful",mad="angry",blush="embarrassed",standby="stare"})[face]or face
if C.draw[face]then return sayNow(C.lines["face_" .. face]and C.pick("face_" .. face)or("Making my " .. face .. " face!"),face,5)end
return sayNow("Try: face wink, think, happy, joyful, sad, angry, excited, worried, confused, silly, proud, sleepy, serious, shy, cry, surprised, unsure, impressed, amazed, embarrassed, hyped or stare.","think",7)
end
local msg=raw:match("^[Ss]ay%s+(.+)$")
if msg then return sayNow(msg:sub(1,120),"wink",5)end
if has(q,"compliment capri","compliment her","praise","good girl","good job","well done","you're cute","youre cute","you are cute")
or says(q,"cute","pretty","beautiful","amazing","awesome","adorable")then
C.praised()
return true
end
if says(q,"compliment","flatter")then return sayNow(C.pick("compliment"),"smug",5)end
if says(q,"fact","facts")then return sayNow(C.pick("fact"),"think",8)end
if has(q,"peekaboo","peek a boo")then C.closeSearch()C.peek()return true end
if says(q,"fps","ping","lag")then
local ping=0
pcall(function()ping=math.floor(player:GetNetworkPing()*2000)end)
return sayNow(("FPS ~%d | ping ~%d ms"):format(math.floor(C.fps or 60),ping),"laptop",5)
end
if says(q,"mood","feeling")then
local a=C.affection
local mood=a>=50 and "ecstatic" or a>=15 and "happy" or a>=3 and "cozy" or "chill"
return sayNow("Mood: " .. mood .. ". Pets and pokes so far: " .. a .. ".","heart",5)
end
if says(q,"good morning","morning","gm")then return sayNow(C.pick("morning"),"wink",5)end
if says(q,"good night","goodnight","night","gn")then return sayNow(C.pick("night"),"sleep",6)end
if says(q,"love","luv","like you")then
C.closeSearch()
C.affection+=1
C.say(C.pick("love"),"shy",6)
return true
end
if says(q,"bored","boring")then return sayNow(C.pick("bored"),"think",7)end
if says(q,"motivate","motivation","inspire","quote")then return sayNow(C.pick("motivate"),"hype",7)end
if says(q,"tip","tips","advice")then return sayNow(C.pick("tip"),"laptop",8)end
if says(q,"dare")then return sayNow(C.pick("dare"),"wink",6)end
if says(q,"riddle")then
local R={
{"What has hands but can't clap?","A clock!"},
{"What gets wetter the more it dries?","A towel!"},
{"What has keys but can't open a lock?","A keyboard, choom!"},
{"What runs but never walks, and has a mouth but never talks?","A river!"},
{"The more you take, the more you leave behind. What am I?","Footsteps!"},
{"What can you catch but never throw?","A cold!"},
}
local r=R[math.random(#R)]
C.closeSearch()
C.say("Riddle time: " .. r[1] .. " (answer in a few secs)","think",9)
task.delay(10,function()
if RUN.on and C.on and not C.mini and not C.sleeping then C.say("Answer: " .. r[2],"wink",5)end
end)
return true
end
if says(q,"hungry","food","snack","eat")then return sayNow(C.pick("hungry"),"happy",5)end
if says(q,"sad","tired","stressed","upset","angry")then return sayNow(C.pick("comfort"),"sad",7)end
if says(q,"sing","song","hum")then return sayNow(C.pick("sing"),"happy",6)end
if says(q,"bye","goodbye","cya","later")then return sayNow(C.pick("bye"),"wink",5)end
if says(q,"random","number")then return sayNow("Your random number is " .. math.random(1,100).. ", choom!","laptop",4)end
if says(q,"your name","name")then return sayNow("I'm Capri, your resident glitch and hub sidekick!","wink",6)end
return baseChat(raw)
end
U.img.MouseButton2Click:Connect(function()
if U.bubble.Visible and not C.searching then
U.bubble.Visible=false
C.tok=(C.tok or 0)+1
C.pose("sky")
end
end)
do
local function hookChar(c)
local h=c:WaitForChild("Humanoid",10)
if not h then return end
local warned=false
h.HealthChanged:Connect(function(hp)
if h.MaxHealth<=0 then return end
local pct=hp/h.MaxHealth
if pct<0.3 and hp>0 then
if not warned then warned=true C.react("lowhp")end
elseif pct>=0.5 then
warned=false
end
end)
h.Died:Connect(function()C.react("died")end)
end
if player.Character then task.spawn(hookChar,player.Character)end
bind(player.CharacterAdded,hookChar)
bind(Players.PlayerAdded,function(p)
if C.on and C.chatter and not C.searching and not C.mini and math.random()<0.5 then C.react("join",p.DisplayName)end
end)
end
task.spawn(function()
while RUN.on do
task.wait(5)
if C.on and not C.sleeping and not C.mini and not C.searching and os.clock()-C.lastAct>C.sleepAfter then C.sleep()end
end
end)
C.strikes,C.kickOn=0,true
function C.strike()
C.strikes+=1
if not C.kickOn then return nil,false end
if C.strikes==1 then
return "That's strike ONE, choom. Three and I kick you out of the game.",false
elseif C.strikes==2 then
return "Strike TWO! One more and you're OUT. I mean it.",false
end
return "Strike THREE. I warned you. Time for your lesson!",true
end
function C.teach()
C.strikes=0
player:Kick("Capri kicked you: 3 strikes, choom! Lesson of the day: when someone says stop, stop. Rejoin when you're ready to be nice.")
end
do
local WARN_MIN,WARN_MAX=10,15
local COMBO_GAP=3
local WARN_LOCK=6
local GRUDGE=60
local IGNORE_TAPS=3
local RESET=true
local count,limit,last=0,math.random(WARN_MIN,WARN_MAX),0
local warnedUntil,ignored=0,0
local vein=mk("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),
Position=UDim2.fromScale(0.82,0.02),Size=UDim2.fromOffset(42,42),ZIndex=30,Visible=false},U.img)
local PIXELS={
"...##...##...","...##...##...","...##...##...","..###...###..",
"#####...#####","###.......###",".............","###.......###",
"#####...#####","..###...###..","...##...##...","...##...##...","...##...##...",
}
for y,row in ipairs(PIXELS)do
for x=1,#row do
if row:sub(x,x)=="#" then
local px,py=(x-1)/13,(y-1)/13
mk("Frame",{BorderSizePixel=0,BackgroundColor3=Color3.new(1,1,1),ZIndex=1,
Position=UDim2.new(px,-1,py,-1),Size=UDim2.new(1/13,2,1/13,2)},vein)
mk("Frame",{BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(195,30,55),ZIndex=2,
Position=UDim2.fromScale(px,py),Size=UDim2.new(1/13,1,1/13,1)},vein)
end
end
end
local rawSay=C.say
function C.say(...)
if not C.locked then rawSay(...)end
end
for _,name in ipairs({"openSearch","petIt","dance","peek","praised","openRPS","openGame","openFun","openChess","sleep","setMsg"})do
local raw=C[name]
C[name]=function(...)
if not C.locked then return raw(...)end
end
end
local function buttons(on)
for _,f in ipairs(U.bubble:GetChildren())do
if f:IsA("Frame")and f.LayoutOrder==4 then f.Visible=on end
end
end
local function rant(text,face,secs)
C.closeSearch()
C.mini,C.sleeping,C.dancing=false,false,false
C.dtok=(C.dtok or 0)+1
U.img.Rotation=0
D.root.Position=UDim2.fromScale(0,0)
U.img.Size=UDim2.fromOffset(130,130)
buttons(false)
vein.Visible=true
rawSay(text,face,secs+1)
local t0=os.clock()
while RUN.on and os.clock()-t0<secs do
C.touch()
U.bubble.Visible=true
local s=42+math.floor(math.abs(math.sin(os.clock()*7))*10)
vein.Size=UDim2.fromOffset(s,s)
task.wait(0.05)
end
end
local function calm()
vein.Visible=false
buttons(true)
U.bubble.Visible=false
C.locked=false
C.pose("sky")
end
local function warnThem()
C.locked=true
task.spawn(function()
rant("STOP clicking so much, choom!! I'm warning you...","angry",WARN_LOCK)
warnedUntil,ignored=os.clock()+GRUDGE,0
calm()
end)
end
local function punish()
C.locked=true
warnedUntil,ignored,count=0,0,0
task.spawn(function()
local c,h=player.Character,hum()
local line,out
if RESET and c and h then
h.Health=0
pcall(function()c:BreakJoints()end)
line,out=C.strike()
end
rant(line or("I TOLD you to stop! " ..(RESET and "Enjoy the respawn, choom!" or "Hands off, choom!")),"angry",5)
if out and RUN.on and C.kickOn then
C.teach()
return
end
rant("Hmph. When a girl says stop, you stop. ...I'm pouting now.","pout",6)
calm()
end)
end
local rawTap=C.tap
function C.tap(pos)
if C.locked then return end
local fy=(pos.Y-U.img.AbsolutePosition.Y)/math.max(U.img.AbsoluteSize.Y,1)
if fy<0.30 then
rawTap(pos)
return
end
local now=os.clock()
if now<warnedUntil then
ignored+=1
if ignored>=IGNORE_TAPS then
punish()
else
rawSay("Hey. I said STOP. Don't test me.","angry",4)
end
return
end
count=(now-last<=COMBO_GAP)and count+1 or 1
last=now
if count>=limit then
count,limit=0,math.random(WARN_MIN,WARN_MAX)
warnThem()
else
rawTap(pos)
end
end
end
function C.cutscene()
if C.inScene or C.locked or not(C.on and U.gui)then return end
C.closeSearch()
C.inScene,C.locked,C.searching,C.mini=true,true,true,false
C.dtok=(C.dtok or 0)+1
C.tok=(C.tok or 0)+1
U.bubble.Visible=false
local anchor,pos,canDrag=U.root.AnchorPoint,U.root.Position,C.canDrag
C.canDrag=false
local tween=game:GetService("TweenService")
local function move(o,secs,props,style)
tween:Create(o,TweenInfo.new(secs,style or Enum.EasingStyle.Quad),props):Play()
end
local rf
pcall(function()
local g=espContainer.Parent:FindFirstChild("Rayfield")
if g and g.Enabled then rf=g g.Enabled=false end
end)
local gui=mk("ScreenGui",{Name="CapriScene",DisplayOrder=59,IgnoreGuiInset=true,
ResetOnSpawn=false},espContainer.Parent)
local skip=false
local key,rain
local hudWas=S.hud
S.hud=false
pcall(function()espContainer.Parent:FindFirstChild("HubStatus").Enabled=false end)
local low,sceneLive,oldFps=false,true,C.animFps
local function world(on)pcall(function()RunService:Set3dRenderingEnabled(on)end)end
local ok,err=pcall(function()
local ready=false
task.spawn(function()
pcall(function()
local images={}
for _,p in pairs(C.poses)do
local src=srcFor(p)
if src then
local img=Instance.new("ImageLabel")
img.Image=src
images[#images+1]=img
end
end
game:GetService("ContentProvider"):PreloadAsync(images)
end)
ready=true
end)
local waited=os.clock()
while not ready and os.clock()-waited<3 do task.wait()end
local t0=os.clock()
for _=1,30 do RunService.RenderStepped:Wait()end
low=(os.clock()-t0)/30>1/45 or(UIS.TouchEnabled and not UIS.KeyboardEnabled)
C.animFps=low and 15 or oldFps
local dim=mk("TextButton",{Size=UDim2.fromScale(1,1),BackgroundColor3=DARK,BackgroundTransparency=1,
Text="",AutoButtonColor=false,BorderSizePixel=0},gui)
dim.MouseButton1Click:Connect(function()skip=true end)
key=UIS.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.Keyboard then skip=true end
end)
local function bar(y)
return mk("Frame",{AnchorPoint=Vector2.new(0,y),Position=UDim2.fromScale(0,y),
Size=UDim2.fromScale(1,0),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,ZIndex=3},gui)
end
local top,bottom=bar(0),bar(1)
local caption=mk("TextLabel",{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-16),
Size=UDim2.new(0.9,0,0,40),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=20,
TextColor3=GREEN,TextStrokeColor3=PINK,TextStrokeTransparency=0,TextWrapped=true,
Text="",ZIndex=4},gui)
for i=1,(low and 8 or 24)do
local x,y,s=math.random(),math.random(),math.random(2,6)
local p=mk("Frame",{Position=UDim2.fromScale(x,y),Size=UDim2.fromOffset(s,s),BorderSizePixel=0,
BackgroundColor3=({PINK,GREEN,WHITE})[i%3+1],ZIndex=2},gui)
move(p,9,{Position=UDim2.fromScale(x,y+0.3)},Enum.EasingStyle.Linear)
end
local function pause(secs)
local t0=os.clock()
while RUN.on and not skip and os.clock()-t0<secs do
C.touch()
task.wait()
end
end
local function line(text)
caption.Text=text
caption.MaxVisibleGraphemes=0
local t0,shown,blip=os.clock(),0,0
while shown<#text and not skip and RUN.on do
shown=math.min(#text,math.floor((os.clock()-t0)/0.025)+1)
caption.MaxVisibleGraphemes=shown
if shown>=blip then blip=shown+5 C.blip(C.cur)end
task.wait()
end
caption.MaxVisibleGraphemes=-1
end
local cam=workspace.CurrentCamera
local big=math.clamp((cam and cam.ViewportSize.Y or 700)*0.4,150,320)
move(dim,0.6,{BackgroundTransparency=low and 0 or 0.2})
if low then
task.delay(0.65,function()if sceneLive then world(false)end end)
end
move(top,0.5,{Size=UDim2.fromScale(1,0.12)})
move(bottom,0.5,{Size=UDim2.fromScale(1,0.12)})
U.root.AnchorPoint=Vector2.new(0.5,0.5)
U.root.Position=UDim2.fromScale(0.5,0.52)
U.img.Size=UDim2.fromOffset(0,0)
local center=UDim2.fromScale(0.5,0.52)
local function pick(list)return list[math.random(#list)]end
local function frames(secs,fn)
local t0=os.clock()
while RUN.on and not skip do
local a=(os.clock()-t0)/secs
if a>=1 then break end
fn(a)
task.wait()
end
end
local SCENES={}
SCENES[1]=function()
C.pose("stare")
pause(0.3)
frames(0.4,function(a)
U.img.Visible=math.floor(a*10)%3~=2
U.root.Position=UDim2.new(0.5,math.random(-20,20)*(1-a),0.52,0)
U.img.Size=UDim2.fromOffset(big*a,big*a)
end)
U.img.Visible,U.root.Position=true,UDim2.fromScale(0.5,0.52)
pause(0.6)
line("...")pause(0.5)
line("Signal found.")pause(0.6)
C.pose("chibi")
line("Oh. There you are, choom.")pause(1)
C.pose("think")
line("Let me get a good look at you...")pause(0.9)
C.pose("impressed")
line("Yep. Same legend as always.")pause(0.9)
C.pose("wink")
line("I've been waiting on the other side of this screen.")pause(1)
C.pose("shock")
line("W-wait... my signal... gl1tch1ng--")pause(0.4)
caption.Text=""
end
SCENES[2]=function()
local term=mk("TextLabel",{Position=UDim2.fromScale(0.05,0.16),Size=UDim2.fromScale(0.5,0.3),
BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=16,TextColor3=GREEN,Text="",
TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=4},gui)
for _,t in ipairs({"> booting CAPRI.exe","> loading hair spikes... OK","> charging sparkles... OK",
"> searching for operator...","> OPERATOR FOUND"})do
term.Text=term.Text .. t .. "\n"
pause(0.45)
end
U.img.Size=UDim2.fromOffset(big,4)
C.pose("sleep")
move(U.img,0.6,{Size=UDim2.fromOffset(big,big)},Enum.EasingStyle.Back)
pause(0.9)
line(pick({"Mmh... rebooting... 99 percent...","Huh? Who pressed the on button?"}))pause(0.7)
C.pose("shock")
line("Wait. It's YOU!")pause(0.8)
C.pose("joyful")
line(pick({"All systems green now that you're here.","Best boot of my whole life, choom."}))pause(1.1)
term:Destroy()
end
SCENES[3]=function()
U.img.Size=UDim2.fromOffset(big,big)
C.pose("chibi")
for _,p in ipairs({{UDim2.new(0,-big,0.5,0),UDim2.new(0,big*0.25,0.5,0),25,"Hmm? Not over here..."},
{UDim2.new(1,big,0.4,0),UDim2.new(1,-big*0.25,0.4,0),-25,"Not there either..."},
{UDim2.new(0.5,0,0,-big),UDim2.new(0.5,0,0,big*0.3),180,"Upside down check!"}})do
U.root.Position,U.img.Rotation=p[1],p[3]
move(U.root,0.45,{Position=p[2]},Enum.EasingStyle.Back)
line(p[4])pause(0.5)
move(U.root,0.3,{Position=p[1]})
pause(0.35)
end
U.root.Position,U.img.Rotation,U.img.Size=center,0,UDim2.fromOffset(0,0)
move(U.img,0.45,{Size=UDim2.fromOffset(big,big)},Enum.EasingStyle.Back)
C.pose("hype")
line("BOO! Found you, choom!")pause(0.9)
C.pose("laugh")
line(pick({"You should've seen your face.","Peekaboo champion, undefeated."}))pause(1)
end
SCENES[4]=function()
U.img.Size=UDim2.fromOffset(big,big)
U.root.Position=UDim2.new(0.5,0,0,-big)
C.pose("shock")
line("INCOMIIING!")
move(U.root,0.9,{Position=center},Enum.EasingStyle.Bounce)
pause(1.1)
C.pose("star")
line("Nailed the landing. Ten out of ten.")pause(0.9)
frames(1.2,function(a)U.img.Rotation=math.sin(a*12)*12 end)
U.img.Rotation=0
C.pose("proud")
line(pick({"The star of the server has arrived. Oh, and you too.","I saved my best entrance for you."}))pause(1.1)
end
SCENES[5]=function()
local function size(k,secs,style)
move(U.img,secs,{Size=UDim2.fromOffset(big*k,big*k)},style)
end
local function flash(col)
local f=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=col,BackgroundTransparency=0.45,
BorderSizePixel=0,ZIndex=6},gui)
move(f,0.3,{BackgroundTransparency=1})
task.delay(0.35,function()f:Destroy()end)
end
C.pose("stare")
U.img.Size=UDim2.fromOffset(big*4,big*4)
local last=-1
frames(1.1,function(a)
local n=math.floor(a*22)
if n==last then return end
last=n
U.root.Position=center+UDim2.fromOffset(math.random(-40,40),math.random(-24,24))
U.img.Visible=math.random()>0.2
if math.random()<(low and 0.08 or 0.25)then flash(math.random()<0.5 and PINK or GREEN)end
end)
U.img.Visible=true
U.root.Position=UDim2.fromScale(0.5,1.6)
size(2.1,0.1)
pause(0.35)
move(U.root,0.6,{Position=UDim2.fromScale(0.5,0.58)},Enum.EasingStyle.Back)
C.pose("chibi")
pause(0.9)
line("...Heyyy. Can you see me? I can see YOU.")pause(0.7)
size(2.5,0.7)C.pose("think")
line("Hold still... scanning operator...")pause(0.6)
C.pose("amazed")
line("Scan complete: 100% awesome detected!")pause(0.8)
C.pose("hype")
frames(1.5,function(a)
local n=a*30
for _,h in ipairs(D.hands)do
h.bx,h.by=0.5+h.sx*0.55+math.sin(n*0.7)*0.1,0.55
end
U.img.Rotation=math.sin(n*0.35)*8
end)
U.img.Rotation=0
C.pose("wink")
line("Boop!")
size(2.9,0.12)flash(WHITE)pause(0.15)size(2.1,0.4,Enum.EasingStyle.Back)pause(0.8)
C.pose("smug")
line("Now watch this. I'm hacking us a grand entrance.")pause(0.9)
end
local last=C.lastScene or 0
pcall(function()if isfile("CapriHub_scene.txt")then last=tonumber(readfile("CapriHub_scene.txt"))or last end end)
local n=math.random(#SCENES)
if n==last then n=n%#SCENES+1 end
C.lastScene=n
pcall(writefile,"CapriHub_scene.txt",tostring(n))
SCENES[n]()
U.root.Position,U.img.Rotation,U.img.Visible=center,0,true
U.img.Size=UDim2.fromOffset(big,big)
caption.Text=""
local OUTROS={}
local function animate(secs,step)
local t0=os.clock()
while RUN.on do
local a=math.min((os.clock()-t0)/secs,1)
step(a*a*(3-2*a))
if a>=1 then break end
task.wait()
end
end
local function sized(v)U.img.Size=UDim2.fromOffset(v,v)end
local function glide(e)
U.root.AnchorPoint=Vector2.new(0.5,0.5):Lerp(anchor,e)
U.root.Position=center:Lerp(pos,e)
end
local lastPixel=0
local function pixel(position,v,col,secs)
if os.clock()-lastPixel<(low and 0.12 or 0.04)then return end
lastPixel=os.clock()
local p=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=position,Size=UDim2.fromOffset(v,v),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=5},gui)
move(p,secs,{BackgroundTransparency=1,Rotation=180,Size=UDim2.fromOffset(2,2)})
task.delay(secs,function()p:Destroy()end)
end
OUTROS[1]=function()
line("Rerouting my signal. Catch you in the corner!")
local slices={}
for i=1,8 do
slices[i]=mk("Frame",{BorderSizePixel=0,BackgroundColor3=(i%2==0)and PINK or GREEN,
BackgroundTransparency=0.3,ZIndex=5},gui)
end
animate(1.1,function(e)
local power=math.sin(e*math.pi)
for _,sl in ipairs(slices)do
sl.Position=UDim2.fromScale(math.random()*0.7,math.random())
sl.Size=UDim2.new(math.random()*0.4*power,0,0,math.random(2,10))
end
glide(e)
U.root.Position+=UDim2.fromOffset(math.random(-14,14)*power,math.random(-6,6)*power)
U.img.Rotation=math.random(-6,6)*power
U.img.Visible=not(power>0.5 and math.random()<0.2)
sized(big+(64-big)*e)
end)
for _,sl in ipairs(slices)do sl:Destroy()end
end
OUTROS[2]=function()
C.pose("proud")
line("Entering power saving mode. Beaming over!")
animate(0.35,function(e)U.img.Size=UDim2.fromOffset(big*(1+0.3*e),big+(4-big)*e)end)
animate(0.25,function(e)U.img.Size=UDim2.fromOffset(big*1.3+(10-big*1.3)*e,4)end)
U.img.Visible=false
local beam=mk("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=center,Size=UDim2.fromOffset(16,16),
BackgroundColor3=WHITE,BorderSizePixel=0,ZIndex=6},gui)
local stroke=mk("UIStroke",{Color=GREEN,Thickness=3},beam)
animate(0.6,function(e)
beam.Position=center:Lerp(pos,e)
beam.Rotation=e*360
pixel(beam.Position,8,GREEN,0.35)
end)
stroke.Color=PINK
beam:Destroy()
glide(1)
U.img.Visible=true
animate(0.35,function(e)U.img.Size=UDim2.fromOffset(64,4+60*e)end)
end
OUTROS[3]=function()
C.pose("wink")
line("Last one to the corner is a lag spike!")
local away=anchor.X>0.5 and-1 or 1
animate(0.25,function(e)U.root.Position=center+UDim2.fromOffset(-away*60*e,0)end)
animate(0.45,function(e)
U.root.Position=center+UDim2.new(away*e,-away*60*(1-e),0,0)
U.img.Rotation=away*25*e
pixel(U.root.Position,14,PINK,0.4)
end)
glide(1)
U.img.Rotation=0
sized(64)
local hidden=pos+UDim2.fromOffset(0,anchor.Y>0.5 and 160 or-160)
U.root.Position=hidden
pause(0.3)
move(U.root,0.35,{Position=hidden:Lerp(pos,0.55)})
pause(0.6)
move(U.root,0.5,{Position=pos},Enum.EasingStyle.Back)
pause(0.55)
end
OUTROS[4]=function()
C.pose("star")
line("One more trick: shooting star mode!")
animate(0.3,function(e)sized(big*(1-0.25*e))end)
animate(1.1,function(e)
glide(e)
U.root.Position+=UDim2.fromScale(0,-0.35*math.sin(e*math.pi))
U.img.Rotation=e*720
sized(big*0.75+(64-big*0.75)*e)
pixel(U.root.Position,math.random(6,16),({PINK,GREEN,WHITE})[math.random(3)],0.5)
end)
U.img.Rotation=0
for i=1,12 do
local ang=i/12*math.pi*2
local p=mk("Frame",{Position=U.root.Position,Size=UDim2.fromOffset(8,8),BorderSizePixel=0,
BackgroundColor3=i%2==0 and PINK or GREEN,ZIndex=5},gui)
move(p,0.4,{Position=U.root.Position+UDim2.fromOffset(math.cos(ang)*90,math.sin(ang)*90),
BackgroundTransparency=1})
end
end
local function block(par,x,y,w,h,col,z)
return mk("Frame",{Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),
BackgroundColor3=col,BorderSizePixel=0,ZIndex=z or 1},par)
end
local function title(g,text,col)
return mk("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),
Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(0.9,0,0,40),Font=Enum.Font.Arcade,
TextSize=22,TextColor3=col,TextStrokeTransparency=0.3,Text=text,ZIndex=8},g)
end
local ENDINGS={}
ENDINGS[1]=function(g,clear)
local strips={}
local count=low and 10 or 18
for i=1,count do
local side=i%2==0 and 1 or-1
local f=block(g,side,(i-1)/count,1,1/count+0.004,DARK)
block(f,side>0 and 0 or 0.985,0,0.015,1,side>0 and PINK or GREEN,2)
strips[i]={f=f,side=side,y=(i-1)/count}
move(f,0.18+math.random()*0.22,{Position=UDim2.fromScale(0,strips[i].y)})
end
task.wait(0.45)
clear()
local msg=title(g,"SIGNAL LOCKED",GREEN)
for i=1,8 do
msg.Position=UDim2.new(0.5,math.random(-6,6),0.5,math.random(-3,3))
msg.TextColor3=i%2==0 and GREEN or PINK
task.wait(0.06)
end
msg:Destroy()
for _,st in ipairs(strips)do
move(st.f,0.3,{Position=UDim2.fromScale(-st.side*1.05,st.y)})
task.wait(0.02)
end
task.wait(0.32)
end
ENDINGS[2]=function(g,clear)
local upper=block(g,0,-0.5,1,0.5,Color3.new(0,0,0))
local lower=block(g,0,1,1,0.5,Color3.new(0,0,0))
move(upper,0.4,{Position=UDim2.fromScale(0,0)})
move(lower,0.4,{Position=UDim2.fromScale(0,0.5)})
task.wait(0.42)
clear()
local glow=block(g,0.5,0.5,1,0,WHITE,3)
glow.AnchorPoint=Vector2.new(0.5,0.5)
glow.Size=UDim2.new(1,0,0,4)
local msg=title(g,"> CAPRI.exe minimized_",GREEN)
msg.Position=UDim2.fromScale(0.5,0.57)
task.wait(0.35)
move(glow,0.3,{Size=UDim2.fromOffset(8,4)})
task.wait(0.35)
move(glow,0.2,{BackgroundTransparency=1,Size=UDim2.fromOffset(0,0)})
task.wait(0.3)
msg:Destroy()
move(upper,0.45,{Position=UDim2.fromScale(0,-0.5)})
move(lower,0.45,{Position=UDim2.fromScale(0,1)})
task.wait(0.5)
end
ENDINGS[3]=function(g,clear)
local function curtain(x)
local c=block(g,x,0,0.5,1,CRIM)
for i=0,5 do
block(c,i/6,0,1/12,1,MAG,2)
end
block(c,0,0.96,1,0.04,GREEN,3)
return c
end
local left,right=curtain(-0.5),curtain(1)
move(left,0.55,{Position=UDim2.fromScale(0,0)},Enum.EasingStyle.Sine)
move(right,0.55,{Position=UDim2.fromScale(0.5,0)},Enum.EasingStyle.Sine)
task.wait(0.6)
clear()
local msg=title(g,"PEEKABOO... BYE!",WHITE)
task.wait(0.7)
msg:Destroy()
move(left,0.6,{Position=UDim2.fromScale(0,-1)},Enum.EasingStyle.Back)
move(right,0.6,{Position=UDim2.fromScale(0.5,-1)},Enum.EasingStyle.Back)
task.wait(0.65)
end
ENDINGS[4]=function(g,clear)
local COLS,ROWS=12,7
if low then COLS,ROWS=8,5 end
local tiles={}
for c=0,COLS-1 do
for r=0,ROWS-1 do
local f=block(g,(c+0.5)/COLS,(r+0.5)/ROWS,0,0,(c+r)%2==0 and DARK or HEAD)
f.AnchorPoint=Vector2.new(0.5,0.5)
if(c+r)%3==0 then
mk("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Text="★",
TextScaled=true,TextColor3=(c%2==0)and Color3.fromRGB(255,225,60)or PINK,
ZIndex=2},f)
end
tiles[#tiles+1]={f=f,d=c+r}
end
end
local function wave(size)
for d=0,COLS+ROWS-2 do
for _,t in ipairs(tiles)do
if t.d==d then move(t.f,0.22,{Size=size})end
end
task.wait(0.03)
end
task.wait(0.25)
end
wave(UDim2.new(1/COLS,2,1/ROWS,2))
clear()
task.wait(0.2)
wave(UDim2.fromScale(0,0))
end
skip=false
caption.Text=""
if OUTROS[n]then
OUTROS[n]()
U.root.AnchorPoint,U.root.Position=anchor,pos
U.img.Rotation,U.img.Visible=0,true
sized(64)
C.mini=true
C.pose("chibi")
caption.Visible=false
rain=mk("ScreenGui",{Name="CapriScene",DisplayOrder=61,IgnoreGuiInset=true,
ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},espContainer.Parent)
ENDINGS[n](rain,function()
sceneLive=false
world(true)
for _,o in ipairs(gui:GetChildren())do
if o:IsA("GuiObject")then o.Visible=false end
end
end)
else
skip=false
C.pose("joyful")
for i=1,(low and 14 or 36)do
local a,far=math.random()*math.pi*2,0.25+math.random()*0.4
local p=mk("Frame",{Position=center,Size=UDim2.fromOffset(8,8),BorderSizePixel=0,
BackgroundColor3=({PINK,GREEN,WHITE})[i%3+1],ZIndex=5},gui)
move(p,0.8,{Position=UDim2.fromScale(0.5+math.cos(a)*far,0.52+math.sin(a)*far),
BackgroundTransparency=1,Rotation=180})
end
line("System hacked. See you in your corner!")pause(0.5)
rain=mk("ScreenGui",{Name="CapriScene",DisplayOrder=61,IgnoreGuiInset=true,
ResetOnSpawn=false},espContainer.Parent)
local cover=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),
BackgroundTransparency=1,BorderSizePixel=0},rain)
local function bits()
local t={}
for i=1,40 do t[i]=math.random()<0.5 and "0" or "1" end
return table.concat(t,"\n")
end
local cols={}
local wide=low and 12 or 28
for i=1,wide do
cols[i]=mk("TextLabel",{BackgroundTransparency=1,Position=UDim2.new((i-1)/wide,0,-1.2-math.random()*0.4,0),
Size=UDim2.fromScale(1/wide,1.3),Font=Enum.Font.Code,TextSize=18,Text=bits(),
TextColor3=i%4==0 and PINK or GREEN,ZIndex=2},rain)
move(cols[i],1+math.random()*0.5,{Position=UDim2.new((i-1)/wide,0,0,0)},Enum.EasingStyle.Linear)
end
local msg=mk("TextLabel",{BackgroundColor3=Color3.new(0,0,0),AnchorPoint=Vector2.new(0.5,0.5),
Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(360,40),Font=Enum.Font.Arcade,TextSize=18,
TextColor3=GREEN,Text="HACKING... 0%",ZIndex=3},rain)
move(cover,0.8,{BackgroundTransparency=0.05})
for step=1,16 do
for _=1,(low and 2 or 5)do cols[math.random(#cols)].Text=bits()end
msg.Text=step<16 and("HACKING... " .. step*6 .. "%")or "ACCESS GRANTED"
task.wait(0.1)
end
pause(0.4)
sceneLive=false
world(true)
dim.Visible,top.Visible,bottom.Visible,caption.Visible=false,false,false,false
for _,o in ipairs(gui:GetChildren())do
if o:IsA("GuiObject")then o.Visible=false end
end
U.root.AnchorPoint,U.root.Position=anchor,pos
U.img.Rotation,U.img.Visible=0,true
U.img.Size=UDim2.fromOffset(64,64)
C.mini=true
C.pose("chibi")
move(cover,0.8,{BackgroundTransparency=1})
move(msg,0.5,{BackgroundTransparency=1,TextTransparency=1})
for _,c in ipairs(cols)do move(c,0.8,{TextTransparency=1})end
task.wait(0.85)
end
end)
sceneLive=false
world(true)
C.animFps=oldFps
if not ok then warn("[Capri] cutscene: " .. tostring(err))end
if key then key:Disconnect()end
if rain then rain:Destroy()end
gui:Destroy()
U.img.Visible,U.img.Rotation=true,0
U.root.AnchorPoint,U.root.Position=anchor,pos
C.canDrag,C.locked,C.searching,C.inScene=canDrag,false,false,false
C.mini=true
U.img.Size=UDim2.fromOffset(64,64)
C.pose("chibi")
C.touch()
if rf and rf.Parent then Rayfield:Reveal()end
S.hud=hudWas
C.welcome()
end
function C.welcome()
C.greeted,C.miniTalk=true,true
task.spawn(function()
local h=tonumber(os.date("%H"))or 12
local hello=h<5 and "Up this late" or h<12 and "Good morning" or h<18 and "Good afternoon" or "Good evening"
local _,streak=C.daily()
local function pick(list)return list[math.random(#list)]end
local talk={
{pick({"Hi! I'm Capri, your resident glitch and hub sidekick.","Name's Capri. Spiky hair, cube hands, big heart.",
"Capri, reporting for duty. I run the sparkles around here."}),"wink"},
{pick({"I can chat, play games and keep you company.",
"Games, jokes, riddles, dances... I've got you covered.","Think of me as your co-op partner who never logs off."}),"proud"},
{pick({hello .. ", choom. Welcome back!",hello .. "! I kept your spot warm.",hello .. ", legend. The hub missed you.",
hello .. "! Come in, get comfy."}),"joyful"},
{pick({"Where have you been? My pixels were getting lonely.","So... where did you disappear to?",
"What were you up to while I was away?","Been busy out in the real world, huh?"}),"pout"},
{streak>1 and("Oh, a " .. streak .. "-day check-in streak? Look at you!")
or pick({"It feels like forever. Good to see you!","New streak starts today. Let's build it up!"}),"happy"},
{pick({"How are you doing today? Honestly?","Checking in: are you doing okay?","How was your day so far, choom?"}),"think"},
{pick({"Did you eat and drink some water? Don't skip that for the grind.","Stretch those shoulders before we start, okay?",
"If you're tired, we can take it easy today.","Quick check: comfy chair, water nearby, eyes rested?"}),"worried"},
{pick({"So what's the plan today: games, jokes or just hanging out?","What are we playing today?",
"Want a joke first, or straight to business?"}),"excited"},
{"Press J to talk to me, or type 'tip' for ideas.","happy"},
}
for _,t in ipairs(talk)do
if not(RUN.on and C.mini)or C.searching then break end
C.say(t[1],t[2],10)
local mine=C.tok
task.wait(2.2+#t[1]*0.04)
if C.tok~=mine then break end
end
C.miniTalk=false
if C.mini then U.bubble.Visible=false end
end)
end
function C.resetCamera()
C.camStamp=(C.camStamp or 0)+1
local function apply()
pcall(function()
RunService:UnbindFromRenderStep("CapriBeatApply")
RunService:UnbindFromRenderStep("CapriBeatUndo")
end)
pcall(function()RunService:Set3dRenderingEnabled(true)end)
for _,e in ipairs(Lighting:GetChildren())do
if e.Name:sub(1,5)=="Capri" then e:Destroy()end
end
for _,g in ipairs(espContainer.Parent:GetChildren())do
if g:IsA("ScreenGui")and g.Name:sub(1,5)=="Capri" and g~=U.gui then g.Enabled=false end
if g.Name=="Rayfield" then g.Enabled=true end
end
if U.root then U.root.Visible=true end
local cam=workspace.CurrentCamera
if cam then
cam.CameraType=Enum.CameraType.Custom
local h=hum()
if h then cam.CameraSubject=h end
cam.FieldOfView=startFov>=50 and startFov or 70
end
end
apply()
task.delay(0.2,apply)
task.delay(1,apply)
end
function C.buildTab(Window,ICON)
local CT=Window:CreateTab("Capri",(C.tabIcon~=0)and C.tabIcon or ICON)
CT:CreateToggle({Name="Show Capri",CurrentValue=true,Callback=function(v)C.on=v U.gui.Enabled=v end})
CT:CreateToggle({Name="Random chatter",CurrentValue=true,Callback=function(v)C.chatter=v end})
CT:CreateToggle({Name="Capri voice",CurrentValue=true,Callback=function(v)C.voice=v end})
CT:CreateToggle({Name="Hair motion",CurrentValue=true,Callback=function(v)D.flow=v end})
CT:CreateToggle({Name="Capri sparkles & glitches",CurrentValue=true,Callback=function(v)
C.sparkle=v
for _,sp in ipairs(D.spark)do sp.f.Visible=v end
end})
CT:CreateToggle({Name="Hair shadow layer",CurrentValue=true,Callback=function(v)
for _,g in ipairs(D.ghosts or{})do
for _,f in ipairs(g.rows)do f.Visible=v end
end
end})
CT:CreateToggle({Name="Game window effects",CurrentValue=true,Callback=function(v)C.gameFx=v end})
CT:CreateSlider({Name="Capri animation FPS (lower = less lag)",Range={10,30},Increment=5,CurrentValue=20,
Callback=function(v)C.animFps=v end})
local before={}
CT:CreateToggle({Name="Performance mode (low lag)",CurrentValue=false,Callback=function(v)
for _,name in ipairs({"Hair motion","Capri sparkles & glitches","Hair shadow layer",
"Game window effects"})do
local t=X.toggles[name]
if t then
if v then
before[name]=t.CurrentValue
t:Set(false)
elseif before[name]~=nil then
t:Set(before[name])
end
end
end
local fps=X.sliders["Capri animation FPS (lower = less lag)"]
if fps then fps:Set(v and 15 or 20)end
end})
CT:CreateToggle({Name="Capri silly wandering",CurrentValue=true,Callback=function(v)C.antics=v end})
CT:CreateToggle({Name="Capri can kick you (3 strikes)",CurrentValue=true,Callback=function(v)C.kickOn=v end})
CT:CreateToggle({Name="Capri jumpscares",CurrentValue=true,Callback=function(v)C.scares=v end})
CT:CreateToggle({Name="Eyes follow cursor",CurrentValue=true,Callback=function(v)C.follow=v end})
CT:CreateToggle({Name="Drag Capri (hold and move)",CurrentValue=true,Callback=function(v)C.canDrag=v end})
CT:CreateToggle({Name="Hotkey J opens Capri",CurrentValue=true,Callback=function(v)C.hotkey=v end})
CT:CreateSlider({Name="Chatter every",Range={20,300},Increment=10,Suffix=" s",CurrentValue=90,
Callback=function(v)C.chatterEvery=v end})
CT:CreateSlider({Name="Fall asleep after",Range={30,900},Increment=30,Suffix=" s",CurrentValue=240,
Callback=function(v)C.sleepAfter=v end})
CT:CreateDropdown({Name="Screen corner",Options={"Bottom right","Bottom left","Top right","Top left"},
CurrentOption={"Bottom right"},MultipleOptions=false,Callback=function(o)if o[1]then C.setCorner(o[1])end end})
CT:CreateButton({Name="Talk to Capri (search)",Callback=function()C.openSearch()end})
CT:CreateButton({Name="Compliment Capri",Callback=function()C.praised()end})
CT:CreateButton({Name="Chess",Callback=function()C.extreme=false C.openChess()end})
CT:CreateButton({Name="Chess (EXTREME)",Callback=function()C.extreme=true C.openChess()end})
CT:CreateButton({Name="Chess (EXTREME) - Test stages",Callback=function()
C.extreme,C.stageTest=true,true
C.openChess()
C.stageTest=nil
end})
CT:CreateButton({Name="Fun Minigame",Callback=function()C.openFun()end})
CT:CreateButton({Name="Rock Paper Scissors",Callback=function()C.openRPS()end})
CT:CreateButton({Name="Tic-Tac-Toe",Callback=function()C.openGame("ttt")end})
CT:CreateButton({Name="Pet Capri",Callback=function()C.mini=false C.petIt()end})
CT:CreateButton({Name="Dance!",Callback=function()C.dance()end})
CT:CreateButton({Name="Dance party (all 5 moves)",Callback=function()C.dance("all")end})
CT:CreateButton({Name="Replay cutscene",Callback=function()task.spawn(C.cutscene)end})
CT:CreateSection("BRILLIANT Cutscene")
CT:CreateButton({Name="BRILLIANT Cutscene (Capri Headbop)",Callback=function()
if C.headbop and C.on then
task.spawn(C.headbop)
else
Rayfield:Notify({Title="BRILLIANT Cutscene",Content="Turn on Show Capri first.",Duration=5})
end
end})
local function chessScene(who,square)
if C.brilliant and C.on then
task.spawn(C.brilliant,who,square)
else
Rayfield:Notify({Title="BRILLIANT Cutscene",Content="Turn on Show Capri first. If it is on, check F9 for a [Capri] error.",Duration=5})
end
end
CT:CreateButton({Name="BRILLIANT Cutscene (You)",Callback=function()chessScene("You","e5")end})
CT:CreateButton({Name="BRILLIANT Cutscene (Capri)",Callback=function()chessScene("Capri","e4")end})
CT:CreateButton({Name="BRILLIANT Cutscene (Black & White)",Callback=function()
if C.worldCut and C.on then
Rayfield:Notify({Title="Black & White cutscene",Content="Playing v150",Duration=3})
task.spawn(C.worldCut)
else
Rayfield:Notify({Title="BRILLIANT Cutscene",Content="Turn on Show Capri first. If it is on, check F9 for a [Capri] error.",Duration=5})
end
end})
CT:CreateButton({Name="BRILLIANT Cutscene (YOU Film)",Callback=function()
if C.film and C.on then task.spawn(C.film,true)end
end})
CT:CreateButton({Name="BRILLIANT Cutscene (Capri Film)",Callback=function()
if C.film and C.on then task.spawn(C.film)end
end})
CT:CreateSection("Checkmate Cutscene")
CT:CreateButton({Name="Checkmate Cutscene (YOU)",Callback=function()
if C.strings and C.on then task.spawn(C.strings,true)end
end})
CT:CreateButton({Name="Stage 2 ending: she wins",Callback=function()if C.s2Preview then task.spawn(C.s2Preview,true)end end})
CT:CreateButton({Name="Stage 2 ending: she loses",Callback=function()if C.s2Preview then task.spawn(C.s2Preview,false)end end})
CT:CreateButton({Name="Checkmate Cutscene (Strings)",Callback=function()
if C.strings and C.on then task.spawn(C.strings)end
end})
for _,who in ipairs({"You","Capri"})do
CT:CreateButton({Name="Checkmate Cutscene (" .. who .. ")",Callback=function()
if C.checkmate and C.on then
task.spawn(C.checkmate,who)
else
Rayfield:Notify({Title="Checkmate Cutscene",Content="Turn on Show Capri first.",Duration=5})
end
end})
end
CT:CreateSection("More")
CT:CreateButton({Name="Peekaboo",Callback=function()C.peek()end})
CT:CreateButton({Name="Reset camera",Callback=function()C.resetCamera()end})
CT:CreateButton({Name="Reset Capri position",Callback=function()C.setCorner(C.corner)end})
end
C.pose("sky")
C.preload()
task.spawn(function()
task.wait(4)
if not RUN.on then return end
local h=tonumber(os.date("%H"))or 12
local hello=(h<5 and "Burning the midnight oil, choom? ")or(h<12 and "Good morning, choom! ")
or(h<18 and "Afternoon, choom! ")or "Evenin', choom! "
if not C.greeted then C.say(hello .. C.lines.intro,"wink",8)end
local isNew,streak=false,0
if not C.greeted then isNew,streak=C.daily()end
if isNew then
task.wait(12)
C.say("Daily check-in done! That's a " .. streak .. "-day streak. Sky's clear tonight, choom.","sky",7)
end
while RUN.on do
task.wait(C.chatterEvery)
if C.on and C.chatter and not C.searching and not C.mini and not C.sleeping and not C.playing then
local hr=tonumber(os.date("%H"))or 12
local kind="idle"
if hr<5 and math.random()<0.3 then
kind="late"
end
C.say(C.pick(kind),({"sky","wink","think","happy","joyful","proud"})[math.random(6)])
end
end
end)
end)
if not okCapri then
warn("[Capri] failed to load: " .. tostring(errCapri))
toast("Capri failed",tostring(errCapri))
return
end
if X.C.cutscene and not env.__CapriUpdateGui then
local okScene,errScene=pcall(X.C.cutscene)
if not okScene then warn("[Capri] cutscene: " .. tostring(errScene))end
end
X.C.introDone=true

local Window=Rayfield:CreateWindow({
Parent=espContainer.Parent,
Name="Capri",
Theme=(function()
local t=makeTheme(Color3.fromRGB(99,102,241))
t.Background,t.Topbar=Color3.fromRGB(17,18,23),Color3.fromRGB(23,24,31)
t.ElementBackground,t.ElementBackgroundHover=Color3.fromRGB(26,28,36),Color3.fromRGB(33,35,45)
t.SecondaryElementBackground,t.TabBackground=Color3.fromRGB(22,23,30),Color3.fromRGB(28,30,39)
t.ElementStroke,t.SecondaryElementStroke,t.TabStroke=Color3.fromRGB(44,46,60),Color3.fromRGB(38,40,52),Color3.fromRGB(44,46,60)
return t
end)(),
LoadingTitle="Capri",
LoadingSubtitle="Rayfield",
ToggleUIKeybind="K",
ConfigurationSaving={Enabled=false},
Discord={Enabled=false},
KeySystem=false,
})
Rayfield:Reveal()
local ICON=4483362458
do
local rawTab=Window.CreateTab
Window.CreateTab=function(self,...)
local tab=rawTab(self,...)
local rawT,rawS=tab.CreateToggle,tab.CreateSlider
tab.CreateToggle=function(t,o)local r=rawT(t,o)X.toggles[o.Name]=r return r end
tab.CreateSlider=function(t,o)local r=rawS(t,o)X.sliders[o.Name]=r return r end
return tab
end
end

local T={}
for _,n in ipairs({"Farm","Events","Raids","Sea","Player","Shop","Settings"})do
T[n]=Window:CreateTab(n,ICON)
end
for _,n in ipairs({"Sea"})do
T[n]:CreateSection(n)
T[n]:CreateParagraph({Title="Nothing here yet",Content="This tab is ready for your game's "..n.." features."})
end
;(function()
local ST=T.Shop
local RS=game:GetService("ReplicatedStorage")
local TS=game:GetService("TweenService")
local speed,busy=150,false
T.Player:CreateSection("Tween")
T.Player:CreateSlider({Name="Tween speed",Range={1,200},Increment=1,CurrentValue=150,Callback=function(v)speed=math.clamp(v,1,200)end})
local function invoke(...)
local rem=RS:FindFirstChild("Remotes")
local comm=rem and rem:FindFirstChild("CommF_")
if not comm then return false,"Gacha remote not found" end
return pcall(comm.InvokeServer,comm,...)
end
local function findZioles()
local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local best,dist
for _,folder in pairs({workspace:FindFirstChild("NPCs"),RS:FindFirstChild("NPCs")})do
for _,m in ipairs(folder:GetChildren())do
local n=m.Name:lower()
if n:find("zioles")or n:find("fruit gacha")or n:find("dealer cousin")then
local ok,cf=pcall(function()return m:GetPivot()end)
if ok then
local d=root and(cf.Position-root.Position).Magnitude or 0
if not dist or d<dist then best,dist=m,d end
end
end
end
end
return best
end
local function travel(goal,alive)
local char=player.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
if not root then return false end
local d=(goal.Position-root.Position).Magnitude
if d<8 then return true end
local tw=TS:Create(root,TweenInfo.new(d/speed,Enum.EasingStyle.Linear),{CFrame=goal})
local parts,body={},{}
for _,p in ipairs(char:GetDescendants())do
if p:IsA("BasePart")then body[#body+1]=p end
end
local noclip=RunService.Stepped:Connect(function()
for _,p in ipairs(body)do
if p.CanCollide then parts[p]=true p.CanCollide=false end
end
root.AssemblyLinearVelocity=Vector3.zero
end)
tw:Play()
while tw.PlaybackState~=Enum.PlaybackState.Completed and tw.PlaybackState~=Enum.PlaybackState.Cancelled do
if not alive()or not root.Parent then tw:Cancel()break end
task.wait(0.1)
end
noclip:Disconnect()
for p in pairs(parts)do pcall(function()p.CanCollide=true end)end
return alive()and root.Parent~=nil and(goal.Position-root.Position).Magnitude<12
end
local function click(x,y)
if not VIM then return end
VIM:SendMouseButtonEvent(x,y,0,true,game,0)
task.wait(0.1)
VIM:SendMouseButtonEvent(x,y,0,false,game,0)
end
local function shown(o)
while o and o:IsA("GuiObject")do
if not o.Visible then return false end
o=o.Parent
end
return o~=nil and(not o:IsA("LayerCollector")or o.Enabled)
end
local function press(words)
local pg=player:FindFirstChildOfClass("PlayerGui")
if not pg then return false end
for _,word in ipairs(words)do
for _,o in ipairs(pg:GetDescendants())do
if o:IsA("GuiButton")or o:IsA("TextLabel")then
local text=o:IsA("TextLabel")and o.Text or(o:IsA("TextButton")and o.Text)or""
local b=o:IsA("GuiButton")and o or o:FindFirstAncestorWhichIsA("GuiButton")
if b and shown(b)and(o.Name.." "..text):lower():find(word,1,true)then
if firesignal then
pcall(firesignal,b.Activated)
pcall(firesignal,b.MouseButton1Click)
else
local c=b.AbsolutePosition+b.AbsoluteSize/2+GuiService:GetGuiInset()
click(c.X,c.Y)
end
return true
end
end
end
end
return false
end
local function talk(npc)
local cd=npc:FindFirstChildWhichIsA("ClickDetector",true)
if cd and fireclickdetector then fireclickdetector(cd)return end
local v,on=workspace.CurrentCamera:WorldToScreenPoint(npc:GetPivot().Position)
if on then
local i=GuiService:GetGuiInset()
click(v.X+i.X,v.Y+i.Y)
end
end
local function screenText()
local pg=player:FindFirstChildOfClass("PlayerGui")
local out={}
for _,o in ipairs(pg and pg:GetDescendants()or{})do
if(o:IsA("TextLabel")or o:IsA("TextButton"))and shown(o)then
local l=o.Text:lower()
if l:find("cooldown")or l:find("come back")or l:find("wait")then out[#out+1]=l end
end
end
return table.concat(out," ")
end
local function parseTime(text)
text=tostring(text):lower()
local h,m,s=text:match("(%d+):(%d%d):(%d%d)")
if h then return h*3600+m*60+s end
h,m,s=text:match("(%d+)%s*h"),text:match("(%d+)%s*m"),text:match("(%d+)%s*s")
if h or m then return(tonumber(h)or 0)*3600+(tonumber(m)or 0)*60+(tonumber(s)or 0)end
end
local function fruits()
local n=0
for _,c in ipairs({player:FindFirstChildOfClass("Backpack"),player.Character})do
for _,t in ipairs(c:GetChildren())do
if t:IsA("Tool")and t.Name:find("Fruit")then n+=1 end
end
end
return n
end
local FILE="capri_gacha_"..player.UserId..".json"
local ends={}
pcall(function()
if isfile and isfile(FILE)then ends=HttpService:JSONDecode(readfile(FILE))end
end)
local function setEnd(key,secs)
ends[key]=os.time()+secs
pcall(function()if writefile then writefile(FILE,HttpService:JSONEncode(ends))end end)
end
local function describe(key)
local e=ends[key]
if not e then return "Unknown until the first roll" end
local left=e-os.time()
if left<=0 then return "Ready now" end
return string.format("Ends %s (%d:%02d:%02d left)",os.date("%I:%M %p",e),left//3600,left%3600//60,left%60)
end
local function roll(key,alive)
local npc=findZioles()
if not npc then return false,"Zioles not found on this sea" end
if not travel(npc:GetPivot()*CFrame.new(0,0,-5),alive)then return false,"Could not reach Zioles" end
local before=fruits()
talk(npc)
task.wait(1)
if key=="festive"then
press({"festive","winter","christmas"})
else
press({"random fruit","blox fruit gacha","normal"})
end
task.wait(1)
local bought=press({"purchasebutton","purchase"})
task.wait(4)
if fruits()>before then return true,"Rolled a fruit" end
if not bought and key=="normal"then
local ok,res=invoke("Cousin","Buy")
task.wait(3)
if fruits()>before or(ok and(res==1 or res==true))then return true,"Rolled a fruit" end
return false,tostring(res),parseTime(res)
end
local text=screenText()
return false,bought and"Pressed Purchase but no new fruit seen"or"Purchase button not found",parseTime(text)
end
local paused={}
local function pause(key,v)
paused[key]=v or nil
env.CapriPauseFarm=next(paused)~=nil
end
local function auto(key,label,length)
local on,id,last=false,0,nil
ST:CreateToggle({Name=label,CurrentValue=false,Callback=function(v)
on=v
id+=1
local mine=id
local function alive()return on and mine==id and RUN.on end
if not v then pause(key,false)end
last=nil
while alive()do
if os.time()>=(ends[key]or 0)then pause(key,true)end
if not busy and os.time()>=(ends[key]or 0)then
busy=true
local ran,ok,msg,wait=pcall(roll,key,alive)
busy=false
if not ran then msg,ok=ok,false end
if ok then
setEnd(key,length)
pause(key,false)
msg=msg..". "..describe(key)
elseif wait and wait>0 then
setEnd(key,math.min(wait,length))
pause(key,false)
msg="On cooldown. "..describe(key)
end
if msg~=last and alive()then
last=msg
Rayfield:Notify({Title=label,Content=tostring(msg),Duration=7})
end
task.wait(ok and 5 or 30)
else
task.wait(1)
end
end
if mine==id then pause(key,false)end
end})
end
ST:CreateSection("Fruit Gacha")
auto("normal","Auto Gacha",7200)
auto("festive","Auto Festive Gacha",3600)
ST:CreateSection("Cooldowns")
local a=ST:CreateParagraph({Title="Normal Gacha (2h)",Content=describe("normal")})
local b=ST:CreateParagraph({Title="Festive Gacha (1h)",Content=describe("festive")})
task.spawn(function()
while RUN.on do
if a then a:Set(describe("normal"))end
if b then b:Set(describe("festive"))end
task.wait(1)
end
end)
local SEAS={[2753915549]=1,[85211729168715]=1,[4442272183]=2,[79091703265657]=2,[7449423635]=3,[100117331123089]=3}
local attr=tostring(workspace:GetAttribute("MAP")):match("Sea%s*(%d)")
local sea=tonumber(attr)or SEAS[game.PlaceId]
T.Raids:CreateSection("Raids")
if sea==2 or sea==3 then
T.Raids:CreateParagraph({Title="Raids unlocked",Content="You are in Sea "..sea..". No raid features added yet."})
else
T.Raids:CreateLock({Title="RAIDS LOCKED",Content=sea==1 and"Unlocks in the Second or Third Sea"or"Your sea could not be detected"})
end
local LISTS={
"Bandit,Monkey,Gorilla,Pirate,Brute,Desert Bandit,Desert Officer,Snow Bandit,Snowman,Chief Petty Officer,Sky Bandit,Dark Master,Prisoner,Dangerous Prisoner,Toga Warrior,Gladiator,Military Soldier,Military Spy,Fishman Warrior,Fishman Commando,God's Guard,Shanda,Royal Squad,Royal Soldier,Galley Pirate,Galley Captain",
"Raider,Mercenary,Swan Pirate,Factory Staff,Marine Lieutenant,Marine Captain,Zombie,Vampire,Snow Trooper,Winter Warrior,Lab Subordinate,Horned Warrior,Magma Ninja,Lava Pirate,Ship Deckhand,Ship Engineer,Ship Steward,Ship Officer,Arctic Warrior,Snow Lurker,Sea Soldier,Water Fighter",
"Pirate Millionaire,Pistol Billionaire,Dragon Crew Warrior,Dragon Crew Archer,Hydra Enforcer,Venomous Assailant,Marine Commodore,Marine Rear Admiral,Fishman Raider,Fishman Captain,Forest Pirate,Mythological Pirate,Jungle Pirate,Musketeer Pirate,Reborn Skeleton,Living Zombie,Demonic Soul,Posessed Mummy,Peanut Scout,Peanut President,Ice Cream Chef,Ice Cream Commander,Cookie Crafter,Cake Guard,Baking Staff,Head Baker,Cocoa Warrior,Chocolate Bar Battler,Sweet Thief,Candy Rebel,Candy Pirate,Snow Demon,Isle Outlaw,Island Boy,Sun-kissed Warrior,Isle Champion"}
local names,here,chosen={},{},{}
for n in(LISTS[sea]or""):gmatch("[^,]+")do names[#names+1]=n here[n]=true end
local function clean(n)return(n:gsub(" %[.*$",""))end
local function findEnemy(want)
local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not root then return end
local best,dist
local origin=workspace:FindFirstChild("_WorldOrigin")
local places={workspace:FindFirstChild("Enemies"),RS,origin and origin:FindFirstChild("EnemySpawns")}
for i=1,3 do
for _,m in ipairs(places[i]and places[i]:GetChildren()or{})do
if(m:IsA("Model")or m:IsA("BasePart"))and want(clean(m.Name))then
local h=m:FindFirstChildOfClass("Humanoid")
if i==3 or(h and h.Health>0)then
local d=(m:GetPivot().Position-root.Position).Magnitude
if not dist or d<dist then best,dist=m,d end
end
end
end
if best then return best end
end
end
local quest={kills=0,need=0}
local function questBox()
local pg=player:FindFirstChildOfClass("PlayerGui")
local main=pg and pg:FindFirstChild("Main")
return main and main:FindFirstChild("Quest")
end
local function questNames(box,enemy)
for _,o in ipairs(box:GetDescendants())do
if o:IsA("TextLabel")and o.Text:find(enemy,1,true)then return true end
end
return false
end
local function questActive(q)
local key=q.name..":"..q.index
local box=questBox()
if quest.key==key then
if box and quest.seen then return box.Visible end
return quest.kills<quest.need -- quest window unreadable: count kills instead
end
if box and box.Visible and questNames(box,q.enemy)then
quest={key=key,enemy=q.enemy,kills=0,need=q.count,seen=true}
return true
end
return false
end
local function takeQuest(q)
local box=questBox()
if box and box.Visible then invoke("AbandonQuest")task.wait(0.3)end
invoke("StartQuest",q.name,q.index)
local untilTime=os.clock()+2
repeat
task.wait(0.2)
box=questBox()
until(box and box.Visible)or os.clock()>untilTime
quest={key=q.name..":"..q.index,enemy=q.enemy,kills=0,need=q.count,seen=box~=nil and box.Visible}
end
local bestCache,bestLevel
local function bestQuest()
local data=player:FindFirstChild("Data")
local level=data and data:FindFirstChild("Level")
local ok,quests=pcall(function()return require(RS:FindFirstChild("Quests"))end)
if not level or not ok then return end
if bestCache and bestLevel==level.Value then return bestCache end
local best
for qname,list in pairs(quests)do
for i,q in pairs(list)do
for enemy,count in pairs(q.Task or{})do
if here[enemy]and count>1 and q.LevelReq<=level.Value and(not best or q.LevelReq>best.req)then
best={name=qname,index=i,req=q.LevelReq,enemy=enemy,count=count}
end
end
end
end
bestCache,bestLevel=best,level.Value
return best
end
local function giver(req)
local ok,guide=pcall(function()return require(RS:FindFirstChild("GuideModule"))end)
if not ok then return end
for key,info in pairs(guide.Data.NPCList)do
for _,lv in pairs(info.Levels or{})do
if lv==req then
if typeof(key)=="Instance"then return key:GetPivot()end
return info.Position and CFrame.new(info.Position)
end
end
end
end
local mode={}
local weapon,fast,faster="Melee",false,false
local height,bring,bringRange,bringCount=15,false,60,3
local counted=setmetatable({},{__mode="k"})
-- Observation Haki: Saber Expert questline, then buy it from the Instinct Teacher
local obs={on=false,done=false,killed=false,tries=0,last=nil}
local KEN_PRICE=750000
local function stat(name)
local data=player:FindFirstChild("Data")
local v=data and data:FindFirstChild(name)
return v and v.Value
end
local function obsActive()
if not(obs.on and not obs.done and sea==1 and(stat("Level")or 0)>=300)then return false end
-- boss is done but Beli is short: keep farming until there is enough
return not(obs.killed and(stat("Beli")or 0)<KEN_PRICE)
end
local event={smash=false,deliver=false}
local function farming()return RUN.on and(mode.level or mode.picked or mode.near or event.smash or event.deliver or obsActive())and not env.CapriPauseFarm end
local function equip()
local char=player.Character
local hum=char and char:FindFirstChildOfClass("Humanoid")
if not hum then return end
local held=char:FindFirstChildOfClass("Tool")
if held and held.ToolTip==weapon then return held end
for _,t in ipairs(player.Backpack:GetChildren())do
if t:IsA("Tool")and t.ToolTip==weapon then hum:EquipTool(t)return t end
end
end
-- move an enemy to the gather point, if this client is allowed to move it
local function pull(root,anchor)
if isnetworkowner and not isnetworkowner(root)then return false end
root.CFrame=anchor
root.AssemblyLinearVelocity=Vector3.zero
root.CanCollide=false
return true
end
-- the target first, then up to bringCount enemies of the same kind
local function gather(m,anchor)
local list={{m,m:FindFirstChild("Head")or m:FindFirstChild("HumanoidRootPart")}}
local folder=workspace:FindFirstChild("Enemies")
if not folder then return list end
if bring then
local main=m:FindFirstChild("HumanoidRootPart")
if main then pull(main,anchor)end
local kind=clean(m.Name)
for _,o in ipairs(folder:GetChildren())do
if #list>bringCount then break end
if o~=m and clean(o.Name)==kind then
local h=o:FindFirstChildOfClass("Humanoid")
local root=o:FindFirstChild("HumanoidRootPart")
if h and root and h.Health>0 and(root.Position-anchor.Position).Magnitude<=bringRange and pull(root,anchor)then
list[#list+1]={o,o:FindFirstChild("Head")or root}
end
end
end
end
return list
end
-- NPCs you can talk to: everything in the NPCs folder, plus the event ones by name
local function npcName(n)
n=n:lower()
return n:find("santa",1,true)or n:find("greedy elf",1,true)or n:find("magic elf",1,true)or n:find("tree elf",1,true)
end
local npcList,npcAt={},-10
local function npcs()
if os.clock()-npcAt>5 then
npcAt,npcList=os.clock(),{}
local folder=workspace:FindFirstChild("NPCs")
for _,m in ipairs(folder and folder:GetChildren()or{})do
if m:IsA("Model")then npcList[#npcList+1]=m end
end
for _,o in ipairs(workspace:GetDescendants())do
if o:IsA("Model")and npcName(o.Name)and not(folder and o:IsDescendantOf(folder))then npcList[#npcList+1]=o end
end
end
return npcList
end
local function nearNpc(pos,range)
for _,m in ipairs(npcs())do
if m.Parent and(m:GetPivot().Position-pos).Magnitude<=range then return true end
end
return false
end
-- keep the pointer well away from any NPC on screen
local function besideNpc(cam,x,y)
local gap=cam.ViewportSize.Y*0.18
for _,m in ipairs(npcs())do
if m.Parent then
local v,on=cam:WorldToViewportPoint(m:GetPivot().Position)
if on and v.Z<150 and(Vector2.new(v.X,v.Y)-Vector2.new(x,y)).Magnitude<gap then return true end
end
end
return false
end
-- would a click at this spot on the screen land on an NPC?
local function onNpc(cam,x,y)
local rp=RaycastParams.new()
rp.FilterType=Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances={player.Character}
local ray=cam:ViewportPointToRay(x,y)
local hit=workspace:Raycast(ray.Origin,ray.Direction*500,rp)
local o=hit and hit.Instance
while o and o~=workspace do
local n=o.Name:lower()
if n=="npcs"or n:find("greedy elf",1,true)or n:find("magic elf",1,true)or n:find("tree elf",1,true)or n:find("santa",1,true)
or o:IsA("Model")and(o:FindFirstChildWhichIsA("ClickDetector",true)or o:FindFirstChildWhichIsA("ProximityPrompt",true))and o:FindFirstChildOfClass("Humanoid")then
return true
end
o=o.Parent
end
return false
end
local CLICK_SPOTS={{0.82,0.4},{0.7,0.25},{0.82,0.18},{0.3,0.18},{0.18,0.4},{0.5,0.08}}
local function m1(tool)
tool:Activate()
local cam=workspace.CurrentCamera
if VIM and cam then
for _,p in ipairs(CLICK_SPOTS)do
local x,y=cam.ViewportSize.X*p[1],cam.ViewportSize.Y*p[2]
if not onNpc(cam,x,y)and not besideNpc(cam,x,y)then click(x,y)return end
end
-- an NPC fills every spot: skip the click rather than open its dialog
return
end
pcall(function()
local vu=game:GetService("VirtualUser")
vu:CaptureController()
vu:ClickButton1(Vector2.new(0,0))
end)
end
-- hits go straight to the game's combat remotes; clicking is only used if those are missing
local function strike(tool,list)
local mods=RS:FindFirstChild("Modules")
local net=mods and mods:FindFirstChild("Net")
local swing=net and net:FindFirstChild("RE/RegisterAttack")
local hit=net and net:FindFirstChild("RE/RegisterHit")
if swing and hit and list[1][2]then
swing:FireServer((fast or faster)and 0 or 0.1)
hit:FireServer(list[1][2],list)
return
end
-- gift farming stays silent: never click the screen
if event.smash or fast or faster then tool:Activate()return end
m1(tool)
end
local function tally(seen)
for o,h in pairs(seen)do
if h.Health<=0 and not counted[o]then
counted[o]=true
if clean(o.Name)==quest.enemy then quest.kills+=1 end
end
end
end
-- seconds between attacks: Slightly+ 0.1, Slightly 0.12, normal 0.16
local function attackGap()return faster and 0.1 or fast and 0.12 or 0.16 end
-- waits until the next attack is due, so frame rounding does not add up
local COMBO_CD=0.2 -- short rest after every 4th hit in the fast modes (seconds)
local swings=0
local function pace(due)
swings+=1
local gap=(fast or faster)and swings%4==0 and COMBO_CD or attackGap()
due=math.max(due+gap,os.clock())
task.wait(due-os.clock())
return due
end
-- real M1 for gift boxes. With a mouse it clicks where the pointer already is, so the
-- cursor never moves and the game never switches between cursor and touch controls
local TAP_ID=7
local tapping,landed=false,0 -- landed: how many real attacks were sent
local function overButton(x,y)
local inset=game:GetService("GuiService"):GetGuiInset()
for _,root in ipairs({player:FindFirstChildOfClass("PlayerGui"),espContainer.Parent})do
local ok,list=pcall(function()return root:GetGuiObjectsAtPosition(x-inset.X,y-inset.Y)end)
for _,o in ipairs(ok and list or{})do
if o:IsA("GuiButton")and o.Visible then return true end
end
end
return false
end
local function realClick(tool)
if tapping then return end
tapping=true
task.spawn(function()
pcall(function()
local input=game:GetService("UserInputService")
local cam=workspace.CurrentCamera
if not(VIM and cam)then tool:Activate()return end
if input.MouseEnabled then
local at=input:GetMouseLocation()
-- leave it alone while you are holding the button or pointing at a button or NPC
if input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
or overButton(at.X,at.Y)or onNpc(cam,at.X,at.Y)then return end
click(at.X,at.Y)
landed+=1
return
end
-- touch only devices: tap a clear spot with a separate finger
for _,p in ipairs(CLICK_SPOTS)do
local x,y=cam.ViewportSize.X*p[1],cam.ViewportSize.Y*p[2]
if not onNpc(cam,x,y)and not besideNpc(cam,x,y)then
VIM:SendTouchEvent(TAP_ID,0,x,y)
task.wait(0.05)
VIM:SendTouchEvent(TAP_ID,2,x,y)
landed+=1
return
end
end
end)
tapping=false
end)
end
local function fight(m,isQuest)
local h=m:FindFirstChildOfClass("Humanoid")
local anchor=m:GetPivot()
local up=Vector3.new(0,height,0)
travel(CFrame.new(anchor.Position+up),farming)
local start=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not(start and h and farming())then return end
-- a copy parked in ReplicatedStorage cannot be hit; wait for the real one to spawn
if m:IsDescendantOf(RS)or(start.Position-m:GetPivot().Position).Magnitude>height+30 then return end
local started=os.clock()
local checked,health=started,h.Health
local seen={}
local due=os.clock()
while h.Health>0 and m.Parent and farming()and(isQuest or not(obsActive()or event.smash or event.deliver))and os.clock()-started<60 do
local char=player.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
local me=char and char:FindFirstChildOfClass("Humanoid")
if not(root and me and me.Health>0)then break end
if not bring then anchor=m:GetPivot()end
if event.smash then anchor=m:GetPivot()end
root.CFrame=CFrame.new(anchor.Position+Vector3.new(0,height,0))
root.AssemblyLinearVelocity=Vector3.zero
local tool=equip()
if not tool then return"No "..weapon.." found in your backpack"end
local list=gather(m,anchor)
for _,e in ipairs(list)do seen[e[1]]=e[1]:FindFirstChildOfClass("Humanoid")end
strike(tool,list)
if event.smash and not(fast or faster)then tool:Activate()end
tally(seen)
if os.clock()-checked>4 then
if h.Health>=health then return"Hits are not landing. Try a lower farm height"end
checked,health=os.clock(),h.Health
end
due=pace(due)
end
tally(seen)
end
local function goTo(o)
if not o then return false end
return travel(o:GetPivot()*CFrame.new(0,4,0),farming)
end
local function mapPart(...)
local o=workspace:FindFirstChild("Map")
for _,n in ipairs({...})do
if not o then return end
o=o:FindFirstChild(n)
end
return o
end
local function findNpc(...)
for _,folder in ipairs({workspace:FindFirstChild("NPCs"),RS:FindFirstChild("NPCs")})do
for _,m in ipairs(folder and folder:GetChildren()or{})do
local n=m.Name:lower()
for _,word in ipairs({...})do
if n:find(word,1,true)then return m end
end
end
end
end
local function hold(name)
local char=player.Character
local hum=char and char:FindFirstChildOfClass("Humanoid")
if not hum then return end
local tool=char:FindFirstChild(name)or player.Backpack:FindFirstChild(name)
if tool then hum:EquipTool(tool)task.wait(0.3)end
return tool
end
local function progress()
local ok,p=invoke("ProQuestProgress")
if ok and type(p)=="table"then return p end
end
local function hunt(name)
local m=findEnemy(function(n)return n==name end)
if not m then return"Waiting for "..name.." to spawn"end
if m:IsA("BasePart")then travel(m.CFrame*CFrame.new(0,25,0),farming)task.wait(1)return"Waiting for "..name.." to spawn"end
return fight(m,true)or("Fighting "..name)
end
local function endObs(msg)
obs.done=true
if obs.toggle then obs.toggle:Set(false)end
return msg
end
local function buyKen()
local npc=findNpc("instinct","lord of destruction")
if npc then
if not goTo(npc)then return"Going to the Instinct Teacher"end
else
invoke("requestEntrance",Vector3.new(-7894.62,5547.14,-380.29))
task.wait(1)
end
local before=stat("Beli")or 0
local ok=invoke("KenTalk","Buy")
task.wait(1)
if ok and(stat("Beli")or before)<=before-KEN_PRICE then return endObs("You got Observation Haki. Back to normal")end
return endObs("Observation Haki was not sold. You may already own it, or a requirement is missing")
end
local function obsStep()
local p=progress()
if not p then return endObs("Could not read the Saber quest here")end
if p.KilledShanks then
obs.killed=true
if(stat("Beli")or 0)<KEN_PRICE then return"Saber Expert is done. Farming until you have 750000 Beli"end
return buyKen()
end
if p.UsedRelic then return hunt("Saber Expert")end
local plates=true
for i=1,5 do
if not(p.Plates and p.Plates[i])then plates=false end
end
local stage=not plates and"plates"or not p.UsedTorch and"torch"or not p.UsedCup and"cup"
or not p.TalkedSon and"son"or not p.KilledMob and"mob"or"relic"
if stage=="mob"then return hunt("Mob Leader")end
-- stop if the same step keeps failing, so farming is not stuck forever
if stage~=obs.last then obs.last,obs.tries=stage,0 end
obs.tries+=1
if obs.tries>6 then return endObs("Stuck on the Saber quest step: "..stage..". Do it by hand, then turn this on again")end
if stage=="plates"then
goTo(mapPart("Jungle"))
for i=1,5 do
local plate=mapPart("Jungle","QuestPlates","Plate"..i,"Button")
if plate then goTo(plate)end
invoke("ProQuestProgress","Plate",i)
task.wait(0.5)
end
elseif stage=="torch"then
goTo(mapPart("Jungle","Torch")or mapPart("Jungle"))
invoke("ProQuestProgress","GetTorch")
task.wait(0.5)
hold("Torch")
goTo(mapPart("Desert","Burn")or mapPart("Desert"))
invoke("ProQuestProgress","DestroyTorch")
elseif stage=="cup"then
goTo(mapPart("Desert","Cup")or mapPart("Desert"))
invoke("ProQuestProgress","GetCup")
task.wait(0.5)
local cup=hold("Cup")
if cup then invoke("ProQuestProgress","FillCup",cup)task.wait(0.5)end
goTo(findNpc("sick man"))
invoke("ProQuestProgress","SickMan")
elseif stage=="son"then
goTo(findNpc("rich man"))
invoke("ProQuestProgress","RichSon")
else
goTo(findNpc("rich man"))
invoke("ProQuestProgress","RichSon")
task.wait(0.5)
hold("Relic")
goTo(mapPart("Jungle","Final")or mapPart("Jungle"))
invoke("ProQuestProgress","PlaceRelic")
end
task.wait(1)
return"Saber quest: "..stage
end
-- Christmas event
local ELVES={"boxed snowman","present goon","runaway elf","evil elf","present thief"}
local visited,delivery={},{taken=false,batch=0,tries=0}
local skip=setmetatable({},{__mode="k"})
local gifts,scanned={},0
local function isElf(n)
n=n:lower()
for _,e in ipairs(ELVES)do
if n:find(e,1,true)then return true end
end
return false
end
local function mine(o)
for _,p in ipairs(Players:GetPlayers())do
if p.Character and o:IsDescendantOf(p.Character)then return true end
end
return o:IsDescendantOf(player)
end
-- every model or part in the world whose name has one of the words
local function search(words)
local found={}
for _,o in ipairs(workspace:GetDescendants())do
if o:IsA("Model")or o:IsA("BasePart")then
local n=o.Name:lower()
for _,w in ipairs(words)do
if n:find(w,1,true)then
local parent=o.Parent
-- keep the whole object, not each of its parts
if not(parent and parent:IsA("Model")and parent.Name:lower():find(w,1,true))and not mine(o)then
found[#found+1]=o
end
break
end
end
end
end
return found
end
local function nearest(list,done)
local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not root then return end
local best,dist
for _,o in ipairs(list)do
if o.Parent and not done[o]then
local d=(o:GetPivot().Position-root.Position).Magnitude
if not dist or d<dist then best,dist=o,d end
end
end
return best
end
local function marked(o)
for _,d in ipairs(o:GetDescendants())do
if(d:IsA("BillboardGui")or d:IsA("Beam")or d:IsA("Highlight")or d:IsA("ProximityPrompt"))and(not d:IsA("BillboardGui")or d.Enabled)then
return true
end
end
return false
end
-- do whatever this kind of spot needs: prompt, click, or touch
local function use(o)
local prompt=o:FindFirstChildWhichIsA("ProximityPrompt",true)
local click=o:FindFirstChildWhichIsA("ClickDetector",true)
local part=o:IsA("BasePart")and o or o:FindFirstChildWhichIsA("BasePart",true)
local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if prompt and fireproximityprompt then fireproximityprompt(prompt)
elseif click and fireclickdetector then fireclickdetector(click)
elseif part and root and firetouchinterest then
firetouchinterest(root,part,0)
task.wait(0.1)
firetouchinterest(root,part,1)
end
end
local function deliverStep()
local batch=math.floor(os.time()/1800)
if batch~=delivery.batch then
delivery.batch,delivery.taken,delivery.tries=batch,false,0
table.clear(visited)
end
local santa=findNpc("santa")
if not delivery.taken then
if not santa then return"Go to Christmas Island first (present icon on your compass)"end
if not goTo(santa)then return"Going to Santa"end
talk(santa)
task.wait(1)
press({"deliver"})
task.wait(1)
delivery.taken=true
return"Asked Santa for gifts"
end
local chimneys=search({"chimney"})
if#chimneys==0 then return"No chimneys found. Use Scan event objects and send the list"end
local active={}
for _,c in ipairs(chimneys)do
if marked(c)then active[#active+1]=c end
end
local target=nearest(#active>0 and active or chimneys,visited)
if not target then return"Delivery round done. Waiting for Santa's next batch"end
local top=target:GetPivot()
if not travel(CFrame.new(top.Position+Vector3.new(0,14,0)),farming)then return end
travel(CFrame.new(top.Position),farming)
use(target)
task.wait(1.5)
visited[target]=true
end
local humanoids=setmetatable({},{__mode="k"})
local function watch(o)if o:IsA("Humanoid")then humanoids[o]=true end end
for _,o in ipairs(workspace:GetDescendants())do watch(o)end
bind(workspace.DescendantAdded,watch)
local function closest(want,range)
local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not root then return end
local best,dist
for h in pairs(humanoids)do
local m=h.Parent
if m and m:IsA("Model")and h.Health>0 and h:IsDescendantOf(workspace)and not Players:GetPlayerFromCharacter(m)and want(m,h)then
local d=(m:GetPivot().Position-root.Position).Magnitude
if d<=range and(not dist or d<dist)then best,dist=m,d end
end
end
return best
end
local function giftMob()
return closest(function(m,h)return isElf(m.Name)or isElf(h.DisplayName)end,150)
end
local function box(o)
if o:IsA("BasePart")then return o.CFrame,o.Size end
return o:GetBoundingBox()
end
local function visible(o)
if o:IsA("BasePart")then return o.Transparency<1 end
for _,p in ipairs(o:GetDescendants())do
if p:IsA("BasePart")and p.Transparency<1 then return true end
end
return false
end
local function isGift(o)
if not o.Parent or o:FindFirstChildOfClass("Humanoid")or o:FindFirstAncestor("Enemies")or o:FindFirstAncestor("NPCs")then return false end
-- never a sack or present that is part of an NPC, or right beside one
local p=o
while p and p~=workspace do
if npcName(p.Name)or p:IsA("Model")and p:FindFirstChildOfClass("Humanoid")then return false end
p=p.Parent
end
local cf,size=box(o)
if nearNpc(cf.Position,15)then return false end
-- bigger than this is scenery or a folder of boxes, not one box
return size.Magnitude<=40 and visible(o)
end
-- spots where a "gift" never broke: decorations, not event boxes
local dead={}
local function isDead(pos)
for _,p in ipairs(dead)do
if(p-pos).Magnitude<=15 then return true end
end
return false
end
local function findGifts()
local found={}
local sleighs=search({"sleigh"})
local function decoration(o)
local pos=box(o).Position
for _,s in ipairs(sleighs)do
if o:IsDescendantOf(s)or(s:GetPivot().Position-pos).Magnitude<=20 then return true end
end
return false
end
for _,o in ipairs(workspace:GetDescendants())do
if(o:IsA("Model")or o:IsA("BasePart"))and not mine(o)then
local n=o.Name:lower()
if(n:find("gift",1,true)or n:find("present",1,true))and isGift(o)and not decoration(o)then
local p=o.Parent
local n2=p and p.Name:lower()or""
-- skip the pieces of a box that is already listed
if not(p and p:IsA("Model")and(n2:find("gift",1,true)or n2:find("present",1,true))and isGift(p))then
found[#found+1]=o
end
end
end
end
return found
end
local function smashStep()
local mob=giftMob()
if mob then return fight(mob,true)end
if os.clock()-scanned>5 then scanned,gifts=os.clock(),findGifts()end
-- a box that did not break gets another try after 30 seconds
for o,t in pairs(skip)do
if os.clock()-t>30 then skip[o]=nil end
end
local open={}
for _,o in ipairs(gifts)do
if o.Parent and not isDead(box(o).Position)then open[#open+1]=o end
end
local gift=nearest(open,skip)
if not gift then return"No gift box found. Waiting"end
local cf,size=box(gift)
local center=cf.Position
-- stand beside the box, facing it, so melee and sword swings reach
local spot=center+Vector3.new(0,0,math.max(size.X,size.Z)/2+2)
if not travel(CFrame.new(spot),farming)then return end
local part=gift:IsA("BasePart")and gift or gift:FindFirstChildWhichIsA("BasePart",true)
local started=os.clock()
local due,before=started,landed
while part and gift.Parent and event.smash and farming()and not giftMob()and visible(gift)and os.clock()-started<6 do
local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local tool=equip()
if not root then return end
if not tool then return"No "..weapon.." found in your backpack"end
root.CFrame=CFrame.lookAt(spot,center)
root.AssemblyLinearVelocity=Vector3.zero
strike(tool,{{gift,part}})
realClick(tool)
due=pace(due)
end
-- give the mobs a moment to spawn before moving to the next gift
local waited=os.clock()
while event.smash and farming()and not giftMob()and os.clock()-waited<1.5 do task.wait(0.1)end
skip[gift]=os.clock()
if event.smash and not giftMob()and gift.Parent and visible(gift)then
if farming()and landed-before>=5 then
dead[#dead+1]=center
return"Ignoring a decoration that does not break: "..gift:GetFullName()
end
end
local other=event.smash and not giftMob()and closest(function(m)return not m:FindFirstAncestor("NPCs")end,30)
if other then return"Not a listed Christmas mob: "..other.Name end
end
-- Auto Level moves on to the next sea by itself once the game allows it
local NEXT_SEA={
{level=700,remote="TravelDressrosa",need="finish the Ice Admiral quest (start at the Military Detective)"},
{level=1500,remote="TravelZou",need="finish Bartilo's quest, Don Swan and the rip_indra fight"}}
local seaTry,seaTold=0,false
local function nextSea()
local goal=NEXT_SEA[sea]
if not goal or(stat("Level")or 0)<goal.level or os.clock()<seaTry then return end
seaTry=os.clock()+120
-- the game refuses this until the requirements are done
invoke(goal.remote)
task.wait(10)
if not seaTold then
seaTold=true
return"Sea "..(sea+1).." is not open yet: "..goal.need..". Auto Level keeps going and will try again"
end
end
local function step()
if obsActive()then return obsStep()end
if event.deliver then return deliverStep()end
if event.smash then return smashStep()end
local want
if mode.level then
local msg=nextSea()
if msg then return msg end
local q=bestQuest()
if not q then return"No quest found for your level on this sea"end
if not questActive(q)then
local cf=giver(q.req)
if cf and not travel(cf,farming)then return end
takeQuest(q)
end
want=function(n)return n==q.enemy end
elseif mode.picked then
if not next(chosen)then return"Turn on at least one enemy"end
want=function(n)return chosen[n]==true end
else
want=function(n)return here[n]==true end
end
local m=findEnemy(want)
if not m then return"Waiting for enemies to spawn"end
if m:IsA("BasePart")then travel(m.CFrame*CFrame.new(0,25,0),farming)task.wait(1)return end
return fight(m)
end
local FT=T.Farm
FT:CreateSection("Auto Farm")
FT:CreateParagraph({Title="Current sea",Content=sea and("Sea "..sea)or"Not detected"})
FT:CreateToggle({Name="Auto Farm Nearest",CurrentValue=false,Callback=function(v)mode.near=v end})
FT:CreateToggle({Name="Auto Level",CurrentValue=false,Callback=function(v)mode.level=v end})
FT:CreateToggle({Name="Farm Selected Enemies",CurrentValue=false,Callback=function(v)mode.picked=v end})
FT:CreateSection("Enemies"..(sea and(" (Sea "..sea..")")or""))
local LEVELS={
"5,14,20,35,45,60,75,90,105,120,150,175,190,210,250,275,300,325,375,400,450,475,525,550,625,650",
"700,725,775,800,875,900,950,975,1000,1050,1100,1125,1175,1200,1250,1275,1300,1325,1350,1375,1425,1450",
"1500,1525,1575,1600,1625,1650,1700,1725,1775,1800,1825,1850,1900,1925,1975,2000,2025,2050,2075,2100,2125,2150,2200,2225,2250,2275,2300,2325,2350,2375,2400,2425,2450,2475,2500,2525"}
local levels,options=(LEVELS[sea]or""):gmatch("%d+"),{}
for _,n in ipairs(names)do
options[#options+1]={Value=n,Text="Lv. "..(levels()or"?").."  "..n}
end
FT:CreateMultiSearch({Name="Enemy list",Options=options,Callback=function(n,v)chosen[n]=v or nil end})
FT:CreateSection("Attack")
FT:CreateDropdown({Name="Weapon",Options={"Melee","Sword"},CurrentOption={"Melee"},Callback=function(v)weapon=v[1]end})
local slight,plus
slight=FT:CreateToggle({Name="Slightly faster attack",CurrentValue=false,Callback=function(v)
fast=v
if v and plus.CurrentValue then plus:Set(false)end
end})
plus=FT:CreateToggle({Name="Slightly+ faster attack",CurrentValue=false,Callback=function(v)
faster=v
if v and slight.CurrentValue then slight:Set(false)end
end})
FT:CreateSlider({Name="Farm height (higher = safer)",Range={8,40},Increment=1,CurrentValue=15,Callback=function(v)height=v end})
FT:CreateSection("Bring Enemies")
FT:CreateToggle({Name="Bring Enemies",CurrentValue=false,Callback=function(v)bring=v end})
FT:CreateSlider({Name="Bring range",Range={20,300},Increment=10,CurrentValue=60,Callback=function(v)bringRange=v end})
FT:CreateSlider({Name="Extra enemies to bring",Range={1,8},Increment=1,CurrentValue=3,Callback=function(v)bringCount=v end})
task.spawn(function()
local last
while RUN.on do
if farming()then
local ok,msg=pcall(step)
if msg and msg~=last then
last=msg
Rayfield:Notify({Title="Auto Farm",Content=tostring(msg),Duration=6})
end
end
task.wait(0.3)
end
end)
do
local STATS={"Melee","Defense","Sword","Gun","Fruit"}
local picked,auto={},false
-- split the unused stat points evenly between the ticked stats
local function addPoints()
local data=player:FindFirstChild("Data")
local points=data and data:FindFirstChild("Points")
if not points then return"Could not read your stat points"end
local list={}
for _,n in ipairs(STATS)do
if picked[n]then list[#list+1]=n end
end
if#list==0 then return"Tick at least one stat"end
local left=points.Value
if left<1 then return"No stat points to add"end
for i,n in ipairs(list)do
local share=math.ceil(left/(#list-i+1))
if share<1 then break end
local ok=invoke("AddPoint",n=="Fruit"and"Demon Fruit"or n,share)
if not ok then return"Could not add points here"end
left-=share
end
end
local options={}
for _,n in ipairs(STATS)do options[#options+1]={Value=n,Text=n}end
T.Player:CreateSection("Stats")
T.Player:CreateMultiSearch({Name="Stats to upgrade",Placeholder="Search: melee, sword",Options=options,Callback=function(n,v)picked[n]=v or nil end})
T.Player:CreateToggle({Name="Auto add stat points",CurrentValue=false,Callback=function(v)auto=v end})
T.Player:CreateButton({Name="Add points now",Callback=function()
Rayfield:Notify({Title="Stats",Content=addPoints()or"Stat points added",Duration=5})
end})
task.spawn(function()
local last
while RUN.on do
if auto then
local msg=addPoints()
if msg and msg~=last and msg~="No stat points to add"then
Rayfield:Notify({Title="Stats",Content=msg,Duration=5})
end
last=msg
end
task.wait(1)
end
end)
end
do
local Tags=game:GetService("CollectionService")
local ABILITIES={
{name="Aura (Haki)",price=25000,level=0,tag="Buso",args={"BuyHaki","Buso"}},
{name="Sky Jump",price=10000,level=0,tag="Geppo",args={"BuyHaki","Geppo"}},
{name="Flash Step",price=100000,level=0,tag="Soru",args={"BuyHaki","Soru"}},
}
local function stat(name)
local data=player:FindFirstChild("Data")
local v=data and data:FindFirstChild(name)
return v and v.Value
end
local function owned(a)
return a.done or(a.tag~=nil and player.Character~=nil and Tags:HasTag(player.Character,a.tag))
end
local function try(a)
if owned(a)then return"You already have "..a.name end
local beli,level=stat("Beli"),stat("Level")
if not(beli and level)then return"Could not read your level and Beli"end
if level<a.level then return a.name.." needs level "..a.level end
if beli<a.price then return a.name.." needs "..a.price.." Beli"end
local ok=invoke(unpack(a.args))
if not ok then return"Could not buy "..a.name.." here"end
task.wait(1)
-- only count it as bought if the game actually took the money or gave the ability
if(stat("Beli")or beli)<=beli-a.price then a.done=true end
if owned(a)then return"You got "..a.name end
return a.name.." was not given. Check: "..(a.note or"that you meet its requirements")
end
T.Shop:CreateSection("Abilities")
for _,a in ipairs(ABILITIES)do
T.Shop:CreateToggle({Name="Auto get "..a.name,CurrentValue=false,Callback=function(v)a.auto=v a.last=nil end})
end
do
local buso,ken=true,true
T.Farm:CreateSection("Auto Haki")
T.Farm:CreateToggle({Name="Auto use Aura (Haki)",CurrentValue=true,Callback=function(v)buso=v end})
T.Farm:CreateToggle({Name="Auto use Observation",CurrentValue=true,Callback=function(v)ken=v end})
task.spawn(function()
while RUN.on do
local char=player.Character
local h=char and char:FindFirstChildOfClass("Humanoid")
if h and h.Health>0 then
-- "Buso" switches the aura, so only send it while the aura is off
if buso and not char:FindFirstChild("HasBuso")then invoke("Buso")end
if ken then
local rem=RS:FindFirstChild("Remotes")
local comm=rem and rem:FindFirstChild("CommE")
if comm then pcall(comm.FireServer,comm,"Ken",true)end
end
end
task.wait(3)
end
end)
end
local warned=false
obs.toggle=T.Shop:CreateToggle({Name="Auto get Observation Haki",CurrentValue=false,Callback=function(v)
obs.on=v
if not v then return end
obs.done,obs.tries,obs.last,warned=false,0,nil,false
if sea~=1 then
Rayfield:Notify({Title="Observation",Content="The Saber quest is in the First Sea",Duration=6})
end
end})
task.spawn(function()
while RUN.on do
if obs.on and not warned and(stat("Level")or 0)<300 then
warned=true
Rayfield:Notify({Title="Observation",Content="Waiting until you reach level 300",Duration=6})
end
for _,a in ipairs(ABILITIES)do
if a.auto and not owned(a)and os.clock()>=(a.again or 0)then
local msg=try(a)
a.again=os.clock()+15
if msg~=a.last then
a.last=msg
Rayfield:Notify({Title="Abilities",Content=msg,Duration=6})
end
end
end
task.wait(2)
end
end)
end
do
local function item(name,price,...)return{name=name,price=price,args={...}}end
local function weapon(name,price)return item(name,price,"BuyItem",name)end
local SHOP={
{
{"Swords",{weapon("Katana","1,000"),weapon("Cutlass","1,000"),weapon("Dual Katana","12,000"),weapon("Iron Mace","25,000"),
weapon("Triple Katana","60,000"),weapon("Pipe","100,000"),weapon("Dual-Headed Blade","400,000"),weapon("Soul Cane","750,000"),weapon("Bisento","1,000,000+")}},
{"Guns",{weapon("Slingshot","5,000"),weapon("Musket","8,000"),weapon("Flintlock","10,500"),weapon("Refined Slingshot","30,000"),
weapon("Refined Flintlock","65,000"),weapon("Cannon","100,000")}},
{"Fighting styles",{item("Black Leg","150,000","BuyBlackLeg"),item("Electro","500,000","BuyElectro"),item("Fishman Karate","750,000","BuyFishmanKarate")}},
{"Accessories",{weapon("Black Cape","50,000"),weapon("Swordsman Hat","150,000"),weapon("Tomoe Ring","500,000")}},
},
{
{"Swords",{item("Legendary sword 1","2,000,000","LegendarySwordDealer","1"),item("Legendary sword 2","2,000,000","LegendarySwordDealer","2"),
item("Legendary sword 3","2,000,000","LegendarySwordDealer","3")}},
{"Fighting styles",{item("Superhuman","3,000,000","BuySuperhuman"),item("Death Step","Beli + Fragments","BuyDeathStep"),
item("Sharkman Karate","Beli + Fragments","BuySharkmanKarate"),item("Dragon Claw","Fragments","BlackbeardReward","DragonClaw","2")}},
{"Extras",{item("Random Aura color","Fragments","ColorsDealer","2")}},
},
{
{"Fighting styles",{item("Electric Claw","Beli + Fragments","BuyElectricClaw"),item("Dragon Talon","Beli + Fragments","BuyDragonTalon"),
item("Godhuman","Beli + Fragments","BuyGodhuman")}},
{"Extras",{item("Random Aura color","Fragments","ColorsDealer","2")}},
},
}
local function buy(it)
local beli,frags=stat("Beli"),stat("Fragments")
local ok=invoke(unpack(it.args))
if not ok then return"Could not reach the shop here"end
task.wait(1)
if stat("Beli")~=beli or stat("Fragments")~=frags then return"Bought "..it.name end
return"Nothing was spent. You may own it already, not meet its requirements, or it is not on sale"
end
for s=1,3 do
if not sea or sea==s then
for _,group in ipairs(SHOP[s])do
T.Shop:CreateSection(group[1].." (Sea "..s..")")
for _,it in ipairs(group[2])do
T.Shop:CreateButton({Name=it.name.." - "..it.price,Callback=function()
Rayfield:Notify({Title="Shop",Content=buy(it),Duration=5})
end})
end
end
end
end
end
do
local START,STOP,EVERY=1798606800,1799038800,14400 -- 30 Dec 05:00 UTC to 4 Jan 05:00 UTC
local alert=true
local function nextDrop(now)
local t=START+math.max(0,math.floor((now-START)/EVERY)+1)*EVERY
if now<START then t=START end
if t<STOP then return t end
end
local function info()
local now=os.time()
local t=nextDrop(now)
if not t then return"No more present drops. The event is ending or over",nil end
local left=t-now
return string.format("In %dh %02dm %02ds, at %s Philippine time",left//3600,left%3600//60,left%60,os.date("!%b %d %I:%M %p",t+8*3600)),left
end
local ET=T.Events
ET:CreateSection("Christmas Presents")
local label=ET:CreateParagraph({Title="Next present drop",Content=(info())})
ET:CreateToggle({Name="Alert 5 and 1 min before",CurrentValue=true,Callback=function(v)alert=v end})
ET:CreateSection("Christmas Tasks")
local deliver,smash
deliver=ET:CreateToggle({Name="Auto Deliver gifts",CurrentValue=false,Callback=function(v)
event.deliver=v
if v then
delivery.batch=0
if smash.CurrentValue then smash:Set(false)end
end
end})
smash=ET:CreateToggle({Name="Auto break gifts + elves",CurrentValue=false,Callback=function(v)
event.smash=v
if v then
table.clear(skip)
table.clear(dead)
if deliver.CurrentValue then deliver:Set(false)end
end
end})
ET:CreateButton({Name="Scan event objects",Callback=function()
local lines={}
for _,o in ipairs(search({"chimney","gift","present","santa","elf","christmas"}))do
lines[#lines+1]=o:GetFullName()
if#lines>=200 then break end
end
local text=table.concat(lines,"\n")
if setclipboard then setclipboard(text)end
print(text)
Rayfield:Notify({Title="Scan",Content=#lines.." objects found. List "..(setclipboard and"copied"or"printed to console"),Duration=6})
end})
task.spawn(function()
local warnedFor={}
while RUN.on do
local text,left=info()
if label then label:Set(text)end
if alert and left then
for _,mark in ipairs({300,60})do
local key=nextDrop(os.time())..":"..mark
if left<=mark and left>mark-30 and not warnedFor[key]then
warnedFor[key]=true
Rayfield:Notify({Title="Christmas present",Content="Drops in "..(mark//60).." min at the big tree on Christmas Island",Duration=10})
end
end
end
task.wait(1)
end
end)
end
end)()
X.C.buildTab(Window,ICON)
env.__CapriStop=function()
RUN.on=false
for _,c in ipairs(conns)do pcall(function()c:Disconnect()end)end
pcall(function()if X.C.U and X.C.U.gui then X.C.U.gui:Destroy()end end)
pcall(function()espContainer.Parent:FindFirstChild("CapriScene"):Destroy()end)
pcall(function()espContainer:Destroy()end)
pcall(function()Rayfield:Destroy()end)
end
do
local VT=T.Settings
VT:CreateSection("Visuals")
local saved={}
local function set(obj,prop,val)
saved[obj]=saved[obj]or{}
if saved[obj][prop]==nil then saved[obj][prop]=obj[prop]end
if obj[prop]~=val then obj[prop]=val end
end
local function restore(props)
for obj,list in pairs(saved)do
for _,p in ipairs(props)do
if list[p]~=nil then pcall(function()obj[p]=list[p]end)list[p]=nil end
end
end
end
local bright,noFog=false,false
local BRIGHT={"Brightness","ClockTime","GlobalShadows","Ambient","OutdoorAmbient"}
local FOG={"FogStart","FogEnd","Density","Haze"}
local function light()
if bright then
set(Lighting,"Brightness",2)
set(Lighting,"ClockTime",14)
set(Lighting,"GlobalShadows",false)
set(Lighting,"Ambient",Color3.fromRGB(178,178,178))
set(Lighting,"OutdoorAmbient",Color3.fromRGB(178,178,178))
end
end
local function apply()
light()
if noFog then
set(Lighting,"FogStart",100000)
set(Lighting,"FogEnd",100000)
for _,a in ipairs(Lighting:GetDescendants())do
if a:IsA("Atmosphere")then set(a,"Density",0)set(a,"Haze",0)end
end
end
end
VT:CreateToggle({Name="Full Brightness",CurrentValue=false,Callback=function(v)
bright=v
if v then apply()else restore(BRIGHT)end
end})
VT:CreateToggle({Name="Remove Fog",CurrentValue=false,Callback=function(v)
noFog=v
if v then apply()else restore(FOG)end
end})
-- the day/night cycle keeps writing these, so put them back at once
local holding=false
local function hold()
if holding then return end
holding=true
pcall(light)
holding=false
end
for _,p in ipairs(BRIGHT)do bind(Lighting:GetPropertyChangedSignal(p),hold)end
bind(RunService.RenderStepped,hold)
local last=0
bind(RunService.Heartbeat,function()
if os.clock()-last<0.5 then return end
last=os.clock()
pcall(apply)
end)
local oldStop=env.__CapriStop
env.__CapriStop=function()
bright,noFog=false,false
restore(BRIGHT)
restore(FOG)
oldStop()
end
end
do
local PT=T.Player
PT:CreateSection("Movement")
local speedOn,jumpOn=false,false
local speed,jump=16,50
local saved=setmetatable({},{__mode="k"})
local function set(h,p,v)
saved[h]=saved[h]or{}
if saved[h][p]==nil then saved[h][p]=h[p]end
if h[p]~=v then h[p]=v end
end
local function restore(p)
for h,list in pairs(saved)do
if list[p]~=nil then pcall(function()h[p]=list[p]end)list[p]=nil end
end
end
local function apply()
local h=hum()
if not h then return end
if speedOn then set(h,"WalkSpeed",speed)end
if jumpOn then
if h.UseJumpPower then
set(h,"JumpPower",jump)
else
set(h,"JumpHeight",jump*jump/(2*workspace.Gravity))
end
end
end
local function restoreJump()restore("JumpPower")restore("JumpHeight")end
PT:CreateToggle({Name="Custom walkspeed",CurrentValue=false,Callback=function(v)
speedOn=v
if v then pcall(apply)else restore("WalkSpeed")end
end})
PT:CreateSlider({Name="Walkspeed",Range={16,200},Increment=1,CurrentValue=16,Callback=function(v)speed=v pcall(apply)end})
PT:CreateToggle({Name="Custom jump power",CurrentValue=false,Callback=function(v)
jumpOn=v
if v then pcall(apply)else restoreJump()end
end})
PT:CreateSlider({Name="Jump power",Range={50,300},Increment=5,CurrentValue=50,Callback=function(v)jump=v pcall(apply)end})
bind(RunService.Heartbeat,function()pcall(apply)end)
local waterOn,infJump,pad=false,false,nil
local level
local function dropPad()if pad then pad:Destroy()pad=nil end end
bind(RunService.Heartbeat,function()
if not waterOn then return end
local ch=player.Character
local root=ch and ch:FindFirstChild("HumanoidRootPart")
local h=hum()
if not(root and h and h.Health>0)then dropPad()return end
local swimming=h:GetState()==Enum.HumanoidStateType.Swimming
if swimming then
-- swimming shows where the surface really is
local found=root.Position.Y+1.5
if not level or found>level or level-found>30 then level=found end
elseif not level then
local rp=RaycastParams.new()
rp.FilterType=Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances={ch}
rp.IgnoreWater=false
local hit=workspace:Raycast(root.Position,Vector3.new(0,-60,0),rp)
if hit and(hit.Material==Enum.Material.Water or hit.Instance.Name:lower():find("water"))then level=hit.Position.Y end
end
if not level then return end
if not(pad and pad.Parent)then
pad=Instance.new("Part")
pad.Name,pad.Anchored,pad.Transparency,pad.Size="CapriWaterPad",true,1,Vector3.new(30,1,30)
pad.Parent=workspace
end
pad.CFrame=CFrame.new(root.Position.X,level-0.5,root.Position.Z)
if swimming then
root.CFrame=root.CFrame+Vector3.new(0,level+3.5-root.Position.Y,0)
root.AssemblyLinearVelocity=Vector3.zero
h:ChangeState(Enum.HumanoidStateType.Running)
end
end)
bind(UIS.JumpRequest,function()
local h=hum()
if infJump and h and h.Health>0 then h:ChangeState(Enum.HumanoidStateType.Jumping)end
end)
PT:CreateToggle({Name="Walk on water",CurrentValue=false,Callback=function(v)
waterOn=v
if not v then dropPad()level=nil end
end})
PT:CreateToggle({Name="Infinite jump",CurrentValue=false,Callback=function(v)infJump=v end})
do
local on,trigger,maxDist=false,40,150
local recover,speed,height,mode,warnOn=20,80,50,"Away and up",true
local fleeing,threats,last=false,{},0
local function scan()
local me=player.Character
local found={}
local function add(m)
if m==me or not m:IsA("Model")then return end
local h=m:FindFirstChildOfClass("Humanoid")
local r=m:FindFirstChild("HumanoidRootPart")
if not(h and r and h.Health>0)then return end
local pl=Players:GetPlayerFromCharacter(m)
if pl and player.Team and pl.Team==player.Team then return end
found[r]=true
end
for _,m in ipairs(workspace:GetChildren())do add(m)end
for _,n in ipairs({"Enemies","Characters","Mobs","NPCs"})do
local f=workspace:FindFirstChild(n)
if f then for _,m in ipairs(f:GetChildren())do add(m)end end
end
threats=found
end
bind(RunService.Heartbeat,function(dt)
if not on then fleeing=false return end
local h=hum()
local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not(h and root and h.Health>0 and h.MaxHealth>0)then fleeing=false return end
local hp=h.Health/h.MaxHealth*100
if hp<=trigger then
if not fleeing and warnOn then X.C.say("HP's low, choom! Backing you off!","worried",4)end
fleeing=true
elseif hp>=math.min(trigger+recover,99)then
fleeing=false
end
if not fleeing then return end
if os.clock()-last>0.3 then last=os.clock()scan()end
local near,best=nil,math.huge
for r in pairs(threats)do
if r.Parent then
local d=(r.Position-root.Position).Magnitude
if d<best then near,best=r,d end
end
end
local missing=1-math.clamp(hp/100,0,1)
local safe=40+(maxDist-40)*missing
if not near or best>=safe then return end
local away=(root.Position-near.Position)*Vector3.new(1,0,1)
away=away.Magnitude>0.1 and away.Unit or-root.CFrame.LookVector
local up=Vector3.new(0,height/100,0)
local dir=(away+up).Unit
if mode=="Away only"then dir=away elseif mode=="Up only"then dir=Vector3.new(0,1,0)end
local step=math.min((speed+speed*1.5*missing)*dt,safe-best)
root.CFrame=root.CFrame+dir*step
root.AssemblyLinearVelocity=Vector3.zero
end)
PT:CreateSection("Safety")
PT:CreateToggle({Name="Retreat when low HP",CurrentValue=false,Callback=function(v)on=v end})
PT:CreateSlider({Name="Retreat below HP",Range={10,90},Increment=5,Suffix="%",CurrentValue=40,Callback=function(v)trigger=v end})
PT:CreateDropdown({Name="Escape direction",Options={"Away and up","Away only","Up only"},CurrentOption={mode},Callback=function(v)mode=v[1]end})
PT:CreateSlider({Name="Escape speed",Range={20,200},Increment=10,CurrentValue=speed,Callback=function(v)speed=v end})
PT:CreateSlider({Name="Lift amount",Range={0,150},Increment=10,Suffix="%",CurrentValue=height,Callback=function(v)height=v end})
PT:CreateSlider({Name="Stop after healing",Range={5,50},Increment=5,Suffix="%",CurrentValue=recover,Callback=function(v)recover=v end})
PT:CreateToggle({Name="Capri low HP warning",CurrentValue=true,Callback=function(v)warnOn=v end})
PT:CreateSlider({Name="Max safe distance",Range={60,300},Increment=10,Suffix=" studs",CurrentValue=150,Callback=function(v)maxDist=v end})
end
local oldStop=env.__CapriStop
env.__CapriStop=function()
speedOn,jumpOn,waterOn,infJump=false,false,false,false
dropPad()
env.CapriPauseFarm=false
restore("WalkSpeed")
restoreJump()
oldStop()
end
end
do
local ST=T.Settings
local FILE="capri_hub.lua"
local function note(msg)Rayfield:Notify({Title="Settings",Content=msg,Duration=6})end
local autoExec,antiAfk=env.__CapriAutoExec==true,false
local queue=queue_on_teleport or(syn and syn.queue_on_teleport)or(fluxus and fluxus.queue_on_teleport)
ST:CreateSection("Utility")
ST:CreateToggle({Name="Auto execute after teleport",CurrentValue=autoExec,Callback=function(v)
autoExec,env.__CapriAutoExec=v,v
if v and not(queue and isfile and isfile(FILE))then
note("Needs queue_on_teleport support, and this script saved as "..FILE.." in your executor's workspace folder.")
end
end})
bind(player.OnTeleport,function(state)
if autoExec and queue and state==Enum.TeleportState.Started then
queue('(getgenv and getgenv() or _G).__CapriAutoExec=true loadstring(readfile("'..FILE..'"))()')
end
end)
ST:CreateToggle({Name="Anti AFK",CurrentValue=false,Callback=function(v)antiAfk=v end})
bind(player.Idled,function()
if not antiAfk then return end
pcall(function()
local vu=game:GetService("VirtualUser")
vu:CaptureController()
vu:ClickButton2(Vector2.new())
end)
end)
ST:CreateSection("Server")
ST:CreateButton({Name="Rejoin",Callback=function()
local ok=pcall(function()TeleportService:TeleportToPlaceInstance(game.PlaceId,game.JobId,player)end)
if not ok then note("Rejoin failed.")end
end})
ST:CreateButton({Name="Hop server",Callback=function()
local body=fetch("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?limit=100")
local ok,data=pcall(function()return HttpService:JSONDecode(body)end)
local list={}
if ok and data and data.data then
for _,sv in ipairs(data.data)do
if sv.id~=game.JobId and sv.playing<sv.maxPlayers then list[#list+1]=sv.id end
end
end
if #list==0 then note("No other open server found. Try again shortly.")return end
pcall(function()TeleportService:TeleportToPlaceInstance(game.PlaceId,list[math.random(#list)],player)end)
end})
end
do
local ST=T.Settings
local C=X.C
local auto,busy=true,false
local function newer(a,b)
local x,y=a:gmatch("%d+"),b:gmatch("%d+")
while true do
local m,n=x(),y()
if not m and not n then return false end
m,n=tonumber(m)or 0,tonumber(n)or 0
if m~=n then return m>n end
end
end
local function note(msg)Rayfield:Notify({Title="Updates",Content=msg,Duration=6})end
local function tween(o,t,p)game:GetService("TweenService"):Create(o,TweenInfo.new(t,Enum.EasingStyle.Quad),p):Play()end
local function scene(ver)
local gui=Instance.new("ScreenGui")
gui.Name,gui.DisplayOrder,gui.IgnoreGuiInset,gui.ResetOnSpawn="CapriUpdate",100,true,false
gui.Parent=espContainer.Parent
local bg=Instance.new("Frame")
bg.Size,bg.BackgroundColor3,bg.BackgroundTransparency,bg.BorderSizePixel=UDim2.fromScale(1,1),Color3.fromRGB(10,8,18),1,0
bg.Parent=gui
local function label(y,size,col,text)
local l=Instance.new("TextLabel")
l.BackgroundTransparency,l.Font,l.TextSize,l.TextColor3,l.Text=1,Enum.Font.Arcade,size,col,text
l.Position,l.Size=UDim2.fromScale(0,y),UDim2.new(1,0,0,size+10)
l.Parent=bg
return l
end
tween(bg,0.5,{BackgroundTransparency=0})
task.wait(0.6)
local title=label(0.38,34,Color3.fromRGB(70,255,130),"")
for i=1,#"NEW PATCH DETECTED" do
title.Text=("NEW PATCH DETECTED"):sub(1,i)
task.wait(0.04)
end
label(0.47,20,Color3.fromRGB(240,240,245),"v"..CAPRI_VERSION.."  >  v"..ver)
local back=Instance.new("Frame")
back.AnchorPoint,back.Position,back.Size=Vector2.new(0.5,0),UDim2.fromScale(0.5,0.57),UDim2.new(0.5,0,0,10)
back.BackgroundColor3,back.BorderSizePixel=Color3.fromRGB(40,36,56),0
back.Parent=bg
local bar=Instance.new("Frame")
bar.Size,bar.BackgroundColor3,bar.BorderSizePixel=UDim2.fromScale(0,1),Color3.fromRGB(235,40,115),0
bar.Parent=back
tween(bar,1.8,{Size=UDim2.fromScale(1,1)})
task.wait(2.1)
return gui
end
local function check(manual)
if busy then return end
if VERSION_URL=="" or SCRIPT_URL=="" then
if manual then note("Set VERSION_URL and SCRIPT_URL at the top of the script first.")end
return
end
busy=true
local ver=((fetch(VERSION_URL.."?t="..os.time()) or fetch(VERSION_URL))or""):match("^%s*v?([%d%.]+)%s*$")
if ver and newer(ver,CAPRI_VERSION)then
local src=(fetch(SCRIPT_URL.."?t="..os.time()) or fetch(SCRIPT_URL))
local fn=src and loadstring(src)
if fn then
while RUN.on and(C.playing or C.mini or C.searching)do task.wait(2)end
if not RUN.on then return end
C.say("Choom! I sniffed out a fresh patch, v"..ver..". Hold tight, I'm slipping into it!","excited",4)
task.wait(1.5)
if not RUN.on then return end
Window:Save()
local gui=scene(ver)
env.__CapriUpdateGui=gui
env.__CapriUpdatedTo=ver
pcall(function()if writefile then writefile("capri_hub.lua",src)end end)
task.delay(25,function()pcall(function()gui:Destroy()end)end)
task.spawn(function()
local ok,err=pcall(fn)
if not ok then warn("[Capri] update: "..tostring(err))pcall(function()gui:Destroy()end)end
end)
return
elseif manual then note("Found v"..ver..", but it could not be downloaded or loaded.")
end
elseif manual then note(ver and("GitHub has v"..ver..", you have v"..CAPRI_VERSION..". No newer patch.")or"Could not read the version file.")
end
busy=false
end
ST:CreateSection("Updates (v"..CAPRI_VERSION..")")
ST:CreateToggle({Name="Auto update",CurrentValue=true,Callback=function(v)auto=v end})
ST:CreateButton({Name="Check for updates",Callback=function()task.spawn(check,true)end})
task.spawn(function()
task.wait(1)
local gui=env.__CapriUpdateGui
if gui then
env.__CapriUpdateGui=nil
pcall(function()
for _,o in ipairs(gui:GetDescendants())do
if o:IsA("GuiObject")then tween(o,0.7,{BackgroundTransparency=1})end
if o:IsA("TextLabel")then tween(o,0.7,{TextTransparency=1})end
end
end)
task.wait(0.8)
pcall(function()gui:Destroy()end)
C.say("Patch installed! v"..CAPRI_VERSION..", fresh chrome and everything.","proud",6)
end
while RUN.on do
if auto and not pcall(check,false)then busy=false end
task.wait(30)
end
end)
end
Window:Appearance(T.Settings)
Window:Remember()
end

local ok,err=xpcall(main,debug.traceback)
if not ok then
warn("[Capri] " .. tostring(err))
toast("Capri error",tostring(err))
end
