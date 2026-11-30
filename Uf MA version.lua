
-- MA LOGO GOD MODE X
-- ServerScriptService > MALogoServer

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local remote = ReplicatedStorage:FindFirstChild("MALogoRemote")
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "MALogoRemote"
    remote.Parent = ReplicatedStorage
end

local ball = workspace:WaitForChild("Football")
local homeZone = workspace:WaitForChild("HomeEndZone")
local awayZone = workspace:WaitForChild("AwayEndZone")

local scores = {Home = 0, Away = 0}
local holder = nil
local lastScore = 0
local lastThrow = {}

local function getCharacter(player)
    return player.Character
end

local function getRoot(player)
    local character = getCharacter(player)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid(player)
    local character = getCharacter(player)
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function setPossession(player)
    if not player or not player.Parent then return end

    local root = getRoot(player)
    local character = getCharacter(player)
    if not root or not character then return end

    if holder then
        holder:SetAttribute("HasBall", false)
    end

    for _, object in ipairs(ball:GetChildren()) do
        if object:IsA("WeldConstraint") then
            object:Destroy()
        end
    end

    ball.Anchored = false
    ball.CanCollide = false
    ball.AssemblyLinearVelocity = Vector3.zero
    ball.AssemblyAngularVelocity = Vector3.zero
    ball.CFrame = root.CFrame * CFrame.new(0, 0, -2)

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = ball
    weld.Part1 = root
    weld.Parent = ball

    holder = player
    player:SetAttribute("HasBall", true)
    remote:FireAllClients("Possession", player.Name)
end

local function releaseBall(player, velocity)
    if holder ~= player then return end

    for _, object in ipairs(ball:GetChildren()) do
        if object:IsA("WeldConstraint") then
            object:Destroy()
        end
    end

    player:SetAttribute("HasBall", false)
    holder = nil
    ball.CanCollide = true
    ball.CFrame = ball.CFrame
    ball.AssemblyLinearVelocity = velocity
    remote:FireAllClients("Possession", "")
end

local function nearestTeammate(player)
    local root = getRoot(player)
    if not root or not player.Team then return nil end

    local bestPlayer = nil
    local bestDistance = math.huge

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and other.Team == player.Team then
            local otherRoot = getRoot(other)
            if otherRoot then
                local distance = (otherRoot.Position - root.Position).Magnitude
                if distance < bestDistance then
                    bestDistance = distance
                    bestPlayer = other
                end
            end
        end
    end

    return bestPlayer
end

local function throwToTeammate(player)
    if holder ~= player then return end

    local root = getRoot(player)
    if not root then return end

    local teammate = nearestTeammate(player)
    local targetRoot = teammate and getRoot(teammate)

    if not targetRoot then return end

    local direction = (targetRoot.Position + Vector3.new(0, 2, 0) - ball.Position).Unit
    releaseBall(player, direction * 95 + Vector3.new(0, 18, 0))
end

-- Player settings
Players.PlayerAdded:Connect(function(player)
    player:SetAttribute("AutoCatch", false)
    player:SetAttribute("AntiTackle", false)
    player:SetAttribute("AutoJump", false)
    player:SetAttribute("StickyBoost", false)
    player:SetAttribute("SuperSpeed", false)
    player:SetAttribute("AutoQB", false)
    player:SetAttribute("HasBall", false)
    player:SetAttribute("SpeedValue", 24)
end)

Players.PlayerRemoving:Connect(function(player)
    if holder == player then
        holder = nil
        ball.CanCollide = true
        ball.AssemblyLinearVelocity = Vector3.zero
    end
end)

-- Client requests are checked by the server
remote.OnServerEvent:Connect(function(player, action, value)
    if action == "Toggle" then
        local allowed = {
            AutoCatch = true,
            AntiTackle = true,
            AutoJump = true,
            StickyBoost = true,
            SuperSpeed = true,
            AutoQB = true
        }

        if allowed[value] then
            player:SetAttribute(value, not player:GetAttribute(value))

            if value == "SuperSpeed" then
                local humanoid = getHumanoid(player)
                if humanoid then
                    humanoid.WalkSpeed = player:GetAttribute(value)
                        and player:GetAttribute("SpeedValue") or 16
                end
            end
        end

    elseif action == "Speed" then
        if typeof(value) == "number" then
            local speed = math.clamp(value, 16, 32)
            player:SetAttribute("SpeedValue", speed)

            if player:GetAttribute("SuperSpeed") then
                local humanoid = getHumanoid(player)
                if humanoid then humanoid.WalkSpeed = speed end
            end
        end

    elseif action == "Catch" then
        local root = getRoot(player)
        if root and (ball.Position - root.Position).Magnitude <= 10 then
            setPossession(player)
        end

    elseif action == "Throw" then
        local now = os.clock()
        if now - (lastThrow[player] or 0) < 1 then return end
        lastThrow[player] = now
        throwToTeammate(player)

    elseif action == "Boost" then
        if not player:GetAttribute("StickyBoost") then return end

        local root = getRoot(player)
        if not root then return end

        local nearby = false
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player then
                local otherRoot = getRoot(other)
                if otherRoot and (otherRoot.Position - root.Position).Magnitude <= 5 then
                    nearby = true
                    break
                end
            end
        end

        if nearby then
            root.AssemblyLinearVelocity =
                Vector3.new(root.AssemblyLinearVelocity.X, 75,
                root.AssemblyLinearVelocity.Z)
        end
    end
end)

-- Auto catch and automatic QB throwing
local catchTimer = 0
RunService.Heartbeat:Connect(function(dt)
    catchTimer += dt

    if catchTimer < 0.12 then return end
    catchTimer = 0

    if not holder then
        for _, player in ipairs(Players:GetPlayers()) do
            if player:GetAttribute("AutoCatch") then
                local root = getRoot(player)
                if root and (ball.Position - root.Position).Magnitude <= 7 then
                    if ball.AssemblyLinearVelocity.Magnitude > 3 then
                        setPossession(player)
                        break
                    end
                end
            end
        end
    end

    if holder and holder:GetAttribute("AutoQB") then
        throwToTeammate(holder)
    end
end)

-- Touchdown scoring
local function scoreTouchdown(player, zone)
    if holder ~= player then return end
    if os.clock() - lastScore < 2 then return end

    local teamName = player.Team and player.Team.Name
    if teamName == "Home" and zone == awayZone then
        scores.Home += 6
    elseif teamName == "Away" and zone == homeZone then
        scores.Away += 6
    else
        return
    end

    lastScore = os.clock()
    player:SetAttribute("HasBall", false)
    holder = nil

    remote:FireAllClients("Score", scores.Home, scores.Away, player.Name)

    for _, object in ipairs(ball:GetChildren()) do
        if object:IsA("WeldConstraint") then
            object:Destroy()
        end
    end

    ball.AssemblyLinearVelocity = Vector3.zero
    ball.AssemblyAngularVelocity = Vector3.zero
    ball.CanCollide = true
    ball.CFrame = workspace.SpawnLocation
        and workspace.SpawnLocation.CFrame + Vector3.new(0, 4, 0)
        or CFrame.new(0, 8, 0)
end

local function connectZone(zone)
    zone.Touched:Connect(function(hit)
        local character = hit:FindFirstAncestorOfClass("Model")
        local player = character and Players:GetPlayerFromCharacter(character)
        if player then
            scoreTouchdown(player, zone)
        end
    end)
end

connectZone(homeZone)
connectZone(awayZone)

print("MA LOGO GOD MODE X server loaded!")
if targetPlayer:GetAttribute("AntiTackle") then
    return -- Tackle is blocked
endlocal function throwToTeammate(player)
    if holder ~= player then return end

    local now = os.clock()
    if now - (lastThrow[player] or 0) < 2 then
        return
    end
    lastThrow[player] = now

    local root = getRoot(player)
    if not root then return end

    local teammate = nearestTeammate(player)
    local targetRoot = teammate and getRoot(teammate)
    if not targetRoot then return end

    local direction =
        (targetRoot.Position + Vector3.new(0, 2, 0) - ball.Position).Unit

    releaseBall(player, direction * 95 + Vector3.new(0, 18, 0))
endelseif action == "Throw" then
    throwToTeammate(player)
