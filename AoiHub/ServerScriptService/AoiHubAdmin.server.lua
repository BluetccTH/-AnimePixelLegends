--[[
    Aoi Hub Safe Haven — server-authorized admin tools
    Install this Script in ServerScriptService of an experience you own or manage.

    Security:
    - The server decides who is an admin. Client UI state is never trusted.
    - By default, only the experience creator (or group owner / rank 255) is authorized.
    - Additional trusted accounts can be added to ADMIN_USER_IDS below.
    - Every movement and teleport command is validated and rate-limited.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local REMOTE_NAME = "AoiHubAdminEvent"
local MIN_GROUP_RANK = 255

-- Optional trusted admins: [UserId] = true
-- Use numeric Roblox UserIds only. Do not put usernames here.
local ADMIN_USER_IDS = {
    -- [123456789] = true,
}

local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if remote and not remote:IsA("RemoteEvent") then
    remote:Destroy()
    remote = nil
end
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = REMOTE_NAME
    remote.Parent = ReplicatedStorage
end

local DEFAULT_WALK_SPEED = 16
local DEFAULT_JUMP_POWER = 50
local DEFAULT_FLY_SPEED = 60

local stateByPlayer = {}
local flightByPlayer = {}
local rateByPlayer = {}

local function isFiniteNumber(value)
    return typeof(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
end

local function isAuthorized(player)
    if ADMIN_USER_IDS[player.UserId] == true then
        return true
    end

    if game.CreatorType == Enum.CreatorType.User then
        return player.UserId == game.CreatorId
    end

    if game.CreatorType == Enum.CreatorType.Group then
        local ok, rank = pcall(function()
            return player:GetRankInGroup(game.CreatorId)
        end)
        return ok and rank >= MIN_GROUP_RANK
    end

    return false
end

local function getState(player)
    local state = stateByPlayer[player]
    if not state then
        state = {
            WalkSpeed = DEFAULT_WALK_SPEED,
            JumpPower = DEFAULT_JUMP_POWER,
            FlySpeed = DEFAULT_FLY_SPEED,
            Flying = false,
        }
        stateByPlayer[player] = state
    end
    return state
end

local function sendNotice(player, message)
    remote:FireClient(player, "Notice", message)
end

local function allowRate(player, command, interval)
    local now = os.clock()
    local playerRates = rateByPlayer[player]
    if not playerRates then
        playerRates = {}
        rateByPlayer[player] = playerRates
    end

    local previous = playerRates[command] or 0
    if now - previous < interval then
        return false
    end

    playerRates[command] = now
    return true
end

local function getCharacterParts(player)
    local character = player.Character
    if not character then
        return nil, nil, nil
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then
        return character, nil, nil
    end

    return character, humanoid, root
end

local function applyMovement(player)
    local state = getState(player)
    local _, humanoid = getCharacterParts(player)
    if not humanoid then
        return false
    end

    humanoid.WalkSpeed = state.WalkSpeed
    humanoid.UseJumpPower = true
    humanoid.JumpPower = state.JumpPower
    return true
end

local function stopFlight(player)
    local flight = flightByPlayer[player]
    if flight then
        if flight.LinearVelocity then
            flight.LinearVelocity:Destroy()
        end
        if flight.VectorForce then
            flight.VectorForce:Destroy()
        end
        if flight.Attachment then
            flight.Attachment:Destroy()
        end
        if flight.Root and flight.Root.Parent then
            pcall(function()
                flight.Root:SetNetworkOwnershipAuto()
            end)
        end
        flightByPlayer[player] = nil
    end
end

local function startFlight(player)
    local character, humanoid, root = getCharacterParts(player)
    if not character or not humanoid or not root then
        return false
    end

    stopFlight(player)

    local attachment = Instance.new("Attachment")
    attachment.Name = "AoiAdminFlightAttachment"
    attachment.Parent = root

    local vectorForce = Instance.new("VectorForce")
    vectorForce.Name = "AoiAdminAntiGravity"
    vectorForce.Attachment0 = attachment
    vectorForce.RelativeTo = Enum.ActuatorRelativeTo.World
    vectorForce.ApplyAtCenterOfMass = true
    vectorForce.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
    vectorForce.Parent = root

    local linearVelocity = Instance.new("LinearVelocity")
    linearVelocity.Name = "AoiAdminFlightVelocity"
    linearVelocity.Attachment0 = attachment
    linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    linearVelocity.VectorVelocity = Vector3.zero
    linearVelocity.MaxForce = math.max(100000, root.AssemblyMass * workspace.Gravity * 30)
    linearVelocity.Parent = root

    pcall(function()
        root:SetNetworkOwner(nil)
    end)

    flightByPlayer[player] = {
        Character = character,
        Root = root,
        Attachment = attachment,
        VectorForce = vectorForce,
        LinearVelocity = linearVelocity,
    }

    return true
end

local function handleCharacter(player, character)
    local state = getState(player)
    stopFlight(player)

    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 10)
        local root = character:WaitForChild("HumanoidRootPart", 10)
        if not humanoid or not root or player.Character ~= character then
            return
        end

        humanoid.WalkSpeed = state.WalkSpeed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = state.JumpPower

        if state.Flying and isAuthorized(player) then
            startFlight(player)
        end
    end)
end

local function onPlayerAdded(player)
    getState(player)
    player.CharacterAdded:Connect(function(character)
        handleCharacter(player, character)
    end)
    if player.Character then
        handleCharacter(player, player.Character)
    end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
    onPlayerAdded(player)
end

Players.PlayerRemoving:Connect(function(player)
    stopFlight(player)
    stateByPlayer[player] = nil
    rateByPlayer[player] = nil
end)

remote.OnServerEvent:Connect(function(player, command, arg1, arg2, arg3)
    if typeof(command) ~= "string" then
        return
    end

    if command == "RequestAccess" then
        local allowed = isAuthorized(player)
        remote:FireClient(player, "Access", allowed)
        if allowed then
            local state = getState(player)
            remote:FireClient(player, "Movement", state.WalkSpeed, state.JumpPower, state.FlySpeed)
            remote:FireClient(player, "FlyState", state.Flying)
        end
        return
    end

    -- Never trust the LocalScript's Access flag. Validate every server request.
    if not isAuthorized(player) then
        remote:FireClient(player, "Access", false)
        sendNotice(player, "Unauthorized: server-side admin permission required.")
        return
    end

    if command == "FlyMove" then
        if not allowRate(player, "FlyMove", 0.055) then
            return
        end
        local state = getState(player)
        local flight = flightByPlayer[player]
        if not state.Flying or not flight or flight.Character ~= player.Character then
            return
        end
        if typeof(arg1) ~= "Vector3" then
            return
        end

        local magnitude = arg1.Magnitude
        if not isFiniteNumber(magnitude) or magnitude > 1.25 then
            return
        end

        if magnitude < 0.01 then
            flight.LinearVelocity.VectorVelocity = Vector3.zero
        else
            flight.LinearVelocity.VectorVelocity = arg1.Unit * math.clamp(state.FlySpeed, 20, 120)
        end
        return
    end

    if not allowRate(player, command, 0.25) then
        return
    end

    if command == "SetMovement" then
        if not isFiniteNumber(arg1) or not isFiniteNumber(arg2) or not isFiniteNumber(arg3) then
            sendNotice(player, "Invalid movement values.")
            return
        end
        if arg1 < 16 or arg1 > 100 or arg2 < 50 or arg2 > 150 or arg3 < 20 or arg3 > 120 then
            sendNotice(player, "Movement values are outside the allowed limits.")
            return
        end

        local state = getState(player)
        state.WalkSpeed = math.floor(arg1)
        state.JumpPower = math.floor(arg2)
        state.FlySpeed = math.floor(arg3)
        applyMovement(player)
        remote:FireClient(player, "Movement", state.WalkSpeed, state.JumpPower, state.FlySpeed)
        sendNotice(player, "Movement settings applied.")
        return
    end

    if command == "SetFly" then
        if typeof(arg1) ~= "boolean" then
            return
        end
        local state = getState(player)
        if arg1 then
            if not startFlight(player) then
                remote:FireClient(player, "FlyState", false)
                sendNotice(player, "Your character is not ready for flight.")
                return
            end
            state.Flying = true
        else
            state.Flying = false
            stopFlight(player)
        end
        remote:FireClient(player, "FlyState", state.Flying)
        sendNotice(player, state.Flying and "Flight enabled. WASD / Space / Ctrl." or "Flight disabled.")
        return
    end

    if command == "TeleportTo" then
        if not isFiniteNumber(arg1) or arg1 <= 0 then
            return
        end
        local targetUserId = math.floor(arg1)
        local target = Players:GetPlayerByUserId(targetUserId)
        if not target or target == player then
            sendNotice(player, "That player is no longer available.")
            return
        end

        local _, _, ownRoot = getCharacterParts(player)
        local _, _, targetRoot = getCharacterParts(target)
        if not ownRoot or not targetRoot then
            sendNotice(player, "A character is not ready for teleport.")
            return
        end

        stopFlight(player)
        getState(player).Flying = false
        ownRoot.CFrame = targetRoot.CFrame * CFrame.new(4, 0, 0)
        ownRoot.AssemblyLinearVelocity = Vector3.zero
        remote:FireClient(player, "FlyState", false)
        sendNotice(player, "Teleported near " .. target.DisplayName .. ".")
        return
    end
end)
