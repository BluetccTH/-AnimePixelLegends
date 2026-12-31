--[[
    AOI HUB — EDITION v4.0 (FULL UPGRADE)
    Install: StarterPlayer > StarterPlayerScripts as a LocalScript
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local savedMouseBehavior = UserInputService.MouseBehavior
local savedMouseIconEnabled = UserInputService.MouseIconEnabled

local function keepCursorFree()
    if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end
    UserInputService.MouseIconEnabled = true
end

keepCursorFree()

local VERSION = "4.0.0"
local LOGO_IMAGE = "rbxthumb://type=Asset&id=114908928388682&w=420&h=420"
local GUI_NAME = "AoiHubUI"

local Theme = {
    Background = Color3.fromRGB(5, 9, 19),
    Surface = Color3.fromRGB(10, 18, 34),
    Raised = Color3.fromRGB(16, 31, 55),
    Card = Color3.fromRGB(11, 21, 39),
    Border = Color3.fromRGB(39, 67, 105),
    Text = Color3.fromRGB(244, 248, 255),
    Muted = Color3.fromRGB(147, 171, 202),
    Accent = Color3.fromRGB(34, 105, 211),
    Bright = Color3.fromRGB(124, 190, 255),
    Cyan = Color3.fromRGB(91, 220, 255),
    Pink = Color3.fromRGB(255, 125, 198),
    Danger = Color3.fromRGB(135, 43, 70),
    Green = Color3.fromRGB(95, 224, 169),
    Purple = Color3.fromRGB(155, 110, 255),
}

for _, oldName in ipairs({
    GUI_NAME,
    "AoiSafeHaven",
    "AoiHub",
    "Aoi Hub",
    "BlueCoreUI",
    "BlueCore",
}) do
    local oldGui = PlayerGui:FindFirstChild(oldName)
    if oldGui then
        oldGui:Destroy()
    end
end

local function create(className, parent, properties)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(parent, radius)
    return create("UICorner", parent, {
        CornerRadius = UDim.new(0, radius or 10),
    })
end

local function addStroke(parent, color, transparency, thickness)
    return create("UIStroke", parent, {
        Color = color or Theme.Border,
        Transparency = transparency or 0.25,
        Thickness = thickness or 1,
    })
end

local function addLabel(parent, text, size, color, position, dimensions, font)
    return create("TextLabel", parent, {
        BackgroundTransparency = 1,
        Position = position or UDim2.fromOffset(0, 0),
        Size = dimensions or UDim2.new(1, 0, 0, 20),
        Font = font or Enum.Font.Gotham,
        Text = text or "",
        TextColor3 = color or Theme.Text,
        TextSize = size or 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = false,
    })
end

local function animate(object, duration, properties, style)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

local function getPointerPosition(input, inputMode)
    if inputMode == "Mouse" then
        return UserInputService:GetMouseLocation()
    end
    return Vector2.new(input.Position.X, input.Position.Y)
end

local function makePill(parent, text, x, y, width, accent)
    local pill = create("Frame", parent, {
        BackgroundColor3 = accent or Theme.Raised,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, 22),
    })
    addCorner(pill, 7)
    addStroke(pill, accent or Theme.Border, 0.55)

    addLabel(pill, text, 8, Theme.Text, UDim2.fromOffset(9, 0), UDim2.new(1, -18, 1, 0), Enum.Font.GothamBold)
    return pill
end

-- ==========================================
-- SYSTEMS: FLY, MOVEMENT, NOCLIP, INF JUMP
-- ==========================================

local defaultGravity = workspace.Gravity

local FlyState = {
    Enabled = false,
    Speed = 50,
}

local MovementSettings = {
    WalkSpeed = 16,
    JumpPower = 50,
    Gravity = math.floor(defaultGravity),
    NoClip = false,
    InfiniteJump = false,
}

local flyAttachment: Attachment? = nil
local flyLinearVel: LinearVelocity? = nil
local flyAlignOri: AlignOrientation? = nil
local flyConnection: RBXScriptConnection? = nil
local noclipConnection: RBXScriptConnection? = nil

local function resetCharacterPhysics(character: Model?)
    if not character then
        return
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
    local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if root then
        for _, child in ipairs(root:GetChildren()) do
            if child.Name == "AoiFlyAttachment" or child.Name == "AoiFlyVelocity" or child.Name == "AoiFlyAlign" then
                child:Destroy()
            end
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

local function cleanupFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    if flyLinearVel then
        flyLinearVel:Destroy()
        flyLinearVel = nil
    end
    if flyAlignOri then
        flyAlignOri:Destroy()
        flyAlignOri = nil
    end
    if flyAttachment then
        flyAttachment:Destroy()
        flyAttachment = nil
    end
    resetCharacterPhysics(LocalPlayer.Character)
end

local function setFlyEnabled(enabled: boolean)
    FlyState.Enabled = enabled
    cleanupFly()

    if not enabled then
        return
    end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then
        return
    end

    humanoid.PlatformStand = true

    local att = Instance.new("Attachment")
    att.Name = "AoiFlyAttachment"
    att.Parent = root
    flyAttachment = att

    local lv = Instance.new("LinearVelocity")
    lv.Name = "AoiFlyVelocity"
    lv.Attachment0 = att
    lv.MaxForce = 100000
    lv.RelativeTo = Enum.ActuatorRelativeTo.World
    lv.VectorVelocity = Vector3.zero
    lv.Parent = root
    flyLinearVel = lv

    local ao = Instance.new("AlignOrientation")
    ao.Name = "AoiFlyAlign"
    ao.Attachment0 = att
    ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
    ao.MaxTorque = 100000
    ao.Responsiveness = 18
    ao.CFrame = root.CFrame
    ao.Parent = root
    flyAlignOri = ao

    flyConnection = RunService.RenderStepped:Connect(function()
        local cam = workspace.CurrentCamera
        if not FlyState.Enabled or not root or not root.Parent or not cam then
            return
        end

        local moveDir = Vector3.zero
        local look = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDir += look
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDir -= look
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDir += right
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDir -= right
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDir += Vector3.yAxis
        end
        if
            UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
        then
            moveDir -= Vector3.yAxis
        end

        if moveDir.Magnitude > 0 then
            moveDir = moveDir.Unit
        end

        lv.VectorVelocity = moveDir * FlyState.Speed

        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0.01 then
            ao.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
        end
    end)
end

local function setFlySpeed(value: number)
    FlyState.Speed = math.clamp(value, 20, 120)
end

local function applyMovementToCharacter(character: Model?)
    if not character then
        return
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return
    end

    humanoid.WalkSpeed = math.clamp(MovementSettings.WalkSpeed, 16, 100)

    local clampedJump = math.clamp(MovementSettings.JumpPower, 50, 150)
    if humanoid.UseJumpPower then
        humanoid.JumpPower = clampedJump
    else
        humanoid.JumpHeight = (clampedJump / 50) * 7.2
    end
end

local function setWalkSpeed(value: number)
    MovementSettings.WalkSpeed = math.clamp(value, 16, 100)
    applyMovementToCharacter(LocalPlayer.Character)
end

local function setJumpPower(value: number)
    MovementSettings.JumpPower = math.clamp(value, 50, 150)
    applyMovementToCharacter(LocalPlayer.Character)
end

local function setGravityValue(value: number)
    MovementSettings.Gravity = math.clamp(value, 0, 196)
    workspace.Gravity = MovementSettings.Gravity
end

local function setNoClipEnabled(enabled: boolean)
    MovementSettings.NoClip = enabled
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end

    if not enabled then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
        return
    end

    noclipConnection = RunService.Stepped:Connect(function()
        local char = LocalPlayer.Character
        if not MovementSettings.NoClip or not char then
            return
        end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
end

local function setInfiniteJumpEnabled(enabled: boolean)
    MovementSettings.InfiniteJump = enabled
end

UserInputService.JumpRequest:Connect(function()
    if not MovementSettings.InfiniteJump then
        return
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

local function respawnCharacter()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Health = 0
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.15)
    applyMovementToCharacter(character)
    if FlyState.Enabled then
        setFlyEnabled(true)
    else
        resetCharacterPhysics(character)
    end
end)

-- ==========================================
-- SCREEN GUI & ESP / TELEPORT
-- ==========================================

local ScreenGui = create("ScreenGui", PlayerGui, {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    ScreenInsets = Enum.ScreenInsets.None,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 80,
})

local ESPState = {
    Enabled = false,
    Visuals = {} :: { [Player]: { highlight: Highlight, billboard: BillboardGui, label: TextLabel } },
    Conn = nil :: RBXScriptConnection?,
}

local function removeESPForPlayer(player: Player)
    local entry = ESPState.Visuals[player]
    if entry then
        if entry.highlight then
            entry.highlight:Destroy()
        end
        if entry.billboard then
            entry.billboard:Destroy()
        end
        ESPState.Visuals[player] = nil
    end
end

local function createESPForPlayer(player: Player)
    if player == LocalPlayer or not ESPState.Enabled then
        return
    end
    removeESPForPlayer(player)

    local character = player.Character
    local head = character and character:FindFirstChild("Head") :: BasePart?
    if not character or not head then
        return
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = "AoiESP_Highlight"
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = Theme.Cyan
    highlight.FillTransparency = 0.65
    highlight.OutlineColor = Theme.Text
    highlight.OutlineTransparency = 0.1
    highlight.Parent = ScreenGui

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "AoiESP_Tag"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(160, 38)
    billboard.StudsOffset = Vector3.new(0, 2.2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = ScreenGui

    local label = Instance.new("TextLabel")
    label.BackgroundColor3 = Theme.Surface
    label.BackgroundTransparency = 0.25
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextColor3 = Theme.Text
    label.TextSize = 11
    label.TextWrapped = true
    label.Parent = billboard
    addCorner(label, 6)
    addStroke(label, Theme.Cyan, 0.4, 1)

    ESPState.Visuals[player] = {
        highlight = highlight,
        billboard = billboard,
        label = label,
    }
end

local function refreshAllESP()
    for player in pairs(ESPState.Visuals) do
        removeESPForPlayer(player)
    end
    if not ESPState.Enabled then
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            createESPForPlayer(player)
            player.CharacterAdded:Connect(function()
                if ESPState.Enabled then
                    task.wait(0.2)
                    createESPForPlayer(player)
                end
            end)
        end
    end
end

local function setESPEnabled(enabled: boolean)
    ESPState.Enabled = enabled

    if ESPState.Conn then
        ESPState.Conn:Disconnect()
        ESPState.Conn = nil
    end

    if not enabled then
        refreshAllESP()
        return
    end

    refreshAllESP()

    ESPState.Conn = RunService.RenderStepped:Connect(function()
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
        for player, entry in pairs(ESPState.Visuals) do
            local targetRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
            if not player.Parent or not targetRoot or not targetRoot.Parent then
                removeESPForPlayer(player)
            else
                local distText = "?"
                if myRoot then
                    local dist = math.floor((targetRoot.Position - myRoot.Position).Magnitude)
                    distText = tostring(dist) .. "m"
                end
                entry.label.Text = string.format("%s (@%s)\n%s", player.DisplayName, player.Name, distText)
            end
        end
    end)
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        if ESPState.Enabled then
            task.wait(0.2)
            createESPForPlayer(player)
        end
    end)
end)

Players.PlayerRemoving:Connect(removeESPForPlayer)

local function teleportNearPlayer(targetPlayer: Player): boolean
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?
    local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?

    if not myRoot or not targetRoot then
        return false
    end

    myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 1, 4)
    return true
end

local savedWaypointCFrame: CFrame? = nil

ScreenGui.Destroying:Connect(function()
    cleanupFly()
    setNoClipEnabled(false)
    workspace.Gravity = defaultGravity
    pcall(function()
        UserInputService.MouseBehavior = savedMouseBehavior
        UserInputService.MouseIconEnabled = savedMouseIconEnabled
    end)
end)

-- ==========================================
-- MAIN WINDOW & HEADER
-- ==========================================

local Overlay = create("Frame", ScreenGui, {
    Name = "Overlay",
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.48,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
})

local Main = create("Frame", Overlay, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(780, 540),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
addCorner(Main, 38)
local mainStroke = addStroke(Main, Theme.Border, 0.10, 1.5)

create("UIGradient", Main, {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 17, 34)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(5, 10, 21)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 15, 29)),
    }),
    Rotation = 90,
})

TweenService:Create(
    mainStroke,
    TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    { Color = Color3.fromRGB(55, 130, 220) }
):Play()

local MainScale = create("UIScale", Main, { Scale = 1 })

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local viewport = camera.ViewportSize
    local scaleX = (viewport.X - 24) / 780
    local scaleY = (viewport.Y - 24) / 540
    MainScale.Scale = math.clamp(math.min(scaleX, scaleY, 1), 0.25, 1)
end

local viewportConnection
local function bindCamera(camera)
    if viewportConnection then
        viewportConnection:Disconnect()
        viewportConnection = nil
    end
    if camera then
        viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
    end
    updateScale()
end

if workspace.CurrentCamera then
    bindCamera(workspace.CurrentCamera)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    bindCamera(workspace.CurrentCamera)
end)

local Header = create("Frame", Main, {
    Name = "Header",
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 68),
    Active = true,
    ClipsDescendants = true,
})
addCorner(Header, 30)

create("UIGradient", Header, {
    Color = ColorSequence.new(Color3.fromRGB(17, 39, 72), Color3.fromRGB(9, 18, 34)),
    Rotation = 90,
})

create("Frame", Header, {
    Name = "HeaderLine",
    BackgroundColor3 = Theme.Bright,
    BackgroundTransparency = 0.56,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 28, 1, -1),
    Size = UDim2.new(1, -56, 0, 1),
})

local Logo = create("Frame", Header, {
    Name = "Logo",
    BackgroundColor3 = Theme.Raised,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(19, 12),
    Size = UDim2.fromOffset(44, 44),
})
addCorner(Logo, 13)
addStroke(Logo, Theme.Bright, 0.18, 1.2)

local LogoImage = create("ImageLabel", Logo, {
    Name = "LogoImage",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(3, 3),
    Size = UDim2.new(1, -6, 1, -6),
    Image = LOGO_IMAGE,
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Crop,
})
addCorner(LogoImage, 10)

task.spawn(function()
    pcall(function()
        ContentProvider:PreloadAsync({ LogoImage })
    end)
end)

addLabel(Header, "AOI HUB", 17, Theme.Text, UDim2.fromOffset(75, 12), UDim2.fromOffset(190, 23), Enum.Font.GothamBlack)
addLabel(
    Header,
    "PREMIUM WORKSPACE  ·  v" .. VERSION,
    8,
    Theme.Bright,
    UDim2.fromOffset(76, 37),
    UDim2.fromOffset(240, 15),
    Enum.Font.GothamBold
)

local ReadyPill = create("Frame", Header, {
    Name = "ReadyPill",
    BackgroundColor3 = Color3.fromRGB(12, 50, 48),
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    Position = UDim2.new(1, -151, 0, 22),
    Size = UDim2.fromOffset(86, 23),
})
addCorner(ReadyPill, 8)
addStroke(ReadyPill, Theme.Green, 0.62)

local ReadyDot = create("Frame", ReadyPill, {
    Name = "Dot",
    BackgroundColor3 = Theme.Green,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(9, 8),
    Size = UDim2.fromOffset(7, 7),
})
addCorner(ReadyDot, 8)

addLabel(ReadyPill, "READY", 8, Theme.Green, UDim2.fromOffset(23, 0), UDim2.new(1, -28, 1, 0), Enum.Font.GothamBold)

TweenService:Create(
    ReadyDot,
    TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    { BackgroundTransparency = 0.65 }
):Play()

local CloseButton = create("TextButton", Header, {
    Name = "Close",
    AutoButtonColor = false,
    BackgroundColor3 = Theme.Danger,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Position = UDim2.new(1, -51, 0, 17),
    Size = UDim2.fromOffset(32, 32),
    Text = "×",
    TextColor3 = Theme.Text,
    TextSize = 19,
    Font = Enum.Font.GothamMedium,
})
addCorner(CloseButton, 14)
addStroke(CloseButton, Theme.Pink, 0.68)

local CloseScale = create("UIScale", CloseButton, { Scale = 1 })
CloseButton.MouseEnter:Connect(function()
    animate(CloseButton, 0.12, { BackgroundColor3 = Theme.Pink })
    animate(CloseScale, 0.12, { Scale = 1.07 })
end)
CloseButton.MouseLeave:Connect(function()
    animate(CloseButton, 0.14, { BackgroundColor3 = Theme.Danger })
    animate(CloseScale, 0.14, { Scale = 1 })
end)

-- ==========================================
-- ORDERED SIDEBAR & PAGES
-- ==========================================

local Content = create("Frame", Main, {
    Name = "Content",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, 68),
    Size = UDim2.new(1, 0, 1, -68),
})

local Sidebar = create("Frame", Content, {
    Name = "Sidebar",
    BackgroundColor3 = Theme.Surface,
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(16, 16),
    Size = UDim2.fromOffset(174, 440),
})
addCorner(Sidebar, 18)
addStroke(Sidebar, Theme.Border, 0.35, 1)

create("UIPadding", Sidebar, {
    PaddingTop = UDim.new(0, 12),
    PaddingBottom = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10),
})

create("UIListLayout", Sidebar, {
    FillDirection = Enum.FillDirection.Vertical,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 8),
})

local PageHolder = create("Frame", Content, {
    Name = "PageHolder",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(202, 16),
    Size = UDim2.new(1, -218, 1, -32),
    ClipsDescendants = true,
})

local navButtons = {}
local navIndicators = {}
local navStrokes = {}
local pages = {}
local activeTabName = nil

local function switchTab(tabName)
    if activeTabName == tabName then
        return
    end
    activeTabName = tabName

    for name, page in pairs(pages) do
        if name == tabName then
            page.Visible = true
            page.Position = UDim2.fromOffset(14, 0)
            animate(page, 0.2, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
        else
            page.Visible = false
        end
    end

    for name, btn in pairs(navButtons) do
        local isSelected = (name == tabName)
        animate(btn, 0.16, {
            BackgroundColor3 = isSelected and Theme.Accent or Theme.Raised,
            TextColor3 = isSelected and Theme.Text or Theme.Muted,
        })
        if navIndicators[name] then
            animate(navIndicators[name], 0.16, {
                BackgroundTransparency = isSelected and 0 or 1,
                Size = isSelected and UDim2.fromOffset(4, 22) or UDim2.fromOffset(4, 6),
            })
        end
        if navStrokes[name] then
            animate(navStrokes[name], 0.16, {
                Color = isSelected and Theme.Cyan or Theme.Border,
                Transparency = isSelected and 0.2 or 0.65,
            })
        end
    end
end

local function createSidebarTab(name, orderIndex, iconText)
    local btn = create("TextButton", Sidebar, {
        Name = name .. "NavBtn",
        LayoutOrder = orderIndex,
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Raised,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 42),
        Font = Enum.Font.GothamBold,
        Text = "    " .. (iconText and (iconText .. "  ") or "") .. name,
        TextColor3 = Theme.Muted,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    addCorner(btn, 12)
    local stroke = addStroke(btn, Theme.Border, 0.65, 1)
    navStrokes[name] = stroke

    local indicator = create("Frame", btn, {
        Name = "ActiveBar",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromOffset(7, 21),
        Size = UDim2.fromOffset(4, 6),
        BackgroundColor3 = Theme.Cyan,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    })
    addCorner(indicator, 3)
    navIndicators[name] = indicator

    local page = create("Frame", PageHolder, {
        Name = name .. "Page",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
    })

    navButtons[name] = btn
    pages[name] = page

    btn.MouseEnter:Connect(function()
        if activeTabName ~= name then
            animate(btn, 0.12, { BackgroundColor3 = Color3.fromRGB(22, 42, 74), TextColor3 = Theme.Text })
        end
    end)

    btn.MouseLeave:Connect(function()
        if activeTabName ~= name then
            animate(btn, 0.14, { BackgroundColor3 = Theme.Raised, TextColor3 = Theme.Muted })
        end
    end)

    btn.Activated:Connect(function()
        switchTab(name)
    end)

    return page
end

-- ==========================================
-- TOGGLE & SLIDER BUILDERS (WITH SETTERS)
-- ==========================================

local function createToggle(parent, y, title, description, defaultState, callback)
    local row = create("Frame", parent, {
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.new(1, 0, 0, 56),
    })
    addCorner(row, 14)
    local rowStroke = addStroke(row, Theme.Border, 0.35, 1)

    addLabel(row, title, 12, Theme.Text, UDim2.fromOffset(16, 10), UDim2.new(1, -100, 0, 18), Enum.Font.GothamBold)
    addLabel(row, description, 9, Theme.Muted, UDim2.fromOffset(16, 30), UDim2.new(1, -100, 0, 14), Enum.Font.Gotham)

    local switch = create("TextButton", row, {
        AutoButtonColor = false,
        BackgroundColor3 = defaultState and Theme.Accent or Theme.Raised,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(50, 26),
        Text = "",
    })
    addCorner(switch, 13)
    local switchStroke = addStroke(switch, defaultState and Theme.Bright or Theme.Border, 0.3, 1)

    local knob = create("Frame", switch, {
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = defaultState and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
        Size = UDim2.fromOffset(18, 18),
    })
    addCorner(knob, 9)

    local state = defaultState or false
    local function setVisualState(newState, fireCallback)
        state = newState
        animate(switch, 0.16, { BackgroundColor3 = state and Theme.Accent or Theme.Raised })
        animate(switchStroke, 0.16, { Color = state and Theme.Cyan or Theme.Border })
        animate(
            rowStroke,
            0.16,
            { Color = state and Theme.Bright or Theme.Border, Transparency = state and 0.15 or 0.35 }
        )
        animate(knob, 0.16, { Position = state and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 4, 0.5, 0) })
        if fireCallback and callback then
            callback(state)
        end
    end

    switch.Activated:Connect(function()
        setVisualState(not state, true)
    end)

    return row, function(newState)
        setVisualState(newState, false)
    end
end

local function createSlider(parent, y, title, minVal, maxVal, defaultVal, suffix, callback)
    local row = create("Frame", parent, {
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.new(1, 0, 0, 68),
    })
    addCorner(row, 14)
    addStroke(row, Theme.Border, 0.35, 1)

    addLabel(row, title, 11, Theme.Text, UDim2.fromOffset(16, 10), UDim2.new(0.6, 0, 0, 18), Enum.Font.GothamBold)

    local valueLabel = addLabel(
        row,
        tostring(defaultVal) .. (suffix or ""),
        11,
        Theme.Cyan,
        UDim2.new(0.6, 0, 0, 10),
        UDim2.new(0.4, -16, 0, 18),
        Enum.Font.GothamBold
    )
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local track = create("Frame", row, {
        BackgroundColor3 = Theme.Raised,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(16, 40),
        Size = UDim2.new(1, -32, 0, 10),
    })
    addCorner(track, 5)
    addStroke(track, Theme.Border, 0.4, 1)

    local ratio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
    local fill = create("Frame", track, {
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(ratio, 1),
    })
    addCorner(fill, 5)

    local knob = create("Frame", track, {
        BackgroundColor3 = Theme.Bright,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(ratio, 0.5),
        Size = UDim2.fromOffset(16, 16),
    })
    addCorner(knob, 8)
    addStroke(knob, Theme.Text, 0.3, 1)
    local knobScale = create("UIScale", knob, { Scale = 1 })

    local draggingSlider = false
    local function updateFromInput(input)
        local trackPos = track.AbsolutePosition.X
        local trackSize = math.max(track.AbsoluteSize.X, 1)
        local pointerX = (input.UserInputType == Enum.UserInputType.Touch) and input.Position.X
            or UserInputService:GetMouseLocation().X
        local alpha = math.clamp((pointerX - trackPos) / trackSize, 0, 1)
        local value = math.floor(minVal + (maxVal - minVal) * alpha + 0.5)

        fill.Size = UDim2.fromScale(alpha, 1)
        knob.Position = UDim2.fromScale(alpha, 0.5)
        valueLabel.Text = tostring(value) .. (suffix or "")

        if callback then
            callback(value)
        end
    end

    track.InputBegan:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            draggingSlider = true
            animate(knobScale, 0.1, { Scale = 1.22 })
            updateFromInput(input)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if
            draggingSlider
            and (
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            )
        then
            updateFromInput(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            draggingSlider = false
            animate(knobScale, 0.12, { Scale = 1 })
        end
    end)

    return row,
        function(newVal)
            local clamped = math.clamp(newVal, minVal, maxVal)
            local alpha = (clamped - minVal) / (maxVal - minVal)
            fill.Size = UDim2.fromScale(alpha, 1)
            knob.Position = UDim2.fromScale(alpha, 0.5)
            valueLabel.Text = tostring(clamped) .. (suffix or "")
        end
end

-- ==========================================
-- 1. HOME TAB (LIVE FPS + COORDS + ORBIT)
-- ==========================================

local HomePage = createSidebarTab("Home", 1, "⌂")

local Hero = create("Frame", HomePage, {
    Name = "Hero",
    BackgroundColor3 = Theme.Raised,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, 0, 0, 144),
})
addCorner(Hero, 20)
addStroke(Hero, Theme.Bright, 0.58, 1)

create("UIGradient", Hero, {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 34, 66)),
        ColorSequenceKeypoint.new(0.58, Color3.fromRGB(10, 24, 48)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(19, 39, 72)),
    }),
    Rotation = 0,
})

local HeroAccent = create("Frame", Hero, {
    Name = "HeroAccent",
    BackgroundColor3 = Theme.Cyan,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(16, 22),
    Size = UDim2.fromOffset(3, 98),
})
addCorner(HeroAccent, 3)

TweenService:Create(
    HeroAccent,
    TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    { BackgroundColor3 = Theme.Purple }
):Play()

addLabel(
    Hero,
    "WELCOME TO YOUR SPACE",
    8,
    Theme.Cyan,
    UDim2.fromOffset(30, 18),
    UDim2.fromOffset(250, 16),
    Enum.Font.GothamBold
)
addLabel(Hero, "AOI HUB", 28, Theme.Text, UDim2.fromOffset(28, 36), UDim2.fromOffset(300, 38), Enum.Font.GothamBlack)
addLabel(
    Hero,
    "SESSION / " .. LocalPlayer.DisplayName .. " · @" .. LocalPlayer.Name,
    9,
    Theme.Muted,
    UDim2.fromOffset(30, 76),
    UDim2.fromOffset(340, 18),
    Enum.Font.Gotham
)

makePill(Hero, "DARK MODE", 30, 106, 78, Color3.fromRGB(24, 46, 76))
makePill(Hero, "NEON FX", 114, 106, 70, Color3.fromRGB(24, 46, 76))
makePill(Hero, "PRO EDITION", 190, 106, 86, Color3.fromRGB(24, 46, 76))

local OrbitRing = create("Frame", Hero, {
    Name = "OrbitRing",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(1, -80, 0.5, 0),
    Size = UDim2.fromOffset(116, 116),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})
addCorner(OrbitRing, 100)
local orbitStroke = addStroke(OrbitRing, Theme.Cyan, 0.3, 1.8)

create("UIGradient", orbitStroke, {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.05),
        NumberSequenceKeypoint.new(0.5, 0.9),
        NumberSequenceKeypoint.new(1, 0.05),
    }),
})

TweenService
    :Create(OrbitRing, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 })
    :Play()

local HeroLogo = create("ImageLabel", Hero, {
    Name = "HeroLogo",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(1, -80, 0.5, 0),
    Size = UDim2.fromOffset(94, 94),
    BackgroundColor3 = Theme.Raised,
    BorderSizePixel = 0,
    Image = "",
    ScaleType = Enum.ScaleType.Crop,
})
addCorner(HeroLogo, 100)
addStroke(HeroLogo, Theme.Cyan, 0.28, 1.5)

task.spawn(function()
    for _ = 1, 10 do
        if not HeroLogo.Parent then
            return
        end
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(
                LocalPlayer.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size420x420
            )
        end)
        if ok and url and url ~= "" then
            HeroLogo.Image = url
            break
        end
        task.wait(0.35)
    end
end)

-- Live Stats Card (FPS + Coordinates)
local StatsCard = create("Frame", HomePage, {
    Name = "StatsCard",
    BackgroundColor3 = Theme.Card,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 156),
    Size = UDim2.new(0.5, -6, 0, 134),
})
addCorner(StatsCard, 16)
addStroke(StatsCard, Theme.Border, 0.35, 1)
addLabel(
    StatsCard,
    "01 / LIVE MONITOR",
    9,
    Theme.Bright,
    UDim2.fromOffset(14, 12),
    UDim2.new(1, -28, 0, 16),
    Enum.Font.GothamBold
)
local FpsLabel = addLabel(
    StatsCard,
    "FPS : --",
    12,
    Theme.Green,
    UDim2.fromOffset(14, 38),
    UDim2.new(1, -28, 0, 22),
    Enum.Font.GothamBold
)
local CoordsLabel = addLabel(
    StatsCard,
    "XYZ : 0, 0, 0",
    10,
    Theme.Cyan,
    UDim2.fromOffset(14, 66),
    UDim2.new(1, -28, 0, 20),
    Enum.Font.Code
)
local PlayersCountLabel = addLabel(
    StatsCard,
    "Players : 1",
    10,
    Theme.Muted,
    UDim2.fromOffset(14, 92),
    UDim2.new(1, -28, 0, 20),
    Enum.Font.Gotham
)

-- Quick Controls Card
local ControlsCard = create("Frame", HomePage, {
    Name = "ControlsCard",
    BackgroundColor3 = Theme.Card,
    BorderSizePixel = 0,
    Position = UDim2.new(0.5, 6, 0, 156),
    Size = UDim2.new(0.5, -6, 0, 134),
})
addCorner(ControlsCard, 16)
addStroke(ControlsCard, Theme.Border, 0.35, 1)
addLabel(
    ControlsCard,
    "02 / QUICK HOTKEYS",
    9,
    Theme.Bright,
    UDim2.fromOffset(14, 12),
    UDim2.new(1, -28, 0, 16),
    Enum.Font.GothamBold
)
addLabel(
    ControlsCard,
    "RIGHT SHIFT : Show / Hide UI",
    9,
    Theme.Muted,
    UDim2.fromOffset(14, 38),
    UDim2.new(1, -28, 0, 18),
    Enum.Font.Gotham
)
addLabel(
    ControlsCard,
    "F : Quick Toggle Fly Mode",
    9,
    Theme.Muted,
    UDim2.fromOffset(14, 64),
    UDim2.new(1, -28, 0, 18),
    Enum.Font.Gotham
)
addLabel(
    ControlsCard,
    "WASD + SPACE + CTRL : Fly",
    9,
    Theme.Muted,
    UDim2.fromOffset(14, 90),
    UDim2.new(1, -28, 0, 18),
    Enum.Font.Gotham
)

-- Footer + Reset All
local Footer = create("Frame", HomePage, {
    Name = "Footer",
    BackgroundColor3 = Theme.Surface,
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 304),
    Size = UDim2.new(1, 0, 0, 56),
})
addCorner(Footer, 14)
addStroke(Footer, Theme.Border, 0.5)
addLabel(
    Footer,
    "AOI HUB READY · BUILD " .. VERSION,
    9,
    Theme.Bright,
    UDim2.fromOffset(16, 0),
    UDim2.new(0.6, 0, 1, 0),
    Enum.Font.GothamBold
)

local ResetAllBtn = create("TextButton", Footer, {
    AutoButtonColor = false,
    BackgroundColor3 = Theme.Danger,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.fromOffset(132, 32),
    Font = Enum.Font.GothamBold,
    Text = "Reset All Settings",
    TextColor3 = Theme.Text,
    TextSize = 10,
})
addCorner(ResetAllBtn, 9)

-- Update FPS & Coords
local frameCount = 0
local lastTime = tick()
RunService.RenderStepped:Connect(function()
    frameCount += 1
    local now = tick()
    if now - lastTime >= 0.4 then
        local fps = math.floor(frameCount / (now - lastTime))
        frameCount = 0
        lastTime = now
        FpsLabel.Text = "FPS : " .. tostring(fps)
        PlayersCountLabel.Text = "Players : " .. tostring(#Players:GetPlayers())

        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if root then
            local p = root.Position
            CoordsLabel.Text = string.format("XYZ : %d, %d, %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
        end
    end
end)

-- ==========================================
-- 2. FLY TAB
-- ==========================================

local FlyPage = createSidebarTab("Fly", 2, "✈")
local _, setFlyToggleUI = createToggle(
    FlyPage,
    0,
    "Fly Mode (Hotkey: F)",
    "บินด้วย WASD · Space ขึ้น · Ctrl ลง",
    false,
    setFlyEnabled
)
local _, setFlySpeedUI = createSlider(FlyPage, 68, "Fly Speed", 20, 120, 50, " studs/s", setFlySpeed)

-- ==========================================
-- 3. MOVEMENT TAB
-- ==========================================

local MovementPage = createSidebarTab("Movement", 3, "⚡")
local _, setWalkSliderUI = createSlider(MovementPage, 0, "Walk Speed", 16, 100, 16, "", setWalkSpeed)
local _, setJumpSliderUI = createSlider(MovementPage, 78, "Jump Power", 50, 150, 50, "", setJumpPower)
local _, setGravitySliderUI =
    createSlider(MovementPage, 156, "Gravity", 0, 196, math.floor(defaultGravity), "", setGravityValue)
local _, setNoClipUI = createToggle(
    MovementPage,
    234,
    "NoClip",
    "เดินทะลุกำแพงและสิ่งกีดขวางชั่วคราว",
    false,
    setNoClipEnabled
)
local _, setInfJumpUI = createToggle(
    MovementPage,
    300,
    "Infinite Jump",
    "กระโดดกลางอากาศได้ไม่จำกัด",
    false,
    setInfiniteJumpEnabled
)

-- ==========================================
-- 4. ESP TAB
-- ==========================================

local ESPPage = createSidebarTab("ESP", 4, "◎")
local _, setESPToggleUI = createToggle(
    ESPPage,
    0,
    "ESP / X-Ray",
    "มองเห็นกรอบผู้เล่นผ่านกำแพง พร้อมชื่อและระยะห่าง",
    false,
    setESPEnabled
)

-- ==========================================
-- 5. TELEPORT TAB (SEARCH + WAYPOINT)
-- ==========================================

local TeleportPage = createSidebarTab("Teleport", 5, "➤")

local SearchBox = create("TextBox", TeleportPage, {
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, -104, 0, 32),
    Font = Enum.Font.Gotham,
    PlaceholderText = "ค้นหาชื่อผู้เล่น...",
    PlaceholderColor3 = Theme.Muted,
    Text = "",
    TextColor3 = Theme.Text,
    TextSize = 11,
    ClearTextOnFocus = false,
})
addCorner(SearchBox, 9)
addStroke(SearchBox, Theme.Border, 0.35, 1)
create("UIPadding", SearchBox, { PaddingLeft = UDim.new(0, 10) })

local RefreshBtn = create("TextButton", TeleportPage, {
    AutoButtonColor = false,
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.fromOffset(94, 32),
    Font = Enum.Font.GothamBold,
    Text = "Refresh",
    TextColor3 = Theme.Text,
    TextSize = 10,
})
addCorner(RefreshBtn, 9)

-- Waypoint Row
local WaypointBar = create("Frame", TeleportPage, {
    BackgroundColor3 = Theme.Card,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 42),
    Size = UDim2.new(1, 0, 0, 44),
})
addCorner(WaypointBar, 11)
addStroke(WaypointBar, Theme.Border, 0.35, 1)

local WaypointStatus = addLabel(
    WaypointBar,
    "Waypoint : ยังไม่ได้บันทึกตำแหน่ง",
    10,
    Theme.Muted,
    UDim2.fromOffset(12, 0),
    UDim2.new(1, -210, 1, 0),
    Enum.Font.GothamSemibold
)

local SaveWpBtn = create("TextButton", WaypointBar, {
    AutoButtonColor = false,
    BackgroundColor3 = Theme.Raised,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -98, 0.5, 0),
    Size = UDim2.fromOffset(88, 28),
    Font = Enum.Font.GothamBold,
    Text = "Save Pos",
    TextColor3 = Theme.Cyan,
    TextSize = 10,
})
addCorner(SaveWpBtn, 8)
addStroke(SaveWpBtn, Theme.Cyan, 0.5, 1)

local TpWpBtn = create("TextButton", WaypointBar, {
    AutoButtonColor = false,
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -8, 0.5, 0),
    Size = UDim2.fromOffset(82, 28),
    Font = Enum.Font.GothamBold,
    Text = "Go Pos",
    TextColor3 = Theme.Text,
    TextSize = 10,
})
addCorner(TpWpBtn, 8)

SaveWpBtn.Activated:Connect(function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if root then
        savedWaypointCFrame = root.CFrame
        local p = root.Position
        WaypointStatus.Text = string.format("Waypoint : %d, %d, %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
        WaypointStatus.TextColor3 = Theme.Green
    end
end)

TpWpBtn.Activated:Connect(function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
    if root and savedWaypointCFrame then
        root.CFrame = savedWaypointCFrame
    end
end)

local PlayerScroll = create("ScrollingFrame", TeleportPage, {
    BackgroundColor3 = Theme.Surface,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 96),
    Size = UDim2.new(1, 0, 1, -100),
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = Theme.Bright,
})
addCorner(PlayerScroll, 14)
addStroke(PlayerScroll, Theme.Border, 0.35, 1)

create("UIPadding", PlayerScroll, {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
})

create("UIListLayout", PlayerScroll, {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.Name,
})

local function rebuildPlayerList()
    for _, child in ipairs(PlayerScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local filter = string.lower(SearchBox.Text or "")

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local matchText = string.lower(plr.DisplayName .. " " .. plr.Name)
            if filter == "" or string.find(matchText, filter, 1, true) then
                local row = create("Frame", PlayerScroll, {
                    Name = plr.Name,
                    BackgroundColor3 = Theme.Card,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, -4, 0, 42),
                })
                addCorner(row, 10)
                addStroke(row, Theme.Border, 0.45, 1)

                addLabel(
                    row,
                    plr.DisplayName .. "  (@" .. plr.Name .. ")",
                    11,
                    Theme.Text,
                    UDim2.fromOffset(12, 0),
                    UDim2.new(1, -104, 1, 0),
                    Enum.Font.GothamSemibold
                )

                local warpBtn = create("TextButton", row, {
                    AutoButtonColor = false,
                    BackgroundColor3 = Theme.Accent,
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -8, 0.5, 0),
                    Size = UDim2.fromOffset(78, 26),
                    Font = Enum.Font.GothamBold,
                    Text = "Warp",
                    TextColor3 = Theme.Text,
                    TextSize = 10,
                })
                addCorner(warpBtn, 8)

                warpBtn.Activated:Connect(function()
                    teleportNearPlayer(plr)
                end)
            end
        end
    end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(rebuildPlayerList)
RefreshBtn.Activated:Connect(rebuildPlayerList)
Players.PlayerAdded:Connect(rebuildPlayerList)
Players.PlayerRemoving:Connect(rebuildPlayerList)

-- ==========================================
-- 6. UTILITY TAB
-- ==========================================

local UtilityPage = createSidebarTab("Utility", 6, "⚙")

local RespawnCard = create("Frame", UtilityPage, {
    BackgroundColor3 = Theme.Card,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, 0, 0, 62),
})
addCorner(RespawnCard, 14)
addStroke(RespawnCard, Theme.Border, 0.35, 1)
addLabel(
    RespawnCard,
    "Respawn Character",
    12,
    Theme.Text,
    UDim2.fromOffset(16, 12),
    UDim2.new(1, -150, 0, 18),
    Enum.Font.GothamBold
)
addLabel(
    RespawnCard,
    "รีเซ็ตตัวละครทันทีเพื่อคืนค่าฟิสิกส์หรือจุดเกิดใหม่",
    9,
    Theme.Muted,
    UDim2.fromOffset(16, 32),
    UDim2.new(1, -150, 0, 14),
    Enum.Font.Gotham
)

local RespawnBtn = create("TextButton", RespawnCard, {
    AutoButtonColor = false,
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -14, 0.5, 0),
    Size = UDim2.fromOffset(110, 32),
    Font = Enum.Font.GothamBold,
    Text = "Respawn",
    TextColor3 = Theme.Text,
    TextSize = 11,
})
addCorner(RespawnBtn, 9)
RespawnBtn.Activated:Connect(respawnCharacter)

ResetAllBtn.Activated:Connect(function()
    setFlyEnabled(false)
    setFlyToggleUI(false)
    setFlySpeed(50)
    setFlySpeedUI(50)

    setWalkSpeed(16)
    setWalkSliderUI(16)
    setJumpPower(50)
    setJumpSliderUI(50)
    setGravityValue(math.floor(defaultGravity))
    setGravitySliderUI(math.floor(defaultGravity))

    setNoClipEnabled(false)
    setNoClipUI(false)
    setInfiniteJumpEnabled(false)
    setInfJumpUI(false)

    setESPEnabled(false)
    setESPToggleUI(false)
end)

-- ==========================================
-- OPEN / CLOSE / FLOATING LOGO
-- ==========================================

local OpenButton = create("ImageButton", ScreenGui, {
    Name = "OpenAoiHub",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0, 66),
    Size = UDim2.fromOffset(62, 62),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    Image = LOGO_IMAGE,
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Crop,
    Visible = false,
    AutoButtonColor = false,
})
addCorner(OpenButton, 23)
addStroke(OpenButton, Theme.Bright, 0.04, 1.4)

task.spawn(function()
    pcall(function()
        ContentProvider:PreloadAsync({ OpenButton })
    end)
end)

local OpenScale = create("UIScale", OpenButton, { Scale = 1 })
OpenButton.MouseEnter:Connect(function()
    animate(OpenScale, 0.12, { Scale = 1.08 })
    animate(OpenButton, 0.12, { BackgroundColor3 = Theme.Bright })
end)
OpenButton.MouseLeave:Connect(function()
    animate(OpenScale, 0.14, { Scale = 1 })
    animate(OpenButton, 0.14, { BackgroundColor3 = Theme.Accent })
end)

local isOpen = false
local transitionId = 0

local function setOpen(open)
    if open == isOpen then
        return
    end
    keepCursorFree()
    transitionId += 1
    local thisTransition = transitionId
    isOpen = open

    if open then
        OpenButton.Visible = false
        Overlay.Visible = true
        Overlay.BackgroundTransparency = 1
        Main.Size = UDim2.fromOffset(754, 520)
        animate(Overlay, 0.18, { BackgroundTransparency = 0.48 })
        animate(Main, 0.22, { Size = UDim2.fromOffset(780, 540) })
    else
        animate(Overlay, 0.16, { BackgroundTransparency = 1 })
        local closingTween = animate(Main, 0.16, { Size = UDim2.fromOffset(754, 520) })
        closingTween.Completed:Connect(function()
            if transitionId ~= thisTransition or isOpen then
                return
            end
            Overlay.Visible = false
            OpenButton.Visible = true
        end)
    end
end

CloseButton.Activated:Connect(function()
    setOpen(false)
end)

local floatingPressed = false
local floatingMode = nil
local floatingInput = nil
local floatingStart = nil
local floatingMoved = false
local FLOATING_DRAG_THRESHOLD = 7

OpenButton.InputBegan:Connect(function(input)
    local inputType = input.UserInputType
    if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
        return
    end
    floatingPressed = true
    floatingMode = inputType == Enum.UserInputType.Touch and "Touch" or "Mouse"
    floatingInput = inputType == Enum.UserInputType.Touch and input or nil
    floatingStart = getPointerPosition(input, floatingMode)
    floatingMoved = false
end)

UserInputService.InputChanged:Connect(function(input)
    if not floatingPressed or not floatingStart then
        return
    end
    local isMouseMove = floatingMode == "Mouse" and input.UserInputType == Enum.UserInputType.MouseMovement
    local isTouchMove = floatingMode == "Touch"
        and input.UserInputType == Enum.UserInputType.Touch
        and input == floatingInput
    if not isMouseMove and not isTouchMove then
        return
    end

    local pointerPosition = getPointerPosition(input, floatingMode)
    if (pointerPosition - floatingStart).Magnitude >= FLOATING_DRAG_THRESHOLD then
        floatingMoved = true
    end
    if not floatingMoved then
        return
    end

    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1024, 768)
    local halfW = OpenButton.AbsoluteSize.X / 2
    local halfH = OpenButton.AbsoluteSize.Y / 2
    local minX = math.min(halfW + 6, viewport.X - halfW - 6)
    local maxX = math.max(halfW + 6, viewport.X - halfW - 6)
    local minY = math.min(halfH + 6, viewport.Y - halfH - 6)
    local maxY = math.max(halfH + 6, viewport.Y - halfH - 6)

    OpenButton.Position =
        UDim2.fromOffset(math.clamp(pointerPosition.X, minX, maxX), math.clamp(pointerPosition.Y, minY, maxY))
end)

UserInputService.InputEnded:Connect(function(input)
    if not floatingPressed then
        return
    end
    local released = (floatingMode == "Mouse" and input.UserInputType == Enum.UserInputType.MouseButton1)
        or (floatingMode == "Touch" and input == floatingInput)
    if not released then
        return
    end

    local shouldOpen = not floatingMoved
    floatingPressed = false
    floatingMode = nil
    floatingInput = nil
    floatingStart = nil
    floatingMoved = false

    if shouldOpen and not isOpen then
        setOpen(true)
    end
end)

-- ==========================================
-- FIXED WINDOW DRAG (SMOOTH & FREE CURSOR)
-- ==========================================

local dragging = false
local dragMode = nil
local dragInput = nil
local dragStart = nil
local startPosition = nil

local function releaseWindowDrag()
    dragging = false
    dragMode = nil
    dragInput = nil
    dragStart = nil
    startPosition = nil
end

Header.InputBegan:Connect(function(input)
    local inputType = input.UserInputType
    if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
        return
    end

    local closePos = CloseButton.AbsolutePosition
    local closeSize = CloseButton.AbsoluteSize
    local pointer = getPointerPosition(input, inputType == Enum.UserInputType.Touch and "Touch" or "Mouse")

    local insideClose = pointer.X >= closePos.X
        and pointer.X <= closePos.X + closeSize.X
        and pointer.Y >= closePos.Y
        and pointer.Y <= closePos.Y + closeSize.Y
    if insideClose then
        return
    end

    pcall(function()
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    end)

    dragging = true
    dragMode = inputType == Enum.UserInputType.Touch and "Touch" or "Mouse"
    dragInput = inputType == Enum.UserInputType.Touch and input or nil
    dragStart = pointer
    startPosition = Main.Position
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging or not dragStart or not startPosition then
        return
    end

    local isMouseMove = dragMode == "Mouse" and input.UserInputType == Enum.UserInputType.MouseMovement
    local isTouchMove = dragMode == "Touch" and input.UserInputType == Enum.UserInputType.Touch and input == dragInput
    if not isMouseMove and not isTouchMove then
        return
    end

    local pointerPosition = getPointerPosition(input, dragMode)
    local delta = pointerPosition - dragStart
    local scale = (MainScale and MainScale.Scale and MainScale.Scale > 0) and MainScale.Scale or 1

    Main.Position = UDim2.new(
        startPosition.X.Scale,
        startPosition.X.Offset + (delta.X / scale),
        startPosition.Y.Scale,
        startPosition.Y.Offset + (delta.Y / scale)
    )
end)

UserInputService.InputEnded:Connect(function(input)
    if not dragging then
        return
    end
    if dragMode == "Mouse" and input.UserInputType == Enum.UserInputType.MouseButton1 then
        releaseWindowDrag()
    elseif dragMode == "Touch" and input == dragInput then
        releaseWindowDrag()
    end
end)

UserInputService.WindowFocusReleased:Connect(releaseWindowDrag)

-- Global Hotkeys
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
        return
    end
    if input.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not isOpen)
    elseif input.KeyCode == Enum.KeyCode.F then
        local nextState = not FlyState.Enabled
        setFlyEnabled(nextState)
        setFlyToggleUI(nextState)
    end
end)

rebuildPlayerList()
switchTab("Home")
setOpen(true)

print("[Aoi Hub] v" .. VERSION .. " loaded successfully.")
