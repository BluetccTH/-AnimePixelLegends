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
local SCRIPT_VERSION = "2.5.1"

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

local ThemeLight = {
    -- Cute anime pastel: airy blue, soft lavender and a little sakura pink.
    Background = Color3.fromRGB(241, 246, 255),
    Surface = Color3.fromRGB(255, 255, 255),
    SurfaceRaised = Color3.fromRGB(234, 241, 255),
    SurfaceHover = Color3.fromRGB(224, 234, 255),
    Border = Color3.fromRGB(202, 216, 243),
    Text = Color3.fromRGB(33, 47, 74),
    Muted = Color3.fromRGB(79, 94, 124),
    Accent = Color3.fromRGB(153, 176, 255),
    AccentSoft = Color3.fromRGB(105, 86, 170),
    Pink = Color3.fromRGB(247, 169, 205),
    Success = Color3.fromRGB(41, 124, 91),
    Warning = Color3.fromRGB(151, 91, 28),
    Danger = Color3.fromRGB(190, 68, 107),
}

local ThemeDark = {
    -- Deep navy surfaces with readable cool text and preserved anime accents.
    Background = Color3.fromRGB(17, 23, 39),
    Surface = Color3.fromRGB(25, 33, 53),
    SurfaceRaised = Color3.fromRGB(35, 45, 69),
    SurfaceHover = Color3.fromRGB(47, 59, 86),
    Border = Color3.fromRGB(66, 82, 116),
    Text = Color3.fromRGB(237, 243, 255),
    Muted = Color3.fromRGB(176, 190, 216),
    Accent = Color3.fromRGB(133, 160, 255),
    AccentSoft = Color3.fromRGB(190, 174, 255),
    Pink = Color3.fromRGB(246, 157, 206),
    Success = Color3.fromRGB(112, 218, 173),
    Warning = Color3.fromRGB(255, 198, 116),
    Danger = Color3.fromRGB(245, 130, 164),
}

local Theme = ThemeLight



local State = {
    ActiveTab = "Dashboard",
    IsOpen = false,
    Language = "th",
    ThemeMode = "light",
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
    BackgroundColor3 = Color3.fromRGB(105, 125, 176),
    BackgroundTransparency = 0.74,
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
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(237, 243, 255)),
    }),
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
        Color3.fromRGB(239, 244, 255),
        Color3.fromRGB(226, 235, 255)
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
addHeaderSparkle("✧", 361, 12, Theme.AccentSoft, 1.7, 0.52, 17)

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
    Position = UDim2.fromOffset(600, 14),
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

local ThemeButton = create("TextButton", Header, {
    Name = "ThemeSwitch",
    AutoButtonColor = false,
    BackgroundColor3 = Theme.SurfaceRaised,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(556, 14),
    Size = UDim2.fromOffset(36, 30),
    Text = "☾",
    TextColor3 = Theme.Text,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    ZIndex = 4,
})
addCorner(ThemeButton, 10)
addStroke(ThemeButton, Theme.Border, 0.28)
local ThemeScale = create("UIScale", ThemeButton, { Scale = 1 })
ThemeButton.MouseEnter:Connect(function()
    tween(ThemeScale, 0.14, { Scale = 1.07 })
    tween(ThemeButton, 0.14, { BackgroundColor3 = Theme.SurfaceHover })
end)
ThemeButton.MouseLeave:Connect(function()
    tween(ThemeScale, 0.16, { Scale = 1 })
    tween(ThemeButton, 0.16, { BackgroundColor3 = Theme.SurfaceRaised })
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
        Color3.fromRGB(246, 248, 255),
        Color3.fromRGB(234, 241, 255)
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
    Size = UDim2.new(1, -20, 0, 132),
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
        Color = State.ThemeMode == "dark"
            and ColorSequence.new(Theme.Surface, Theme.SurfaceRaised)
            or ColorSequence.new(
                Color3.fromRGB(255, 255, 255),
                Color3.fromRGB(246, 248, 255)
            ),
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



local function renderDashboard()
    local page = makePage("Dashboard", "A little helper for your Anime Pixel Legends journey.")

    local hero = makeCard(page, 150, 2)
    hero.BackgroundColor3 = Theme.SurfaceRaised
    local heroGradient = hero:FindFirstChildOfClass("UIGradient")
    if heroGradient then
        heroGradient.Color = State.ThemeMode == "dark"
            and ColorSequence.new(Theme.SurfaceRaised, Theme.Surface)
            or ColorSequence.new(
                Color3.fromRGB(233, 242, 255),
                Color3.fromRGB(246, 237, 255)
            )
    end

    addText(hero, "AOI'S LITTLE ASSISTANT  ♡", 9, Theme.Accent, Enum.Font.GothamBold, {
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
    addText(summaryCard, "SMART SUGGESTIONS", 10, Theme.AccentSoft, Enum.Font.GothamBold, {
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
            BackgroundColor3 = entry.Redeemed and Theme.Success or Theme.SurfaceHover,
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
            statusButton.BackgroundColor3 = entry.Redeemed and Theme.Success or Theme.SurfaceHover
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
    end
end

LanguageButton.Activated:Connect(function()
    State.Language = State.Language == "th" and "en" or "th"
    LanguageButton.Text = State.Language == "th" and "✓ TH / EN" or "TH / ✓ EN"
    local versionLabel = VersionPill:FindFirstChildWhichIsA("TextLabel")
    if versionLabel then
        versionLabel.Text = (State.Language == "th" and "กำลังทำงาน · v" or "RUNNING · v") .. SCRIPT_VERSION
    end
    renderTab(State.ActiveTab)
end)

local function applyTheme()
    local nextTheme = State.ThemeMode == "dark" and ThemeDark or ThemeLight
    local colorMap = {}

    for key, nextColor in pairs(nextTheme) do
        local previousColor = Theme[key]
        if previousColor then
            colorMap[previousColor] = nextColor
        end
    end

    for _, object in ipairs(ScreenGui:GetDescendants()) do
        if object:IsA("GuiObject") then
            local mapped = colorMap[object.BackgroundColor3]
            if mapped then
                object.BackgroundColor3 = mapped
            end
        end

        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            local mapped = colorMap[object.TextColor3]
            if mapped then
                object.TextColor3 = mapped
            end
        end

        if object:IsA("ImageLabel") or object:IsA("ImageButton") then
            local mapped = colorMap[object.ImageColor3]
            if mapped then
                object.ImageColor3 = mapped
            end
        end

        if object:IsA("ScrollingFrame") then
            local mapped = colorMap[object.ScrollBarImageColor3]
            if mapped then
                object.ScrollBarImageColor3 = mapped
            end
        end

        if object:IsA("UIStroke") then
            local mapped = colorMap[object.Color]
            if mapped then
                object.Color = mapped
            end
        end

        if object:IsA("UIGradient") then
            object.Color = State.ThemeMode == "dark"
                and ColorSequence.new(ThemeDark.Surface, ThemeDark.SurfaceRaised)
                or ColorSequence.new(
                    Color3.fromRGB(255, 255, 255),
                    Color3.fromRGB(246, 248, 255)
                )
        end
    end

    Theme = nextTheme

    if State.ThemeMode == "dark" then
        MainShadow.BackgroundColor3 = Color3.fromRGB(7, 11, 21)
        MainShadow.BackgroundTransparency = 0.42
        MainGradient.Color = ColorSequence.new(
            Color3.fromRGB(21, 28, 45),
            Color3.fromRGB(29, 38, 61)
        )
        HeaderGradient.Color = ColorSequence.new(
            Color3.fromRGB(34, 44, 68),
            Color3.fromRGB(27, 35, 55)
        )
        SidebarGradient.Color = ColorSequence.new(
            Color3.fromRGB(26, 34, 54),
            Color3.fromRGB(21, 28, 44)
        )
        ThemeButton.Text = "☼"
    else
        MainShadow.BackgroundColor3 = Color3.fromRGB(105, 125, 176)
        MainShadow.BackgroundTransparency = 0.74
        MainGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(237, 243, 255)),
        })
        HeaderGradient.Color = ColorSequence.new(
            Color3.fromRGB(239, 244, 255),
            Color3.fromRGB(226, 235, 255)
        )
        SidebarGradient.Color = ColorSequence.new(
            Color3.fromRGB(246, 248, 255),
            Color3.fromRGB(234, 241, 255)
        )
        ThemeButton.Text = "☾"
    end
end

ThemeButton.Activated:Connect(function()
    State.ThemeMode = State.ThemeMode == "light" and "dark" or "light"
    applyTheme()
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