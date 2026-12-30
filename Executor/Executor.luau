-- Not tested 👍
local Logo
local Path = "Zynkore Executor"
if isfile(Path .. "/Logo.png") then
	Logo = getcustomasset(Path .. "/Logo.png")
else
	writefile(Path .. "/Logo.png", game:HttpGet("https://raw.githubusercontent.com/Zynkore/Librarys/refs/heads/main/Executor/Images/Logo.png"))
	Logo = getcustomasset(Path .. "/Logo.png")
end
function GetRef(Ref)
	if cloneref then
		return cloneref(Ref)
	elseif clonereference then
		return clonereference(Ref)
	end
	return Ref
end
function New(ClassName, Propertys)
	if ClassName ~= nil then
		local Inst = Instance.new(ClassName)
		for PropName, Value in pairs(Propertys or {}) do
			Inst[PropName] = Value
		end
		return Inst
	end
end
function RandomName(Size)
	local Hash = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*()-_=+[]{};:,.<>?/|~`'"
	local Result = ""
	if typeof(Size) == "number" then
		for i = 1, Size do
			local Random = math.random(1, #Hash)
			Result ..= Hash:sub(Random, Random)
		end
	elseif typeof(Size) == "string" then
		local NewSize = tonumber(Size)
		for i = 1, NewSize do
			local Random = math.random(1, #Hash)
			Result ..= Hash:sub(Random, Random)
		end
	end
	return Result
end
local Base = GetRef((gethui and gethui() or game:GetService("CoreGui")))
local ScreenGui = New("ScreenGui", {
	Name = RandomName(64),
	IgnoreGuiInset = true,
	Parent = Base
})
local Workspace = GetRef(game:GetService("Workspace"))
local CurrentCamera = Workspace.CurrentCamera
local ViewportSize = CurrentCamera.ViewportSize
local Size = Vector2.new(500, 400)
local MaxSize = ViewportSize - Vector2.new(64, 64)
Size = Vector2.new(
	math.clamp(Size.X, 100, MaxSize.X),
	math.clamp(Size.Y, 100, MaxSize.Y)
)
local Background = New("Frame", {
	Name = "Background",
	Size = UDim2.fromOffset(Size.X, Size.Y),
	Position = UDim2.new(0.5, -Size.X / 2, 0.5, -Size.Y / 2),
	BackgroundColor3 = Color3.fromHex("#464646"),
	Parent = ScreenGui
})
New("UIStroke", {
	Color = Color3.fromHex("#363636"),
	Parent = Backrgound
})
local ImagesPath = "Zynkore Executor/Assets/Images"
local Images = {
	["Editor"] = function()
		if isfile(ImagesPath .. "/Editor.png") then
			Images.Editor = getcustomasset(ImagesPath .. "/Editor.png")
		else
			writefile(ImagesPath .. "/Editor.png", game:HttpGet("https://raw.githubusercontent.com/Zynkore/Librarys/refs/heads/main/Executor/Images/Editor.png"))
			Images.Editor = getcustomasset(ImagesPath .. "/Editor.png")
		end
	end,
	["Saved scripts"] = function()
		if isfile(ImagesPath .. "/Saved scripts.png") then
			Images["Saved scripts"] = getcustomasset(ImagesPath .. "/Saved scripts.png")
		else
			writefile(ImagesPath .. "/Saved scripts.png", game:HttpGet("https://raw.githubusercontent.com/Zynkore/Librarys/refs/heads/main/Executor/Images/Saved scripts.png"))
			Images["Saved scripts"] = getcustomasset(ImagesPath .. "/Saved scripts.png")
		end
	end
}
Images.Editor()
Images["Saved scripts"]()
