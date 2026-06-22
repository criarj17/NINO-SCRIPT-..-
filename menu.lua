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
      hl.OutlineTransparency = 0 -- Borda perfeitamente visível
      hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- Visível através das paredes
      hl.Adornee = character
      hl.Enabled = espEnabled
      hl.Parent = game:GetService("CoreGui")
      
      espHighlights[player.Name] = hl
   end
   
   if player.Character then
      adicionarHighlight(player.Character)
   end
   
   player.CharacterAdded:Connect(function(char)
      task.wait(0.5)
      adicionarHighlight(char)
   end)
end

-- Gerenciador passivo de colisões
game:GetService("RunService").Stepped:Connect(function()
   for _, player in ipairs(game.Players:GetPlayers()) do
      if player ~= LocalPlayer and activePlayers[player.Name] ~= false then
         local character = player.Character
         if character then
            for _, part in ipairs(character:GetChildren()) do
               if part:IsA("BasePart") and part.CanCollide == true then
                  part.CanCollide = false
               end
            end
         end
      end
   end
end)

LocalPlayer.CharacterAdded:Connect(function(character)
   local hum = character:WaitForChild("Humanoid", 5)
   if hum then
      hum.WalkSpeed = currentWalkSpeed
   end
end)

local function obterNomesDosJogadores()
   local lista = {}
   for _, p in ipairs(game.Players:GetPlayers()) do
      if p ~= LocalPlayer then
         table.insert(lista, p.Name)
      end
   end
   return lista
end

local function configurarJogador(player)
   if player == LocalPlayer then return end
   
   if activePlayers[player.Name] == nil then
      activePlayers[player.Name] = true
   end
   
   if player.Character then
      aplicarNoTorso(player.Character, player)
   end
   
   player.CharacterAdded:Connect(function(character)
      task.wait(0.5)
      aplicarNoTorso(character, player)
   end)
   
   aplicarESP(player)
end

for _, player in ipairs(game.Players:GetPlayers()) do
   configurarJogador(player)
end

local PlayerDropdown

game.Players.PlayerAdded:Connect(function(player)
   configurarJogador(player)
   if PlayerDropdown then
      PlayerDropdown:Refresh(obterNomesDosJogadores(), true)
   end
end)

game.Players.PlayerRemoving:Connect(function(player)
   activePlayers[player.Name] = nil
   originalSizes[player.Name] = nil
   if espHighlights[player.Name] then
      espHighlights[player.Name]:Destroy()
      espHighlights[player.Name] = nil
   end
   if PlayerDropdown then
      PlayerDropdown:Refresh(obterNomesDosJogadores(), true)
   end
end)

--- ─── ABA: TORÇO ─── ---

TorsoTab:CreateSlider({
   Name = "📐 Tamanho do Torso (Ativos)",
   Range = {1, 20},
   Increment = 1,
   Suffix = "x",
   CurrentValue = 1,
   Flag = "TorsoSize",
   Callback = function(Value)
      currentSize = Value
      for _, player in ipairs(game.Players:GetPlayers()) do
         if player ~= LocalPlayer and activePlayers[player.Name] then
            aplicarNoTorso(player.Character, player)
         end
      end
   end
})

TorsoTab:CreateSlider({
   Name = "👻 Transparência (Ativos)",
   Range = {0, 100},
   Increment = 5,
   Suffix = "%",
   CurrentValue = 0,
   Flag = "TorsoTransparency",
   Callback = function(Value)
      currentTransparency = Value / 100
      for _, player in ipairs(game.Players:GetPlayers()) do
         if player ~= LocalPlayer and activePlayers[player.Name] then
            aplicarNoTorso(player.Character, player)
         end
      end
   end
})

--- ─── ABA: JOGADORES ─── ---

PlayerDropdown = PlayersTab:CreateDropdown({
   Name = "🔍 Selecionar Jogadores",
   Options = obterNomesDosJogadores(),
   CurrentOption = {}, 
   MultipleOptions = true,
   Flag = "DropdownPlayers",
   Callback = function(Options)
      selectedPlayers = Options
   end
})

PlayersTab:CreateButton({
   Name = "✅ Ativar Efeito nos Selecionados",
   Callback = function()
      for _, name in ipairs(selectedPlayers) do
         activePlayers[name] = true
         local targetPlayer = game.Players:FindFirstChild(name)
         if targetPlayer and targetPlayer.Character then
            aplicarNoTorso(targetPlayer.Character, targetPlayer)
         end
      end
   end
})

PlayersTab:CreateButton({
   Name = "❌ Desativar Efeito nos Selecionados",
   Callback = function()
      for _, name in ipairs(selectedPlayers) do
         activePlayers[name] = false
         local targetPlayer = game.Players:FindFirstChild(name)
         if targetPlayer and targetPlayer.Character then
            resetarTorso(targetPlayer.Character, targetPlayer)
         end
      end
   end
})

--- ─── ABA: VISUAL (ESP) ─── ---

EspTab:CreateToggle({
   Name = "🟢 Ativar Silhueta através da Parede (ESP)",
   CurrentValue = false,
   Flag = "EspToggle",
   Callback = function(Value)
      espEnabled = Value
      for _, hl in pairs(espHighlights) do
         if hl then hl.Enabled = Value end
      end
   end
})

EspTab:CreateColorPicker({
   Name = "🎨 Cor do Contorno (ESP)",
   Color = Color3.fromRGB(0, 255, 0),
   Flag = "EspColorPicker",
   Callback = function(Value)
      espColor = Value
      for _, hl in pairs(espHighlights) do
         if hl then hl.OutlineColor = Value end
      end
   end
})

--- ─── ABA: DESTRUIÇÃO ─── ---

DestructTab:CreateButton({
   Name = "🪄 Pegar Ferramenta 'Delete'",
   Callback = function()
      local backpack = LocalPlayer:FindFirstChild("Backpack")
      local char = LocalPlayer.Character
      if backpack and (backpack:FindFirstChild("Delete") or (char and char:FindFirstChild("Delete"))) then
         return
      end
      
      local ferramenta = Instance.new("Tool")
      ferramenta.Name = "Delete"
      ferramenta.RequiresHandle = false
      
      if not highlightDeletar then
         highlightDeletar = Instance.new("Highlight")
         highlightDeletar.FillColor = Color3.fromRGB(255, 0, 0)
         highlightDeletar.FillTransparency = 0.5
         highlightDeletar.OutlineColor = Color3.fromRGB(255, 0, 0)
         highlightDeletar.OutlineTransparency = 0
         highlightDeletar.Parent = game:GetService("CoreGui")
      end
      
      ferramenta.Equipped:Connect(function(mouse)
         if not mouse then return end
         
         toolConexaoMouse = game:GetService("RunService").RenderStepped:Connect(function()
            local alvo = mouse.Target
            if alvo and alvo:IsA("BasePart") and not alvo:IsDescendantOf(char) and not alvo.Parent:FindFirstChild("Humanoid") and not ehChao(alvo) then
               highlightDeletar.Adornee = alvo
               highlightDeletar.Enabled = true
            else
               highlightDeletar.Enabled = false
            end
         end)
         
         mouse.Button1Down:Connect(function()
            local alvo = mouse.Target
            if alvo and alvo:IsA("BasePart") and not alvo:IsDescendantOf(char) and not alvo.Parent:FindFirstChild("Humanoid") then
               if not ehChao(alvo) then
                  highlightDeletar.Enabled = false
                  table.insert(deletedObjects, {Inst = alvo, ParentObj = alvo.Parent})
                  alvo.Parent = nil
                  BotaoDesfazer.Visible = true
               end
            end
         end)
      end)
      
      ferramenta.Unequipped:Connect(function()
         if toolConexaoMouse then
            toolConexaoMouse:Disconnect()
            toolConexaoMouse = nil
         end
         if highlightDeletar then
            highlightDeletar.Enabled = false
         end
      end)
      
      ferramenta.Parent = backpack
   end
})

DestructTab:CreateButton({
   Name = "♻️ Restaurar Tudo que foi Deletado",
   Callback = function()
      for _, data in ipairs(deletedObjects) do
         if data.Inst and data.ParentObj then
            data.Inst.Parent = data.ParentObj
         end
      end
      deletedObjects = {}
      BotaoDesfazer.Visible = false
   end
})

--- ─── ABA: UTILIDADES ─── ---

UtilsTab:CreateSlider({
   Name = "⚡ Velocidade de Corrida (WalkSpeed)",
   Range = {16, 23}, -- Configurado com o limite máximo em 23
   Increment = 1,
   Suffix = " studs",
   CurrentValue = 16,
   Flag = "WalkSpeedSlider",
   Callback = function(Value)
      currentWalkSpeed = Value
      if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
         LocalPlayer.Character.Humanoid.WalkSpeed = Value
      end
   end
})

UtilsTab:CreateToggle({
   Name = "⏱️ Interação Instantânea (E)",
   CurrentValue = true,
   Flag = "InstantInteract",
   Callback = function(Value)
      instantInteractEnabled = Value
      if not Value then
         for prompt, duration in pairs(originalPromptDurations) do
            if prompt and prompt:IsDescendantOf(game) then
               prompt.HoldDuration = duration
            end
         end
      end
   end
})

local ProximityPromptService = game:GetService("ProximityPromptService")

ProximityPromptService.PromptShown:Connect(function(prompt)
   if instantInteractEnabled then
      if not originalPromptDurations[prompt] then
         originalPromptDurations[prompt] = prompt.HoldDuration
      end
      prompt.HoldDuration = 0
   end
end)

