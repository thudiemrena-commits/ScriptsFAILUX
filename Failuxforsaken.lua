--!strict
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Mouse = LocalPlayer:GetMouse()

--------------------------------------------------------------------------------
-- HỆ THỐNG ĐỢI 8 GIÂY & CHỮ CHROME "meomeostaylike" (Giữ nguyên từ bản cũ)
--------------------------------------------------------------------------------
local IntroGui = Instance.new("ScreenGui")
IntroGui.Name = "MeomeoIntroGui"
IntroGui.ResetOnSpawn = false

pcall(function() IntroGui.Parent = CoreGui end)
if not IntroGui.Parent then IntroGui.Parent = PlayerGui end

local TextLabel = Instance.new("TextLabel")
TextLabel.Size = UDim2.new(0, 400, 0, 50)
TextLabel.Position = UDim2.new(0.5, -200, 0, 30)
TextLabel.BackgroundTransparency = 1
TextLabel.Text = "meomeostaylike"
TextLabel.Font = Enum.Font.FredokaOne
TextLabel.TextSize = 38
TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TextLabel.TextStrokeTransparency = 0.3
TextLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
TextLabel.Parent = IntroGui

local rgbConnection: RBXScriptConnection? = nil
rgbConnection = RunService.RenderStepped:Connect(function()
	local hue = (tick() % 3) / 3
	TextLabel.TextColor3 = Color3.fromHSV(hue, 0.9, 1)
end)

task.wait(8)

if rgbConnection then rgbConnection:Disconnect() rgbConnection = nil end
IntroGui:Destroy()

--------------------------------------------------------------------------------
-- Cấu hình UI và Trạng thái mới
--------------------------------------------------------------------------------
local MENU_BG_COLOR = Color3.fromRGB(15, 15, 15)
local MENU_BORDER_COLOR = Color3.fromRGB(138, 43, 226)
local TEXT_COLOR = Color3.fromRGB(240, 240, 240)
local BUTTON_COLOR = Color3.fromRGB(30, 30, 30)
local ACTIVE_COLOR = Color3.fromRGB(45, 20, 20)

-- Biến lưu trạng thái tính năng mới
local barrierCenter: Vector3? = nil
local barrierVisual: Part? = nil
local targetPlayer: Player? = nil
local targetVisual: Part? = nil

local isBarrierActive = false
local isGhimActive = false
local isAntiKetActive = false
local clickToGhimMode = false

local trackConnection: RBXScriptConnection? = nil
local touchConnection: RBXScriptConnection? = nil
local antiKetConnection: RBXScriptConnection? = nil

--------------------------------------------------------------------------------
-- Giao diện người dùng (UI Creation)
--------------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomMenuGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- NÚT BẬT TẮT "m15" Ở CHÍNH GIỮA TRÊN CÙNG MÀN HÌNH
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "m15_Toggle"
ToggleButton.Size = UDim2.new(0, 50, 0, 50)
ToggleButton.Position = UDim2.new(0.5, -25, 0, 10)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ToggleButton.Text = "m15"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextSize = 18
ToggleButton.Parent = ScreenGui

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(255, 255, 255)
ToggleStroke.Thickness = 2
ToggleStroke.Parent = ToggleButton

-- Khung Menu chính
local MainMenu = Instance.new("Frame")
MainMenu.Name = "MainMenu"
MainMenu.Size = UDim2.new(0, 420, 0, 150)
MainMenu.Position = UDim2.new(0.5, -210, 0.4, -75)
MainMenu.BackgroundColor3 = MENU_BG_COLOR
MainMenu.BorderSizePixel = 0
MainMenu.Active = true
MainMenu.Visible = true
MainMenu.Parent = ScreenGui

local MenuStroke = Instance.new("UIStroke")
MenuStroke.Color = MENU_BORDER_COLOR
MenuStroke.Thickness = 2
MenuStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MenuStroke.Parent = MainMenu

-- Xử lý bật tắt Menu bằng nút m15
ToggleButton.MouseButton1Click:Connect(function()
	MainMenu.Visible = not MainMenu.Visible
end)

-- Khung trên chứa Nút Số 4 (Kéo dài gần bằng Menu)
local TopButtonContainer = Instance.new("Frame")
TopButtonContainer.Name = "TopButtonContainer"
TopButtonContainer.Size = UDim2.new(1, -20, 0, 35)
TopButtonContainer.Position = UDim2.new(0, 10, 0, 10)
TopButtonContainer.BackgroundTransparency = 1
TopButtonContainer.Parent = MainMenu

-- Khung dưới chứa Hàng 3 nút nằm ngang
local ButtonContainer = Instance.new("Frame")
ButtonContainer.Name = "ButtonContainer"
ButtonContainer.Size = UDim2.new(1, -20, 0, 35)
ButtonContainer.Position = UDim2.new(0, 10, 0, 55)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Parent = MainMenu

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.FillDirection = Enum.FillDirection.Horizontal
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 10)
UIListLayout.Parent = ButtonContainer

-- Thanh kéo Menu ở dưới cùng (Drag Bar)
local DragBar = Instance.new("Frame")
DragBar.Name = "DragBar"
DragBar.Size = UDim2.new(1, 0, 0, 15)
DragBar.Position = UDim2.new(0, 0, 1, -15)
DragBar.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
DragBar.BorderSizePixel = 0
DragBar.Parent = MainMenu

local DragStroke = Instance.new("UIStroke")
DragStroke.Color = MENU_BORDER_COLOR
DragStroke.Thickness = 1
DragStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
DragStroke.Parent = DragBar

local DragLabel = Instance.new("TextLabel")
DragLabel.Size = UDim2.new(1, 0, 1, 0)
DragLabel.BackgroundTransparency = 1
DragLabel.Text = "=== GIỮ ĐỂ KÉO MENU ==="
DragLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
DragLabel.TextSize = 10
DragLabel.Font = Enum.Font.SourceSansBold
DragLabel.Parent = DragBar

--------------------------------------------------------------------------------
-- Tính năng kéo thả Menu (Drag System)
--------------------------------------------------------------------------------
local dragging = false
local dragInput: InputObject? = nil
local dragStart: Vector3 = Vector3.new()
local startPos = UDim2.new()

DragBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = MainMenu.Position
		
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

DragBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		MainMenu.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

--------------------------------------------------------------------------------
-- Hàm tạo Vòng tròn Visual Chức năng mới
--------------------------------------------------------------------------------
local function createVisualRing(position: Vector3, size: number, color: Color3): Part
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.2, size, size) 
	part.Color = color
	part.Material = Enum.Material.Neon 
	part.Transparency = 0.4
	part.Anchored = true
	part.CanCollide = false
	part.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	part.Parent = workspace
	return part
end

--------------------------------------------------------------------------------
-- Khởi tạo các nút chức năng đúng yêu cầu form dáng
--------------------------------------------------------------------------------

-- NÚT 4: Dài bằng menu nằm trên riêng biệt
local btn4 = Instance.new("TextButton")
btn4.Name = "Btn4"
btn4.Size = UDim2.new(1, 0, 1, 0)
btn4.BackgroundColor3 = BUTTON_COLOR
btn4.Text = "Chống Kẹt Tường/Sàn: TẮT"
btn4.TextColor3 = TEXT_COLOR
btn4.TextSize = 13
btn4.Font = Enum.Font.SourceSansBold
btn4.Parent = TopButtonContainer

local btn4Corner = Instance.new("UICorner")
btn4Corner.CornerRadius = UDim.new(0, 8)
btn4Corner.Parent = btn4

local btn4Stroke = Instance.new("UIStroke")
btn4Stroke.Color = MENU_BORDER_COLOR
btn4Stroke.Thickness = 1.5
btn4Stroke.Parent = btn4

-- Hàm tạo nhanh 3 nút hàng ngang phía dưới
local function createBottomButton(name: string, text: string, order: number)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Size = UDim2.new(0, 125, 1, 0)
	button.BackgroundColor3 = BUTTON_COLOR
	button.Text = text
	button.TextColor3 = TEXT_COLOR
	button.TextSize = 12
	button.Font = Enum.Font.SourceSansBold
	button.LayoutOrder = order
	button.Parent = ButtonContainer

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button

	local stroke = Instance.new("UIStroke")
	stroke.Color = MENU_BORDER_COLOR
	stroke.Thickness = 1
	stroke.Parent = button
	
	return button
end

local btn1 = createBottomButton("Btn1", "Tạo Kết Giới", 1)
local btn2 = createBottomButton("Btn2", "Ghim Người Chơi", 2)
local btn3 = createBottomButton("Btn3", "Xóa Tọa Độ", 3)

--------------------------------------------------------------------------------
-- LOGIC TÍNH NĂNG CHÍNH
--------------------------------------------------------------------------------

-- Dọn dẹp an toàn hệ thống tọa độ
local function clearAllData()
	if barrierVisual then barrierVisual:Destroy() barrierVisual = nil end
	if targetVisual then targetVisual:Destroy() targetVisual = nil end
	if trackConnection then trackConnection:Disconnect() trackConnection = nil end
	
	barrierCenter = nil
	targetPlayer = nil
	isBarrierActive = false
	isGhimActive = false
	clickToGhimMode = false
	
	btn1.Text = "Tạo Kết Giới"
	btn1.BackgroundColor3 = BUTTON_COLOR
	btn2.Text = "Ghim Người Chơi"
	btn2.BackgroundColor3 = BUTTON_COLOR
end

-- TÍNH NĂNG 1: Tạo Kết Giới (Vòng tròn siêu to x=100, z=100)
btn1.MouseButton1Click:Connect(function()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: Part?
	if not hrp then return end
	
	isBarrierActive = not isBarrierActive
	if isBarrierActive then
		barrierCenter = hrp.Position - Vector3.new(0, 2.8, 0)
		barrierVisual = createVisualRing(barrierCenter, 100, Color3.fromRGB(138, 43, 226))
		btn1.Text = "Kết Giới: ĐANG BẬT"
		btn1.BackgroundColor3 = ACTIVE_COLOR
	else
		if barrierVisual then barrierVisual:Destroy() barrierVisual = nil end
		barrierCenter = nil
		btn1.Text = "Tạo Kết Giới"
		btn1.BackgroundColor3 = BUTTON_COLOR
	end
end)

-- TÍNH NĂNG 2: Click Ghim người chơi (Vòng tròn size 40 bám theo)
btn2.MouseButton1Click:Connect(function()
	if not isBarrierActive then
		btn2.Text = "Hãy Bật Kết Giới Trước!"
		task.wait(1.5)
		btn2.Text = "Ghim Người Chơi"
		return
	end

	clickToGhimMode = not clickToGhimMode
	if clickToGhimMode then
		btn2.Text = "Click Vào Ai Đó..."
		btn2.BackgroundColor3 = ACTIVE_COLOR
	else
		btn2.Text = "Ghim Người Chơi"
		btn2.BackgroundColor3 = BUTTON_COLOR
	end
end)

Mouse.Button1Down:Connect(function()
	if not clickToGhimMode or not isBarrierActive then return end
	local target = Mouse.Target
	if not target then return end
	
	local model = target:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChild("HumanoidRootPart") then
		local clickedPlr = Players:GetPlayerFromCharacter(model)
		if clickedPlr and clickedPlr ~= LocalPlayer then
			targetPlayer = clickedPlr
			clickToGhimMode = false
			isGhimActive = true
			btn2.Text = "Đang Ghim: " .. clickedPlr.Name
			btn2.BackgroundColor3 = ACTIVE_COLOR
			
			if targetVisual then targetVisual:Destroy() end
			if trackConnection then trackConnection:Disconnect() end
			
			local targetHrp = model.HumanoidRootPart :: Part?
			if targetHrp then
				targetVisual = createVisualRing(targetHrp.Position - Vector3.new(0, 2.8, 0), 40, Color3.fromRGB(0, 255, 255))
			end
			
			trackConnection = RunService.PostSimulation:Connect(function()
				if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") and targetVisual then
					local tHrp = targetPlayer.Character.HumanoidRootPart :: Part?
					if tHrp then
						local pos = tHrp.Position - Vector3.new(0, 2.8, 0)
						targetVisual.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
					end
				else
					if targetVisual then targetVisual:Destroy() targetVisual = nil end
					if trackConnection then trackConnection:Disconnect() trackConnection = nil end
					btn2.Text = "Ghim Người Chơi"
					btn2.BackgroundColor3 = BUTTON_COLOR
					isGhimActive = false
				end
			end)
		end
	end
end)

-- CHỨC NĂNG 3: Chạm vòng ghim -> Tele đến vị trí xa nhất đối với mục tiêu nhưng nằm trong kết giới an toàn
touchConnection = RunService.Heartbeat:Connect(function()
	if not isBarrierActive or not isGhimActive or not barrierCenter or not targetPlayer or not targetPlayer.Character then return end
	
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: Part?
	local targetHrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart") :: Part?
	if not hrp or not targetHrp then return end
	
	local distToTarget = (hrp.Position - targetHrp.Position).Magnitude
	
	if distToTarget <= 20 then
		local direction = (barrierCenter - targetHrp.Position).Unit
		if direction.Magnitude == 0 or direction ~= direction then 
			direction = Vector3.new(1, 0, 0) 
		end
		
		local maxSafePosition = barrierCenter + (direction * 48)
		hrp.CFrame = CFrame.new(maxSafePosition.X, hrp.Position.Y, maxSafePosition.Z)
	end
end)

-- CHỨC NĂNG 4: Tự Động Kiểm Tra Và Chống Kẹt Khối Block/Sàn/Tường
btn4.MouseButton1Click:Connect(function()
	isAntiKetActive = not isAntiKetActive
	if isAntiKetActive then
		btn4.Text = "Chống Kẹt Tường/Sàn: ĐANG BẬT"
		btn4.BackgroundColor3 = ACTIVE_COLOR
		
		antiKetConnection = RunService.Heartbeat:Connect(function()
			if not isBarrierActive or not barrierCenter then return end
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart") :: Part?
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not hrp or not hum or hum.Health <= 0 then return end
			
			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.FilterDescendantsInstances = {char, barrierVisual, targetVisual}
			
			local partsInside = workspace:GetPartBoundsInBox(hrp.CFrame, Vector3.new(2.2, 3, 2.2), overlapParams)
			
			local isStuck = false
			for _, part in ipairs(partsInside) do
				if part.CanCollide and not part.Locked then
					isStuck = true
					break
				end
			end
			
			if isStuck then
				local randomAngle = math.rad(math.random(0, 360))
				local randomRadius = math.random(5, 45)
				local offsetX = math.cos(randomAngle) * randomRadius
				local offsetZ = math.sin(randomAngle) * randomRadius
				
				local escapePos = barrierCenter + Vector3.new(offsetX, hrp.Position.Y - barrierCenter.Y, offsetZ)
				hrp.CFrame = CFrame.new(escapePos)
			end
		end)
	else
		btn4.Text = "Chống Kẹt Tường/Sàn: TẮT"
		btn4.BackgroundColor3 = BUTTON_COLOR
		if antiKetConnection then antiKetConnection:Disconnect() antiKetConnection = nil end
	end
end)

-- NÚT 3: Xóa Tọa Độ
btn3.MouseButton1Click:Connect(function()
	clearAllData()
	btn3.Text = "Đã Xóa Sạch!"
	task.wait(1)
	btn3.Text = "Xóa Tọa Độ"
end)

