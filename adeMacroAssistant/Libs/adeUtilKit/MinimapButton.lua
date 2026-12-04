-- adeUtilKit / MinimapButton.lua — 小地图按钮组合（消费 IconTexture + MinimapOrbit）
-- 自身不含材质解析与定位算法，只负责：建按钮、显隐、点击/拖动/tooltip 事件绑定。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local M = {}
ns.MinimapButton = M

--- 创建小地图按钮。
---@param spec table {name, addonName, icon, iconAtlas, iconTexture, db, onClick, onRightClick, onTooltip}
---@return Button
function M.Create(spec)
    local btn = CreateFrame("Button", "AdeMinimapButton_" .. spec.name, Minimap)
    btn:SetSize(32, 32)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")

    local icon = btn:CreateTexture(nil, "BACKGROUND")
    icon:SetPoint("CENTER")
    ns.IconTexture.Apply(icon, ns.IconTexture.Resolve(spec), 20)
    btn.icon = icon

    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(54, 54)
    border:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)

    local highlight = btn:CreateTexture(nil, "OVERLAY")
    highlight:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    highlight:SetBlendMode("ADD")
    highlight:SetAllPoints(btn)
    highlight:Hide()

    -- db 可为表或 getter 函数：宿主 settings 表可能被整表重置（ResetAllSettings），
    -- 用 getter 每次实时读取当前表，避免闭包捕获旧表导致显隐/位置不同步。
    local function DB()
        if type(spec.db) == "function" then return spec.db() or {} end
        return spec.db or {}
    end
    local function Refresh()
        local db = DB()
        -- 显隐只由宿主的 minimapEnabled 决定（默认 false = 隐藏）；无该键视为隐藏。
        if db.minimapEnabled == true then btn:Show() else btn:Hide() end
        ns.MinimapOrbit.Place(btn, db.minimapAngle)
    end
    btn.Refresh = Refresh

    btn:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            if spec.onRightClick then spec.onRightClick(self) end
        elseif spec.onClick then
            spec.onClick(self)
        end
    end)
    btn:SetScript("OnDragStart", function(self)
        self.dragging = true
        self:SetScript("OnUpdate", function(s)
            local a = ns.MinimapOrbit.AngleFromCursor()
            DB().minimapAngle = a
            ns.MinimapOrbit.Place(s, a)
        end)
    end)
    btn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        self.dragging = nil
        ns.MinimapOrbit.Place(self, DB().minimapAngle)
    end)
    -- Tooltip 标题固定为 TOC 本地化 Title；Metadata 碎片缺失时回退到 spec.name。
    local function TooltipTitle()
        if ns.Metadata and ns.Metadata.Title then
            local _, title = ns.Metadata.Title(spec.addonName)
            if title and title ~= "" then return title end
        end
        return spec.name
    end
    btn:SetScript("OnEnter", function(self)
        highlight:Show()
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(TooltipTitle(), 1, 1, 1)
        if spec.onTooltip then spec.onTooltip(self) end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        highlight:Hide()
        GameTooltip:Hide()
    end)

    Refresh()
    return btn
end

return M
