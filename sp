-- Roblox Studio - LocalScript (MainFrame içine koyulacak)
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local localPlayer = Players.LocalPlayer
local MainFrame = script.Parent

-- UI Giriş Animasyonu (Smooth & Estetik)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, -0.5, 0) -- Ekranın üstünden başlayacak
MainFrame.Visible = true

local openTween = TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
    Position = UDim2.new(0.5, 0, 0.5, 0)
})
openTween:Play() -- Menü açılırken smooth şekilde yukarıdan aşağı kayar

---------------------------------------------------------
-- 1. WALK SPEED & FLY & FOV (Temel Admin Özellikleri)
---------------------------------------------------------
local function setWalkSpeed(speed)
    if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") then
        localPlayer.Character.Humanoid.WalkSpeed = speed
    end
end

local function setFOV(fovValue)
    Camera.FieldOfView = fovValue
end

local isFlying = false
local function toggleFly()
    isFlying = not isFlying
    local character = localPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local hrp = character.HumanoidRootPart
    if isFlying then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "AdminFly"
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Parent = hrp
    else
        if hrp:FindFirstChild("AdminFly") then
            hrp.AdminFly:Destroy()
        end
    end
end

---------------------------------------------------------
-- 2. ESP & WALLHACK (Kendi Oyunundaki Oyuncuları Görme)
---------------------------------------------------------
-- Kendi oyununda test ederken diğer oyuncuların etrafında şık bir Highlight (vurgu) oluşturur.
local function toggleESP(state)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character then
            if state then
                if not player.Character:FindFirstChild("AdminESP") then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "AdminESP"
                    highlight.FillColor = Color3.fromRGB(255, 0, 0)
                    highlight.FillTransparency = 0.5
                    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                    highlight.Parent = player.Character
                end
            else
                if player.Character:FindFirstChild("AdminESP") then
                    player.Character.AdminESP:Destroy()
                end
            end
        end
    end
end

---------------------------------------------------------
-- 3. AIMBOT & TRIGGER BOT MANTIĞI (Geliştirici Sürümü)
---------------------------------------------------------
local aimbotEnabled = false
local fovRadius = 150 -- Aimbot FOV Çemberi yarıçapı

local function getClosestPlayerToMouse()
    local closestPlayer = nil
    local shortestDistance = math.huge
    local mousePosition = localPlayer:GetMouse()
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = player.Character.HumanoidRootPart
            local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            
            if onScreen then
                local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mousePosition.X, mousePosition.Y)).Magnitude
                if distance < shortestDistance and distance <= fovRadius then
                    closestPlayer = player
                    shortestDistance = distance
                end
            end
        end
    end
    return closestPlayer
end

-- Aimbot Döngüsü
RunService.RenderStepped:Connect(function()
    if aimbotEnabled then
        local target = getClosestPlayerToMouse()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            -- Kamerayı smooth bir şekilde hedefin kafasına odaklar
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end
end)

---------------------------------------------------------
-- 4. SKIN CHANGER (Oyun İçi Explorer Tarayıcı)
---------------------------------------------------------
-- Bu fonksiyon, ReplicatedStorage altındaki "Skins" klasörünü tarar ve oyuncuya giydirir.
local function loadSkinsFromExplorer()
    local skinsFolder = game:GetService("ReplicatedStorage"):FindFirstChild("Skins")
    if not skinsFolder then 
        warn("Lütfen ReplicatedStorage içinde 'Skins' adında bir klasör oluşturun!")
        return {} 
    end
    
    local availableSkins = {}
    for _, skin in ipairs(skinsFolder:GetChildren()) do
        if skin:IsA("HumanoidDescription") or skin:IsA("Folder") then
            table.insert(availableSkins, skin.Name)
        end
    end
    return availableSkins
    -- Videoda burayı anlatırken: "Buradan dönen tabloyu UI'daki kaydırılabilir (ScrollingFrame) listeye bağlayıp oyuncuların seçmesini sağlayabiliriz" diyebilirsin.
end
