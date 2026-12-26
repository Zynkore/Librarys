-- By ChatGPT
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local PlayerGui = game:GetService("CoreGui") -- Original service: PlayerGui

local Drawing = {}
local Objects = {}
local Root = Instance.new("ScreenGui")
Root.Name = "Drawing"
Root.ResetOnSpawn = false
Root.IgnoreGuiInset = true
Root.DisplayOrder = 1000
Root.Parent = PlayerGui

local SharedFields = {
	Visible = "boolean",
	ZIndex = "number",
	Transparency = "number",
	Color = "Color3"
}

local ShapeFields = {
	Line = {
		From = "Vector2",
		To = "Vector2",
		Thickness = "number"
	},
	Text = {
		Text = "string",
		Font = "number",
		Size = "number",
		Position = "Vector2",
		Center = "boolean",
		Outline = "boolean",
		OutlineColor = "Color3"
	},
	Image = {
		Data = "string",
		Size = "Vector2",
		Position = "Vector2",
		Rounding = "number"
	},
	Circle = {
		Radius = "number",
		Position = "Vector2",
		Thickness = "number",
		Filled = "boolean"
	},
	Square = {
		Size = "Vector2",
		Position = "Vector2",
		Thickness = "number",
		Filled = "boolean"
	},
	Quad = {
		PointA = "Vector2",
		PointB = "Vector2",
		PointC = "Vector2",
		PointD = "Vector2",
		Thickness = "number"
	},
	Triangle = {
		PointA = "Vector2",
		PointB = "Vector2",
		PointC = "Vector2",
		Thickness = "number"
	}
}

Drawing.Fonts = {
	UI = 0,
	System = 1,
	Plex = 2,
	Monospace = 3
}

Drawing.Font = Drawing.Fonts

local Fonts = {
	[0] = Enum.Font.SourceSans,
	[1] = Enum.Font.Arial,
	[2] = Enum.Font.Gotham,
	[3] = Enum.Font.RobotoMono
}

local function Clear(Record)
	for _, Visual in ipairs(Record.Visuals) do
		Visual:Destroy()
	end
	table.clear(Record.Visuals)
end

local function CreateFrame(Record)
	local Frame = Instance.new("Frame")
	Frame.Name = "Drawing" .. Record.Kind
	Frame.BorderSizePixel = 0
	Frame.Parent = Root
	table.insert(Record.Visuals, Frame)
	return Frame
end

local function Segment(Record, A, B)
	local Props = Record.Properties
	local Frame = CreateFrame(Record)
	local Delta = B - A

	Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	Frame.Position = UDim2.fromOffset(
		(A.X + B.X) / 2,
		(A.Y + B.Y) / 2
	)
	Frame.Size = UDim2.fromOffset(
		Delta.Magnitude,
		Props.Thickness
	)
	Frame.Rotation = math.deg(math.atan2(Delta.Y, Delta.X))
	Frame.BackgroundColor3 = Props.Color
	Frame.BackgroundTransparency = 1 - Props.Transparency
	Frame.ZIndex = Props.ZIndex
end

local function Redraw(Record)
	Clear(Record)

	local Props = Record.Properties
	local Kind = Record.Kind

	if not Record.Alive or not Props.Visible then
		return
	end

	if Kind == "Line" then
		Segment(Record, Props.From, Props.To)

	elseif Kind == "Square" or Kind == "Circle" then
		local Frame = CreateFrame(Record)
		local Size = Props.Size
		local Position = Props.Position

		if Kind == "Circle" then
			Size = Vector2.new(Props.Radius * 2, Props.Radius * 2)
			Position -= Size / 2
			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(1, 0)
			Corner.Parent = Frame
		end

		Frame.Position = UDim2.fromOffset(Position.X, Position.Y)
		Frame.Size = UDim2.fromOffset(Size.X, Size.Y)
		Frame.BackgroundColor3 = Props.Color
		Frame.BackgroundTransparency = Props.Filled
			and (1 - Props.Transparency) or 1
		Frame.ZIndex = Props.ZIndex

		if not Props.Filled then
			local Stroke = Instance.new("UIStroke")
			Stroke.Color = Props.Color
			Stroke.Thickness = Props.Thickness
			Stroke.Transparency = 1 - Props.Transparency
			Stroke.Parent = Frame
		end

	elseif Kind == "Text" then
		local Label = Instance.new("TextLabel")
		Label.Name = "DrawingText"
		Label.BackgroundTransparency = 1
		Label.Text = Props.Text
		Label.TextColor3 = Props.Color
		Label.TextTransparency = 1 - Props.Transparency
		Label.TextStrokeColor3 = Props.OutlineColor
		Label.TextStrokeTransparency = Props.Outline
			and (1 - Props.Transparency) or 1
		Label.Font = Fonts[Props.Font] or Fonts[0]
		Label.TextSize = Props.Size
		Label.TextXAlignment = Props.Center
			and Enum.TextXAlignment.Center
			or Enum.TextXAlignment.Left

		local Bounds = TextService:GetTextSize(
			Props.Text,
			Props.Size,
			Label.Font,
			Vector2.new(100000, 100000)
		)

		Label.Size = UDim2.fromOffset(Bounds.X + 2, Bounds.Y + 2)
		Label.Position = UDim2.fromOffset(
			Props.Position.X - (Props.Center and Bounds.X / 2 or 0),
			Props.Position.Y
		)
		Label.ZIndex = Props.ZIndex
		Label.Parent = Root
		table.insert(Record.Visuals, Label)

	elseif Kind == "Image" then
		local Image = Instance.new("ImageLabel")
		Image.Name = "DrawingImage"
		Image.BackgroundTransparency = 1
		Image.Image = Props.Data
		Image.ImageColor3 = Props.Color
		Image.ImageTransparency = 1 - Props.Transparency
		Image.Size = UDim2.fromOffset(Props.Size.X, Props.Size.Y)
		Image.Position = UDim2.fromOffset(Props.Position.X, Props.Position.Y)
		Image.ZIndex = Props.ZIndex
		Image.Parent = Root
		table.insert(Record.Visuals, Image)

		if Props.Rounding > 0 then
			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(0, Props.Rounding)
			Corner.Parent = Image
		end

	elseif Kind == "Triangle" or Kind == "Quad" then
		local Points = {
			Props.PointA,
			Props.PointB,
			Props.PointC
		}

		if Kind == "Quad" then
			table.insert(Points, Props.PointD)
		end

		for Index, Point in ipairs(Points) do
			Segment(Record, Point, Points[Index % #Points + 1])
		end
	end
end

function Drawing.new(Kind)
	assert(ShapeFields[Kind], "Unknown Drawing type")

	local Record = {
		Alive = true,
		Kind = Kind,
		Visuals = {},
		Properties = {
			Visible = false,
			ZIndex = 1,
			Transparency = 1,
			Color = Color3.new(1, 1, 1),
			Thickness = 1,
			Filled = false,
			Position = Vector2.zero,
			Size = Kind == "Text" and 16 or Vector2.zero,
			Radius = 0,
			From = Vector2.zero,
			To = Vector2.zero,
			PointA = Vector2.zero,
			PointB = Vector2.zero,
			PointC = Vector2.zero,
			PointD = Vector2.zero,
			Text = "",
			Font = 0,
			Center = false,
			Outline = false,
			OutlineColor = Color3.new(),
			Data = "",
			Rounding = 0
		}
	}

	local Object = {}
	local Methods = {}

	function Methods:Destroy()
		if not Record.Alive then return end
		Record.Alive = false
		Clear(Record)
		Objects[Object] = nil
	end

	Methods.Remove = Methods.Destroy

	setmetatable(Object, {
		__index = function(_, Key)
			if Methods[Key] then
				return Methods[Key]
			end
			if Key == "__OBJECT_EXISTS" then
				return Record.Alive
			end
			if Key == "TextBounds" and Kind == "Text" then
				local Props = Record.Properties
				return TextService:GetTextSize(
					Props.Text,
					Props.Size,
					Fonts[Props.Font] or Fonts[0],
					Vector2.new(100000, 100000)
				)
			end
			assert(SharedFields[Key] or ShapeFields[Kind][Key], "Unknown Drawing property")
			return Record.Properties[Key]
		end,
		__newindex = function(_, Key, Value)
			assert(Record.Alive, "Drawing object was destroyed")
			local Expected = SharedFields[Key] or ShapeFields[Kind][Key]
			assert(Expected, "Unknown Drawing property")
			assert(typeof(Value) == Expected, "Drawing property type mismatch")

			if Key == "Transparency" then
				assert(Value >= 0 and Value <= 1, "Invalid transparency")
			end

			Record.Properties[Key] = Value
			Redraw(Record)
		end
	})

	Objects[Object] = Record
	return Object
end

function Drawing.isrenderobj(Object)
	return Objects[Object] ~= nil
end

function Drawing.getrenderproperty(Object, Property)
	assert(Objects[Object], "Invalid Drawing object")
	return Object[Property]
end

function Drawing.setrenderproperty(Object, Property, Value)
	assert(Objects[Object], "Invalid Drawing object")
	Object[Property] = Value
end

function Drawing.cleardrawcache()
	for Object in pairs(Objects) do
		Object:Destroy()
	end
end

return Drawing
