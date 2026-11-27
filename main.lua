-- MuyeLib v1.0
-- Tab | Button | Toggle

local tweenService = game:GetService("TweenService")
local runService   = game:GetService("RunService")
local uis          = game:GetService("UserInputService")

-- ─── Scale ───────────────────────────────────────────────────────────────────
local vp = workspace.CurrentCamera.ViewportSize
local sc = math.clamp(math.min((vp.X - 32) / 560, (vp.Y - 40) / 400), 0.55, 1)
local function P(n)  return math.floor(n * sc + 0.5) end
local function TS(n) return math.max(9, math.floor(n * sc + 0.5)) end

-- ─── Colors ──────────────────────────────────────────────────────────────────
local C = {
    TEXT   = Color3.fromRGB(240, 240, 245),  -- crisp near-white
    SUBTLE = Color3.fromRGB(185, 185, 195),  -- bumped up from 150 — readable on dark
    INK    = Color3.fromRGB(18,  18,  22),
    WHITE  = Color3.new(1, 1, 1),
    OFF    = Color3.fromRGB(55,  55,  62),
    ACCENT = Color3.fromRGB(100, 160, 255),  -- tab/toggle active accent
    ACCENT_DIM = Color3.fromRGB(20, 35, 70), -- accent bg tint
}

-- ─── Glass ───────────────────────────────────────────────────────────────────
local function applyGlass(frame, radius)
    radius = radius or 14

    -- base: slightly lighter than pure black so gradient is visible
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    frame.BackgroundTransparency = 0

    -- top highlight strip (the actual "glass" look)
    local highlight = Instance.new("Frame")
    highlight.Name = "GlassHighlight"
    highlight.Parent = frame
    highlight.BackgroundColor3 = Color3.new(1, 1, 1)
    highlight.BackgroundTransparency = 0.9
    highlight.BorderSizePixel = 0
    highlight.Size = UDim2.new(1, 0, 0, P(2))
    highlight.Position = UDim2.fromOffset(0, 0)
    highlight.ZIndex = frame.ZIndex + 1
    Instance.new("UICorner", highlight).CornerRadius = UDim.new(0, P(radius))

    -- rim stroke
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = Color3.new(1, 1, 1)
    stroke.Thickness = 1
    stroke.Transparency = 0.75
    stroke.Parent = frame

    local rimGrad = Instance.new("UIGradient")
    rimGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,   0.6),
        NumberSequenceKeypoint.new(0.5, 0.88),
        NumberSequenceKeypoint.new(1.0, 0.96),
    })
    rimGrad.Rotation = 90
    rimGrad.Parent = stroke

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, P(radius))
    corner.Parent = frame

    return frame
end

-- ─── Press feedback ──────────────────────────────────────────────────────────
local function makePressable(btn, amount)
    amount = amount or 0.95
    local uiScale = Instance.new("UIScale")
    uiScale.Scale = 1
    uiScale.Parent = btn
    btn.MouseButton1Down:Connect(function()
        tweenService:Create(uiScale,
            TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Scale = amount}):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        tweenService:Create(uiScale,
            TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            {Scale = 1}):Play()
    end)
    btn.MouseLeave:Connect(function()
        tweenService:Create(uiScale,
            TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            {Scale = 1}):Play()
    end)
end

-- ─── Hover lift ──────────────────────────────────────────────────────────────
local function addHoverLift(btn, cornerRadius)
    local lift = Instance.new("Frame")
    lift.BackgroundColor3 = Color3.new(1, 1, 1)
    lift.BackgroundTransparency = 1
    lift.BorderSizePixel = 0
    lift.Size = UDim2.fromScale(1, 1)
    lift.ZIndex = btn.ZIndex + 1
    Instance.new("UICorner", lift).CornerRadius = UDim.new(0, P(cornerRadius or 10))
    lift.Parent = btn
    btn.MouseEnter:Connect(function()
        tweenService:Create(lift,
            TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            {BackgroundTransparency = 0.93}):Play()
    end)
    btn.MouseLeave:Connect(function()
        tweenService:Create(lift,
            TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            {BackgroundTransparency = 1}):Play()
    end)
end

-- ─── Fade descendants ────────────────────────────────────────────────────────
local function fadeDescendants(container, target, duration, delay_)
    task.delay(delay_ or 0, function()
        local info = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        for _, d in container:GetDescendants() do
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                tweenService:Create(d, info, {TextTransparency = target}):Play()
            elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
                tweenService:Create(d, info, {ImageTransparency = target}):Play()
            end
        end
    end)
end

-- ─── Library ─────────────────────────────────────────────────────────────────
local MuyeLib = {}
MuyeLib.__index = MuyeLib

function MuyeLib.new(title)
    local self = setmetatable({}, MuyeLib)

    local PANEL_W  = 420
    local PANEL_H  = 320
    local TAB_H    = 36
    local HEADER_H = 48

    -- ScreenGui
    local sg = Instance.new("ScreenGui")
    sg.Name = "MuyeHub"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.IgnoreGuiInset = true
    sg.Parent = (pcall(function() return game:GetService("CoreGui") end) and game:GetService("CoreGui")) or game:GetService("Players").LocalPlayer.PlayerGui

    -- Panel
    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.Parent = sg
    panel.BackgroundColor3 = C.INK
    panel.BorderSizePixel = 0
    panel.Size = UDim2.fromOffset(P(PANEL_W), P(PANEL_H))
    panel.Position = UDim2.fromOffset(P(60), P(60))
    panel.ZIndex = 50
    applyGlass(panel, 16)
    panel.BackgroundTransparency = 0.3

    -- Drop shadow
    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.Parent = panel
    shadow.BackgroundTransparency = 1
    shadow.BorderSizePixel = 0
    shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    shadow.Position = UDim2.fromScale(0.5, 0.5)
    shadow.Size = UDim2.new(1, P(48), 1, P(48))
    shadow.ZIndex = panel.ZIndex - 1
    shadow.Image = "rbxassetid://6014261993"
    shadow.ImageColor3 = Color3.new(0, 0, 0)
    shadow.ImageTransparency = 0.4
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceCenter = Rect.new(49, 49, 450, 450)

    -- Header
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Parent = panel
    header.BackgroundTransparency = 1
    header.BorderSizePixel = 0
    header.Size = UDim2.new(1, 0, 0, P(HEADER_H))
    header.ZIndex = 51

    -- Accent bar on header top-left
    local accentBar = Instance.new("Frame")
    accentBar.Name = "AccentBar"
    accentBar.Parent = header
    accentBar.BackgroundColor3 = C.ACCENT
    accentBar.BorderSizePixel = 0
    accentBar.Size = UDim2.fromOffset(P(3), P(20))
    accentBar.Position = UDim2.fromOffset(P(14), P(14))
    accentBar.ZIndex = 52
    Instance.new("UICorner", accentBar).CornerRadius = UDim.new(0.5, 0)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.Parent = header
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = TS(15)
    titleLbl.TextColor3 = C.TEXT
    titleLbl.Text = title
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(P(26), 0)
    titleLbl.Size = UDim2.new(1, -P(50), 1, 0)
    titleLbl.ZIndex = 52

    -- Separator below header
    local sep = Instance.new("Frame")
    sep.Parent = panel
    sep.BackgroundColor3 = Color3.new(1, 1, 1)
    sep.BackgroundTransparency = 0.92
    sep.BorderSizePixel = 0
    sep.Position = UDim2.fromOffset(P(14), P(HEADER_H))
    sep.Size = UDim2.new(1, -P(28), 0, 1)
    sep.ZIndex = 51

    -- Tab bar
    local tabBar = Instance.new("Frame")
    tabBar.Name = "TabBar"
    tabBar.Parent = panel
    tabBar.BackgroundTransparency = 1
    tabBar.BorderSizePixel = 0
    tabBar.Position = UDim2.fromOffset(P(14), P(HEADER_H + 8))
    tabBar.Size = UDim2.new(1, -P(28), 0, P(TAB_H))
    tabBar.ZIndex = 51

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, P(6))
    tabLayout.Parent = tabBar

    -- Content area
    local contentArea = Instance.new("Frame")
    contentArea.Name = "ContentArea"
    contentArea.Parent = panel
    contentArea.BackgroundTransparency = 1
    contentArea.BorderSizePixel = 0
    contentArea.Position = UDim2.fromOffset(P(14), P(HEADER_H + TAB_H + 16))
    contentArea.Size = UDim2.new(1, -P(28), 1, -P(HEADER_H + TAB_H + 24))
    contentArea.ZIndex = 51
    contentArea.ClipsDescendants = true

    -- Drag
    local dragging, dragStart, startPos = false, nil, nil
    header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = inp.Position
            startPos = panel.Position
        end
    end)
    uis.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = inp.Position - dragStart
            panel.Position = UDim2.fromOffset(
                startPos.X.Offset + delta.X,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    uis.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    self._sg          = sg
    self._panel       = panel
    self._tabBar      = tabBar
    self._contentArea = contentArea
    self._tabs        = {}
    self._activeTab   = nil

    -- Panel open animation (defined before use)
    local restPos = panel.Position
    panel.Position = UDim2.fromOffset(restPos.X.Offset, restPos.Y.Offset + P(14))
    panel.BackgroundTransparency = 1

    -- set all children transparent first
    for _, d in panel:GetDescendants() do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            d.TextTransparency = 1
        elseif d:IsA("ImageLabel") then
            d.ImageTransparency = 1
        end
    end

    tweenService:Create(panel,
        TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        {Position = restPos, BackgroundTransparency = 0}
    ):Play()

    fadeDescendants(panel, 0, 0.36, 0.1)

    return self
end

-- ─── Tab ─────────────────────────────────────────────────────────────────────
function MuyeLib:addTab(name)
    local TAB_H = 32

    -- Tab button
    local tabBtn = Instance.new("TextButton")
    tabBtn.Name = "Tab_" .. name
    tabBtn.Parent = self._tabBar
    tabBtn.BackgroundColor3 = C.INK
    tabBtn.BackgroundTransparency = 1
    tabBtn.BorderSizePixel = 0
    tabBtn.AutoButtonColor = false
    tabBtn.Text = ""
    tabBtn.Size = UDim2.fromOffset(P(80), P(TAB_H))
    tabBtn.ZIndex = 52
    tabBtn.LayoutOrder = #self._tabs + 1

    applyGlass(tabBtn, 10)
    tabBtn.BackgroundTransparency = 0.3
    tabBtn:FindFirstChildOfClass("UIGradient").Transparency =
        NumberSequence.new(1) -- starts transparent, lights up when active

    -- Tab label
    local tabLbl = Instance.new("TextLabel")
    tabLbl.Parent = tabBtn
    tabLbl.BackgroundTransparency = 1
    tabLbl.Font = Enum.Font.GothamBold
    tabLbl.TextSize = TS(12)
    tabLbl.TextColor3 = C.SUBTLE
    tabLbl.Text = name
    tabLbl.Size = UDim2.fromScale(1, 1)
    tabLbl.TextXAlignment = Enum.TextXAlignment.Center
    tabLbl.TextTruncate = Enum.TextTruncate.AtEnd
    tabLbl.ZIndex = 53

    -- Active indicator bar (bottom of tab)
    local indicator = Instance.new("Frame")
    indicator.Name = "Indicator"
    indicator.Parent = tabBtn
    indicator.BackgroundColor3 = C.ACCENT
    indicator.BorderSizePixel = 0
    indicator.AnchorPoint = Vector2.new(0.5, 1)
    indicator.Position = UDim2.new(0.5, 0, 1, 0)
    indicator.Size = UDim2.fromOffset(P(0), P(2))  -- starts at 0 width
    indicator.ZIndex = 54
    Instance.new("UICorner", indicator).CornerRadius = UDim.new(0.5, 0)

    addHoverLift(tabBtn, 10)
    makePressable(tabBtn, 0.97)

    -- Content frame for this tab
    local content = Instance.new("ScrollingFrame")
    content.Name = "Content_" .. name
    content.Parent = self._contentArea
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.Size = UDim2.fromScale(1, 1)
    content.CanvasSize = UDim2.fromScale(0, 0)
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.ScrollBarThickness = P(3)
    content.ScrollBarImageColor3 = C.ACCENT
    content.ScrollBarImageTransparency = 0.5
    content.ZIndex = 52
    content.Visible = false

    local contentLayout = Instance.new("UIListLayout")
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Padding = UDim.new(0, P(6))
    contentLayout.Parent = content

    local tabData = {
        btn       = tabBtn,
        lbl       = tabLbl,
        indicator = indicator,
        content   = content,
        rowCount  = 0,
    }
    table.insert(self._tabs, tabData)

    -- Activate function
    local function activate(instant)
        -- deactivate all others
        for _, t in self._tabs do
            if t ~= tabData then
                tweenService:Create(t.lbl,
                    TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    {TextColor3 = C.SUBTLE}):Play()
                tweenService:Create(t.indicator,
                    TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In),
                    {Size = UDim2.fromOffset(P(0), P(2))}):Play()
local grad = t.btn:FindFirstChildOfClass("UIGradient")
if grad then
    grad.Transparency = NumberSequence.new(1)
end
                t.content.Visible = false
            end
        end

        -- slide in new content
        if self._activeTab and self._activeTab ~= tabData then
            local incoming = content
            incoming.Position = UDim2.fromOffset(P(20), 0)
            incoming.Visible = true

            -- fade in + slide
            for _, d in incoming:GetDescendants() do
                if d:IsA("TextLabel") then d.TextTransparency = 1
                elseif d:IsA("ImageLabel") then d.ImageTransparency = 1 end
            end

            tweenService:Create(incoming,
                TweenInfo.new(instant and 0 or 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                {Position = UDim2.fromOffset(0, 0)}):Play()
            fadeDescendants(incoming, 0, instant and 0 or 0.22, 0)
        else
            content.Visible = true
        end

        self._activeTab = tabData

        -- activate visuals
        tweenService:Create(tabLbl,
            TweenInfo.new(instant and 0 or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            {TextColor3 = C.TEXT}):Play()
        tweenService:Create(indicator,
            TweenInfo.new(instant and 0 or 0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            {Size = UDim2.fromOffset(P(40), P(2))}):Play()

local grad = tabBtn:FindFirstChildOfClass("UIGradient")
if grad then
    grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.9),
        NumberSequenceKeypoint.new(1, 0.97),
    })
end
    end

    tabBtn.MouseButton1Click:Connect(function()
        if self._activeTab ~= tabData then
            activate(false)
        end
    end)

    -- Auto-activate first tab
    if #self._tabs == 1 then
        activate(true)
    end

    -- Tab API
    local tabApi = {}

    -- ── Button ───────────────────────────────────────────────────────────────
    function tabApi:addButton(label, sublabel, onClick)
        tabData.rowCount += 1
        local ROW_H = 40

        local row = Instance.new("TextButton")
        row.Name = "Btn_" .. label
        row.Parent = content
        row.BackgroundColor3 = C.INK
        row.BorderSizePixel = 0
        row.Text = ""
        row.AutoButtonColor = false
        row.Size = UDim2.new(1, 0, 0, P(ROW_H))
        row.ZIndex = 53
        row.LayoutOrder = tabData.rowCount
        applyGlass(row, 10)
        row.BackgroundTransparency = 0.3

        -- left accent flash (animates on click)
        local flash = Instance.new("Frame")
        flash.Name = "Flash"
        flash.Parent = row
        flash.BackgroundColor3 = C.ACCENT
        flash.BackgroundTransparency = 1
        flash.BorderSizePixel = 0
        flash.Size = UDim2.fromOffset(P(3), P(20))
        flash.Position = UDim2.fromOffset(P(10), P((ROW_H - 20) / 2))
        flash.ZIndex = 54
        Instance.new("UICorner", flash).CornerRadius = UDim.new(0.5, 0)

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Label"
        lbl.Parent = row
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = TS(13)
        lbl.TextColor3 = C.TEXT
        lbl.Text = label
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 54

        if sublabel then
            lbl.Position = UDim2.fromOffset(P(22), P(6))
            lbl.Size = UDim2.new(1, -P(30), 0, TS(15))
            local sub = Instance.new("TextLabel")
            sub.Name = "Sub"
            sub.Parent = row
            sub.BackgroundTransparency = 1
            sub.Font = Enum.Font.GothamMedium
            sub.TextSize = TS(11)
            sub.TextColor3 = C.SUBTLE
            sub.Text = sublabel
            sub.TextXAlignment = Enum.TextXAlignment.Left
            sub.TextTruncate = Enum.TextTruncate.AtEnd
            sub.Position = UDim2.fromOffset(P(22), P(ROW_H / 2) + 1)
            sub.Size = UDim2.new(1, -P(30), 0, TS(13))
            sub.ZIndex = 54
        else
            lbl.Position = UDim2.fromOffset(P(22), 0)
            lbl.Size = UDim2.new(1, -P(30), 1, 0)
        end

        addHoverLift(row, 10)
        makePressable(row, 0.97)

        -- click: flash the accent bar
        row.MouseButton1Click:Connect(function()
            tweenService:Create(flash,
                TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                {BackgroundTransparency = 0}):Play()
            tweenService:Create(lbl,
                TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                {TextColor3 = C.ACCENT}):Play()
            task.delay(0.18, function()
                tweenService:Create(flash,
                    TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    {BackgroundTransparency = 1}):Play()
                tweenService:Create(lbl,
                    TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    {TextColor3 = C.TEXT}):Play()
            end)
            if onClick then task.spawn(onClick) end
        end)

        return row
    end

    -- ── Toggle ────────────────────────────────────────────────────────────────
    function tabApi:addToggle(label, sublabel, default, onChange)
        tabData.rowCount += 1
        local ROW_H = 44
        local active = default and true or false

        local row = Instance.new("TextButton")
        row.Name = "Toggle_" .. label
        row.Parent = content
        row.BackgroundColor3 = C.INK
        row.BorderSizePixel = 0
        row.Text = ""
        row.AutoButtonColor = false
        row.Size = UDim2.new(1, 0, 0, P(ROW_H))
        row.ZIndex = 53
        row.LayoutOrder = tabData.rowCount
        applyGlass(row, 10)
        row.BackgroundTransparency = 0.3

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Label"
        lbl.Parent = row
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = TS(13)
        lbl.TextColor3 = C.TEXT
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.Text = label
        lbl.ZIndex = 54

        if sublabel then
            lbl.Position = UDim2.fromOffset(P(14), P(6))
            lbl.Size = UDim2.new(1, -P(80), 0, TS(15))
            local sub = Instance.new("TextLabel")
            sub.Parent = row
            sub.BackgroundTransparency = 1
            sub.Font = Enum.Font.GothamMedium
            sub.TextSize = TS(11)
            sub.TextColor3 = C.SUBTLE
            sub.Text = sublabel
            sub.TextXAlignment = Enum.TextXAlignment.Left
            sub.TextTruncate = Enum.TextTruncate.AtEnd
            sub.Position = UDim2.fromOffset(P(14), P(ROW_H / 2) + 1)
            sub.Size = UDim2.new(1, -P(80), 0, TS(13))
            sub.ZIndex = 54
        else
            lbl.Position = UDim2.fromOffset(P(14), 0)
            lbl.Size = UDim2.new(1, -P(80), 1, 0)
        end

        -- Track
        local SW, SH = P(44), P(26)
        local track = Instance.new("Frame")
        track.Name = "Track"
        track.Parent = row
        track.BackgroundColor3 = active and C.ACCENT or C.OFF
        track.BorderSizePixel = 0
        track.AnchorPoint = Vector2.new(1, 0.5)
        track.Position = UDim2.new(1, -P(14), 0.5, 0)
        track.Size = UDim2.fromOffset(SW, SH)
        track.ZIndex = 54
        Instance.new("UICorner", track).CornerRadius = UDim.new(0, SH / 2)

        -- Knob
        local knob = Instance.new("Frame")
        knob.Name = "Knob"
        knob.Parent = track
        knob.BackgroundColor3 = Color3.new(1, 1, 1)
        knob.BorderSizePixel = 0
        knob.AnchorPoint = Vector2.new(0, 0.5)
        knob.Size = UDim2.fromOffset(P(20), P(20))
        knob.Position = active
            and UDim2.new(1, -(P(20) + P(3)), 0.5, 0)
            or  UDim2.new(0, P(3), 0.5, 0)
        knob.ZIndex = 55
        Instance.new("UICorner", knob).CornerRadius = UDim.new(0.5, 0)

        -- Knob inner glow (accent color when on)
        local knobGlow = Instance.new("Frame")
        knobGlow.Name = "Glow"
        knobGlow.Parent = knob
        knobGlow.BackgroundColor3 = C.ACCENT
        knobGlow.BackgroundTransparency = active and 0.5 or 1
        knobGlow.BorderSizePixel = 0
        knobGlow.AnchorPoint = Vector2.new(0.5, 0.5)
        knobGlow.Position = UDim2.fromScale(0.5, 0.5)
        knobGlow.Size = UDim2.fromOffset(P(10), P(10))
        knobGlow.ZIndex = 56
        Instance.new("UICorner", knobGlow).CornerRadius = UDim.new(0.5, 0)

        addHoverLift(row, 10)
        makePressable(row, 0.985)

        local function setState(v, anim)
            active = v
            local dur = anim and 0.25 or 0
            local ease = TweenInfo.new(dur, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local spring = TweenInfo.new(anim and 0.3 or 0, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

            tweenService:Create(track, ease, {BackgroundColor3 = v and C.ACCENT or C.OFF}):Play()

            -- knob squishes slightly then springs into place
            if anim then
                tweenService:Create(knob,
                    TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    {Size = UDim2.fromOffset(P(24), P(20))}):Play()
                task.delay(0.1, function()
                    tweenService:Create(knob, spring,
                        {Size = UDim2.fromOffset(P(20), P(20))}):Play()
                end)
            end

            tweenService:Create(knob, ease, {
                Position = v
                    and UDim2.new(1, -(P(20) + P(3)), 0.5, 0)
                    or  UDim2.new(0, P(3), 0.5, 0)
            }):Play()

            tweenService:Create(knobGlow, ease,
                {BackgroundTransparency = v and 0.5 or 1}):Play()

            if onChange then task.spawn(onChange, v) end
        end

        row.MouseButton1Click:Connect(function() setState(not active, true) end)

        return {
            set = setState,
            get = function() return active end,
        }
    end

    return tabApi
end

return MuyeLib
