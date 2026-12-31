--[[
    AOI HUB — STANDALONE LOCAL EDITION
    Roblox LocalScript
    Install: StarterPlayer > StarterPlayerScripts

    Single-file client-side tools for an experience you own or administer.
    Client-side movement/teleport may be corrected by the server. For
    authoritative multiplayer controls, use a server-validated implementation.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local VERSION = "3.1.1"
local LOGO_IMAGE = "rbxthumb://type=Asset&id=114908928388682&w=420&h=420"

local Theme = {
    Background = Color3.fromRGB(5, 10, 20),
    Surface = Color3.fromRGB(10, 19, 35),
    Raised = Color3.fromRGB(16, 31, 55),
    Hover = Color3.fromRGB(23, 47, 81),
    Border = Color3.fromRGB(43, 75, 119),
    Text = Color3.fromRGB(242, 247, 255),
    Muted = Color3.fromRGB(173, 198, 229),
    Accent = Color3.fromRGB(29, 91, 182),
    Bright = Color3.fromRGB(117, 185, 255),
    Pink = Color3.fromRGB(255, 125, 198),
    Green = Color3.fromRGB(91, 224, 166),
    GreenDark = Color3.fromRGB(17, 78, 59),
    Warning = Color3.fromRGB(255, 205, 112),
    Danger = Color3.fromRGB(132, 43, 68),
}

local State = {
    Authorized = true,
    Checked = true,
    Flying = false,
    ESP = false,
    WalkSpeed = 32,
    JumpPower = 70,
    FlySpeed = 60,
    Notice = "",
}

for _, oldName in ipairs({"AoiSafeHaven", "AoiHubUI", "AoiHub", "Aoi Hub", "BlueCoreUI", "BlueCore"}) do
    local old = PlayerGui:FindFirstChild(oldName)
    if old then
        old:Destroy()
    end
end

local function create(className, parent, props)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", parent, {
        CornerRadius = UDim.new(0, radius or 10),
    })
end

local function stroke(parent, color, transparency)
    return create("UIStroke", parent, {
        Color = color or Theme.Border,
        Transparency = transparency or 0.25,
        Thickness = 1,
    })
end

local function label(parent, text, size, color, position, dimensions, font)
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

local function tween(object, duration, properties)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local ScreenGui = create("ScreenGui", PlayerGui, {
    Name = "AoiSafeHaven",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 80,
})

local Overlay = create("Frame", ScreenGui, {
    Name = "Overlay",
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.5,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
})

local Shadow = create("Frame", Overlay, {
    Name = "Shadow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 8),
    Size = UDim2.fromOffset(770, 540),
    BackgroundColor3 = Color3.fromRGB(0, 3, 10),
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
})
corner(Shadow, 22)

local Main = create("Frame", Overlay, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(756, 526),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(Main, 20)
stroke(Main, Theme.Border, 0.12)

create("UIGradient", Main, {
    Color = ColorSequence.new(Theme.Background, Color3.fromRGB(9, 24, 44)),
    Rotation = 90,
})

local MainScale = create("UIScale", Main, {Scale = 1})
local ShadowScale = create("UIScale", Shadow, {Scale = 1})

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local xScale = (viewport.X - 24) / 756
    local yScale = (viewport.Y - 24) / 526
    local scale = math.clamp(math.min(xScale, yScale, 1), 0.48, 1)
    MainScale.Scale = scale
    ShadowScale.Scale = scale
end

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end
updateScale()

local Header = create("Frame", Main, {
    Name = "Header",
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 62),
})
create("UIGradient", Header, {
    Color = ColorSequence.new(Color3.fromRGB(17, 42, 76), Theme.Surface),
    Rotation = 90,
})

local Logo = create("Frame", Header, {
    BackgroundColor3 = Theme.Raised,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(18, 12),
    Size = UDim2.fromOffset(38, 38),
})
corner(Logo, 12)
stroke(Logo, Theme.Bright, 0.28)
local LogoImage = create("ImageLabel", Logo, {
    Name = "LogoImage",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(3, 3),
    Size = UDim2.new(1, -6, 1, -6),
    Image = LOGO_IMAGE,
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Fit,
})
corner(LogoImage, 9)
local LogoFallback = create("TextLabel", Logo, {
    Name = "LogoFallback",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Font = Enum.Font.GothamBlack,
    Text = "A",
    TextColor3 = Theme.Bright,
    TextSize = 22,
    ZIndex = LogoImage.ZIndex + 1,
})
task.spawn(function()
    pcall(function()
        game:GetService("ContentProvider"):PreloadAsync({LogoImage})
    end)
    LogoFallback.Visible = not LogoImage.IsLoaded
end)

label(Header, "AOI HUB", 17, Theme.Text, UDim2.fromOffset(68, 10), UDim2.fromOffset(130, 22), Enum.Font.GothamBlack)
label(Header, "STANDALONE LOCAL  ·  v" .. VERSION, 8, Theme.Bright, UDim2.fromOffset(69, 34), UDim2.fromOffset(210, 16), Enum.Font.GothamBold)

local CloseButton = create("TextButton", Header, {
    Name = "Close",
    AutoButtonColor = false,
    BackgroundColor3 = Theme.Danger,
    BackgroundTransparency = 0.18,
    BorderSizePixel = 0,
    Position = UDim2.new(1, -48, 0, 15),
    Size = UDim2.fromOffset(32, 30),
    Text = "×",
    TextColor3 = Theme.Text,
    TextSize = 19,
    Font = Enum.Font.GothamMedium,
})
corner(CloseButton, 9)

local Content = create("ScrollingFrame", Main, {
    Name = "Content",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 62),
    Size = UDim2.new(1, 0, 1, -62),
    CanvasSize = UDim2.fromOffset(0, 0),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Bright,
})
create("UIPadding", Content, {
    PaddingLeft = UDim.new(0, 18),
    PaddingRight = UDim.new(0, 18),
    PaddingTop = UDim.new(0, 17),
    PaddingBottom = UDim.new(0, 18),
})
local ContentLayout = create("UIListLayout", Content, {
    Padding = UDim.new(0, 12),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
ContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Content.CanvasSize = UDim2.fromOffset(0, ContentLayout.AbsoluteContentSize.Y + 40)
end)

local function card(name, height, order)
    local frame = create("Frame", Content, {
        Name = name,
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height),
        LayoutOrder = order,
    })
    corner(frame, 14)
    stroke(frame, Theme.Border, 0.38)
    create("UIGradient", frame, {
        Color = ColorSequence.new(Theme.Surface, Theme.Raised),
        Rotation = 90,
    })
    return frame
end

local function makeButton(parent, text, position, size, callback, color)
    local button = create("TextButton", parent, {
        AutoButtonColor = false,
        BackgroundColor3 = color or Theme.Accent,
        BorderSizePixel = 0,
        Position = position,
        Size = size,
        Text = text,
        TextColor3 = Theme.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
    })
    corner(button, 9)
    local scale = create("UIScale", button, {Scale = 1})
    button.MouseEnter:Connect(function()
        tween(button, 0.12, {BackgroundColor3 = Theme.Hover})
        tween(scale, 0.12, {Scale = 1.025})
    end)
    button.MouseLeave:Connect(function()
        tween(button, 0.14, {BackgroundColor3 = color or Theme.Accent})
        tween(scale, 0.14, {Scale = 1})
    end)
    button.Activated:Connect(callback)
    return button
end

local updateESP
local refreshToggleButtons
local FlyButton
local ESPButton
local FlyAttachment = nil
local FlyMover = nil
local FlyRoot = nil
local ESPObjects = {}

local function getLocalCharacter()
    local character = LocalPlayer.Character
    if not character then return nil, nil, nil end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function applyMovement()
    local _, humanoid = getLocalCharacter()
    if not humanoid then return false end

    humanoid.UseJumpPower = true
    humanoid.WalkSpeed = State.WalkSpeed
    humanoid.JumpPower = State.JumpPower
    return true
end

local function stopFlight()
    if FlyMover then
        FlyMover:Destroy()
        FlyMover = nil
    end
    if FlyAttachment then
        FlyAttachment:Destroy()
        FlyAttachment = nil
    end

    FlyRoot = nil
    State.Flying = false

    local _, humanoid = getLocalCharacter()
    if humanoid then
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end

    if refreshToggleButtons then
        refreshToggleButtons()
    end
end

local function startFlight()
    local _, humanoid, root = getLocalCharacter()
    if not humanoid or not root then
        return false, "ไม่พบตัวละครหรือ HumanoidRootPart"
    end

    stopFlight()

    local attachment = Instance.new("Attachment")
    attachment.Name = "AoiHubLocalFlyAttachment"
    attachment.Parent = root

    local mover = Instance.new("LinearVelocity")
    mover.Name = "AoiHubLocalFlyVelocity"
    mover.Attachment0 = attachment
    mover.RelativeTo = Enum.ActuatorRelativeTo.World
    mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    mover.ForceLimitsEnabled = false
    mover.VectorVelocity = Vector3.zero
    mover.Parent = root

    FlyAttachment = attachment
    FlyMover = mover
    FlyRoot = root
    State.Flying = true

    humanoid.PlatformStand = false
    humanoid.AutoRotate = false
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    if refreshToggleButtons then
        refreshToggleButtons()
    end

    return true
end

local function teleportNear(target)
    if not target or target == LocalPlayer then
        return false, "เลือกผู้เล่นไม่ถูกต้อง"
    end

    local _, _, myRoot = getLocalCharacter()
    local targetCharacter = target.Character
    local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")

    if not myRoot or not targetRoot then
        return false, "ตัวละครของผู้เล่นยังไม่พร้อม"
    end

    local destination = targetRoot.Position
        + targetRoot.CFrame.RightVector * 4
        + Vector3.new(0, 2.5, 0)

    myRoot.CFrame = CFrame.lookAt(destination, targetRoot.Position)
    return true
end


local StatusCard = card("FeatureStatus", 88, 1)
label(StatusCard, "SYSTEM STATUS", 9, Theme.Bright, UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 17), Enum.Font.GothamBold)
local StatusTitle = label(StatusCard, "กำลังเชื่อมต่อกับระบบเกม...", 11, Theme.Warning, UDim2.fromOffset(14, 31), UDim2.new(1, -28, 0, 19), Enum.Font.GothamSemibold)
local StatusDetail = label(StatusCard, "ติดตั้ง ServerScript ใน ServerScriptService เพื่อเปิดใช้งานและกำหนดผู้มีสิทธิ์ใช้ฟีเจอร์", 9, Theme.Muted, UDim2.fromOffset(14, 55), UDim2.new(1, -28, 0, 22))
StatusDetail.TextWrapped = true

local MovementCard = card("MovementControls", 164, 2)
label(MovementCard, "MOVEMENT CONTROL", 10, Theme.Text, UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 18), Enum.Font.GothamBold)

local function makeInput(parent, title, value, x)
    label(parent, title, 8, Theme.Muted, UDim2.fromOffset(x, 38), UDim2.fromOffset(94, 16), Enum.Font.GothamMedium)
    local box = create("TextBox", parent, {
        BackgroundColor3 = Theme.Raised,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, 56),
        Size = UDim2.fromOffset(94, 31),
        ClearTextOnFocus = false,
        Text = tostring(value),
        PlaceholderText = "0",
        TextColor3 = Theme.Text,
        PlaceholderColor3 = Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    corner(box, 8)
    stroke(box, Theme.Border, 0.35)
    return box
end

local WalkInput = makeInput(MovementCard, "WALK SPEED", State.WalkSpeed, 14)
local JumpInput = makeInput(MovementCard, "JUMP POWER", State.JumpPower, 122)
local FlyInput = makeInput(MovementCard, "FLY SPEED", State.FlySpeed, 230)

local ApplyButton = makeButton(
    MovementCard,
    "APPLY VALUES",
    UDim2.fromOffset(346, 56),
    UDim2.fromOffset(126, 31),
    function()
        local walk = tonumber(WalkInput.Text)
        local jump = tonumber(JumpInput.Text)
        local fly = tonumber(FlyInput.Text)

        if not walk or not jump or not fly
            or walk ~= walk or jump ~= jump or fly ~= fly
            or math.abs(walk) == math.huge
            or math.abs(jump) == math.huge
            or math.abs(fly) == math.huge
            or walk < 16 or walk > 100
            or jump < 50 or jump > 150
            or fly < 20 or fly > 120 then
            StatusDetail.Text = "ค่าที่รับได้: Walk 16–100 · Jump 50–150 · Fly 20–120"
            StatusDetail.TextColor3 = Theme.Warning
            return
        end

        State.WalkSpeed = math.floor(walk)
        State.JumpPower = math.floor(jump)
        State.FlySpeed = math.floor(fly)
        applyMovement()
        StatusDetail.Text = "ตั้งค่าเรียบร้อย · Walk " .. State.WalkSpeed
            .. " · Jump " .. State.JumpPower .. " · Fly " .. State.FlySpeed
        StatusDetail.TextColor3 = Theme.Green
    end
)

FlyButton = makeButton(
    MovementCard,
    "เปิดการบิน",
    UDim2.fromOffset(14, 105),
    UDim2.fromOffset(142, 32),
    function()
        if State.Flying then
            stopFlight()
        else
            local ok, reason = startFlight()
            if not ok then
                StatusDetail.Text = reason
                StatusDetail.TextColor3 = Theme.Warning
            end
        end
        refreshToggleButtons()
    end
)

local FlyHint = label(
    MovementCard,
    "WASD เคลื่อนที่   ·   Space ขึ้น   ·   Ctrl ลง",
    9,
    Theme.Muted,
    UDim2.fromOffset(170, 105),
    UDim2.new(1, -184, 0, 32)
)
FlyHint.TextWrapped = true

local VisualCard = card("VisualTools", 94, 3)
label(VisualCard, "PLAYER ESP", 10, Theme.Text, UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 18), Enum.Font.GothamBold)
local ESPHint = label(
    VisualCard,
    "กรอบ Highlight ชื่อผู้เล่น และระยะห่าง · แสดงผ่านสิ่งกีดขวางในมุมมองของ Client",
    9,
    Theme.Muted,
    UDim2.fromOffset(14, 33),
    UDim2.new(1, -190, 0, 43)
)
ESPHint.TextWrapped = true
ESPHint.TextYAlignment = Enum.TextYAlignment.Top

ESPButton = makeButton(
    VisualCard,
    "เปิด ESP",
    UDim2.new(1, -152, 0.5, -17),
    UDim2.fromOffset(138, 34),
    function()
        if not State.Authorized then
            StatusDetail.Text = "ระบบ Safe Haven ยังไม่พร้อมใช้งานใน Experience นี้"
            return
        end
        State.ESP = not State.ESP
        if not State.ESP then
            for target, visual in pairs(ESPObjects) do
                if visual.Highlight then visual.Highlight:Destroy() end
                if visual.Billboard then visual.Billboard:Destroy() end
                ESPObjects[target] = nil
            end
        end
        updateESP()
        refreshToggleButtons()
    end
)

local PlayerCard = card("PlayerLocator", 250, 4)
label(PlayerCard, "PLAYER LOCATOR", 10, Theme.Text, UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 18), Enum.Font.GothamBold)
label(PlayerCard, "ผู้เล่นในเซิร์ฟเวอร์นี้ · วาร์ปไปยังตำแหน่งใกล้ผู้เล่นที่เลือก", 8, Theme.Muted, UDim2.fromOffset(14, 31), UDim2.new(1, -28, 0, 16))

local PlayerList = create("ScrollingFrame", PlayerCard, {
    Name = "PlayerList",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(12, 55),
    Size = UDim2.new(1, -24, 1, -66),
    CanvasSize = UDim2.fromOffset(0, 0),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Bright,
})
local PlayerListLayout = create("UIListLayout", PlayerList, {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
PlayerListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    PlayerList.CanvasSize = UDim2.fromOffset(0, PlayerListLayout.AbsoluteContentSize.Y + 8)
end)

local function removeESP(target)
    local visual = ESPObjects[target]
    if not visual then return end
    if visual.Highlight then visual.Highlight:Destroy() end
    if visual.Billboard then visual.Billboard:Destroy() end
    ESPObjects[target] = nil
end

local function clearESP()
    for target in pairs(ESPObjects) do
        removeESP(target)
    end
end

local function addESP(target)
    if target == LocalPlayer or not State.Authorized or not State.ESP then return end
    local character = target.Character
    if not character then
        removeESP(target)
        return
    end

    local current = ESPObjects[target]
    if current and current.Character == character then return end
    removeESP(target)

    local highlight = Instance.new("Highlight")
    highlight.Name = "AoiSafeHavenESP"
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = Theme.Bright
    highlight.OutlineColor = Theme.Pink
    highlight.FillTransparency = 0.8
    highlight.OutlineTransparency = 0.05
    highlight.Parent = workspace

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "AoiSafeHavenPlayerTag"
    billboard.Adornee = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
    billboard.Size = UDim2.fromOffset(220, 32)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 2000
    billboard.Parent = PlayerGui

    local text = Instance.new("TextLabel")
    text.BackgroundColor3 = Theme.Background
    text.BackgroundTransparency = 0.12
    text.BorderSizePixel = 0
    text.Size = UDim2.fromScale(1, 1)
    text.Font = Enum.Font.GothamBold
    text.TextColor3 = Theme.Text
    text.TextSize = 10
    text.TextStrokeTransparency = 0.75
    text.Text = target.DisplayName .. "  @" .. target.Name
    text.Parent = billboard
    corner(text, 8)
    stroke(text, Theme.Bright, 0.25)

    ESPObjects[target] = {
        Character = character,
        Highlight = highlight,
        Billboard = billboard,
        Text = text,
    }
end

updateESP = function()
    if not State.Authorized or not State.ESP then
        clearESP()
        return
    end

    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= LocalPlayer then
            addESP(target)
            local visual = ESPObjects[target]
            local targetRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
            if visual and targetRoot then
                local distance = myRoot
                    and math.floor((targetRoot.Position - myRoot.Position).Magnitude + 0.5)
                    or 0
                visual.Text.Text = target.DisplayName .. "  @" .. target.Name .. "  ·  " .. tostring(distance) .. " studs"
                visual.Billboard.Adornee = target.Character:FindFirstChild("Head") or targetRoot
            end
        end
    end
end

refreshToggleButtons = function()
    FlyButton.Text = State.Flying and "ปิดการบิน" or "เปิดการบิน"
    FlyButton.BackgroundColor3 = State.Flying and Theme.Danger or Theme.Accent
    ESPButton.Text = State.ESP and "ปิด ESP" or "เปิด ESP"
    ESPButton.BackgroundColor3 = State.ESP and Theme.Danger or Theme.Accent
end

local function renderPlayerList()
    for _, child in ipairs(PlayerList:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    local targets = {}
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= LocalPlayer then
            table.insert(targets, target)
        end
    end
    table.sort(targets, function(a, b)
        return string.lower(a.Name) < string.lower(b.Name)
    end)

    if #targets == 0 then
        local empty = label(PlayerList, "ยังไม่มีผู้เล่นคนอื่นในเซิร์ฟเวอร์นี้", 9, Theme.Muted, UDim2.fromOffset(4, 2), UDim2.new(1, -8, 0, 30))
        empty.Name = "EmptyState"
        return
    end

    for index, target in ipairs(targets) do
        local row = create("Frame", PlayerList, {
            Name = "Player_" .. tostring(target.UserId),
            BackgroundColor3 = Theme.Raised,
            BorderSizePixel = 0,
            Size = UDim2.new(1, -6, 0, 36),
            LayoutOrder = index,
        })
        corner(row, 8)

        label(
            row,
            target.DisplayName .. "  @" .. target.Name,
            9,
            Theme.Text,
            UDim2.fromOffset(10, 0),
            UDim2.new(1, -132, 1, 0),
            Enum.Font.GothamSemibold
        )

        local teleport = create("TextButton", row, {
            AutoButtonColor = false,
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -5, 0.5, 0),
            Size = UDim2.fromOffset(112, 28),
            Text = "วาร์ปไปหา",
            TextColor3 = Theme.Text,
            TextSize = 9,
            Font = Enum.Font.GothamBold,
        })
        corner(teleport, 7)
        teleport.Activated:Connect(function()
            local ok, reason = teleportNear(target)
            StatusDetail.Text = ok
                and ("วาร์ปไปใกล้ " .. target.DisplayName .. " แล้ว")
                or (reason or "วาร์ปไม่สำเร็จ")
            StatusDetail.TextColor3 = ok and Theme.Green or Theme.Warning
        end)
    end
end

local function refreshStatus()
    StatusTitle.Text = "ระบบพร้อมใช้งาน · LOCAL MODE"
    StatusTitle.TextColor3 = Theme.Green
    StatusDetail.Text = "Standalone LocalScript · Character controls run on this client"
end

local FloatingButton = create("ImageButton", ScreenGui, {
    Name = "OpenSafeHaven",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0, 64),
    Size = UDim2.fromOffset(44, 44),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    Image = LOGO_IMAGE,
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Fit,
    Visible = false,
    AutoButtonColor = false,
})
corner(FloatingButton, 14)
stroke(FloatingButton, Theme.Bright, 0.12)
local FloatingFallback = create("TextLabel", FloatingButton, {
    Name = "LogoFallback",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Font = Enum.Font.GothamBlack,
    Text = "A",
    TextColor3 = Theme.Text,
    TextSize = 23,
    ZIndex = FloatingButton.ZIndex + 1,
})
task.spawn(function()
    pcall(function()
        game:GetService("ContentProvider"):PreloadAsync({FloatingButton})
    end)
    FloatingFallback.Visible = not FloatingButton.IsLoaded
end)

local function setOpen(open)
    if open then
        FloatingButton.Visible = false
        Overlay.Visible = true
        Overlay.BackgroundTransparency = 1
        Main.Size = UDim2.fromOffset(730, 506)
        tween(Overlay, 0.18, {BackgroundTransparency = 0.48})
        tween(Main, 0.22, {Size = UDim2.fromOffset(756, 526)})
    else
        tween(Overlay, 0.16, {BackgroundTransparency = 1})
        local closing = tween(Main, 0.16, {Size = UDim2.fromOffset(730, 506)})
        closing.Completed:Connect(function()
            Overlay.Visible = false
            FloatingButton.Visible = true
        end)
    end
end

CloseButton.Activated:Connect(function()
    setOpen(false)
end)
FloatingButton.Activated:Connect(function()
    setOpen(true)
end)

local lastFlyUpdate = 0
local lastESPUpdate = 0
RunService.Heartbeat:Connect(function(deltaTime)
    if State.Flying and FlyMover and FlyRoot and FlyRoot.Parent then
        lastFlyUpdate += deltaTime
        if lastFlyUpdate >= 0.03 then
            lastFlyUpdate = 0
            local camera = workspace.CurrentCamera
            local direction = Vector3.zero

            if camera and not UserInputService:GetFocusedTextBox() then
                local look = camera.CFrame.LookVector
                local right = camera.CFrame.RightVector

                if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += look end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= look end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += right end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction -= right end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                    or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
                    direction -= Vector3.yAxis
                end
            end

            if direction.Magnitude > 1 then
                direction = direction.Unit
            end

            FlyMover.VectorVelocity = direction * State.FlySpeed
        end
    elseif State.Flying then
        stopFlight()
    end

    lastESPUpdate += deltaTime
    if lastESPUpdate >= 0.5 then
        lastESPUpdate = 0
        updateESP()
    end
end)

Players.PlayerAdded:Connect(function()
    task.delay(0.25, renderPlayerList)
end)
Players.PlayerRemoving:Connect(function(target)
    removeESP(target)
    renderPlayerList()
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not Overlay.Visible)
    end
end)

LocalPlayer.CharacterAdded:Connect(function(character)
    stopFlight()

    -- Wait for the new character's Humanoid instead of relying on a fixed delay.
    local humanoid = character:WaitForChild("Humanoid", 10)
    if humanoid and character == LocalPlayer.Character then
        applyMovement()
    end
end)

if LocalPlayer.Character then
    task.defer(applyMovement)
end


renderPlayerList()
refreshStatus()
refreshToggleButtons()
setOpen(true)

print("[Aoi Hub] Standalone Local Edition v" .. VERSION .. " loaded.")
