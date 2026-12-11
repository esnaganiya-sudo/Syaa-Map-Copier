-- Syaa Map Copier Enhanced Edition V1.2
-- Batch processing + Advanced Export Options.
-- Adaptasi opsi aman: IgnoreList, RemovePlayerCharacters, IgnoreNotArchivable,
-- pengaturan batch, dan ShowStatus.
-- Gunakan hanya untuk place milik sendiri atau yang secara eksplisit mengizinkan backup.
-- Tidak membaca/decompile source Script, LocalScript, atau ModuleScript.
-- Export adalah snapshot properti/instance yang dapat diakses client, bukan salinan game lengkap.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterGui = game:GetService("StarterGui")
local StarterPack = game:GetService("StarterPack")
local StarterPlayer = game:GetService("StarterPlayer")
local SoundService = game:GetService("SoundService")
local Teams = game:GetService("Teams")

local RealCoreGui = game:GetService("CoreGui")
local UiParent = (type(gethui) == "function" and gethui())
    or (type(getgui) == "function" and getgui())
    or RealCoreGui

local hasMakeFolder = type(makefolder) == "function"
local hasIsFolder = type(isfolder) == "function"
local hasWriteFile = type(writefile) == "function"
local hasAppendFile = type(appendfile) == "function"
local hasDelFile = type(delfile) == "function"

local COPIER_FOLDER = "syahub coppy"
local canUseFolder = false
if hasMakeFolder then
    if not hasIsFolder or not isfolder(COPIER_FOLDER) then
        pcall(makefolder, COPIER_FOLDER)
    end
end
if hasWriteFile then
    local testPath = COPIER_FOLDER .. "/.syaa_test"
    if pcall(writefile, testPath, "ok") then
        canUseFolder = true
        if hasDelFile then pcall(delfile, testPath) end
    end
end

if UiParent:FindFirstChild("SyaaMapCopierUI") then UiParent.SyaaMapCopierUI:Destroy() end
if UiParent:FindFirstChild("SyaaCustomNotif") then UiParent.SyaaCustomNotif:Destroy() end

local LOGO_ASSET = "rbxassetid://70769500661611"

local connections = {}
local isDestroyed = false

local function trackConn(conn)
    table.insert(connections, conn)
    return conn
end

local function cleanupAll()
    if isDestroyed then return end
    isDestroyed = true
    for _, conn in ipairs(connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(connections)
end

local NEO = {
    White       = Color3.fromRGB(255, 255, 255),
    SurfaceHi   = Color3.fromRGB(232, 248, 253),
    Surface     = Color3.fromRGB(210, 239, 248),
    SurfaceLo   = Color3.fromRGB(186, 226, 240),
    InsetDark   = Color3.fromRGB(168, 214, 232),
    InsetMid    = Color3.fromRGB(194, 232, 245),
    InsetLight  = Color3.fromRGB(224, 246, 253),
    ShadowSoft  = Color3.fromRGB(122, 174, 198),
    Navy        = Color3.fromRGB(3, 4, 94),
    SubText     = Color3.fromRGB(48, 96, 130),
    Ocean       = Color3.fromRGB(0, 119, 182),
    Cyan        = Color3.fromRGB(0, 180, 216),
    Sky         = Color3.fromRGB(144, 224, 239),
    Ice         = Color3.fromRGB(202, 240, 248),
    Success     = Color3.fromRGB(12, 166, 112),
    Error       = Color3.fromRGB(224, 52, 78),
}

local function applyRaisedSurface(frame, cornerPx, isPill)
    frame.BackgroundColor3 = NEO.White
    frame.BorderSizePixel = 0
    Instance.new("UICorner", frame).CornerRadius = isPill and UDim.new(1, 0) or UDim.new(0, cornerPx or 16)

    local grad = Instance.new("UIGradient", frame)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, NEO.SurfaceHi),
        ColorSequenceKeypoint.new(0.55, NEO.Surface),
        ColorSequenceKeypoint.new(1, NEO.SurfaceLo),
    })
    grad.Rotation = 135

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = NEO.White
    stroke.Thickness = 1.4
    stroke.Transparency = 0.08

    local stGrad = Instance.new("UIGradient", stroke)
    stGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, NEO.White),
        ColorSequenceKeypoint.new(0.45, NEO.Surface),
        ColorSequenceKeypoint.new(1, NEO.ShadowSoft),
    })
    stGrad.Rotation = 135

    return stroke, grad
end

local function applyInsetSurface(frame, cornerPx, isPill)
    frame.BackgroundColor3 = NEO.White
    frame.BorderSizePixel = 0
    Instance.new("UICorner", frame).CornerRadius = isPill and UDim.new(1, 0) or UDim.new(0, cornerPx or 14)

    local grad = Instance.new("UIGradient", frame)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, NEO.InsetDark),
        ColorSequenceKeypoint.new(0.5, NEO.InsetMid),
        ColorSequenceKeypoint.new(1, NEO.InsetLight),
    })
    grad.Rotation = 135

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = NEO.White
    stroke.Thickness = 1.4
    stroke.Transparency = 0.05

    local stGrad = Instance.new("UIGradient", stroke)
    stGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, NEO.ShadowSoft),
        ColorSequenceKeypoint.new(0.5, NEO.InsetMid),
        ColorSequenceKeypoint.new(1, NEO.White),
    })
    stGrad.Rotation = 135

    return stroke, grad
end

local function addSoftEmboss(wrapper, cornerPx, isPill, offsetPx)
    offsetPx = offsetPx or 1.5
    local radius = isPill and UDim.new(1, 0) or UDim.new(0, cornerPx or 14)

    local hi = Instance.new("Frame", wrapper)
    hi.Size = UDim2.new(1, 0, 1, 0)
    hi.Position = UDim2.new(0, -offsetPx, 0, -offsetPx)
    hi.BackgroundColor3 = NEO.White
    hi.BackgroundTransparency = 0.28
    hi.BorderSizePixel = 0
    hi.ZIndex = 1
    Instance.new("UICorner", hi).CornerRadius = radius

    local lo = Instance.new("Frame", wrapper)
    lo.Size = UDim2.new(1, 0, 1, 0)
    lo.Position = UDim2.new(0, offsetPx, 0, offsetPx)
    lo.BackgroundColor3 = NEO.ShadowSoft
    lo.BackgroundTransparency = 0.4
    lo.BorderSizePixel = 0
    lo.ZIndex = 1
    Instance.new("UICorner", lo).CornerRadius = radius

    return hi, lo
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SyaaMapCopierUI"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = UiParent

local NotifGui = Instance.new("ScreenGui")
NotifGui.Name = "SyaaCustomNotif"
NotifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
NotifGui.ResetOnSpawn = false
NotifGui.Parent = UiParent

trackConn(ScreenGui.Destroying:Connect(cleanupAll))

local NotifHolder = Instance.new("Frame", NotifGui)
NotifHolder.Size = UDim2.new(0, 266, 1, -24)
NotifHolder.Position = UDim2.new(1, -278, 0, 14)
NotifHolder.BackgroundTransparency = 1

local NotifLayout = Instance.new("UIListLayout", NotifHolder)
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifLayout.Padding = UDim.new(0, 8)

local notifOrder = 0
local function showNotification(title, text, mode, duration)
    if isDestroyed or not NotifHolder.Parent then return end
    duration = duration or 3.2
    notifOrder += 1

    local accentColor = NEO.Ocean
    if mode == "success" then
        accentColor = NEO.Success
    elseif mode == "error" then
        accentColor = NEO.Error
    end

    local Wrapper = Instance.new("Frame")
    Wrapper.Size = UDim2.new(1, 0, 0, 58)
    Wrapper.BackgroundTransparency = 1
    Wrapper.LayoutOrder = notifOrder
    Wrapper.Parent = NotifHolder

    local CardCanvas = Instance.new("CanvasGroup", Wrapper)
    CardCanvas.AnchorPoint = Vector2.new(0.5, 0.5)
    CardCanvas.Size = UDim2.new(1, 0, 1, 0)
    CardCanvas.Position = UDim2.new(0.5, 70, 0.5, 0)
    CardCanvas.Rotation = 5
    CardCanvas.BackgroundTransparency = 1
    CardCanvas.GroupTransparency = 1

    local CardScale = Instance.new("UIScale", CardCanvas)
    CardScale.Scale = 0.84

    local Card = Instance.new("Frame", CardCanvas)
    Card.AnchorPoint = Vector2.new(0.5, 0.5)
    Card.Size = UDim2.new(1, -8, 1, -8)
    Card.Position = UDim2.new(0.5, 0, 0.5, 0)
    applyRaisedSurface(Card, 16, false)

    local Dot = Instance.new("Frame", Card)
    Dot.Size = UDim2.new(0, 4, 0, 24)
    Dot.Position = UDim2.new(0, 11, 0.5, -13)
    Dot.BackgroundColor3 = accentColor
    Dot.BorderSizePixel = 0
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    local TitleLbl = Instance.new("TextLabel", Card)
    TitleLbl.Size = UDim2.new(1, -30, 0, 15)
    TitleLbl.Position = UDim2.new(0, 22, 0, 7)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Text = title
    TitleLbl.TextColor3 = NEO.Navy
    TitleLbl.Font = Enum.Font.GothamBold
    TitleLbl.TextSize = 11.5
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd

    local BodyLbl = Instance.new("TextLabel", Card)
    BodyLbl.Size = UDim2.new(1, -30, 0, 14)
    BodyLbl.Position = UDim2.new(0, 22, 0, 23)
    BodyLbl.BackgroundTransparency = 1
    BodyLbl.Text = text
    BodyLbl.TextColor3 = NEO.SubText
    BodyLbl.Font = Enum.Font.GothamMedium
    BodyLbl.TextSize = 10
    BodyLbl.TextXAlignment = Enum.TextXAlignment.Left
    BodyLbl.TextTruncate = Enum.TextTruncate.AtEnd

    local BarTrack = Instance.new("Frame", Card)
    BarTrack.Size = UDim2.new(1, -24, 0, 3)
    BarTrack.Position = UDim2.new(0, 12, 1, -6)
    BarTrack.BackgroundColor3 = NEO.InsetDark
    BarTrack.BorderSizePixel = 0
    Instance.new("UICorner", BarTrack).CornerRadius = UDim.new(1, 0)

    local Bar = Instance.new("Frame", BarTrack)
    Bar.Size = UDim2.new(1, 0, 1, 0)
    Bar.BackgroundColor3 = accentColor
    Bar.BorderSizePixel = 0
    Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

    TweenService:Create(CardCanvas, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Rotation = 0,
        GroupTransparency = 0,
    }):Play()
    TweenService:Create(CardScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    }):Play()
    TweenService:Create(Bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 1, 0),
    }):Play()

    task.delay(duration, function()
        if not Wrapper.Parent then return end
        local twOut = TweenService:Create(CardCanvas, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, 70, 0.5, 0),
            Rotation = -5,
            GroupTransparency = 1,
        })
        TweenService:Create(CardScale, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Scale = 0.84,
        }):Play()
        twOut:Play()
        twOut.Completed:Wait()
        if Wrapper.Parent then
            local collapse = TweenService:Create(Wrapper, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
                Size = UDim2.new(1, 0, 0, 0),
            })
            collapse:Play()
            collapse.Completed:Wait()
            if Wrapper.Parent then Wrapper:Destroy() end
        end
    end)
end

local function makeDraggable(dragArea, moveObject, onMove)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    local dragged = false

    trackConn(dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragged = false
            dragStart = input.Position
            startPos = moveObject.Position

            local endConn
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if endConn then endConn:Disconnect() end
                end
            end)
        end
    end))

    trackConn(dragArea.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))

    trackConn(UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then
                dragged = true
            end
            local newPos = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
            moveObject.Position = newPos
            if onMove then onMove(newPos) end
        end
    end))

    return function()
        return dragged
    end
end

local ToggleCanvas = Instance.new("CanvasGroup", ScreenGui)
ToggleCanvas.AnchorPoint = Vector2.new(0.5, 0.5)
ToggleCanvas.Size = UDim2.new(0, 58, 0, 58)
ToggleCanvas.Position = UDim2.new(0, 46, 0.5, 0)
ToggleCanvas.BackgroundTransparency = 1
ToggleCanvas.GroupTransparency = 1
ToggleCanvas.Visible = false

local ToggleScale = Instance.new("UIScale", ToggleCanvas)
ToggleScale.Scale = 0.5

local ToggleBtn = Instance.new("TextButton", ToggleCanvas)
ToggleBtn.AnchorPoint = Vector2.new(0.5, 0.5)
ToggleBtn.Size = UDim2.new(0, 48, 0, 48)
ToggleBtn.Position = UDim2.new(0.5, 0, 0.5, 0)
ToggleBtn.Text = ""
ToggleBtn.AutoButtonColor = false
applyRaisedSurface(ToggleBtn, 0, true)

local ToggleInset = Instance.new("Frame", ToggleBtn)
ToggleInset.AnchorPoint = Vector2.new(0.5, 0.5)
ToggleInset.Size = UDim2.new(1, -8, 1, -8)
ToggleInset.Position = UDim2.new(0.5, 0, 0.5, 0)
applyInsetSurface(ToggleInset, 0, true)

local ToggleLogo = Instance.new("ImageLabel", ToggleInset)
ToggleLogo.AnchorPoint = Vector2.new(0.5, 0.5)
ToggleLogo.Size = UDim2.new(1, -2, 1, -2)
ToggleLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
ToggleLogo.BackgroundTransparency = 1
ToggleLogo.Image = LOGO_ASSET
ToggleLogo.ScaleType = Enum.ScaleType.Crop
Instance.new("UICorner", ToggleLogo).CornerRadius = UDim.new(1, 0)

local wasToggleDragged = makeDraggable(ToggleBtn, ToggleCanvas)

local savedPos = UDim2.new(0.5, 0, 0.5, 0)

local MainCanvas = Instance.new("CanvasGroup", ScreenGui)
MainCanvas.AnchorPoint = Vector2.new(0.5, 0.5)
MainCanvas.Size = UDim2.new(0, 444, 0, 255)
MainCanvas.Position = UDim2.new(savedPos.X.Scale, savedPos.X.Offset, savedPos.Y.Scale, savedPos.Y.Offset + 22)
MainCanvas.Rotation = -4
MainCanvas.BackgroundTransparency = 1
MainCanvas.GroupTransparency = 1
MainCanvas.Visible = false

local MainScale = Instance.new("UIScale", MainCanvas)
MainScale.Scale = 0.82

local MainFrame = Instance.new("Frame", MainCanvas)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Size = UDim2.new(0, 432, 0, 243)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
applyRaisedSurface(MainFrame, 24, false)

local GlareFrame = Instance.new("Frame", MainFrame)
GlareFrame.Size = UDim2.new(1, 0, 1, 0)
GlareFrame.BackgroundColor3 = NEO.White
GlareFrame.BackgroundTransparency = 0.65
GlareFrame.BorderSizePixel = 0
GlareFrame.ZIndex = 10
GlareFrame.Visible = false
Instance.new("UICorner", GlareFrame).CornerRadius = UDim.new(0, 24)

local GlareGrad = Instance.new("UIGradient", GlareFrame)
GlareGrad.Rotation = 25
GlareGrad.Offset = Vector2.new(-1.2, 0)
GlareGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(0.42, 1),
    NumberSequenceKeypoint.new(0.5, 0.2),
    NumberSequenceKeypoint.new(0.58, 1),
    NumberSequenceKeypoint.new(1, 1),
})

local function playGlareSweep()
    GlareFrame.Visible = true
    GlareGrad.Offset = Vector2.new(-1.2, 0)
    local tw = TweenService:Create(GlareGrad, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Offset = Vector2.new(1.2, 0),
    })
    tw:Play()
    tw.Completed:Connect(function()
        if GlareFrame and GlareFrame.Parent then
            GlareFrame.Visible = false
        end
    end)
end

local Header = Instance.new("Frame", MainFrame)
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundTransparency = 1
makeDraggable(Header, MainCanvas, function(pos)
    savedPos = pos
end)

local LogoWrap = Instance.new("Frame", Header)
LogoWrap.Size = UDim2.new(0, 26, 0, 26)
LogoWrap.Position = UDim2.new(0, 15, 0.5, -13)
LogoWrap.BackgroundTransparency = 1
addSoftEmboss(LogoWrap, 0, true, 1.5)

local LogoCircle = Instance.new("Frame", LogoWrap)
LogoCircle.Size = UDim2.new(1, 0, 1, 0)
LogoCircle.ZIndex = 2
applyRaisedSurface(LogoCircle, 0, true)

local HeaderLogo = Instance.new("ImageLabel", LogoCircle)
HeaderLogo.AnchorPoint = Vector2.new(0.5, 0.5)
HeaderLogo.Size = UDim2.new(1, -4, 1, -4)
HeaderLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
HeaderLogo.BackgroundTransparency = 1
HeaderLogo.Image = LOGO_ASSET
HeaderLogo.ScaleType = Enum.ScaleType.Crop
HeaderLogo.ZIndex = 3
Instance.new("UICorner", HeaderLogo).CornerRadius = UDim.new(1, 0)

local TitleLbl = Instance.new("TextLabel", Header)
TitleLbl.Size = UDim2.new(0, 130, 1, 0)
TitleLbl.Position = UDim2.new(0, 49, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "Syaa Map Copier Enhanced"
TitleLbl.TextColor3 = NEO.Navy
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 13.5
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left

local VerBadge = Instance.new("Frame", Header)
VerBadge.Size = UDim2.new(0, 56, 0, 18)
VerBadge.Position = UDim2.new(0, 174, 0.5, -9)
applyInsetSurface(VerBadge, 0, true)

local VerText = Instance.new("TextLabel", VerBadge)
VerText.Size = UDim2.new(1, 0, 1, 0)
VerText.BackgroundTransparency = 1
VerText.Text = "Enhanced 1.0"
VerText.TextColor3 = NEO.Ocean
VerText.Font = Enum.Font.GothamBold
VerText.TextSize = 9.5

local function createNeoCircleBtn(xOffset)
    local wrap = Instance.new("Frame", Header)
    wrap.AnchorPoint = Vector2.new(0.5, 0.5)
    wrap.Size = UDim2.new(0, 24, 0, 24)
    wrap.Position = UDim2.new(1, xOffset, 0.5, 0)
    wrap.BackgroundTransparency = 1
    addSoftEmboss(wrap, 0, true, 1.5)

    local btn = Instance.new("TextButton", wrap)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 2
    applyRaisedSurface(btn, 0, true)

    btn.MouseButton1Down:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
            Position = UDim2.new(0, 1, 0, 1),
        }):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Back), {
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
    end)

    return btn
end

local MinBtn = createNeoCircleBtn(-56)
local minBar = Instance.new("Frame", MinBtn)
minBar.AnchorPoint = Vector2.new(0.5, 0.5)
minBar.Size = UDim2.new(0, 9, 0, 2)
minBar.Position = UDim2.new(0.5, 0, 0.5, 0)
minBar.BackgroundColor3 = NEO.Ocean
minBar.BorderSizePixel = 0
minBar.ZIndex = 3
Instance.new("UICorner", minBar).CornerRadius = UDim.new(1, 0)

local CloseBtn = createNeoCircleBtn(-25)
for _, angle in ipairs({ 45, -45 }) do
    local bar = Instance.new("Frame", CloseBtn)
    bar.AnchorPoint = Vector2.new(0.5, 0.5)
    bar.Size = UDim2.new(0, 10, 0, 2)
    bar.Position = UDim2.new(0.5, 0, 0.5, 0)
    bar.Rotation = angle
    bar.BackgroundColor3 = NEO.Error
    bar.BorderSizePixel = 0
    bar.ZIndex = 3
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
end

local isAnimating = false

local function offsetPos(pos, dy)
    return UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset + dy)
end

local function openMainUI()
    if isAnimating then return end
    isAnimating = true

    if ToggleCanvas.Visible then
        local twIconOut = TweenService:Create(ToggleCanvas, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            GroupTransparency = 1,
            Rotation = 20,
        })
        TweenService:Create(ToggleScale, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Scale = 0.5,
        }):Play()
        twIconOut:Play()
        twIconOut.Completed:Wait()
        ToggleCanvas.Visible = false
    end

    MainCanvas.Position = offsetPos(savedPos, 22)
    MainCanvas.Rotation = -4
    MainCanvas.GroupTransparency = 1
    MainScale.Scale = 0.82
    MainCanvas.Visible = true

    local twOpen = TweenService:Create(MainCanvas, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = savedPos,
        Rotation = 0,
        GroupTransparency = 0,
    })
    TweenService:Create(MainScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    }):Play()

    twOpen:Play()
    task.delay(0.14, playGlareSweep)
    twOpen.Completed:Wait()
    isAnimating = false
end

local function minimizeMainUI()
    if isAnimating then return end
    isAnimating = true

    local twClose = TweenService:Create(MainCanvas, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
        Position = offsetPos(savedPos, 18),
        Rotation = 4,
        GroupTransparency = 1,
    })
    TweenService:Create(MainScale, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Scale = 0.80,
    }):Play()
    twClose:Play()
    twClose.Completed:Wait()
    MainCanvas.Visible = false

    ToggleCanvas.Rotation = -20
    ToggleCanvas.GroupTransparency = 1
    ToggleScale.Scale = 0.5
    ToggleCanvas.Visible = true

    local twIconIn = TweenService:Create(ToggleCanvas, TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        GroupTransparency = 0,
        Rotation = 0,
    })
    TweenService:Create(ToggleScale, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    }):Play()
    twIconIn:Play()
    twIconIn.Completed:Wait()
    isAnimating = false
end

MinBtn.Activated:Connect(minimizeMainUI)

ToggleBtn.Activated:Connect(function()
    if wasToggleDragged() then return end
    openMainUI()
end)

CloseBtn.Activated:Connect(function()
    if isAnimating then return end
    isAnimating = true
    local twOut = TweenService:Create(MainCanvas, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
        Position = offsetPos(savedPos, 18),
        Rotation = -5,
        GroupTransparency = 1,
    })
    TweenService:Create(MainScale, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Scale = 0.72,
    }):Play()
    twOut:Play()
    twOut.Completed:Wait()
    cleanupAll()
    ScreenGui:Destroy()
    NotifGui:Destroy()
end)

local Body = Instance.new("Frame", MainFrame)
Body.Size = UDim2.new(1, -28, 1, -56)
Body.Position = UDim2.new(0, 14, 0, 44)
Body.BackgroundTransparency = 1

local OptionsCard = Instance.new("Frame", Body)
OptionsCard.Size = UDim2.new(0, 214, 1, 0)
applyInsetSurface(OptionsCard, 17, false)

local optPad = Instance.new("UIPadding", OptionsCard)
optPad.PaddingTop = UDim.new(0, 6)
optPad.PaddingBottom = UDim.new(0, 6)
optPad.PaddingLeft = UDim.new(0, 9)
optPad.PaddingRight = UDim.new(0, 9)

local optLayout = Instance.new("UIListLayout", OptionsCard)
optLayout.SortOrder = Enum.SortOrder.LayoutOrder
optLayout.Padding = UDim.new(0, 2)

local function createSwitchRow(text, defaultState, order, onChanged)
    local row = Instance.new("TextButton", OptionsCard)
    row.Size = UDim2.new(1, 0, 0, 23)
    row.BackgroundColor3 = NEO.White
    row.BackgroundTransparency = 1
    row.Text = ""
    row.AutoButtonColor = false
    row.LayoutOrder = order
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -40, 1, 0)
    lbl.Position = UDim2.new(0, 5, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = NEO.Navy
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10.5
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd

    local track = Instance.new("Frame", row)
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Size = UDim2.new(0, 30, 0, 15)
    track.Position = UDim2.new(1, -3, 0.5, 0)
    track.BackgroundColor3 = defaultState and NEO.Cyan or NEO.InsetDark
    track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local trackStroke = Instance.new("UIStroke", track)
    trackStroke.Color = defaultState and NEO.Ocean or NEO.ShadowSoft
    trackStroke.Thickness = 1
    trackStroke.Transparency = 0.25

    local thumb = Instance.new("Frame", track)
    thumb.AnchorPoint = Vector2.new(0, 0.5)
    thumb.Size = UDim2.new(0, 11, 0, 11)
    thumb.Position = defaultState and UDim2.new(0, 17, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
    thumb.BackgroundColor3 = NEO.White
    thumb.BorderSizePixel = 0
    Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

    local thumbStroke = Instance.new("UIStroke", thumb)
    thumbStroke.Color = NEO.ShadowSoft
    thumbStroke.Thickness = 0.8
    thumbStroke.Transparency = 0.4

    local state = defaultState
    local locked = false

    local function refreshVisual()
        local active = state and not locked
        TweenService:Create(track, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
            BackgroundColor3 = active and NEO.Cyan or NEO.InsetDark,
            BackgroundTransparency = locked and 0.5 or 0,
        }):Play()
        TweenService:Create(trackStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
            Color = active and NEO.Ocean or NEO.ShadowSoft,
            Transparency = locked and 0.65 or 0.25,
        }):Play()
        TweenService:Create(thumb, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = state and UDim2.new(0, 17, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
            BackgroundTransparency = locked and 0.5 or 0,
        }):Play()
        lbl.TextTransparency = locked and 0.55 or 0
    end

    row.MouseEnter:Connect(function()
        if not locked then row.BackgroundTransparency = 0.72 end
    end)
    row.MouseLeave:Connect(function()
        row.BackgroundTransparency = 1
    end)

    row.Activated:Connect(function()
        if locked then return end
        state = not state
        refreshVisual()
        if onChanged then onChanged(state) end
    end)

    return {
        get = function() return state end,
        setLocked = function(isLocked)
            locked = isLocked
            refreshVisual()
        end,
    }
end

local cbWs      = createSwitchRow("Workspace (Map)", true, 1)
local cbLight   = createSwitchRow("Lighting & Sky", true, 2)
local cbRs      = createSwitchRow("ReplicatedStorage", true, 3)
local cbSg      = createSwitchRow("StarterGui (UI)", true, 4)
local cbSps     = createSwitchRow("StarterPlayerScripts", false, 5)
local cbPermission = createSwitchRow("Saya punya izin backup", false, 6)
local cbAll     = createSwitchRow("Save All (Full Game)", false, 7, function(isAll)
    cbWs.setLocked(isAll)
    cbLight.setLocked(isAll)
    cbRs.setLocked(isAll)
    cbSg.setLocked(isAll)
    cbSps.setLocked(isAll)
end)

local RightCol = Instance.new("Frame", Body)
RightCol.Size = UDim2.new(1, -224, 1, 0)
RightCol.Position = UDim2.new(0, 224, 0, 0)
RightCol.BackgroundTransparency = 1

local rightLayout = Instance.new("UIListLayout", RightCol)
rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
rightLayout.Padding = UDim.new(0, 8)

local NameBoxFrame = Instance.new("Frame", RightCol)
NameBoxFrame.Size = UDim2.new(1, 0, 0, 32)
NameBoxFrame.LayoutOrder = 1
local nameStroke = applyInsetSurface(NameBoxFrame, 0, true)

local NameInput = Instance.new("TextBox", NameBoxFrame)
NameInput.Size = UDim2.new(1, -22, 1, 0)
NameInput.Position = UDim2.new(0, 11, 0, 0)
NameInput.BackgroundTransparency = 1
NameInput.Text = ""
NameInput.PlaceholderText = "Nama map (wajib, maks. 40 karakter)"
NameInput.PlaceholderColor3 = NEO.SubText
NameInput.TextColor3 = NEO.Navy
NameInput.Font = Enum.Font.GothamMedium
NameInput.TextSize = 10.5
NameInput.TextXAlignment = Enum.TextXAlignment.Left
NameInput.ClearTextOnFocus = false

NameInput.Focused:Connect(function()
    TweenService:Create(nameStroke, TweenInfo.new(0.18), { Color = NEO.Cyan }):Play()
end)
NameInput.FocusLost:Connect(function()
    TweenService:Create(nameStroke, TweenInfo.new(0.18), { Color = NEO.White }):Play()
end)

local FormatSection = Instance.new("Frame", RightCol)
FormatSection.Size = UDim2.new(1, 0, 0, 48)
FormatSection.BackgroundTransparency = 1
FormatSection.LayoutOrder = 2

local FormatLbl = Instance.new("TextLabel", FormatSection)
FormatLbl.Size = UDim2.new(1, -8, 0, 14)
FormatLbl.Position = UDim2.new(0, 5, 0, 0)
FormatLbl.BackgroundTransparency = 1
FormatLbl.Text = "Format Output"
FormatLbl.TextColor3 = NEO.SubText
FormatLbl.Font = Enum.Font.GothamBold
FormatLbl.TextSize = 10
FormatLbl.TextXAlignment = Enum.TextXAlignment.Left

local TabContainer = Instance.new("Frame", FormatSection)
TabContainer.Size = UDim2.new(1, 0, 0, 32)
TabContainer.Position = UDim2.new(0, 0, 0, 16)
applyInsetSurface(TabContainer, 0, true)

local TabPad = Instance.new("UIPadding", TabContainer)
TabPad.PaddingLeft = UDim.new(0, 3)
TabPad.PaddingRight = UDim.new(0, 3)
TabPad.PaddingTop = UDim.new(0, 3)
TabPad.PaddingBottom = UDim.new(0, 3)

local TabLayout = Instance.new("UIListLayout", TabContainer)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.Padding = UDim.new(0, 4)

local currentFormat = ".rbxlx"
local formatBtns = {}
local formats = { ".rbxlx", ".rbxmx" }

for _, fmt in ipairs(formats) do
    local btn = Instance.new("TextButton", TabContainer)
    btn.Size = UDim2.new(0.5, -2, 1, 0)
    local isSel = (fmt == currentFormat)
    btn.BackgroundColor3 = isSel and NEO.Ocean or NEO.InsetMid
    btn.BackgroundTransparency = isSel and 0 or 1
    btn.Text = ""
    btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

    local lbl = Instance.new("TextLabel", btn)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = fmt
    lbl.TextColor3 = isSel and NEO.White or NEO.SubText
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10.5

    local st = Instance.new("UIStroke", btn)
    st.Color = NEO.White
    st.Thickness = 1
    st.Transparency = isSel and 0.45 or 1

    formatBtns[fmt] = { btn = btn, lbl = lbl, stroke = st }

    btn.Activated:Connect(function()
        currentFormat = fmt
        for n, data in pairs(formatBtns) do
            local selected = (n == currentFormat)
            TweenService:Create(data.btn, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
                BackgroundColor3 = selected and NEO.Ocean or NEO.InsetMid,
                BackgroundTransparency = selected and 0 or 1,
            }):Play()
            TweenService:Create(data.lbl, TweenInfo.new(0.2), {
                TextColor3 = selected and NEO.White or NEO.SubText,
            }):Play()
            TweenService:Create(data.stroke, TweenInfo.new(0.2), {
                Transparency = selected and 0.45 or 1,
            }):Play()
        end
    end)
end


-- Advanced Export Options (safe subset adapted from source options).
local exportOptions = {
    skipPlayerCharacters = true,
    skipNonArchivable = true,
    ignoreClassesText = "Camera, Terrain, TouchTransmitter",
    scanBatchSize = 250,
    writeBatchSize = 100,
    showDetailedStatus = true,
}
local optionModal = Instance.new("Frame", ScreenGui)
optionModal.Name = "AdvancedExportOptions"
optionModal.Size = UDim2.new(0, 330, 0, 270)
optionModal.AnchorPoint = Vector2.new(0.5, 0.5)
optionModal.Position = UDim2.new(0.5, 0, 0.5, 0)
optionModal.BackgroundColor3 = NEO.Surface
optionModal.Visible = false
optionModal.ZIndex = 30
optionModal.BorderSizePixel = 0
applyRaisedSurface(optionModal, 18, false)

local modalTitle = Instance.new("TextLabel", optionModal)
modalTitle.Size = UDim2.new(1, -50, 0, 32)
modalTitle.Position = UDim2.new(0, 14, 0, 8)
modalTitle.BackgroundTransparency = 1
modalTitle.Text = "Advanced Export Options"
modalTitle.TextColor3 = NEO.Navy
modalTitle.Font = Enum.Font.GothamBold
modalTitle.TextSize = 13
modalTitle.TextXAlignment = Enum.TextXAlignment.Left
modalTitle.ZIndex = 31

local modalClose = Instance.new("TextButton", optionModal)
modalClose.Size = UDim2.new(0, 28, 0, 26)
modalClose.Position = UDim2.new(1, -38, 0, 9)
modalClose.Text = "×"
modalClose.TextColor3 = NEO.Navy
modalClose.Font = Enum.Font.GothamBold
modalClose.TextSize = 18
modalClose.BackgroundColor3 = NEO.InsetMid
modalClose.BorderSizePixel = 0
modalClose.ZIndex = 31
Instance.new("UICorner", modalClose).CornerRadius = UDim.new(0, 8)

local modalBody = Instance.new("Frame", optionModal)
modalBody.Size = UDim2.new(1, -24, 1, -54)
modalBody.Position = UDim2.new(0, 12, 0, 44)
modalBody.BackgroundTransparency = 1
modalBody.ZIndex = 31
local modalLayout = Instance.new("UIListLayout", modalBody)
modalLayout.Padding = UDim.new(0, 5)
modalLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function makeOptionToggle(labelText, key, order)
    local row = Instance.new("TextButton", modalBody)
    row.Size = UDim2.new(1, 0, 0, 25)
    row.LayoutOrder = order
    row.BackgroundColor3 = NEO.InsetLight
    row.BackgroundTransparency = 0.2
    row.Text = ""
    row.AutoButtonColor = false
    row.ZIndex = 32
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(1, -48, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = NEO.Navy
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 33

    local state = Instance.new("TextLabel", row)
    state.Size = UDim2.new(0, 34, 0, 17)
    state.Position = UDim2.new(1, -40, 0.5, -8)
    state.BackgroundColor3 = exportOptions[key] and NEO.Cyan or NEO.InsetDark
    state.Text = exportOptions[key] and "ON" or "OFF"
    state.TextColor3 = exportOptions[key] and NEO.White or NEO.SubText
    state.Font = Enum.Font.GothamBold
    state.TextSize = 8
    state.ZIndex = 33
    Instance.new("UICorner", state).CornerRadius = UDim.new(1, 0)

    row.Activated:Connect(function()
        exportOptions[key] = not exportOptions[key]
        state.Text = exportOptions[key] and "ON" or "OFF"
        state.BackgroundColor3 = exportOptions[key] and NEO.Cyan or NEO.InsetDark
        state.TextColor3 = exportOptions[key] and NEO.White or NEO.SubText
    end)
end

makeOptionToggle("Skip player characters", "skipPlayerCharacters", 1)
makeOptionToggle("Skip non-Archivable objects", "skipNonArchivable", 2)
makeOptionToggle("Detailed progress status", "showDetailedStatus", 3)

local ignoreLabel = Instance.new("TextLabel", modalBody)
ignoreLabel.Size = UDim2.new(1, 0, 0, 15)
ignoreLabel.LayoutOrder = 4
ignoreLabel.BackgroundTransparency = 1
ignoreLabel.Text = "Ignore classes (comma separated)"
ignoreLabel.TextColor3 = NEO.SubText
ignoreLabel.Font = Enum.Font.GothamBold
ignoreLabel.TextSize = 9
ignoreLabel.TextXAlignment = Enum.TextXAlignment.Left
ignoreLabel.ZIndex = 33

local ignoreBox = Instance.new("TextBox", modalBody)
ignoreBox.Size = UDim2.new(1, 0, 0, 27)
ignoreBox.LayoutOrder = 5
ignoreBox.BackgroundColor3 = NEO.InsetLight
ignoreBox.TextColor3 = NEO.Navy
ignoreBox.PlaceholderColor3 = NEO.SubText
ignoreBox.Font = Enum.Font.Gotham
ignoreBox.TextSize = 9
ignoreBox.Text = exportOptions.ignoreClassesText
ignoreBox.ClearTextOnFocus = false
ignoreBox.ZIndex = 33
Instance.new("UICorner", ignoreBox).CornerRadius = UDim.new(0, 7)
ignoreBox.FocusLost:Connect(function()
    exportOptions.ignoreClassesText = ignoreBox.Text
end)

local batchLabel = Instance.new("TextLabel", modalBody)
batchLabel.Size = UDim2.new(1, 0, 0, 15)
batchLabel.LayoutOrder = 6
batchLabel.BackgroundTransparency = 1
batchLabel.Text = "Batch size (scan / write)"
batchLabel.TextColor3 = NEO.SubText
batchLabel.Font = Enum.Font.GothamBold
batchLabel.TextSize = 9
batchLabel.TextXAlignment = Enum.TextXAlignment.Left
batchLabel.ZIndex = 33

local batchButton = Instance.new("TextButton", modalBody)
batchButton.Size = UDim2.new(1, 0, 0, 27)
batchButton.LayoutOrder = 7
batchButton.BackgroundColor3 = NEO.InsetLight
batchButton.TextColor3 = NEO.Navy
batchButton.Font = Enum.Font.GothamBold
batchButton.TextSize = 9
batchButton.Text = "250 scan / 100 write  •  click to change"
batchButton.ZIndex = 33
Instance.new("UICorner", batchButton).CornerRadius = UDim.new(0, 7)
local batchPresets = {
    { scan = 100, write = 50 },
    { scan = 250, write = 100 },
    { scan = 500, write = 200 },
}
local batchIndex = 2
batchButton.Activated:Connect(function()
    batchIndex = batchIndex % #batchPresets + 1
    local preset = batchPresets[batchIndex]
    exportOptions.scanBatchSize = preset.scan
    exportOptions.writeBatchSize = preset.write
    batchButton.Text = tostring(preset.scan) .. " scan / " .. tostring(preset.write) .. " write  •  click to change"
end)

local applyOptions = Instance.new("TextButton", modalBody)
applyOptions.Size = UDim2.new(1, 0, 0, 28)
applyOptions.LayoutOrder = 8
applyOptions.BackgroundColor3 = NEO.Ocean
applyOptions.Text = "Simpan Pengaturan"
applyOptions.TextColor3 = NEO.White
applyOptions.Font = Enum.Font.GothamBold
applyOptions.TextSize = 10
applyOptions.ZIndex = 33
Instance.new("UICorner", applyOptions).CornerRadius = UDim.new(0, 8)

modalClose.Activated:Connect(function() optionModal.Visible = false end)
applyOptions.Activated:Connect(function()
    exportOptions.ignoreClassesText = ignoreBox.Text
    optionModal.Visible = false
    showNotification("Pengaturan Disimpan", "Advanced Export Options aktif untuk export berikutnya.", "success", 3)
end)

local advancedButton = Instance.new("TextButton", FormatSection)
advancedButton.Size = UDim2.new(0, 76, 0, 17)
advancedButton.Position = UDim2.new(1, -78, 0, -1)
advancedButton.BackgroundColor3 = NEO.InsetMid
advancedButton.Text = "⚙ Options"
advancedButton.TextColor3 = NEO.Ocean
advancedButton.Font = Enum.Font.GothamBold
advancedButton.TextSize = 8
advancedButton.ZIndex = 4
Instance.new("UICorner", advancedButton).CornerRadius = UDim.new(1, 0)
advancedButton.Activated:Connect(function()
    optionModal.Visible = true
end)


local ExecBed = Instance.new("Frame", RightCol)
ExecBed.Size = UDim2.new(1, 0, 0, 38)
ExecBed.LayoutOrder = 3
applyInsetSurface(ExecBed, 0, true)

local ExecBtn = Instance.new("TextButton", ExecBed)
ExecBtn.AnchorPoint = Vector2.new(0.5, 0.5)
ExecBtn.Size = UDim2.new(1, -6, 1, -6)
ExecBtn.Position = UDim2.new(0.5, 0, 0.5, 0)
ExecBtn.BackgroundColor3 = NEO.White
ExecBtn.Text = ""
ExecBtn.AutoButtonColor = false
ExecBtn.ClipsDescendants = true
ExecBtn.ZIndex = 2
Instance.new("UICorner", ExecBtn).CornerRadius = UDim.new(1, 0)

local ExecScale = Instance.new("UIScale", ExecBtn)
ExecScale.Scale = 1

local ExecGrad = Instance.new("UIGradient", ExecBtn)
ExecGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, NEO.Cyan),
    ColorSequenceKeypoint.new(1, NEO.Ocean),
})
ExecGrad.Rotation = 135

local execStroke = Instance.new("UIStroke", ExecBtn)
execStroke.Color = NEO.Ice
execStroke.Thickness = 1
execStroke.Transparency = 0.4

local ExecHighlight = Instance.new("Frame", ExecBtn)
ExecHighlight.Size = UDim2.new(1, 0, 0.5, 0)
ExecHighlight.BackgroundColor3 = NEO.White
ExecHighlight.BackgroundTransparency = 0.82
ExecHighlight.BorderSizePixel = 0
ExecHighlight.ZIndex = 2
local hlGrad = Instance.new("UIGradient", ExecHighlight)
hlGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(1, 1),
})
hlGrad.Rotation = 90

local ExecLbl = Instance.new("TextLabel", ExecBtn)
ExecLbl.Size = UDim2.new(1, 0, 1, 0)
ExecLbl.BackgroundTransparency = 1
ExecLbl.Text = "Mulai Copy Map"
ExecLbl.TextColor3 = NEO.White
ExecLbl.Font = Enum.Font.GothamBold
ExecLbl.TextSize = 12
ExecLbl.ZIndex = 3

ExecBtn.MouseEnter:Connect(function()
    TweenService:Create(ExecHighlight, TweenInfo.new(0.15), { BackgroundTransparency = 0.72 }):Play()
end)
ExecBtn.MouseLeave:Connect(function()
    TweenService:Create(ExecHighlight, TweenInfo.new(0.15), { BackgroundTransparency = 0.82 }):Play()
    TweenService:Create(ExecScale, TweenInfo.new(0.14, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end)
ExecBtn.MouseButton1Down:Connect(function()
    TweenService:Create(ExecScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Scale = 0.96 }):Play()
end)
ExecBtn.MouseButton1Up:Connect(function()
    TweenService:Create(ExecScale, TweenInfo.new(0.14, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end)

local StatusBox = Instance.new("Frame", RightCol)
StatusBox.Size = UDim2.new(1, 0, 0, 45)
StatusBox.LayoutOrder = 4
applyInsetSurface(StatusBox, 15, false)

local StatusDot = Instance.new("Frame", StatusBox)
StatusDot.Size = UDim2.new(0, 7, 0, 7)
StatusDot.Position = UDim2.new(0, 11, 0.5, -3.5)
StatusDot.BackgroundColor3 = NEO.Ocean
StatusDot.BorderSizePixel = 0
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local StatusLbl = Instance.new("TextLabel", StatusBox)
StatusLbl.Size = UDim2.new(1, -28, 1, -6)
StatusLbl.Position = UDim2.new(0, 23, 0, 3)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = hasWriteFile and "Executor OK • writefile tersedia" or "Executor tidak kompatibel • writefile tidak tersedia"
StatusLbl.TextColor3 = NEO.Navy
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.TextSize = 9.5
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.TextWrapped = true

task.defer(openMainUI)

local function xmlEscape(str)
    str = tostring(str or "")
    str = str:gsub("[%z\1-\8\11\12\14-\31]", "")
    str = str:gsub("&", "&amp;")
    str = str:gsub("<", "&lt;")
    str = str:gsub(">", "&gt;")
    str = str:gsub('"', "&quot;")
    str = str:gsub("'", "&apos;")
    return str
end

local function cdataEscape(str)
    str = tostring(str or "")
    str = str:gsub("[%z\1-\8\11\12\14-\31]", "")
    return str:gsub("%]%]>","]]]]><![CDATA[>")
end

local function fmtNum(n)
    if type(n) ~= "number" or n ~= n then return "0" end
    if n == math.huge then return "3.4028235e+38" end
    if n == -math.huge then return "-3.4028235e+38" end
    return tostring(n)
end

local function fmtInt(n)
    if type(n) ~= "number" or n ~= n then return "0" end
    if n == math.huge then return "2147483647" end
    if n == -math.huge then return "-2147483648" end
    return string.format("%.0f", math.floor(n + 0.5))
end

local function safeGet(inst, prop)
    local ok, val = pcall(function() return inst[prop] end)
    if ok then return val end
    return nil
end

local function writeProp(buf, xmlName, propType, val, refMap)
    if val == nil then return end
    if propType == "string" then
        table.insert(buf, '<string name="' .. xmlName .. '">' .. xmlEscape(val) .. '</string>')
    elseif propType == "ProtectedString" then
        table.insert(buf, '<ProtectedString name="' .. xmlName .. '"><![CDATA[' .. cdataEscape(val) .. ']]></ProtectedString>')
    elseif propType == "bool" then
        table.insert(buf, '<bool name="' .. xmlName .. '">' .. (val and "true" or "false") .. '</bool>')
    elseif propType == "int" then
        table.insert(buf, '<int name="' .. xmlName .. '">' .. fmtInt(val) .. '</int>')
    elseif propType == "int64" then
        table.insert(buf, '<int64 name="' .. xmlName .. '">' .. fmtInt(val) .. '</int64>')
    elseif propType == "float" then
        table.insert(buf, '<float name="' .. xmlName .. '">' .. fmtNum(val) .. '</float>')
    elseif propType == "double" then
        table.insert(buf, '<double name="' .. xmlName .. '">' .. fmtNum(val) .. '</double>')
    elseif propType == "token" then
        local num = type(val) == "number" and val or (val and val.Value)
        if num then
            table.insert(buf, '<token name="' .. xmlName .. '">' .. fmtInt(num) .. '</token>')
        end
    elseif propType == "Content" then
        if val == "" then
            table.insert(buf, '<Content name="' .. xmlName .. '"><null></null></Content>')
        else
            table.insert(buf, '<Content name="' .. xmlName .. '"><url>' .. xmlEscape(val) .. '</url></Content>')
        end
    elseif propType == "Ref" then
        local rid = refMap[val]
        table.insert(buf, '<Ref name="' .. xmlName .. '">' .. (rid or "null") .. '</Ref>')
    elseif propType == "BrickColor" then
        table.insert(buf, '<int name="' .. xmlName .. '">' .. fmtInt(val.Number) .. '</int>')
    elseif propType == "Vector2" then
        table.insert(buf, '<Vector2 name="' .. xmlName .. '"><X>' .. fmtNum(val.X) .. '</X><Y>' .. fmtNum(val.Y) .. '</Y></Vector2>')
    elseif propType == "Vector3" then
        table.insert(buf, '<Vector3 name="' .. xmlName .. '"><X>' .. fmtNum(val.X) .. '</X><Y>' .. fmtNum(val.Y) .. '</Y><Z>' .. fmtNum(val.Z) .. '</Z></Vector3>')
    elseif propType == "CoordinateFrame" then
        local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = val:GetComponents()
        table.insert(buf,
            '<CoordinateFrame name="' .. xmlName .. '">'
            .. '<X>' .. fmtNum(x) .. '</X><Y>' .. fmtNum(y) .. '</Y><Z>' .. fmtNum(z) .. '</Z>'
            .. '<R00>' .. fmtNum(r00) .. '</R00><R01>' .. fmtNum(r01) .. '</R01><R02>' .. fmtNum(r02) .. '</R02>'
            .. '<R10>' .. fmtNum(r10) .. '</R10><R11>' .. fmtNum(r11) .. '</R11><R12>' .. fmtNum(r12) .. '</R12>'
            .. '<R20>' .. fmtNum(r20) .. '</R20><R21>' .. fmtNum(r21) .. '</R21><R22>' .. fmtNum(r22) .. '</R22>'
            .. '</CoordinateFrame>'
        )
    elseif propType == "Color3" then
        table.insert(buf, '<Color3 name="' .. xmlName .. '"><R>' .. fmtNum(val.R) .. '</R><G>' .. fmtNum(val.G) .. '</G><B>' .. fmtNum(val.B) .. '</B></Color3>')
    elseif propType == "Color3uint8" then
        local r = math.clamp(math.floor(val.R * 255 + 0.5), 0, 255)
        local g = math.clamp(math.floor(val.G * 255 + 0.5), 0, 255)
        local b = math.clamp(math.floor(val.B * 255 + 0.5), 0, 255)
        local packed = 4278190080 + r * 65536 + g * 256 + b
        table.insert(buf, '<Color3uint8 name="' .. xmlName .. '">' .. string.format("%.0f", packed) .. '</Color3uint8>')
    elseif propType == "UDim" then
        table.insert(buf, '<UDim name="' .. xmlName .. '"><S>' .. fmtNum(val.Scale) .. '</S><O>' .. fmtInt(val.Offset) .. '</O></UDim>')
    elseif propType == "UDim2" then
        table.insert(buf, '<UDim2 name="' .. xmlName .. '"><XS>' .. fmtNum(val.X.Scale) .. '</XS><XO>' .. fmtInt(val.X.Offset) .. '</XO><YS>' .. fmtNum(val.Y.Scale) .. '</YS><YO>' .. fmtInt(val.Y.Offset) .. '</YO></UDim2>')
    elseif propType == "Rect2D" then
        table.insert(buf, '<Rect2D name="' .. xmlName .. '"><min><X>' .. fmtNum(val.Min.X) .. '</X><Y>' .. fmtNum(val.Min.Y) .. '</Y></min><max><X>' .. fmtNum(val.Max.X) .. '</X><Y>' .. fmtNum(val.Max.Y) .. '</Y></max></Rect2D>')
    elseif propType == "NumberRange" then
        table.insert(buf, '<NumberRange name="' .. xmlName .. '">' .. fmtNum(val.Min) .. ' ' .. fmtNum(val.Max) .. ' </NumberRange>')
    elseif propType == "NumberSequence" then
        local parts = {}
        for _, kp in ipairs(val.Keypoints) do
            table.insert(parts, fmtNum(kp.Time) .. ' ' .. fmtNum(kp.Value) .. ' ' .. fmtNum(kp.Envelope))
        end
        table.insert(buf, '<NumberSequence name="' .. xmlName .. '">' .. table.concat(parts, " ") .. ' </NumberSequence>')
    elseif propType == "ColorSequence" then
        local parts = {}
        for _, kp in ipairs(val.Keypoints) do
            table.insert(parts, fmtNum(kp.Time) .. ' ' .. fmtNum(kp.Value.R) .. ' ' .. fmtNum(kp.Value.G) .. ' ' .. fmtNum(kp.Value.B) .. ' 0')
        end
        table.insert(buf, '<ColorSequence name="' .. xmlName .. '">' .. table.concat(parts, " ") .. ' </ColorSequence>')
    elseif propType == "Font" then
        local fam = safeGet(val, "Family") or "rbxasset://fonts/families/SourceSansPro.json"
        local wt = safeGet(val, "Weight")
        local st = safeGet(val, "Style")
        local wtNum = wt and wt.Value or 400
        local stName = st and st.Name or "Normal"
        table.insert(buf, '<Font name="' .. xmlName .. '"><Family><url>' .. xmlEscape(fam) .. '</url></Family><Weight>' .. fmtInt(wtNum) .. '</Weight><Style>' .. xmlEscape(stName) .. '</Style></Font>')
    end
end

local function emitList(buf, inst, specs, refMap)
    for _, spec in ipairs(specs) do
        local val = safeGet(inst, spec[1])
        if val ~= nil then
            writeProp(buf, spec[3] or spec[1], spec[2], val, refMap)
        end
    end
end

local BASEPART_PROPS = {
    { "CFrame", "CoordinateFrame" },
    { "Size", "Vector3", "size" },
    { "Color", "Color3uint8", "Color3uint8" },
    { "Material", "token" },
    { "MaterialVariant", "string" },
    { "Transparency", "float" },
    { "Reflectance", "float" },
    { "Anchored", "bool" },
    { "CanCollide", "bool" },
    { "CanTouch", "bool" },
    { "CanQuery", "bool" },
    { "CastShadow", "bool" },
    { "Locked", "bool" },
    { "Massless", "bool" },
    { "CollisionGroup", "string" },
    { "TopSurface", "token" },
    { "BottomSurface", "token" },
    { "FrontSurface", "token" },
    { "BackSurface", "token" },
    { "LeftSurface", "token" },
    { "RightSurface", "token" },
}

local GUIOBJECT_PROPS = {
    { "Active", "bool" },
    { "AnchorPoint", "Vector2" },
    { "AutomaticSize", "token" },
    { "BackgroundColor3", "Color3" },
    { "BackgroundTransparency", "float" },
    { "BorderColor3", "Color3" },
    { "BorderMode", "token" },
    { "BorderSizePixel", "int" },
    { "ClipsDescendants", "bool" },
    { "Interactable", "bool" },
    { "LayoutOrder", "int" },
    { "Position", "UDim2" },
    { "Rotation", "float" },
    { "Size", "UDim2" },
    { "SizeConstraint", "token" },
    { "Visible", "bool" },
    { "ZIndex", "int" },
}

local TEXT_PROPS = {
    { "FontFace", "Font" },
    { "LineHeight", "float" },
    { "MaxVisibleGraphemes", "int" },
    { "RichText", "bool" },
    { "Text", "string" },
    { "TextColor3", "Color3" },
    { "TextScaled", "bool" },
    { "TextSize", "float" },
    { "TextStrokeColor3", "Color3" },
    { "TextStrokeTransparency", "float" },
    { "TextTransparency", "float" },
    { "TextTruncate", "token" },
    { "TextWrapped", "bool" },
    { "TextXAlignment", "token" },
    { "TextYAlignment", "token" },
}

local IMAGE_PROPS = {
    { "Image", "Content" },
    { "ImageColor3", "Color3" },
    { "ImageRectOffset", "Vector2" },
    { "ImageRectSize", "Vector2" },
    { "ImageTransparency", "float" },
    { "ResampleMode", "token" },
    { "ScaleType", "token" },
    { "SliceCenter", "Rect2D" },
    { "SliceScale", "float" },
    { "TileSize", "UDim2" },
}

local CLASS_PROPS = {
    Part = { { "Shape", "token", "shape" } },
    TrussPart = { { "Style", "token" } },
    SpawnLocation = {
        { "AllowTeamChangeOnTouch", "bool" },
        { "Duration", "int" },
        { "Enabled", "bool" },
        { "Neutral", "bool" },
        { "TeamColor", "BrickColor" },
    },
    Seat = { { "Disabled", "bool" } },
    VehicleSeat = {
        { "Disabled", "bool" },
        { "HeadsUpDisplay", "bool" },
        { "MaxSpeed", "float" },
        { "SteerFloat", "float" },
        { "Torque", "float" },
        { "TurnSpeed", "float" },
    },
    MeshPart = {
        { "MeshId", "Content" },
        { "TextureID", "Content" },
        { "DoubleSided", "bool" },
        { "RenderFidelity", "token" },
        { "CollisionFidelity", "token" },
    },
    SpecialMesh = {
        { "MeshType", "token" },
        { "MeshId", "Content" },
        { "TextureId", "Content" },
        { "Scale", "Vector3" },
        { "Offset", "Vector3" },
        { "VertexColor", "Vector3" },
    },
    FileMesh = {
        { "MeshId", "Content" },
        { "TextureId", "Content" },
        { "Scale", "Vector3" },
        { "Offset", "Vector3" },
        { "VertexColor", "Vector3" },
    },
    BlockMesh = { { "Scale", "Vector3" }, { "Offset", "Vector3" } },
    CylinderMesh = { { "Scale", "Vector3" }, { "Offset", "Vector3" } },
    Decal = {
        { "Color3", "Color3" },
        { "Face", "token" },
        { "Texture", "Content" },
        { "Transparency", "float" },
        { "ZIndex", "int" },
    },
    Texture = {
        { "Color3", "Color3" },
        { "Face", "token" },
        { "OffsetStudsU", "float" },
        { "OffsetStudsV", "float" },
        { "StudsPerTileU", "float" },
        { "StudsPerTileV", "float" },
        { "Texture", "Content" },
        { "Transparency", "float" },
        { "ZIndex", "int" },
    },
    SurfaceAppearance = {
        { "AlphaMode", "token" },
        { "Color", "Color3" },
        { "ColorMap", "Content" },
        { "MetalnessMap", "Content" },
        { "NormalMap", "Content" },
        { "RoughnessMap", "Content" },
    },
    Model = {
        { "LevelOfDetail", "token" },
        { "PrimaryPart", "Ref" },
    },
    Tool = {
        { "CanBeDropped", "bool" },
        { "Enabled", "bool" },
        { "Grip", "CoordinateFrame" },
        { "ManualActivationOnly", "bool" },
        { "RequiresHandle", "bool" },
        { "TextureId", "Content" },
        { "ToolTip", "string" },
    },
    Humanoid = {
        { "DisplayName", "string" },
        { "Health", "float" },
        { "MaxHealth", "float" },
        { "HipHeight", "float" },
        { "JumpHeight", "float" },
        { "JumpPower", "float" },
        { "RigType", "token" },
        { "UseJumpPower", "bool" },
        { "WalkSpeed", "float" },
    },
    Shirt = { { "ShirtTemplate", "Content" }, { "Color3", "Color3" } },
    Pants = { { "PantsTemplate", "Content" }, { "Color3", "Color3" } },
    ShirtGraphic = { { "Graphic", "Content" }, { "Color3", "Color3" } },
    Lighting = {
        { "Ambient", "Color3" },
        { "Brightness", "float" },
        { "ClockTime", "float" },
        { "ColorShift_Bottom", "Color3" },
        { "ColorShift_Top", "Color3" },
        { "EnvironmentDiffuseScale", "float" },
        { "EnvironmentSpecularScale", "float" },
        { "ExposureCompensation", "float" },
        { "FogColor", "Color3" },
        { "FogEnd", "float" },
        { "FogStart", "float" },
        { "GeographicLatitude", "float" },
        { "GlobalShadows", "bool" },
        { "OutdoorAmbient", "Color3" },
        { "ShadowSoftness", "float" },
        { "Technology", "token" },
    },
    Sky = {
        { "CelestialBodiesShown", "bool" },
        { "MoonAngularSize", "float" },
        { "MoonTextureId", "Content" },
        { "SkyboxBk", "Content" },
        { "SkyboxDn", "Content" },
        { "SkyboxFt", "Content" },
        { "SkyboxLf", "Content" },
        { "SkyboxRt", "Content" },
        { "SkyboxUp", "Content" },
        { "StarCount", "int" },
        { "SunAngularSize", "float" },
        { "SunTextureId", "Content" },
    },
    Atmosphere = {
        { "Color", "Color3" },
        { "Decay", "Color3" },
        { "Density", "float" },
        { "Glare", "float" },
        { "Haze", "float" },
        { "Offset", "float" },
    },
    BloomEffect = { { "Enabled", "bool" }, { "Intensity", "float" }, { "Size", "float" }, { "Threshold", "float" } },
    BlurEffect = { { "Enabled", "bool" }, { "Size", "float" } },
    ColorCorrectionEffect = { { "Brightness", "float" }, { "Contrast", "float" }, { "Enabled", "bool" }, { "Saturation", "float" }, { "TintColor", "Color3" } },
    SunRaysEffect = { { "Enabled", "bool" }, { "Intensity", "float" }, { "Spread", "float" } },
    DepthOfFieldEffect = { { "Enabled", "bool" }, { "FarIntensity", "float" }, { "FocusDistance", "float" }, { "InFocusRadius", "float" }, { "NearIntensity", "float" } },
    PointLight = { { "Brightness", "float" }, { "Color", "Color3" }, { "Enabled", "bool" }, { "Range", "float" }, { "Shadows", "bool" } },
    SpotLight = { { "Angle", "float" }, { "Brightness", "float" }, { "Color", "Color3" }, { "Enabled", "bool" }, { "Face", "token" }, { "Range", "float" }, { "Shadows", "bool" } },
    SurfaceLight = { { "Angle", "float" }, { "Brightness", "float" }, { "Color", "Color3" }, { "Enabled", "bool" }, { "Face", "token" }, { "Range", "float" }, { "Shadows", "bool" } },
    Attachment = { { "CFrame", "CoordinateFrame" }, { "Visible", "bool" } },
    WeldConstraint = { { "Enabled", "bool" }, { "Part0", "Ref" }, { "Part1", "Ref" } },
    RigidConstraint = { { "Enabled", "bool" }, { "Attachment0", "Ref" }, { "Attachment1", "Ref" } },
    Weld = { { "C0", "CoordinateFrame" }, { "C1", "CoordinateFrame" }, { "Enabled", "bool" }, { "Part0", "Ref" }, { "Part1", "Ref" } },
    Motor6D = { { "C0", "CoordinateFrame" }, { "C1", "CoordinateFrame" }, { "Enabled", "bool" }, { "Part0", "Ref" }, { "Part1", "Ref" } },
    ParticleEmitter = {
        { "Acceleration", "Vector3" },
        { "Color", "ColorSequence" },
        { "Drag", "float" },
        { "EmissionDirection", "token" },
        { "Enabled", "bool" },
        { "Lifetime", "NumberRange" },
        { "LightEmission", "float" },
        { "LightInfluence", "float" },
        { "LockedToPart", "bool" },
        { "Orientation", "token" },
        { "Rate", "float" },
        { "RotSpeed", "NumberRange" },
        { "Rotation", "NumberRange" },
        { "Size", "NumberSequence" },
        { "Speed", "NumberRange" },
        { "SpreadAngle", "Vector2" },
        { "Texture", "Content" },
        { "TimeScale", "float" },
        { "Transparency", "NumberSequence" },
        { "ZOffset", "float" },
    },
    Beam = {
        { "Attachment0", "Ref" },
        { "Attachment1", "Ref" },
        { "Color", "ColorSequence" },
        { "CurveSize0", "float" },
        { "CurveSize1", "float" },
        { "Enabled", "bool" },
        { "FaceCamera", "bool" },
        { "LightEmission", "float" },
        { "LightInfluence", "float" },
        { "Segments", "int" },
        { "Texture", "Content" },
        { "TextureLength", "float" },
        { "TextureSpeed", "float" },
        { "Transparency", "NumberSequence" },
        { "Width0", "float" },
        { "Width1", "float" },
    },
    Trail = {
        { "Attachment0", "Ref" },
        { "Attachment1", "Ref" },
        { "Color", "ColorSequence" },
        { "Enabled", "bool" },
        { "FaceCamera", "bool" },
        { "Lifetime", "float" },
        { "LightEmission", "float" },
        { "LightInfluence", "float" },
        { "MinLength", "float" },
        { "Texture", "Content" },
        { "TextureLength", "float" },
        { "Transparency", "NumberSequence" },
        { "WidthScale", "NumberSequence" },
    },
    Fire = { { "Color", "Color3" }, { "Enabled", "bool" }, { "Heat", "float" }, { "SecondaryColor", "Color3" }, { "Size", "float" }, { "TimeScale", "float" } },
    Smoke = { { "Color", "Color3" }, { "Enabled", "bool" }, { "Opacity", "float" }, { "RiseVelocity", "float" }, { "Size", "float" }, { "TimeScale", "float" } },
    Sparkles = { { "Enabled", "bool" }, { "SparkleColor", "Color3" }, { "TimeScale", "float" } },
    Highlight = {
        { "Adornee", "Ref" },
        { "DepthMode", "token" },
        { "Enabled", "bool" },
        { "FillColor", "Color3" },
        { "FillTransparency", "float" },
        { "OutlineColor", "Color3" },
        { "OutlineTransparency", "float" },
    },
    Sound = {
        { "Looped", "bool" },
        { "PlaybackSpeed", "float" },
        { "Playing", "bool" },
        { "RollOffMaxDistance", "float" },
        { "RollOffMinDistance", "float" },
        { "RollOffMode", "token" },
        { "SoundId", "Content" },
        { "Volume", "float" },
    },
    ProximityPrompt = {
        { "ActionText", "string" },
        { "AutoLocalize", "bool" },
        { "Enabled", "bool" },
        { "HoldDuration", "float" },
        { "KeyboardKeyCode", "token" },
        { "MaxActivationDistance", "float" },
        { "ObjectText", "string" },
        { "RequiresLineOfSight", "bool" },
        { "Style", "token" },
    },
    ClickDetector = { { "CursorIcon", "Content" }, { "MaxActivationDistance", "float" } },
    ScreenGui = {
        { "ClipToDeviceSafeArea", "bool" },
        { "DisplayOrder", "int" },
        { "Enabled", "bool" },
        { "IgnoreGuiInset", "bool" },
        { "ResetOnSpawn", "bool" },
        { "ScreenInsets", "token" },
        { "ZIndexBehavior", "token" },
    },
    BillboardGui = {
        { "Active", "bool" },
        { "Adornee", "Ref" },
        { "AlwaysOnTop", "bool" },
        { "Brightness", "float" },
        { "ClipsDescendants", "bool" },
        { "Enabled", "bool" },
        { "ExtentsOffset", "Vector3" },
        { "LightInfluence", "float" },
        { "MaxDistance", "float" },
        { "ResetOnSpawn", "bool" },
        { "Size", "UDim2" },
        { "StudsOffset", "Vector3" },
        { "ZIndexBehavior", "token" },
    },
    SurfaceGui = {
        { "Active", "bool" },
        { "Adornee", "Ref" },
        { "AlwaysOnTop", "bool" },
        { "Brightness", "float" },
        { "CanvasSize", "Vector2" },
        { "ClipsDescendants", "bool" },
        { "Enabled", "bool" },
        { "Face", "token" },
        { "LightInfluence", "float" },
        { "MaxDistance", "float" },
        { "PixelsPerStud", "float" },
        { "ResetOnSpawn", "bool" },
        { "SizingMode", "token" },
        { "ZIndexBehavior", "token" },
    },
    CanvasGroup = { { "GroupColor3", "Color3" }, { "GroupTransparency", "float" } },
    ScrollingFrame = {
        { "AutomaticCanvasSize", "token" },
        { "CanvasPosition", "Vector2" },
        { "CanvasSize", "UDim2" },
        { "ElasticBehavior", "token" },
        { "ScrollBarImageColor3", "Color3" },
        { "ScrollBarImageTransparency", "float" },
        { "ScrollBarThickness", "int" },
        { "ScrollingDirection", "token" },
        { "ScrollingEnabled", "bool" },
        { "VerticalScrollBarPosition", "token" },
    },
    TextBox = {
        { "ClearTextOnFocus", "bool" },
        { "MultiLine", "bool" },
        { "PlaceholderColor3", "Color3" },
        { "PlaceholderText", "string" },
        { "TextEditable", "bool" },
    },
    UICorner = { { "CornerRadius", "UDim" } },
    UIStroke = {
        { "ApplyStrokeMode", "token" },
        { "Color", "Color3" },
        { "Enabled", "bool" },
        { "LineJoinMode", "token" },
        { "Thickness", "float" },
        { "Transparency", "float" },
    },
    UIGradient = {
        { "Color", "ColorSequence" },
        { "Enabled", "bool" },
        { "Offset", "Vector2" },
        { "Rotation", "float" },
        { "Transparency", "NumberSequence" },
    },
    UIListLayout = {
        { "FillDirection", "token" },
        { "HorizontalAlignment", "token" },
        { "HorizontalFlex", "token" },
        { "Padding", "UDim" },
        { "SortOrder", "token" },
        { "VerticalAlignment", "token" },
        { "VerticalFlex", "token" },
        { "Wraps", "bool" },
    },
    UIGridLayout = {
        { "CellPadding", "UDim2" },
        { "CellSize", "UDim2" },
        { "FillDirection", "token" },
        { "FillDirectionMaxCells", "int" },
        { "HorizontalAlignment", "token" },
        { "SortOrder", "token" },
        { "StartCorner", "token" },
        { "VerticalAlignment", "token" },
    },
    UIPadding = {
        { "PaddingBottom", "UDim" },
        { "PaddingLeft", "UDim" },
        { "PaddingRight", "UDim" },
        { "PaddingTop", "UDim" },
    },
    UIScale = { { "Scale", "float" } },
    UIAspectRatioConstraint = { { "AspectRatio", "float" }, { "AspectType", "token" }, { "DominantAxis", "token" } },
    UISizeConstraint = { { "MaxSize", "Vector2" }, { "MinSize", "Vector2" } },
    UITextSizeConstraint = { { "MaxTextSize", "int" }, { "MinTextSize", "int" } },
    Team = { { "AutoAssignable", "bool" }, { "TeamColor", "BrickColor" } },
    StringValue = { { "Value", "string" } },
    BoolValue = { { "Value", "bool" } },
    IntValue = { { "Value", "int64" } },
    NumberValue = { { "Value", "double" } },
    Color3Value = { { "Value", "Color3" } },
    Vector3Value = { { "Value", "Vector3" } },
    CFrameValue = { { "Value", "CoordinateFrame" } },
    BrickColorValue = { { "Value", "BrickColor" } },
    ObjectValue = { { "Value", "Ref" } },
    Animation = { { "AnimationId", "Content" } },
}


local activeExportOptions = {
    skipPlayerCharacters = true,
    skipNonArchivable = true,
    ignoreClassesText = "Camera, Terrain, TouchTransmitter",
    showDetailedStatus = true,
}
local ignoredClassCacheText = nil
local ignoredClassCache = {}
local function getIgnoredClassSet()
    local sourceText = activeExportOptions.ignoreClassesText or ""
    if sourceText ~= ignoredClassCacheText then
        table.clear(ignoredClassCache)
        for token in string.gmatch(sourceText, "[^,]+") do
            local className = token:match("^%s*(.-)%s*$")
            if className and className ~= "" then ignoredClassCache[className] = true end
        end
        ignoredClassCacheText = sourceText
    end
    return ignoredClassCache
end

local function shouldSkipInstance(inst, isWorkspaceRoot)
    if not inst then return true end
    local cls = inst.ClassName
    if getIgnoredClassSet()[cls] then return true end
    if activeExportOptions.skipNonArchivable then
        local okArchivable, archivable = pcall(function() return inst.Archivable end)
        if okArchivable and archivable == false then return true end
    end
    if activeExportOptions.skipPlayerCharacters then
        local current = inst
        while current and current ~= game do
            if Players:GetPlayerFromCharacter(current) ~= nil then return true end
            current = current.Parent
        end
    elseif isWorkspaceRoot and Players:GetPlayerFromCharacter(inst) ~= nil then
        return true
    end
    if inst == ScreenGui or inst == NotifGui then
        return true
    end
    return false
end

local function serializeProperties(buf, inst, refMap, wantDecompile)
    writeProp(buf, "Name", "string", safeGet(inst, "Name") or inst.ClassName, refMap)

    if inst:IsA("BasePart") then
        emitList(buf, inst, BASEPART_PROPS, refMap)
    end
    if inst:IsA("GuiObject") then
        emitList(buf, inst, GUIOBJECT_PROPS, refMap)
    end
    if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
        emitList(buf, inst, TEXT_PROPS, refMap)
    end
    if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
        emitList(buf, inst, IMAGE_PROPS, refMap)
    end
    if inst:IsA("GuiButton") then
        emitList(buf, inst, { { "AutoButtonColor", "bool" }, { "Modal", "bool" } }, refMap)
    end

    local clsProps = CLASS_PROPS[inst.ClassName]
    if clsProps then
        emitList(buf, inst, clsProps, refMap)
    end

    if inst:IsA("LuaSourceContainer") and inst:IsA("BaseScript") then
        emitList(buf, inst, { { "Disabled", "bool" }, { "RunContext", "token" } }, refMap)
        -- Source code is intentionally never exported by this edition.
    end
end

local function exportWithSyaaEngine(config, onProgress)
    if not hasWriteFile then
        return false, "Executor tidak mendukung writefile()"
    end

    local refMap = {}
    local refCounter = 0
    local totalCount = 0
    local exceededLimit = false
    -- Hard safety ceiling tetap dipertahankan; batch processing bukan bypass limit tanpa batas.
    local MAX_OBJECTS = math.clamp(tonumber(config.maxObjects) or 100000, 20000, 100000)
    local SCAN_BATCH_SIZE = math.clamp(tonumber(config.scanBatchSize) or 250, 50, 500)
    local WRITE_BATCH_SIZE = math.clamp(tonumber(config.writeBatchSize) or 100, 25, 200)

    local targets = {}
    local scanQueue = {}
    local function addTarget(service, label, isWs, wrapInParentClass, wrapParentName)
        if not service then return end
        local list = {}
        local okCh, children = pcall(function() return service:GetChildren() end)
        if okCh and children then
            for _, child in ipairs(children) do
                if not shouldSkipInstance(child, isWs) then
                    table.insert(list, child)
                    table.insert(scanQueue, { instance = child, isWorkspaceRoot = false })
                end
            end
        end
        table.insert(targets, {
            service = service,
            className = service.ClassName,
            name = label,
            children = list,
            wrapClass = wrapInParentClass,
            wrapName = wrapParentName,
        })
    end

    if config.saveAll then
        addTarget(workspace, "Workspace", true)
        addTarget(Lighting, "Lighting", false)
        addTarget(ReplicatedStorage, "ReplicatedStorage", false)
        addTarget(ReplicatedFirst, "ReplicatedFirst", false)
        addTarget(StarterGui, "StarterGui", false)
        addTarget(StarterPack, "StarterPack", false)
        local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
        if sps then addTarget(sps, "StarterPlayerScripts", false, "StarterPlayer", "StarterPlayer") end
        local scs = StarterPlayer:FindFirstChild("StarterCharacterScripts")
        if scs then addTarget(scs, "StarterCharacterScripts", false, "StarterPlayer", "StarterPlayer") end
        addTarget(SoundService, "SoundService", false)
        addTarget(Teams, "Teams", false)
    else
        if config.ws then addTarget(workspace, "Workspace", true) end
        if config.lighting then addTarget(Lighting, "Lighting", false) end
        if config.rs then addTarget(ReplicatedStorage, "ReplicatedStorage", false) end
        if config.sg then addTarget(StarterGui, "StarterGui", false) end
        if config.sps then
            local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
            if sps then addTarget(sps, "StarterPlayerScripts", false, "StarterPlayer", "StarterPlayer") end
        end
    end

    -- Iterative breadth-first scan: tidak memakai rekursi dan memberi jeda tiap batch.
    local queueIndex = 1
    while queueIndex <= #scanQueue do
        local batchEnd = math.min(queueIndex + SCAN_BATCH_SIZE - 1, #scanQueue)
        for i = queueIndex, batchEnd do
            local inst = scanQueue[i].instance
            if inst and not shouldSkipInstance(inst, false) and not refMap[inst] then
                if totalCount >= MAX_OBJECTS then
                    exceededLimit = true
                    break
                end
                refCounter += 1
                refMap[inst] = "RBX" .. tostring(refCounter)
                totalCount += 1
                local okChildren, children = pcall(function() return inst:GetChildren() end)
                if okChildren and children then
                    for _, child in ipairs(children) do
                        if not shouldSkipInstance(child, false) and not refMap[child] then
                            table.insert(scanQueue, { instance = child, isWorkspaceRoot = false })
                        end
                    end
                end
            end
        end
        if exceededLimit then break end
        if onProgress then
            onProgress("Memindai " .. tostring(totalCount) .. " objek...", 0)
        end
        queueIndex = batchEnd + 1
        if queueIndex <= #scanQueue then task.wait() end
    end

    if exceededLimit then
        return false, "Batas aman maksimum objek terlampaui (" .. tostring(MAX_OBJECTS) .. "). Pilih kategori lebih sedikit atau export per bagian."
    end
    if totalCount == 0 then
        return false, "Tidak ada objek yang bisa disimpan"
    end

    local header = '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n<External>null</External>\n<External>nil</External>\n'
    local buf = {}
    local streaming = hasAppendFile

    if streaming then
        local okInit, initErr = pcall(writefile, config.fullPath, header)
        if not okInit then
            return false, "Gagal membuat file: " .. tostring(initErr)
        end
    else
        table.insert(buf, header)
    end

    local function flush(force)
        if not streaming then return end
        if force or #buf >= 1400 then
            if #buf > 0 then
                appendfile(config.fullPath, table.concat(buf))
                table.clear(buf)
            end
        end
    end

    local processed = 0
    local failedCount = 0
    local errorLines = {}
    -- Iterative depth-first serializer: menjaga nesting XML tanpa rekursi Lua.
    local function writeInstance(rootInst)
        if not refMap[rootInst] then return end
        local stack = { { instance = rootInst, closing = false } }
        while #stack > 0 do
            local node = table.remove(stack)
            local inst = node.instance
            if node.closing then
                table.insert(buf, '</Item>\n')
            elseif inst and refMap[inst] then
                table.insert(buf, '<Item class="' .. xmlEscape(inst.ClassName) .. '" referent="' .. refMap[inst] .. '">\n<Properties>\n')
                local propOk, propErr = pcall(serializeProperties, buf, inst, refMap, false)
                if not propOk then
                    failedCount += 1
                    local fullName = "unknown"
                    pcall(function() fullName = inst:GetFullName() end)
                    table.insert(errorLines, fullName .. " | " .. tostring(propErr))
                end
                table.insert(buf, '\n</Properties>\n')
                processed += 1
                table.insert(stack, { instance = inst, closing = true })

                local okCh, children = pcall(function() return inst:GetChildren() end)
                if okCh and children then
                    for i = #children, 1, -1 do
                        local child = children[i]
                        if refMap[child] then
                            table.insert(stack, { instance = child, closing = false })
                        end
                    end
                end

                if processed % WRITE_BATCH_SIZE == 0 then
                    flush(false)
                    if onProgress then
                        local pct = math.clamp(math.floor((processed / totalCount) * 100), 1, 99)
                        onProgress("Menulis " .. tostring(processed) .. "/" .. tostring(totalCount) .. " (" .. tostring(pct) .. "%)", pct)
                    end
                    task.wait()
                end
            end
        end
    end

    if config.format == ".rbxmx" then
        refCounter += 1
        table.insert(buf, '<Item class="Folder" referent="RBX' .. tostring(refCounter) .. '">\n<Properties>\n<string name="Name">' .. xmlEscape(config.baseName) .. '</string>\n</Properties>\n')
        for _, t in ipairs(targets) do
            refCounter += 1
            table.insert(buf, '<Item class="Folder" referent="RBX' .. tostring(refCounter) .. '">\n<Properties>\n<string name="Name">' .. xmlEscape(t.name) .. '</string>\n</Properties>\n')
            for _, child in ipairs(t.children) do
                writeInstance(child)
            end
            table.insert(buf, '</Item>\n')
            flush(false)
        end
        table.insert(buf, '</Item>\n')
    else
        local starterPlayerItems = {}
        for _, t in ipairs(targets) do
            if t.wrapClass == "StarterPlayer" then
                table.insert(starterPlayerItems, t)
            else
                refCounter += 1
                table.insert(buf, '<Item class="' .. xmlEscape(t.className) .. '" referent="RBX' .. tostring(refCounter) .. '">\n<Properties>\n')
                if t.className == "Lighting" then
                    serializeProperties(buf, t.service, refMap, false)
                else
                    writeProp(buf, "Name", "string", t.name, refMap)
                end
                table.insert(buf, '\n</Properties>\n')
                for _, child in ipairs(t.children) do
                    writeInstance(child)
                end
                table.insert(buf, '</Item>\n')
                flush(false)
            end
        end

        if #starterPlayerItems > 0 then
            refCounter += 1
            table.insert(buf, '<Item class="StarterPlayer" referent="RBX' .. tostring(refCounter) .. '">\n<Properties>\n<string name="Name">StarterPlayer</string>\n</Properties>\n')
            for _, t in ipairs(starterPlayerItems) do
                refCounter += 1
                table.insert(buf, '<Item class="' .. xmlEscape(t.className) .. '" referent="RBX' .. tostring(refCounter) .. '">\n<Properties>\n<string name="Name">' .. xmlEscape(t.name) .. '</string>\n</Properties>\n')
                for _, child in ipairs(t.children) do
                    writeInstance(child)
                end
                table.insert(buf, '</Item>\n')
            end
            table.insert(buf, '</Item>\n')
        end
    end

    table.insert(buf, '</roblox>\n')

    if streaming then
        local okEnd, endErr = pcall(flush, true)
        if not okEnd then
            return false, "Gagal menulis akhir file: " .. tostring(endErr)
        end
    else
        local okWrite, writeErr = pcall(writefile, config.fullPath, table.concat(buf))
        if not okWrite then
            return false, "Gagal writefile: " .. tostring(writeErr)
        end
    end

    if #errorLines > 0 then
        pcall(function()
            writefile(config.reportPath, "Syaa Map Copier - Error Report\n" .. table.concat(errorLines, "\n"))
        end)
    end

    return true, totalCount, failedCount
end

local function sanitizeFileName(raw)
    local cleaned = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
    cleaned = cleaned:gsub("[^%w%-_ ]", ""):gsub("%s+", "_"):gsub("_+", "_")
    cleaned = cleaned:gsub("^[_%-]+", ""):gsub("[_%-]+$", "")
    if #cleaned < 1 then return nil end
    if #cleaned > 40 then cleaned = cleaned:sub(1, 40) end
    return cleaned
end

local function writeHistory(line)
    local path = (canUseFolder and COPIER_FOLDER .. "/" or "") .. "export_history.txt"
    local entry = os.date("%Y-%m-%d %H:%M:%S") .. " | " .. tostring(line) .. "\n"
    if hasAppendFile then
        pcall(appendfile, path, entry)
    elseif hasWriteFile then
        pcall(writefile, path, entry)
    end
end

local isCopying = false

local function setStatus(msg, color)
    if StatusLbl and StatusLbl.Parent then
        StatusLbl.Text = msg
        StatusLbl.TextColor3 = color or NEO.Navy
    end
    if StatusDot and StatusDot.Parent then
        StatusDot.BackgroundColor3 = color or NEO.Ocean
    end
end

local function setExecBusy(busy, label)
    isCopying = busy
    if ExecLbl and ExecLbl.Parent then
        ExecLbl.Text = label or (busy and "Memproses..." or "Mulai Copy Map")
    end
    if ExecBtn and ExecBtn.Parent then
        ExecGrad.Enabled = not busy
        ExecBtn.BackgroundColor3 = busy and NEO.SubText or NEO.White
    end
end

ExecBtn.Activated:Connect(function()
    if isCopying then return end

    if not cbPermission.get() then
        setStatus("Konfirmasi izin backup diperlukan.", NEO.Error)
        showNotification("Konfirmasi Diperlukan", "Gunakan hanya pada game milik sendiri atau yang diizinkan.", "error")
        return
    end

    if not hasWriteFile then
        setStatus("Executor tidak mendukung writefile().", NEO.Error)
        showNotification("Executor Tidak Kompatibel", "API writefile() tidak tersedia.", "error")
        return
    end

    local saveAll = cbAll.get()
    if not saveAll and not (cbWs.get() or cbLight.get() or cbRs.get() or cbSg.get() or cbSps.get()) then
        setStatus("Pilih minimal 1 target!", NEO.Error)
        showNotification("Target Kosong", "Aktifkan minimal 1 switch dulu bro.", "error")
        return
    end

    local baseName = sanitizeFileName(NameInput.Text)
    if not baseName then
        setStatus("Masukkan nama map (1-40 karakter).", NEO.Error)
        showNotification("Nama Map Kosong", "Isi nama map sebelum export.", "error")
        return
    end
    local folderPrefix = canUseFolder and (COPIER_FOLDER .. "/") or ""
    local fullPath = folderPrefix .. baseName .. currentFormat
    local reportPath = folderPrefix .. baseName .. "_error_report.txt"

    activeExportOptions = {
        skipPlayerCharacters = exportOptions.skipPlayerCharacters,
        skipNonArchivable = exportOptions.skipNonArchivable,
        ignoreClassesText = exportOptions.ignoreClassesText,
        showDetailedStatus = exportOptions.showDetailedStatus,
    }
    setExecBusy(true, "Memindai...")
    setStatus("Memindai objek map...", NEO.Ocean)
    showNotification("SyaaEngine Aktif", "Mulai mengekspor " .. baseName .. currentFormat, "loading", 2.5)
    writeHistory("START | " .. baseName .. currentFormat)

    task.spawn(function()
        local t0 = os.clock()
        local ok, result, objectCount, failedCount = pcall(exportWithSyaaEngine, {
            saveAll = saveAll,
            ws = cbWs.get(),
            lighting = cbLight.get(),
            rs = cbRs.get(),
            sg = cbSg.get(),
            sps = cbSps.get(),
            format = currentFormat,
            baseName = baseName,
            fullPath = fullPath,
            reportPath = reportPath,
            maxObjects = 100000,
            scanBatchSize = exportOptions.scanBatchSize or 250,
            writeBatchSize = exportOptions.writeBatchSize or 100,
        }, function(msg, pct)
            if activeExportOptions.showDetailedStatus then
                setStatus(msg, NEO.Ocean)
            end
            if pct > 0 then
                setExecBusy(true, "Menyimpan " .. tostring(pct) .. "%")
            end
        end)

        if ok and result then
            local elapsed = string.format("%.1f", os.clock() - t0)
            local failed = tonumber(failedCount) or 0
            local count = tonumber(objectCount) or 0
            setStatus("Selesai • " .. tostring(count) .. " objek • " .. elapsed .. "s", NEO.Success)
            showNotification("Berhasil Disimpan!", fullPath .. " (" .. tostring(count) .. " objek)", "success", 4.5)
            writeHistory("SUCCESS | " .. fullPath .. " | objects=" .. tostring(count) .. " | errors=" .. tostring(failed) .. " | " .. elapsed .. "s")
            if failed > 0 then
                showNotification("Ada Properti Gagal", tostring(failed) .. " objek dicatat di laporan error.", "error", 4.5)
            end
        else
            local errorValue = (ok and objectCount) or result
            local errMsg = tostring(errorValue):gsub("\n", " "):sub(1, 72)
            setStatus("Gagal: " .. errMsg, NEO.Error)
            warn("[SyaaEngine Error]:", errorValue)
            showNotification("Export Gagal", errMsg, "error", 4.5)
            writeHistory("FAILED | " .. baseName .. currentFormat .. " | " .. errMsg)
            pcall(function() writefile(reportPath, "Syaa Map Copier - Export Error\n" .. tostring(errorValue)) end)
        end

        setExecBusy(false)
        task.delay(6, function()
            if not isCopying and not isDestroyed then
                setStatus(hasWriteFile and "Siap • writefile tersedia" or "writefile tidak tersedia", NEO.Navy)
            end
        end)
    end)
end)