--[[
    AOI HUB — SERVER CONTROLLER
    Version: 3.1.0

    Install as a Script in ServerScriptService.
    Pair with AoiHub.client.lua in StarterPlayer > StarterPlayerScripts.

    This controller is intended for an experience you own or administer.
    By default, only the experience creator and listed UserIds are authorized.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local REMOTE_NAME = "AoiHubAdminEvent"

local CONFIG = {
    -- Keep false for production. Set true only when every player in YOUR
    -- experience should be allowed to use these developer tools.
    ALLOW_ALL_PLAYERS = false,

    -- The creator of a user-owned experience is allowed by default.
    ALLOW_GAME_CREATOR = true,

    -- Add trusted testers/admins like [123456789] = true.
    -- For group-owned experiences, add the individual admin UserIds here.
    ALLOWED_USER_IDS = {},

    TELEPORT_COOLDOWN = 1.25,
    MOVEMENT_COOLDOWN = 0.15,
    FLY_TOGGLE_COOLDOWN = 0.15,
    FLY_MOVE_COOLDOWN = 0.035,
}

local function getRemote()
    local existing = ReplicatedStorage:FindFirstChild(REMOTE_NAME)

    if existing and not existing:IsA("RemoteEvent") then
        existing:Destroy()
        existing = nil
    end

    if not existing then
        existing = Instance.new("RemoteEvent")
        existing.Name = REMOTE_NAME
        existing.Parent = ReplicatedStorage
    end

    return existing
end

local AdminRemote = getRemote()
local PlayerStates = {}

local function finiteNumber(value)
    return typeof(value) == "number"
        and value == value
        and math.abs(value) < math.huge
end

local function finiteVector3(value)
    return typeof(value) == "Vector3"
        and finiteNumber(value.X)
        and finiteNumber(value.Y)
        and finiteNumber(value.Z)
end

local function isAuthorized(player)
    if CONFIG.ALLOW_ALL_PLAYERS then
        return true
    end

    if CONFIG.ALLOWED_USER_IDS[player.UserId] == true then
        return true
    end

    if CONFIG.ALLOW_GAME_CREATOR
        and game.CreatorType == Enum.CreatorType.User
        and game.CreatorId == player.UserId then
        return true
    end

    return false
end

local function getState(player)
    return PlayerStates[player]
end

local function getCharacterParts(player)
    local character = player.Character
    if not character then
        return nil, nil
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return humanoid, root
end

local function sendNotice(player, message)
    if player and player.Parent == Players then
        AdminRemote:FireClient(player, "Notice", message)
    end
end

local function applyMovement(player)
    local state = getState(player)
    if not state or not isAuthorized(player) then
        return
    end

    local humanoid = getCharacterParts(player)
    if not humanoid then
        return
    end

    humanoid.UseJumpPower = true
    humanoid.WalkSpeed = state.WalkSpeed
    humanoid.JumpPower = state.JumpPower
end

local function stopFly(player, suppressStateEvent)
    local state = getState(player)
    if not state then
        return
    end

    if state.FlyMover then
        state.FlyMover:Destroy()
        state.FlyMover = nil
    end

    if state.FlyAttachment then
        state.FlyAttachment:Destroy()
        state.FlyAttachment = nil
    end

    if state.FlyRoot and state.FlyRoot.Parent then
        pcall(function()
            state.FlyRoot:SetNetworkOwnershipAuto()
        end)
    end

    state.FlyRoot = nil
    state.Flying = false
    state.FlyDirection = Vector3.zero

    if not suppressStateEvent and player and player.Parent == Players then
        AdminRemote:FireClient(player, "FlyState", false)
    end
end

local function startFly(player)
    local state = getState(player)
    if not state or not isAuthorized(player) then
        return false, "ไม่มีสิทธิ์ใช้ระบบบิน"
    end

    local _, root = getCharacterParts(player)
    if not root then
        return false, "ไม่พบตัวละคร กรุณาลองใหม่อีกครั้ง"
    end

    stopFly(player, true)

    local attachment = Instance.new("Attachment")
    attachment.Name = "AoiHubFlyAttachment"
    attachment.Parent = root

    local mover = Instance.new("LinearVelocity")
    mover.Name = "AoiHubFlyVelocity"
    mover.Attachment0 = attachment
    mover.RelativeTo = Enum.ActuatorRelativeTo.World
    mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    mover.ForceLimitsEnabled = false
    mover.VectorVelocity = Vector3.zero
    mover.Parent = root

    state.FlyRoot = root
    state.FlyAttachment = attachment
    state.FlyMover = mover
    state.FlyDirection = Vector3.zero
    state.Flying = true

    -- Keep flight authority on the server while the constraint is active.
    pcall(function()
        root:SetNetworkOwner(nil)
    end)

    AdminRemote:FireClient(player, "FlyState", true)
    return true
end

local function allowAction(state, actionName, cooldown)
    local now = os.clock()
    local previous = state.LastAction[actionName] or 0

    if previous > 0 and now - previous < cooldown then
        return false
    end

    state.LastAction[actionName] = now
    return true
end

local function sendAccessState(player)
    local allowed = isAuthorized(player)
    local state = getState(player)

    AdminRemote:FireClient(player, "Access", allowed)

    if allowed and state then
        AdminRemote:FireClient(
            player,
            "Movement",
            state.WalkSpeed,
            state.JumpPower,
            state.FlySpeed
        )
        sendNotice(player, "Aoi Hub พร้อมใช้งาน")
    else
        sendNotice(player, "บัญชีนี้ยังไม่ได้รับอนุญาตใน Experience นี้")
    end
end

local function setupPlayer(player)
    PlayerStates[player] = {
        WalkSpeed = 32,
        JumpPower = 70,
        FlySpeed = 60,
        Flying = false,
        FlyDirection = Vector3.zero,
        FlyMover = nil,
        FlyAttachment = nil,
        FlyRoot = nil,
        LastAction = {},
    }

    player.CharacterAdded:Connect(function(character)
        stopFly(player)

        task.spawn(function()
            character:WaitForChild("Humanoid", 10)
            if player.Character == character and isAuthorized(player) then
                applyMovement(player)
            end
        end)
    end)

    if player.Character then
        local character = player.Character
        task.spawn(function()
            character:WaitForChild("Humanoid", 10)
            if player.Character == character and isAuthorized(player) then
                applyMovement(player)
            end
        end)
    end
end

local function handleMovement(player, walkValue, jumpValue, flyValue)
    local state = getState(player)
    if not state then
        return
    end

    if not finiteNumber(walkValue)
        or not finiteNumber(jumpValue)
        or not finiteNumber(flyValue) then
        sendNotice(player, "ค่าความเร็วไม่ถูกต้อง")
        return
    end

    state.WalkSpeed = math.clamp(math.floor(walkValue), 16, 100)
    state.JumpPower = math.clamp(math.floor(jumpValue), 50, 150)
    state.FlySpeed = math.clamp(math.floor(flyValue), 20, 120)

    applyMovement(player)

    if state.FlyMover then
        state.FlyMover.VectorVelocity = state.FlyDirection * state.FlySpeed
    end

    AdminRemote:FireClient(
        player,
        "Movement",
        state.WalkSpeed,
        state.JumpPower,
        state.FlySpeed
    )
end

local function handleFlyMove(player, direction)
    local state = getState(player)
    if not state or not state.Flying or not state.FlyMover then
        return
    end

    if not finiteVector3(direction) then
        return
    end

    local magnitude = direction.Magnitude
    if magnitude > 1.1 then
        return
    end

    if magnitude > 1 then
        direction = direction.Unit
    end

    state.FlyDirection = direction
    state.FlyMover.VectorVelocity = direction * state.FlySpeed
end

local function handleTeleport(player, targetUserId)
    if not finiteNumber(targetUserId) then
        return
    end

    targetUserId = math.floor(targetUserId)
    local target = Players:GetPlayerByUserId(targetUserId)

    if not target or target == player or target.Parent ~= Players then
        sendNotice(player, "ไม่พบผู้เล่นเป้าหมาย")
        return
    end

    local _, myRoot = getCharacterParts(player)
    local _, targetRoot = getCharacterParts(target)

    if not myRoot or not targetRoot then
        sendNotice(player, "ผู้เล่นยังไม่มีตัวละครที่พร้อมวาร์ป")
        return
    end

    local destination = targetRoot.Position
        + targetRoot.CFrame.RightVector * 4
        + Vector3.new(0, 2.5, 0)

    myRoot.CFrame = CFrame.lookAt(destination, targetRoot.Position)
end

AdminRemote.OnServerEvent:Connect(function(player, actionName, value, extra1, extra2)
    if typeof(actionName) ~= "string" then
        return
    end

    local state = getState(player)
    if not state then
        return
    end

    if actionName == "RequestAccess" then
        sendAccessState(player)
        return
    end

    if not isAuthorized(player) then
        AdminRemote:FireClient(player, "Access", false)
        sendNotice(player, "คำสั่งนี้ใช้ได้เฉพาะบัญชีที่ได้รับอนุญาต")
        return
    end

    if actionName == "SetMovement" then
        if not allowAction(state, actionName, CONFIG.MOVEMENT_COOLDOWN) then
            return
        end
        handleMovement(player, value, extra1, extra2)

    elseif actionName == "SetFly" then
        if not allowAction(state, actionName, CONFIG.FLY_TOGGLE_COOLDOWN) then
            return
        end

        if typeof(value) ~= "boolean" then
            return
        end

        if value then
            local success, reason = startFly(player)
            if not success then
                sendNotice(player, reason or "เปิดระบบบินไม่สำเร็จ")
            end
        else
            stopFly(player)
        end

    elseif actionName == "FlyMove" then
        if not allowAction(state, actionName, CONFIG.FLY_MOVE_COOLDOWN) then
            return
        end
        handleFlyMove(player, value)

    elseif actionName == "TeleportTo" then
        if not allowAction(state, actionName, CONFIG.TELEPORT_COOLDOWN) then
            sendNotice(player, "กรุณารอสักครู่ก่อนวาร์ปอีกครั้ง")
            return
        end
        handleTeleport(player, value)
    end
end)

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
    stopFly(player, true)
    PlayerStates[player] = nil
end)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

print("[Aoi Hub] Server controller v3.1.0 ready.")
