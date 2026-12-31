--[[
    AOI HUB — UI ONLY
    Version: 3.2.0
    Install: StarterPlayer > StarterPlayerScripts as a LocalScript

    Interface only: theme, logo, open/close, RightShift, drag and responsive scaling.
    No movement, ESP, player scan, teleport, or gameplay logic is included.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local VERSION = "3.2.0"
local LOGO_IMAGE = "rbxthumb://type=Asset&id=114908928388682&w=420&h=420"
local GUI_NAME = "AoiHubUI"

local Theme = {
    Background = Color3.fromRGB(5, 10, 20),
    Surface = Color3.fromRGB(10, 19, 35),
    Raised = Color3.fromRGB(16, 31, 55),
    Border = Color3.fromRGB(43, 75, 119),
    Text = Color3.fromRGB(242, 247, 255),
    Muted = Color3.fromRGB(150, 177, 211),
    Accent = Color3.fromRGB(29, 91, 182),
    Bright = Color3.fromRGB(117, 185, 255),
    Pink = Color3.fromRGB(255, 125, 198),
    Danger = Color3.fromRGB(132, 43, 68),
}

local oldGui = PlayerGui:FindFirstChild(GUI_NAME)
if oldGui then
    oldGui:Destroy()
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

local function animate(object, duration, properties)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

local ScreenGui = create("ScreenGui", PlayerGui, {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 80,
})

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
    Position = UDim2.new(0.5, 0, 0.5, 8),
    Size = UDim2.fromOffset(770, 540),
    BackgroundColor3 = Color3.fromRGB(0, 3, 10),
    BackgroundTransparency = 0.30,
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
addStroke(Main, Theme.Border, 0.12, 1)

create("UIGradient", Main, {
    Color = ColorSequence.new(Theme.Background, Color3.fromRGB(9, 24, 44)),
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
    local scale = math.clamp(math.min(scaleX, scaleY, 1), 0.48, 1)

    MainScale.Scale = scale
    ShadowScale.Scale = scale
end

local function bindCamera(camera)
    if not camera then
        return
    end
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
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
    Size = UDim2.new(1, 0, 0, 62),
    Active = true,
})
create("UIGradient", Header, {
    Color = ColorSequence.new(Color3.fromRGB(17, 42, 76), Theme.Surface),
    Rotation = 90,
})

local Logo = create("Frame", Header, {
    Name = "Logo",
    BackgroundColor3 = Theme.Raised,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(18, 12),
    Size = UDim2.fromOffset(38, 38),
})
addCorner(Logo, 12)
addStroke(Logo, Theme.Bright, 0.28)

local LogoImage = create("ImageLabel", Logo, {
    Name = "LogoImage",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(3, 3),
    Size = UDim2.new(1, -6, 1, -6),
    Image = LOGO_IMAGE,
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Fit,
})
addCorner(LogoImage, 9)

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
    UDim2.fromOffset(68, 10),
    UDim2.fromOffset(180, 22),
    Enum.Font.GothamBlack
)

addLabel(
    Header,
    "INTERFACE ONLY  ·  v" .. VERSION,
    8,
    Theme.Bright,
    UDim2.fromOffset(69, 34),
    UDim2.fromOffset(230, 16),
    Enum.Font.GothamBold
)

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
addCorner(CloseButton, 9)
addStroke(CloseButton, Theme.Pink, 0.72)

local Content = create("Frame", Main, {
    Name = "Content",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, 62),
    Size = UDim2.new(1, 0, 1, -62),
})

local WelcomePanel = create("Frame", Content, {
    Name = "WelcomePanel",
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(18, 18),
    Size = UDim2.new(1, -36, 0, 112),
})
addCorner(WelcomePanel, 14)
addStroke(WelcomePanel, Theme.Border, 0.38)

create("UIGradient", WelcomePanel, {
    Color = ColorSequence.new(Theme.Surface, Theme.Raised),
    Rotation = 90,
})

addLabel(
    WelcomePanel,
    "AOI HUB",
    15,
    Theme.Text,
    UDim2.fromOffset(18, 17),
    UDim2.new(1, -36, 0, 24),
    Enum.Font.GothamBlack
)

addLabel(
    WelcomePanel,
    "Dark interface  ·  Blue accent  ·  Responsive layout",
    10,
    Theme.Muted,
    UDim2.fromOffset(18, 47),
    UDim2.new(1, -36, 0, 20),
    Enum.Font.Gotham
)

local AccentLine = create("Frame", WelcomePanel, {
    Name = "AccentLine",
    BackgroundColor3 = Theme.Bright,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(18, 82),
    Size = UDim2.fromOffset(94, 2),
})
addCorner(AccentLine, 2)

local FooterPanel = create("Frame", Content, {
    Name = "FooterPanel",
    BackgroundColor3 = Theme.Surface,
    BackgroundTransparency = 0.22,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 18, 0, 144),
    Size = UDim2.new(1, -36, 0, 42),
})
addCorner(FooterPanel, 10)
addStroke(FooterPanel, Theme.Border, 0.58)

addLabel(
    FooterPanel,
    "UI SHELL  /  READY",
    9,
    Theme.Bright,
    UDim2.fromOffset(13, 0),
    UDim2.new(1, -26, 1, 0),
    Enum.Font.GothamBold
)

local OpenButton = create("ImageButton", ScreenGui, {
    Name = "OpenAoiHub",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0, 64),
    Size = UDim2.fromOffset(46, 46),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    Image = LOGO_IMAGE,
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Fit,
    Visible = false,
    AutoButtonColor = false,
})
addCorner(OpenButton, 14)
addStroke(OpenButton, Theme.Bright, 0.12, 1)

local OpenFallback = create("TextLabel", OpenButton, {
    Name = "LogoFallback",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Font = Enum.Font.GothamBlack,
    Text = "A",
    TextColor3 = Theme.Text,
    TextSize = 23,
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

local isOpen = false
local transitionId = 0

local function setOpen(open)
    transitionId += 1
    local thisTransition = transitionId
    isOpen = open

    if open then
        OpenButton.Visible = false
        Overlay.Visible = true
        Overlay.BackgroundTransparency = 1
        Main.Size = UDim2.fromOffset(730, 506)

        animate(Overlay, 0.18, {
            BackgroundTransparency = 0.48,
        })
        animate(Main, 0.22, {
            Size = UDim2.fromOffset(756, 526),
        })
    else
        animate(Overlay, 0.16, {
            BackgroundTransparency = 1,
        })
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

OpenButton.Activated:Connect(function()
    setOpen(true)
end)

-- Drag the window from the header (mouse and touch).
local dragging = false
local dragInput = nil
local dragStart = nil
local startPosition = nil

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                dragInput = nil
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging or input ~= dragInput or not dragStart or not startPosition then
        return
    end

    local delta = input.Position - dragStart
    local newX = startPosition.X.Offset + delta.X
    local newY = startPosition.Y.Offset + delta.Y

    Main.Position = UDim2.new(
        startPosition.X.Scale,
        newX,
        startPosition.Y.Scale,
        newY
    )

    Shadow.Position = UDim2.new(
        startPosition.X.Scale,
        newX,
        startPosition.Y.Scale,
        newY + 8
    )
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not isOpen)
    end
end)

setOpen(true)

print("[Aoi Hub] UI Only v" .. VERSION .. " loaded.")
