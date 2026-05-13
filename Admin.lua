-- AMBATUKAM ZOMBIE RUSH - REAL DAMAGE & GERAK CEPAT
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- Fungsi spawn zombie custom yang agresif
local function SpawnAggressiveZombie(targetPlayer, jumlah)
    if not targetPlayer or not targetPlayer.Character then
        LocalPlayer:Chat("❌ Target gak punya karakter", "All")
        return
    end
    
    local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not targetHRP then return end
    
    local targetPos = targetHRP.Position
    local spawned = 0
    
    for i = 1, math.min(jumlah, 25) do
        -- Buat model zombie sederhana
        local zombie = Instance.new("Model")
        zombie.Name = "AmbatukamZombie"
        
        -- Body part utama
        local part = Instance.new("Part")
        part.Size = Vector3.new(2, 2.5, 1.5)
        part.BrickColor = BrickColor.new("Dark green")
        part.Material = Enum.Material.SmoothPlastic
        part.CanCollide = true
        part.Parent = zombie
        
        -- Humanoid biar bisa kena damage juga (opsional)
        local humanoid = Instance.new("Humanoid")
        humanoid.MaxHealth = 80
        humanoid.Health = 80
        humanoid.WalkSpeed = 0 -- kita kontrol pake body velocity
        humanoid.Parent = zombie
        
        -- Head biar keliatan mirip zombie
        local head = Instance.new("Part")
        head.Size = Vector3.new(1.2, 1.2, 1.2)
        head.BrickColor = BrickColor.new("Dark green")
        head.Material = Enum.Material.SmoothPlastic
        head.Position = part.Position + Vector3.new(0, 1.2, 0)
        head.Parent = zombie
        
        -- Weld kepala ke badan
        local weld = Instance.new("Weld")
        weld.Part0 = part
        weld.Part1 = head
        weld.C0 = CFrame.new(0, 1.2, 0)
        weld.Parent = head
        
        -- HumanoidRootPart (untuk orientasi)
        local root = Instance.new("Part")
        root.Name = "HumanoidRootPart"
        root.Size = Vector3.new(1, 1, 1)
        root.Transparency = 1
        root.CanCollide = false
        root.Parent = zombie
        local rootWeld = Instance.new("Weld")
        rootWeld.Part0 = root
        rootWeld.Part1 = part
        rootWeld.C0 = CFrame.new(0, 0, 0)
        rootWeld.Parent = root
        
        zombie.Parent = Workspace
        
        -- Posisi awal di sekitar target
        local offset = Vector3.new(math.random(-12, 12), 0, math.random(-12, 12))
        part.CFrame = CFrame.new(targetPos + offset)
        root.CFrame = part.CFrame
        
        -- BodyVelocity untuk pergerakan cepat
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e5, 0, 1e5)
        bv.Parent = root
        
        -- Fungsi chase dan attack
        local chaseConnection
        local attackCooldown = 0
        
        chaseConnection = game:GetService("RunService").Heartbeat:Connect(function(deltaTime)
            if not zombie.Parent or not targetPlayer.Character then
                if chaseConnection then chaseConnection:Disconnect() end
                if zombie and zombie.Parent then zombie:Destroy() end
                return
            end
            
            local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not targetRoot then return end
            
            -- Arah menuju target
            local direction = (targetRoot.Position - root.Position).Unit
            bv.Velocity = direction * 35 -- kecepatan tinggi
            
            -- Rotasi menghadap target
            root.CFrame = CFrame.new(root.Position, targetRoot.Position)
            part.CFrame = root.CFrame
            
            -- Deteksi serangan (jarak dekat)
            if (root.Position - targetRoot.Position).Magnitude < 4 then
                if tick() - attackCooldown > 0.5 then -- cooldown serang 0.5 detik
                    attackCooldown = tick()
                    local targetHumanoid = targetPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if targetHumanoid then
                        targetHumanoid:TakeDamage(20)
                        -- Efek visual darah (opsional)
                        local blood = Instance.new("Part")
                        blood.Size = Vector3.new(0.5,0.5,0.5)
                        blood.BrickColor = BrickColor.new("Really red")
                        blood.CFrame = targetRoot.CFrame
                        blood.Parent = Workspace
                        game:GetService("Debris"):AddItem(blood, 0.5)
                    end
                end
            end
        end)
        
        -- Hapus zombie jika humanoid mati
        humanoid.Died:Connect(function()
            if chaseConnection then chaseConnection:Disconnect() end
            zombie:Destroy()
        end)
        
        spawned = spawned + 1
        task.wait(0.1)
    end
    
    LocalPlayer:Chat(string.format("🧟 %d zombie pengejar dikirim ke %s!", spawned, targetPlayer.Name), "All")
end

-- Command via chat
LocalPlayer.Chatted:Connect(function(msg)
    if msg:sub(1,7) == "/spawn " then
        local parts = {}
        for word in msg:gmatch("%S+") do
            table.insert(parts, word)
        end
        if #parts >= 3 then
            local targetName = parts[2]
            local jumlah = tonumber(parts[3]) or 3
            if jumlah > 25 then jumlah = 25 end
            local target = nil
            for _, p in pairs(Players:GetPlayers()) do
                if p.Name:lower() == targetName:lower() then
                    target = p
                    break
                end
            end
            if target then
                SpawnAggressiveZombie(target, jumlah)
            else
                LocalPlayer:Chat("❌ Player "..targetName.." tidak ditemukan", "All")
            end
        end
    end
end)

-- Menu pop-up sederhana saat execute
local function ShowMenu()
    local playerList = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            table.insert(playerList, p.Name)
        end
    end
    if #playerList == 0 then
        LocalPlayer:Chat("❌ Tidak ada player lain", "All")
        return
    end
    LocalPlayer:Chat("📋 Daftar player: " .. table.concat(playerList, ", "), "All")
    LocalPlayer:Chat("💬 Ketik nama target di chat (tanpa /spawn) lalu diikuti jumlah, misal: FadzNesiaa 10", "All")
    
    local conn
    conn = LocalPlayer.Chatted:Connect(function(msg)
        if msg:sub(1,1) ~= "/" then
            local parts = {}
            for w in msg:gmatch("%S+") do table.insert(parts, w) end
            if #parts >= 1 then
                local targetName = parts[1]
                local jumlah = tonumber(parts[2]) or 5
                for _, p in pairs(Players:GetPlayers()) do
                    if p.Name:lower() == targetName:lower() and p ~= LocalPlayer then
                        SpawnAggressiveZombie(p, math.min(jumlah, 25))
                        conn:Disconnect()
                        return
                    end
                end
                LocalPlayer:Chat("❌ Nama salah, coba lagi", "All")
            end
        end
    end)
    task.wait(30)
    conn:Disconnect()
end

-- Jalankan menu (atau lo bisa comment baris ini kalo mau langsung command aja)
ShowMenu()

-- Informasi awal
LocalPlayer:Chat("🔥 Zombie RUSH aktif! Ketik /spawn Nama Jumlah atau ikuti menu pop-up", "All")