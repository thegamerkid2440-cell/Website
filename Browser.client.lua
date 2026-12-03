
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local remote = RS:WaitForChild("SpudBrowserRemote")

local function create(class, parent, properties)
    local object = Instance.new(class)

    for key, value in pairs(properties) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

local function round(object)
    create("UICorner", object, {
        CornerRadius = UDim.new(0, 10)
    })
end

local gui = create("ScreenGui", player:WaitForChild("PlayerGui"), {
    Name = "SpudBrowser",
    ResetOnSpawn = false
})

local window = create("Frame", gui, {
    Size = UDim2.fromScale(0.92, 0.78),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(15, 17, 25)
})

round(window)

local function button(text, position, size)
    local b = create("TextButton", window, {
        Text = text,
        Position = position,
        Size = size,
        TextColor3 = Color3.new(1, 1, 1),
        BackgroundColor3 = Color3.fromRGB(80, 65, 210),
        Font = Enum.Font.GothamBold,
        TextSize = 14
    })

    round(b)
    return b
end

local address = create("TextBox", window, {
    Size = UDim2.new(1, -150, 0, 38),
    Position = UDim2.fromOffset(100, 10),
    Text = "spud://home",
    PlaceholderText = "Enter address...",
    ClearTextOnFocus = false,
    TextColor3 = Color3.new(1, 1, 1),
    BackgroundColor3 = Color3.fromRGB(35, 38, 50),
    Font = Enum.Font.Gotham,
    TextSize = 14
})

round(address)

local back = button("<", UDim2.fromOffset(8, 10),
    UDim2.fromOffset(26, 38))

local forward = button(">", UDim2.fromOffset(38, 10),
    UDim2.fromOffset(26, 38))

local refresh = button("R", UDim2.fromOffset(68, 10),
    UDim2.fromOffset(26, 38))

local go = button("GO", UDim2.new(1, -45, 0, 10),
    UDim2.fromOffset(38, 38))

local title = create("TextLabel", window, {
    Size = UDim2.new(1, -20, 0, 48),
    Position = UDim2.fromOffset(10, 55),
    BackgroundTransparency = 1,
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 24,
    TextWrapped = true
})

local scroll = create("ScrollingFrame", window, {
    Size = UDim2.new(1, -24, 1, -120),
    Position = UDim2.fromOffset(12, 105),
    BackgroundColor3 = Color3.fromRGB(25, 28, 40),
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 5
})

round(scroll)

local content = create("TextLabel", scroll, {
    Size = UDim2.new(1, -20, 0, 0),
    Position = UDim2.fromOffset(10, 10),
    AutomaticSize = Enum.AutomaticSize.Y,
    TextWrapped = true,
    RichText = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    BackgroundTransparency = 1,
    TextColor3 = Color3.fromRGB(220, 220, 235),
    TextSize = 17,
    Font = Enum.Font.Gotham
})

local history = {}
local current = 0
local loading = false

local function navigate(url, save)
    if loading then return end

    loading = true
    title.Text = "Loading..."

    local success, page = pcall(function()
        return remote:InvokeServer(url)
    end)

    loading = false

    if success and type(page) == "table" then
        title.Text = page.title or "Untitled"
        content.Text = page.body or ""
        address.Text = url
        scroll.CanvasPosition = Vector2.zero

        if save then
            for i = #history, current + 1, -1 do
                table.remove(history, i)
            end

            table.insert(history, url)
            current = #history
        end
    else
        title.Text = "Connection failed"
        content.Text = "Check the server script."
    end
end

go.Activated:Connect(function()
    navigate(address.Text, true)
end)

address.FocusLost:Connect(function(enter)
    if enter then
        navigate(address.Text, true)
    end
end)

back.Activated:Connect(function()
    if not loading and current > 1 then
        current -= 1
        navigate(history[current], false)
    end
end)

forward.Activated:Connect(function()
    if not loading and current < #history then
        current += 1
        navigate(history[current], false)
    end
end)

refresh.Activated:Connect(function()
    navigate(address.Text, false)
end)

navigate("spud://home", true)
