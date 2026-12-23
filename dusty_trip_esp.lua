-- ESP de itens para A Dusty Trip
-- RightShift liga/desliga

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- Ajuste conforme os nomes reais dos objetos no jogo
local PALAVRAS = { "gas", "fuel", "oil", "water", "battery", "engine", "radiator", "wheel", "tire", "food", "ammo", "gun" }
local DISTANCIA_MAX = 1500

if getgenv().DustyCleanup then
	getgenv().DustyCleanup()
end

local ativo = true
local rodando = true
local marcas = {}

local function ehItem(obj)
	if not obj:IsA("Model") then
		return false
	end
	local nome = obj.Name:lower()
	for _, palavra in ipairs(PALAVRAS) do
		if nome:find(palavra, 1, true) then
			return true
		end
	end
	return false
end

local function criarMarca(modelo)
	local parte = modelo.PrimaryPart or modelo:FindFirstChildWhichIsA("BasePart", true)
	if not parte then
		return
	end

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(150, 30)
	gui.AlwaysOnTop = true
	gui.Adornee = parte

	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.TextColor3 = Color3.fromRGB(255, 220, 90)
	texto.TextStrokeTransparency = 0
	texto.TextSize = 14
	texto.Parent = gui

	gui.Parent = player:WaitForChild("PlayerGui")
	gui.ResetOnSpawn = false
	marcas[modelo] = { gui = gui, texto = texto, parte = parte }
end

local function remover(modelo)
	if marcas[modelo] then
		marcas[modelo].gui:Destroy()
		marcas[modelo] = nil
	end
end

local tecla = UserInputService.InputBegan:Connect(function(input, processado)
	if not processado and input.KeyCode == Enum.KeyCode.RightShift then
		ativo = not ativo
	end
end)

getgenv().DustyCleanup = function()
	rodando = false
	tecla:Disconnect()
	for modelo in pairs(marcas) do
		remover(modelo)
	end
end

task.spawn(function()
	local contador = 0
	while rodando do
		-- varredura completa a cada 3 segundos
		if contador % 6 == 0 then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if not marcas[obj] and ehItem(obj) then
					criarMarca(obj)
				end
			end
		end
		contador += 1

		local camera = workspace.CurrentCamera
		for modelo, marca in pairs(marcas) do
			if not modelo:IsDescendantOf(workspace) or not marca.parte.Parent then
				remover(modelo)
			else
				local dist = (marca.parte.Position - camera.CFrame.Position).Magnitude
				marca.gui.Enabled = ativo and dist <= DISTANCIA_MAX
				marca.texto.Text = string.format("%s [%dm]", modelo.Name, math.floor(dist))
			end
		end
		task.wait(0.5)
	end
end)
