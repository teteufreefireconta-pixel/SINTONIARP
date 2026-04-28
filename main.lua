-- [[ TH SYSTEM V4.4 - SINTONIA RP EDITION ]] --
-- DEVELOPER: TH SYSTEM PRODUTOR -- TH MODZ PROGRAMADOR

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local TargetGui = (RunService:IsStudio() or not pcall(function() return game:GetService("CoreGui") end)) and LocalPlayer:WaitForChild("PlayerGui") or game:GetService("CoreGui")
local DB_URL = "https://th-system-database-default-rtdb.firebaseio.com/"

if TargetGui:FindFirstChild("TH_SYSTEM_V40") then TargetGui.TH_SYSTEM_V40:Destroy() end
local ScreenGui = Instance.new("ScreenGui", TargetGui); ScreenGui.Name = "TH_SYSTEM_V40"; ScreenGui.ResetOnSpawn = false

-- [[ VARIÁVEIS DE CONTROLE ]] --
local AimActive, AimFOV = false, 150
local SilentAimActive = false
local FlyActive, FlySpeed = false, 10 
local KillAuraActive, KillAuraDist = false, 20
local PuxarItens = false
local GodModeActive = false
local FarmLixeiroActive = false
local AutoStatusActive = false
local TrollCarActive = false
local UltimoCarro = nil
local BlacklistLixo = {}

-- NOVAS VARIÁVEIS DE CONTROLE
local SpeedCarActive = false
local SpeedCarValue = 100

-- VARIÁVEIS DE ESP
local EspBox, EspLine, EspName, EspHealth, EspDist, EspWeapon = false, false, false, false, false, false

-- [[ FOV CIRCLE ]] --
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5; FOVCircle.Color = Color3.fromRGB(130, 0, 255); FOVCircle.Transparency = 0.7; FOVCircle.Visible = false

-- [[ SMART WALK ]] --
local function SmartWalk(targetPos)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChild("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    local path = PathfindingService:CreatePath({AgentRadius = 2, AgentCanJump = true})
    local success, _ = pcall(function() path:ComputeAsync(root.Position, targetPos) end)
    if success and path.Status == Enum.PathStatus.Success then
        local waypoints = path:GetWaypoints()
        for i, waypoint in pairs(waypoints) do
            if not FarmLixeiroActive then break end
            hum:MoveTo(waypoint.Position)
            if waypoint.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
            local sw = tick()
            repeat task.wait() until (root.Position - waypoint.Position).Magnitude < 4 or (tick() - sw) > 2
        end
    else hum:MoveTo(targetPos) end
end

-- [[ TELA DE LOGIN ]] --
local Login = Instance.new("Frame", ScreenGui); Login.Size = UDim2.new(0, 260, 0, 310); Login.Position = UDim2.new(0.5, -130, 0.5, -155); Login.BackgroundColor3 = Color3.fromRGB(10, 10, 10); Instance.new("UICorner", Login); Instance.new("UIStroke", Login).Color = Color3.fromRGB(130, 0, 255)
local L_TH = Instance.new("TextLabel", Login); L_TH.Size = UDim2.new(1,0,0,40); L_TH.Position = UDim2.new(0,0,0,20); L_TH.Text = "TH"; L_TH.TextColor3 = Color3.fromRGB(130, 0, 255); L_TH.Font = "GothamBold"; L_TH.TextSize = 35; L_TH.BackgroundTransparency = 1
local L_SYS = Instance.new("TextLabel", L_TH); L_SYS.Size = UDim2.new(1,0,0,20); L_SYS.Position = UDim2.new(0,0,1,-10); L_SYS.Text = "SYSTEM"; L_SYS.TextColor3 = Color3.new(1,1,1); L_SYS.Font = "GothamBold"; L_SYS.TextSize = 14; L_SYS.BackgroundTransparency = 1
local UserIn = Instance.new("TextBox", Login); UserIn.Size = UDim2.new(0, 200, 0, 45); UserIn.Position = UDim2.new(0.5, -100, 0.4, 10); UserIn.PlaceholderText = "NICK"; UserIn.BackgroundColor3 = Color3.fromRGB(20,20,20); UserIn.TextColor3 = Color3.new(1,1,1); Instance.new("UICorner", UserIn)
local KeyIn = Instance.new("TextBox", Login); KeyIn.Size = UDim2.new(0, 200, 0, 45); KeyIn.Position = UDim2.new(0.5, -100, 0.6, 15); KeyIn.PlaceholderText = "KEY"; KeyIn.BackgroundColor3 = Color3.fromRGB(20,20,20); KeyIn.TextColor3 = Color3.new(1,1,1); Instance.new("UICorner", KeyIn)
local LogBtn = Instance.new("TextButton", Login); LogBtn.Size = UDim2.new(0, 200, 0, 40); LogBtn.Position = UDim2.new(0.5, -100, 0.8, 15); LogBtn.BackgroundColor3 = Color3.fromRGB(130, 0, 255); LogBtn.Text = "ENTRAR NO SISTEMA"; LogBtn.TextColor3 = Color3.new(1,1,1); LogBtn.Font = "GothamBold"; Instance.new("UICorner", LogBtn)

-- [[ TELA DE INFO KEY ]] --
local InfoKey = Instance.new("Frame", ScreenGui); InfoKey.Size = UDim2.new(0, 240, 0, 180); InfoKey.Position = UDim2.new(0.5, -120, 0.5, -90); InfoKey.BackgroundColor3 = Color3.fromRGB(10, 10, 10); InfoKey.Visible = false; Instance.new("UICorner", InfoKey); Instance.new("UIStroke", InfoKey).Color = Color3.fromRGB(130, 0, 255)
local InfoTitle = Instance.new("TextLabel", InfoKey); InfoTitle.Size = UDim2.new(1, 0, 0, 30); InfoTitle.Text = "STATUS DA KEY"; InfoTitle.TextColor3 = Color3.fromRGB(130, 0, 255); InfoTitle.Font = "GothamBold"; InfoTitle.BackgroundTransparency = 1
local InfoUser = Instance.new("TextLabel", InfoKey); InfoUser.Size = UDim2.new(1, 0, 0, 20); InfoUser.Position = UDim2.new(0,0,0,40); InfoUser.Text = "USER: --"; InfoUser.TextColor3 = Color3.new(1,1,1); InfoUser.Font = "Gotham"; InfoUser.BackgroundTransparency = 1
local InfoDays = Instance.new("TextLabel", InfoKey); InfoDays.Size = UDim2.new(1, 0, 0, 20); InfoDays.Position = UDim2.new(0,0,0,65); InfoDays.Text = "DIAS: --"; InfoDays.TextColor3 = Color3.new(1,1,1); InfoDays.Font = "Gotham"; InfoDays.BackgroundTransparency = 1
local InfoPlan = Instance.new("TextLabel", InfoKey); InfoPlan.Size = UDim2.new(1, 0, 0, 20); InfoPlan.Position = UDim2.new(0,0,0,90); InfoPlan.Text = "PLANO: PREMIUM"; InfoPlan.TextColor3 = Color3.fromRGB(0, 255, 0); InfoPlan.Font = "GothamBold"; InfoPlan.BackgroundTransparency = 1
local StartBtn = Instance.new("TextButton", InfoKey); StartBtn.Size = UDim2.new(0, 180, 0, 35); StartBtn.Position = UDim2.new(0.5, -90, 0.75, 5); StartBtn.BackgroundColor3 = Color3.fromRGB(130, 0, 255); StartBtn.Text = "INICIAR SCRIPT"; StartBtn.TextColor3 = Color3.new(1,1,1); StartBtn.Font = "GothamBold"; Instance.new("UICorner", StartBtn)

-- [[ MENU PRINCIPAL ]] --
local Main = Instance.new("Frame", ScreenGui); Main.Size = UDim2.new(0, 220, 0, 420); Main.Position = UDim2.new(0.5, -110, 0.5, -210); Main.BackgroundColor3 = Color3.fromRGB(12, 12, 12); Main.Visible = false; Instance.new("UICorner", Main); Instance.new("UIStroke", Main).Color = Color3.fromRGB(130, 0, 255)
local Title = Instance.new("TextLabel", Main); Title.Size = UDim2.new(1, 0, 0, 40); Title.Position = UDim2.new(0, 0, 0, 10); Title.Text = "TH SYSTEM V4.4"; Title.TextColor3 = Color3.fromRGB(130, 0, 255); Title.Font = "GothamBold"; Title.TextSize = 16; Title.BackgroundTransparency = 1
local CloseBtn = Instance.new("TextButton", Main); CloseBtn.Size = UDim2.new(1, -20, 0, 35); CloseBtn.Position = UDim2.new(0, 10, 1, -45); CloseBtn.BackgroundColor3 = Color3.fromRGB(130, 0, 255); CloseBtn.Text = "FECHAR"; CloseBtn.TextColor3 = Color3.new(1, 1, 1); CloseBtn.Font = "GothamBold"; Instance.new("UICorner", CloseBtn)
local OpenBtn = Instance.new("TextButton", ScreenGui); OpenBtn.Size = UDim2.new(0, 45, 0, 45); OpenBtn.Position = UDim2.new(0, 10, 0.5, -22); OpenBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 12); OpenBtn.Text = "TH"; OpenBtn.TextColor3 = Color3.fromRGB(130, 0, 255); OpenBtn.Font = "GothamBold"; OpenBtn.Visible = false; Instance.new("UICorner", OpenBtn); Instance.new("UIStroke", OpenBtn).Color = Color3.fromRGB(130, 0, 255)
local Container = Instance.new("ScrollingFrame", Main); Container.Size = UDim2.new(1, -20, 1, -100); Container.Position = UDim2.new(0, 10, 0, 50); Container.BackgroundTransparency = 1; Container.ScrollBarThickness = 2; local curY = 0

-- [[ COMPONENTES ]] --
local function AddLabel(txt)
    local b = Instance.new("TextLabel", Container); b.Size = UDim2.new(1, 0, 0, 25); b.Position = UDim2.new(0,0,0,curY); b.BackgroundColor3 = Color3.fromRGB(130, 0, 255); b.Text = txt; b.TextColor3 = Color3.new(1,1,1); b.Font = "GothamBold"; b.TextSize = 11; Instance.new("UICorner", b); curY = curY + 30
end
local function AddToggle(name, callback)
    local f = Instance.new("Frame", Container); f.Size = UDim2.new(1, 0, 0, 25); f.Position = UDim2.new(0,0,0,curY); f.BackgroundTransparency = 1
    local t = Instance.new("TextLabel", f); t.Size = UDim2.new(0.7, 0, 1, 0); t.Text = name; t.TextColor3 = Color3.new(1,1,1); t.Font = "Gotham"; t.TextSize = 11; t.TextXAlignment = "Left"; t.BackgroundTransparency = 1
    local bg = Instance.new("Frame", f); bg.Size = UDim2.new(0, 32, 0, 16); bg.Position = UDim2.new(1, -32, 0.5, -8); bg.BackgroundColor3 = Color3.fromRGB(45,45,45); Instance.new("UICorner", bg)
    local act = false; local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(1,0,1,0); btn.BackgroundTransparency = 1; btn.Text = ""
    btn.MouseButton1Click:Connect(function() act = not act; bg.BackgroundColor3 = act and Color3.fromRGB(130, 0, 255) or Color3.fromRGB(45,45,45); callback(act) end); curY = curY + 28
end
local function AddButton(name, callback)
    local btn = Instance.new("TextButton", Container); btn.Size = UDim2.new(1, 0, 0, 25); btn.Position = UDim2.new(0, 0, 0, curY); btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30); btn.Text = name; btn.TextColor3 = Color3.new(1, 1, 1); btn.Font = "Gotham"; btn.TextSize = 11; Instance.new("UICorner", btn); btn.MouseButton1Click:Connect(callback); curY = curY + 30
end
local function AddSlider(name, min, max, callback)
    local f = Instance.new("Frame", Container); f.Size = UDim2.new(1, 0, 0, 40); f.Position = UDim2.new(0,0,0,curY); f.BackgroundTransparency = 1
    local t = Instance.new("TextLabel", f); t.Size = UDim2.new(1, 0, 0, 15); t.Text = name; t.TextColor3 = Color3.new(1,1,1); t.Font = "Gotham"; t.TextSize = 10; t.BackgroundTransparency = 1
    local s_bg = Instance.new("Frame", f); s_bg.Size = UDim2.new(1, 0, 0, 4); s_bg.Position = UDim2.new(0, 0, 0.7, 0); s_bg.BackgroundColor3 = Color3.fromRGB(45,45,45); Instance.new("UICorner", s_bg)
    local fill = Instance.new("Frame", s_bg); fill.Size = UDim2.new(0, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(130, 0, 255); Instance.new("UICorner", fill)
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(1,0,1,0); btn.BackgroundTransparency = 1; btn.Text = ""
    btn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then local con; con = RunService.RenderStepped:Connect(function() local p = math.clamp((UIS:GetMouseLocation().X - s_bg.AbsolutePosition.X) / s_bg.AbsoluteSize.X, 0, 1); fill.Size = UDim2.new(p,0,1,0); callback(math.floor(min + (max - min) * p)) end); UIS.InputEnded:Connect(function() con:Disconnect() end) end end); curY = curY + 45
end

-- [[ INTERFACE FUNCTIONS ]] --
AddLabel("AIM COMBATE")
AddToggle("ATIVAR AIMBOT", function(v) AimActive = v end)
AddToggle("SILENT AIM", function(v) SilentAimActive = v end)
AddToggle("MOSTRAR FOV", function(v) FOVCircle.Visible = v end)
AddSlider("FOV RAIO", 30, 600, function(v) AimFOV = v end)
AddToggle("KILL AURA", function(v) KillAuraActive = v end)

AddLabel("AUTO & FARM")
AddToggle("AUTO FARM LIXO (SMART)", function(v) FarmLixeiroActive = v end)
AddToggle("AUTO STATUS (MAX)", function(v) AutoStatusActive = v end)
AddToggle("GOD MODE", function(v) GodModeActive = v end)

AddLabel("MOVIMENT & UTILS")
AddToggle("ATIVAR FLY (ANTI-KICK)", function(v) FlyActive = v end)
AddSlider("VELOCIDADE FLY", 10, 100, function(v) FlySpeed = v end)
AddToggle("MAGNET GERAL", function(v) PuxarItens = v end)

-- [[ ABA TP VEÍCULO - CORRIGIDA PARA SINTONIA RP ]] --
AddLabel("TP VEÍCULO EM TESTE")
AddButton("TELEPORTAR PARA MARCAÇÃO ", function()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        local seat = char.Humanoid.SeatPart
        local car = seat and seat.Parent
        
        if car and car:IsA("Model") then
            local targetPos = nil
            
            -- TENTATIVA 1: Waypoint Nativo do Roblox
            local wp = LocalPlayer.PlayerGui:FindFirstChild("Waypoint", true)
            if wp and wp:IsA("BasePart") then 
                targetPos = wp.Position 
            end

            -- TENTATIVA 2: Busca por BillboardGui de "Marcação" (Exclusivo Sintonia RP)
            if not targetPos then
                for _, v in pairs(workspace:GetDescendants()) do
                    if v:IsA("BillboardGui") and v.Name == "Marcação" then
                        if v.Parent and v.Parent:IsA("BasePart") then
                            targetPos = v.Parent.Position
                            break
                        end
                    end
                end
            end

            -- TENTATIVA 3: Busca por Marcadores de Pasta
            if not targetPos then
                local folder = workspace:FindFirstChild("Markers") or workspace:FindFirstChild("Waypoints")
                if folder then
                    for _, m in pairs(folder:GetChildren()) do
                        if m:IsA("BasePart") then targetPos = m.Position; break end
                    end
                end
            end

            if targetPos then
                -- Teletransporte com Safe Height e Delay para evitar Anti-Cheat
                car:MoveTo(targetPos + Vector3.new(0, 10, 0))
                print("TELEPORTADO COM SUCESSO!")
            else
                print("ERRO: MARQUE UM DESTINO NO MAPA PRIMEIRO!")
            end
        else
            print("ERRO: VOCÊ PRECISA ESTAR NO BANCO DO MOTORISTA!")
        end
    end
end)

AddLabel("TROLL")
AddToggle("SPEED CAR  (CONTROLÁVEL RISCO)", function(v) SpeedCarActive = v end) -- NOVO
AddSlider("VELOCIDADE EXTRA", 50, 500, function(v) SpeedCarValue = v end) -- NOVO
AddToggle("ARREMESSO AO SAIR (RISCO)", function(v) TrollCarActive = v end)

AddLabel("VISUAIS (ESP)")
AddToggle("ESP CAIXA", function(v) EspBox = v end)
AddToggle("ESP LINHA", function(v) EspLine = v end)
AddToggle("ESP NOME", function(v) EspName = v end)
AddToggle("ESP VIDA", function(v) EspHealth = v end)
AddToggle("ESP DISTANCIA", function(v) EspDist = v end)

Container.CanvasSize = UDim2.new(0,0,0,curY)

-- [[ LÓGICA SPEED CAR CONTROLÁVEL ]] --
RunService.Stepped:Connect(function()
    if SpeedCarActive and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
            local seat = hum.SeatPart
            -- SÓ APLICA VELOCIDADE SE ESTIVER APERTANDO 'W' (Throttle > 0)
            if seat.Throttle > 0 then
                seat.AssemblyLinearVelocity = seat.CFrame.LookVector * SpeedCarValue
            end
        end
    end
end)

-- [[ LÓGICA TROLL CAR ]] --
task.spawn(function()
    while task.wait() do
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            local seat = char.Humanoid.SeatPart
            if seat and seat.Parent:IsA("Model") then
                UltimoCarro = seat.Parent
            elseif not seat and UltimoCarro and TrollCarActive then
                for _, p in pairs(UltimoCarro:GetDescendants()) do
                    if p:IsA("BasePart") then
                        p:ApplyImpulse(Vector3.new(0, 10000, 10000) * p:GetMass())
                        p.Velocity = Vector3.new(0, 5000, 5000)
                    end
                end
                UltimoCarro = nil
            end
        end
    end
end)

-- [[ LÓGICA FLY ]] --
RunService.RenderStepped:Connect(function()
    if FlyActive and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local root = LocalPlayer.Character.HumanoidRootPart
        local move = Vector3.new(0,0,0)
        if UIS:IsKeyDown(Enum.KeyCode.W) then move = move + Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move = move - Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move = move - Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move = move + Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
        
        root.Velocity = Vector3.new(0,0,0) 
        if move.Magnitude > 0 then
            root.CFrame = root.CFrame + (move * (FlySpeed/20))
        end
    end
end)

-- [[ LÓGICA SILENT AIM ]] --
task.spawn(function()
    local a = require(game:GetService("ReplicatedStorage").OrpheusShared.GunSys.Framework.WeaponRaycastController)
    local b = clonefunction(a.PerformRaycast)
    a.PerformRaycast = newcclosure(function(c, d, e)
        if not SilentAimActive then return b(c, d, e) end
        local f = LocalPlayer.Character
        if not f then return b(c, d, e) end
        local g = f:FindFirstChild("HumanoidRootPart")
        if not g then return b(c, d, e) end
        local h, i = nil, math.huge
        for _, j in pairs(Players:GetPlayers()) do
            if j == LocalPlayer or not j.Character then continue end
            local k = j.Character:FindFirstChild("Head")
            local l = j.Character:FindFirstChild("Humanoid")
            if not k or not l or l.Health <= 0 then continue end
            local m = (k.Position - g.Position).Magnitude
            if m < i then i = m; h = k end
        end
        if not h then return b(c, d, e) end
        return h, h.Position, (g.Position - h.Position).Unit, (CFrame.new(Camera.Focus.Position, Camera.CFrame.LookVector * 500)).LookVector
    end)
end)

-- [[ AUTO FARM LIXO ]] --
task.spawn(function()
    while task.wait(0.5) do
        if FarmLixeiroActive and LocalPlayer.Character then
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local alvo, dMin = nil, math.huge
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") and v.Parent and v.Parent:IsA("BasePart") then
                    if v.Parent.Name:lower():find("lixo") and v.Parent.Transparency < 1 and not BlacklistLixo[v.Parent] then
                        local d = (root.Position - v.Parent.Position).Magnitude
                        if d < dMin then dMin = d; alvo = v.Parent end
                    end
                end
            end
            if alvo then
                SmartWalk(alvo.Position)
                if (root.Position - alvo.Position).Magnitude < 8 then
                    fireproximityprompt(alvo:FindFirstChildOfClass("ProximityPrompt"))
                    BlacklistLixo[alvo] = true
                    task.delay(4, function() BlacklistLixo[alvo] = nil end)
                end
            end
        end
    end
end)

-- [[ ESP RENDERER ]] --
local function CreateESP(p)
    local box = Drawing.new("Square"); box.Thickness = 1; box.Color = Color3.fromRGB(130, 0, 255); box.Filled = false
    local line = Drawing.new("Line"); line.Thickness = 1; line.Color = Color3.fromRGB(130, 0, 255)
    local name = Drawing.new("Text"); name.Size = 14; name.Outline = true; name.Color = Color3.new(1,1,1); name.Center = true
    RunService.RenderStepped:Connect(function()
        if p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character.Humanoid.Health > 0 then
            local root = p.Character.HumanoidRootPart
            local pos, vis = Camera:WorldToViewportPoint(root.Position)
            if vis then
                local sY = (Camera:WorldToViewportPoint(root.Position - Vector3.new(0,3,0)).Y - Camera:WorldToViewportPoint(root.Position + Vector3.new(0,2.6,0)).Y)
                local sX = sY * 0.6
                box.Visible = EspBox; box.Size = Vector2.new(sX, sY); box.Position = Vector2.new(pos.X - sX/2, pos.Y - sY/2)
                line.Visible = EspLine; line.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y); line.To = Vector2.new(pos.X, pos.Y)
                name.Visible = EspName; name.Position = Vector2.new(pos.X, pos.Y - sY/2 - 15); name.Text = p.Name
            else box.Visible=false; line.Visible=false; name.Visible=false end
        else box.Visible=false; line.Visible=false; name.Visible=false end
    end)
end
for _, v in pairs(Players:GetPlayers()) do if v ~= LocalPlayer then CreateESP(v) end end
Players.PlayerAdded:Connect(CreateESP)

-- [[ ENGINE LOOPS ]] --
RunService.RenderStepped:Connect(function()
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    FOVCircle.Radius = AimFOV
    if AimActive then
        local t, d = nil, AimFOV
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                local pos, vis = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if vis then
                    local m = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                    if m < d then t = p; d = m end
                end
            end
        end
        if t and (UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or UIS:IsMouseButtonPressed(Enum.UserInputType.Touch)) then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Character.Head.Position)
        end
    end
    if PuxarItens then
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Tool") and v.Parent == workspace then 
                local h = v:FindFirstChild("Handle") or v:FindFirstChildOfClass("Part")
                if h then h.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame end
            end
        end
    end
    if GodModeActive and LocalPlayer.Character:FindFirstChild("Humanoid") then LocalPlayer.Character.Humanoid.Health = 100 end
end)

-- [[ LOGIN & DRAG ]] --
local function Drag(o)
    local d, s, sp; o.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then d = true; s = i.Position; sp = o.Position end end)
    UIS.InputChanged:Connect(function(i) if d and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then local del = i.Position - s; o.Position = UDim2.new(sp.X.Scale, sp.X.Offset + del.X, sp.Y.Scale, sp.Y.Offset + del.Y) end end)
    UIS.InputEnded:Connect(function() d = false end)
end

LogBtn.MouseButton1Click:Connect(function()
    LogBtn.Text = "PROCESSANDO..."; local s, r = pcall(function() return game:HttpGet(DB_URL.."users/"..UserIn.Text..".json") end)
    if s and r ~= "null" then
        local data = HttpService:JSONDecode(r)
        if tostring(data.key) == KeyIn.Text then
            local rest = math.floor((data.expiry - os.time()*1000) / 86400000)
            InfoUser.Text = "USUÁRIO: "..UserIn.Text:upper()
            InfoDays.Text = "DIAS RESTANTES: "..(rest > 0 and rest or 0)
            Login.Visible = false; InfoKey.Visible = true; Drag(InfoKey)
        else LogBtn.Text = "KEY INVÁLIDA!"; task.wait(1); LogBtn.Text = "ENTRAR NO SISTEMA" end
    else LogBtn.Text = "USER NÃO EXISTE!"; task.wait(1); LogBtn.Text = "ENTRAR NO SISTEMA" end
end)

StartBtn.MouseButton1Click:Connect(function() InfoKey:Destroy(); Main.Visible = true; Drag(Main); Drag(OpenBtn) end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false; OpenBtn.Visible = true end)
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = true; OpenBtn.Visible = false end)
Drag(Login)
