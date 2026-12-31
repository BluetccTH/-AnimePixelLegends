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
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "AoiHubUI"
local SCRIPT_VERSION = "2.9.0"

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

-- Aoi Hub Midnight Blue: one consistent blue-black theme.
-- No light/white appearance mode. Bright foreground colors are reserved for legibility.
local Theme = {
    Background = Color3.fromRGB(5, 10, 20),
    Surface = Color3.fromRGB(10, 19, 35),
    SurfaceRaised = Color3.fromRGB(16, 31, 55),
    SurfaceHover = Color3.fromRGB(23, 47, 81),
    Border = Color3.fromRGB(43, 75, 119),
    Text = Color3.fromRGB(242, 247, 255),
    Muted = Color3.fromRGB(173, 198, 229),
    Accent = Color3.fromRGB(29, 91, 182),
    AccentSoft = Color3.fromRGB(29, 98, 197),
    AccentBright = Color3.fromRGB(117, 185, 255),
    Pink = Color3.fromRGB(255, 125, 198),
    Success = Color3.fromRGB(91, 224, 166),
    SuccessSurface = Color3.fromRGB(17, 78, 59),
    Warning = Color3.fromRGB(255, 205, 112),
    Danger = Color3.fromRGB(132, 43, 68),
}



local State = {
    ActiveTab = "Dashboard",
    IsOpen = false,
    Language = "th",
    GuideInputs = {
        Chapter = "1",
        Difficulty = "1",
        PlayerLevel = "100",
        GearRarity = "5",
        GearLevel = "0",
        SkillXP = "0",
    },
    TeamSlots = {"", "", "", "", "", ""},
    CodeEntries = {
        {Code = "", Redeemed = false},
        {Code = "", Redeemed = false},
        {Code = "", Redeemed = false},
        {Code = "", Redeemed = false},
        {Code = "", Redeemed = false},
        {Code = "", Redeemed = false},
    },
    MapGuide = {
        Mode = "areas",
        SelectedMap = "hub",
        SelectedZone = "play",
        SelectedChapter = 1,
        CatalogFilter = "all",
    },
    Admin = {
        Access = false,
        Checked = false,
        FlyEnabled = false,
        ESPEnabled = false,
        WalkSpeed = 32,
        JumpPower = 70,
        FlySpeed = 60,
        Notice = "",
    },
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


local UI_TH = {
    ["WORKSPACE"] = "เมนูหลัก",
    ["Dashboard"] = "หน้าหลัก",
    ["Smart Guide"] = "คู่มืออัจฉริยะ",
    ["My Toolkit"] = "ชุดเครื่องมือของฉัน",
    ["Map Guide"] = "แผนที่เกม",
    ["Safe Haven"] = "จุดพักใจ",
    ["Team Builder"] = "วางแผนทีม",
    ["TEAM BUILDER"] = "วางแผนทีม",
    ["CODE TRACKER"] = "ติดตามโค้ด",
    ["Team Builder and Code Tracker · manual tools"] = "เครื่องมือวางแผนทีมและติดตามโค้ดแบบกรอกเอง",
    ["Enter up to six fighter names manually."] = "กรอกชื่อนักสู้ได้สูงสุด 6 ช่องด้วยตนเอง",
    ["TEAM SLOTS"] = "ช่องจัดทีม",
    ["Filled slots: 0 / 6"] = "กรอกแล้ว: 0 / 6 ช่อง",
    ["Clear Team"] = "ล้างทีม",
    ["Code Tracker"] = "ติดตามโค้ด",
    ["Enter codes you want to keep track of."] = "บันทึกโค้ดที่ต้องการติดตามด้วยตนเอง",
    ["CODE"] = "โค้ด",
    ["Not Redeemed"] = "ยังไม่ได้ใช้",
    ["Redeemed"] = "ใช้แล้ว",
    ["Codes saved: 0 / 6 · Redeemed: 0"] = "บันทึกแล้ว: 0 / 6 · ใช้แล้ว: 0",
    ["Clear Codes"] = "ล้างโค้ด",
    ["Manual tools only. Aoi does not read live inventory, claim rewards, or activate game remotes."] = "เครื่องมือบันทึกด้วยตนเองเท่านั้น Aoi ไม่อ่านคลังไอเทม ไม่กดรับรางวัล และไม่เรียก Remote ของเกม",
    ["Open My Toolkit"] = "เปิดชุดเครื่องมือ",

    ["A little helper for your Anime Pixel Legends journey."] = "ผู้ช่วยตัวน้อยสำหรับการผจญภัยใน Anime Pixel Legends",
    ["AOI'S LITTLE ASSISTANT  ♡"] = "ผู้ช่วยตัวน้อยของ AOI  ♡",
    ["Let's make your next step easy!"] = "มาทำให้ขั้นตอนต่อไปง่ายขึ้นกัน!",
    ["Story, Gear and Skill Tree suggestions — updated while you type."] = "คำแนะนำ Story, Gear และ Skill Tree จะอัปเดตขณะพิมพ์",
    ["YOUR SMART GUIDE"] = "คู่มืออัจฉริยะของคุณ",
    ["One place for live level, gear and XP estimates."] = "รวมการคำนวณเลเวล อุปกรณ์ และ XP ไว้ในที่เดียว",
    ["Open Guide  ✧"] = "เปิดคู่มือ  ✧",
    ["♡  Calculations are local estimates based on the checked-in game dump."] = "♡  ผลคำนวณเป็นค่าประมาณจากข้อมูลเกมที่บันทึกไว้",
    ["Edit a value and Aoi updates the estimates automatically."] = "แก้ไขค่า แล้ว Aoi จะคำนวณผลลัพธ์ให้อัตโนมัติ",
    ["SMART SUGGESTIONS"] = "คำแนะนำอัจฉริยะ",
    ["Story: checking map reference…"] = "Story: กำลังตรวจสอบระดับแผนที่…",
    ["Gear: checking upgrade estimate…"] = "Gear: กำลังคำนวณค่าอัปเกรด…",
    ["Skill Tree: checking XP progress…"] = "Skill Tree: กำลังตรวจสอบ XP…",
    ["STORY PROGRESS"] = "ความคืบหน้าเนื้อเรื่อง",
    ["CHAPTER 1–13"] = "บทที่ 1–13",
    ["DIFFICULTY 1–4"] = "ระดับความยาก 1–4",
    ["PLAYER LEVEL"] = "เลเวลผู้เล่น",
    ["Calculating map reference…"] = "กำลังคำนวณระดับแผนที่…",
    ["Level comparison is informational, not a combat-power guarantee."] = "ข้อมูลเปรียบเทียบเลเวลเท่านั้น ไม่ใช่การรับประกันพลังต่อสู้",
    ["GEAR PLANNER"] = "วางแผนอุปกรณ์",
    ["RARITY 1–8"] = "ระดับหายาก 1–8",
    ["GEAR LEVEL 0–10"] = "เลเวลอุปกรณ์ 0–10",
    ["Calculating upgrade and salvage estimate…"] = "กำลังคำนวณค่าอัปเกรดและแลกคืน…",
    ["Limited / Secret, crafted items, gifts and perfect X-grade gear are marked protected by the game's own warning."] = "เกมระบุว่า Limited / Secret, ไอเทมคราฟต์, ของขวัญ และอุปกรณ์ X-grade สมบูรณ์จะได้รับการปกป้อง",
    ["SKILL TREE PLANNER"] = "วางแผน Skill Tree",
    ["TOTAL SKILL XP"] = "XP ของ Skill Tree ทั้งหมด",
    ["Calculating Skill Tree progress…"] = "กำลังคำนวณความคืบหน้า Skill Tree…",
    ["Unlock level 80 · Maximum 12 points · Reset cost 25,000 gems (dump reference)."] = "ปลดล็อกเลเวล 80 · สูงสุด 12 แต้ม · รีเซ็ต 25,000 Gems (ตามข้อมูลดัมป์)",
    ["Auto-update is local only. Aoi Hub does not read inventory, change game settings, invoke remotes or automate combat / farming / quests."] = "การคำนวณอัตโนมัติทำงานในเครื่องเท่านั้น Aoi Hub ไม่อ่านคลังไอเทม ไม่เปลี่ยนการตั้งค่าเกม ไม่เรียก Remote และไม่เล่นต่อสู้ / ฟาร์ม / เควสต์แทนผู้เล่น",
}
local function localizeText(value)
    if State.Language == "th" and type(value) == "string" then
        return UI_TH[value] or value
    end
    return value
end

local function addText(parent, value, size, color, font, properties)
    local props = {
        BackgroundTransparency = 1,
        Text = localizeText(value),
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
    BackgroundTransparency = 0.62,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
})

local MainShadow = create("Frame", Overlay, {
    Name = "WindowShadow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 9),
    Size = UDim2.fromOffset(774, 504),
    BackgroundColor3 = Color3.fromRGB(1, 4, 11),
    BackgroundTransparency = 0.34,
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
local MainGradient = create("UIGradient", Main, {
    Color = ColorSequence.new(
        Color3.fromRGB(7, 18, 36),
        Color3.fromRGB(10, 27, 50)
    ),
    Rotation = 90,
})

create("UISizeConstraint", Main, {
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
addStroke(Header, Theme.Border, 0.58)
local HeaderGradient = create("UIGradient", Header, {
    Color = ColorSequence.new(
        Color3.fromRGB(16, 39, 70),
        Color3.fromRGB(10, 27, 49)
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
addText(Header, "HUB", 18, Theme.AccentBright, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(106, 8),
    Size = UDim2.fromOffset(43, 20),
})
addText(Header, "ANIME PIXEL LEGENDS", 8, Theme.Muted, Enum.Font.GothamMedium, {
    Position = UDim2.fromOffset(64, 30),
    Size = UDim2.fromOffset(190, 15),
    TextTransparency = 0.1,
})

local function addHeaderSparkle(symbol, x, y, color, duration, delayTime, size)
    local sparkle = create("TextLabel", Header, {
        Name = "HeaderSparkle",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(size, size),
        Text = symbol,
        TextColor3 = color,
        TextTransparency = 0.62,
        TextSize = size,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Rotation = -12,
        ZIndex = 3,
    })
    local shimmer = TweenService:Create(
        sparkle,
        TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, delayTime),
        {
            TextTransparency = 0.08,
            Rotation = 14,
            Position = UDim2.fromOffset(x, y - 4),
        }
    )
    shimmer:Play()
end

addHeaderSparkle("✦", 278, 13, Theme.Accent, 1.55, 0.05, 15)
addHeaderSparkle("♡", 319, 25, Theme.Pink, 1.85, 0.28, 16)
addHeaderSparkle("✧", 361, 12, Theme.AccentBright, 1.7, 0.52, 17)

local VersionPill = create("Frame", Header, {
    Name = "RunningVersion",
    BackgroundColor3 = Theme.SurfaceRaised,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(406, 14),
    Size = UDim2.fromOffset(144, 30),
    ZIndex = 4,
})
addCorner(VersionPill, 10)
addStroke(VersionPill, Theme.Border, 0.32)
local VersionDot = create("Frame", VersionPill, {
    BackgroundColor3 = Theme.Success,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(9, 12),
    Size = UDim2.fromOffset(6, 6),
    ZIndex = 5,
})
addCorner(VersionDot, 3)
addText(VersionPill, (State.Language == "th" and "กำลังทำงาน · v" or "RUNNING · v") .. SCRIPT_VERSION, 8, Theme.Text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(20, 0),
    Size = UDim2.new(1, -25, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Center,
    ZIndex = 5,
})

local LanguageButton = create("TextButton", Header, {
    Name = "LanguageSwitch",
    AutoButtonColor = false,
    BackgroundColor3 = Theme.SurfaceRaised,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(556, 14),
    Size = UDim2.fromOffset(82, 30),
    Text = State.Language == "th" and "✓ TH / EN" or "TH / ✓ EN",
    TextColor3 = Theme.Text,
    TextSize = 8,
    Font = Enum.Font.GothamBold,
    ZIndex = 4,
})
addCorner(LanguageButton, 10)
addStroke(LanguageButton, Theme.Border, 0.28)
local LanguageScale = create("UIScale", LanguageButton, { Scale = 1 })
LanguageButton.MouseEnter:Connect(function()
    tween(LanguageScale, 0.14, { Scale = 1.05 })
    tween(LanguageButton, 0.14, { BackgroundColor3 = Theme.SurfaceHover })
end)
LanguageButton.MouseLeave:Connect(function()
    tween(LanguageScale, 0.16, { Scale = 1 })
    tween(LanguageButton, 0.16, { BackgroundColor3 = Theme.SurfaceRaised })
end)

-- Compact Windows-style title-bar controls, centered as small rounded rectangles.
-- The X hides the window but never destroys the ScreenGui or its stored state.
local function makeTitleBarButton(name, symbol, rightOffset, isClose)
    local button = create("TextButton", Header, {
        Name = name,
        AutoButtonColor = false,
        BackgroundColor3 = isClose and Theme.Danger or Theme.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(1, rightOffset, 0, 15),
        Size = UDim2.fromOffset(32, 28),
        Text = symbol,
        TextColor3 = Theme.Muted,
        TextSize = isClose and 17 or 15,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
    })
    addCorner(button, 8)
    local controlScale = create("UIScale", button, { Scale = 1 })

    button.MouseEnter:Connect(function()
        tween(controlScale, 0.14, { Scale = 1.06 })
        tween(button, 0.12, {
            BackgroundTransparency = 0,
            TextColor3 = Theme.Text,
        })
    end)

    button.MouseLeave:Connect(function()
        tween(controlScale, 0.16, { Scale = 1 })
        tween(button, 0.16, {
            BackgroundTransparency = 1,
            TextColor3 = Theme.Muted,
        })
    end)

    return button
end

local MinimizeButton = makeTitleBarButton("MinimizeWindow", "—", -72, false)
local CloseButton = makeTitleBarButton("CloseWindow", "×", -36, true)

local Sidebar = create("Frame", Main, {
    Name = "Sidebar",
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, 58),
    Size = UDim2.new(0, 174, 1, -58),
})
local SidebarGradient = create("UIGradient", Sidebar, {
    Color = ColorSequence.new(
        Color3.fromRGB(10, 25, 47),
        Color3.fromRGB(7, 18, 35)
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
    Size = UDim2.new(1, -20, 0, 222),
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



local FloatingButton = create("ImageButton", ScreenGui, {
    Name = "OpenAoiHub",
    AnchorPoint = Vector2.new(0.5, 0.5),
    -- Default location: top-center, easy to spot without hugging either edge.
    Position = UDim2.new(0.5, 0, 0, 66),
    Size = UDim2.fromOffset(42, 42),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    Image = LOGO_IMAGE,
    ScaleType = Enum.ScaleType.Crop,
    ImageColor3 = Color3.new(1, 1, 1),
    Visible = false,
    AutoButtonColor = false,
})
addCorner(FloatingButton, 13)
local LauncherStroke = addStroke(FloatingButton, Theme.AccentSoft, 0.08)
local LauncherScale = create("UIScale", FloatingButton, { Scale = 1 })
local logoMoved = false
FloatingButton.MouseEnter:Connect(function()
    tween(LauncherScale, 0.16, { Scale = 1.06 })
    tween(LauncherStroke, 0.16, { Transparency = 0, Color = Theme.Pink })
end)
FloatingButton.MouseLeave:Connect(function()
    if not logoMoved then
        tween(LauncherScale, 0.16, { Scale = 1 })
    end
    tween(LauncherStroke, 0.16, { Transparency = 0.08, Color = Theme.AccentSoft })
end)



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
makeNavButton("Smart Guide", 2)
makeNavButton("My Toolkit", 3)
makeNavButton("Map Guide", 4)
makeNavButton("Safe Haven", 5)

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
    addCorner(card, 16)
    addStroke(card, Theme.Border, 0.36)
    create("UIGradient", card, {
        Color = ColorSequence.new(Theme.Surface, Theme.SurfaceRaised),
        Rotation = 90,
    })
    return card
end

local function makeActionButton(parent, title, callback, width)
    local button = create("TextButton", parent, {
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(width or 130, 34),
        Text = localizeText(title),
        TextColor3 = Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
    })
    addCorner(button, 11)
    local buttonScale = create("UIScale", button, { Scale = 1 })
    button.MouseEnter:Connect(function()
        tween(button, 0.14, { BackgroundColor3 = Theme.AccentSoft })
        tween(buttonScale, 0.14, { Scale = 1.035 })
    end)
    button.MouseLeave:Connect(function()
        tween(button, 0.16, { BackgroundColor3 = Theme.Accent })
        tween(buttonScale, 0.16, { Scale = 1 })
    end)
    button.Activated:Connect(callback)
    return button
end


-- Safe Haven client helpers. All server-side actions require the server whitelist.
local AdminRemote = nil

local function sendAdminAction(actionName, ...)
    if not State.Admin.Access then
        State.Admin.Notice = State.Language == "th"
            and "บัญชีนี้ไม่มีสิทธิ์ Admin ในเกมนี้"
            or "This account is not authorized for this experience."
        return false
    end
    if not AdminRemote then
        State.Admin.Notice = State.Language == "th"
            and "ไม่พบ AoiHubAdminEvent — ติดตั้ง ServerScript ก่อน"
            or "AoiHubAdminEvent not found — install the server script first."
        return false
    end
    AdminRemote:FireServer(actionName, ...)
    return true
end

local AdminESP = {}

local function removeAdminESP(target)
    local visual = AdminESP[target]
    if visual then
        if visual.Highlight then visual.Highlight:Destroy() end
        if visual.Billboard then visual.Billboard:Destroy() end
        AdminESP[target] = nil
    end
end

local function clearAdminESP()
    for target in pairs(AdminESP) do
        removeAdminESP(target)
    end
end

local function ensureAdminESP(target)
    if target == player then return end
    local character = target.Character
    if not character then
        removeAdminESP(target)
        return
    end

    local existing = AdminESP[target]
    if existing and existing.Character == character then
        return
    end
    removeAdminESP(target)

    local highlight = Instance.new("Highlight")
    highlight.Name = "AoiAdminESP"
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = Theme.AccentBright
    highlight.OutlineColor = Theme.Pink
    highlight.FillTransparency = 0.78
    highlight.OutlineTransparency = 0.08
    highlight.Parent = workspace

    local head = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "AoiAdminPlayerTag"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(190, 34)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 1500
    billboard.Parent = playerGui

    local label = Instance.new("TextLabel")
    label.Name = "PlayerInfo"
    label.BackgroundColor3 = Theme.Background
    label.BackgroundTransparency = 0.12
    label.BorderSizePixel = 0
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextColor3 = Theme.Text
    label.TextStrokeTransparency = 0.7
    label.TextSize = 11
    label.Text = target.DisplayName .. "  @" .. target.Name
    label.Parent = billboard

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label
    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.AccentBright
    stroke.Transparency = 0.25
    stroke.Thickness = 1
    stroke.Parent = label

    AdminESP[target] = {
        Character = character,
        Highlight = highlight,
        Billboard = billboard,
        Label = label,
    }
end

local function updateAdminESP()
    if not State.Admin.Access or not State.Admin.ESPEnabled then
        clearAdminESP()
        return
    end

    local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            ensureAdminESP(target)
            local visual = AdminESP[target]
            local targetRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
            if visual and targetRoot and myRoot then
                local distance = math.floor((targetRoot.Position - myRoot.Position).Magnitude + 0.5)
                visual.Label.Text = target.DisplayName .. "  @" .. target.Name .. "  ·  " .. tostring(distance) .. " studs"
                local head = target.Character:FindFirstChild("Head") or targetRoot
                visual.Billboard.Adornee = head
            end
        end
    end
end

local flyUpdateClock = 0
local espUpdateClock = 0
RunService.Heartbeat:Connect(function(deltaTime)
    if State.Admin.Access and State.Admin.FlyEnabled and AdminRemote then
        flyUpdateClock += deltaTime
        if flyUpdateClock >= 0.075 then
            flyUpdateClock = 0
            local camera = workspace.CurrentCamera
            if camera then
                local look = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
                local right = Vector3.new(camera.CFrame.RightVector.X, 0, camera.CFrame.RightVector.Z)
                if look.Magnitude > 0.001 then look = look.Unit end
                if right.Magnitude > 0.001 then right = right.Unit end

                local direction = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += look end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= look end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += right end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction -= right end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                    or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
                    direction -= Vector3.yAxis
                end
                if direction.Magnitude > 1 then direction = direction.Unit end
                AdminRemote:FireServer("FlyMove", direction)
            end
        end
    end

    espUpdateClock += deltaTime
    if espUpdateClock >= 0.5 then
        espUpdateClock = 0
        updateAdminESP()
    end
end)

Players.PlayerRemoving:Connect(function(target)
    removeAdminESP(target)
    if State.ActiveTab == "Safe Haven" then
        task.delay(0.15, function()
            if State.ActiveTab == "Safe Haven" then renderTab("Safe Haven") end
        end)
    end
end)


local function renderDashboard()
    local page = makePage("Dashboard", "A little helper for your Anime Pixel Legends journey.")

    local hero = makeCard(page, 150, 2)
    hero.BackgroundColor3 = Theme.SurfaceRaised
    local heroGradient = hero:FindFirstChildOfClass("UIGradient")
    if heroGradient then
        heroGradient.Color = ColorSequence.new(
            Color3.fromRGB(18, 46, 84),
            Color3.fromRGB(20, 58, 101)
        )
    end

    addText(hero, "AOI'S LITTLE ASSISTANT  ♡", 9, Theme.AccentBright, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(18, 17),
        Size = UDim2.new(1, -36, 0, 17),
    })
    addText(hero, "Let's make your next step easy!", 19, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(18, 43),
        Size = UDim2.new(1, -36, 0, 29),
    })
    addText(hero, "Story, Gear and Skill Tree suggestions — updated while you type.", 10, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(19, 81),
        Size = UDim2.new(1, -38, 0, 32),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })

    local tinyStar = addText(hero, "✦", 27, Theme.Pink, Enum.Font.GothamBold, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 12),
        Size = UDim2.fromOffset(34, 34),
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    local starPulse = TweenService:Create(
        tinyStar,
        TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { TextTransparency = 0.12, Rotation = 18 }
    )
    starPulse:Play()

    local guideCard = makeCard(page, 104, 3)
    addText(guideCard, "YOUR SMART GUIDE", 10, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(17, 16),
        Size = UDim2.new(1, -180, 0, 18),
    })
    addText(guideCard, "One place for live level, gear and XP estimates.", 10, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(17, 42),
        Size = UDim2.new(1, -185, 0, 32),
        TextWrapped = true,
    })
    local openGuide = makeActionButton(guideCard, "Open Guide  ✧", function()
        renderTab("Smart Guide")
    end, 142)
    openGuide.AnchorPoint = Vector2.new(1, 0.5)
    openGuide.Position = UDim2.new(1, -16, 0.5, 0)

    addText(page, "♡  Calculations are local estimates based on the checked-in game dump.", 9, Theme.Muted, Enum.Font.Gotham, {
        Size = UDim2.new(1, 0, 0, 22),
        LayoutOrder = 4,
        TextWrapped = true,
    })
end

local function renderSmartGuide()
    local page = makePage("Smart Guide", "Edit a value and Aoi updates the estimates automatically.")

    local function makeInput(parent, labelText, defaultText, x, width, stateKey)
        addText(parent, labelText, 9, Theme.Muted, Enum.Font.GothamMedium, {
            Position = UDim2.fromOffset(x, 39),
            Size = UDim2.fromOffset(width, 16),
        })
        local box = create("TextBox", parent, {
            BackgroundColor3 = Theme.SurfaceRaised,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(x, 58),
            Size = UDim2.fromOffset(width, 32),
            ClearTextOnFocus = false,
            Text = tostring((stateKey and State.GuideInputs[stateKey]) or defaultText),
            PlaceholderText = localizeText(labelText),
            TextColor3 = Theme.Text,
            PlaceholderColor3 = Theme.Muted,
            TextSize = 12,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
        })
        addCorner(box, 10)
        addStroke(box, Theme.Border, 0.28)
        return box
    end

    local function readWholeNumber(box)
        local value = tonumber(box.Text)
        if not value or value ~= value or value == math.huge or value == -math.huge then
            return nil
        end
        return math.floor(value)
    end

    local function bindLive(box, callback, stateKey)
        box:GetPropertyChangedSignal("Text"):Connect(function()
            if stateKey then
                State.GuideInputs[stateKey] = box.Text
            end
            callback()
        end)
        box.FocusLost:Connect(callback)
    end

    local summaryCard = makeCard(page, 112, 2)
    summaryCard.BackgroundColor3 = Theme.SurfaceRaised
    addText(summaryCard, "SMART SUGGESTIONS", 10, Theme.AccentBright, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 18),
    })
    local storyAdvice = addText(summaryCard, "Story: checking map reference…", 10, Theme.Text, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(16, 34),
        Size = UDim2.new(1, -32, 0, 18),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local gearAdvice = addText(summaryCard, "Gear: checking upgrade estimate…", 10, Theme.Text, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(16, 57),
        Size = UDim2.new(1, -32, 0, 18),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local skillAdvice = addText(summaryCard, "Skill Tree: checking XP progress…", 10, Theme.Text, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(16, 80),
        Size = UDim2.new(1, -32, 0, 18),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local storyCard = makeCard(page, 166, 3)
    addText(storyCard, "STORY PROGRESS", 11, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 20),
    })
    local chapterInput = makeInput(storyCard, "CHAPTER 1–13", "1", 16, 100, "Chapter")
    local difficultyInput = makeInput(storyCard, "DIFFICULTY 1–4", "1", 128, 100, "Difficulty")
    local playerLevelInput = makeInput(storyCard, "PLAYER LEVEL", "100", 240, 112, "PlayerLevel")
    local storyResult = addText(storyCard, "Calculating map reference…", 10, Theme.Success, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 101),
        Size = UDim2.new(1, -32, 0, 24),
        TextWrapped = true,
    })
    addText(storyCard, "Level comparison is informational, not a combat-power guarantee.", 9, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 137),
        Size = UDim2.new(1, -32, 0, 18),
        TextWrapped = true,
    })

    local chapterNames = State.Language == "th" and {
        "ศาลเจ้าวิสทีเรีย", "ประตูดันเจี้ยน", "หมู่บ้านนินจา", "เมืองปีศาจ",
        "มหาวิหารสุริยัน", "ป้อมปราการนาวิกโยธิน", "ทะเลทรายหน้ากาก", "นครกะโหลก",
        "ดาวเคราะห์สีเขียว", "ดันเจี้ยนท้องฟ้า", "สถานีต้องสาป", "หมู่บ้านมอนสเตอร์", "รังมด",
    } or {
        "Wisteria Shrine", "Dungeon Gate", "Ninja Village", "Devil City",
        "Sun Cathedral", "Marine Fortress", "Masked Desert", "Skull City",
        "Green Planet", "Sky Dungeon", "Cursed Station", "Monster Village", "Ant Nest",
    }
    local diffNames = State.Language == "th"
        and {"ปกติ", "ยาก", "ฝันร้าย", "Abyss"}
        or {"Normal", "Hard", "Nightmare", "Abyss"}

    local function updateStory()
        local chapter = readWholeNumber(chapterInput)
        local difficulty = readWholeNumber(difficultyInput)
        local playerLevel = readWholeNumber(playerLevelInput)

        if not chapter or chapter < 1 or chapter > 13
            or not difficulty or difficulty < 1 or difficulty > 4
            or not playerLevel or playerLevel < 0 then
            storyResult.Text = State.Language == "th" and "กรุณากรอกบทที่ 1–13 ระดับความยาก 1–4 และเลเวลผู้เล่นให้ถูกต้อง" or "Enter chapter 1–13, difficulty 1–4 and a valid player level."
            storyResult.TextColor3 = Theme.Warning
            storyAdvice.Text = State.Language == "th" and "Story: กรุณาตรวจสอบบท ระดับความยาก และเลเวลผู้เล่น" or "Story: enter valid chapter, difficulty and level values."
            storyAdvice.TextColor3 = Theme.Warning
            return
        end

        local referenceLevel
        if chapter <= 9 then
            if difficulty == 1 then
                referenceLevel = chapter * 10
            elseif difficulty == 2 then
                referenceLevel = math.floor(85 + (105 - 85) * (chapter - 1) / 8 + 0.5)
            elseif difficulty == 3 then
                referenceLevel = math.floor(100 + (114 - 100) * (chapter - 1) / 8 + 0.5)
            else
                storyResult.Text = State.Language == "th" and "ตามข้อมูลดัมป์ ระดับ Abyss ใช้ได้เฉพาะ World 2" or "Abyss is listed as World 2 only in this dump."
                storyResult.TextColor3 = Theme.Warning
                storyAdvice.Text = State.Language == "th" and "Story: ระดับ Abyss มีเฉพาะ Chapter ของ World 2" or "Story: Abyss is listed for World 2 chapters only."
                storyAdvice.TextColor3 = Theme.Warning
                return
            end
        else
            local worldTwoIndex = chapter - 10
            local bases = {129, 135, 139, 143}
            referenceLevel = bases[difficulty] + 3 * worldTwoIndex
        end

        local levelCheck
        if playerLevel < referenceLevel then
            levelCheck = State.Language == "th" and ("เลเวลของคุณต่ำกว่า " .. tostring(referenceLevel - playerLevel) .. " ระดับ") or ("input level is " .. tostring(referenceLevel - playerLevel) .. " below")
        else
            levelCheck = State.Language == "th" and "เลเวลถึงเกณฑ์อ้างอิงแล้ว" or "input level meets / exceeds"
        end
        local mapLevelLabel = State.Language == "th" and "เลเวลแผนที่ " or "Map Lv."
        storyResult.Text = chapterNames[chapter] .. " · " .. diffNames[difficulty]
            .. " · " .. mapLevelLabel .. tostring(referenceLevel)
            .. " · " .. levelCheck
        storyResult.TextColor3 = Theme.Success

        if playerLevel < referenceLevel then
            storyAdvice.Text = State.Language == "th" and ("Story: เลเวลยังขาดอีก " .. tostring(referenceLevel - playerLevel) .. " ระดับจากค่าอ้างอิงของแผนที่") or ("Story: " .. tostring(referenceLevel - playerLevel) .. " levels below the map reference.")
            storyAdvice.TextColor3 = Theme.Warning
        else
            storyAdvice.Text = State.Language == "th" and "Story: เลเวลของคุณถึงหรือสูงกว่าค่าอ้างอิงของแผนที่แล้ว" or "Story: at / above the map's level reference."
            storyAdvice.TextColor3 = Theme.Success
        end
    end

    local gearCard = makeCard(page, 166, 4)
    addText(gearCard, "GEAR PLANNER", 11, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 20),
    })
    local gearRarityInput = makeInput(gearCard, "RARITY 1–8", "5", 16, 112, "GearRarity")
    local gearLevelInput = makeInput(gearCard, "GEAR LEVEL 0–10", "0", 144, 140, "GearLevel")
    local gearResult = addText(gearCard, "Calculating upgrade and salvage estimate…", 10, Theme.Success, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 101),
        Size = UDim2.new(1, -32, 0, 24),
        TextWrapped = true,
    })
    addText(gearCard, "Limited / Secret, crafted items, gifts and perfect X-grade gear are marked protected by the game's own warning.", 9, Theme.Warning, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 132),
        Size = UDim2.new(1, -32, 0, 27),
        TextWrapped = true,
    })

    local rarityNames = State.Language == "th" and {"ทั่วไป", "หายาก", "เอพิก", "ตำนาน", "มายทิก", "ลิมิเต็ด", "ลับ", "ศักดิ์สิทธิ์"} or {"Common", "Rare", "Epic", "Legendary", "Mythic", "Limited", "Secret", "Divine"}
    local upgradeFactors = {1, 1.6, 2.5, 4, 6, 6, 8, 12}
    local salvageValues = {10, 25, 60, 150, 500, 500, 1500, 5000}
    local oreValues = {1, 3, 8, 25, 100, 100}

    local function updateGear()
        local rarity = readWholeNumber(gearRarityInput)
        local level = readWholeNumber(gearLevelInput)
        if not rarity or rarity < 1 or rarity > 8 or not level or level < 0 or level > 10 then
            gearResult.Text = State.Language == "th" and "กรุณากรอกระดับความหายาก 1–8 และเลเวลอุปกรณ์ 0–10" or "Enter a rarity from 1–8 and gear level from 0–10."
            gearResult.TextColor3 = Theme.Warning
            gearAdvice.Text = State.Language == "th" and "Gear: กรุณากรอกระดับความหายากและเลเวลอุปกรณ์ให้ถูกต้อง" or "Gear: enter a valid rarity and gear level."
            gearAdvice.TextColor3 = Theme.Warning
            return
        end

        local upgradeCost
        if level < 10 then
            local highRarityMultiplier = rarity >= 5 and 10 or 1
            upgradeCost = math.floor(40 * (level + 1) * upgradeFactors[rarity] * highRarityMultiplier)
        end
        local gems = math.floor(salvageValues[rarity] * (1 + 0.5 * level))
        local ore = math.floor((oreValues[rarity] or 1) * (1 + 0.5 * level))
        if State.Language == "th" then
            local upgradeText = upgradeCost and ("ใช้อีก " .. tostring(upgradeCost) .. " Gems เพื่ออัปเกรด") or "ถึงเลเวลสูงสุดแล้ว"
            gearResult.Text = rarityNames[rarity] .. " · " .. upgradeText
                .. " · แลกคืนได้ประมาณ " .. tostring(gems) .. " Gems / " .. tostring(ore) .. " Ore"
        else
            local upgradeText = upgradeCost and (tostring(upgradeCost) .. " gems to next level") or "max level"
            gearResult.Text = rarityNames[rarity] .. " · " .. upgradeText
                .. " · Salvage estimate " .. tostring(gems) .. " gems / " .. tostring(ore) .. " ore"
        end
        gearResult.TextColor3 = Theme.Success
        gearAdvice.Text = State.Language == "th" and ("Gear: " .. (upgradeCost and ("เตรียมประมาณ " .. tostring(upgradeCost) .. " Gems สำหรับอัปเกรดครั้งถัดไป") or "อุปกรณ์ถึงเลเวลสูงสุดแล้ว")) or ("Gear: " .. (upgradeCost and (tostring(upgradeCost) .. " gems estimated for next upgrade.") or "maximum gear level reached."))
        gearAdvice.TextColor3 = Theme.Success
    end

    local skillCard = makeCard(page, 142, 5)
    addText(skillCard, "SKILL TREE PLANNER", 11, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 20),
    })
    local skillXpInput = makeInput(skillCard, "TOTAL SKILL XP", "0", 16, 160, "SkillXP")
    local skillResult = addText(skillCard, "Calculating Skill Tree progress…", 10, Theme.Success, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 101),
        Size = UDim2.new(1, -32, 0, 23),
        TextWrapped = true,
    })
    addText(skillCard, "Unlock level 80 · Maximum 12 points · Reset cost 25,000 gems (dump reference).", 9, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 126),
        Size = UDim2.new(1, -32, 0, 15),
        TextWrapped = true,
    })

    local function skillNeed(points)
        return 150000 * points * (points + 1) / 2
    end

    local function updateSkill()
        local xp = readWholeNumber(skillXpInput)
        local level = readWholeNumber(playerLevelInput)
        if not xp or xp < 0 or not level or level < 0 then
            skillResult.Text = State.Language == "th" and "กรุณากรอกค่า Skill XP และเลเวลผู้เล่นเป็นเลขศูนย์ขึ้นไป" or "Enter non-negative Skill XP and player level values."
            skillResult.TextColor3 = Theme.Warning
            skillAdvice.Text = State.Language == "th" and "Skill Tree: กรุณาตรวจสอบค่า XP และเลเวลผู้เล่น" or "Skill Tree: enter valid XP and player-level values."
            skillAdvice.TextColor3 = Theme.Warning
            return
        end

        local points = 0
        for pointIndex = 1, 12 do
            if xp >= skillNeed(pointIndex) then
                points = pointIndex
            else
                break
            end
        end
        local progressText
        if points >= 12 then
            progressText = State.Language == "th" and "12 / 12 แต้ม · ได้ครบสูงสุดแล้ว" or "12 / 12 points · maximum reached"
        else
            progressText = State.Language == "th"
                and (tostring(points) .. " / 12 แต้ม · อีก " .. tostring(skillNeed(points + 1) - xp) .. " XP เพื่อรับแต้มถัดไป")
                or (tostring(points) .. " / 12 points · " .. tostring(skillNeed(points + 1) - xp) .. " XP to next point")
        end

        if level < 80 then
            skillResult.Text = State.Language == "th" and ("ล็อกอยู่ · ปลดล็อกที่เลเวล 80 · ความคืบหน้า XP: " .. progressText) or ("Locked until Lv.80 · XP progress: " .. progressText)
            skillResult.TextColor3 = Theme.Warning
            skillAdvice.Text = State.Language == "th" and ("Skill Tree: ปลดล็อกเมื่อเลเวล 80 · ตอนนี้คำนวณได้ " .. tostring(points) .. " แต้ม") or ("Skill Tree: unlock at Lv.80; " .. tostring(points) .. " XP points currently earned.")
            skillAdvice.TextColor3 = Theme.Warning
        else
            skillResult.Text = State.Language == "th" and ("ปลดล็อกแล้ว · " .. progressText) or ("Unlocked · " .. progressText)
            skillResult.TextColor3 = Theme.Success
            skillAdvice.Text = points >= 12
                and (State.Language == "th" and "Skill Tree: คุณได้รับครบทั้ง 12 แต้มแล้ว" or "Skill Tree: all 12 XP-based points reached.")
                or (State.Language == "th"
                    and ("Skill Tree: อีก " .. tostring(skillNeed(points + 1) - xp) .. " XP เพื่อรับแต้มถัดไป")
                    or ("Skill Tree: " .. tostring(skillNeed(points + 1) - xp) .. " XP to the next point."))
            skillAdvice.TextColor3 = Theme.Success
        end
    end

    bindLive(chapterInput, updateStory, "Chapter")
    bindLive(difficultyInput, updateStory, "Difficulty")
    bindLive(playerLevelInput, updateStory, "PlayerLevel")
    bindLive(playerLevelInput, updateSkill)
    bindLive(gearRarityInput, updateGear, "GearRarity")
    bindLive(gearLevelInput, updateGear, "GearLevel")
    bindLive(skillXpInput, updateSkill, "SkillXP")

    updateStory()
    updateGear()
    updateSkill()

    addText(page, "Auto-update is local only. Aoi Hub does not read inventory, change game settings, invoke remotes or automate combat / farming / quests.", 9, Theme.Muted, Enum.Font.Gotham, {
        Size = UDim2.new(1, 0, 0, 32),
        LayoutOrder = 6,
        TextWrapped = true,
    })
end




local function renderMyToolkit()
    local page = makePage("My Toolkit", "Team Builder and Code Tracker · manual tools")
    
    local teamCard = makeCard(page, 210, 2)
    addText(teamCard, "TEAM BUILDER", 11, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 20),
    })
    addText(teamCard, "Enter up to six fighter names manually.", 9, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 29),
        Size = UDim2.new(1, -32, 0, 16),
    })

    local teamCount = addText(teamCard, "Filled slots: 0 / 6", 9, Theme.Success, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 178),
        Size = UDim2.new(1, -170, 0, 20),
    })

    local teamInputs = {}
    local teamPlaceholder = State.Language == "th" and "นักสู้" or "Fighter"

    local function updateTeamCount()
        local filled = 0
        for _, value in ipairs(State.TeamSlots) do
            if string.match(value, "%S") then
                filled += 1
            end
        end
        teamCount.Text = State.Language == "th"
            and ("กรอกแล้ว: " .. tostring(filled) .. " / 6 ช่อง")
            or ("Filled slots: " .. tostring(filled) .. " / 6")
    end

    for index = 1, 6 do
        local column = (index - 1) % 2
        local row = math.floor((index - 1) / 2)
        local x = 16 + column * 260
        local y = 51 + row * 40

        local box = create("TextBox", teamCard, {
            Name = "TeamSlot" .. tostring(index),
            BackgroundColor3 = Theme.SurfaceRaised,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(244, 32),
            ClearTextOnFocus = false,
            Text = State.TeamSlots[index] or "",
            PlaceholderText = teamPlaceholder .. " " .. tostring(index),
            TextColor3 = Theme.Text,
            PlaceholderColor3 = Theme.Muted,
            TextSize = 11,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
        })
        addCorner(box, 9)
        addStroke(box, Theme.Border, 0.28)
        addPadding(box, 10, 8, 0, 0)
        teamInputs[index] = box

        box:GetPropertyChangedSignal("Text"):Connect(function()
            State.TeamSlots[index] = box.Text
            updateTeamCount()
        end)
    end

    local clearTeam = makeActionButton(teamCard, "Clear Team", function()
        for index, box in ipairs(teamInputs) do
            box.Text = ""
            State.TeamSlots[index] = ""
        end
        updateTeamCount()
    end, 132)
    clearTeam.AnchorPoint = Vector2.new(1, 0)
    clearTeam.Position = UDim2.new(1, -16, 0, 172)
    updateTeamCount()

    local codeCard = makeCard(page, 286, 3)
    addText(codeCard, "CODE TRACKER", 11, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 20),
    })
    addText(codeCard, "Enter codes you want to keep track of.", 9, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 29),
        Size = UDim2.new(1, -32, 0, 16),
    })

    local codeSummary = addText(codeCard, "Codes saved: 0 / 6 · Redeemed: 0", 9, Theme.Success, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 258),
        Size = UDim2.new(1, -170, 0, 18),
    })

    local function updateCodeSummary()
        local saved = 0
        local redeemed = 0
        for _, entry in ipairs(State.CodeEntries) do
            if string.match(entry.Code or "", "%S") then
                saved += 1
            end
            if entry.Redeemed then
                redeemed += 1
            end
        end
        codeSummary.Text = State.Language == "th"
            and ("บันทึกแล้ว: " .. tostring(saved) .. " / 6 · ใช้แล้ว: " .. tostring(redeemed))
            or ("Codes saved: " .. tostring(saved) .. " / 6 · Redeemed: " .. tostring(redeemed))
    end

    for index = 1, 6 do
        local entry = State.CodeEntries[index]
        local y = 51 + (index - 1) * 34

        local codeInput = create("TextBox", codeCard, {
            Name = "CodeEntry" .. tostring(index),
            BackgroundColor3 = Theme.SurfaceRaised,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(16, y),
            Size = UDim2.fromOffset(320, 29),
            ClearTextOnFocus = false,
            Text = entry.Code or "",
            PlaceholderText = (State.Language == "th" and "โค้ด " or "Code ") .. tostring(index),
            TextColor3 = Theme.Text,
            PlaceholderColor3 = Theme.Muted,
            TextSize = 11,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
        })
        addCorner(codeInput, 8)
        addStroke(codeInput, Theme.Border, 0.28)
        addPadding(codeInput, 9, 8, 0, 0)
        codeInput:GetPropertyChangedSignal("Text"):Connect(function()
            entry.Code = codeInput.Text
            updateCodeSummary()
        end)

        local statusButton = create("TextButton", codeCard, {
            Name = "CodeStatus" .. tostring(index),
            AutoButtonColor = false,
            BackgroundColor3 = entry.Redeemed and Theme.SuccessSurface or Theme.SurfaceHover,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(346, y),
            Size = UDim2.fromOffset(176, 29),
            Text = entry.Redeemed
                and (State.Language == "th" and "✓ ใช้แล้ว" or "✓ Redeemed")
                or (State.Language == "th" and "ยังไม่ได้ใช้" or "Not Redeemed"),
            TextColor3 = Theme.Text,
            TextSize = 10,
            Font = Enum.Font.GothamSemibold,
        })
        addCorner(statusButton, 8)
        addStroke(statusButton, Theme.Border, 0.28)
        statusButton.Activated:Connect(function()
            entry.Redeemed = not entry.Redeemed
            statusButton.Text = entry.Redeemed
                and (State.Language == "th" and "✓ ใช้แล้ว" or "✓ Redeemed")
                or (State.Language == "th" and "ยังไม่ได้ใช้" or "Not Redeemed")
            statusButton.BackgroundColor3 = entry.Redeemed and Theme.SuccessSurface or Theme.SurfaceHover
            updateCodeSummary()
        end)
    end

    local clearCodes = makeActionButton(codeCard, "Clear Codes", function()
        for _, entry in ipairs(State.CodeEntries) do
            entry.Code = ""
            entry.Redeemed = false
        end
        renderTab("My Toolkit")
    end, 132)
    clearCodes.AnchorPoint = Vector2.new(1, 0)
    clearCodes.Position = UDim2.new(1, -16, 0, 252)
    updateCodeSummary()

    addText(page, "Manual tools only. Aoi does not read live inventory, claim rewards, or activate game remotes.", 9, Theme.Muted, Enum.Font.Gotham, {
        Size = UDim2.new(1, 0, 0, 30),
        LayoutOrder = 4,
        TextWrapped = true,
    })
end


-- Map reference data extracted from the checked-in game dump:
-- Shared.World (W=1672, H=941), Shared.WorldGrid (G=16, 104x58),
-- Shared.Equip.Maps and Shared.Story.Chapters.
-- World grids below are 52x29 exact 2x2 occupancy aggregates of the source 104x58 masks.
local MAP_DATA = {
    {
        Key = "hub", Name = "VILLAGE", Spawn = {836, 760},
        Grid = {
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            ".........................###........................",
            "........................####........................",
            ".....##.##.###.......#.######..#.....####...........",
            "......#################################.............",
            ".........#################.###########..............",
            "..........###############..##.########..............",
            ".......###.....#######..#.....#######...............",
            ".......#######.#######.........######.#.............",
            ".......##############..........########.............",
            ".........##############......#.############...#####.",
            "........################.....####################...",
            "........###############......###################....",
            "..........#############......########....###........",
            "............#########################...............",
            "..............###########################...........",
            "..............###################...######..........",
            "................####.#########..#...####............",
            ".................##...########.......###............",
            ".....................##########........###..........",
            ".....................##########........########.....",
        },
        Zones = {
            {Id="play", Label="BATTLE GATES", X=836, Y=335, Action="go", Target="play", Radius=55},
            {Id="summon", Label="SUMMON", X=836, Y=700, Action="open", What="summon", Radius=95},
            {Id="heroes", Label="HEROES", X=400, Y=545, Action="open", What="heroes", Radius=80},
            {Id="pets", Label="PET GARDEN", X=1255, Y=760, Action="go", Target="pets", Radius=80},
            {Id="guild", Label="GUILD HALL", X=1420, Y=600, Action="go", Target="guild", Radius=75},
            {Id="ramen", Label="RAMEN SHOP", X=290, Y=390, Action="soon", Radius=75},
            {Id="tavern", Label="TAVERN", X=1240, Y=385, Action="soon", Radius=70},
            {Id="market", Label="MARKET", X=836, Y=895, Action="go", Target="market", Radius=45},
            {Id="rewards", Label="REWARDS PLAZA", X=540, Y=800, Action="go", Target="rewards", Radius=60},
            {Id="bag", Label="INVENTORY", X=1105, Y=760, Action="open", What="inventory", Radius=60},
            {Id="smith", Label="BLACKSMITH", X=250, Y=540, Action="open", What="smith", Radius=60},
        },
    },
    {
        Key = "play", Name = "BATTLE GATES", Spawn = {822, 800},
        Grid = {
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "...................................##############...",
            "..................................######.....#####..",
            "....................#.........#..###............##..",
            "....................############.##.............##..",
            ".....................########....##..............##.",
            ".....................#########..###..............##.",
            ".........#####...#################...............##.",
            ".........#####...#################..................",
            ".........#####.#######.######.#####.############....",
            ".....#################.......#####################..",
            "....#####.############.......#####################..",
            "...#####...#.#########.......##########........####.",
            "...##.........#########......##########.......#####.",
            "...............#######........######................",
            "...............#######.######.#####.................",
            ".................##################.................",
            ".................#################..................",
            "..................###############...................",
            "..................##.############...................",
            ".....................#########......................",
            ".......................######.......................",
            "........................####........................",
            "........................####........................",
            "........................####........................",
            "........................####........................",
        },
        Zones = {
            {Id="story", Label="STORY", X=350, Y=375, Action="open", What="story", Radius=70},
            {Id="infinite", Label="INFINITE", X=1330, Y=445, Action="open", What="infinite", Radius=85},
            {Id="raids", Label="RAID HALL", X=590, Y=650, Action="go", Target="raid", Radius=80},
            {Id="rush", Label="BOSS RUSH", X=1070, Y=650, Action="open", What="rush", Radius=80},
            {Id="modes", Label="NEW MODES", X=805, Y=235, Action="soon", Note="More game modes are on the way.", Radius=55},
            {Id="hub", Label="VILLAGE EXIT", X=822, Y=885, Action="go", Target="hub", Radius=45},
        },
    },
    {
        Key = "pets", Name = "PET GARDEN", Spawn = {820, 760},
        Grid = {
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            ".........................................##.........",
            "...........................#.........######.........",
            ".............##......#########.......####...........",
            "............####...##############..#####............",
            ".............###########################............",
            ".............##########################.............",
            "...............#######.#....##.#######..............",
            "................#####...........######..............",
            "................####.............#####..##..##.##...",
            "...............#####.............##################.",
            "...............#####........##...########......###..",
            "................########....####.#######........#...",
            "................########...############.............",
            "...........############################.............",
            "...####################################.............",
            "...##########.#######################...............",
            "......######...###..###########..###................",
            "......................########.....#................",
            "......................########......................",
            "......................#######.......................",
            "......................#######.......................",
        },
        Zones = {
            {Id="eggs", Label="EGGS", X=840, Y=355, Action="open", What="eggs", Radius=70},
            {Id="petbag", Label="PETS", X=340, Y=735, Action="open", What="pets", Radius=80},
            {Id="fusion", Label="FUSION", X=1480, Y=605, Action="open", What="pets", Radius=70},
            {Id="index", Label="PET INDEX", X=1245, Y=725, Action="open", What="petindex", Radius=75},
            {Id="fox", Label="BEAST SHRINE", X=1290, Y=300, Action="open", What="beast", Radius=70},
            {Id="toad", Label="THE GREAT TOAD", X=470, Y=350, Action="soon", Note="The Great Toad is asleep. Come back later.", Radius=70},
            {Id="hub", Label="VILLAGE EXIT", X=820, Y=850, Action="go", Target="hub", Radius=45},
        },
    },
    {
        Key = "market", Name = "MARKET", Spawn = {840, 780},
        Grid = {
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            ".................##..#.........#..#..###............",
            "..............##.######.......#########.............",
            "..............#########################.............",
            "..............#########################.............",
            "..............#########################.............",
            "..............#########################.............",
            "..............###########..##.#########.............",
            "..####################.........##################...",
            "..###################..........##################...",
            "...####......##########.......###################...",
            "...##.........################################......",
            "..###..........############################.##......",
            "....#.........############################...#......",
            "...............##########################....#......",
            "................#########################...........",
            "................####.##########..#######............",
            "................##....########....#######...........",
            ".........................##.........................",
        },
        Zones = {
            {Id="auction", Label="EXCHANGE", X=840, Y=425, Action="soon", Radius=70},
            {Id="showcase", Label="SHOWCASE", X=1215, Y=425, Action="soon", Radius=70},
            {Id="trade1", Label="TRADE · WEST", X=300, Y=605, Action="open", What="trade", Radius=80},
            {Id="trade2", Label="TRADE · EAST", X=1400, Y=605, Action="open", What="trade", Radius=80},
            {Id="shop", Label="SHOP", X=505, Y=770, Action="open", What="shop", Radius=75},
            {Id="gems", Label="GEM SHOP", X=1290, Y=745, Action="open", What="gems", Radius=70},
            {Id="orb", Label="SUMMON", X=110, Y=660, Action="open", What="summon", Radius=60},
            {Id="bounty", Label="BOUNTY BOARD", X=490, Y=425, Action="soon", Radius=60},
            {Id="hub", Label="VILLAGE EXIT", X=840, Y=875, Action="go", Target="hub", Radius=45},
        },
    },
    {
        Key = "rewards", Name = "REWARDS PLAZA", Spawn = {820, 760},
        Grid = {
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            ".................###...........###..................",
            "..................###.##....#..###..................",
            "...............#####################...##........###",
            "#########......#####################..####.....####.",
            "##################################################..",
            ".######.#.########################################..",
            ".###.......###############################.....###..",
            "..#.........###########################.............",
            "..............########################..............",
            "..............#######################...............",
            ".............#########################..............",
            "..............#######################...............",
            "................#.###############..#................",
            "...................##.########.#....................",
            "......................########......................",
            "......................########......................",
            "......................########......................",
            "......................########......................",
            "......................########......................",
        },
        Zones = {
            {Id="daily", Label="DAILY REWARD", X=250, Y=435, Action="open", What="daily", Radius=75},
            {Id="quests", Label="QUESTS", X=820, Y=415, Action="open", What="quests", Radius=70},
            {Id="achievements", Label="ACHIEVEMENTS", X=1440, Y=455, Action="open", What="achievements", Radius=70},
            {Id="codes", Label="CODES", X=475, Y=640, Action="open", What="codes", Radius=75},
            {Id="rankings", Label="RANKINGS", X=1190, Y=640, Action="open", What="boards", Radius=75},
            {Id="hub", Label="VILLAGE EXIT", X=820, Y=865, Action="go", Target="hub", Radius=45},
        },
    },
    {
        Key = "raid", Name = "RAID HALL", Spawn = {838, 700},
        Grid = {
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            ".............##.####.................#..............",
            "###.........####.####..........#.....###..........##",
            "##..........##########........###########.........##",
            "####.####################################..........#",
            "##########################################.....###.#",
            "####################################################",
            "####################################################",
            "#.#####################################............#",
            "...###################################..............",
            "#.####################################..............",
            "#######################################.............",
            "#######################################.............",
            "######################################..............",
            "######################################..............",
            "#################################################...",
            "........................#####.......................",
            "........................#####.......................",
            "....................................................",
            "....................................................",
            "....................................................",
        },
        Zones = {
            {Id="portal", Label="RAID PORTAL", X=838, Y=385, Action="open", What="raid", Radius=75},
            {Id="party", Label="PARTY", X=400, Y=420, Action="open", What="raid", Radius=60},
            {Id="chest", Label="RAID REWARDS", X=1265, Y=415, Action="open", What="raidrewards", Radius=70},
            {Id="loot", Label="RAID LOOT", X=1185, Y=615, Action="open", What="raidrewards", Radius=70},
            {Id="play", Label="BATTLE GATES EXIT", X=838, Y=800, Action="go", Target="play", Radius=45},
        },
    },
    {
        Key = "guild", Name = "GUILD HALL", Spawn = {835, 540},
        Grid = {
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "....................................................",
            "........................................#...........",
            ".......................................##...........",
            "..#...........##......................##............",
            "..##.........#####..................#####...........",
            "..###.#############......#.........######...........",
            "..#################.....####......#######...........",
            ".........#################################..........",
            "..........#################################.........",
            "..........#################################.........",
            "...........################################.........",
            "...........###############################..........",
            "..........#################################.........",
            "...........################################.........",
            "...#######################################..........",
            "..#################################################.",
            ".###..........#####################################.",
            ".###..........#####################################.",
            "...#..........##########...#.####################...",
            "...............########.......##################....",
            "...............######..........################.....",
            "................###..............############.......",
            "........................................#...........",
            "....................................................",
            "....................................................",
        },
        Zones = {
            {Id="gquests", Label="GUILD QUESTS", X=280, Y=305, Action="open", What="guild:quests", Radius=70},
            {Id="treasury", Label="TREASURY", X=355, Y=485, Action="open", What="guild:treasury", Radius=70},
            {Id="members", Label="MEMBERS", X=505, Y=700, Action="open", What="guild:members", Radius=75},
            {Id="boss", Label="GUILD BOSS", X=1300, Y=335, Action="open", What="guild:boss", Radius=75},
            {Id="chest", Label="DONATION CHEST", X=1340, Y=525, Action="open", What="guild:chest", Radius=70},
            {Id="table", Label="GUILD TABLE", X=840, Y=350, Action="open", What="guild", Radius=60},
            {Id="hub", Label="VILLAGE EXIT", X=835, Y=660, Action="go", Target="hub", Radius=45},
        },
    },
}

local STORY_CHAPTERS = {
    {
        Name="WISTERIA SHRINE", Map="map_shrine", Mobs="shrine",
        Intro="At dusk the mountain shrine fills with demons that no longer fear the wisteria. The lanterns are still lit - someone is holding out inside.",
        Stages={
            {"LANTERN PATH","Follow the lanterns and stay out of the dark between them."},
            {"STONE STEPS","Starving demons crawl up the steps. They can smell you."},
            {"WISTERIA GATE","Wisteria should keep demons away. This one walks right through it."},
            {"HALL OF PILLARS","Chains rattle in the inner hall. Something big is loose."},
            {"DEMON AT DUSK","The oldest demon on the mountain waits at the door - the one with the hands, or the one in chains."},
        },
    },
    {
        Name="DUNGEON GATE", Map="map_gate", Mobs="gate",
        Intro="A blue gate has opened in the middle of the city and the dungeon behind it is spilling over. Goblins first. Then the orcs.",
        Stages={
            {"GATE MOUTH","Goblins pour out of the gate. Knock them back in!"},
            {"TORCH HALL","Blue torches flicker down the hall. Something heavy is marching closer."},
            {"ORC BARRACKS","The orcs have a leader - and he has seen you."},
            {"WAR CAMP","War drums. Another orc champion wants your head."},
            {"THE BOSS ROOM","The boss room doors grind open: the butcher, or the shaman."},
        },
    },
    {
        Name="NINJA VILLAGE", Map="map_leaf", Mobs="leaf",
        Intro="In the middle of the exams the village is invaded. Sound and Sand ninja march on the streets beneath the stone faces.",
        Stages={
            {"VILLAGE GATE","The gate guards are down. Hold the line!"},
            {"TRAINING FIELD","Sand and Sound ninja fight their way across the training field."},
            {"ROOFTOP CHASE","A cursed seal flares on the rooftops. Four cursed ninja are here."},
            {"STONE FACES","Dark clouds gather over the stone faces on the cliff."},
            {"THE INVASION","The sand demon or the legendary snake - one of them came to end the village."},
        },
    },
    {
        Name="DEVIL CITY", Map="map_city", Mobs="city",
        Intro="Devils, fiends and the people who make deals with them run this broken city. Every alley has a price on your head.",
        Stages={
            {"BACK ALLEYS","Yakuza with guns and knives. That's the easy part."},
            {"ZOMBIE STREET","The dead walk here. Something made a deal for them."},
            {"UNDER THE HIGHWAY","A hybrid is waiting under the broken highway."},
            {"PUBLIC SAFETY","Even the devil hunters have turned. One of them isn't human at all."},
            {"THE COMMAND DEVIL","She smiles, and points. Or worse - the arms come out."},
        },
    },
    {
        Name="SUN CATHEDRAL", Map="map_church", Mobs="cathedral",
        Intro="The bells ring over the factory district at sunset. Pale-robed cultists pray to their fire - and the Pillars are listening.",
        Stages={
            {"FACTORY ROAD","Pale-robed blades line the road to the cathedral."},
            {"THE BELL TOWER","Every time the bell rings, more of them come out."},
            {"THE NAVE","A fire soldier blocks the aisle. His flames are not on your side."},
            {"THE ALTAR","A knight of the cult prays over the altar - in flames."},
            {"PILLAR OF FLAME","A Pillar comes down from the tower: the monk, or the white knight who stops time."},
        },
    },
    {
        Name="MARINE FORTRESS", Map="map_marine", Mobs="marine",
        Intro="The rift has reached the great sea fortress. Marines hold every wall, the Warlords have been called in - and an Admiral is not far behind.",
        Stages={
            {"HARBOR LANDING","Hold the docks! Marines are pouring off every ship in the bay."},
            {"CANNON WALLS","The fortress cannons have turned on the harbor. Storm the walls!"},
            {"EXECUTION PLAZA","A Warlord has joined the defense of the plaza."},
            {"ADMIRAL'S LINE","Another Warlord blocks the road to the tower."},
            {"END OF THE WAR","Magma or darkness - whoever waits at the top, the war ends here."},
        },
    },
    {
        Name="MASKED DESERT", Map="map_hollow", Mobs="hollow",
        Intro="A rift has torn open over an endless white desert under a moon that never sets. Husks pour out of the dome palace at its heart - and two of their captains are waiting inside.",
        Stages={
            {"SANDS OF WHITE","The sand is cold and silent... until masks start rising out of it."},
            {"BROKEN PILLARS","Husks nest between the broken pillars. Something big has been feeding here."},
            {"MOONLIT DUNES","The pack isn't alone anymore. Something stronger leads it over the dunes."},
            {"PALACE GATES","Fallen captains guard the gates. They want their numbers back."},
            {"THRONE OF THE HUSKS","A captain waits on the throne - the Sixth, or the Fourth."},
        },
    },
    {
        Name="SKULL CITY", Map="map_death", Mobs="death",
        Intro="The moon grins down on Skull City. The Webcult has taken the streets - and something mad is waking under the school.",
        Stages={
            {"SKULL GATES","Masked Webcult soldiers patrol the gates."},
            {"CRESCENT STREETS","Spiders crawl out of every alley. The moon is laughing."},
            {"THE STAIRWAY","One of the Web Witch's champions waits on the endless stairs."},
            {"THE ACADEMY","Blades, chains and saws - her strongest guard the school."},
            {"MADNESS","The spider queen spins her web... or the Mad God opens his eyes."},
        },
    },
    {
        Name="GREEN PLANET", Map="map_namek", Mobs="namek",
        Intro="Under a green sky the emperor's army hunts for the wish orbs. If he makes his wish, every rift opens at once. This is the strongest enemy of all.",
        Stages={
            {"BLUE FOREST","Soldiers with scouters comb the blue forest. Keep moving!"},
            {"DOME VILLAGE","The villagers are hiding in their domes. Clear the soldiers out."},
            {"LAKE OF WISHES","An orb glows at the bottom of the lake. One of the emperor's elite got here first."},
            {"CLIFFS OF POWER","The special squad strikes a pose on every cliff."},
            {"PRIDE OF AN EMPEROR","The captain or the emperor himself - one of them holds the last orb."},
        },
    },
    {
        Name="SKY DUNGEON", Map="map_w2sky", Mobs="w2sky", World=2, Gear="namek", Set="w2sky",
        Intro="A dungeon hangs in the sky over the border, and whoever takes its treasure takes the kingdom. Hooded mages got there first - and they brought the dead.",
        Stages={
            {"THE LANDING","Hooded mages hold the ledge. Wind, stone, ice and fire - all at once."},
            {"HALL OF THE RISEN","The knights who died here last time are standing up again."},
            {"THE TRAP ROOMS","Someone steps out of thin air behind you."},
            {"TREASURE HALL DOORS","The one who raises the dead is laughing at the doors."},
            {"THE TREASURE HALL","Their leader is waiting inside: the blade of light, or the beast."},
        },
    },
    {
        Name="CURSED STATION", Map="map_w2station", Mobs="w2station", World=2, Gear="namek", Set="w2station",
        Intro="A curtain came down over the station at rush hour and nobody has come out. The lights are still on. The things on the platforms are not people any more.",
        Stages={
            {"TICKET GATES","Small curses crawl over the gates. Don't let them touch you."},
            {"THE CONCOURSE","The commuters turn round. Something has been done to them."},
            {"PLATFORM B4","The air shimmers with heat. The roots in the walls are moving."},
            {"PLATFORM B5","Blood runs uphill here, and it has an owner."},
            {"THE DEEPEST PLATFORM","The one with the stitches is smiling. Or the water is rising."},
        },
    },
    {
        Name="MONSTER VILLAGE", Map="map_w2village", Mobs="w2village", World=2, Gear="namek", Set="w2village",
        Intro="Goblins, orcs, lizardmen and ogres have built a nation in the great forest, and a rift has turned every one of them against you. Their lord is away. His butler is not.",
        Stages={
            {"THE FOREST ROAD","Goblin riders and their wolves come out of the trees."},
            {"THE PALISADE","Orcs hold the wall and a knight of the kingdom stands with them."},
            {"THE BRIDGE","An ogre with a burning sword blocks the bridge."},
            {"THE GREAT HALL","A shadow moves on the rafters. The dragonewts have come too."},
            {"THE DEMON BUTLER","He bows, smiles, and takes off his gloves."},
        },
    },
    {
        Name="ANT NEST", Map="map_w2nest", Mobs="w2nest", World=2, Gear="namek", Set="w2nest",
        Intro="Deep in the jungle a nest the size of a mountain. The queen ate everything, and everything she ate was born again as a soldier. Now her son has been born.",
        Stages={
            {"THE JUNGLE FLOOR","Soldiers with the shapes of a dozen animals pour out of the tunnels."},
            {"THE TUNNELS","Something keeps hitting you and you never see it."},
            {"THE LARDER","A captain with long ears is already behind you."},
            {"THE ROYAL GUARD","The captains have squads of their own. The big one roars."},
            {"THE THRONE","The King does not get up. He does not need to."},
        },
    },
}

local EQUIP_MAP_CATALOG = {
    -- Shared.Equip.Maps / MapOrder
    {Key="shrine", Name="WISTERIA SHRINE", Tier=1, Fragment="DEMON HORN", Kind="story"},
    {Key="gate", Name="DUNGEON GATE", Tier=2, Fragment="MANA STONE", Kind="story"},
    {Key="leaf", Name="NINJA VILLAGE", Tier=3, Fragment="CHAKRA SEAL", Kind="story"},
    {Key="city", Name="DEVIL CITY", Tier=4, Fragment="DEVIL STEEL", Kind="story"},
    {Key="cathedral", Name="SUN CATHEDRAL", Tier=5, Fragment="IGNITION CORE", Kind="story"},
    {Key="marine", Name="MARINE FORTRESS", Tier=6, Fragment="MARINE STEEL", Kind="story"},
    {Key="hollow", Name="MASKED DESERT", Tier=7, Fragment="HOLLOW BONE", Kind="story"},
    {Key="death", Name="SKULL CITY", Tier=8, Fragment="MADNESS SOUL", Kind="story"},
    {Key="namek", Name="GREEN PLANET", Tier=9, Fragment="BATTLE ARMOR", Kind="story"},

    -- Shared.Equip.Maps / BossSets
    {Key="raid", Name="RAID BOSS", Tier=10, Boss=true, Kind="boss"},
    {Key="secret", Name="SECRET BOSS", Tier=11, Boss=true, Kind="boss"},
    {Key="void", Name="VOID", Tier=10, Boss=true, Limited=true, Kind="boss"},
    {Key="skull", Name="SKELETON KNIGHT", Tier=10, Boss=true, Limited=true, Kind="boss"},
    {Key="guild", Name="SPIRAL NEMESIS", Tier=10, Boss=true, Kind="boss"},
    {Key="reaper", Name="REAPER", Tier=10, Boss=true, Kind="boss"},
    {Key="er_fire", Name="IFRIT", Tier=11, Boss=true, Element="er_ifrit", Kind="boss"},
    {Key="er_water", Name="RIME BEAST", Tier=11, Boss=true, Element="er_puck", Kind="boss"},
    {Key="er_light", Name="ADAM", Tier=11, Boss=true, Element="er_adam", Kind="boss"},
    {Key="er_nature", Name="GUANYIN", Tier=11, Boss=true, Element="er_guanyin", Kind="boss"},
    {Key="er_dark", Name="STATUE OF GOD", Tier=11, Boss=true, Element="er_statue", Kind="boss"},
    {Key="twin", Name="TWIN DEVILS", Tier=10, Boss=true, Kind="boss"},
    {Key="frost", Name="FROST", Tier=10, Boss=true, Kind="boss"},
    {Key="golem", Name="SIEGE GOLEM", Tier=10, Boss=true, Kind="boss"},
    {Key="owl", Name="OWL EMPRESS", Tier=10, Boss=true, Kind="boss"},
    {Key="wboss", Name="ABYSSAL DEVIL", Tier=11, Boss=true, Kind="boss"},

    -- Shared.Equip.Maps / World2Sets
    {Key="w2sky", Name="SKY DUNGEON", Tier=11, World=2, Mythic=0.845, Kind="world2"},
    {Key="w2station", Name="CURSED STATION", Tier=11, World=2, Mythic=0.845, Kind="world2"},
    {Key="w2village", Name="MONSTER VILLAGE", Tier=11, World=2, Mythic=0.845, Kind="world2"},
    {Key="w2nest", Name="ANT NEST", Tier=11, World=2, Mythic=0.845, Kind="world2"},
}

local function findMapData(key)
    for _, item in ipairs(MAP_DATA) do
        if item.Key == key then
            return item
        end
    end
    return MAP_DATA[1]
end

local function renderMapGuide()
    local isThai = State.Language == "th"
    local mode = State.MapGuide.Mode
    local title = isThai and "แผนที่เกม" or "Map Guide"
    local subtitle = isThai
        and "แผนผังพื้นที่ จุดสำคัญ และเส้นทาง Story จากข้อมูลใน Game Dump"
        or "Area layouts, points of interest and Story routes from the checked-in game dump."
    local page = makePage(title, subtitle)

    local modeCard = makeCard(page, 56, 2)
    local modeHolder = create("Frame", modeCard, {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 10),
        Size = UDim2.new(1, -24, 0, 36),
    })
    create("UIListLayout", modeHolder, {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    local function makeModeButton(label, key, order)
        local selected = mode == key
        local button = create("TextButton", modeHolder, {
            Name = key .. "Mode",
            AutoButtonColor = false,
            BackgroundColor3 = selected and Theme.Accent or Theme.SurfaceRaised,
            BorderSizePixel = 0,
            Size = UDim2.new(1 / 3, -6, 1, 0),
            Text = label,
            TextColor3 = Theme.Text,
            TextSize = 10,
            Font = Enum.Font.GothamBold,
            LayoutOrder = order,
        })
        addCorner(button, 10)
        addStroke(button, selected and Theme.AccentBright or Theme.Border, 0.35)
        button.Activated:Connect(function()
            State.MapGuide.Mode = key
            renderTab("Map Guide")
        end)
    end

    makeModeButton(isThai and "พื้นที่แผนที่" or "MAP AREAS", "areas", 1)
    makeModeButton(isThai and "เนื้อเรื่อง" or "STORY", "story", 2)
    makeModeButton(isThai and "คลังแผนที่" or "CATALOG", "catalog", 3)

    if mode == "areas" then
        local mapData = findMapData(State.MapGuide.SelectedMap)
        State.MapGuide.SelectedMap = mapData.Key
        local selectedZone = nil
        for _, zone in ipairs(mapData.Zones) do
            if zone.Id == State.MapGuide.SelectedZone then
                selectedZone = zone
                break
            end
        end
        selectedZone = selectedZone or mapData.Zones[1]
        State.MapGuide.SelectedZone = selectedZone.Id

        local selectorCard = makeCard(page, 104, 3)
        addText(selectorCard, isThai and "เลือกพื้นที่" or "SELECT AREA", 9, Theme.AccentBright, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 9),
            Size = UDim2.new(1, -28, 0, 16),
        })
        local selectorHolder = create("Frame", selectorCard, {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 31),
            Size = UDim2.new(1, -24, 0, 62),
        })
        create("UIGridLayout", selectorHolder, {
            CellSize = UDim2.new(0.25, -6, 0, 28),
            CellPadding = UDim2.fromOffset(7, 5),
            FillDirectionMaxCells = 4,
            SortOrder = Enum.SortOrder.LayoutOrder,
        })

        for index, item in ipairs(MAP_DATA) do
            local selected = item.Key == mapData.Key
            local mapButton = create("TextButton", selectorHolder, {
                Name = item.Key .. "MapButton",
                AutoButtonColor = false,
                BackgroundColor3 = selected and Theme.SurfaceHover or Theme.SurfaceRaised,
                BorderSizePixel = 0,
                Text = item.Name,
                TextColor3 = selected and Theme.AccentBright or Theme.Muted,
                TextSize = 8,
                Font = Enum.Font.GothamBold,
                LayoutOrder = index,
            })
            addCorner(mapButton, 8)
            addStroke(mapButton, selected and Theme.AccentBright or Theme.Border, 0.42)
            mapButton.Activated:Connect(function()
                State.MapGuide.SelectedMap = item.Key
                State.MapGuide.SelectedZone = item.Zones[1] and item.Zones[1].Id or ""
                renderTab("Map Guide")
            end)
        end

        local mapCard = makeCard(page, 450, 4)
        addText(mapCard, (isThai and "แผนผัง  ·  " or "AREA MAP  ·  ") .. mapData.Name, 10, Theme.Text, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 9),
            Size = UDim2.new(1, -170, 0, 18),
        })
        addText(mapCard, "1672 × 941", 8, Theme.Muted, Enum.Font.GothamMedium, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -14, 0, 9),
            Size = UDim2.fromOffset(110, 18),
            TextXAlignment = Enum.TextXAlignment.Right,
        })

        local mapCanvas = create("Frame", mapCard, {
            Name = "MapCanvas",
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(10, 34),
            Size = UDim2.new(1, -20, 0, 405),
            ClipsDescendants = true,
        })
        addCorner(mapCanvas, 10)
        addStroke(mapCanvas, Theme.Border, 0.28)

        -- Render contiguous land runs from the 52x29 source-derived map mask.
        for rowIndex, rowData in ipairs(mapData.Grid) do
            local columnIndex = 1
            while columnIndex <= #rowData do
                if string.sub(rowData, columnIndex, columnIndex) == "#" then
                    local firstColumn = columnIndex
                    while columnIndex <= #rowData and string.sub(rowData, columnIndex, columnIndex) == "#" do
                        columnIndex += 1
                    end

                    local runLength = columnIndex - firstColumn
                    create("Frame", mapCanvas, {
                        Name = "Land_" .. tostring(rowIndex) .. "_" .. tostring(firstColumn),
                        BackgroundColor3 = ((rowIndex + firstColumn) % 4 == 0)
                            and Theme.SurfaceHover or Theme.SurfaceRaised,
                        BorderSizePixel = 0,
                        Position = UDim2.new(
                            (firstColumn - 1) / 52, 0,
                            (rowIndex - 1) / 29, 0
                        ),
                        Size = UDim2.new(
                            runLength / 52, 0,
                            1 / 29, 0
                        ),
                        ZIndex = 1,
                    })
                else
                    columnIndex += 1
                end
            end
        end

        local spawnMarker = create("TextLabel", mapCanvas, {
            Name = "SpawnMarker",
            BackgroundColor3 = Theme.SuccessSurface,
            BackgroundTransparency = 0.05,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(mapData.Spawn[1] / 1672, 0, mapData.Spawn[2] / 941, 0),
            Size = UDim2.fromOffset(20, 20),
            Text = "S",
            TextColor3 = Theme.Success,
            TextSize = 9,
            Font = Enum.Font.GothamBlack,
            ZIndex = 7,
        })
        addCorner(spawnMarker, 10)
        addStroke(spawnMarker, Theme.Success, 0.15)

        for index, zone in ipairs(mapData.Zones) do
            local selected = zone.Id == selectedZone.Id
            local marker = create("TextButton", mapCanvas, {
                Name = "Marker_" .. zone.Id,
                AutoButtonColor = false,
                BackgroundColor3 = selected and Theme.AccentBright
                    or (zone.Action == "go" and Theme.SuccessSurface
                    or (zone.Action == "soon" and Theme.Warning or Theme.Accent)),
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(zone.X / 1672, 0, zone.Y / 941, 0),
                Size = UDim2.fromOffset(selected and 17 or 13, selected and 17 or 13),
                Text = tostring(index),
                TextColor3 = Theme.Text,
                TextSize = 7,
                Font = Enum.Font.GothamBlack,
                ZIndex = 8,
            })
            addCorner(marker, 9)
            addStroke(marker, selected and Theme.Text or Theme.Border, 0.25)
            marker.Activated:Connect(function()
                State.MapGuide.SelectedZone = zone.Id
                renderTab("Map Guide")
            end)
        end

        local pointCard = makeCard(page, 94, 5)
        local actionText
        local actionColor
        if selectedZone.Action == "go" then
            local target = findMapData(selectedZone.Target or "hub")
            actionText = (isThai and "เส้นทางไปยัง " or "ROUTE TO ") .. target.Name
            actionColor = Theme.Success
        elseif selectedZone.Action == "soon" then
            actionText = isThai and "ระบุเป็นพื้นที่/กิจกรรมที่ยังไม่เปิด" or "MARKED AS COMING SOON IN THE SOURCE"
            actionColor = Theme.Warning
        else
            actionText = (isThai and "จุดอ้างอิงเมนู: " or "MENU REFERENCE: ") .. (selectedZone.What or "—")
            actionColor = Theme.AccentBright
        end
        addText(pointCard, isThai and "จุดที่เลือก" or "SELECTED POINT", 8, Theme.Muted, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 8),
            Size = UDim2.new(1, -28, 0, 14),
        })
        addText(pointCard, selectedZone.Label, 13, Theme.Text, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 25),
            Size = UDim2.new(1, -28, 0, 20),
        })
        addText(pointCard, actionText, 9, actionColor, Enum.Font.GothamSemibold, {
            Position = UDim2.fromOffset(14, 48),
            Size = UDim2.new(1, -28, 0, 16),
        })
        addText(pointCard, string.format("X %d  ·  Y %d  ·  R %d", selectedZone.X, selectedZone.Y, selectedZone.Radius or 0), 8, Theme.Muted, Enum.Font.Gotham, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -14, 0, 8),
            Size = UDim2.fromOffset(170, 14),
            TextXAlignment = Enum.TextXAlignment.Right,
        })

        local listHeight = 47 + math.ceil(#mapData.Zones / 2) * 38
        local zonesCard = makeCard(page, listHeight, 6)
        addText(zonesCard, (isThai and "จุดสำคัญในพื้นที่นี้  ·  " or "POINTS OF INTEREST  ·  ") .. tostring(#mapData.Zones), 9, Theme.AccentBright, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 8),
            Size = UDim2.new(1, -28, 0, 16),
        })
        local zoneHolder = create("Frame", zonesCard, {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 30),
            Size = UDim2.new(1, -24, 1, -38),
        })
        create("UIGridLayout", zoneHolder, {
            CellSize = UDim2.new(0.5, -5, 0, 32),
            CellPadding = UDim2.fromOffset(8, 5),
            FillDirectionMaxCells = 2,
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        for index, zone in ipairs(mapData.Zones) do
            local selected = zone.Id == selectedZone.Id
            local status = zone.Action == "go" and "ROUTE"
                or (zone.Action == "soon" and "SOON" or "POINT")
            local statusColor = zone.Action == "go" and Theme.Success
                or (zone.Action == "soon" and Theme.Warning or Theme.AccentBright)
            local button = create("TextButton", zoneHolder, {
                Name = "Zone_" .. zone.Id,
                AutoButtonColor = false,
                BackgroundColor3 = selected and Theme.SurfaceHover or Theme.SurfaceRaised,
                BorderSizePixel = 0,
                Text = "",
                LayoutOrder = index,
            })
            addCorner(button, 8)
            addStroke(button, selected and Theme.AccentBright or Theme.Border, 0.46)
            addText(button, zone.Label, 8, Theme.Text, Enum.Font.GothamSemibold, {
                Position = UDim2.fromOffset(8, 2),
                Size = UDim2.new(1, -56, 1, -4),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            addText(button, status, 7, statusColor, Enum.Font.GothamBold, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -7, 0, 0),
                Size = UDim2.fromOffset(46, 30),
                TextXAlignment = Enum.TextXAlignment.Right,
            })
            button.Activated:Connect(function()
                State.MapGuide.SelectedZone = zone.Id
                renderTab("Map Guide")
            end)
        end

        addText(page, isThai
            and "หมายเหตุ: พิกัด X/Y เป็นตำแหน่งบนแผนผัง 2D จากดัมป์ ไม่ใช่ Vector3 หรือตำแหน่งผู้เล่นแบบเรียลไทม์"
            or "Note: X/Y values are positions on the source 2D layout, not world-space Vector3 coordinates or live player position.", 8, Theme.Muted, Enum.Font.Gotham, {
            Size = UDim2.new(1, 0, 0, 30),
            LayoutOrder = 7,
            TextWrapped = true,
        })
    elseif mode == "story" then
        local chapterHeight = 48 + math.ceil(#STORY_CHAPTERS / 2) * 39
        local chapterCard = makeCard(page, chapterHeight, 3)
        addText(chapterCard, isThai and "เลือกบทเนื้อเรื่อง" or "SELECT STORY CHAPTER", 9, Theme.AccentBright, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 8),
            Size = UDim2.new(1, -28, 0, 16),
        })
        local chapterHolder = create("Frame", chapterCard, {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 30),
            Size = UDim2.new(1, -24, 1, -38),
        })
        create("UIGridLayout", chapterHolder, {
            CellSize = UDim2.new(0.5, -5, 0, 34),
            CellPadding = UDim2.fromOffset(8, 5),
            FillDirectionMaxCells = 2,
            SortOrder = Enum.SortOrder.LayoutOrder,
        })

        local chapterIndex = math.clamp(tonumber(State.MapGuide.SelectedChapter) or 1, 1, #STORY_CHAPTERS)
        State.MapGuide.SelectedChapter = chapterIndex
        local chapter = STORY_CHAPTERS[chapterIndex]
        for index, item in ipairs(STORY_CHAPTERS) do
            local selected = index == chapterIndex
            local worldLabel = item.World == 2 and "W2" or "W1"
            local button = create("TextButton", chapterHolder, {
                Name = "Chapter" .. tostring(index),
                AutoButtonColor = false,
                BackgroundColor3 = selected and Theme.SurfaceHover or Theme.SurfaceRaised,
                BorderSizePixel = 0,
                Text = "",
                LayoutOrder = index,
            })
            addCorner(button, 8)
            addStroke(button, selected and Theme.AccentBright or Theme.Border, 0.45)
            addText(button, string.format("%02d  %s", index, item.Name), 8, Theme.Text, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(8, 0),
                Size = UDim2.new(1, -34, 1, 0),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            addText(button, worldLabel, 7, item.World == 2 and Theme.Pink or Theme.AccentBright, Enum.Font.GothamBlack, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -7, 0, 0),
                Size = UDim2.fromOffset(26, 34),
                TextXAlignment = Enum.TextXAlignment.Right,
            })
            button.Activated:Connect(function()
                State.MapGuide.SelectedChapter = index
                renderTab("Map Guide")
            end)
        end

        local worldName = chapter.World == 2 and "WORLD 2" or "WORLD 1"
        local detailCard = makeCard(page, 142, 4)
        addText(detailCard, string.format("%02d  ·  %s", chapterIndex, chapter.Name), 13, Theme.Text, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 9),
            Size = UDim2.new(1, -28, 0, 20),
        })
        addText(detailCard, worldName .. "  ·  " .. chapter.Map .. "  ·  MOB SET: " .. chapter.Mobs, 8, Theme.AccentBright, Enum.Font.GothamSemibold, {
            Position = UDim2.fromOffset(14, 32),
            Size = UDim2.new(1, -28, 0, 16),
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        addText(detailCard, chapter.Intro, 9, Theme.Muted, Enum.Font.Gotham, {
            Position = UDim2.fromOffset(14, 53),
            Size = UDim2.new(1, -28, 0, 78),
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
        })

        local stageCard = makeCard(page, 48 + #chapter.Stages * 43, 5)
        addText(stageCard, (isThai and "ลำดับด่าน  ·  " or "STAGE ROUTE  ·  ") .. tostring(#chapter.Stages) .. (isThai and " ด่าน" or " STAGES"), 9, Theme.AccentBright, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 8),
            Size = UDim2.new(1, -28, 0, 16),
        })
        for index, stage in ipairs(chapter.Stages) do
            local y = 29 + (index - 1) * 43
            local number = create("Frame", stageCard, {
                BackgroundColor3 = Theme.SurfaceHover,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(14, y + 2),
                Size = UDim2.fromOffset(24, 24),
            })
            addCorner(number, 8)
            addText(number, string.format("%02d", index), 8, Theme.AccentBright, Enum.Font.GothamBlack, {
                Size = UDim2.fromScale(1, 1),
                TextXAlignment = Enum.TextXAlignment.Center,
            })
            addText(stageCard, stage[1], 9, Theme.Text, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(48, y),
                Size = UDim2.new(1, -62, 0, 16),
            })
            addText(stageCard, stage[2], 8, Theme.Muted, Enum.Font.Gotham, {
                Position = UDim2.fromOffset(48, y + 16),
                Size = UDim2.new(1, -62, 0, 25),
                TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top,
            })
        end

        addText(page, isThai
            and "ข้อมูลเนื้อเรื่องจาก Shared.Story: 13 บท · 5 ด่านต่อบท · 3 Wave ต่อด่าน · LevelPerMap = 10"
            or "Shared.Story reference: 13 chapters · 5 stages per chapter · 3 waves per stage · LevelPerMap = 10.", 8, Theme.Muted, Enum.Font.Gotham, {
            Size = UDim2.new(1, 0, 0, 30),
            LayoutOrder = 6,
            TextWrapped = true,
        })
        addText(page, isThai
            and "ดัมป์มีชื่อและคำอธิบายด่าน Story แต่ไม่มีพิกัดแผนที่ 3D สำหรับ 13 ด่านนี้ จึงแสดงเป็นลำดับเส้นทางแทน"
            or "The dump contains Story map IDs and stage descriptions, but no 3D world-space coordinates for these 13 Story maps; this view therefore shows the verified stage sequence.", 8, Theme.Warning, Enum.Font.Gotham, {
            Size = UDim2.new(1, 0, 0, 34),
            LayoutOrder = 7,
            TextWrapped = true,
        })
    else
        local filter = State.MapGuide.CatalogFilter or "all"
        local visible = {}
        for _, item in ipairs(EQUIP_MAP_CATALOG) do
            if filter == "all"
                or (filter == "story" and item.Kind == "story")
                or (filter == "boss" and item.Kind == "boss")
                or (filter == "world2" and item.Kind == "world2") then
                table.insert(visible, item)
            end
        end

        local filterCard = makeCard(page, 94, 3)
        addText(filterCard, isThai and "ตัวกรองคลังแผนที่" or "MAP CATALOG FILTER", 9, Theme.AccentBright, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 8),
            Size = UDim2.new(1, -28, 0, 16),
        })
        local filterHolder = create("Frame", filterCard, {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 31),
            Size = UDim2.new(1, -24, 0, 48),
        })
        create("UIGridLayout", filterHolder, {
            CellSize = UDim2.new(0.25, -6, 0, 31),
            CellPadding = UDim2.fromOffset(7, 5),
            FillDirectionMaxCells = 4,
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        local filters = {
            {Key="all", Label=isThai and "ทั้งหมด" or "ALL"},
            {Key="story", Label="STORY"},
            {Key="boss", Label=isThai and "บอส" or "BOSSES"},
            {Key="world2", Label=isThai and "โลก 2" or "WORLD 2"},
        }
        for index, filterItem in ipairs(filters) do
            local selected = filter == filterItem.Key
            local button = create("TextButton", filterHolder, {
                Name = "CatalogFilter_" .. filterItem.Key,
                AutoButtonColor = false,
                BackgroundColor3 = selected and Theme.SurfaceHover or Theme.SurfaceRaised,
                BorderSizePixel = 0,
                Text = filterItem.Label,
                TextColor3 = selected and Theme.AccentBright or Theme.Muted,
                TextSize = 8,
                Font = Enum.Font.GothamBold,
                LayoutOrder = index,
            })
            addCorner(button, 8)
            addStroke(button, selected and Theme.AccentBright or Theme.Border, 0.45)
            button.Activated:Connect(function()
                State.MapGuide.CatalogFilter = filterItem.Key
                renderTab("Map Guide")
            end)
        end

        local catalogHeight = 48 + math.ceil(#visible / 2) * 42
        local catalogCard = makeCard(page, catalogHeight, 4)
        addText(catalogCard, (isThai and "แผนที่และชุดบอส  ·  " or "MAP / BOSS SETS  ·  ") .. tostring(#visible), 9, Theme.AccentBright, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(14, 8),
            Size = UDim2.new(1, -28, 0, 16),
        })
        local catalogHolder = create("Frame", catalogCard, {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 30),
            Size = UDim2.new(1, -24, 1, -38),
        })
        create("UIGridLayout", catalogHolder, {
            CellSize = UDim2.new(0.5, -5, 0, 36),
            CellPadding = UDim2.fromOffset(8, 5),
            FillDirectionMaxCells = 2,
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        for index, item in ipairs(visible) do
            local card = create("Frame", catalogHolder, {
                Name = "Catalog_" .. item.Key,
                BackgroundColor3 = Theme.SurfaceRaised,
                BorderSizePixel = 0,
                LayoutOrder = index,
            })
            addCorner(card, 8)
            addStroke(card, Theme.Border, 0.5)
            addText(card, item.Name, 8, Theme.Text, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(8, 2),
                Size = UDim2.new(1, -16, 0, 15),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            local meta = "TIER " .. tostring(item.Tier)
            if item.Fragment then
                meta = meta .. "  ·  " .. item.Fragment
            elseif item.Boss then
                meta = meta .. (item.Limited and "  ·  LIMITED BOSS" or "  ·  BOSS")
            elseif item.World == 2 then
                meta = meta .. "  ·  MYTHIC " .. tostring(item.Mythic)
            end
            if item.Element then
                meta = meta .. "  ·  " .. string.upper(item.Element)
            end
            addText(card, meta, 7, item.Limited and Theme.Warning or Theme.AccentBright, Enum.Font.GothamSemibold, {
                Position = UDim2.fromOffset(8, 18),
                Size = UDim2.new(1, -16, 0, 14),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
        end

        addText(page, isThai
            and "อ้างอิง Shared.Equip.Maps: MapOrder 9 พื้นที่เนื้อเรื่อง · BossSets 16 ชุด · World2Sets 4 พื้นที่ · LimitedSets 2 รายการ"
            or "Shared.Equip.Maps reference: MapOrder 9 story areas · BossSets 16 entries · World2Sets 4 areas · LimitedSets 2 entries.", 8, Theme.Muted, Enum.Font.Gotham, {
            Size = UDim2.new(1, 0, 0, 30),
            LayoutOrder = 5,
            TextWrapped = true,
        })
    end
end



local function renderSafeHaven()
    local isThai = State.Language == "th"
    local title = isThai and "จุดพักใจ" or "Safe Haven"
    local subtitle = isThai
        and "เครื่องมือ Admin / Debug สำหรับ Experience ที่คุณมีสิทธิ์ดูแลเท่านั้น"
        or "Admin / Debug utilities for an experience you are authorized to manage."
    local page = makePage(title, subtitle)

    local statusCard = makeCard(page, 88, 2)
    addText(statusCard, isThai and "ADMIN ACCESS" or "ADMIN ACCESS", 10, Theme.AccentBright, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 17),
    })
    local accessText
    if not State.Admin.Checked then
        accessText = isThai and "กำลังตรวจสอบสิทธิ์จาก Server..." or "Checking server-side permissions..."
    elseif State.Admin.Access then
        accessText = isThai and "ได้รับอนุญาต · ใช้งานเครื่องมือได้" or "Authorized · admin tools available"
    else
        accessText = isThai and "ไม่มีสิทธิ์ · เฉพาะเจ้าของเกม / Admin ที่กำหนดเท่านั้น" or "Access denied · creator / configured admins only"
    end
    addText(statusCard, accessText, 11, State.Admin.Access and Theme.Success or Theme.Warning, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(16, 31),
        Size = UDim2.new(1, -32, 0, 19),
    })
    addText(statusCard, State.Admin.Notice ~= "" and State.Admin.Notice
        or (isThai and "สิทธิ์จะถูกตรวจสอบซ้ำทุกครั้งที่ส่งคำสั่ง" or "Permission is checked again for every server action."), 9, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 55),
        Size = UDim2.new(1, -32, 0, 22),
        TextWrapped = true,
    })

    local movementCard = makeCard(page, 166, 3)
    addText(movementCard, isThai and "MOVEMENT CONTROL" or "MOVEMENT CONTROL", 10, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 18),
    })

    local function makeAdminField(parent, labelText, value, x, width)
        addText(parent, labelText, 9, Theme.Muted, Enum.Font.GothamMedium, {
            Position = UDim2.fromOffset(x, 38),
            Size = UDim2.fromOffset(width, 17),
        })
        local box = create("TextBox", parent, {
            BackgroundColor3 = Theme.SurfaceRaised,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(x, 57),
            Size = UDim2.fromOffset(width, 32),
            ClearTextOnFocus = false,
            Text = tostring(value),
            PlaceholderText = labelText,
            TextColor3 = Theme.Text,
            PlaceholderColor3 = Theme.Muted,
            TextSize = 12,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
        })
        addCorner(box, 9)
        addStroke(box, Theme.Border, 0.28)
        return box
    end

    local speedBox = makeAdminField(movementCard, isThai and "ความเร็ว 16–100" or "WALK SPEED", State.Admin.WalkSpeed, 16, 92)
    local jumpBox = makeAdminField(movementCard, isThai and "กระโดด 50–150" or "JUMP POWER", State.Admin.JumpPower, 120, 92)
    local flySpeedBox = makeAdminField(movementCard, isThai and "บิน 20–120" or "FLY SPEED", State.Admin.FlySpeed, 224, 92)

    local applyButton = makeActionButton(movementCard, isThai and "บันทึกค่า" or "Apply values", function()
        local speed = tonumber(speedBox.Text)
        local jump = tonumber(jumpBox.Text)
        local flySpeed = tonumber(flySpeedBox.Text)
        if not speed or not jump or not flySpeed
            or speed ~= speed or jump ~= jump or flySpeed ~= flySpeed
            or math.abs(speed) == math.huge or math.abs(jump) == math.huge or math.abs(flySpeed) == math.huge
            or speed < 16 or speed > 100 or jump < 50 or jump > 150 or flySpeed < 20 or flySpeed > 120 then
            State.Admin.Notice = isThai
                and "ค่าที่อนุญาต: ความเร็ว 16–100, กระโดด 50–150, บิน 20–120"
                or "Allowed: walk 16–100, jump 50–150, fly 20–120."
            renderTab("Safe Haven")
            return
        end
        State.Admin.WalkSpeed = math.floor(speed)
        State.Admin.JumpPower = math.floor(jump)
        State.Admin.FlySpeed = math.floor(flySpeed)
        sendAdminAction("SetMovement", State.Admin.WalkSpeed, State.Admin.JumpPower, State.Admin.FlySpeed)
    end, 116)
    applyButton.Position = UDim2.fromOffset(342, 57)

    local flyButton = makeActionButton(movementCard,
        State.Admin.FlyEnabled and (isThai and "ปิดการบิน" or "Disable Fly")
            or (isThai and "เปิดการบิน" or "Enable Fly"),
        function()
            local nextState = not State.Admin.FlyEnabled
            if sendAdminAction("SetFly", nextState) then
                State.Admin.FlyEnabled = nextState
                renderTab("Safe Haven")
            end
        end, 138)
    flyButton.Position = UDim2.fromOffset(16, 108)
    flyButton.BackgroundColor3 = State.Admin.FlyEnabled and Theme.Danger or Theme.Accent
    addText(movementCard, isThai and "บิน: WASD · Space ขึ้น · Ctrl ลง" or "Fly: WASD · Space up · Ctrl down", 9, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(168, 111),
        Size = UDim2.new(1, -184, 0, 24),
        TextWrapped = true,
    })

    local visualCard = makeCard(page, 96, 4)
    addText(visualCard, "PLAYER ESP", 10, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 18),
    })
    addText(visualCard, isThai
        and "แสดงกรอบ ชื่อ และระยะห่างผู้เล่นในหน้าจอ Admin ของคุณเท่านั้น"
        or "Shows player outlines, names and distance on this admin client only.", 9, Theme.Muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(16, 32),
        Size = UDim2.new(1, -190, 0, 38),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    local espButton = makeActionButton(visualCard,
        State.Admin.ESPEnabled and (isThai and "ปิด ESP" or "Disable ESP")
            or (isThai and "เปิด ESP" or "Enable ESP"),
        function()
            if not State.Admin.Access then
                State.Admin.Notice = isThai and "ต้องมีสิทธิ์ Admin ก่อน" or "Admin permission is required."
                renderTab("Safe Haven")
                return
            end
            State.Admin.ESPEnabled = not State.Admin.ESPEnabled
            if not State.Admin.ESPEnabled then clearAdminESP() end
            renderTab("Safe Haven")
        end, 130)
    espButton.AnchorPoint = Vector2.new(1, 0.5)
    espButton.Position = UDim2.new(1, -16, 0.5, 0)
    espButton.BackgroundColor3 = State.Admin.ESPEnabled and Theme.Danger or Theme.Accent

    local others = {}
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then table.insert(others, target) end
    end
    table.sort(others, function(a, b)
        return string.lower(a.Name) < string.lower(b.Name)
    end)

    local playerCard = makeCard(page, 54 + math.max(1, #others) * 43, 5)
    addText(playerCard, isThai and "PLAYER LOCATOR" or "PLAYER LOCATOR", 10, Theme.Text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 18),
    })
    if #others == 0 then
        addText(playerCard, isThai and "ยังไม่มีผู้เล่นคนอื่นในเซิร์ฟเวอร์นี้" or "No other players are currently in this server.", 10, Theme.Muted, Enum.Font.Gotham, {
            Position = UDim2.fromOffset(16, 32),
            Size = UDim2.new(1, -32, 0, 18),
        })
    else
        for index, target in ipairs(others) do
            local row = create("Frame", playerCard, {
                BackgroundColor3 = Theme.SurfaceRaised,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(12, 34 + (index - 1) * 43),
                Size = UDim2.new(1, -24, 0, 37),
            })
            addCorner(row, 9)
            addText(row, target.DisplayName .. "  @" .. target.Name, 10, Theme.Text, Enum.Font.GothamSemibold, {
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -135, 1, 0),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            local teleportButton = makeActionButton(row, isThai and "วาร์ปไปหา" or "Teleport to", function()
                sendAdminAction("TeleportTo", target.UserId)
            end, 112)
            teleportButton.AnchorPoint = Vector2.new(1, 0.5)
            teleportButton.Position = UDim2.new(1, -5, 0.5, 0)
        end
    end

    addText(page, isThai
        and "ทำงานได้เฉพาะใน Experience ที่ติดตั้ง ServerScript นี้ และอนุญาตบัญชีของคุณจากฝั่ง Server เท่านั้น"
        or "Works only in an experience that installs this server script and authorizes your account server-side.", 9, Theme.Muted, Enum.Font.Gotham, {
        Size = UDim2.new(1, 0, 0, 28),
        LayoutOrder = 6,
        TextWrapped = true,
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
    elseif name == "Smart Guide" then
        renderSmartGuide()
    elseif name == "My Toolkit" then
        renderMyToolkit()
    elseif name == "Map Guide" then
        renderMapGuide()
    elseif name == "Safe Haven" then
        renderSafeHaven()
    end
end


-- Connect to the server-authorized admin channel. No local permission flag is trusted.
task.spawn(function()
    local remote = ReplicatedStorage:WaitForChild("AoiHubAdminEvent", 20)
    if not remote or not remote:IsA("RemoteEvent") then
        State.Admin.Checked = true
        State.Admin.Notice = State.Language == "th"
            and "ไม่พบ ServerScriptService/AoiHubAdmin.server.lua"
            or "AoiHubAdmin.server.lua is not installed in ServerScriptService."
        if State.ActiveTab == "Safe Haven" then
            renderTab("Safe Haven")
        end
        return
    end

    AdminRemote = remote
    AdminRemote.OnClientEvent:Connect(function(eventName, value, extra1, extra2)
        if eventName == "Access" then
            State.Admin.Checked = true
            State.Admin.Access = value == true
            if not State.Admin.Access then
                State.Admin.FlyEnabled = false
                State.Admin.ESPEnabled = false
                clearAdminESP()
            end
        elseif eventName == "Notice" then
            State.Admin.Notice = tostring(value or "")
        elseif eventName == "FlyState" then
            State.Admin.FlyEnabled = value == true
        elseif eventName == "Movement" then
            State.Admin.WalkSpeed = tonumber(value) or State.Admin.WalkSpeed
            State.Admin.JumpPower = tonumber(extra1) or State.Admin.JumpPower
            State.Admin.FlySpeed = tonumber(extra2) or State.Admin.FlySpeed
        end

        if State.ActiveTab == "Safe Haven" then
            renderTab("Safe Haven")
        end
    end)

    AdminRemote:FireServer("RequestAccess")
end)

Players.PlayerAdded:Connect(function()
    if State.ActiveTab == "Safe Haven" then
        task.delay(0.25, function()
            if State.ActiveTab == "Safe Haven" then renderTab("Safe Haven") end
        end)
    end
end)

LanguageButton.Activated:Connect(function()
    State.Language = State.Language == "th" and "en" or "th"
    LanguageButton.Text = State.Language == "th" and "✓ TH / EN" or "TH / ✓ EN"
    local versionLabel = VersionPill:FindFirstChildWhichIsA("TextLabel")
    if versionLabel then
        versionLabel.Text = (State.Language == "th" and "กำลังทำงาน · v" or "RUNNING · v") .. SCRIPT_VERSION
    end
    renderTab(State.ActiveTab)
end)

local transitionId = 0
local NORMAL_WINDOW_SIZE = UDim2.fromOffset(760, 490)
local NORMAL_SHADOW_SIZE = UDim2.fromOffset(774, 504)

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
        Main.Size = UDim2.fromOffset(732, 462)
        MainShadow.Position = UDim2.new(0.5, 0, 0.5, 20)
        MainShadow.Size = UDim2.fromOffset(746, 476)
        MainShadow.BackgroundTransparency = 0.78

        tween(Overlay, 0.22, { BackgroundTransparency = 0.62 })
        tween(MainShadow, 0.26, {
            Position = UDim2.new(0.5, 0, 0.5, 9),
            Size = NORMAL_SHADOW_SIZE,
            BackgroundTransparency = 0.62,
        })
        local openTween = tween(Main, 0.28, {
            Position = UDim2.fromScale(0.5, 0.5),
            Size = NORMAL_WINDOW_SIZE,
        })
        openTween.Completed:Wait()
        if thisTransition == transitionId then
            Main.Position = UDim2.fromScale(0.5, 0.5)
        end
    else
        -- Show the compact square launcher with a small spring-like pop as the window closes.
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
            BackgroundTransparency = 0.78,
        })
        local closeTween = tween(Main, 0.22, {
            Position = UDim2.new(0.5, 0, 0.5, 12),
            Size = UDim2.fromOffset(732, 462),
        })
        closeTween.Completed:Wait()
        if thisTransition == transitionId then
            Overlay.Visible = false
            Overlay.BackgroundTransparency = 0.62
            Main.Position = UDim2.fromScale(0.5, 0.5)
            Main.Size = NORMAL_WINDOW_SIZE
            MainShadow.Position = UDim2.new(0.5, 0, 0.5, 9)
            MainShadow.Size = NORMAL_SHADOW_SIZE
            MainShadow.BackgroundTransparency = 0.62
        end
    end
end

MinimizeButton.Activated:Connect(function()
    setOpen(false)
end)

CloseButton.Activated:Connect(function()
    -- Close the visible window only. Keep the ScreenGui and LocalScript alive.
    setOpen(false)
end)

-- Floating logo clicks are handled by the drag/release controller below.
-- Keeping only one input path prevents a drag from being mistaken for a click.

-- Floating logo: click to toggle, drag to move.
-- Mouse position is sampled every frame because the MouseButton1 InputObject
-- created by InputBegan does not continuously update Position in Roblox.
local logoPressInput = nil
local logoDragStart = nil
local logoLastPointer = nil
local DRAG_THRESHOLD = 5
local LOGO_SIZE = 42
local LOGO_DRAG_SIZE = 46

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
        -- Keep the compact square launcher centered under the cursor/touch while dragging.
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
        if target == MinimizeButton or target == CloseButton then return end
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
        local y = math.max(half.Y + 12, 58)
        y = math.min(y, math.max(half.Y, viewport.Y - half.Y))
        FloatingButton.AnchorPoint = Vector2.new(0.5, 0.5)
        FloatingButton.Position = UDim2.fromOffset(x, y)
    end
end

setOpen(true) -- Show the hub and keep the top-center logo visible from startup.
print("[Aoi Hub] v" .. SCRIPT_VERSION .. " loaded for " .. player.Name .. ". Running build is shown in the title bar. Live local calculations; no gameplay bot automation.")