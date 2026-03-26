--// AIMBOT UI + 軽量化 + FPS 完全版

if not game:IsLoaded() then game.Loaded:Wait() end

local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local runService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local lighting = game:GetService("Lighting")

-- 軽量化
pcall(function()
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

lighting.GlobalShadows = false
lighting.FogEnd = 9e9
lighting.Brightness = 0

for _,v in pairs(lighting:GetChildren()) do
    if v:IsA("PostEffect") then v:Destroy() end
end

local function optimize(v)
    if v:IsA("Decal") or v:IsA("Texture") then v:Destroy() end
    if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Explosion")
    or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") or v:IsA("Beam") then
        v:Destroy()
    end
    if v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
        v:Destroy()
    end
    if v:IsA("SpecialMesh") then v.TextureId = "" end
    if v:IsA("BasePart") then
        v.Material = Enum.Material.SmoothPlastic
        v.Reflectance = 0
        v.CastShadow = false
    end
end

for _,v in pairs(workspace:GetDescendants()) do optimize(v) end
workspace.DescendantAdded:Connect(optimize)

-- FPS
local gui = Instance.new("ScreenGui", game.CoreGui)

local fpsLabel = Instance.new("TextLabel", gui)
fpsLabel.Size = UDim2.new(0,90,0,25)
fpsLabel.Position = UDim2.new(1,-100,0,10)
fpsLabel.BackgroundTransparency = 1
fpsLabel.TextStrokeTransparency = 0
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextScaled = true

local frames = 0
local lastTime = tick()

runService.RenderStepped:Connect(function()
    frames += 1
    if tick() - lastTime >= 1 then
        fpsLabel.Text = "FPS: "..frames
        fpsLabel.TextColor3 = frames >= 60 and Color3.fromRGB(255,120,180)
        or frames >= 30 and Color3.fromRGB(255,180,200)
        or Color3.fromRGB(255,80,120)
        frames = 0
        lastTime = tick()
    end
end)

-- 設定
local aimEnabled=false
local headMode=false
local visCheck=true
local targetLock=true
local showCircle=true
local showDist=true
local strength=0.2
local fovSize=180

-- UI
local PINK=Color3.fromRGB(255,120,180)
local DARK=Color3.fromRGB(25,25,25)
local DARK2=Color3.fromRGB(40,40,40)

local openBtn=Instance.new("TextButton",gui)
openBtn.Size=UDim2.new(0,26,0,26)
openBtn.Position=UDim2.new(0,10,0,40)
openBtn.BackgroundColor3=PINK
openBtn.Text=""
Instance.new("UICorner",openBtn).CornerRadius=UDim.new(1,0)

local frame=Instance.new("Frame",gui)
frame.Size=UDim2.new(0,210,0,300)
frame.Position=openBtn.Position
frame.BackgroundColor3=DARK
frame.BackgroundTransparency=0.15
frame.Visible=false
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,12)

local title=Instance.new("TextLabel",frame)
title.Size=UDim2.new(1,0,0,30)
title.Text="AIMBOT"
title.TextColor3=PINK
title.Font=Enum.Font.GothamBold
title.TextScaled=true
title.BackgroundTransparency=1

local closeBtn=Instance.new("TextButton",frame)
closeBtn.Size=UDim2.new(0,25,0,25)
closeBtn.Position=UDim2.new(1,-30,0,3)
closeBtn.Text="X"
closeBtn.BackgroundColor3=PINK
Instance.new("UICorner",closeBtn).CornerRadius=UDim.new(1,0)

local container=Instance.new("Frame",frame)
container.Size=UDim2.new(1,-10,1,-40)
container.Position=UDim2.new(0,5,0,35)
container.BackgroundTransparency=1

local layout=Instance.new("UIListLayout",container)
layout.Padding=UDim.new(0,6)

local function toggle(name,default,cb)
    local state=default
    local b=Instance.new("TextButton",container)
    b.Size=UDim2.new(1,0,0,28)
    b.BackgroundColor3=state and PINK or DARK2
    b.Text=name..": "..(state and "ON" or "OFF")
    b.TextColor3=Color3.new(1,1,1)
    b.TextScaled=true
    b.Font=Enum.Font.Gotham
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)

    b.MouseButton1Click:Connect(function()
        state=not state
        b.Text=name..": "..(state and "ON" or "OFF")
        b.BackgroundColor3=state and PINK or DARK2
        cb(state)
    end)
end

local function box(name,default,cb)
    local t=Instance.new("TextBox",container)
    t.Size=UDim2.new(1,0,0,28)
    t.BackgroundColor3=DARK2
    t.Text=tostring(default)
    t.TextColor3=Color3.new(1,1,1)
    t.TextScaled=true
    t.Font=Enum.Font.Gotham
    Instance.new("UICorner",t).CornerRadius=UDim.new(0,10)

    t.FocusLost:Connect(function()
        local v=tonumber(t.Text)
        if v then cb(v) else t.Text=tostring(default) end
    end)
end

toggle("AIM",false,function(v)aimEnabled=v end)
toggle("HEAD",false,function(v)headMode=v end)
toggle("VIS",true,function(v)visCheck=v end)
toggle("TARGET",true,function(v)targetLock=v end)
toggle("CIRCLE",true,function(v)showCircle=v end)

box("STRENGTH",strength,function(v)strength=v end)
box("FOV",fovSize,function(v)fovSize=v end)

openBtn.MouseButton1Click:Connect(function()
    frame.Visible=true
    openBtn.Visible=false
end)

closeBtn.MouseButton1Click:Connect(function()
    frame.Visible=false
    openBtn.Visible=true
end)

local dragging=false
local dragStart,startPos

frame.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true
        dragStart=i.Position
        startPos=frame.Position
    end
end)

openBtn.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true
        dragStart=i.Position
        startPos=openBtn.Position
    end
end)

UIS.InputChanged:Connect(function(i)
    if dragging then
        local delta=i.Position-dragStart
        local new=UDim2.new(0,startPos.X.Offset+delta.X,0,startPos.Y.Offset+delta.Y)
        frame.Position=new
        openBtn.Position=new
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
end)

local fovCircle=Instance.new("Frame",gui)
fovCircle.BackgroundTransparency=1
Instance.new("UICorner",fovCircle).CornerRadius=UDim.new(1,0)

local stroke=Instance.new("UIStroke",fovCircle)
stroke.Thickness=2
stroke.Color=PINK

local highlights={}
local distLabel=Instance.new("TextLabel",gui)
distLabel.Size=UDim2.new(0,80,0,18)
distLabel.BackgroundTransparency=1
distLabel.TextColor3=PINK
distLabel.TextStrokeTransparency=0

local function updateHighlights()
    for _,v in pairs(game.Players:GetPlayers()) do
        if v~=player and v.Character and v.Team~=player.Team then
            if not highlights[v] then
                local h=Instance.new("Highlight")
                h.FillTransparency=1
                h.OutlineColor=PINK
                h.Parent=gui
                highlights[v]=h
            end
            highlights[v].Adornee=v.Character
        end
    end
end

local currentLook=camera.CFrame.LookVector

runService.RenderStepped:Connect(function()

    fovCircle.Size=UDim2.new(0,fovSize*2,0,fovSize*2)
    fovCircle.Position=UDim2.new(0.5,-fovSize,0.5,-fovSize)
    fovCircle.Visible=showCircle

    updateHighlights()

    local closest,dist=nil,math.huge

    for _,v in pairs(game.Players:GetPlayers()) do
        if v~=player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            if v.Team==player.Team then continue end
            local root=v.Character.HumanoidRootPart
            local d=(camera.CFrame.Position-root.Position).Magnitude
            if d<dist then dist=d closest=v end
        end
    end

    if showDist and closest and closest.Character then
        local root=closest.Character:FindFirstChild("HumanoidRootPart")
        local pos,on=camera:WorldToViewportPoint(root.Position)
        if on then
            distLabel.Text=math.floor(dist).."m"
            distLabel.Position=UDim2.new(0,pos.X-40,0,pos.Y-25)
            distLabel.Visible=true
        else
            distLabel.Visible=false
        end
    else
        distLabel.Visible=false
    end

    if not aimEnabled then return end

    if closest and closest.Character then
        local root=closest.Character:FindFirstChild("HumanoidRootPart")
        local head=closest.Character:FindFirstChild("Head")
        local part=(headMode and head) and head or root
        local dir=(part.Position-camera.CFrame.Position).Unit
        currentLook=currentLook:Lerp(dir,strength)
        camera.CFrame=CFrame.new(camera.CFrame.Position,camera.CFrame.Position+currentLook)
    end
end)
