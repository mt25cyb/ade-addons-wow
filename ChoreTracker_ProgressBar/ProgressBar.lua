-- ChoreTracker_ProgressBar 1.0.0 · 自定义 AceGUI 进度条 widget
local addonName, ns = ...

local AceGUI = LibStub('AceGUI-3.0')

local WidgetType = 'ChoreTrackerProgressBar'
local WidgetVersion = 1

local TEXTURE = 'Interface\\Buttons\\WHITE8X8'
local DEFAULT_HEIGHT = 4

local methods = {
    ['OnAcquire'] = function(self)
        self.value = 0
        self.max = 1
        self.frame.height = DEFAULT_HEIGHT
        self.bar:SetMinMaxValues(0, 1)
        self.bar:SetValue(0)
        self.bar:SetStatusBarColor(0, 1, 0, 1)
        self.bg:SetVertexColor(0.102, 0.102, 0.102, 0.8)
        -- AddChild 自动 Show（AceGUI-3.0.lua:451），无需手动调用
    end,

    ['OnRelease'] = function(self)
        self.frame:ClearAllPoints()
        -- ReleaseWidget 自动 Hide（AceGUI-3.0.lua:176），无需手动调用
    end,

    -- AceGUI WidgetBase.SetWidth/SetHeight 在设置后回调这两个方法（AceGUI-3.0.lua:307-329）
    ['OnWidthSet'] = function(self, width)
        self.bar:SetWidth(width)
        self.bg:SetWidth(width)
    end,

    ['OnHeightSet'] = function(self, height)
        self.bar:SetHeight(height)
        self.bg:SetHeight(height)
    end,

    ['SetValue'] = function(self, value, max)
        max = max or self.max
        if not max or max <= 0 then max = 1 end
        self.max = max
        if value < 0 then value = 0 end
        if value > max then value = max end
        self.bar:SetMinMaxValues(0, max)
        self.bar:SetValue(value)
    end,

    ['SetColor'] = function(self, r, g, b, a)
        self.bar:SetStatusBarColor(r, g, b, a or 1)
    end,

    -- 材质：fill 与 bg 同纹理（背景色固定深灰，不随主题色）
    ['SetTexture'] = function(self, path)
        if not path or path == '' then path = 'Interface\\Buttons\\WHITE8X8' end
        self.texturePath = path
        self.bar:SetStatusBarTexture(path)
        self.bg:SetTexture(path)
    end,
}

local function Constructor()
    -- 不挂父级时 frame 默认不显示；AddChild 会 Show（AceGUI-3.0.lua:451）
    local frame = CreateFrame('Frame', nil, UIParent)

    -- 背景：固定黑白灰常量，不随主题色变化
    local bg = frame:CreateTexture(nil, 'BACKGROUND')
    bg:SetTexture(TEXTURE)
    bg:SetPoint('TOPLEFT')
    bg:SetVertexColor(0.102, 0.102, 0.102, 0.8)

    -- 填充：原生 StatusBar（12.x API 依据 _2-1_Widget_API.md:2178-2198）
    local bar = CreateFrame('StatusBar', nil, frame)
    bar:SetStatusBarTexture(TEXTURE)
    bar:SetPoint('TOPLEFT')
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)

    local widget = {
        frame = frame,
        bar = bar,
        bg = bg,
        texturePath = TEXTURE,
        type = WidgetType,
        value = 0,
        max = 1,
    }
    for method, func in pairs(methods) do
        widget[method] = func
    end

    return AceGUI:RegisterAsWidget(widget)
end

AceGUI:RegisterWidgetType(WidgetType, Constructor, WidgetVersion)

ns.WidgetType = WidgetType
ns.DEFAULT_HEIGHT = DEFAULT_HEIGHT
