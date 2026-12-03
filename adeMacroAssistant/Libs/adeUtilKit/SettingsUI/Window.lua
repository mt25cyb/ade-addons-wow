-- adeUtilKit / SettingsUI/Window.lua — 设置窗口生命周期组合（消费单功能碎片）
-- 自身不建窗、不建滚动区：全部消费 FrameShell / ScrollContent / TabBar。
-- 只负责：组装、多页切换、Show/Hide/Toggle/Refresh 生命周期。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local S = ns.SettingsUI or {}
ns.SettingsUI = S
local M = {}
S.Window = M

--- 创建设置窗口。
---@param spec table {
---   name, addonName,
---   pages: table|nil {{key,text},...}，>=2 建 TabBar；
---   initialPage: string|nil；
---   onPageChange: fun(key) 切页时重建行；
---   onBuild: fun()|nil 首次构建后；onShow: fun()|nil 每次显示；
---   refresh: fun()|nil 自定义刷新（默认遍历 S.rows）；
---   onDragStart/onDragStop: fun(frame)|nil 拖动钩子。
--- }
---@return table win {frame, scroll, content, tabBar, Show, Hide, Toggle, Refresh, Layout, SelectPage, GetFrame}
function M.Create(spec)
    local frame = S.FrameShell.Create(spec)

    local tabBar
    local currentPage = spec.initialPage or (spec.pages and spec.pages[1] and spec.pages[1].key)
    local withTabBar = spec.pages and S.TabBar and S.TabBar.ShouldShow(spec.pages)
    local sc = S.ScrollContent.Create(frame, S.ScrollContent.TopOffset(withTabBar))

    -- win 必须先声明并定义方法，再建 TabBar（回调捕获 win 局部变量；声明前引用会变成全局 nil）。
    local win = {}
    win.frame, win.scroll, win.content = frame, sc.scroll, sc.content

    function win:Layout() sc:Layout() end

    function win:SelectPage(key)
        currentPage = key
        S.rows = {}
        sc.content:SetHeight(1)
        for _, child in ipairs({ sc.content:GetChildren() }) do child:Hide() end
        if spec.onPageChange then spec.onPageChange(key) end
        sc:Layout()
        self:Refresh()
        if tabBar then tabBar:Highlight(key) end
    end

    function win:Refresh()
        if spec.refresh then
            spec.refresh()
        else
            for _, row in ipairs(S.rows) do
                for _, fn in ipairs(row.Refreshes or {}) do fn() end
            end
        end
        if tabBar then tabBar:Highlight(currentPage) end
    end

    function win:Show()
        if spec.onShow then spec.onShow() end
        frame:Show()
    end

    function win:Hide() frame:Hide() end

    function win:Toggle()
        if frame:IsShown() then
            self:Hide()
        else
            self:SelectPage(currentPage)
            self:Show()
        end
    end

    function win:GetFrame() return frame end

    -- TabBar 在 win 方法就绪后创建，回调可安全引用 win。
    if withTabBar then
        tabBar = S.TabBar.Create(frame, spec.pages, function(key) win:SelectPage(key) end, S.FrameShell.TITLE_H)
        win.tabBar = tabBar
    end

    if spec.onBuild then spec.onBuild() end
    win:SelectPage(currentPage)
    return win
end

return M
