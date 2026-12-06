-- Gridlines / Core.lua — 对齐网格 + 红色水平/垂直中心线
-- 基于 Alignment_Grids/Config.lua:4-121 的机制（Frame:CreateLine + 宽高比算线数），
-- 改为：默认网格 32、中心线红色、线对象池复用、命令 /Gridlines 与 /gline。
local addonName = ...
local ns = _G.Gridlines or {}
_G.Gridlines = ns
local L = ns.L

local DEFAULT_SCALE = 32
local GRID_COLOR = { 1, 1, 1, 0.5 }     -- 原版白色半透明
local CENTER_COLOR = { 1, 0.15, 0.15, 0.9 }  -- 中心线红色
local CENTER_THICKNESS = 2

local gridFrame
local linePool = {}
local usedLines = 0
local currentScale = DEFAULT_SCALE

local function Round(num)
    return math.floor(num + 0.5)
end

local function DetermineAspectRatio(value)
    local screenWidth, screenHeight = GetScreenWidth(), GetScreenHeight()
    local relativeValue = Round(screenHeight / screenWidth * value)
    return value, relativeValue
end

local function AcquireLine(parent)
    usedLines = usedLines + 1
    local line = linePool[usedLines]
    if not line then
        line = parent:CreateLine()
        linePool[usedLines] = line
    end
    line:Show()
    return line
end

local function ResetLines()
    for i = 1, usedLines do
        linePool[i]:Hide()
    end
    usedLines = 0
end

local function DrawGrid()
    if not gridFrame then return end
    ResetLines()

    local screenWidth, screenHeight = GetScreenWidth(), GetScreenHeight()
    local verticalCount, horizontalCount = DetermineAspectRatio(currentScale)
    if verticalCount < 2 then verticalCount = 2 end
    if horizontalCount < 2 then horizontalCount = 2 end
    local verticalOffset = screenWidth / verticalCount
    local horizontalOffset = screenHeight / horizontalCount

    -- 白色网格线（垂直）
    for index = 1, verticalCount - 1 do
        local line = AcquireLine(gridFrame)
        line:SetThickness(1)
        line:SetColorTexture(GRID_COLOR[1], GRID_COLOR[2], GRID_COLOR[3], GRID_COLOR[4])
        line:SetStartPoint("TOPLEFT", index * verticalOffset, 0)
        line:SetEndPoint("BOTTOMLEFT", index * verticalOffset, 0)
    end
    -- 白色网格线（水平）
    for index = 1, horizontalCount - 1 do
        local line = AcquireLine(gridFrame)
        line:SetThickness(1)
        line:SetColorTexture(GRID_COLOR[1], GRID_COLOR[2], GRID_COLOR[3], GRID_COLOR[4])
        line:SetStartPoint("BOTTOMLEFT", 0, index * horizontalOffset)
        line:SetEndPoint("BOTTOMRIGHT", 0, index * horizontalOffset)
    end

    -- 红色中心线：垂直（屏幕水平中点）、水平（屏幕垂直中点）
    local verticalCenter = AcquireLine(gridFrame)
    verticalCenter:SetThickness(CENTER_THICKNESS)
    verticalCenter:SetColorTexture(CENTER_COLOR[1], CENTER_COLOR[2], CENTER_COLOR[3], CENTER_COLOR[4])
    verticalCenter:SetStartPoint("TOP", 0, 0)
    verticalCenter:SetEndPoint("BOTTOM", 0, 0)

    local horizontalCenter = AcquireLine(gridFrame)
    horizontalCenter:SetThickness(CENTER_THICKNESS)
    horizontalCenter:SetColorTexture(CENTER_COLOR[1], CENTER_COLOR[2], CENTER_COLOR[3], CENTER_COLOR[4])
    horizontalCenter:SetStartPoint("LEFT", 0, 0)
    horizontalCenter:SetEndPoint("RIGHT", 0, 0)
end

local function EnsureFrame()
    if gridFrame then return gridFrame end
    gridFrame = CreateFrame("Frame", "GridlinesFrame", UIParent)
    gridFrame:SetAllPoints(UIParent)
    gridFrame:SetFrameStrata("HIGH")
    -- CreateFrame 默认可见；必须显式 Hide，否则首次 /gline 会误判为「已显示」而走隐藏分支。
    gridFrame:Hide()
    return gridFrame
end

local function Print(msg)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff00AAFF[Gridlines]|r " .. msg) end
end

--- 统一隐藏网格 + 组件（命令开关与把手右键共用）
function ns.Hide()
    if gridFrame then gridFrame:Hide() end
    if ns.Widget then ns.Widget.Hide() end
    Print(L.HIDE)
end

--- 统一设置网格大小（命令与 Widget 共用）
function ns.ApplySize(size)
    size = Round(size)
    if size < 2 or size > 512 then
        Print(L.INVALID)
        return
    end
    currentScale = size
    if GRIDLINES_DB then GRIDLINES_DB.scale = size end
    EnsureFrame()
    gridFrame:Show()
    DrawGrid()
    if ns.Widget then ns.Widget.Show() end
    Print(string.format(L.SIZE, size))
end

local function HandleCommand(message)
    message = message and strtrim(message) or ""
    local arg = message:lower()

    if arg == "help" then
        Print(L.HELP)
        return
    end

    EnsureFrame()

    if arg == "" then
        if gridFrame:IsShown() then
            ns.Hide()
        else
            gridFrame:Show()
            DrawGrid()
            if ns.Widget then ns.Widget.Show() end
            Print(string.format(L.SHOW, currentScale))
        end
        return
    end

    local size = tonumber(arg)
    if not size then
        Print(L.INVALID)
        return
    end
    ns.ApplySize(size)
end

SLASH_GRIDLINES1 = "/Gridlines"
SLASH_GRIDLINES2 = "/gline"
SlashCmdList["GRIDLINES"] = HandleCommand

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("DISPLAY_SIZE_CHANGED")
eventFrame:SetScript("OnEvent", function(self, event, loaded)
    if event == "ADDON_LOADED" then
        if loaded ~= addonName then return end
        self:UnregisterEvent("ADDON_LOADED")
        if type(GRIDLINES_DB) ~= "table" then GRIDLINES_DB = {} end
        currentScale = GRIDLINES_DB.scale or DEFAULT_SCALE
        return
    end
    if event == "DISPLAY_SIZE_CHANGED" and gridFrame and gridFrame:IsShown() then
        DrawGrid()
    end
end)
