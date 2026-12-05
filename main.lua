-- Poenix Hub | v1.0.0 | executor-side aimbot menu
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/alonetramontina-lab/poenix-hub/main/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Settings = {
    Aimbot = false,
    TeamCheck = true,
    AliveCheck = true,
    VisibilityCheck = false,
    FOVEnabled = true,
    FOV = 120,
    Smoothness = 0.25,
    AimPart = "Head",
    AimKey = Enum.UserInputType.MouseButton2,
    HoldToAim = true,
    ShowFOV = true,
}

local FOVRing = Drawing.new("Circle")
FOVRing.Thickness = 2
FOVRing.NumSides = 64
FOVRing.Radius = Settings.FOV
FOVRing.Filled = false
FOVRing.Transparency = 1
FOVRing.Color = Color3.fromRGB(255, 90, 40)
FOVRing.Visible = false

local aiming = false

local function alive(plr)
    if not plr or plr == LocalPlayer then return false end
    local char = plr.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local part = char:FindFirstChild(Settings.AimPart) or char:FindFirstChild("HumanoidRootPart")
    if not hum or not part then return false end
    if Settings.AliveCheck and hum.Health <= 0 then return false end
    return true, char, part
end

local function teamOk(plr)
    if not Settings.TeamCheck then return true end
    if not LocalPlayer.Team or not plr.Team then return true end
    return plr.Team ~= LocalPlayer.Team
end

local function visible(part, char)
    if not Settings.VisibilityCheck then return true end
    local origin = Camera.CFrame.Position
    local direction = (part.Position - origin)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, char}
    params.IgnoreWater = true
    local hit = workspace:Raycast(origin, direction, params)
    return hit == nil
end

local function getClosest()
    local best, bestDist = nil, Settings.FOV
    local mousePos = UserInputService:GetMouseLocation()
    for _, plr in ipairs(Players:GetPlayers()) do
        local ok, char, part = alive(plr)
        if ok and teamOk(plr) and visible(part, char) then
            local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen then
                local dist = (Vector2.new(screen.X, screen.Y) - mousePos).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    best = part
                end
            end
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    local mousePos = UserInputService:GetMouseLocation()
    FOVRing.Position = mousePos
    FOVRing.Radius = Settings.FOV
    FOVRing.Visible = Settings.Aimbot and Settings.ShowFOV

    local shouldAim = Settings.Aimbot and ((Settings.HoldToAim and aiming) or (not Settings.HoldToAim))
    if shouldAim then
        local target = getClosest()
        if target then
            local camPos = Camera.CFrame.Position
            local goal = CFrame.new(camPos, target.Position)
            local s = math.clamp(1 - Settings.Smoothness, 0.01, 1)
            Camera.CFrame = Camera.CFrame:Lerp(goal, s)
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Settings.AimKey then
        aiming = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Settings.AimKey then
        aiming = false
    end
end)

-- UI (Rayfield)
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Poenix Hub",
    LoadingTitle = "Poenix Hub",
    LoadingSubtitle = "aimbot module",
    ConfigurationSaving = { Enabled = true, FolderName = "PoenixHub", FileName = "config" },
    KeySystem = false,
})

local AimbotTab = Window:CreateTab("Aimbot", 4483362458)
local VisualTab = Window:CreateTab("Visual", 4483362458)
local MiscTab = Window:CreateTab("Misc", 4483362458)

AimbotTab:CreateSection("Main")
AimbotTab:CreateToggle({
    Name = "Enable Aimbot",
    CurrentValue = Settings.Aimbot,
    Callback = function(v) Settings.Aimbot = v end,
})
AimbotTab:CreateToggle({
    Name = "Hold RMB to Aim",
    CurrentValue = Settings.HoldToAim,
    Callback = function(v) Settings.HoldToAim = v end,
})
AimbotTab:CreateDropdown({
    Name = "Aim Part",
    Options = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"},
    CurrentOption = {Settings.AimPart},
    MultipleOptions = false,
    Callback = function(opt)
        Settings.AimPart = type(opt) == "table" and opt[1] or opt
    end,
})
AimbotTab:CreateSlider({
    Name = "Smoothness",
    Range = {0, 95},
    Increment = 1,
    Suffix = "%",
    CurrentValue = math.floor(Settings.Smoothness * 100),
    Callback = function(v) Settings.Smoothness = math.clamp(v/100, 0, 0.99) end,
})
AimbotTab:CreateSlider({
    Name = "FOV Radius",
    Range = {20, 600},
    Increment = 5,
    Suffix = "px",
    CurrentValue = Settings.FOV,
    Callback = function(v) Settings.FOV = v end,
})

AimbotTab:CreateSection("Checks")
AimbotTab:CreateToggle({
    Name = "Team Check",
    CurrentValue = Settings.TeamCheck,
    Callback = function(v) Settings.TeamCheck = v end,
})
AimbotTab:CreateToggle({
    Name = "Alive Check",
    CurrentValue = Settings.AliveCheck,
    Callback = function(v) Settings.AliveCheck = v end,
})
AimbotTab:CreateToggle({
    Name = "Visibility Check",
    CurrentValue = Settings.VisibilityCheck,
    Callback = function(v) Settings.VisibilityCheck = v end,
})

VisualTab:CreateSection("FOV")
VisualTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = Settings.ShowFOV,
    Callback = function(v) Settings.ShowFOV = v end,
})
VisualTab:CreateColorPicker({
    Name = "FOV Color",
    Color = Color3.fromRGB(255, 90, 40),
    Callback = function(c) FOVRing.Color = c end,
})

MiscTab:CreateSection("Info")
MiscTab:CreateParagraph({Title = "Poenix Hub", Content = "v1.0.0 | aimbot module\nLoaded via executor loadstring."})
MiscTab:CreateButton({
    Name = "Destroy UI",
    Callback = function()
        Settings.Aimbot = false
        FOVRing:Remove()
        Rayfield:Destroy()
    end,
})

Rayfield:Notify({
    Title = "Poenix Hub",
    Content = "Loaded. RMB to aim.",
    Duration = 4,
    Image = 4483362458,
})