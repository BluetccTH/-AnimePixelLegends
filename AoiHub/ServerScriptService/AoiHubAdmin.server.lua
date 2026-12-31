--[[
    AOI HUB — SAFE HAVEN ONLY
    Install this Script in ServerScriptService of an experience you own/manage.

    ACCESS_MODE:
      "ALL_PLAYERS"  = every player in THIS experience can use Safe Haven.
      "CREATOR_ONLY" = only the experience creator / group owner (rank 255).

    This is not a permission bypass. The experience owner must install and
    configure this server script. It cannot grant access inside another game.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ACCESS_MODE = "ALL_PLAYERS" -- "ALL_PLAYERS" or "CREATOR_ONLY"
local MIN_GROUP_RANK = 255
local REMOTE_NAME = "AoiHubAdminEvent"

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

local MIN_WALK_SPEED, MAX_WALK_SPEED = 16, 100
local MIN_JUMP_POWER, MAX_JUMP_POWER = 50, 150
local MIN_FLY_SPEED, MAX_FLY_SPEED = 20, 120

local DEFAULT_WALK_SPEED = 32
local DEFAULT_JUMP_POWER = 70
local DEFAULT_FLY_SPEED = 60

local stateByPlayer = {}
local flightByPlayer = {}
local rateByPlayer = {}

local function finiteNumber(value)
    return typeof(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
end

local function isAuthorized(player)
    if ACCESS_MODE == "ALL_PLAYERS" then
        return true
    end

    if game.CreatorType == Enum.CreatorType.User then
        return player.UserId == game.CreatorId
    elseif game.CreatorType == Enum.CreatorType.Group then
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

local function notify(player, message)
    remote:FireClient(player, "Notice", message)
end

local function rateAllowed(player, action, interval)
    local now = os.clock()
    local playerRates = rateByPlayer[player]
    if not playerRates then
        playerRates = {}
        rateByPlayer[player] = playerRates
    end
    if now - (playerRates[action] or 0) < interval then
        return false
    end
    playerRates[action] = now
    return true
end

local function getCharacter(player)
    local character = player.Character
    if not character then return nil, nil, nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then
        return character, nil, nil
    end
    return character, humanoid, root
end

local function applyMovement(player)
    local state = getState(player)
    local _, humanoid = getCharacter(player)
    if not humanoid then return false end
    humanoid.WalkSpeed = state.WalkSpeed
    humanoid.UseJumpPower = true
    humanoid.JumpPower = state.JumpPower
    return true
end

local function stopFlight(player)
    local flight = flightByPlayer[player]
    if not flight then return end

    if flight.LinearVelocity then flight.LinearVelocity:Destroy() end
    if flight.VectorForce then flight.VectorForce:Destroy() end
    if flight.Attachment then flight.Attachment:Destroy() end

    if flight.Root and flight.Root.Parent then
        pcall(function()
            flight.Root:SetNetworkOwnershipAuto()
        end)
    end

    flightByPlayer[player] = nil
end

local function startFlight(player)
    local character, humanoid, root = getCharacter(player)
    if not character or not humanoid or not root then
        return false
    end

    stopFlight(player)

    local attachment = Instance.new("Attachment")
    attachment.Name = "AoiSafeHavenFlightAttachment"
    attachment.Parent = root

    local antiGravity = Instance.new("VectorForce")
    antiGravity.Name = "AoiSafeHavenAntiGravity"
    antiGravity.Attachment0 = attachment
    antiGravity.RelativeTo = Enum.ActuatorRelativeTo.World
    antiGravity.ApplyAtCenterOfMass = true
    antiGravity.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
    antiGravity.Parent = root

    local velocity = Instance.new("LinearVelocity")
    velocity.Name = "AoiSafeHavenFlightVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    velocity.VectorVelocity = Vector3.zero
    velocity.MaxForce = math.max(100000, root.AssemblyMass * workspace.Gravity * 30)
    velocity.Parent = root

    pcall(function()
        root:SetNetworkOwner(nil)
    end)

    flightByPlayer[player] = {
        Character = character,
        Root = root,
        Attachment = attachment,
        VectorForce = antiGravity,
        LinearVelocity = velocity,
    }
    return true
end

local function onCharacterAdded(player, character)
    stopFlight(player)
    if not isAuthorized(player) then
        return
    end
    local state = getState(player)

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
            if not startFlight(player) then
                state.Flying = false
                remote:FireClient(player, "FlyState", false)
            end
        end
    end)
end

local function registerPlayer(player)
    getState(player)
    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character)
    end)
    if player.Character then
        onCharacterAdded(player, player.Character)
    end
end

Players.PlayerAdded:Connect(registerPlayer)
for _, player in ipairs(Players:GetPlayers()) do
    registerPlayer(player)
end

Players.PlayerRemoving:Connect(function(player)
    stopFlight(player)
    stateByPlayer[player] = nil
    rateByPlayer[player] = nil
end)

remote.OnServerEvent:Connect(function(player, command, arg1, arg2, arg3)
    if typeof(command) ~= "string" then return end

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

    -- Every gameplay action is checked on the server, not trusted from the client.
    if not isAuthorized(player) then
        remote:FireClient(player, "Access", false)
        notify(player, "Access denied by this experience's server settings.")
        return
    end

    if command == "FlyMove" then
        if not rateAllowed(player, "FlyMove", 0.055) then return end

        local state = getState(player)
        local flight = flightByPlayer[player]
        if not state.Flying or not flight or flight.Character ~= player.Character then
            return
        end
        if typeof(arg1) ~= "Vector3" then return end

        local magnitude = arg1.Magnitude
        if not finiteNumber(magnitude) or magnitude > 1.25 then return end
        if magnitude < 0.01 then
            flight.LinearVelocity.VectorVelocity = Vector3.zero
        else
            flight.LinearVelocity.VectorVelocity = arg1.Unit * math.clamp(state.FlySpeed, MIN_FLY_SPEED, MAX_FLY_SPEED)
        end
        return
    end

    if not rateAllowed(player, command, 0.25) then return end

    if command == "SetMovement" then
        if not finiteNumber(arg1) or not finiteNumber(arg2) or not finiteNumber(arg3) then
            notify(player, "Invalid movement values.")
            return
        end

        if arg1 < MIN_WALK_SPEED or arg1 > MAX_WALK_SPEED
            or arg2 < MIN_JUMP_POWER or arg2 > MAX_JUMP_POWER
            or arg3 < MIN_FLY_SPEED or arg3 > MAX_FLY_SPEED then
            notify(player, "Movement values are outside the allowed limits.")
            return
        end

        local state = getState(player)
        state.WalkSpeed = math.floor(arg1)
        state.JumpPower = math.floor(arg2)
        state.FlySpeed = math.floor(arg3)
        applyMovement(player)

        remote:FireClient(player, "Movement", state.WalkSpeed, state.JumpPower, state.FlySpeed)
        notify(player, "Movement settings applied.")
        return
    end

    if command == "SetFly" then
        if typeof(arg1) ~= "boolean" then return end

        local state = getState(player)
        if arg1 then
            if not startFlight(player) then
                remote:FireClient(player, "FlyState", false)
                notify(player, "Character is not ready for flight.")
                return
            end
            state.Flying = true
        else
            state.Flying = false
            stopFlight(player)
        end

        remote:FireClient(player, "FlyState", state.Flying)
        notify(player, state.Flying and "Flight enabled." or "Flight disabled.")
        return
    end

    if command == "TeleportTo" then
        if not finiteNumber(arg1) or arg1 <= 0 then return end
        local target = Players:GetPlayerByUserId(math.floor(arg1))
        if not target or target == player then
            notify(player, "Selected player is no longer available.")
            return
        end

        local _, _, ownRoot = getCharacter(player)
        local _, _, targetRoot = getCharacter(target)
        if not ownRoot or not targetRoot then
            notify(player, "A character is not ready for teleport.")
            return
        end

        stopFlight(player)
        getState(player).Flying = false
        ownRoot.CFrame = targetRoot.CFrame * CFrame.new(4, 0, 0)
        ownRoot.AssemblyLinearVelocity = Vector3.zero
        remote:FireClient(player, "FlyState", false)
        notify(player, "Teleported near " .. target.DisplayName .. ".")
        return
    end
end)
