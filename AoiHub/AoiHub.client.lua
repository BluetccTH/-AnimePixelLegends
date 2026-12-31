--[[
    AOI HUB — UI ONLY
    Version: 3.3.5
    Install: StarterPlayer > StarterPlayerScripts as a LocalScript

    UI shell only: no gameplay controls or character features are included.
    Includes a draggable main panel and draggable floating reopen button.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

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

local VERSION = "3.3.5"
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
        TweenInfo.new(
            duration,
            style or Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out
        ),
        properties
    )
    tween:Play()
    return tween
end

-- ScreenGui.IgnoreGuiInset is true. Mouse coordinates from GetMouseLocation
-- already match this GUI coordinate space. Touch InputObject.Position is
-- inset-adjusted, so add the top-left GUI inset before positioning UI objects.
local function getPointerPosition(input, inputMode)
    if inputMode == "Mouse" then
        return UserInputService:GetMouseLocation()
    end

    local topLeftInset = GuiService:GetGuiInset()
    return Vector2.new(input.Position.X, input.Position.Y) + topLeftInset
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

    addLabel(
        pill,
        text,
        8,
        Theme.Text,
        UDim2.fromOffset(9, 0),
        UDim2.new(1, -18, 1, 0),
        Enum.Font.GothamBold
    )
    return pill
end

local ScreenGui = create("ScreenGui", PlayerGui, {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 80,
})

-- Some experiences continuously lock the mouse for camera control.
-- While Aoi Hub is active, keep a normal visible cursor so the floating icon
-- and the regular UI can be interacted with freely.
local mouseBehaviorConnection = UserInputService:GetPropertyChangedSignal("MouseBehavior"):Connect(function()
    if ScreenGui.Parent and UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end
end)

local mouseIconConnection = UserInputService:GetPropertyChangedSignal("MouseIconEnabled"):Connect(function()
    if ScreenGui.Parent and not UserInputService.MouseIconEnabled then
        UserInputService.MouseIconEnabled = true
    end
end)

UserInputService.WindowFocused:Connect(keepCursorFree)

ScreenGui.Destroying:Connect(function()
    if mouseBehaviorConnection then
        mouseBehaviorConnection:Disconnect()
    end
    if mouseIconConnection then
        mouseIconConnection:Disconnect()
    end

    pcall(function()
        UserInputService.MouseBehavior = savedMouseBehavior
        UserInputService.MouseIconEnabled = savedMouseIconEnabled
    end)
end)

local Overlay = create("Frame", ScreenGui, {
    Name = "Overlay",
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.48,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
})

local Shadow = create("Frame", Overlay, {
    Name = "Shadow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 9),
    Size = UDim2.fromOffset(770, 540),
    BackgroundColor3 = Color3.fromRGB(0, 2, 9),
    BackgroundTransparency = 0.22,
    BorderSizePixel = 0,
})
addCorner(Shadow, 22)

local Main = create("Frame", Overlay, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(756, 526),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
addCorner(Main, 20)
addStroke(Main, Theme.Border, 0.08, 1)

create("UIGradient", Main, {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 17, 34)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(5, 10, 21)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 15, 29)),
    }),
    Rotation = 90,
})

local MainScale = create("UIScale", Main, {Scale = 1})
local ShadowScale = create("UIScale", Shadow, {Scale = 1})

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    local scaleX = (viewport.X - 24) / 756
    local scaleY = (viewport.Y - 24) / 526
    local scale = math.clamp(math.min(scaleX, scaleY, 1), 0.25, 1)

    MainScale.Scale = scale
    ShadowScale.Scale = scale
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

-- Header
local Header = create("Frame", Main, {
    Name = "Header",
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 68),
    Active = true,
})
create("UIGradient", Header, {
    Color = ColorSequence.new(
        Color3.fromRGB(17, 39, 72),
        Color3.fromRGB(9, 18, 34)
    ),
    Rotation = 90,
})

local HeaderLine = create("Frame", Header, {
    Name = "HeaderLine",
    BackgroundColor3 = Theme.Bright,
    BackgroundTransparency = 0.48,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 0, 1, -1),
    Size = UDim2.new(1, 0, 0, 1),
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

local LogoFallback = create("TextLabel", Logo, {
    Name = "LogoFallback",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Font = Enum.Font.GothamBlack,
    Text = "✦",
    TextColor3 = Theme.Bright,
    TextSize = 24,
    ZIndex = LogoImage.ZIndex + 1,
})

task.spawn(function()
    pcall(function()
        ContentProvider:PreloadAsync({LogoImage})
    end)
    if LogoImage.Parent then
        LogoFallback.Visible = not LogoImage.IsLoaded
    end
end)

addLabel(
    Header,
    "AOI HUB",
    17,
    Theme.Text,
    UDim2.fromOffset(75, 12),
    UDim2.fromOffset(190, 23),
    Enum.Font.GothamBlack
)

addLabel(
    Header,
    "PREMIUM INTERFACE  ·  v" .. VERSION,
    8,
    Theme.Bright,
    UDim2.fromOffset(76, 37),
    UDim2.fromOffset(230, 15),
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

addLabel(
    ReadyPill,
    "READY",
    8,
    Theme.Green,
    UDim2.fromOffset(23, 0),
    UDim2.new(1, -28, 1, 0),
    Enum.Font.GothamBold
)

local pulse = TweenService:Create(
    ReadyDot,
    TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {BackgroundTransparency = 0.65}
)
pulse:Play()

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
addCorner(CloseButton, 10)
addStroke(CloseButton, Theme.Pink, 0.68)

local CloseScale = create("UIScale", CloseButton, {Scale = 1})
CloseButton.MouseEnter:Connect(function()
    animate(CloseButton, 0.12, {BackgroundColor3 = Theme.Pink})
    animate(CloseScale, 0.12, {Scale = 1.07})
end)
CloseButton.MouseLeave:Connect(function()
    animate(CloseButton, 0.14, {BackgroundColor3 = Theme.Danger})
    animate(CloseScale, 0.14, {Scale = 1})
end)

-- Main body
local Content = create("Frame", Main, {
    Name = "Content",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, 68),
    Size = UDim2.new(1, 0, 1, -68),
})

-- Hero banner
local Hero = create("Frame", Content, {
    Name = "Hero",
    BackgroundColor3 = Theme.Raised,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Position = UDim2.fromOffset(18, 17),
    Size = UDim2.new(1, -36, 0, 145),
})
addCorner(Hero, 16)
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
    Position = UDim2.fromOffset(18, 23),
    Size = UDim2.fromOffset(3, 96),
})
addCorner(HeroAccent, 3)

addLabel(
    Hero,
    "WELCOME TO YOUR SPACE",
    8,
    Theme.Cyan,
    UDim2.fromOffset(34, 20),
    UDim2.fromOffset(260, 16),
    Enum.Font.GothamBold
)

addLabel(
    Hero,
    "AOI HUB",
    29,
    Theme.Text,
    UDim2.fromOffset(32, 40),
    UDim2.fromOffset(390, 39),
    Enum.Font.GothamBlack
)

addLabel(
    Hero,
    "PLAYER SESSION  /  " .. LocalPlayer.DisplayName .. "  ·  @" .. LocalPlayer.Name,
    10,
    Theme.Muted,
    UDim2.fromOffset(35, 82),
    UDim2.fromOffset(390, 20),
    Enum.Font.Gotham
)

makePill(Hero, "DARK MODE", 34, 111, 83, Color3.fromRGB(24, 46, 76))
makePill(Hero, "BLUE ACCENT", 124, 111, 91, Color3.fromRGB(24, 46, 76))
makePill(Hero, "UI EDITION", 222, 111, 82, Color3.fromRGB(24, 46, 76))

-- Decorative orbital mark on the right side of the hero.
local OrbitOuter = create("Frame", Hero, {
    Name = "OrbitOuter",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(1, -112, 0.5, 0),
    Size = UDim2.fromOffset(170, 170),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})
addCorner(OrbitOuter, 100)
addStroke(OrbitOuter, Theme.Bright, 0.72, 1.2)

local OrbitInner = create("Frame", Hero, {
    Name = "OrbitInner",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(1, -112, 0.5, 0),
    Size = UDim2.fromOffset(124, 124),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.72,
    BorderSizePixel = 0,
})
addCorner(OrbitInner, 100)
addStroke(OrbitInner, Theme.Cyan, 0.55, 1)

local HeroLogo = create("ImageLabel", Hero, {
    Name = "HeroLogo",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(1, -112, 0.5, 0),
    Size = UDim2.fromOffset(106, 106),
    BackgroundColor3 = Theme.Raised,
    BorderSizePixel = 0,
    Image = "",
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Crop,
})
addCorner(HeroLogo, 100)
addStroke(HeroLogo, Theme.Cyan, 0.28, 1.5)

local HeroLogoFallback = create("TextLabel", HeroLogo, {
    Name = "LogoFallback",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Font = Enum.Font.GothamBlack,
    Text = "✦",
    TextColor3 = Theme.Bright,
    TextSize = 30,
    Visible = true,
    ZIndex = HeroLogo.ZIndex + 1,
})

-- Local-only avatar: this request uses the current client's UserId.
-- Every client loads its own avatar; no avatar is broadcast to other players.
task.spawn(function()
    for attempt = 1, 10 do
        if not HeroLogo.Parent then
            return
        end

        local success, imageUrl, isReady = pcall(function()
            return Players:GetUserThumbnailAsync(
                LocalPlayer.UserId,
                Enum.ThumbnailType.AvatarBust,
                Enum.ThumbnailSize.Size420x420
            )
        end)

        if success and imageUrl and imageUrl ~= "" then
            HeroLogo.Image = imageUrl

            pcall(function()
                ContentProvider:PreloadAsync({HeroLogo})
            end)

            if HeroLogo.Parent and HeroLogo.IsLoaded then
                HeroLogoFallback.Visible = false
                return
            end
        end

        if isReady then
            break
        end
        task.wait(0.35)
    end

    if HeroLogo.Parent and not HeroLogo.IsLoaded then
        HeroLogoFallback.Visible = true
    end
end)

local OrbitDot = create("Frame", Hero, {
    Name = "OrbitDot",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(1, -39, 0.5, -48),
    Size = UDim2.fromOffset(9, 9),
    BackgroundColor3 = Theme.Cyan,
    BorderSizePixel = 0,
})
addCorner(OrbitDot, 8)
addStroke(OrbitDot, Theme.Text, 0.35)

-- Section heading
addLabel(
    Content,
    "INTERFACE OVERVIEW",
    9,
    Theme.Text,
    UDim2.fromOffset(19, 174),
    UDim2.fromOffset(250, 18),
    Enum.Font.GothamBold
)

addLabel(
    Content,
    "DESIGNED IN BLUE",
    8,
    Theme.Muted,
    UDim2.new(1, -165, 0, 174),
    UDim2.fromOffset(145, 18),
    Enum.Font.GothamBold
).TextXAlignment = Enum.TextXAlignment.Right

local function makeCard(name, position, size)
    local card = create("Frame", Content, {
        Name = name,
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Position = position,
        Size = size,
    })
    addCorner(card, 14)
    addStroke(card, Theme.Border, 0.35, 1)

    create("UIGradient", card, {
        Color = ColorSequence.new(
            Color3.fromRGB(14, 27, 48),
            Color3.fromRGB(8, 16, 30)
        ),
        Rotation = 90,
    })

    return card
end

-- Visual identity card
local IdentityCard = makeCard(
    "IdentityCard",
    UDim2.fromOffset(18, 199),
    UDim2.fromOffset(350, 137)
)

addLabel(
    IdentityCard,
    "01  /  VISUAL IDENTITY",
    9,
    Theme.Bright,
    UDim2.fromOffset(15, 13),
    UDim2.new(1, -30, 0, 16),
    Enum.Font.GothamBold
)

addLabel(
    IdentityCard,
    "Midnight blue palette",
    12,
    Theme.Text,
    UDim2.fromOffset(15, 36),
    UDim2.new(1, -30, 0, 20),
    Enum.Font.GothamSemibold
)

addLabel(
    IdentityCard,
    "A calm, high-contrast interface system.",
    8,
    Theme.Muted,
    UDim2.fromOffset(15, 58),
    UDim2.new(1, -30, 0, 16),
    Enum.Font.Gotham
)

local swatches = {
    {Color = Theme.Background, Width = 65},
    {Color = Theme.Surface, Width = 65},
    {Color = Theme.Accent, Width = 65},
    {Color = Theme.Cyan, Width = 65},
}

local swatchX = 15
for index, swatch in ipairs(swatches) do
    local swatchFrame = create("Frame", IdentityCard, {
        Name = "Swatch" .. index,
        BackgroundColor3 = swatch.Color,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(swatchX, 91),
        Size = UDim2.fromOffset(swatch.Width, 23),
    })
    addCorner(swatchFrame, 6)
    addStroke(swatchFrame, Theme.Text, 0.83)
    swatchX += swatch.Width + 8
end

addLabel(
    IdentityCard,
    "#050913     #0A1222     #2269D3     #5BDCFF",
    7,
    Theme.Muted,
    UDim2.fromOffset(15, 117),
    UDim2.new(1, -25, 0, 12),
    Enum.Font.Code
)

-- Window controls card
local ControlsCard = makeCard(
    "ControlsCard",
    UDim2.fromOffset(386, 199),
    UDim2.fromOffset(352, 137)
)

addLabel(
    ControlsCard,
    "02  /  WINDOW CONTROLS",
    9,
    Theme.Bright,
    UDim2.fromOffset(15, 13),
    UDim2.new(1, -30, 0, 16),
    Enum.Font.GothamBold
)

local function addControlRow(parent, y, keyText, description, keyWidth)
    local key = create("Frame", parent, {
        BackgroundColor3 = Theme.Raised,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(15, y),
        Size = UDim2.fromOffset(keyWidth, 23),
    })
    addCorner(key, 6)
    addStroke(key, Theme.Border, 0.28)

    local keyLabel = addLabel(
        key,
        keyText,
        8,
        Theme.Text,
        UDim2.fromOffset(0, 0),
        UDim2.fromScale(1, 1),
        Enum.Font.GothamBold
    )
    keyLabel.TextXAlignment = Enum.TextXAlignment.Center

    addLabel(
        parent,
        description,
        9,
        Theme.Muted,
        UDim2.fromOffset(15 + keyWidth + 12, y),
        UDim2.new(1, -(keyWidth + 42), 0, 23),
        Enum.Font.Gotham
    )
end

addControlRow(ControlsCard, 39, "RIGHT SHIFT", "Show / hide window", 86)
addControlRow(ControlsCard, 69, "HEADER", "Drag to move panel", 86)
addControlRow(ControlsCard, 99, "FLOATING LOGO", "Drag or tap to reopen", 86)

-- Footer
local Footer = create("Frame", Content, {
    Name = "Footer",
    BackgroundColor3 = Theme.Surface,
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(18, 351),
    Size = UDim2.new(1, -36, 0, 54),
})
addCorner(Footer, 12)
addStroke(Footer, Theme.Border, 0.5)

local FooterDot = create("Frame", Footer, {
    Name = "FooterDot",
    BackgroundColor3 = Theme.Green,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(15, 22),
    Size = UDim2.fromOffset(8, 8),
})
addCorner(FooterDot, 8)

addLabel(
    Footer,
    "INTERFACE READY",
    9,
    Theme.Text,
    UDim2.fromOffset(31, 10),
    UDim2.fromOffset(160, 16),
    Enum.Font.GothamBold
)

addLabel(
    Footer,
    "Aoi Hub UI shell is running locally.",
    8,
    Theme.Muted,
    UDim2.fromOffset(31, 27),
    UDim2.fromOffset(300, 14),
    Enum.Font.Gotham
)

addLabel(
    Footer,
    "BUILD  " .. VERSION,
    8,
    Theme.Bright,
    UDim2.new(1, -112, 0, 0),
    UDim2.fromOffset(96, 54),
    Enum.Font.GothamBold
).TextXAlignment = Enum.TextXAlignment.Right

-- Floating logo button used to reopen the window.
local OpenButton = create("ImageButton", ScreenGui, {
    Name = "OpenAoiHub",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0, 66),
    Size = UDim2.fromOffset(48, 48),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    Image = LOGO_IMAGE,
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Crop,
    Visible = false,
    AutoButtonColor = false,
})
addCorner(OpenButton, 15)
addStroke(OpenButton, Theme.Bright, 0.08, 1.2)

local OpenFallback = create("TextLabel", OpenButton, {
    Name = "LogoFallback",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Font = Enum.Font.GothamBlack,
    Text = "✦",
    TextColor3 = Theme.Text,
    TextSize = 24,
    ZIndex = OpenButton.ZIndex + 1,
})

task.spawn(function()
    pcall(function()
        ContentProvider:PreloadAsync({OpenButton})
    end)
    if OpenButton.Parent then
        OpenFallback.Visible = not OpenButton.IsLoaded
    end
end)

local OpenScale = create("UIScale", OpenButton, {Scale = 1})
OpenButton.MouseEnter:Connect(function()
    animate(OpenScale, 0.12, {Scale = 1.08})
    animate(OpenButton, 0.12, {BackgroundColor3 = Theme.Bright})
end)
OpenButton.MouseLeave:Connect(function()
    animate(OpenScale, 0.14, {Scale = 1})
    animate(OpenButton, 0.14, {BackgroundColor3 = Theme.Accent})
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
        Main.Size = UDim2.fromOffset(730, 506)

        animate(Overlay, 0.18, {BackgroundTransparency = 0.48})
        animate(Main, 0.22, {Size = UDim2.fromOffset(756, 526)})
    else
        animate(Overlay, 0.16, {BackgroundTransparency = 1})
        local closingTween = animate(Main, 0.16, {
            Size = UDim2.fromOffset(730, 506),
        })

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

-- Floating logo drag: short click reopens, drag moves the logo.
local floatingPressed = false
local floatingMode = nil
local floatingInput = nil
local floatingStart = nil
local floatingMoved = false
local FLOATING_DRAG_THRESHOLD = 7

OpenButton.InputBegan:Connect(function(input)
    keepCursorFree()
    local inputType = input.UserInputType
    if inputType ~= Enum.UserInputType.MouseButton1
        and inputType ~= Enum.UserInputType.Touch then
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

    local isMouseMove = floatingMode == "Mouse"
        and input.UserInputType == Enum.UserInputType.MouseMovement
    local isTouchMove = floatingMode == "Touch"
        and input.UserInputType == Enum.UserInputType.Touch
        and input == floatingInput

    if not isMouseMove and not isTouchMove then
        return
    end

    local pointerPosition = getPointerPosition(input, floatingMode)
    local delta = pointerPosition - floatingStart
    if delta.Magnitude >= FLOATING_DRAG_THRESHOLD then
        floatingMoved = true
    end
    if not floatingMoved then
        return
    end

    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1024, 768)
    local halfWidth = OpenButton.AbsoluteSize.X / 2
    local halfHeight = OpenButton.AbsoluteSize.Y / 2

    local minX = math.min(halfWidth + 6, viewport.X - halfWidth - 6)
    local maxX = math.max(halfWidth + 6, viewport.X - halfWidth - 6)
    local minY = math.min(halfHeight + 6, viewport.Y - halfHeight - 6)
    local maxY = math.max(halfHeight + 6, viewport.Y - halfHeight - 6)

    -- Snap the icon center directly to the actual pointer position.
    -- Mouse and touch are converted into the ScreenGui's coordinate space.
    local centerX = math.clamp(pointerPosition.X, minX, maxX)
    local centerY = math.clamp(pointerPosition.Y, minY, maxY)
    OpenButton.Position = UDim2.fromOffset(centerX, centerY)
end)

UserInputService.InputEnded:Connect(function(input)
    if not floatingPressed then
        return
    end

    local released = (floatingMode == "Mouse"
        and input.UserInputType == Enum.UserInputType.MouseButton1)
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

-- Main panel drag: header only; exclude the close button.
local dragging = false
local dragMode = nil
local dragInput = nil
local dragStart = nil
local startCenter = nil

local function endDrag(input)
    if not dragging then
        return
    end

    if dragMode == "Mouse" and input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    elseif dragMode == "Touch" and input == dragInput then
        dragging = false
    end

    if not dragging then
        dragMode = nil
        dragInput = nil
        dragStart = nil
        startCenter = nil
    end
end

Header.InputBegan:Connect(function(input)
    keepCursorFree()
    local inputType = input.UserInputType
    if inputType ~= Enum.UserInputType.MouseButton1
        and inputType ~= Enum.UserInputType.Touch then
        return
    end

    local closePosition = CloseButton.AbsolutePosition
    local closeSize = CloseButton.AbsoluteSize
    local pointer = getPointerPosition(
        input,
        inputType == Enum.UserInputType.Touch and "Touch" or "Mouse"
    )
    local insideClose = pointer.X >= closePosition.X
        and pointer.X <= closePosition.X + closeSize.X
        and pointer.Y >= closePosition.Y
        and pointer.Y <= closePosition.Y + closeSize.Y
    if insideClose then
        return
    end

    dragging = true
    dragMode = inputType == Enum.UserInputType.Touch and "Touch" or "Mouse"
    dragInput = inputType == Enum.UserInputType.Touch and input or nil
    dragStart = getPointerPosition(input, dragMode)
    startCenter = Vector2.new(
        Main.AbsolutePosition.X + Main.AbsoluteSize.X / 2,
        Main.AbsolutePosition.Y + Main.AbsoluteSize.Y / 2
    )
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging or not dragStart or not startCenter then
        return
    end

    local isMouseMove = dragMode == "Mouse"
        and input.UserInputType == Enum.UserInputType.MouseMovement
    local isTouchMove = dragMode == "Touch"
        and input.UserInputType == Enum.UserInputType.Touch
        and input == dragInput

    if not isMouseMove and not isTouchMove then
        return
    end

    local pointerPosition = getPointerPosition(input, dragMode)
    local delta = pointerPosition - dragStart
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1024, 768)
    local halfWidth = Main.AbsoluteSize.X / 2
    local halfHeight = Main.AbsoluteSize.Y / 2

    -- Keep the cursor free: the window follows the drag without locking
    -- the mouse or forcing the panel into a fixed corner/edge.
    local centerX = startCenter.X + delta.X
    local centerY = startCenter.Y + delta.Y
    local offsetX = centerX - viewport.X / 2
    local offsetY = centerY - viewport.Y / 2

    Main.Position = UDim2.new(0.5, offsetX, 0.5, offsetY)
    Shadow.Position = UDim2.new(0.5, offsetX, 0.5, offsetY + 9)
end)

UserInputService.InputEnded:Connect(endDrag)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not isOpen)
    end
end)

setOpen(true)

print("[Aoi Hub] Premium UI Only v" .. VERSION .. " loaded.")
