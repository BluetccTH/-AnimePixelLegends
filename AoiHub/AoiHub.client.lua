--[[
    Aoi Hub UI
    Roblox Studio LocalScript for an experience you own or are authorized to develop.

    Install:
      StarterPlayer > StarterPlayerScripts > LocalScript
      Replace the LocalScript contents with this file.

    This is a UI / client-side framework starter. It intentionally does not include
    executor APIs, remote code loading, game exploitation, or automation against
    experiences you do not own.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "AoiHubUI"

-- Upload the supplied JPG to Roblox Studio > Asset Manager > Images,
-- then paste its Image Asset ID here as: rbxassetid://1234567890
local LOGO_IMAGE = "rbxthumb://type=Asset&id=114908928388682&w=420&h=420"
local STALE_GUI_NAMES = {
    [GUI_NAME] = true,
    ["AoiHub"] = true,
    ["Aoi Hub"] = true,
    ["BlueCoreUI"] = true,
    ["BlueCore"] = true,
}

for _, child in ipairs(playerGui:GetChildren()) do
    if child:IsA("ScreenGui") and STALE_GUI_NAMES[child.Name] then
        child:Destroy()
    end
end

local Theme = {
    -- macOS-inspired graphite glass with a cool blue Aoi accent.
    Background = Color3.fromRGB(20, 22, 29),
    Surface = Color3.fromRGB(28, 31, 40),
    SurfaceRaised = Color3.fromRGB(39, 43, 54),
    SurfaceHover = Color3.fromRGB(51, 56, 69),
    Border = Color3.fromRGB(76, 82, 98),
    Text = Color3.fromRGB(247, 248, 252),
    Muted = Color3.fromRGB(164, 170, 184),
    Accent = Color3.fromRGB(103, 132, 255),
    AccentSoft = Color3.fromRGB(157, 176, 255),
    Success = Color3.fromRGB(48, 209, 88),
    Warning = Color3.fromRGB(255, 189, 46),
    Danger = Color3.fromRGB(255, 95, 86),
}

local State = {
    ActiveTab = "Dashboard",
    Notifications = true,
    CompactMode = false,
    DemoModule = false,
    SessionStarted = os.clock(),
    Logs = {},
    IsOpen = false,
}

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

local function addStroke(parent, color, transparency)
    return create("UIStroke", parent, {
        Color = color or Theme.Border,
        Transparency = transparency or 0,
        Thickness = 1,
    })
end

local function addPadding(parent, left, right, top, bottom)
    return create("UIPadding", parent, {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    })
end

local function addText(parent, value, size, color, font, properties)
    local props = {
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = color or Theme.Text,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = false,
    }
    for key, val in pairs(properties or {}) do
        props[key] = val
    end
    return create("TextLabel", parent, props)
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

local ScreenGui = create("ScreenGui", playerGui, {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = false,
    ScreenInsets = Enum.ScreenInsets.None,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 50,
})

local Overlay = create("Frame", ScreenGui, {
    Name = "Overlay",
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.42,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
})

local MainShadow = create("Frame", Overlay, {
    Name = "WindowShadow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 9),
    Size = UDim2.fromOffset(774, 504),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.42,
    BorderSizePixel = 0,
})
addCorner(MainShadow, 22)

local Main = create("Frame", Overlay, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(760, 490),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
addCorner(Main, 21)
addStroke(Main, Theme.Border, 0.18)
create("UIGradient", Main, {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 34, 45)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(17, 19, 26)),
    }),
    Rotation = 90,
})

local mainConstraint = create("UISizeConstraint", Main, {
    MinSize = Vector2.new(330, 300),
    MaxSize = Vector2.new(900, 620),
})
local mainScale = create("UIScale", Main, { Scale = 1 })
local shadowScale = create("UIScale", MainShadow, { Scale = 1 })

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local widthScale = (viewport.X - 28) / 760
    local heightScale = (viewport.Y - 28) / 490
    local scale = math.clamp(math.min(widthScale, heightScale, 1), 0.48, 1)
    mainScale.Scale = scale
    shadowScale.Scale = scale
end

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end
updateScale()

local Header = create("Frame", Main, {
    Name = "Header",
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 58),
})
addCorner(Header, 20)
create("UIGradient", Header, {
    Color = ColorSequence.new(
        Color3.fromRGB(42, 46, 59),
        Color3.fromRGB(28, 31, 40)
    ),
    Rotation = 90,
})
create("Frame", Header, {
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 0, 1, -16),
    Size = UDim2.new(1, 0, 0, 16),
})

local AccentBar = create("Frame", Header, {
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 4, 1, -20),
    Position = UDim2.fromOffset(0, 10),
})
addCorner(AccentBar, 4)

local LogoBadge = create("Frame", Header, {
    Name = "LogoBadge",
    BackgroundColor3 = Theme.SurfaceRaised,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(18, 11),
    Size = UDim2.fromOffset(36, 36),
})
addCorner(LogoBadge, 10)
addStroke(LogoBadge, Theme.Border, 0.25)

local LogoImage = create("ImageLabel", LogoBadge, {
    Name = "LogoImage",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, -4, 1, -4),
    Image = LOGO_IMAGE,
    ScaleType = Enum.ScaleType.Crop,
    Visible = true,
})
addCorner(LogoImage, 8)

addText(Header, "AOI", 18, Theme.Text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(63, 8),
    Size = UDim2.fromOffset(43, 20),
})
addText(Header, "HUB", 18, Theme.AccentSoft, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(106, 8),
    Size = UDim2.fromOffset(43, 20),
})
addText(Header, "ANIME PIXEL LEGENDS", 9, Theme.Muted, Enum.Font.GothamMedium, {
    Position = UDim2.fromOffset(64, 30),
    Size = UDim2.fromOffset(150, 15),
    TextTransparency = 0.1,
})

local HeaderStatus = create("Frame", Header, {
    BackgroundColor3 = Color3.fromRGB(20, 48, 43),
    BorderSizePixel = 0,
    Position = UDim2.new(1, -181, 0, 17),
    Size = UDim2.fromOffset(78, 24),
})
addCorner(HeaderStatus, 8)
create("Frame", HeaderStatus, {
    BackgroundColor3 = Theme.Success,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(9, 9),
    Size = UDim2.fromOffset(6, 6),
})
addText(HeaderStatus, "READY", 10, Theme.Success, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(21, 0),
    Size = UDim2.fromOffset(48, 24),
})

local function makeTrafficLight(name, color, xOffset)
    local button = create("TextButton", Header, {
        Name = name,
        AutoButtonColor = false,
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Position = UDim2.new(1, xOffset, 0, 22),
        Size = UDim2.fromOffset(12, 12),
        Text = "",
    })
    addCorner(button, 8)
    local stroke = addStroke(button, Color3.fromRGB(255, 255, 255), 0.72)
    stroke.Thickness = 0.7
    button.MouseEnter:Connect(function()
        tween(button, 0.12, { Size = UDim2.fromOffset(13, 13) })
    end)
    button.MouseLeave:Connect(function()
        tween(button, 0.12, { Size = UDim2.fromOffset(12, 12) })
    end)
    return button
end

-- Familiar macOS window controls: close, minimize and expand.
local CloseButton = makeTrafficLight("CloseWindow", Color3.fromRGB(255, 95, 86), -26)
local MinimizeButton = makeTrafficLight("MinimizeWindow", Color3.fromRGB(255, 189, 46), -48)
local ExpandButton = makeTrafficLight("ExpandWindow", Color3.fromRGB(39, 201, 63), -70)
local WindowExpanded = false

local Sidebar = create("Frame", Main, {
    Name = "Sidebar",
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 58),
    Size = UDim2.new(0, 174, 1, -58),
})
create("UIGradient", Sidebar, {
    Color = ColorSequence.new(
        Color3.fromRGB(31, 34, 44),
        Color3.fromRGB(25, 28, 36)
    ),
    Rotation = 90,
})
create("Frame", Sidebar, {
    BackgroundColor3 = Theme.Border,
    BackgroundTransparency = 0.5,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 10),
    Size = UDim2.new(0, 1, 1, -20),
})

addText(Sidebar, "WORKSPACE", 9, Theme.Muted, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(18, 23),
    Size = UDim2.new(1, -30, 0, 18),
})

local NavHolder = create("Frame", Sidebar, {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(10, 50),
    Size = UDim2.new(1, -20, 0, 176),
})
create("UIListLayout", NavHolder, {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local Content = create("Frame", Main, {
    Name = "Content",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(174, 58),
    Size = UDim2.new(1, -174, 1, -58),
})

local Footer = create("Frame", Sidebar, {
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 14, 1, -15),
    Size = UDim2.new(1, -28, 0, 42),
})
addText(Footer, "LOCAL CLIENT", 9, Theme.Muted, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, 0, 0, 15),
})
addText(Footer, player.DisplayName, 11, Theme.Text, Enum.Font.GothamMedium, {
    Position = UDim2.fromOffset(0, 17),
    Size = UDim2.new(1, 0, 0, 18),
    TextTruncate = Enum.TextTruncate.AtEnd,
})

local FloatingButton = create("ImageButton", ScreenGui, {
    Name = "OpenAoiHub",
    AnchorPoint = Vector2.new(0.5, 0.5),
    -- Default location: top-center, easy to spot without hugging either edge.
    Position = UDim2.new(0.5, 0, 0, 66),
    Size = UDim2.fromOffset(56, 56),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    Image = LOGO_IMAGE,
    ScaleType = Enum.ScaleType.Crop,
    ImageColor3 = Color3.new(1, 1, 1),
    Visible = false,
    AutoButtonColor = false,
})
addCorner(FloatingButton, 14)
addStroke(FloatingButton, Theme.AccentSoft, 0.15)
local LauncherScale = create("UIScale", FloatingButton, { Scale = 1 })

local function addLog(message, kind)
    local entry = {
        Time = os.date("%H:%M:%S"),
        Message = tostring(message),
        Kind = kind or "info",
    }
    table.insert(State.Logs, 1, entry)
    while #State.Logs > 30 do
        table.remove(State.Logs)
    end
end

addLog("Aoi Hub initialized for " .. player.Name, "success")

local NavButtons = {}
local renderTab

local function makeNavButton(name, order)
    local button = create("TextButton", NavHolder, {
        Name = name .. "Button",
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 37),
        Text = "",
        LayoutOrder = order,
    })
    addCorner(button, 9)
    local indicator = create("Frame", button, {
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.fromOffset(3, 21),
        Visible = false,
    })
    addCorner(indicator, 3)
    local label = addText(button, name, 12, Theme.Muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(1, -20, 1, 0),
    })
    NavButtons[name] = { Button = button, Indicator = indicator, Label = label }
    button.Activated:Connect(function()
        if renderTab then renderTab(name) end
    end)
    button.MouseEnter:Connect(function()
        if State.ActiveTab ~= name then
            tween(button, 0.12, { BackgroundColor3 = Theme.SurfaceRaised })
        end
    end)
    button.MouseLeave:Connect(function()
        if State.ActiveTab ~= name then
            tween(button, 0.12, { BackgroundColor3 = Theme.Surface })
        end
    end)
end

makeNavButton("Dashboard", 1)
makeNavButton("Modules", 2)
makeNavButton("Settings", 3)
makeNavButton("Logs", 4)
makeNavButton("About", 5)

local function clearContent()
    for _, child in ipairs(Content:GetChildren()) do
        child:Destroy()
    end
end

local function makePage(title, subtitle)
    clearContent()
    local page = create("ScrollingFrame", Content, {
        Name = title:gsub("%W", "") .. "Page",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
    })
    addPadding(page, 24, 24, 22, 24)
    local layout = create("UIListLayout", page, {
        Padding = UDim.new(0, 14),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 46)
    end)
    local heading = create("Frame", page, {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 52),
        LayoutOrder = 1,
    })
    addText(heading, title, 22, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 28),
    })
    addText(heading, subtitle, 11, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(1, 30),
        Size = UDim2.new(1, -2, 0, 18),
    })
    return page
end

local function makeCard(parent, height, order)
    local card = create("Frame", parent, {
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height),
        LayoutOrder = order or 2,
    })
    addCorner(card, 12)
    addStroke(card, Theme.Border, 0.35)
    return card
end

local function makeActionButton(parent, title, callback, width)
    local button = create("TextButton", parent, {
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(width or 130, 34),
        Text = title,
        TextColor3 = Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
    })
    addCorner(button, 8)
    button.MouseEnter:Connect(function() tween(button, 0.12, { BackgroundColor3 = Theme.AccentSoft }) end)
    button.MouseLeave:Connect(function() tween(button, 0.12, { BackgroundColor3 = Theme.Accent }) end)
    button.Activated:Connect(callback)
    return button
end

local function makeToggle(parent, title, description, initialValue, onChanged, order)
    local row = create("Frame", parent, {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 58),
        LayoutOrder = order or 1,
    })
    addText(row, title, 12, Theme.Text, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(0, 5),
        Size = UDim2.new(1, -70, 0, 20),
    })
    addText(row, description, 10, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(0, 27),
        Size = UDim2.new(1, -70, 0, 20),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local track = create("TextButton", row, {
        AutoButtonColor = false,
        BackgroundColor3 = initialValue and Theme.Accent or Theme.SurfaceRaised,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(42, 24),
        Text = "",
    })
    addCorner(track, 12)
    local knob = create("Frame", track, {
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        Position = initialValue and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(18, 18),
    })
    addCorner(knob, 9)
    local value = initialValue
    local function setValue(nextValue)
        value = nextValue == true
        tween(track, 0.14, { BackgroundColor3 = value and Theme.Accent or Theme.SurfaceRaised })
        tween(knob, 0.14, { Position = value and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3) })
        if onChanged then onChanged(value) end
    end
    track.Activated:Connect(function() setValue(not value) end)
    return {
        Frame = row,
        Get = function() return value end,
        Set = setValue,
    }
end

local function renderDashboard()
    local page = makePage("Dashboard", "A clean starting point for your own Roblox experience.")
    local hero = makeCard(page, 112, 2)
    hero.BackgroundColor3 = Theme.SurfaceRaised
    addText(hero, "WELCOME BACK", 9, Theme.AccentSoft, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(17, 14),
        Size = UDim2.new(1, -34, 0, 16),
    })
    addText(hero, "Your workspace is ready.", 18, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(17, 34),
        Size = UDim2.new(1, -34, 0, 28),
    })
    addText(hero, "Build features here and connect them to systems in your own game.", 10, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(18, 67),
        Size = UDim2.new(1, -36, 0, 24),
        TextWrapped = true,
    })

    local status = makeCard(page, 82, 3)
    addText(status, "SESSION STATUS", 9, Theme.Muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 11),
        Size = UDim2.new(1, -32, 0, 16),
    })
    local sessionValue = addText(status, "Running locally", 14, Theme.Success, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 34),
        Size = UDim2.new(1, -32, 0, 22),
    })
    local pingValue = addText(status, "Client: " .. player.Name, 10, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 57),
        Size = UDim2.new(1, -32, 0, 15),
    })

    local quick = makeCard(page, 88, 4)
    addText(quick, "QUICK ACTIONS", 9, Theme.Muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 16),
    })
    local logButton = makeActionButton(quick, "Add test log", function()
        addLog("Test action completed. No game state was changed.", "success")
        sessionValue.Text = "Test action completed"
        sessionValue.TextColor3 = Theme.Success
    end, 116)
    logButton.Position = UDim2.fromOffset(16, 40)
    local resetButton = makeActionButton(quick, "Reset status", function()
        sessionValue.Text = "Running locally"
        sessionValue.TextColor3 = Theme.Success
        addLog("Dashboard status reset.", "info")
    end, 116)
    resetButton.Position = UDim2.fromOffset(142, 40)

    local note = makeCard(page, 62, 5)
    addText(note, "NEXT STEP", 9, Theme.AccentSoft, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(15, 8),
        Size = UDim2.new(1, -30, 0, 15),
    })
    addText(note, "Add your own game systems as separate ModuleScripts.", 11, Theme.Text, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(15, 27),
        Size = UDim2.new(1, -30, 0, 22),
    })
end

local function renderModules()
    local page = makePage("Modules", "Toggle local UI options and wire your own modules here.")
    local card = makeCard(page, 222, 2)
    addPadding(card, 16, 16, 12, 10)
    create("UIListLayout", card, {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    addText(card, "BUILT-IN OPTIONS", 9, Theme.Muted, Enum.Font.GothamBold, {
        Size = UDim2.new(1, 0, 0, 20),
        LayoutOrder = 0,
    })
    makeToggle(card, "Demo module", "Example state toggle; does not modify the game.", State.DemoModule, function(value)
        State.DemoModule = value
        addLog("Demo module " .. (value and "enabled" or "disabled") .. ".", "info")
    end, 1)
    makeToggle(card, "Notifications", "Enable or disable local UI notification preference.", State.Notifications, function(value)
        State.Notifications = value
        addLog("Notifications " .. (value and "enabled" or "disabled") .. ".", "info")
    end, 2)
    makeToggle(card, "Compact mode", "Reserved for a compact layout in a future iteration.", State.CompactMode, function(value)
        State.CompactMode = value
        addLog("Compact mode " .. (value and "enabled" or "disabled") .. ".", "info")
    end, 3)

    local info = makeCard(page, 72, 3)
    addText(info, "MODULE API", 9, Theme.AccentSoft, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(15, 10),
        Size = UDim2.new(1, -30, 0, 15),
    })
    addText(info, "Use ModuleScripts + require() for features you create in your own place.", 10, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(15, 30),
        Size = UDim2.new(1, -30, 0, 30),
        TextWrapped = true,
    })
end

local function renderSettings()
    local page = makePage("Settings", "Interface preferences for this client session.")
    local card = makeCard(page, 142, 2)
    addPadding(card, 16, 16, 12, 10)
    create("UIListLayout", card, {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    addText(card, "GENERAL", 9, Theme.Muted, Enum.Font.GothamBold, {
        Size = UDim2.new(1, 0, 0, 20),
        LayoutOrder = 0,
    })
    makeToggle(card, "Show notifications", "Controls the notification preference used by your modules.", State.Notifications, function(value)
        State.Notifications = value
        addLog("Notification preference updated.", "info")
    end, 1)
    makeToggle(card, "Compact mode", "Keeps a preference flag for your future compact layout.", State.CompactMode, function(value)
        State.CompactMode = value
        addLog("Compact layout preference updated.", "info")
    end, 2)

    local controls = makeCard(page, 86, 3)
    addText(controls, "CONTROLS", 9, Theme.Muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 16),
    })
    addText(controls, "RightShift", 11, Theme.Text, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 34),
        Size = UDim2.fromOffset(90, 22),
    })
    addText(controls, "Open / close the interface", 10, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(110, 34),
        Size = UDim2.new(1, -126, 0, 22),
    })
end

local function renderLogs()
    local page = makePage("Logs", "Recent activity generated by this UI session.")
    local card = makeCard(page, 280, 2)
    addPadding(card, 14, 14, 12, 12)
    local list = create("ScrollingFrame", card, {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
    })
    local layout = create("UIListLayout", list, {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    for index, entry in ipairs(State.Logs) do
        local row = create("Frame", list, {
            BackgroundColor3 = Theme.SurfaceRaised,
            BorderSizePixel = 0,
            Size = UDim2.new(1, -4, 0, 43),
            LayoutOrder = index,
        })
        addCorner(row, 8)
        local color = entry.Kind == "success" and Theme.Success or (entry.Kind == "warning" and Theme.Warning or Theme.AccentSoft)
        create("Frame", row, {
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 8),
            Size = UDim2.fromOffset(3, 27),
        })
        addText(row, entry.Time, 9, Theme.Muted, Enum.Font.GothamMedium, {
            Position = UDim2.fromOffset(12, 2),
            Size = UDim2.fromOffset(58, 17),
        })
        addText(row, entry.Message, 10, Theme.Text, Enum.Font.Gotham, {
            Position = UDim2.fromOffset(72, 2),
            Size = UDim2.new(1, -84, 1, -4),
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
    end
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        list.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
    end)
    list.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)

    local clearButton = makeActionButton(page, "Clear logs", function()
        State.Logs = {}
        addLog("Log history cleared.", "info")
        renderLogs()
    end, 105)
    clearButton.LayoutOrder = 3
end

local function renderAbout()
    local page = makePage("About", "A polished macOS-inspired workspace for your Roblox project.")
    local card = makeCard(page, 180, 2)
    addText(card, "AOI HUB", 13, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 16),
        Size = UDim2.new(1, -32, 0, 24),
    })
    addText(card, "Version 1.3.0", 10, Theme.AccentSoft, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 43),
        Size = UDim2.new(1, -32, 0, 18),
    })
    addText(card, "Mac-style glass window, traffic-light controls, expandable Dynamic Island, draggable launcher, responsive sizing and session logs.", 11, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 70),
        Size = UDim2.new(1, -32, 0, 60),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    addText(card, "No external code is downloaded or executed.", 10, Theme.Success, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 142),
        Size = UDim2.new(1, -32, 0, 20),
    })
end

renderTab = function(name)
    State.ActiveTab = name
    for tabName, elements in pairs(NavButtons) do
        local selected = tabName == name
        tween(elements.Button, 0.12, {
            BackgroundColor3 = selected and Theme.SurfaceRaised or Theme.Surface,
        })
        elements.Indicator.Visible = selected
        elements.Label.TextColor3 = selected and Theme.Text or Theme.Muted
        elements.Label.Font = selected and Enum.Font.GothamSemibold or Enum.Font.GothamMedium
    end

    if name == "Dashboard" then
        renderDashboard()
    elseif name == "Modules" then
        renderModules()
    elseif name == "Settings" then
        renderSettings()
    elseif name == "Logs" then
        renderLogs()
    elseif name == "About" then
        renderAbout()
    end
end

local transitionId = 0
local NORMAL_WINDOW_SIZE = UDim2.fromOffset(760, 490)
local EXPANDED_WINDOW_SIZE = UDim2.fromOffset(900, 620)
local NORMAL_SHADOW_SIZE = UDim2.fromOffset(774, 504)
local EXPANDED_SHADOW_SIZE = UDim2.fromOffset(914, 634)

local function setOpen(isOpen)
    if State.IsOpen == isOpen then
        return
    end

    transitionId += 1
    local thisTransition = transitionId
    State.IsOpen = isOpen

    if isOpen then
        -- Hide the launcher while the app window opens.
        if FloatingButton.Visible then
            local fade = TweenService:Create(
                FloatingButton,
                TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { ImageTransparency = 1 }
            )
            local shrink = TweenService:Create(
                LauncherScale,
                TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.In),
                { Scale = 0.72 }
            )
            fade:Play()
            shrink:Play()
            shrink.Completed:Wait()
            if thisTransition ~= transitionId then return end
            FloatingButton.Visible = false
            FloatingButton.ImageTransparency = 0
            LauncherScale.Scale = 1
        else
            FloatingButton.Visible = false
        end

        Overlay.Visible = true
        Overlay.BackgroundTransparency = 1
        Main.Position = UDim2.new(0.5, 0, 0.5, 12)
        Main.Size = WindowExpanded and UDim2.fromOffset(870, 590) or UDim2.fromOffset(732, 462)
        MainShadow.Position = UDim2.new(0.5, 0, 0.5, 20)
        MainShadow.Size = WindowExpanded and UDim2.fromOffset(884, 604) or UDim2.fromOffset(746, 476)
        MainShadow.BackgroundTransparency = 0.68

        tween(Overlay, 0.22, { BackgroundTransparency = 0.42 })
        tween(MainShadow, 0.26, {
            Position = UDim2.new(0.5, 0, 0.5, 9),
            Size = WindowExpanded and EXPANDED_SHADOW_SIZE or NORMAL_SHADOW_SIZE,
            BackgroundTransparency = 0.42,
        })
        local openTween = tween(Main, 0.28, {
            Position = UDim2.fromScale(0.5, 0.5),
            Size = WindowExpanded and EXPANDED_WINDOW_SIZE or NORMAL_WINDOW_SIZE,
        })
        openTween.Completed:Wait()
        if thisTransition == transitionId then
            Main.Position = UDim2.fromScale(0.5, 0.5)
        end
    else
        -- Show the launcher with a small spring-like pop as the window closes.
        FloatingButton.Visible = true
        FloatingButton.ImageTransparency = 1
        LauncherScale.Scale = 0.72

        local pop = TweenService:Create(
            LauncherScale,
            TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Scale = 1 }
        )
        pop:Play()
        tween(FloatingButton, 0.22, { ImageTransparency = 0 })

        tween(Overlay, 0.22, { BackgroundTransparency = 1 })
        tween(MainShadow, 0.22, {
            Position = UDim2.new(0.5, 0, 0.5, 20),
            Size = UDim2.fromOffset(746, 476),
            BackgroundTransparency = 0.68,
        })
        local closeTween = tween(Main, 0.22, {
            Position = UDim2.new(0.5, 0, 0.5, 12),
            Size = UDim2.fromOffset(732, 462),
        })
        closeTween.Completed:Wait()
        if thisTransition == transitionId then
            Overlay.Visible = false
            Overlay.BackgroundTransparency = 0.42
            Main.Position = UDim2.fromScale(0.5, 0.5)
            Main.Size = WindowExpanded and EXPANDED_WINDOW_SIZE or NORMAL_WINDOW_SIZE
            MainShadow.Position = UDim2.new(0.5, 0, 0.5, 9)
            MainShadow.Size = WindowExpanded and EXPANDED_SHADOW_SIZE or NORMAL_SHADOW_SIZE
            MainShadow.BackgroundTransparency = 0.42
        end
    end
end

CloseButton.Activated:Connect(function() setOpen(false) end)
MinimizeButton.Activated:Connect(function() setOpen(false) end)
ExpandButton.Activated:Connect(function()
    WindowExpanded = not WindowExpanded
    local targetSize = WindowExpanded and EXPANDED_WINDOW_SIZE or NORMAL_WINDOW_SIZE
    local targetShadow = WindowExpanded and EXPANDED_SHADOW_SIZE or NORMAL_SHADOW_SIZE
    tween(Main, 0.22, { Size = targetSize })
    tween(MainShadow, 0.22, { Size = targetShadow })
end)

-- Floating logo clicks are handled by the drag/release controller below.
-- Keeping only one input path prevents a drag from being mistaken for a click.

-- Floating logo: click to toggle, drag to move.
-- Mouse position is sampled every frame because the MouseButton1 InputObject
-- created by InputBegan does not continuously update Position in Roblox.
local logoPressInput = nil
local logoDragStart = nil
local logoLastPointer = nil
local logoMoved = false
local DRAG_THRESHOLD = 5
local LOGO_SIZE = 56
local LOGO_DRAG_SIZE = 68

FloatingButton.Active = true
FloatingButton.Selectable = true
FloatingButton.ZIndex = 100

local function getPointerPosition()
    if logoPressInput and logoPressInput.UserInputType == Enum.UserInputType.MouseButton1 then
        -- ScreenInsets.None makes the GUI origin match GetMouseLocation() at screen (0, 0).
        return UserInputService:GetMouseLocation()
    elseif logoPressInput and logoPressInput.UserInputType == Enum.UserInputType.Touch then
        -- Touch InputObjects update Position while the touch is held.
        return Vector2.new(logoPressInput.Position.X, logoPressInput.Position.Y)
    end
    return nil
end

local function placeLogoCenterAt(pointerPosition, width)
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize
    local size = width or FloatingButton.AbsoluteSize.X
    local half = size / 2
    local x = pointerPosition.X
    local y = pointerPosition.Y

    if viewport then
        x = math.clamp(x, half, math.max(half, viewport.X - half))
        y = math.clamp(y, half, math.max(half, viewport.Y - half))
    end

    FloatingButton.AnchorPoint = Vector2.new(0.5, 0.5)
    FloatingButton.Position = UDim2.fromOffset(x, y)
end

FloatingButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        logoPressInput = input
        local initialPointer
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            initialPointer = UserInputService:GetMouseLocation()
        else
            initialPointer = Vector2.new(input.Position.X, input.Position.Y)
        end
        logoDragStart = initialPointer
        logoLastPointer = initialPointer
        logoMoved = false
    end
end)

-- Follow the actual cursor/touch on every rendered frame, not the stale
-- MouseButton1 InputObject.Position captured at the start of the click.
RunService.RenderStepped:Connect(function()
    if not logoPressInput or not logoDragStart then
        return
    end

    local pointer = getPointerPosition()
    if not pointer then
        return
    end

    logoLastPointer = pointer
    local delta = pointer - logoDragStart

    if not logoMoved and delta.Magnitude >= DRAG_THRESHOLD then
        logoMoved = true
        tween(FloatingButton, 0.10, {
            Size = UDim2.fromOffset(LOGO_DRAG_SIZE, LOGO_DRAG_SIZE),
        })
    end

    if logoMoved then
        -- The cursor/touch point is the exact center of the enlarged icon.
        placeLogoCenterAt(pointer, LOGO_DRAG_SIZE)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if not logoPressInput then
        return
    end

    local activeType = logoPressInput.UserInputType
    local isRelease =
        (activeType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
        or (activeType == Enum.UserInputType.Touch and input.UserInputType == Enum.UserInputType.Touch)

    if isRelease then
        local shouldToggle = not logoMoved
        local releasePosition = getPointerPosition() or logoLastPointer

        logoPressInput = nil
        logoDragStart = nil
        logoLastPointer = nil
        logoMoved = false

        tween(FloatingButton, 0.10, {
            Size = UDim2.fromOffset(LOGO_SIZE, LOGO_SIZE),
        })

        if shouldToggle then
            setOpen(not State.IsOpen)
        elseif releasePosition then
            -- After shrinking, keep the smaller icon centered at the release point.
            placeLogoCenterAt(releasePosition, LOGO_SIZE)
        end
    end
end)

-- Keep the center-anchored logo inside the screen after viewport changes.
local function keepLogoOnScreen()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local size = FloatingButton.AbsoluteSize
    local center = FloatingButton.AbsolutePosition + (size / 2)
    local half = size / 2
    local x = math.clamp(center.X, half.X, math.max(half.X, viewport.X - half.X))
    local y = math.clamp(center.Y, half.Y, math.max(half.Y, viewport.Y - half.Y))
    FloatingButton.AnchorPoint = Vector2.new(0.5, 0.5)
    FloatingButton.Position = UDim2.fromOffset(x, y)
end

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(keepLogoOnScreen)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not State.IsOpen)
    end
end)

-- Drag the window from its header. Ignore clicks on header buttons.
local dragging = false
local dragStart
local startPosition
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local target = input.Target
        if target == MinimizeButton then return end
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

renderTab("Dashboard")

-- Always reset the draggable logo to the top-center when this LocalScript starts.
-- The user can still drag it elsewhere during the current session.
do
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize
    if viewport then
        local half = FloatingButton.AbsoluteSize / 2
        local x = viewport.X / 2
        local y = math.max(half.Y + 12, 66)
        y = math.min(y, math.max(half.Y, viewport.Y - half.Y))
        FloatingButton.AnchorPoint = Vector2.new(0.5, 0.5)
        FloatingButton.Position = UDim2.fromOffset(x, y)
    end
end

setOpen(true) -- Show the hub and keep the top-center logo visible from startup.
print("[Aoi Hub] v1.4.0 loaded for " .. player.Name .. ". macOS glass UI with animated open/close and launcher pop. No persistent Dynamic Island.")