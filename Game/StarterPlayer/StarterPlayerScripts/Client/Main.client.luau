--!strict
-- Phase 1 client: keeps a read-only copy of the player's data and shows a plain debug HUD.
-- The real HUD (from the Figma design) replaces the HUD part in Phase 7.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NumberFormat = require(ReplicatedStorage.Modules.NumberFormat)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local playerDataRemote = remotes:WaitForChild("PlayerData") :: RemoteEvent
local teleportHomeRemote = remotes:WaitForChild("TeleportHome") :: RemoteEvent

local data: { [string]: any } = {}

local gui = Instance.new("ScreenGui")
gui.Name = "DebugHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false

local list = Instance.new("Frame")
list.Name = "Stats"
list.AnchorPoint = Vector2.new(0, 0.5)
list.Position = UDim2.new(0, 12, 0.5, 0)
list.Size = UDim2.fromOffset(190, 0)
list.AutomaticSize = Enum.AutomaticSize.Y
list.BackgroundTransparency = 1
list.Parent = gui
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local function makeRow(name: string, color: Color3, order: number): TextLabel
	local row = Instance.new("TextLabel")
	row.Name = name
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = Color3.fromRGB(24, 28, 44)
	row.BackgroundTransparency = 0.15
	row.Font = Enum.Font.GothamBold
	row.TextSize = 17
	row.TextColor3 = color
	row.TextXAlignment = Enum.TextXAlignment.Left
	row.Text = name
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = row
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 12)
	padding.Parent = row
	row.Parent = list
	return row
end

local rows = {
	Farm = makeRow("Farm", Color3.fromRGB(255, 255, 255), 1),
	Coins = makeRow("Coins", Color3.fromRGB(255, 214, 74), 2),
	Gems = makeRow("Gems", Color3.fromRGB(120, 220, 255), 3),
	LegPower = makeRow("LegPower", Color3.fromRGB(255, 130, 110), 4),
	Level = makeRow("Level", Color3.fromRGB(150, 240, 140), 5),
}

local homeButton = Instance.new("TextButton")
homeButton.Name = "Home"
homeButton.LayoutOrder = 6
homeButton.Size = UDim2.new(1, 0, 0, 40)
homeButton.BackgroundColor3 = Color3.fromRGB(64, 170, 90)
homeButton.Font = Enum.Font.GothamBlack
homeButton.TextSize = 18
homeButton.TextColor3 = Color3.new(1, 1, 1)
homeButton.Text = "GO TO MY FARM"
local homeCorner = Instance.new("UICorner")
homeCorner.CornerRadius = UDim.new(0, 10)
homeCorner.Parent = homeButton
homeButton.Parent = list
homeButton.Activated:Connect(function()
	teleportHomeRemote:FireServer()
end)

local function render()
	local farmId = player:GetAttribute("FarmId")
	rows.Farm.Text = if farmId then `Farm #{farmId}` else "Farm: -"
	rows.Coins.Text = `Coins  {NumberFormat.Short(data.Coins or 0)}`
	rows.Gems.Text = `Gems  {NumberFormat.Short(data.Gems or 0)}`
	rows.LegPower.Text = `Leg Power  {NumberFormat.Short(data.LegPower or 0)}`
	rows.Level.Text = `Level  {data.Level or 1}`
end

playerDataRemote.OnClientEvent:Connect(function(kind: string, a: any, b: any)
	if kind == "Snapshot" then
		data = a
	elseif kind == "Set" then
		data[a] = b
	end
	render()
end)
player:GetAttributeChangedSignal("FarmId"):Connect(render)

render()
gui.Parent = player:WaitForChild("PlayerGui")
