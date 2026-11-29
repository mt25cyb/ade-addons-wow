----------------------------------------------------------------------------
-- idTipExt 斜杠命令（统一入口）
-- /idtip /idtipext 打开设置页。
-- /idtipdiag 临时 secret 污染定位开关（定位完成后移除）。
-- v1.4.0：/geo /geowatcher 随地理监视面板拆出至 adeMapExt。
----------------------------------------------------------------------------

local addonName = ...
local ns = _G[addonName]

SLASH_IDTIPEXT1 = "/idtip"
SLASH_IDTIPEXT2 = "/idtipext"
SlashCmdList.IDTIPEXT = function()
	ns.OpenSettings()
end

-- 临时诊断：/idtipdiag [组名|all] [on|off|toggle]，无参数打印状态；实时生效，无需 /reload
local DIAG_GROUPS = { "base", "mountunit", "mountaura", "mountother", "npc", "cooldown" }

local function printDiagStatus()
	print("|cff3399FF[idTipExt diag]|r 组（off = 该组回调已禁用）：")
	for _, name in ipairs(DIAG_GROUPS) do
		print("  " .. name .. " = " .. (ns.diagOff(name) and "off" or "on"))
	end
	print("用法：/idtipdiag <组名|all> on|off|toggle；/idtipdiag reset。实时生效，无需 /reload。")
end

SLASH_IDTIPDIAG1 = "/idtipdiag"
SlashCmdList.IDTIPDIAG = function(msg)
	local group, action = string.match(msg or "", "^%s*(%S+)%s*(%S*)%s*$")
	if not group or group == "" then
		printDiagStatus()
		return
	end
	group = string.lower(group)
	action = string.lower(action or "toggle")

	if group == "reset" then
		for _, name in ipairs(DIAG_GROUPS) do ns.TAINT_DIAG[name] = nil end
		printDiagStatus()
		return
	end

	if group == "all" then
		if action ~= "on" and action ~= "off" then
			print("|cff3399FF[idTipExt diag]|r all 只支持 on / off")
			return
		end
		for _, name in ipairs(DIAG_GROUPS) do
			if action == "off" then
				ns.TAINT_DIAG[name] = true
			else
				ns.TAINT_DIAG[name] = nil
			end
		end
	else
		local known = false
		for _, name in ipairs(DIAG_GROUPS) do
			if name == group then known = true break end
		end
		if not known then
			print("|cff3399FF[idTipExt diag]|r 未知组：" .. group)
			printDiagStatus()
			return
		end
		if action == "toggle" then
			if ns.TAINT_DIAG[group] then
				ns.TAINT_DIAG[group] = nil
			else
				ns.TAINT_DIAG[group] = true
			end
		elseif action == "on" then
			ns.TAINT_DIAG[group] = nil
		elseif action == "off" then
			ns.TAINT_DIAG[group] = true
		else
			print("|cff3399FF[idTipExt diag]|r 动作只能是 on / off / toggle")
			return
		end
	end
	printDiagStatus()
end
