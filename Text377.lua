--------------------------------------------------
-- TOGGLE
--------------------------------------------------
if getgenv().ESP_FOOD then
	getgenv().ESP_FOOD = false

	local itemsFolder = workspace:FindFirstChild("Map")
	and workspace.Map:FindFirstChild("Util")
	and workspace.Map.Util:FindFirstChild("Items")

	if itemsFolder then
		for _, v in pairs(itemsFolder:GetDescendants()) do
			if v.Name == "ESP_FOOD" then
				v:Destroy()
			end
		end
	end

	return
end

getgenv().ESP_FOOD = true
--------------------------------------------------

repeat task.wait() until game:IsLoaded()

local itemsFolder = workspace:WaitForChild("Map")
	:WaitForChild("Util")
	:WaitForChild("Items")

local validNames = {
	["Cake"] = true,
	["Burger"] = true,
	["Cola"] = true,
	["Hotdog"] = true,
	["Ham"] = true
}

--------------------------------------------------
-- REMOVE
--------------------------------------------------
local function removeESP(part)
	local esp = part:FindFirstChild("ESP_FOOD")
	if esp then
		esp:Destroy()
	end
end

--------------------------------------------------
-- CREATE
--------------------------------------------------
local function createESP(tool)

	if not getgenv().ESP_FOOD then return end
	if not validNames[tool.Name] then return end

	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then return end

	if handle:FindFirstChild("ESP_FOOD") then return end

	local box = Instance.new("BoxHandleAdornment")
	box.Name = "ESP_FOOD"
	box.Adornee = handle
	box.AlwaysOnTop = true
	box.ZIndex = 10
	box.Size = handle.Size
	box.Color3 = Color3.fromRGB(255,170,0)
	box.Transparency = 0.5
	box.Parent = handle

	--------------------------------------------------
	-- 🔥 auto limpiar si se mueve
	--------------------------------------------------
	tool.AncestryChanged:Connect(function()
		if not getgenv().ESP_FOOD then
			removeESP(handle)
			return
		end

		if tool.Parent ~= itemsFolder then
			removeESP(handle)
		end
	end)
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------
local function updateTool(tool)
	if not tool:IsA("Tool") then return end

	local handle = tool:FindFirstChild("Handle")
	if not handle then return end

	if tool.Parent == itemsFolder then
		createESP(tool)
	else
		removeESP(handle)
	end
end

--------------------------------------------------
-- EXISTENTES
--------------------------------------------------
for _, tool in pairs(itemsFolder:GetChildren()) do
	updateTool(tool)
end

--------------------------------------------------
-- NUEVOS
--------------------------------------------------
itemsFolder.ChildAdded:Connect(function(tool)
	task.wait(0.2)
	updateTool(tool)
end)
