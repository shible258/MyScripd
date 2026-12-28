local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

if not LocalPlayer then
    LocalPlayer = Players.PlayerAdded:Wait()
end

local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
if not PlayerGui then
    PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
end

local function Notify(title, text, duration)
    task.spawn(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration or 2
        })
    end)
end

local C = {
    Width = 280,
    Height = 280,
    Radius = 22,
    Blur = 24,
    DragSmoothness = 0.25,
    NavHeight = 44,
    BackBtnHeight = 40
}

local Theme = {
    Glass = Color3.fromRGB(30, 30, 32),
    TextPrimary = Color3.fromRGB(255, 255, 255),
    TextSecondary = Color3.fromRGB(160, 160, 165),
    Accent = Color3.fromRGB(0, 122, 255),
    Danger = Color3.fromRGB(255, 59, 48),
    Grabber = Color3.fromRGB(120, 120, 128)
}

local function corner(f, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = f
end

local function makeTween(target, props, dur, style, dir)
    dur = dur or 0.2
    style = style or Enum.EasingStyle.Quad
    dir = dir or Enum.EasingDirection.Out
    local t = TweenService:Create(target, TweenInfo.new(dur, style, dir), props)
    t:Play()
    return t
end

local function pressEffect(btn, sx, sy)
    sx = sx or 0.96
    sy = sy or 0.9
    local orig = btn.Size
    local pressed = UDim2.new(orig.X.Scale * sx, orig.X.Offset * sx, orig.Y.Scale * sy, orig.Y.Offset * sy)
    btn.AutoButtonColor = false
    btn.MouseButton1Down:Connect(function()
        makeTween(btn, {Size = pressed}, 0.08)
    end)
    btn.MouseButton1Up:Connect(function()
        makeTween(btn, {Size = orig}, 0.1, Enum.EasingStyle.Back)
    end)
    btn.MouseLeave:Connect(function()
        makeTween(btn, {Size = orig}, 0.1)
    end)
end

local function safeCall(fn)
    local ok, err = pcall(fn)
    if not ok then
        warn("[shible] " .. tostring(err))
    end
end

local function SafeLoad(url, name)
    name = name or "远程脚本"
    local body = nil
    pcall(function()
        body = game:HttpGet(url)
    end)
    if not body or #body < 10 then
        pcall(function()
            body = HttpService:GetAsync(url)
        end)
    end
    if not body or #body < 10 then
        pcall(function()
            local r = (syn and syn.request) or http_request or request
            if r then
                local resp = r({Url = url, Method = "GET"})
                if resp and (resp.Success or resp.StatusCode == 200) then
                    body = resp.Body
                end
            end
        end)
    end
    if body and #body > 10 then
        local func, err = loadstring(body)
        if func then
            local ok, e = pcall(func)
            if ok then
                Notify("shible", name .. " 加载成功", 2)
                return true
            end
        end
    end
    Notify("shible", name .. " 加载失败", 3)
    return false
end

local blur = Instance.new("BlurEffect")
blur.Size = 0
blur.Parent = Lighting
makeTween(blur, {Size = C.Blur}, 0.4)

local gui = Instance.new("ScreenGui")
gui.Name = "shible"
gui.Parent = PlayerGui
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Enabled = true

local root = Instance.new("Frame")
root.Name = "MainFrame"
root.AnchorPoint = Vector2.new(0.5, 0.5)
root.Position = UDim2.fromScale(0.5, 0.45)
root.Size = UDim2.new(0, C.Width, 0, C.Height)
root.BackgroundColor3 = Theme.Glass
root.BackgroundTransparency = 0.18
root.BorderSizePixel = 0
root.Active = true
root.Visible = true
root.Selectable = false
root.Parent = gui
corner(root, C.Radius)

local grabberArea = Instance.new("Frame")
grabberArea.Size = UDim2.new(1, 0, 0, 36)
grabberArea.BackgroundTransparency = 1
grabberArea.Active = true
grabberArea.Parent = root

local grabber = Instance.new("Frame")
grabber.AnchorPoint = Vector2.new(0.5, 0.5)
grabber.Position = UDim2.new(0.5, 0, 0.5, 0)
grabber.Size = UDim2.new(0, 36, 0, 4)
grabber.BackgroundColor3 = Theme.Grabber
grabber.BackgroundTransparency = 0.3
grabber.BorderSizePixel = 0
grabber.Parent = grabberArea
corner(grabber, 999)

local nav = Instance.new("Frame")
nav.Size = UDim2.new(1, 0, 0, C.NavHeight)
nav.BackgroundTransparency = 1
nav.Parent = root

local avatarFrame = Instance.new("Frame")
avatarFrame.Name = "AvatarFrame"
avatarFrame.Size = UDim2.new(0, 30, 0, 30)
avatarFrame.Position = UDim2.new(0, 12, 0, 7)
avatarFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
avatarFrame.BackgroundTransparency = 0.2
avatarFrame.BorderSizePixel = 0
avatarFrame.Parent = nav
corner(avatarFrame, 15)

local avatar = Instance.new("ImageLabel")
avatar.Name = "Avatar"
avatar.Size = UDim2.new(1, 0, 1, 0)
avatar.BackgroundTransparency = 1
avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
avatar.Parent = avatarFrame
corner(avatar, 15)

local nameCol = Instance.new("Frame")
nameCol.Name = "NameCol"
nameCol.BackgroundTransparency = 1
nameCol.Position = UDim2.new(0, 48, 0, 7)
nameCol.Size = UDim2.new(1, -96, 0, 30)
nameCol.Parent = nav

local dnLabel = Instance.new("TextLabel")
dnLabel.Name = "DisplayName"
dnLabel.Text = LocalPlayer.DisplayName
dnLabel.Font = Enum.Font.GothamSemibold
dnLabel.TextSize = 14
dnLabel.TextColor3 = Theme.TextPrimary
dnLabel.BackgroundTransparency = 1
dnLabel.Position = UDim2.new(0, 0, 0, 0)
dnLabel.Size = UDim2.new(1, 0, 0, 16)
dnLabel.TextXAlignment = Enum.TextXAlignment.Left
dnLabel.TextTruncate = Enum.TextTruncate.AtEnd
dnLabel.Parent = nameCol

local unLabel = Instance.new("TextLabel")
unLabel.Name = "UserName"
unLabel.Text = "@" .. LocalPlayer.Name
unLabel.Font = Enum.Font.Gotham
unLabel.TextSize = 11
unLabel.TextColor3 = Theme.TextSecondary
unLabel.BackgroundTransparency = 1
unLabel.Position = UDim2.new(0, 0, 0, 16)
unLabel.Size = UDim2.new(1, 0, 0, 14)
unLabel.TextXAlignment = Enum.TextXAlignment.Left
unLabel.TextTruncate = Enum.TextTruncate.AtEnd
unLabel.Parent = nameCol

LocalPlayer:GetPropertyChangedSignal("DisplayName"):Connect(function()
    dnLabel.Text = LocalPlayer.DisplayName
end)
LocalPlayer:GetPropertyChangedSignal("Name"):Connect(function()
    unLabel.Text = "@" .. LocalPlayer.Name
end)

local minBtn = Instance.new("TextButton")
minBtn.Text = "—"
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.TextColor3 = Theme.TextSecondary
minBtn.BackgroundTransparency = 1
minBtn.Position = UDim2.new(1, -40, 0, 10)
minBtn.Size = UDim2.new(0, 28, 0, 24)
minBtn.AutoButtonColor = false
minBtn.SelectionImageObject = nil
minBtn.Selectable = false
minBtn.Parent = nav

local contentContainer = Instance.new("Frame")
contentContainer.Size = UDim2.new(1, 0, 1, -C.NavHeight)
contentContainer.Position = UDim2.new(0, 0, 0, C.NavHeight)
contentContainer.BackgroundTransparency = 1
contentContainer.ClipsDescendants = true
contentContainer.Parent = root

local pageMain = Instance.new("Frame")
pageMain.Size = UDim2.new(1, 0, 1, 0)
pageMain.BackgroundTransparency = 1
pageMain.Visible = true
pageMain.Parent = contentContainer
pageMain.Selectable = false

local introContainer = Instance.new("Frame")
introContainer.BackgroundTransparency = 1
introContainer.Position = UDim2.new(0, 16, 0, 8)
introContainer.Size = UDim2.new(1, -32, 1, -96)
introContainer.ClipsDescendants = false
introContainer.Parent = pageMain

local subtitle = Instance.new("TextLabel")
subtitle.Text = "欢迎使用 shible\n群: 434448780"
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 14
subtitle.TextColor3 = Theme.TextSecondary
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.new(0, 0, 0, 0)
subtitle.Size = UDim2.new(1, 0, 1, 0)
subtitle.TextYAlignment = Enum.TextYAlignment.Top
subtitle.TextWrapped = true
subtitle.AutomaticSize = Enum.AutomaticSize.Y
subtitle.Parent = introContainer

local function fitTextToContainer()
    local h = introContainer.AbsoluteSize.Y
    local lh = math.max(16, h / 4)
    subtitle.TextSize = math.clamp(math.floor(lh * 0.55), 12, 22)
    subtitle.TextWrapped = true
end

pcall(fitTextToContainer)
introContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    pcall(fitTextToContainer)
end)

local btnY = C.Height - 96
local confirm = Instance.new("TextButton")
confirm.Text = "确认"
confirm.Font = Enum.Font.GothamSemibold
confirm.TextSize = 14
confirm.TextColor3 = Theme.Accent
confirm.BackgroundTransparency = 1
confirm.Position = UDim2.new(0, 16, 0, btnY)
confirm.Size = UDim2.new(0.5, -22, 0, 36)
confirm.AutoButtonColor = false
confirm.Parent = pageMain
pressEffect(confirm)

local closeBtn = Instance.new("TextButton")
closeBtn.Text = "关闭"
closeBtn.Font = Enum.Font.GothamSemibold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Theme.Danger
closeBtn.BackgroundTransparency = 1
closeBtn.Position = UDim2.new(0.5, 6, 0, btnY)
closeBtn.Size = UDim2.new(0.5, -22, 0, 36)
closeBtn.AutoButtonColor = false
closeBtn.Parent = pageMain
pressEffect(closeBtn)

local pageFunction = Instance.new("Frame")
pageFunction.Size = UDim2.new(1, 0, 1, 0)
pageFunction.BackgroundTransparency = 1
pageFunction.Visible = false
pageFunction.Position = UDim2.new(1, 0, 0, 0)
pageFunction.Parent = contentContainer
pageFunction.Selectable = false

local funcList = Instance.new("ScrollingFrame")
funcList.Size = UDim2.new(0.25, -6, 1, -C.BackBtnHeight - 8)
funcList.Position = UDim2.new(0, 6, 0, 0)
funcList.BackgroundColor3 = Theme.Glass
funcList.BackgroundTransparency = 0.35
funcList.BorderSizePixel = 0
funcList.ScrollBarThickness = 3
funcList.AutomaticCanvasSize = Enum.AutomaticSize.Y
funcList.CanvasSize = UDim2.new(0, 0, 0, 0)
funcList.Parent = pageFunction
corner(funcList, 12)

local listLayout = Instance.new("UIListLayout", funcList)
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder

local listPad = Instance.new("UIPadding", funcList)
listPad.PaddingTop = UDim.new(0, 6)
listPad.PaddingBottom = UDim.new(0, 6)
listPad.PaddingLeft = UDim.new(0, 6)
listPad.PaddingRight = UDim.new(0, 6)

local funcContent = Instance.new("ScrollingFrame")
funcContent.Size = UDim2.new(0.75, -12, 1, -C.BackBtnHeight - 8)
funcContent.Position = UDim2.new(0.25, 6, 0, 0)
funcContent.BackgroundColor3 = Theme.Glass
funcContent.BackgroundTransparency = 0.25
funcContent.BorderSizePixel = 0
funcContent.ClipsDescendants = true
funcContent.ScrollBarThickness = 4
funcContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
funcContent.CanvasSize = UDim2.new(0, 0, 0, 0)
funcContent.ScrollingDirection = Enum.ScrollingDirection.Y
funcContent.Parent = pageFunction
corner(funcContent, 12)

local pages = {}
local function createPage(name)
    local pg = Instance.new("Frame")
    pg.Name = name
    pg.Size = UDim2.new(1, 0, 1, 0)
    pg.BackgroundTransparency = 1
    pg.Visible = false
    pg.Parent = funcContent
    pages[name] = pg
    return pg
end

local pgAim = createPage("Aim")
local pgSpeed = createPage("Speed")
local pgESP = createPage("ESP")
local pgFly = createPage("Fly")
local pgFun = createPage("Fun")
local pgAnti = createPage("Anti")
local pgAction = createPage("Action")

local FuncState = {
    SpeedEnabled = false,
    SpeedValue = 50,
    ESPEnabled = false,
    HealthBarEnabled = false,
    DistanceEnabled = false,
    SpinEnabled = false,
    SpinSpeed = 50,
    AntiDetect = true,
    AdminDetect = true,
    BypassGroup = true,
    BypassAC = true,
    RadarEnabled = false,
    BoxEnabled = false,
    AntennaEnabled = false,
    AntiFall = false,
    FlingLoaded = false,
    ESPMaster = false,
}

local animTracks = {}
local cache = {}
local radarPoints = {}

local function getChar()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function getHumanoid()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRootPart()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function createButton(parent, yPos, labelText, callback)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -24, 0, 32)
    btn.Position = UDim2.new(0, 12, 0, yPos)
    btn.BackgroundColor3 = Theme.Glass
    btn.BackgroundTransparency = 0.4
    btn.Text = labelText
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.TextColor3 = Theme.TextPrimary
    btn.AutoButtonColor = false
    corner(btn, 8)
    pressEffect(btn)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local toggleSetters = {}

local function createToggle(parent, yPos, labelText, getState, onToggle)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -24, 0, 36)
    row.Position = UDim2.new(0, 12, 0, yPos)
    row.BackgroundTransparency = 1

    local lbl = Instance.new("TextLabel", row)
    lbl.Text = labelText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = Theme.TextPrimary
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local track = Instance.new("Frame", row)
    track.Size = UDim2.new(0, 50, 0, 28)
    track.Position = UDim2.new(1, -50, 0, 4)
    track.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
    track.BorderSizePixel = 0
    corner(track, 14)
    track.Selectable = false

    local thumb = Instance.new("Frame", track)
    thumb.Size = UDim2.new(0, 22, 0, 22)
    thumb.Position = UDim2.new(0, 3, 0, 3)
    thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    thumb.BorderSizePixel = 0
    corner(thumb, 11)
    thumb.Selectable = false

    track.Active = true
    local on = false

    pcall(function()
        on = getState()
    end)

    if on then
        track.BackgroundColor3 = Color3.fromRGB(220, 220, 225)
        thumb.Position = UDim2.new(1, -25, 0, 3)
        thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    end

    local function setState(val)
        on = val
        if on then
            makeTween(track, {BackgroundColor3 = Color3.fromRGB(220, 220, 225)}, 0.2)
            makeTween(thumb, {Position = UDim2.new(1, -25, 0, 3)}, 0.2)
            makeTween(thumb, {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}, 0.2)
        else
            makeTween(track, {BackgroundColor3 = Color3.fromRGB(60, 60, 65)}, 0.2)
            makeTween(thumb, {Position = UDim2.new(0, 3, 0, 3)}, 0.2)
            makeTween(thumb, {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}, 0.2)
        end
        safeCall(function()
            onToggle(val)
        end)
    end

    track.InputBegan:Connect(function(input)
        if ((input.UserInputType == Enum.UserInputType.MouseButton1) or (input.UserInputType == Enum.UserInputType.Touch)) then
            setState(not on)
        end
    end)

    toggleSetters[labelText] = setState
    return setState
end

local function createSlider(parent, yPos, labelText, minVal, maxVal, initial, onChanged)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -24, 0, 54)
    row.Position = UDim2.new(0, 12, 0, yPos)
    row.BackgroundTransparency = 1

    local lbl = Instance.new("TextLabel", row)
    lbl.Text = labelText
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.TextColor3 = Theme.TextPrimary
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Size = UDim2.new(0, 45, 0, 18)
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local inputBox = Instance.new("TextBox", row)
    inputBox.Text = tostring(initial)
    inputBox.Font = Enum.Font.GothamBold
    inputBox.TextSize = 12
    inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    inputBox.PlaceholderText = "输入"
    inputBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
    inputBox.BackgroundColor3 = Color3.fromRGB(55, 55, 60)
    inputBox.BackgroundTransparency = 0.2
    inputBox.Position = UDim2.new(1, -56, 0, -1)
    inputBox.Size = UDim2.new(0, 56, 0, 22)
    inputBox.TextXAlignment = Enum.TextXAlignment.Center
    inputBox.ClearTextOnFocus = true
    inputBox.BorderSizePixel = 0
    inputBox.ZIndex = 5
    corner(inputBox, 5)

    local track = Instance.new("TextButton", row)
    track.Size = UDim2.new(1, 0, 0, 12)
    track.Position = UDim2.new(0, 0, 0, 30)
    track.BackgroundColor3 = Color3.fromRGB(65, 65, 70)
    track.BorderSizePixel = 0
    track.Text = ""
    track.AutoButtonColor = false
    corner(track, 6)
    track.SelectionImageObject = nil
    track.Selectable = false
    track.ZIndex = 2

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 3
    corner(fill, 6)

    local thumb = Instance.new("Frame", track)
    thumb.Size = UDim2.new(0, 18, 0, 18)
    thumb.Position = UDim2.new(0, -9, 0, -3)
    thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    thumb.BorderSizePixel = 0
    thumb.ZIndex = 4
    corner(thumb, 9)

    local dragging = false

    local function setVal(val)
        val = math.floor(math.clamp(val, minVal, maxVal))
        local ratio = (val - minVal) / (maxVal - minVal)
        inputBox.Text = tostring(val)
        thumb.Position = UDim2.new(ratio, -9, 0, -3)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        safeCall(function()
            onChanged(val)
        end)
    end

    local function updateFromMouse()
        local mouse = UserInputService:GetMouseLocation()
        local ap = track.AbsolutePosition
        local as = track.AbsoluteSize
        local ratio = math.clamp((mouse.X - ap.X) / as.X, 0, 1)
        setVal(math.floor(minVal + (ratio * (maxVal - minVal))))
    end

    track.MouseButton1Down:Connect(function()
        dragging = true
        updateFromMouse()
    end)

    UserInputService.InputChanged:Connect(function(input)
        if (dragging and ((input.UserInputType == Enum.UserInputType.MouseMovement) or (input.UserInputType == Enum.UserInputType.Touch))) then
            updateFromMouse()
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if ((input.UserInputType == Enum.UserInputType.MouseButton1) or (input.UserInputType == Enum.UserInputType.Touch)) then
            dragging = false
        end
    end)

    inputBox.FocusLost:Connect(function()
        local txt = inputBox.Text:gsub("[^0-9]", "")
        if (txt == "") then
            txt = tostring(minVal)
        end
        setVal(tonumber(txt) or minVal)
    end)

    setVal(initial)
end

do
    local p = pgAim
    local y = 10
    local hdr = Instance.new("TextLabel", p)
    hdr.Text = "玩家自瞄"
    hdr.Font = Enum.Font.GothamSemibold
    hdr.TextSize = 14
    hdr.TextColor3 = Theme.TextPrimary
    hdr.BackgroundTransparency = 1
    hdr.Position = UDim2.new(0, 12, 0, y)
    hdr.Size = UDim2.new(1, -24, 0, 20)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    y = y + 30

    local originalCameraMode = nil
    local originalCameraCFrame = nil
    local scriptLoaded = false
    local aimURL = "https://raw.githubusercontent.com/odhdshhe/bu/refs/heads/main/%E6%9C%88%E4%BA%AE%E5%8A%A0%E5%AF%86%E8%BF%87%E7%9A%84%E6%9E%97%E7%9A%84%E8%87%AA%E7%9E%84.lua"

    createToggle(p, y, "静默自瞄", function()
        return scriptLoaded
    end, function(v)
        if v then
            local cam = workspace.CurrentCamera
            if cam then
                originalCameraMode = cam.CameraType
                originalCameraCFrame = cam.CFrame
            end
            scriptLoaded = SafeLoad(aimURL, "静默自瞄")
            if not scriptLoaded then
                toggleSetters["静默自瞄"](false)
            end
        else
            local cam = workspace.CurrentCamera
            if cam then
                pcall(function()
                    if originalCameraMode then
                        cam.CameraType = originalCameraMode
                    else
                        cam.CameraType = Enum.CameraType.Custom
                    end
                end)
                pcall(function()
                    if originalCameraCFrame then
                        cam.CFrame = originalCameraCFrame
                    end
                end)
            end
            pcall(function()
                getgenv().AimbotEnabled = false
            end)
            pcall(function()
                getgenv().SilentAim = false
            end)
            pcall(function()
                getgenv()._G.AimbotEnabled = false
            end)
            scriptLoaded = false
        end
    end)

    y = y + 46
    local bulletTrackLoaded = false
    local bulletTrackURL = "https://raw.githubusercontent.com/ylt410/roblox-Script/refs/heads/main/%E5%AD%90%E8%BF%BD"

    createToggle(p, y, "子弹追踪", function()
        return bulletTrackLoaded
    end, function(v)
        if v then
            bulletTrackLoaded = SafeLoad(bulletTrackURL, "子弹追踪")
            if not bulletTrackLoaded then
                toggleSetters["子弹追踪"](false)
            end
        else
            pcall(function()
                getgenv().BulletTrackEnabled = false
            end)
            pcall(function()
                _G.BulletTrackEnabled = false
            end)
            bulletTrackLoaded = false
        end
    end)
end

do
    local p = pgSpeed
    local y = 10
    local hdr = Instance.new("TextLabel", p)
    hdr.Text = "人物移速"
    hdr.Font = Enum.Font.GothamSemibold
    hdr.TextSize = 14
    hdr.TextColor3 = Theme.TextPrimary
    hdr.BackgroundTransparency = 1
    hdr.Position = UDim2.new(0, 12, 0, y)
    hdr.Size = UDim2.new(1, -24, 0, 20)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    y = y + 30

    createToggle(p, y, "启用加速", function()
        return FuncState.SpeedEnabled
    end, function(v)
        FuncState.SpeedEnabled = v
        local h = getHumanoid()
        if h then
            h.WalkSpeed = (v and FuncState.SpeedValue) or 16
        end
    end)

    y = y + 46
    createSlider(p, y, "移速 (16-700)", 16, 700, 50, function(v)
        FuncState.SpeedValue = v
    end)

    RunService.Heartbeat:Connect(function()
        if FuncState.SpeedEnabled then
            local h = getHumanoid()
            if (h and (h.WalkSpeed ~= FuncState.SpeedValue)) then
                h.WalkSpeed = FuncState.SpeedValue
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(0.1)
        local h = char:FindFirstChild("Humanoid")
        if (h and FuncState.SpeedEnabled) then
            h.WalkSpeed = FuncState.SpeedValue
        end
    end)
end

do
    local p = pgESP
    local y = 10
    local hdr = Instance.new("TextLabel", p)
    hdr.Text = "绘制"
    hdr.Font = Enum.Font.GothamSemibold
    hdr.TextSize = 14
    hdr.TextColor3 = Theme.TextPrimary
    hdr.BackgroundTransparency = 1
    hdr.Position = UDim2.new(0, 12, 0, y)
    hdr.Size = UDim2.new(1, -24, 0, 20)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    y = y + 30

    createToggle(p, y, "一键启动", function()
        return FuncState.ESPMaster
    end, function(v)
        FuncState.ESPMaster = v
        FuncState.ESPEnabled = v
        FuncState.HealthBarEnabled = v
        FuncState.DistanceEnabled = v
        FuncState.RadarEnabled = v
        FuncState.BoxEnabled = v
        FuncState.AntennaEnabled = v
        if toggleSetters["全身透视"] then toggleSetters["全身透视"](v) end
        if toggleSetters["人物血量"] then toggleSetters["人物血量"](v) end
        if toggleSetters["距离显示"] then toggleSetters["距离显示"](v) end
        if toggleSetters["玩家雷达"] then toggleSetters["玩家雷达"](v) end
        if toggleSetters["人物方框"] then toggleSetters["人物方框"](v) end
        if toggleSetters["人物天线"] then toggleSetters["人物天线"](v) end
    end)

    y = y + 48
    createToggle(p, y, "全身透视", function()
        return FuncState.ESPEnabled
    end, function(v)
        FuncState.ESPEnabled = v
    end)

    y = y + 48
    createToggle(p, y, "人物血量", function()
        return FuncState.HealthBarEnabled
    end, function(v)
        FuncState.HealthBarEnabled = v
    end)

    y = y + 48
    createToggle(p, y, "距离显示", function()
        return FuncState.DistanceEnabled
    end, function(v)
        FuncState.DistanceEnabled = v
    end)

    y = y + 48
    createToggle(p, y, "玩家雷达", function()
        return FuncState.RadarEnabled
    end, function(v)
        FuncState.RadarEnabled = v
    end)

    y = y + 48
createToggle(p, y, "人物方框", function()
    return FuncState.BoxEnabled
end, function(v)
    FuncState.BoxEnabled = v
end)

    y = y + 48
    createToggle(p, y, "人物天线", function()
        return FuncState.AntennaEnabled
    end, function(v)
        FuncState.AntennaEnabled = v
    end)

    local radarFrame = nil
    local radarRadiusPixels = 85
    local radarWorldRange = 300

    local function createRadar()
        if radarFrame then return end

        radarFrame = Instance.new("Frame")
        radarFrame.Name = "Radar"
        radarFrame.Size = UDim2.new(0, 180, 0, 180)
        radarFrame.AnchorPoint = Vector2.new(1, 0)
        radarFrame.Position = UDim2.new(1, -10, 0, 10)
        radarFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        radarFrame.BackgroundTransparency = 0.4
        radarFrame.BorderSizePixel = 0
        radarFrame.ClipsDescendants = true
        radarFrame.Visible = false
        radarFrame.ZIndex = 0
        radarFrame.Parent = gui
        corner(radarFrame, 90)

        local cross = Instance.new("Frame", radarFrame)
        cross.Size = UDim2.new(1, 0, 0, 1)
        cross.Position = UDim2.new(0, 0, 0.5, 0)
        cross.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        cross.BackgroundTransparency = 0.6
        cross.BorderSizePixel = 0

        local cross2 = Instance.new("Frame", radarFrame)
        cross2.Size = UDim2.new(0, 1, 1, 0)
        cross2.Position = UDim2.new(0.5, 0, 0, 0)
        cross2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        cross2.BackgroundTransparency = 0.6
        cross2.BorderSizePixel = 0

        for _, dist in ipairs({150, 300}) do
            local ratio = dist / radarWorldRange

            local ring = Instance.new("Frame", radarFrame)
            ring.AnchorPoint = Vector2.new(0.5, 0.5)
            ring.Position = UDim2.fromScale(0.5, 0.5)
            ring.Size = UDim2.new(0, radarRadiusPixels * 2 * ratio, 0, radarRadiusPixels * 2 * ratio)
            ring.BackgroundTransparency = 1
            ring.BorderSizePixel = 1
            ring.BorderColor3 = Color3.fromRGB(255, 255, 255)
            ring.ZIndex = 1
            corner(ring, 90)
        end

        local border = Instance.new("Frame", radarFrame)
        border.Size = UDim2.new(1, 0, 1, 0)
        border.BackgroundTransparency = 1
        border.BorderSizePixel = 2
        border.BorderColor3 = Color3.fromRGB(255, 255, 255)
        border.BorderMode = Enum.BorderMode.Inset
        border.ZIndex = 1
        corner(border, 90)
    end

    local function updateRadar()
        if not FuncState.RadarEnabled then
            if radarFrame then radarFrame.Visible = false end
            for _, point in pairs(radarPoints) do
                point.Visible = false
            end
            return
        end

        if not radarFrame then createRadar() end
        if not radarFrame then return end

        local myRoot = getRootPart()
        if not myRoot then
            radarFrame.Visible = false
            for _, point in pairs(radarPoints) do
                point.Visible = false
            end
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then
            radarFrame.Visible = false
            return
        end

        radarFrame.Visible = true

        local myPos = myRoot.Position
        local camCF = camera.CFrame

        local look = camCF.LookVector
        local forward = Vector3.new(look.X, 0, look.Z)
        if forward.Magnitude < 0.01 then
            forward = Vector3.new(0, 0, -1)
        end
        forward = forward.Unit

        local right = Vector3.new(-forward.Z, 0, forward.X)

        local maxDist = radarWorldRange
        local R = radarRadiusPixels

        for _, point in pairs(radarPoints) do
            point.Visible = false
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr == LocalPlayer then continue end

            if LocalPlayer.Team and plr.Team and plr.Team == LocalPlayer.Team then
                continue
            end

            local char = plr.Character
            if not char then continue end

            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hum or hum.Health <= 0 or not hrp then continue end

            local diff = hrp.Position - myPos
            local horizontalDist = math.sqrt(diff.X ^ 2 + diff.Z ^ 2)
            if horizontalDist > maxDist then continue end

            local dirWorld = Vector3.new(diff.X, 0, diff.Z)
            if dirWorld.Magnitude < 0.01 then continue end
            dirWorld = dirWorld.Unit

            local fwdComp = dirWorld:Dot(forward)
            local rightComp = dirWorld:Dot(right)

            local normalizedDist = horizontalDist / maxDist
            local px = rightComp * normalizedDist * R
            local py = -fwdComp * normalizedDist * R

            local point = radarPoints[plr]
            if not point or not point.Parent then
                point = Instance.new("ImageLabel")
                point.Name = plr.Name
                point.Size = UDim2.new(0, 7, 0, 7)
                point.AnchorPoint = Vector2.new(0.5, 0.5)
                point.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                point.BackgroundTransparency = 0
                point.BorderSizePixel = 0
                point.ZIndex = 3
                point.Parent = radarFrame
                corner(point, 4)
                radarPoints[plr] = point
            end

            point.Position = UDim2.new(0.5, px, 0.5, py)
            point.Visible = true
        end
    end


local boxGui = Instance.new("ScreenGui")
boxGui.Name = "shible_BoxESP"
boxGui.ResetOnSpawn = false
boxGui.IgnoreGuiInset = true
boxGui.DisplayOrder = 999998
boxGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
boxGui.Parent = PlayerGui

local boxCache = {}

local function getOrCreateBox(plr)
    local entry = boxCache[plr]

    if entry and entry.box and entry.box.Parent then
        return entry.box, entry.hpBar, entry.antenna
    end

    local box = Instance.new("Frame")
    box.Name = plr.Name
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.ZIndex = 2
    box.Parent = boxGui

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 0.5
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = box

    local hpBar = Instance.new("Frame")
    hpBar.Name = plr.Name .. "_HP"
    hpBar.BackgroundColor3 = Color3.fromRGB(50, 215, 75)
    hpBar.BorderSizePixel = 0
    hpBar.Visible = false
    hpBar.ZIndex = 3
    hpBar.Parent = boxGui

    -- 人物天线：线宽与人物方框边框保持一致（0.5）
    local antenna = Instance.new("Frame")
    antenna.Name = plr.Name .. "_Antenna"
    antenna.AnchorPoint = Vector2.new(0.5, 0.5)
    antenna.BackgroundColor3 = stroke.Color
    antenna.BackgroundTransparency = 0
    antenna.BorderSizePixel = 0
    antenna.Size = UDim2.fromOffset(1, 1)
    antenna.Position = UDim2.fromOffset(0, 0)
    antenna.Rotation = 0
    antenna.Visible = false
    antenna.ZIndex = 1
    antenna.Parent = boxGui

    boxCache[plr] = {
        box = box,
        hpBar = hpBar,
        antenna = antenna,
    }

    return box, hpBar, antenna
end

local function updateBoxESP()
    for _, entry in pairs(boxCache) do
        if entry.box then
            entry.box.Visible = false
        end

        if entry.hpBar then
            entry.hpBar.Visible = false
        end

        if entry.antenna then
            entry.antenna.Visible = false
        end
    end

    if not FuncState.BoxEnabled
        and not FuncState.HealthBarEnabled
        and not FuncState.AntennaEnabled
        then
        return
    end

    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then
            continue
        end

        if LocalPlayer.Team
            and plr.Team
            and plr.Team == LocalPlayer.Team then
            continue
        end

        local char = plr.Character
        if not char then
            continue
        end

        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")

        if not hum or hum.Health <= 0 or not hrp or not head then
            continue
        end

        local topPos = head.Position + Vector3.new(0, 0.7, 0)
        local bottomPos = hrp.Position - Vector3.new(0, 2.6, 0)

        local topScreen, topOn =
            camera:WorldToViewportPoint(topPos)

        local bottomScreen, bottomOn =
            camera:WorldToViewportPoint(bottomPos)

        if not topOn or not bottomOn
            or topScreen.Z <= 0
            or bottomScreen.Z <= 0 then
            continue
        end

        local baseHeight =
            math.abs(bottomScreen.Y - topScreen.Y)

        local height = baseHeight * 1.15
        local width = height * 0.6

        local centerX =
            (topScreen.X + bottomScreen.X) * 0.5

        local centerY =
            (topScreen.Y + bottomScreen.Y) * 0.5

        local leftX = centerX - width * 0.5
        local topY = centerY - height * 0.5

        local box, hpBar, antenna = getOrCreateBox(plr)

        if FuncState.BoxEnabled then
            box.Size = UDim2.fromOffset(width, height)
            box.Position = UDim2.fromOffset(leftX, topY)
            box.Visible = true
        end

        if FuncState.AntennaEnabled and antenna then
            -- 从人物方框顶部的水平中点，连接到屏幕顶部中央。
            local startX = leftX + width * 0.5
            local startY = topY
            local viewport = camera.ViewportSize
            local endX = viewport.X * 0.5
            local endY = 0
            local dx = endX - startX
            local dy = endY - startY
            local lineLength = math.sqrt(dx * dx + dy * dy)

            if lineLength > 0 then
                antenna.Size = UDim2.fromOffset(math.max(1, lineLength), 1)
                antenna.Position = UDim2.fromOffset(
                    (startX + endX) * 0.5,
                    (startY + endY) * 0.5
                )
                antenna.Rotation = math.deg(math.atan2(dy, dx))
                antenna.Visible = true
            else
                antenna.Visible = false
            end
        end


        if FuncState.HealthBarEnabled then
            local ratio = math.clamp(
                hum.Health / math.max(hum.MaxHealth, 1),
                0,
                1
            )

            local barWidth = 1
            local gap = 2
            local barHeight = height * ratio

            hpBar.Size = UDim2.fromOffset(
                barWidth,
                barHeight
            )

            hpBar.Position = UDim2.fromOffset(
                leftX - gap - barWidth,
                topY + height - barHeight
            )

            if ratio > 0.5 then
                hpBar.BackgroundColor3 =
                    Color3.fromRGB(50, 215, 75)
            elseif ratio > 0.25 then
                hpBar.BackgroundColor3 =
                    Color3.fromRGB(255, 200, 0)
            else
                hpBar.BackgroundColor3 =
                    Color3.fromRGB(255, 50, 50)
            end

            hpBar.Visible = true
        end
    end
end


    local function getOrCreateESP(char)
        if (cache[char] and cache[char].hl and (cache[char].hl.Parent == char)) then
            return cache[char].hl, cache[char].hb
        end
        cache[char] = nil
        local oldHL = char:FindFirstChild("ESP_Highlight")
        if oldHL then oldHL:Destroy() end
        local hl = Instance.new("Highlight")
        hl.Name = "ESP_Highlight"
        hl.Adornee = char
        hl.FillColor = Color3.fromRGB(255, 50, 50)
        hl.FillTransparency = 0.5
        hl.OutlineColor = Color3.fromRGB(255, 100, 100)
        hl.OutlineTransparency = 0.05
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = false
        hl.Parent = char
        cache[char] = {hl = hl, hb = nil}
        return hl, nil
    end

    local function removeESP(char)
        local entry = cache[char]
        if entry then
            pcall(function()
                if entry.hl then entry.hl:Destroy() end
                if entry.hb then entry.hb:Destroy() end
            end)
        end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local d = hrp:FindFirstChild("ESP_Distance")
            if d then d:Destroy() end
        end
        cache[char] = nil
    end

    local espFrameCounter = 0
    RunService.RenderStepped:Connect(function()
        espFrameCounter = espFrameCounter + 1
        if espFrameCounter % 2 ~= 0 then return end
        safeCall(function()
            local myRoot = getRootPart()
            for _, model in ipairs(workspace:GetChildren()) do
                if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
                    local char = model
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    local head = char:FindFirstChild("Head")
                    if not hum or hum.Health <= 0 or not head then
                        removeESP(char)
                    else
                        if char == LocalPlayer.Character then
                            continue
                        end
                        local hl, hb = getOrCreateESP(char)
                        if hl then hl.Enabled = FuncState.ESPEnabled end
                        local hrp = char:FindFirstChild("HumanoidRootPart")
                        if (FuncState.DistanceEnabled and hrp and myRoot) then
                            local distStuds = (myRoot.Position - hrp.Position).Magnitude
                            local distMeters = distStuds * 0.28
                            local distGui = hrp:FindFirstChild("ESP_Distance")
                            if not distGui then
                                distGui = Instance.new("BillboardGui")
                                distGui.Name = "ESP_Distance"
                                distGui.Size = UDim2.new(0, 100, 0, 20)
                                distGui.StudsOffset = Vector3.new(0, -3, 0)
                                distGui.Adornee = hrp
                                distGui.AlwaysOnTop = true
                                distGui.MaxDistance = 0
                                distGui.Enabled = true
                                distGui.Parent = hrp
                                local textLabel = Instance.new("TextLabel", distGui)
                                textLabel.Size = UDim2.new(1, 0, 1, 0)
                                textLabel.BackgroundTransparency = 1
                                textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                                textLabel.Font = Enum.Font.GothamBold
                                textLabel.TextSize = 13
                                textLabel.TextStrokeTransparency = 0.5
                            else
                                distGui.Enabled = true
                            end
                            local textLabel = distGui:FindFirstChild("TextLabel")
                            if textLabel then
                                textLabel.Text = string.format("%.1f m", distMeters)
                            end
                        elseif hrp then
                            local existing = hrp:FindFirstChild("ESP_Distance")
                            if existing then existing:Destroy() end
                        end
                    end
                end
            end
        updateRadar()
        updateBoxESP()
    end)
end)

    Players.PlayerRemoving:Connect(function(plr)
    if plr.Character then removeESP(plr.Character) end
    local point = radarPoints[plr]
    if point then point:Destroy() end
    radarPoints[plr] = nil
    local entry = boxCache[plr]
    if entry then
        if entry.box then pcall(function() entry.box:Destroy() end) end
        if entry.hpBar then pcall(function() entry.hpBar:Destroy() end) end
        if entry.antenna then pcall(function() entry.antenna:Destroy() end) end
    end
    boxCache[plr] = nil
end)
end

do
    local p = pgFly
    local y = 20
    local hdr = Instance.new("TextLabel", p)
    hdr.Text = "shible · 飞行"
    hdr.Font = Enum.Font.GothamSemibold
    hdr.TextSize = 14
    hdr.TextColor3 = Theme.TextPrimary
    hdr.BackgroundTransparency = 1
    hdr.Position = UDim2.new(0, 12, 0, y)
    hdr.Size = UDim2.new(1, -24, 0, 20)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    y = y + 36

    local execBtn = Instance.new("TextButton", p)
    execBtn.Text = "启动飞行"
    execBtn.Font = Enum.Font.GothamSemibold
    execBtn.TextSize = 14
    execBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    execBtn.BackgroundColor3 = Theme.Glass
    execBtn.BackgroundTransparency = 0.2
    execBtn.AutoButtonColor = false
    execBtn.Position = UDim2.new(0, 12, 0, y)
    execBtn.Size = UDim2.new(1, -24, 0, 40)
    corner(execBtn, 10)
    pressEffect(execBtn)

    local flyGui = nil
    local flyConnections = {}
    local flyInstances = {}

    local function cleanupFly()
        for _, conn in ipairs(flyConnections) do
            pcall(function() conn:Disconnect() end)
        end
        flyConnections = {}
        for _, inst in ipairs(flyInstances) do
            pcall(function() inst:Destroy() end)
        end
        flyInstances = {}
        if flyGui then
            pcall(function() flyGui:Destroy() end)
            flyGui = nil
        end
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    for _, s in pairs(Enum.HumanoidStateType:GetEnumItems()) do
                        hum:SetStateEnabled(s, true)
                    end
                    hum.PlatformStand = false
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end)
            end
            local anim = char:FindFirstChild("Animate")
            if anim then anim.Disabled = false end
            local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
            if torso then
                local bg = torso:FindFirstChild("FlyBodyGyro")
                if bg then bg:Destroy() end
                local bv = torso:FindFirstChild("FlyBodyVelocity")
                if bv then bv:Destroy() end
            end
        end
    end

    local function notify(title, text)
        task.spawn(function()
            for i = 1, 5 do
                local ok = pcall(function()
                    game:GetService("StarterGui"):SetCore("SendNotification", {
                        Title = title,
                        Text = text,
                        Duration = 2
                    })
                end)
                if ok then break end
                task.wait(0.2)
            end
        end)
    end

    execBtn.MouseButton1Click:Connect(function()
        makeTween(execBtn, {TextSize = 16}, 0.12)
        task.delay(0.12, function()
            makeTween(execBtn, {TextSize = 14}, 0.15)
        end)

        if flyGui then
            cleanupFly()
            execBtn.Text = "启动飞行"
            notify("飞行", "已关闭")
            return
        end

        notify("IOS脚本", "创作者：shible")

        task.spawn(function()
            local ok, err = pcall(function()
                flyGui = Instance.new("ScreenGui")
                flyGui.Name = "shible_Fly"
                flyGui.ResetOnSpawn = false
                flyGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
                table.insert(flyInstances, flyGui)

                local f = Instance.new("Frame", flyGui)
                f.BackgroundColor3 = Color3.fromRGB(163, 255, 137)
                f.BorderColor3 = Color3.fromRGB(103, 221, 213)
                f.Position = UDim2.new(0.1, 0, 0.38, 0)
                f.Size = UDim2.new(0, 190, 0, 57)
                f.Active = true
                f.Draggable = true
                table.insert(flyInstances, f)

                local up = Instance.new("TextButton", f)
                up.Size = UDim2.new(0, 44, 0, 28)
                up.Text = "上升"
                up.BackgroundColor3 = Color3.fromRGB(79, 255, 152)
                up.AutoButtonColor = false
                up.Selectable = false
                table.insert(flyInstances, up)

                local down = Instance.new("TextButton", f)
                down.Size = UDim2.new(0, 44, 0, 28)
                down.Position = UDim2.new(0, 0, 0.49, 0)
                down.Text = "下落"
                down.BackgroundColor3 = Color3.fromRGB(215, 255, 121)
                down.AutoButtonColor = false
                down.Selectable = false
                table.insert(flyInstances, down)

                local onof = Instance.new("TextButton", f)
                onof.Size = UDim2.new(0, 56, 0, 28)
                onof.Position = UDim2.new(0.7, 0, 0.49, 0)
                onof.Text = "飞"
                onof.BackgroundColor3 = Color3.fromRGB(255, 249, 74)
                onof.AutoButtonColor = false
                onof.Selectable = false
                table.insert(flyInstances, onof)

                local tl = Instance.new("TextLabel", f)
                tl.Size = UDim2.new(0, 100, 0, 28)
                tl.Position = UDim2.new(0.47, 0, 0, 0)
                tl.Text = "shible"
                tl.BackgroundColor3 = Color3.fromRGB(242, 60, 255)
                tl.TextScaled = true
                table.insert(flyInstances, tl)

                local plus = Instance.new("TextButton", f)
                plus.Size = UDim2.new(0, 45, 0, 28)
                plus.Position = UDim2.new(0.23, 0, 0, 0)
                plus.Text = "+"
                plus.BackgroundColor3 = Color3.fromRGB(133, 145, 255)
                plus.TextScaled = true
                plus.AutoButtonColor = false
                plus.Selectable = false
                table.insert(flyInstances, plus)

                local spd = Instance.new("TextLabel", f)
                spd.Size = UDim2.new(0, 44, 0, 28)
                spd.Position = UDim2.new(0.47, 0, 0.49, 0)
                spd.Text = "1"
                spd.BackgroundColor3 = Color3.fromRGB(255, 85, 0)
                spd.TextScaled = true
                table.insert(flyInstances, spd)

                local mine = Instance.new("TextButton", f)
                mine.Size = UDim2.new(0, 45, 0, 29)
                mine.Position = UDim2.new(0.23, 0, 0.49, 0)
                mine.Text = "-"
                mine.BackgroundColor3 = Color3.fromRGB(123, 255, 247)
                mine.TextScaled = true
                mine.AutoButtonColor = false
                mine.Selectable = false
                table.insert(flyInstances, mine)

                local xbtn = Instance.new("TextButton", f)
                xbtn.Size = UDim2.new(0, 45, 0, 28)
                xbtn.Position = UDim2.new(0, 0, -1, 27)
                xbtn.Text = "X"
                xbtn.TextSize = 30
                xbtn.BackgroundColor3 = Color3.fromRGB(225, 25, 0)
                xbtn.AutoButtonColor = false
                xbtn.Selectable = false
                table.insert(flyInstances, xbtn)

                local mini = Instance.new("TextButton", f)
                mini.Size = UDim2.new(0, 45, 0, 28)
                mini.Position = UDim2.new(0, 44, -1, 27)
                mini.Text = "-"
                mini.TextSize = 40
                mini.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
                mini.AutoButtonColor = false
                mini.Selectable = false
                table.insert(flyInstances, mini)

                local mini2 = Instance.new("TextButton", f)
                mini2.Size = UDim2.new(0, 45, 0, 28)
                mini2.Position = UDim2.new(0, 44, 0, 30)
                mini2.Text = "+"
                mini2.TextSize = 40
                mini2.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
                mini2.Visible = false
                mini2.AutoButtonColor = false
                mini2.Selectable = false
                table.insert(flyInstances, mini2)

                local speeds = 1
                local nowe = false
                local chr = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                local hum = chr:FindFirstChildOfClass("Humanoid")
                local moveConn, renderConn, bgObj, bvObj

                local function resetHum()
                    if hum then
                        pcall(function()
                            for _, s in pairs(Enum.HumanoidStateType:GetEnumItems()) do
                                hum:SetStateEnabled(s, true)
                            end
                            hum.PlatformStand = false
                            hum:ChangeState(Enum.HumanoidStateType.Running)
                        end)
                    end
                    local anim = chr and chr:FindFirstChild("Animate")
                    if anim then anim.Disabled = false end
                end

                local function stopFly()
                    if moveConn then
                        pcall(function() moveConn:Disconnect() end)
                        moveConn = nil
                    end
                    if renderConn then
                        pcall(function() renderConn:Disconnect() end)
                        renderConn = nil
                    end
                    if bgObj then
                        pcall(function() bgObj:Destroy() end)
                        bgObj = nil
                    end
                    if bvObj then
                        pcall(function() bvObj:Destroy() end)
                        bvObj = nil
                    end
                    resetHum()
                end

                local function startFly()
                    stopFly()
                    chr = LocalPlayer.Character
                    hum = chr and chr:FindFirstChildOfClass("Humanoid")
                    if not hum then return end
                    pcall(function()
                        for _, s in pairs(Enum.HumanoidStateType:GetEnumItems()) do
                            hum:SetStateEnabled(s, false)
                        end
                        hum:ChangeState(Enum.HumanoidStateType.Swimming)
                    end)
                    local anim = chr:FindFirstChild("Animate")
                    if anim then anim.Disabled = true end
                    moveConn = RunService.Heartbeat:Connect(function()
                        if (not nowe or not hum or (hum.Health <= 0)) then
                            return
                        end
                        if (hum.MoveDirection.Magnitude > 0) then
                            chr:TranslateBy(hum.MoveDirection * speeds)
                        end
                    end)
                    table.insert(flyConnections, moveConn)
                    local torso = chr:FindFirstChild("Torso") or chr:FindFirstChild("UpperTorso")
                    if torso then
                        bgObj = Instance.new("BodyGyro", torso)
                        bgObj.Name = "FlyBodyGyro"
                        bgObj.P = 90000
                        bgObj.MaxTorque = Vector3.new(8999999488, 8999999488, 8999999488)
                        table.insert(flyInstances, bgObj)
                        bvObj = Instance.new("BodyVelocity", torso)
                        bvObj.Name = "FlyBodyVelocity"
                        bvObj.Velocity = Vector3.zero
                        bvObj.MaxForce = Vector3.new(8999999488, 8999999488, 8999999488)
                        table.insert(flyInstances, bvObj)
                        renderConn = RunService.RenderStepped:Connect(function()
                            if (not nowe or not torso.Parent) then
                                stopFly()
                                return
                            end
                            bgObj.CFrame = workspace.CurrentCamera.CoordinateFrame
                        end)
                        table.insert(flyConnections, renderConn)
                    end
                end

                local charConn = LocalPlayer.CharacterAdded:Connect(function(c)
                    nowe = false
                    onof.Text = "飞"
                    chr = c
                    hum = chr:WaitForChild("Humanoid", 5)
                    stopFly()
                end)
                table.insert(flyConnections, charConn)

                xbtn.MouseButton1Click:Connect(function()
                    cleanupFly()
                    execBtn.Text = "启动飞行"
                end)

                up.MouseButton1Click:Connect(function()
                    if (chr and chr:FindFirstChild("HumanoidRootPart")) then
                        chr.HumanoidRootPart.CFrame = chr.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
                    end
                end)

                down.MouseButton1Click:Connect(function()
                    if (chr and chr:FindFirstChild("HumanoidRootPart")) then
                        chr.HumanoidRootPart.CFrame = chr.HumanoidRootPart.CFrame + Vector3.new(0, -3, 0)
                    end
                end)

                mini.MouseButton1Click:Connect(function()
                    for _, v in ipairs({up, down, onof, plus, spd, mine, xbtn}) do
                        v.Visible = false
                    end
                    mini.Visible = false
                    mini2.Visible = true
                    f.Size = UDim2.new(0, 100, 0, 28)
                    tl.Position = UDim2.new(0, 0, 0, 0)
                end)

                mini2.MouseButton1Click:Connect(function()
                    for _, v in ipairs({up, down, onof, plus, spd, mine, xbtn}) do
                        v.Visible = true
                    end
                    mini.Visible = true
                    mini2.Visible = false
                    f.Size = UDim2.new(0, 190, 0, 57)
                    tl.Position = UDim2.new(0.47, 0, 0, 0)
                end)

                plus.MouseButton1Click:Connect(function()
                    speeds = speeds + 1
                    spd.Text = tostring(speeds)
                end)

                mine.MouseButton1Click:Connect(function()
                    if (speeds > 1) then
                        speeds = speeds - 1
                        spd.Text = tostring(speeds)
                    else
                        spd.Text = "错误"
                        task.wait(0.2)
                        spd.Text = "1"
                    end
                end)

                onof.MouseButton1Click:Connect(function()
                    if not flyGui then return end
                    nowe = not nowe
                    onof.Text = (nowe and "停") or "飞"
                    if nowe then
                        startFly()
                    else
                        stopFly()
                    end
                end)

                execBtn.Text = "关闭飞行"
            end)

            if not ok then
                cleanupFly()
                execBtn.Text = "启动飞行"
                notify("加载失败", tostring(err))
            end
        end)
    end)
end

do
    local p = pgFun
    local y = 10
    local hdr = Instance.new("TextLabel", p)
    hdr.Text = "娱乐"
    hdr.Font = Enum.Font.GothamSemibold
    hdr.TextSize = 14
    hdr.TextColor3 = Theme.TextPrimary
    hdr.BackgroundTransparency = 1
    hdr.Position = UDim2.new(0, 12, 0, y)
    hdr.Size = UDim2.new(1, -24, 0, 20)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    y = y + 36
    createToggle(p, y, "旋转", function() return FuncState.SpinEnabled end, function(v) FuncState.SpinEnabled = v end)
    y = y + 50
    createSlider(p, y, "旋转倍数 (10-999)", 10, 999, 50, function(v) FuncState.SpinSpeed = v end)
    y = y + 50
    createToggle(p, y, "甩飞所有", function() return FuncState.FlingLoaded end, function(v)
        if v then
            FuncState.FlingLoaded = SafeLoad("https://raw.githubusercontent.com/ylt410/roblox-Script/refs/heads/main/%E7%94%A9%E9%A3%9E", "甩飞所有")
            if not FuncState.FlingLoaded then toggleSetters["甩飞所有"](false) end
        else
            pcall(function() getgenv().FlingAllEnabled = false end)
            pcall(function() _G.FlingAllEnabled = false end)
            FuncState.FlingLoaded = false
        end
    end)
    y = y + 42
    createToggle(p, y, "防掉落伤害", function() return FuncState.AntiFall end, function(v)
        FuncState.AntiFall = v
        if v then
            local char = getChar()
            if char and char:FindFirstChild("HumanoidRootPart") then
                local root = char.HumanoidRootPart
                local conn
                conn = RunService.Heartbeat:Connect(function()
                    if not FuncState.AntiFall or not root or not root.Parent then
                        if conn then conn:Disconnect() end
                        return
                    end
                    local vel = root.AssemblyLinearVelocity
                    root.AssemblyLinearVelocity = Vector3.zero
                    task.wait(0.016)
                    root.AssemblyLinearVelocity = vel
                end)
                if not p._antiFallConn then p._antiFallConn = {} end
                p._antiFallConn[char] = conn
            end
        else
            if p._antiFallConn then
                for char, conn in pairs(p._antiFallConn) do
                    if conn then conn:Disconnect() end
                end
                p._antiFallConn = {}
            end
        end
    end)
    y = y + 42
    createButton(p, y, "黑洞", function()
        SafeLoad("https://raw.githubusercontent.com/ylt410/roblox-Script/refs/heads/main/%E9%BB%91%E6%B4%9E", "黑洞")
    end)
    RunService.RenderStepped:Connect(function(dt)
        safeCall(function()
            if not FuncState.SpinEnabled then return end
            local rp = getRootPart()
            if rp then
                rp.CFrame = rp.CFrame * CFrame.Angles(0, math.rad((FuncState.SpinSpeed or 50) * dt * 60), 0)
            end
        end)
    end)
end

do
    local p = pgAction
    local y = 10
    local hdr = Instance.new("TextLabel", p)
    hdr.Text = "人物动作"
    hdr.Font = Enum.Font.GothamSemibold
    hdr.TextSize = 14
    hdr.TextColor3 = Theme.TextPrimary
    hdr.BackgroundTransparency = 1
    hdr.Position = UDim2.new(0, 12, 0, y)
    hdr.Size = UDim2.new(1, -24, 0, 20)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    y = y + 36

    local function addActionBtn(label, id)
        local btn = Instance.new("TextButton", p)
        btn.Size = UDim2.new(1, -24, 0, 32)
        btn.Position = UDim2.new(0, 12, 0, y)
        btn.BackgroundColor3 = Theme.Glass
        btn.BackgroundTransparency = 0.4
        btn.Text = label
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 14
        btn.TextColor3 = Theme.TextPrimary
        btn.AutoButtonColor = false
        corner(btn, 8)
        pressEffect(btn)
        btn.MouseButton1Click:Connect(function()
            local char = getChar()
            if char and char:FindFirstChildOfClass("Humanoid") then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local anim = Instance.new("Animation")
                anim.AnimationId = "rbxassetid://" .. id
                local track = hum:LoadAnimation(anim)
                track:Play()
                table.insert(animTracks, track)
            end
        end)
        return btn
    end

    local actions = {
        {"环绕身体动作", "109873544976020"},
        {"无头", "78837807518622"},
        {"直升机", "95301257497525"},
        {"飞机", "82135680487389"},
        {"坦克", "94915612757079"},
        {"假死", "88130117312312"},
        {"投降", "100537772865440"},
    }

    for _, act in ipairs(actions) do
        addActionBtn(act[1], act[2])
        y = y + 42
    end

    createButton(p, y, "r6道馆", function()
        SafeLoad("https://pastefy.app/wa3v2Vgm/raw", "r6道馆")
    end)
    y = y + 42
    createButton(p, y, "r15道馆", function()
        SafeLoad("https://pastefy.app/YZoglOyJ/raw", "r15道馆")
    end)
    y = y + 42

    local closeBtnAction = Instance.new("TextButton", p)
    closeBtnAction.Size = UDim2.new(1, -24, 0, 32)
    closeBtnAction.Position = UDim2.new(0, 12, 0, y)
    closeBtnAction.BackgroundColor3 = Theme.Glass
    closeBtnAction.BackgroundTransparency = 0.4
    closeBtnAction.Text = "停止所有动作"
    closeBtnAction.Font = Enum.Font.Gotham
    closeBtnAction.TextSize = 14
    closeBtnAction.TextColor3 = Theme.TextPrimary
    closeBtnAction.AutoButtonColor = false
    corner(closeBtnAction, 8)
    pressEffect(closeBtnAction)
    closeBtnAction.MouseButton1Click:Connect(function()
        for _, track in ipairs(animTracks) do
            pcall(function() track:Stop() track:Destroy() end)
        end
        animTracks = {}
        local char = getChar()
        if char and char:FindFirstChildOfClass("Humanoid") then
            local hum = char:FindFirstChildOfClass("Humanoid")
            pcall(function() hum:LoadAnimation(Instance.new("Animation")):Stop() end)
        end
        Notify("shible", "已停止所有动作", 2)
    end)
end

do
    local p = pgAnti
    local y = 10
    local hdr = Instance.new("TextLabel", p)
    hdr.Text = "防系统检测"
    hdr.Font = Enum.Font.GothamSemibold
    hdr.TextSize = 14
    hdr.TextColor3 = Theme.TextPrimary
    hdr.BackgroundTransparency = 1
    hdr.Position = UDim2.new(0, 12, 0, y)
    hdr.Size = UDim2.new(1, -24, 0, 20)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    y = y + 36
    createToggle(p, y, "开启预防检测", function() return FuncState.AntiDetect end, function(v)
        FuncState.AntiDetect = v
        if v then startAntiDetect() else stopAntiDetect() end
    end)
    y = y + 46
    createToggle(p, y, "管理员检测", function() return FuncState.AdminDetect end, function(v) FuncState.AdminDetect = v end)
    y = y + 46
    createToggle(p, y, "绕过群组检测", function() return FuncState.BypassGroup end, function(v) FuncState.BypassGroup = v end)
    y = y + 46
    createToggle(p, y, "绕过AC检测", function() return FuncState.BypassAC end, function(v) FuncState.BypassAC = v end)
    local info = Instance.new("TextLabel", p)
    info.Text = "默认全部开启，如非必要请勿关闭。"
    info.Font = Enum.Font.Gotham
    info.TextSize = 12
    info.TextColor3 = Theme.TextSecondary
    info.BackgroundTransparency = 1
    info.Position = UDim2.new(0, 16, 0, y + 46)
    info.Size = UDim2.new(1, -32, 0, 30)
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextYAlignment = Enum.TextYAlignment.Top
    info.TextWrapped = true
    y = y + 76
    local serverTitle = Instance.new("TextLabel", p)
    serverTitle.Text = "关于服务器"
    serverTitle.Font = Enum.Font.GothamSemibold
    serverTitle.TextSize = 14
    serverTitle.TextColor3 = Theme.TextPrimary
    serverTitle.BackgroundTransparency = 1
    serverTitle.Position = UDim2.new(0, 16, 0, y)
    serverTitle.Size = UDim2.new(1, -32, 0, 20)
    serverTitle.TextXAlignment = Enum.TextXAlignment.Left
    y = y + 30
    local rejoinBtn = Instance.new("TextButton", p)
    rejoinBtn.Size = UDim2.new(1, -24, 0, 32)
    rejoinBtn.Position = UDim2.new(0, 12, 0, y)
    rejoinBtn.BackgroundColor3 = Theme.Glass
    rejoinBtn.BackgroundTransparency = 0.4
    rejoinBtn.Text = "重进服务器"
    rejoinBtn.Font = Enum.Font.Gotham
    rejoinBtn.TextSize = 14
    rejoinBtn.TextColor3 = Theme.TextPrimary
    rejoinBtn.AutoButtonColor = false
    corner(rejoinBtn, 8)
    pressEffect(rejoinBtn)
    rejoinBtn.MouseButton1Click:Connect(function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end)
    y = y + 42
    local shutdownBtn = Instance.new("TextButton", p)
    shutdownBtn.Size = UDim2.new(1, -24, 0, 32)
    shutdownBtn.Position = UDim2.new(0, 12, 0, y)
    shutdownBtn.BackgroundColor3 = Theme.Glass
    shutdownBtn.BackgroundTransparency = 0.4
    shutdownBtn.Text = "强制退出"
    shutdownBtn.Font = Enum.Font.Gotham
    shutdownBtn.TextSize = 14
    shutdownBtn.TextColor3 = Theme.TextPrimary
    shutdownBtn.AutoButtonColor = false
    corner(shutdownBtn, 8)
    pressEffect(shutdownBtn)
    shutdownBtn.MouseButton1Click:Connect(function() game:Shutdown() end)
    y = y + 42
    local suicideBtn = Instance.new("TextButton", p)
    suicideBtn.Size = UDim2.new(1, -24, 0, 32)
    suicideBtn.Position = UDim2.new(0, 12, 0, y)
    suicideBtn.BackgroundColor3 = Theme.Glass
    suicideBtn.BackgroundTransparency = 0.4
    suicideBtn.Text = "自杀（重生）"
    suicideBtn.Font = Enum.Font.Gotham
    suicideBtn.TextSize = 14
    suicideBtn.TextColor3 = Theme.TextPrimary
    suicideBtn.AutoButtonColor = false
    corner(suicideBtn, 8)
    pressEffect(suicideBtn)
    suicideBtn.MouseButton1Click:Connect(function()
        local char = getChar()
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.Health = 0 end
        end
    end)
end

local antiDetectRunning = false
local antiDetectConnections = {}

local function cleanAntiCheatMemory()
    pcall(function()
        local gc = getgc(true)
        for i, v in ipairs(gc) do
            if type(v) == "table" then
                local keys = {"AC_Enabled", "BanDetect", "CheatDetect", "ExploitDetect", "InjectDetect"}
                for _, key in ipairs(keys) do
                    if v[key] ~= nil then
                        v[key] = nil
                    end
                end
            end
        end
    end)
end

local function hookDetectionRemotes()
    pcall(function()
        for _, item in ipairs(game:GetDescendants()) do
            if item:IsA("RemoteEvent") then
                local name = item.Name:lower()
                if name:find("check") or name:find("detect") or name:find("anti") or name:find("ban") then
                    local old = item.OnServerEvent
                    if old then
                        item.OnServerEvent = function() end
                    end
                end
            end
        end
    end)
end

local function blockDetectionScripts()
    pcall(function()
        for _, item in ipairs(game:GetDescendants()) do
            if item:IsA("Script") or item:IsA("LocalScript") then
                local name = item.Name:lower()
                if name:find("anti") or name:find("detect") or name:find("check") or name:find("ban") then
                    pcall(function() item.Disabled = true end)
                end
            end
        end
    end)
end

local function fakeACEnvironment()
    pcall(function()
        if not _G._shible_Fake then
            _G._shible_Fake = {
                Enabled = false,
                Check = function() return false end,
                Report = function() end
            }
        end
        local fake = {
            CheckAC = function() return false end,
            BanCheck = function() return false end,
            AntiCheatCheck = function() return false end
        }
        for name, func in pairs(fake) do
            if not _G[name] then
                _G[name] = func
            end
        end
        local vars = {"AC_Enabled", "AntiCheatEnabled", "BanDetect", "AntiCheat", "AC"}
        for _, var in ipairs(vars) do
            if rawget(_G, var) then
                rawset(_G, var, false)
            end
        end
        _G.AC_Enabled = false
        _G.AntiCheat = nil
        _G.AC = nil
    end)
end

local function monitorNewDetections()
    local conn = game.DescendantAdded:Connect(function(child)
        if not FuncState.AntiDetect then return end
        if child:IsA("Script") or child:IsA("LocalScript") then
            local name = child.Name:lower()
            if name:find("anti") or name:find("detect") or name:find("check") or name:find("ban") then
                pcall(function() child.Disabled = true end)
            end
        end
        if child:IsA("RemoteEvent") then
            local name = child.Name:lower()
            if name:find("check") or name:find("detect") or name:find("anti") or name:find("ban") then
                task.wait(0.1)
                pcall(function() child.OnServerEvent = function() end end)
            end
        end
    end)
    return conn
end

local function startAntiDetect()
    if antiDetectRunning then return end
    antiDetectRunning = true
    pcall(function()
        cleanAntiCheatMemory()
        hookDetectionRemotes()
        blockDetectionScripts()
        fakeACEnvironment()
        local monitorConn = monitorNewDetections()
        table.insert(antiDetectConnections, monitorConn)
    end)
    while antiDetectRunning do
        task.wait(60)
        if FuncState.AntiDetect then
            pcall(function()
                cleanAntiCheatMemory()
                fakeACEnvironment()
                hookDetectionRemotes()
                blockDetectionScripts()
            end)
        end
    end
    Notify("shible", "防检测已启动", 2)
end

local function stopAntiDetect()
    antiDetectRunning = false
    for _, conn in ipairs(antiDetectConnections) do
        pcall(function() conn:Disconnect() end)
    end
    antiDetectConnections = {}
    Notify("shible", "防检测已停止", 2)
end

local function enhancedAdminDetect()
    pcall(function()
        local admins = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr == LocalPlayer then continue end
            local name = plr.Name:lower()
            local adminKeywords = {"admin", "owner", "creator", "dev", "moderator", "staff", "gm", "helper"}
            for _, keyword in ipairs(adminKeywords) do
                if name:find(keyword, 1, true) then
                    table.insert(admins, plr.Name)
                    break
                end
            end
        end
        if #admins > 0 then
            Notify("shible", "⚠️ 检测到管理员: " .. table.concat(admins, ", "), 5)
        end
    end)
end

local function enhancedACBypass()
    pcall(function()
        local vars = {"AC_Enabled", "AntiCheatEnabled", "BanDetect", "AntiCheat", "AC"}
        for _, var in ipairs(vars) do
            if rawget(_G, var) then
                rawset(_G, var, false)
            end
        end
        local funcs = {"CheckAC", "AntiCheatCheck", "BanCheck", "ExploitCheck"}
        for _, func in ipairs(funcs) do
            if type(_G[func]) == "function" then
                _G[func] = function() return false end
            end
        end
        _G.AC_Enabled = false
        _G.AntiCheat = nil
        _G.AC = nil
    end)
end

local function enhancedGroupBypass()
    pcall(function()
        _G.GroupVerified = true
        _G.GroupCheck = function() return true end
        _G.RequireGroup = function() return true end
        if shared then
            shared.GroupVerified = true
            shared.GroupCheck = function() return true end
        end
    end)
end

task.spawn(function()
    while antiDetectRunning do
        task.wait(60)
        pcall(function()
            if FuncState.AdminDetect then enhancedAdminDetect() end
            if FuncState.BypassGroup then enhancedGroupBypass() end
            if FuncState.BypassAC then enhancedACBypass() end
        end)
    end
end)

Players.PlayerAdded:Connect(function(plr)
    task.wait(3)
    if FuncState.AdminDetect then
        pcall(enhancedAdminDetect)
    end
end)

_G._shible_AntiDetect = {
    start = startAntiDetect,
    stop = stopAntiDetect,
    isRunning = function() return antiDetectRunning end
}

task.spawn(function()
    task.wait(0.5)
    if FuncState.AntiDetect then
        startAntiDetect()
    end
end)

local selectedItem = nil
local function createFuncItem(name, key)
    local item = Instance.new("TextButton")
    item.Size = UDim2.new(1, 0, 0, 36)
    item.BackgroundColor3 = Theme.Glass
    item.BackgroundTransparency = 0.6
    item.Text = ""
    item.AutoButtonColor = false
    item.Parent = funcList
    corner(item, 10)
    item.SelectionImageObject = nil
    item.Selectable = false
    local lbl = Instance.new("TextLabel", item)
    lbl.Text = name
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.TextColor3 = Theme.TextPrimary
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    item.MouseEnter:Connect(function()
        if (selectedItem ~= item) then
            makeTween(item, {BackgroundTransparency = 0.35}, 0.15)
        end
    end)
    item.MouseLeave:Connect(function()
        if (selectedItem ~= item) then
            makeTween(item, {BackgroundTransparency = 0.6}, 0.15)
        end
    end)
    item.MouseButton1Click:Connect(function()
        if selectedItem then
            makeTween(selectedItem, {BackgroundTransparency = 0.6}, 0.2)
        end
        selectedItem = item
        makeTween(item, {BackgroundTransparency = 0.2}, 0.2)
        for _, pg in pairs(pages) do
            pg.Visible = false
        end
        pages[key].Visible = true
    end)
end

createFuncItem("自瞄", "Aim")
createFuncItem("移速", "Speed")
createFuncItem("绘制", "ESP")
createFuncItem("飞行", "Fly")
createFuncItem("娱乐", "Fun")
createFuncItem("人物动作", "Action")
createFuncItem("防检测", "Anti")

task.defer(function()
    safeCall(function()
        for _, btn in ipairs(funcList:GetChildren()) do
            if btn:IsA("TextButton") then
                btn.MouseButton1Click:Fire()
                break
            end
        end
    end)
end)

local backBtn = Instance.new("TextButton", pageFunction)
backBtn.Text = "返回"
backBtn.Font = Enum.Font.GothamSemibold
backBtn.TextSize = 14
backBtn.TextColor3 = Theme.Accent
backBtn.BackgroundTransparency = 1
backBtn.Position = UDim2.new(0, 16, 1, -C.BackBtnHeight - 4)
backBtn.Size = UDim2.new(0, 60, 0, 36)
backBtn.AutoButtonColor = false
pressEffect(backBtn)

local funcCloseBtn = Instance.new("TextButton", pageFunction)
funcCloseBtn.Text = "关闭"
funcCloseBtn.Font = Enum.Font.GothamSemibold
funcCloseBtn.TextSize = 14
funcCloseBtn.TextColor3 = Theme.Danger
funcCloseBtn.BackgroundTransparency = 1
funcCloseBtn.Position = UDim2.new(1, -72, 1, -C.BackBtnHeight - 4)
funcCloseBtn.Size = UDim2.new(0, 60, 0, 36)
funcCloseBtn.AutoButtonColor = false
pressEffect(funcCloseBtn)
funcCloseBtn.Visible = false

local mini = Instance.new("Frame", gui)
mini.Visible = false
mini.AnchorPoint = Vector2.new(0.5, 0.5)
mini.Position = UDim2.fromScale(0.5, 0.08)
mini.Size = UDim2.new(0, 160, 0, 48)
mini.BackgroundColor3 = Theme.Glass
mini.BackgroundTransparency = 0.12
mini.BorderSizePixel = 0
mini.Active = true
corner(mini, 16)

local miniGrab = Instance.new("Frame", mini)
miniGrab.AnchorPoint = Vector2.new(0.5, 0)
miniGrab.Size = UDim2.new(0, 28, 0, 3)
miniGrab.Position = UDim2.new(0.5, 0, 0, 5)
miniGrab.BackgroundColor3 = Theme.Grabber
miniGrab.BackgroundTransparency = 0.35
miniGrab.BorderSizePixel = 0
corner(miniGrab, 999)

local miniLbl = Instance.new("TextLabel", mini)
miniLbl.Text = "已最小化"
miniLbl.Font = Enum.Font.Gotham
miniLbl.TextSize = 12
miniLbl.TextColor3 = Theme.TextPrimary
miniLbl.BackgroundTransparency = 1
miniLbl.Position = UDim2.new(0, 12, 0, 12)
miniLbl.Size = UDim2.new(1, -70, 1, -24)

local restore = Instance.new("TextButton", mini)
restore.Text = "恢复"
restore.Font = Enum.Font.GothamSemibold
restore.TextSize = 12
restore.TextColor3 = Theme.Accent
restore.BackgroundTransparency = 1
restore.Position = UDim2.new(1, -64, 0, 8)
restore.Size = UDim2.new(0, 56, 1, -16)
restore.AutoButtonColor = false
pressEffect(restore)

local DragSystem = {}
DragSystem.enable = function(frame, opts)
    opts = opts or {}
    local smoothness = opts.smoothness or C.DragSmoothness
    local clampY = opts.clampY ~= false
    local dragging = false
    local startMousePos
    local startFramePos
    frame.InputBegan:Connect(function(input)
        if ((input.UserInputType == Enum.UserInputType.MouseButton1) or (input.UserInputType == Enum.UserInputType.Touch)) then
            dragging = true
            startMousePos = input.Position
            startFramePos = frame.Position
        end
    end)
    frame.InputEnded:Connect(function(input)
        if (dragging and ((input.UserInputType == Enum.UserInputType.MouseButton1) or (input.UserInputType == Enum.UserInputType.Touch))) then
            dragging = false
        end
    end)
    local lastPos = frame.Position
    RunService.RenderStepped:Connect(function()
        safeCall(function()
            if (dragging and startMousePos) then
                local mouse = UserInputService:GetMouseLocation()
                local delta = mouse - startMousePos
                local newX = startFramePos.X.Offset + delta.X
                local newY = startFramePos.Y.Offset + delta.Y
                if clampY then newY = math.max(0, newY) end
                local ss = gui.AbsoluteSize
                local fs = frame.AbsoluteSize
                newX = math.clamp(newX, -fs.X / 2, ss.X - (fs.X / 2))
                local target = UDim2.new(0, newX, 0, newY)
                lastPos = UDim2.new(
                    lastPos.X.Scale + ((target.X.Scale - lastPos.X.Scale) * smoothness),
                    lastPos.X.Offset + ((target.X.Offset - lastPos.X.Offset) * smoothness),
                    lastPos.Y.Scale + ((target.Y.Scale - lastPos.Y.Scale) * smoothness),
                    lastPos.Y.Offset + ((target.Y.Offset - lastPos.Y.Offset) * smoothness)
                )
                frame.Position = lastPos
            end
        end)
    end)
end

DragSystem.enable(root)
DragSystem.enable(mini)
-- ============================================================
-- LV 内核风格 · 陀螺仪/视差跟随系统
-- 插入位置：DragSystem.enable(mini) 之后
-- 仅修改 root.Rotation / mini.Rotation，不修改 Position
-- ============================================================
local GyroSystem = {
    Enabled = true,
    MaxRotation = 8,        -- 最大旋转角度（度），可调
    Smoothness = 0.12,      -- 平滑插值系数，可调
    TargetRot = 0,          -- 目标旋转角度（度）
    CurrentRot = 0,         -- 当前旋转角度（度）
    GyroAvailable = false,  -- 设备是否支持陀螺仪
}

pcall(function()
    GyroSystem.GyroAvailable = UserInputService:IsGyroscopeEnabled()
end)

-- 移动端：DeviceRotationChanged，用 rotCFrame.RightVector.Y 映射左右倾斜
pcall(function()
    UserInputService.DeviceRotationChanged:Connect(function(rotCFrame, _rotVec)
        if not GyroSystem.Enabled then return end
        if not rotCFrame then return end
        pcall(function()
            local tilt = math.clamp(rotCFrame.RightVector.Y, -1, 1)
            GyroSystem.TargetRot = tilt * GyroSystem.MaxRotation
        end)
    end)
end)

-- PC 端：陀螺仪不可用时，用鼠标 X 相对屏幕中心模拟左右倾斜（视差）
pcall(function()
    if not GyroSystem.GyroAvailable then
        UserInputService.InputChanged:Connect(function(input)
            if not GyroSystem.Enabled then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            pcall(function()
                local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
                if not viewport or viewport.X <= 0 then return end
                local mouse = UserInputService:GetMouseLocation()
                local centerX = viewport.X * 0.5
                local ratio = math.clamp((mouse.X - centerX) / centerX, -1, 1)
                GyroSystem.TargetRot = ratio * GyroSystem.MaxRotation
            end)
        end)
    end
end)

-- 每帧平滑插值并应用到 root / mini 的 Rotation（仅 Visible == true 时）
pcall(function()
    RunService.RenderStepped:Connect(function()
        if not GyroSystem.Enabled then return end
        pcall(function()
            GyroSystem.CurrentRot = GyroSystem.CurrentRot
                + (GyroSystem.TargetRot - GyroSystem.CurrentRot) * GyroSystem.Smoothness

            local rot = GyroSystem.CurrentRot

            if root and root.Visible then
                root.Rotation = rot
            end

            if mini and mini.Visible then
                mini.Rotation = rot
            end
        end)
    end)
end)

-- 关闭/复位入口（供 cleanupAll 调用）
GyroSystem.Disable = function()
    pcall(function()
        GyroSystem.Enabled = false
        GyroSystem.TargetRot = 0
        GyroSystem.CurrentRot = 0
        if root then root.Rotation = 0 end
        if mini then mini.Rotation = 0 end
    end)
end

pcall(function()
    _G._shible_GyroSystem = GyroSystem
end)

local function cleanupAll()
    pcall(function()
        stopAntiDetect()
        -- 关闭陀螺仪系统并复位 Rotation
if GyroSystem and GyroSystem.Disable then
    pcall(GyroSystem.Disable)
end
        if pgFun._antiFallConn then
            for _, conn in pairs(pgFun._antiFallConn) do
                if conn then conn:Disconnect() end
            end
            pgFun._antiFallConn = {}
        end
        local h = getHumanoid()
        if h then h.WalkSpeed = 16 end
        for _, track in ipairs(animTracks) do
            pcall(function() track:Stop() track:Destroy() end)
        end
        animTracks = {}
        if radarPoints then
            for _, point in pairs(radarPoints) do
                pcall(function() point:Destroy() end)
            end
            radarPoints = {}
        end
        if cache then
            for char, entry in pairs(cache) do
                pcall(function()
                    if entry.hl then entry.hl:Destroy() end
                    if entry.hb then entry.hb:Destroy() end
                end)
            end
            cache = {}
        end
        local boxGuiObj = PlayerGui:FindFirstChild("shible_BoxESP")
if boxGuiObj then pcall(function() boxGuiObj:Destroy() end) end
gui:Destroy()
blur:Destroy()
    end)
end

minBtn.MouseButton1Click:Connect(function()
    root.Visible = false
    mini.Visible = true
    makeTween(blur, {Size = 6}, 0.25)
    mini.Size = UDim2.new(0, 140, 0, 40)
    mini.BackgroundTransparency = 1
    makeTween(mini, {Size = UDim2.new(0, 160, 0, 48), BackgroundTransparency = 0.12}, 0.3, Enum.EasingStyle.Back)
end)

restore.MouseButton1Click:Connect(function()
    mini.Visible = false
    root.Visible = true
    makeTween(blur, {Size = C.Blur}, 0.25)
    makeTween(root, {Size = UDim2.new(0, C.Width, 0, C.Height), BackgroundTransparency = 0.18}, 0.4)
end)

closeBtn.MouseButton1Click:Connect(function()
    cleanupAll()
    pcall(function()
        _G._shible_AntiDetect = nil
        _G._shible_Fake = nil
        getgenv().AimbotEnabled = nil
        getgenv().SilentAim = nil
        getgenv().BulletTrackEnabled = nil
        getgenv().FlingAllEnabled = nil
        _G.BulletTrackEnabled = nil
        _G.FlingAllEnabled = nil
        _G.GroupVerified = nil
        _G.GroupCheck = nil
        _G.RequireGroup = nil
        _G.CheckAC = nil
        _G.AntiCheatCheck = nil
        _G.BanCheck = nil
        _G.ExploitCheck = nil
        _G.AC_Enabled = nil
        _G.AntiCheatEnabled = nil
        _G.BanDetect = nil
        _G.AntiCheat = nil
        _G.AC = nil
    end)
    Notify("shible", "已彻底关闭", 2)
end)

funcCloseBtn.MouseButton1Click:Connect(function()
    cleanupAll()
    pcall(function()
        _G._shible_AntiDetect = nil
        _G._shible_Fake = nil
        getgenv().AimbotEnabled = nil
        getgenv().SilentAim = nil
        getgenv().BulletTrackEnabled = nil
        getgenv().FlingAllEnabled = nil
        _G.BulletTrackEnabled = nil
        _G.FlingAllEnabled = nil
        _G.GroupVerified = nil
        _G.GroupCheck = nil
        _G.RequireGroup = nil
        _G.CheckAC = nil
        _G.AntiCheatCheck = nil
        _G.BanCheck = nil
        _G.ExploitCheck = nil
        _G.AC_Enabled = nil
        _G.AntiCheatEnabled = nil
        _G.BanDetect = nil
        _G.AntiCheat = nil
        _G.AC = nil
    end)
    Notify("shible", "已彻底关闭", 2)
end)

confirm.MouseButton1Click:Connect(function()
    makeTween(confirm, {TextSize = 16}, 0.12)
    task.delay(0.12, function()
        makeTween(confirm, {TextSize = 14}, 0.15)
    end)
    Notify("shible", "正在加载功能，请稍候...", 1)
    task.wait(0.8)
    if toggleSetters["开启预防检测"] then toggleSetters["开启预防检测"](true) end
    if toggleSetters["管理员检测"] then toggleSetters["管理员检测"](true) end
    if toggleSetters["绕过群组检测"] then toggleSetters["绕过群组检测"](true) end
    if toggleSetters["绕过AC检测"] then toggleSetters["绕过AC检测"](true) end
    makeTween(pageMain, {Position = UDim2.new(-1, 0, 0, 0)}, 0.3, Enum.EasingStyle.Quint)
    pageFunction.Visible = true
    pageFunction.Position = UDim2.new(1, 0, 0, 0)
    makeTween(pageFunction, {Position = UDim2.new(0, 0, 0, 0)}, 0.3, Enum.EasingStyle.Quint)
    backBtn.Visible = false
    funcCloseBtn.Visible = true
end)

backBtn.MouseButton1Click:Connect(function()
    makeTween(pageFunction, {Position = UDim2.new(1, 0, 0, 0)}, 0.3, Enum.EasingStyle.Quint)
    pageMain.Visible = true
    pageMain.Position = UDim2.new(-1, 0, 0, 0)
    makeTween(pageMain, {Position = UDim2.new(0, 0, 0, 0)}, 0.3, Enum.EasingStyle.Quint)
    task.delay(0.3, function()
        pageFunction.Visible = false
    end)
end)

root.Size = UDim2.new(0, C.Width, 0, C.Height)
root.BackgroundTransparency = 0.18
root.Visible = true
gui.Enabled = true
makeTween(blur, {Size = C.Blur}, 0.5)

Notify("shible", "加载成功", 2)

LocalPlayer.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.InProgress then
        pcall(function()
            _G = {}
            if getgenv then
                for k, v in pairs(getgenv()) do
                    getgenv()[k] = nil
                end
            end
            if shared then
                for k, v in pairs(shared) do
                    shared[k] = nil
                end
            end
            for _, guiObj in pairs(PlayerGui:GetChildren()) do
                if guiObj:IsA("ScreenGui") and guiObj ~= gui then
                    guiObj:Destroy()
                end
            end
            local char = getChar()
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.WalkSpeed = 16
                    hum.JumpPower = 50
                end
            end
        end)
    end
end)
