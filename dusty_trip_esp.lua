-- ESP de itens para A Dusty Trip
-- Toque no botão MENU para abrir

local Players = game:GetService("Players")

local player = Players.LocalPlayer

-- Ajuste conforme os nomes reais dos objetos no jogo
local CATEGORIAS = {
	{ nome = "Combustível", palavras = { "gas", "fuel", "oil", "water" }, ligado = true },
	{ nome = "Peças", palavras = { "battery", "engine", "radiator", "wheel", "tire" }, ligado = true },
	{ nome = "Armas", palavras = { "ammo", "gun" }, ligado = true },
	{ nome = "Comida", palavras = { "food" }, ligado = true },
}
local DISTANCIAS = { 100, 300, 1500 }
local DISTANCIA_MAX = 300

if getgenv().DustyCleanup then
	getgenv().DustyCleanup()
end

local ativo = true
local rodando = true
local marcas = {}

local function categoriaDe(obj)
	if not obj:IsA("Model") then
		return nil
	end
	local nome = obj.Name:lower()
	for _, categoria in ipairs(CATEGORIAS) do
		for _, palavra in ipairs(categoria.palavras) do
			if nome:find(palavra, 1, true) then
				return categoria
			end
		end
	end
	return nil
end

local function criarMarca(modelo, categoria)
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
	marcas[modelo] = { gui = gui, texto = texto, parte = parte, categoria = categoria }
end

local function remover(modelo)
	if marcas[modelo] then
		marcas[modelo].gui:Destroy()
		marcas[modelo] = nil
	end
end

local menu = Instance.new("ScreenGui")
menu.Name = "DustyMenu"
menu.ResetOnSpawn = false
menu.DisplayOrder = 100
menu.Parent = player:WaitForChild("PlayerGui")

local function criarBotao(pai, texto, posicao)
	local botao = Instance.new("TextButton")
	botao.Size = UDim2.fromOffset(150, 32)
	botao.Position = posicao
	botao.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	botao.TextColor3 = Color3.new(1, 1, 1)
	botao.TextSize = 14
	botao.Text = texto
	botao.Parent = pai
	Instance.new("UICorner").Parent = botao
	return botao
end

local abrir = criarBotao(menu, "MENU", UDim2.new(0.5, -40, 0, 60))
abrir.Size = UDim2.fromOffset(80, 30)

local painel = Instance.new("Frame")
painel.Size = UDim2.fromOffset(150, 220)
painel.Position = UDim2.new(0.5, -75, 0, 96)
painel.BackgroundTransparency = 1
painel.Visible = false
painel.Parent = menu

abrir.Activated:Connect(function()
	painel.Visible = not painel.Visible
end)

local geral = criarBotao(painel, "ESP: ON", UDim2.fromOffset(0, 0))
geral.Activated:Connect(function()
	ativo = not ativo
	geral.Text = "ESP: " .. (ativo and "ON" or "OFF")
end)

local alcance = criarBotao(painel, "Alcance: " .. DISTANCIA_MAX .. "m", UDim2.fromOffset(0, 36))
local indice = 2
alcance.Activated:Connect(function()
	indice = indice % #DISTANCIAS + 1
	DISTANCIA_MAX = DISTANCIAS[indice]
	alcance.Text = "Alcance: " .. DISTANCIA_MAX .. "m"
end)

for i, categoria in ipairs(CATEGORIAS) do
	local botao = criarBotao(painel, categoria.nome .. ": ON", UDim2.fromOffset(0, 36 + i * 36))
	botao.Activated:Connect(function()
		categoria.ligado = not categoria.ligado
		botao.Text = categoria.nome .. ": " .. (categoria.ligado and "ON" or "OFF")
	end)
end

getgenv().DustyCleanup = function()
	rodando = false
	menu:Destroy()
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
				local categoria = not marcas[obj] and categoriaDe(obj)
				if categoria then
					criarMarca(obj, categoria)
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
				marca.gui.Enabled = ativo and marca.categoria.ligado and dist <= DISTANCIA_MAX
				marca.texto.Text = string.format("%s [%dm]", modelo.Name, math.floor(dist))
			end
		end
		task.wait(0.5)
	end
end)
