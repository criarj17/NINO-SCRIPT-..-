local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "🗽NINO Courthouse Liberty🗽",
   LoadingTitle = "Carregando Menu",
   LoadingSubtitle = "Por Nino"
})

-- ─── ABAS COM ÍCONES ───
local TorsoTab = Window:CreateTab("🧍 Torço", 4483362458)
local PlayersTab = Window:CreateTab("👥 Jogadores", 4483362458)
local EspTab = Window:CreateTab("👁️ Visual (ESP)", 4483362458)
local DestructTab = Window:CreateTab("🔨 Destruição", 4483362458)
local UtilsTab = Window:CreateTab("⚙️ Utilidades", 4483362458)

local currentSize = 1
local currentTransparency = 0
local LocalPlayer = game.Players.LocalPlayer
local instantInteractEnabled = true
local currentWalkSpeed = 16

-- Tabelas de controle inteligente
local activePlayers = {}
local originalSizes = {}
local selectedPlayers = {}
local originalPromptDurations = {}

-- Tabelas do sistema de destruição local
local deletedObjects = {}
local toolConexaoMouse = nil
local highlightDeletar = nil

-- Tabela de controle do sistema de ESP
local espHighlights = {}
local espEnabled = false
local espColor = Color3.fromRGB(0, 255, 0) -- Verde padrão

-- Interface do Botão Flutuante para Restaurar Itens Deletados
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NinoRestoreGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local BotaoDesfazer = Instance.new("TextButton")
BotaoDesfazer.Name = "BotaoDesfazer"
BotaoDesfazer.Size = UDim2.new(0, 50, 0, 50)
BotaoDesfazer.Position = UDim2.new(0, 30, 1, -100)
BotaoDesfazer.BackgroundColor3 = Color3.fromRGB(10, 30, 80)
BotaoDesfazer.Text = "↩️"
BotaoDesfazer.TextColor3 = Color3.fromRGB(255, 255, 255)
BotaoDesfazer.TextSize = 24
BotaoDesfazer.Font = Enum.Font.SourceSansBold
BotaoDesfazer.Visible = false

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(1, 0)
UICorner.Parent = BotaoDesfazer
BotaoDesfazer.Parent = ScreenGui

local function restaurarUltimoDeletado()
   if #deletedObjects > 0 then
      local ultimo = table.remove(deletedObjects, #deletedObjects)
      if ultimo and ultimo.Inst and ultimo.ParentObj then
         ultimo.Inst.Parent = ultimo.ParentObj
      end
   end
   if #deletedObjects == 0 then
      BotaoDesfazer.Visible = false
   end
end

BotaoDesfazer.MouseButton1Click:Connect(restaurarUltimoDeletado)

local function ehChao(part)
   if not part or not part:IsA("BasePart") then return true end
   local nome = string.lower(part.Name)
   if string.find(nome, "baseplate") or string.find(nome, "floor") or string.find(nome, "chao") or string.find(nome, "ground") or string.find(nome, "terrain") then
      return true
   end
   if part.Size.Y <= 2 and (part.Size.X >= 50 or part.Size.Z >= 50) then
      return true
   end
   return false
end

local function resetarTorso(character, player)
   if not character then return end
   for _, part in ipairs(character:GetChildren()) do
      if part:IsA("BasePart") then
         part.CanCollide = true
         if part.Name == "UpperTorso" or part.Name == "Torso" then
            part.Size = originalSizes[player.Name] or Vector3.new(2, 2, 1)
            part.Transparency = 0
            part.Massless = false
         end
      end
   end
end

local function aplicarNoTorso(character, player)
   if not character or player == LocalPlayer then return end
   
   local torso = character:WaitForChild("UpperTorso", 5) or character:WaitForChild("Torso", 5)
       
   if torso then
      if not originalSizes[player.Name] then
         originalSizes[player.Name] = torso.Size
      end

      if activePlayers[player.Name] == false then
         resetarTorso(character, player)
         return
      end

      torso.Size = Vector3.new(currentSize, currentSize, currentSize)
      torso.Transparency = currentTransparency
      torso.Massless = true 
   end
end

-- Sistema de ESP Inteligente (Apenas contorno visível através das paredes)
local function aplicarESP(player)
   if player == LocalPlayer then return end
   
   local function adicionarHighlight(character)
      if not character then return end
      
      if espHighlights[player.Name] then
         espHighlights[player.Name]:Destroy()
      end
      
      local hl = Instance.new("Highlight")
      hl.Name = "EspNino_" .. player.Name
      hl.FillTransparency = 1 -- Totalmente transparente por dentro para manter o corpo original visível
      hl.OutlineColor = espColor
      hl.OutlineTransparency = 0 -- Borda pe
