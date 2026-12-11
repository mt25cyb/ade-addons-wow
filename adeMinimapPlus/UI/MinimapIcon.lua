-- adeMinimapPlus / UI/MinimapIcon.lua — 设置入口（小地图图标 + 斜杠命令）
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local M = {}
ns.UI_MinimapIcon = M

local btn

function M.Build()
    if btn then return end
    btn = ns.MinimapButton.Create({
        name = "MinimapPlus",
        addonName = addonName,
        db = function() return ns.db and ns.db.settings or {} end,
        onClick = function()
            if ns.ToggleSettings then ns.ToggleSettings() end
        end,
    })
    M.button = btn
end

function M.Apply()
    if btn and btn.Refresh then btn.Refresh() end
end

-- 斜杠命令：/ademp、/ademinimapplus
SLASH_ADEMINIMAPPLUS1 = "/ademp"
SLASH_ADEMINIMAPPLUS2 = "/ademinimapplus"
SlashCmdList["ADEMINIMAPPLUS"] = function(msg)
    local cmd = (msg or ""):lower():match("^%s*(%S*)") or ""
    if cmd == "att" then
        -- b056：ATT 专项诊断——为何生成后不被收纳。
        local F = ns.Collector
        local btn = _G.LibDBIcon10_AllTheThings or _G["AllTheThings-Minimap"]
        print("[AMP att] btn=" .. tostring(btn ~= nil)
            .. " ldbi=" .. tostring(_G.LibDBIcon10_AllTheThings ~= nil)
            .. " own=" .. tostring(_G["AllTheThings-Minimap"] ~= nil))
        if btn then
            local cached = false
            for _, b in ipairs(F.cachedAddonButtons or {}) do if b == btn then cached = true end end
            print(string.format("  parent=%s params=%s captured=%s cached=%s click=%s clickable=%s",
                tostring(btn:GetParent() and btn:GetParent():GetName() or "nil"),
                tostring(F.btnParams[btn] ~= nil), tostring(F.capturedButtons[btn] == true),
                tostring(cached), tostring(btn:HasScript("OnClick") and btn:GetScript("OnClick") ~= nil),
                tostring(btn:IsVisible())))
        end
        return
    end
    if cmd == "core" then
        -- b054：Core 接管诊断——列出按钮的接管状态与失败原因。
        local F = ns.Collector
        local s = ns.db and ns.db.settings
        print("[AMP core] enabled=" .. tostring(s and s.collectorEnabled)
            .. " cached=" .. tostring(F.cachedAddonButtons and #F.cachedAddonButtons)
            .. " captured=" .. tostring(F.capturedButtons and (function() local n=0 for _ in pairs(F.capturedButtons) do n=n+1 end return n end)())
            .. " btnParams=" .. tostring(F.btnParams and (function() local n=0 for _ in pairs(F.btnParams) do n=n+1 end return n end)()))
        for i, btn in ipairs(F.cachedAddonButtons or {}) do
            if i <= 12 then
                local hasClick = false
                for _, e in ipairs({ "OnClick", "OnMouseUp", "OnMouseDown" }) do
                    if btn:HasScript(e) and btn:GetScript(e) then hasClick = true end
                end
                print(string.format("  %s parent=%s params=%s captured=%s click=%s alpha=%.1f",
                    tostring(btn:GetName()), tostring(btn:GetParent() and btn:GetParent():GetName() or "nil"),
                    tostring(F.btnParams[btn] ~= nil), tostring(F.capturedButtons[btn] == true),
                    tostring(hasClick), btn:GetAlpha()))
            end
        end
        return
    end
    if cmd == "diag" then
        local F = ns.Collector
        if not F then print("[adeMinimapPlus] 无 Collector"); return end
        -- v048：PSJ 专项诊断——按钮是否存在、parent/shown/alpha、是否被扫描与捕获。
        do
            local btn = _G.ProtoformSynthesisJournalMinimapButton
            print("|cffffd700[AMP diag PSJ]|r btn=" .. tostring(btn ~= nil))
            if btn then
                local d = F.GetFFD and F.GetFFD(btn) or {}
                print(string.format("  parent=%s shown=%s alpha=%.2f captured=%s cached=%s visibleFlag=%s",
                    tostring(btn:GetParent() and btn:GetParent():GetName() or "nil"),
                    tostring(btn:IsShown()), btn:GetAlpha(),
                    tostring(F.capturedButtons and F.capturedButtons[btn] == true),
                    tostring(F.cachedAddonButtons and table.contains(F.cachedAddonButtons, btn)),
                    tostring(F._addonVisible[btn])))
            end
        end
        if not F.cachedAddonButtons then print("[adeMinimapPlus] 无缓存按钮，请先打开收纳盒"); return end
        for _, btn in ipairs(F.cachedAddonButtons) do
            local name = btn:GetName() or "?"
            if name:find("Narci") or name:find("AllTheThings") or name:find("Azeroth") or name:find("Protoform") then
                print("|cff00d9ff[AMP diag] " .. name .. "|r parent="
                    .. tostring(btn:GetParent() and btn:GetParent():GetName() or "nil")
                    .. " size=" .. tostring(btn:GetWidth()) .. "x" .. tostring(btn:GetHeight())
                    .. " scale=" .. tostring(btn:GetScale()))
                for i, r in ipairs({ btn:GetRegions() }) do
                    if r.IsObjectType and r:IsObjectType("Texture") then
                        local tc = table.concat({ r:GetTexCoord() }, ",")
                        print(string.format("  region%d %s shown=%s alpha=%.2f size=%sx%s tc=%s tex=%s",
                            i, r:GetName() or "-", tostring(r:IsShown()), r:GetAlpha(),
                            tostring(r:GetWidth()), tostring(r:GetHeight()), tc, tostring(r:GetTexture())))
                    end
                end
                local icon = F.FindIconRegion and F.FindIconRegion(btn)
                print("  FindIconRegion -> " .. tostring(icon and (icon:GetName() or "匿名纹理") or "nil"))
            end
        end
        return
    end
    if ns.ToggleSettings then ns.ToggleSettings() end
end

return M
