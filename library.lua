-- // FTAP UI Library v2.38.1 | Roblox Delta Executor
-- // Author: HammaM | tg:@EGAzr | ds:kykigy
-- // Build: 2026.07.17 | Protocol: BYPASS

local FTAP = {}
FTAP.__index = FTAP
FTAP.Version = "2.38.1"
FTAP.Theme = {
    Background      = Color3.fromRGB(25, 25, 30),
    BackgroundDark  = Color3.fromRGB(18, 18, 23),
    Accent          = Color3.fromRGB(255, 85, 85),
    AccentHover     = Color3.fromRGB(255, 110, 110),
    Text            = Color3.fromRGB(240, 240, 245),
    TextDim         = Color3.fromRGB(160, 160, 170),
    Border          = Color3.fromRGB(45, 45, 55),
    Success         = Color3.fromRGB(85, 255, 130),
    Warning         = Color3.fromRGB(255, 200, 85),
    Error           = Color3.fromRGB(255, 70, 70),
    ToggleOn        = Color3.fromRGB(85, 255, 130),
    ToggleOff       = Color3.fromRGB(60, 60, 70),
    SliderFill      = Color3.fromRGB(255, 85, 85),
    DropdownBg      = Color3.fromRGB(30, 30, 38),
}

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

-- Utility
local function Tween(obj, props, duration, easing, direction)
    duration = duration or 0.25
    easing = easing or Enum.EasingStyle.Quad
    direction = direction or Enum.EasingDirection.Out
    local ti = TweenInfo.new(duration, easing, direction)
    TweenService:Create(obj, ti, props):Play()
end

local function RoundCorner(obj, radius)
    radius = radius or 8
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
    return c
end

local function Stroke(obj, color, thickness)
    thickness = thickness or 1
    color = color or FTAP.Theme.Border
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Parent = obj
    return s
end

local function Shadow(obj)
    local s = Instance.new("ImageLabel")
    s.Name = "Shadow"
    s.BackgroundTransparency = 1
    s.Image = "rbxassetid://1316045217"
    s.ImageColor3 = Color3.fromRGB(0, 0, 0)
    s.ImageTransparency = 0.6
    s.ScaleType = Enum.ScaleType.Slice
    s.SliceCenter = Rect.new(10, 10, 118, 118)
    s.Size = UDim2.new(1, 24, 1, 24)
    s.Position = UDim2.new(0, -12, 0, -12)
    s.ZIndex = obj.ZIndex - 1
    s.Parent = obj
    return s
end

-- Notification System
local NotificationQueue = {}
local NotificationActive = false

function FTAP:Notify(data)
    data = data or {}
    local title = data.Title or "Notification"
    local msg = data.Message or ""
    local dur = data.Duration or 3
    local type_ = data.Type or "Info" -- Info, Success, Warning, Error

    table.insert(NotificationQueue, {Title = title, Message = msg, Duration = dur, Type = type_})
    if not NotificationActive then self:ProcessQueue() end
end

function FTAP:ProcessQueue()
    if #NotificationQueue == 0 then NotificationActive = false; return end
    NotificationActive = true

    local data = table.remove(NotificationQueue, 1)
    local gui = CoreGui:FindFirstChild("FTAPNotifications") or Instance.new("ScreenGui")
    gui.Name = "FTAPNotifications"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = CoreGui

    local holder = gui:FindFirstChild("Holder") or Instance.new("Frame")
    if not gui:FindFirstChild("Holder") then
        holder.Name = "Holder"
        holder.BackgroundTransparency = 1
        holder.Size = UDim2.new(0, 320, 1, -20)
        holder.Position = UDim2.new(1, -340, 0, 10)
        holder.Parent = gui
    end

    local notif = Instance.new("Frame")
    notif.Name = "Notif"
    notif.BackgroundColor3 = FTAP.Theme.Background
    notif.BorderSizePixel = 0
    notif.Size = UDim2.new(1, 0, 0, 0)
    notif.Position = UDim2.new(0, 0, 1, 10)
    notif.ClipsDescendants = true
    notif.Parent = holder
    RoundCorner(notif, 10)
    Stroke(notif)

    local accentMap = {Info = FTAP.Theme.Accent, Success = FTAP.Theme.Success, Warning = FTAP.Theme.Warning, Error = FTAP.Theme.Error}
    local accentColor = accentMap[data.Type] or FTAP.Theme.Accent

    local bar = Instance.new("Frame")
    bar.Name = "Bar"
    bar.BackgroundColor3 = accentColor
    bar.BorderSizePixel = 0
    bar.Size = UDim2.new(0, 4, 1, 0)
    bar.Parent = notif

    local icon = Instance.new("ImageLabel")
    icon.Name = "Icon"
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.new(0, 24, 0, 24)
    icon.Position = UDim2.new(0, 14, 0, 12)
    icon.Image = data.Type == "Success" and "rbxassetid://7072706620" or data.Type == "Warning" and "rbxassetid://7072708977" or data.Type == "Error" and "rbxassetid://7072725008" or "rbxassetid://7072718364"
    icon.ImageColor3 = accentColor
    icon.Parent = notif

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.BackgroundTransparency = 1
    titleLabel.Size = UDim2.new(1, -60, 0, 20)
    titleLabel.Position = UDim2.new(0, 46, 0, 10)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = data.Title
    titleLabel.TextColor3 = FTAP.Theme.Text
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = notif

    local msgLabel = Instance.new("TextLabel")
    msgLabel.Name = "Message"
    msgLabel.BackgroundTransparency = 1
    msgLabel.Size = UDim2.new(1, -60, 0, 36)
    msgLabel.Position = UDim2.new(0, 46, 0, 30)
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.Text = data.Message
    msgLabel.TextColor3 = FTAP.Theme.TextDim
    msgLabel.TextSize = 12
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.TextWrapped = true
    msgLabel.Parent = notif

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.BackgroundTransparency = 1
    closeBtn.Size = UDim2.new(0, 20, 0, 20)
    closeBtn.Position = UDim2.new(1, -28, 0, 10)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Text = "×"
    closeBtn.TextColor3 = FTAP.Theme.TextDim
    closeBtn.TextSize = 18
    closeBtn.Parent = notif

    local progress = Instance.new("Frame")
    progress.Name = "Progress"
    progress.BackgroundColor3 = accentColor
    progress.BorderSizePixel = 0
    progress.Size = UDim2.new(1, 0, 0, 2)
    progress.Position = UDim2.new(0, 0, 1, -2)
    progress.Parent = notif

    -- Animate in
    local targetHeight = math.max(70, msgLabel.TextBounds.Y + 44)
    Tween(notif, {Size = UDim2.new(1, 0, 0, targetHeight)}, 0.35, Enum.EasingStyle.Back)

    -- Progress bar
    Tween(progress, {Size = UDim2.new(0, 0, 0, 2)}, data.Duration, Enum.EasingStyle.Linear)

    closeBtn.MouseButton1Click:Connect(function()
        Tween(notif, {Size = UDim2.new(1, 0, 0, 0)}, 0.25)
        task.wait(0.25)
        notif:Destroy()
        self:ProcessQueue()
    end)

    task.delay(data.Duration, function()
        if notif and notif.Parent then
            Tween(notif, {Size = UDim2.new(1, 0, 0, 0)}, 0.25)
            task.wait(0.25)
            if notif then notif:Destroy() end
            self:ProcessQueue()
        end
    end)
end

-- Create Window
function FTAP:CreateWindow(data)
    data = data or {}
    local title = data.Title or "FTAP | v" .. self.Version
    local subtitle = data.SubTitle or ""

    local gui = Instance.new("ScreenGui")
    gui.Name = "FTAP_" .. HttpService:GenerateGUID(false)
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = CoreGui

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.BackgroundColor3 = self.Theme.Background
    main.BorderSizePixel = 0
    main.Size = UDim2.new(0, 600, 0, 400)
    main.Position = UDim2.new(0.5, -300, 0.5, -200)
    main.Active = true
    main.Draggable = true
    main.Parent = gui
    RoundCorner(main, 12)
    Shadow(main)

    -- Top Bar
    local top = Instance.new("Frame")
    top.Name = "TopBar"
    top.BackgroundColor3 = self.Theme.BackgroundDark
    top.BorderSizePixel = 0
    top.Size = UDim2.new(1, 0, 0, 42)
    top.Parent = main
    RoundCorner(top, 12)

    local topCornerFix = Instance.new("Frame")
    topCornerFix.BackgroundColor3 = self.Theme.BackgroundDark
    topCornerFix.BorderSizePixel = 0
    topCornerFix.Size = UDim2.new(1, 0, 0, 6)
    topCornerFix.Position = UDim2.new(0, 0, 1, -6)
    topCornerFix.Parent = top

    local logo = Instance.new("ImageLabel")
    logo.Name = "Logo"
    logo.BackgroundTransparency = 1
    logo.Size = UDim2.new(0, 28, 0, 28)
    logo.Position = UDim2.new(0, 10, 0, 7)
    logo.Image = data.Logo or "rbxassetid://1316045217"
    logo.Parent = top

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.BackgroundTransparency = 1
    titleLabel.Size = UDim2.new(1, -120, 1, 0)
    titleLabel.Position = UDim2.new(0, 46, 0, 0)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = self.Theme.Text
    titleLabel.TextSize = 15
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = top

    local sub = Instance.new("TextLabel")
    sub.Name = "SubTitle"
    sub.BackgroundTransparency = 1
    sub.Size = UDim2.new(0, 200, 0, 14)
    sub.Position = UDim2.new(0, 46, 0, 24)
    sub.Font = Enum.Font.Gotham
    sub.Text = subtitle
    sub.TextColor3 = self.Theme.TextDim
    sub.TextSize = 11
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = top

    -- Window Controls
    local minBtn = Instance.new("TextButton")
    minBtn.Name = "Minimize"
    minBtn.BackgroundTransparency = 1
    minBtn.Size = UDim2.new(0, 30, 0, 30)
    minBtn.Position = UDim2.new(1, -68, 0, 6)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.Text = "−"
    minBtn.TextColor3 = self.Theme.TextDim
    minBtn.TextSize = 18
    minBtn.Parent = top

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.BackgroundTransparency = 1
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -36, 0, 6)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Text = "×"
    closeBtn.TextColor3 = self.Theme.Error
    closeBtn.TextSize = 20
    closeBtn.Parent = top

    -- Sidebar
    local sidebar = Instance.new("Frame")
    sidebar.Name = "Sidebar"
    sidebar.BackgroundColor3 = self.Theme.BackgroundDark
    sidebar.BorderSizePixel = 0
    sidebar.Size = UDim2.new(0, 160, 1, -42)
    sidebar.Position = UDim2.new(0, 0, 0, 42)
    sidebar.Parent = main

    local sidebarCorner = Instance.new("Frame")
    sidebarCorner.BackgroundColor3 = self.Theme.BackgroundDark
    sidebarCorner.BorderSizePixel = 0
    sidebarCorner.Size = UDim2.new(0, 6, 1, 0)
    sidebarCorner.Position = UDim2.new(1, -6, 0, 0)
    sidebarCorner.Parent = sidebar

    local tabList = Instance.new("ScrollingFrame")
    tabList.Name = "TabList"
    tabList.BackgroundTransparency = 1
    tabList.Size = UDim2.new(1, 0, 1, -10)
    tabList.Position = UDim2.new(0, 0, 0, 5)
    tabList.ScrollBarThickness = 2
    tabList.ScrollBarImageColor3 = self.Theme.Border
    tabList.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabList.Parent = sidebar

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.Parent = tabList

    local tabPadding = Instance.new("UIPadding")
    tabPadding.PaddingLeft = UDim.new(0, 8)
    tabPadding.PaddingRight = UDim.new(0, 8)
    tabPadding.PaddingTop = UDim.new(0, 6)
    tabPadding.Parent = tabList

    -- Content Area
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.BackgroundTransparency = 1
    content.Size = UDim2.new(1, -160, 1, -42)
    content.Position = UDim2.new(0, 160, 0, 42)
    content.Parent = main

    -- Search Bar
    local searchBox = Instance.new("TextBox")
    searchBox.Name = "Search"
    searchBox.BackgroundColor3 = self.Theme.BackgroundDark
    searchBox.BorderSizePixel = 0
    searchBox.Size = UDim2.new(1, -20, 0, 32)
    searchBox.Position = UDim2.new(0, 10, 0, 8)
    searchBox.Font = Enum.Font.Gotham
    searchBox.PlaceholderText = "Search..."
    searchBox.PlaceholderColor3 = self.Theme.TextDim
    searchBox.Text = ""
    searchBox.TextColor3 = self.Theme.Text
    searchBox.TextSize = 13
    searchBox.ClearTextOnFocus = false
    searchBox.Parent = content
    RoundCorner(searchBox, 8)

    local searchIcon = Instance.new("ImageLabel")
    searchIcon.Name = "Icon"
    searchIcon.BackgroundTransparency = 1
    searchIcon.Size = UDim2.new(0, 16, 0, 16)
    searchIcon.Position = UDim2.new(0, 10, 0, 8)
    searchIcon.Image = "rbxassetid://7072725008"
    searchIcon.ImageColor3 = self.Theme.TextDim
    searchIcon.Parent = searchBox

    searchBox.Size = UDim2.new(1, -20, 0, 32)
    searchBox.Position = UDim2.new(0, 10, 0, 8)

    -- Pages Container
    local pages = Instance.new("Frame")
    pages.Name = "Pages"
    pages.BackgroundTransparency = 1
    pages.Size = UDim2.new(1, 0, 1, -48)
    pages.Position = UDim2.new(0, 0, 0, 48)
    pages.Parent = content

    local Window = {}
    Window.GUI = gui
    Window.Main = main
    Window.Tabs = {}
    Window.ActiveTab = nil

    -- Tab Creation
    function Window:CreateTab(data)
        data = data or {}
        local tabName = data.Name or "Tab"
        local tabIcon = data.Icon or ""

        local tabBtn = Instance.new("TextButton")
        tabBtn.Name = tabName
        tabBtn.BackgroundColor3 = FTAP.Theme.Background
        tabBtn.BackgroundTransparency = 1
        tabBtn.BorderSizePixel = 0
        tabBtn.Size = UDim2.new(1, 0, 0, 36)
        tabBtn.Font = Enum.Font.GothamSemibold
        tabBtn.Text = "  " .. tabName
        tabBtn.TextColor3 = FTAP.Theme.TextDim
        tabBtn.TextSize = 13
        tabBtn.TextXAlignment = Enum.TextXAlignment.Left
        tabBtn.Parent = tabList
        RoundCorner(tabBtn, 8)

        if tabIcon ~= "" then
            local ico = Instance.new("ImageLabel")
            ico.BackgroundTransparency = 1
            ico.Size = UDim2.new(0, 18, 0, 18)
            ico.Position = UDim2.new(0, 8, 0, 9)
            ico.Image = tabIcon
            ico.ImageColor3 = FTAP.Theme.TextDim
            ico.Parent = tabBtn
            tabBtn.Text = "      " .. tabName
        end

        local page = Instance.new("ScrollingFrame")
        page.Name = tabName .. "_Page"
        page.BackgroundTransparency = 1
        page.Size = UDim2.new(1, -16, 1, -10)
        page.Position = UDim2.new(0, 8, 0, 5)
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = FTAP.Theme.Border
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.Visible = false
        page.Parent = pages

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 8)
        layout.Parent = page

        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 4)
        pad.PaddingBottom = UDim.new(0, 10)
        pad.Parent = page

        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
        end)

        local Tab = {}
        Tab.Button = tabBtn
        Tab.Page = page
        Tab.Elements = {}

        function Tab:Select()
            if Window.ActiveTab then
                Window.ActiveTab.Page.Visible = false
                Tween(Window.ActiveTab.Button, {BackgroundTransparency = 1, TextColor3 = FTAP.Theme.TextDim}, 0.15)
            end
            Window.ActiveTab = self
            self.Page.Visible = true
            Tween(self.Button, {BackgroundTransparency = 0, BackgroundColor3 = FTAP.Theme.Accent, TextColor3 = FTAP.Theme.Text}, 0.15)
        end

        tabBtn.MouseButton1Click:Connect(function() Tab:Select() end)

        -- Auto-select first tab
        if #Window.Tabs == 0 then
            task.delay(0.1, function() Tab:Select() end)
        end

        table.insert(Window.Tabs, Tab)
        tabList.CanvasSize = UDim2.new(0, 0, 0, tabLayout.AbsoluteContentSize.Y + 10)

        -- Element Creators
        function Tab:AddSection(text)
            local sec = Instance.new("TextLabel")
            sec.BackgroundTransparency = 1
            sec.Size = UDim2.new(1, 0, 0, 22)
            sec.Font = Enum.Font.GothamBold
            sec.Text = text:upper()
            sec.TextColor3 = FTAP.Theme.TextDim
            sec.TextSize = 11
            sec.TextXAlignment = Enum.TextXAlignment.Left
            sec.Parent = page
            return sec
        end

        function Tab:AddButton(data)
            data = data or {}
            local btn = Instance.new("TextButton")
            btn.Name = data.Name or "Button"
            btn.BackgroundColor3 = FTAP.Theme.BackgroundDark
            btn.BorderSizePixel = 0
            btn.Size = UDim2.new(1, 0, 0, 38)
            btn.Font = Enum.Font.GothamSemibold
            btn.Text = "  " .. (data.Name or "Button")
            btn.TextColor3 = FTAP.Theme.Text
            btn.TextSize = 13
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.Parent = page
            RoundCorner(btn, 8)
            Stroke(btn)

            btn.MouseEnter:Connect(function() Tween(btn, {BackgroundColor3 = FTAP.Theme.Border}, 0.15) end)
            btn.MouseLeave:Connect(function() Tween(btn, {BackgroundColor3 = FTAP.Theme.BackgroundDark}, 0.15) end)
            btn.MouseButton1Click:Connect(function()
                Tween(btn, {BackgroundColor3 = FTAP.Theme.Accent}, 0.1)
                task.delay(0.1, function() Tween(btn, {BackgroundColor3 = FTAP.Theme.BackgroundDark}, 0.2) end)
                if data.Callback then data.Callback() end
            end)
            return btn
        end

        function Tab:AddToggle(data)
            data = data or {}
            local toggle = Instance.new("Frame")
            toggle.Name = data.Name or "Toggle"
            toggle.BackgroundColor3 = FTAP.Theme.BackgroundDark
            toggle.BorderSizePixel = 0
            toggle.Size = UDim2.new(1, 0, 0, 38)
            toggle.Parent = page
            RoundCorner(toggle, 8)
            Stroke(toggle)

            local label = Instance.new("TextLabel")
            label.BackgroundTransparency = 1
            label.Size = UDim2.new(1, -70, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.Font = Enum.Font.GothamSemibold
            label.Text = data.Name or "Toggle"
            label.TextColor3 = FTAP.Theme.Text
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = toggle

            local switch = Instance.new("Frame")
            switch.BackgroundColor3 = FTAP.Theme.ToggleOff
            switch.BorderSizePixel = 0
            switch.Size = UDim2.new(0, 44, 0, 22)
            switch.Position = UDim2.new(1, -56, 0.5, -11)
            switch.Parent = toggle
            RoundCorner(switch, 11)

            local knob = Instance.new("Frame")
            knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            knob.BorderSizePixel = 0
            knob.Size = UDim2.new(0, 18, 0, 18)
            knob.Position = UDim2.new(0, 2, 0.5, -9)
            knob.Parent = switch
            RoundCorner(knob, 9)

            local state = data.Default or false
            local function Update()
                if state then
                    Tween(switch, {BackgroundColor3 = FTAP.Theme.ToggleOn}, 0.2)
                    Tween(knob, {Position = UDim2.new(0, 24, 0.5, -9)}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                else
                    Tween(switch, {BackgroundColor3 = FTAP.Theme.ToggleOff}, 0.2)
                    Tween(knob, {Position = UDim2.new(0, 2, 0.5, -9)}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                end
                if data.Callback then data.Callback(state) end
            end
            if state then Update() end

            local click = Instance.new("TextButton")
            click.BackgroundTransparency = 1
            click.Size = UDim2.new(1, 0, 1, 0)
            click.Text = ""
            click.Parent = toggle
            click.MouseButton1Click:Connect(function()
                state = not state
                Update()
            end)

            return {Frame = toggle, Get = function() return state end, Set = function(v) state = v; Update() end}
        end

        function Tab:AddSlider(data)
            data = data or {}
            local slider = Instance.new("Frame")
            slider.Name = data.Name or "Slider"
            slider.BackgroundColor3 = FTAP.Theme.BackgroundDark
            slider.BorderSizePixel = 0
            slider.Size = UDim2.new(1, 0, 0, 52)
            slider.Parent = page
            RoundCorner(slider, 8)
            Stroke(slider)

            local label = Instance.new("TextLabel")
            label.BackgroundTransparency = 1
            label.Size = UDim2.new(1, -80, 0, 20)
            label.Position = UDim2.new(0, 12, 0, 6)
            label.Font = Enum.Font.GothamSemibold
            label.Text = data.Name or "Slider"
            label.TextColor3 = FTAP.Theme.Text
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = slider

            local valLabel = Instance.new("TextLabel")
            valLabel.BackgroundTransparency = 1
            valLabel.Size = UDim2.new(0, 60, 0, 20)
            valLabel.Position = UDim2.new(1, -68, 0, 6)
            valLabel.Font = Enum.Font.GothamBold
            valLabel.Text = tostring(data.Default or data.Min or 0)
            valLabel.TextColor3 = FTAP.Theme.Accent
            valLabel.TextSize = 13
            valLabel.TextXAlignment = Enum.TextXAlignment.Right
            valLabel.Parent = slider

            local track = Instance.new("Frame")
            track.BackgroundColor3 = FTAP.Theme.Border
            track.BorderSizePixel = 0
            track.Size = UDim2.new(1, -24, 0, 6)
            track.Position = UDim2.new(0, 12, 0, 34)
            track.Parent = slider
            RoundCorner(track, 3)

            local fill = Instance.new("Frame")
            fill.BackgroundColor3 = FTAP.Theme.SliderFill
            fill.BorderSizePixel = 0
            fill.Size = UDim2.new(0, 0, 1, 0)
            fill.Parent = track
            RoundCorner(fill, 3)

            local min = data.Min or 0
            local max = data.Max or 100
            local val = data.Default or min
            local dragging = false

            local function SetValue(newVal)
                val = math.clamp(newVal, min, max)
                local pct = (val - min) / (max - min)
                fill.Size = UDim2.new(pct, 0, 1, 0)
                valLabel.Text = tostring(math.floor(val))
                if data.Callback then data.Callback(val) end
            end
            SetValue(val)

            local function InputChanged(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                    SetValue(min + (max - min) * pos)
                end
            end

            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                    SetValue(min + (max - min) * pos)
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)

            UserInputService.InputChanged:Connect(InputChanged)

            return {Frame = slider, Get = function() return val end, Set = SetValue}
        end

        function Tab:AddDropdown(data)
            data = data or {}
            local dropdown = Instance.new("Frame")
            dropdown.Name = data.Name or "Dropdown"
            dropdown.BackgroundColor3 = FTAP.Theme.BackgroundDark
            dropdown.BorderSizePixel = 0
            dropdown.Size = UDim2.new(1, 0, 0, 38)
            dropdown.ClipsDescendants = true
            dropdown.Parent = page
            RoundCorner(dropdown, 8)
            Stroke(dropdown)

            local header = Instance.new("TextButton")
            header.BackgroundTransparency = 1
            header.Size = UDim2.new(1, 0, 0, 38)
            header.Font = Enum.Font.GothamSemibold
            header.Text = "  " .. (data.Name or "Dropdown")
            header.TextColor3 = FTAP.Theme.Text
            header.TextSize = 13
            header.TextXAlignment = Enum.TextXAlignment.Left
            header.Parent = dropdown

            local arrow = Instance.new("ImageLabel")
            arrow.BackgroundTransparency = 1
            arrow.Size = UDim2.new(0, 16, 0, 16)
            arrow.Position = UDim2.new(1, -28, 0, 11)
            arrow.Image = "rbxassetid://7072706796"
            arrow.ImageColor3 = FTAP.Theme.TextDim
            arrow.Rotation = 0
            arrow.Parent = dropdown

            local optionsFrame = Instance.new("Frame")
            optionsFrame.BackgroundTransparency = 1
            optionsFrame.Size = UDim2.new(1, 0, 0, 0)
            optionsFrame.Position = UDim2.new(0, 0, 0, 40)
            optionsFrame.Parent = dropdown

            local optionsLayout = Instance.new("UIListLayout")
            optionsLayout.Padding = UDim.new(0, 2)
            optionsLayout.Parent = optionsFrame

            local options = data.Options or {}
            local selected = data.Default or (options[1] or "")
            local open = false

            local function Toggle()
                open = not open
                if open then
                    Tween(arrow, {Rotation = 180}, 0.2)
                    Tween(dropdown, {Size = UDim2.new(1, 0, 0, 40 + #options * 32 + 4)}, 0.25, Enum.EasingStyle.Quad)
                else
                    Tween(arrow, {Rotation = 0}, 0.2)
                    Tween(dropdown, {Size = UDim2.new(1, 0, 0, 38)}, 0.25, Enum.EasingStyle.Quad)
                end
            end

            header.MouseButton1Click:Connect(Toggle)

            for _, opt in ipairs(options) do
                local optBtn = Instance.new("TextButton")
                optBtn.BackgroundColor3 = FTAP.Theme.DropdownBg
                optBtn.BackgroundTransparency = 1
                optBtn.BorderSizePixel = 0
                optBtn.Size = UDim2.new(1, -16, 0, 30)
                optBtn.Position = UDim2.new(0, 8, 0, 0)
                optBtn.Font = Enum.Font.Gotham
                optBtn.Text = "  " .. tostring(opt)
                optBtn.TextColor3 = FTAP.Theme.TextDim
                optBtn.TextSize = 12
                optBtn.TextXAlignment = Enum.TextXAlignment.Left
                optBtn.Parent = optionsFrame
                RoundCorner(optBtn, 6)

                optBtn.MouseEnter:Connect(function() Tween(optBtn, {BackgroundTransparency = 0, TextColor3 = FTAP.Theme.Text}, 0.1) end)
                optBtn.MouseLeave:Connect(function() Tween(optBtn, {BackgroundTransparency = 1, TextColor3 = FTAP.Theme.TextDim}, 0.1) end)
                optBtn.MouseButton1Click:Connect(function()
                    selected = opt
                    header.Text = "  " .. (data.Name or "Dropdown") .. ": " .. tostring(opt)
                    Toggle()
                    if data.Callback then data.Callback(opt) end
                end)
            end

            header.Text = "  " .. (data.Name or "Dropdown") .. ": " .. tostring(selected)

            return {Frame = dropdown, Get = function() return selected end, Set = function(v) selected = v; header.Text = "  " .. (data.Name or "Dropdown") .. ": " .. tostring(v) end}
        end

        function Tab:AddTextbox(data)
            data = data or {}
            local boxFrame = Instance.new("Frame")
            boxFrame.BackgroundColor3 = FTAP.Theme.BackgroundDark
            boxFrame.BorderSizePixel = 0
            boxFrame.Size = UDim2.new(1, 0, 0, 38)
            boxFrame.Parent = page
            RoundCorner(boxFrame, 8)
            Stroke(boxFrame)

            local label = Instance.new("TextLabel")
            label.BackgroundTransparency = 1
            label.Size = UDim2.new(0.4, -10, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.Font = Enum.Font.GothamSemibold
            label.Text = data.Name or "Textbox"
            label.TextColor3 = FTAP.Theme.Text
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = boxFrame

            local box = Instance.new("TextBox")
            box.BackgroundColor3 = FTAP.Theme.Background
            box.BorderSizePixel = 0
            box.Size = UDim2.new(0.6, -16, 0, 28)
            box.Position = UDim2.new(0.4, 4, 0.5, -14)
            box.Font = Enum.Font.Gotham
            box.PlaceholderText = data.Placeholder or "..."
            box.PlaceholderColor3 = FTAP.Theme.TextDim
            box.Text = data.Default or ""
            box.TextColor3 = FTAP.Theme.Text
            box.TextSize = 12
            box.ClearTextOnFocus = false
            box.Parent = boxFrame
            RoundCorner(box, 6)

            box.FocusLost:Connect(function()
                if data.Callback then data.Callback(box.Text) end
            end)

            return {Frame = boxFrame, Get = function() return box.Text end, Set = function(v) box.Text = v end}
        end

        function Tab:AddKeybind(data)
            data = data or {}
            local bind = Instance.new("Frame")
            bind.BackgroundColor3 = FTAP.Theme.BackgroundDark
            bind.BorderSizePixel = 0
            bind.Size = UDim2.new(1, 0, 0, 38)
            bind.Parent = page
            RoundCorner(bind, 8)
            Stroke(bind)

            local label = Instance.new("TextLabel")
            label.BackgroundTransparency = 1
            label.Size = UDim2.new(1, -90, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.Font = Enum.Font.GothamSemibold
            label.Text = data.Name or "Keybind"
            label.TextColor3 = FTAP.Theme.Text
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = bind

            local keyBtn = Instance.new("TextButton")
            keyBtn.BackgroundColor3 = FTAP.Theme.Background
            keyBtn.BorderSizePixel = 0
            keyBtn.Size = UDim2.new(0, 70, 0, 26)
            keyBtn.Position = UDim2.new(1, -82, 0.5, -13)
            keyBtn.Font = Enum.Font.GothamBold
            keyBtn.Text = data.Default and data.Default.Name or "None"
            keyBtn.TextColor3 = FTAP.Theme.Accent
            keyBtn.TextSize = 11
            keyBtn.Parent = bind
            RoundCorner(keyBtn, 6)

            local currentKey = data.Default
            local listening = false

            keyBtn.MouseButton1Click:Connect(function()
                listening = true
                keyBtn.Text = "..."
            end)

            UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if listening and not gameProcessed then
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        currentKey = input.KeyCode
                        keyBtn.Text = currentKey.Name
                        listening = false
                        if data.Callback then data.Callback(currentKey) end
                    end
                elseif currentKey and input.KeyCode == currentKey and not gameProcessed then
                    if data.Action then data.Action() end
                end
            end)

            return {Frame = bind, Get = function() return currentKey end}
        end

        function Tab:AddColorPicker(data)
            data = data or {}
            local picker = Instance.new("Frame")
            picker.BackgroundColor3 = FTAP.Theme.BackgroundDark
            picker.BorderSizePixel = 0
            picker.Size = UDim2.new(1, 0, 0, 38)
            picker.Parent = page
            RoundCorner(picker, 8)
            Stroke(picker)

            local label = Instance.new("TextLabel")
            label.BackgroundTransparency = 1
            label.Size = UDim2.new(1, -60, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.Font = Enum.Font.GothamSemibold
            label.Text = data.Name or "Color"
            label.TextColor3 = FTAP.Theme.Text
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = picker

            local preview = Instance.new("TextButton")
            preview.BackgroundColor3 = data.Default or Color3.fromRGB(255, 85, 85)
            preview.BorderSizePixel = 0
            preview.Size = UDim2.new(0, 36, 0, 26)
            preview.Position = UDim2.new(1, -48, 0.5, -13)
            preview.Text = ""
            preview.Parent = picker
            RoundCorner(preview, 6)

            local currentColor = data.Default or Color3.fromRGB(255, 85, 85)

            preview.MouseButton1Click:Connect(function()
                -- Simple color picker popup
                local popup = Instance.new("Frame")
                popup.BackgroundColor3 = FTAP.Theme.Background
                popup.BorderSizePixel = 0
                popup.Size = UDim2.new(0, 200, 0, 120)
                popup.Position = UDim2.new(1, -210, 0, 40)
                popup.Parent = picker
                popup.ZIndex = 10
                RoundCorner(popup, 10)
                Stroke(popup)

                local colors = {
                    Color3.fromRGB(255, 85, 85), Color3.fromRGB(85, 255, 130), Color3.fromRGB(85, 150, 255),
                    Color3.fromRGB(255, 200, 85), Color3.fromRGB(255, 85, 200), Color3.fromRGB(85, 255, 255),
                    Color3.fromRGB(200, 200, 200), Color3.fromRGB(255, 255, 255), Color3.fromRGB(50, 50, 60),
                    Color3.fromRGB(255, 120, 50), Color3.fromRGB(150, 85, 255), Color3.fromRGB(255, 255, 85)
                }

                for i, c in ipairs(colors) do
                    local swatch = Instance.new("TextButton")
                    swatch.BackgroundColor3 = c
                    swatch.BorderSizePixel = 0
                    swatch.Size = UDim2.new(0, 40, 0, 30)
                    swatch.Position = UDim2.new(0, 10 + ((i-1)%4)*48, 0, 10 + math.floor((i-1)/4)*38)
                    swatch.Text = ""
                    swatch.ZIndex = 11
                    swatch.Parent = popup
                    RoundCorner(swatch, 6)

                    swatch.MouseButton1Click:Connect(function()
                        currentColor = c
                        preview.BackgroundColor3 = c
                        popup:Destroy()
                        if data.Callback then data.Callback(c) end
                    end)
                end

                task.delay(3, function() if popup.Parent then popup:Destroy() end end)
            end)

            return {Frame = picker, Get = function() return currentColor end, Set = function(c) currentColor = c; preview.BackgroundColor3 = c end}
        end

        function Tab:AddLabel(text)
            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Size = UDim2.new(1, 0, 0, 20)
            lbl.Font = Enum.Font.Gotham
            lbl.Text = text or ""
            lbl.TextColor3 = FTAP.Theme.TextDim
            lbl.TextSize = 12
            lbl.TextWrapped = true
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = page
            return lbl
        end

        return Tab
    end

    -- Window Controls
    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            Tween(main, {Size = UDim2.new(0, 600, 0, 42)}, 0.3)
            content.Visible = false
            sidebar.Visible = false
        else
            Tween(main, {Size = UDim2.new(0, 600, 0, 400)}, 0.3)
            task.delay(0.3, function()
                content.Visible = true
                sidebar.Visible = true
            end)
        end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        Tween(main, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}, 0.25)
        task.delay(0.3, function() gui:Destroy() end)
    end)

    -- Search functionality
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local query = searchBox.Text:lower()
        for _, tab in ipairs(Window.Tabs) do
            for _, child in ipairs(tab.Page:GetChildren()) do
                if child:IsA("GuiObject") and child.Name ~= "UIListLayout" and child.Name ~= "UIPadding" then
                    local text = ""
                    if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
                        text = child.Text:lower()
                    end
                    child.Visible = query == "" or text:find(query, 1, true) ~= nil
                end
            end
        end
    end)

    return Window
end

-- Global notify shorthand
function FTAP:NotifyInfo(title, msg, dur) self:Notify({Title = title, Message = msg, Duration = dur or 3, Type = "Info"}) end
function FTAP:NotifySuccess(title, msg, dur) self:Notify({Title = title, Message = msg, Duration = dur or 3, Type = "Success"}) end
function FTAP:NotifyWarning(title, msg, dur) self:Notify({Title = title, Message = msg, Duration = dur or 3, Type = "Warning"}) end
function FTAP:NotifyError(title, msg, dur) self:Notify({Title = title, Message = msg, Duration = dur or 3, Type = "Error"}) end

return FTAP
