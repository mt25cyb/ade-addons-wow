-- adeUtilKit / Function/ConfigShare.lua — 配置分享组合（消费 PlainCodec + ShareString）
-- 自身不含编解码实现，只负责：统一入口、明文/Base64 路由、spec 构造。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local M = {}
ns.ConfigShare = M

function M.EncodePlain(payload, spec)
    return ns.PlainCodec.Encode(payload, spec)
end

function M.DecodePlain(text, spec)
    return ns.PlainCodec.Decode(text, spec)
end

--- 统一导出：plain=true 走明文，否则走 ShareString 的 Base64。
function M.Encode(payload, spec, plain)
    if plain == true then return ns.PlainCodec.Encode(payload, spec) end
    local share = ns.ShareString
    if not share then return nil, "SHARE_NO_CODEC" end
    return share.Encode(spec.prefix, payload)
end

--- 统一导入：自动识别明文前缀，否则走 ShareString 的 Base64（兼容旧串）。
function M.Decode(text, spec)
    if type(text) ~= "string" then return nil, "SHARE_EMPTY" end
    if text:find(spec.plainPrefix, 1, true) then return ns.PlainCodec.Decode(text, spec) end
    local share = ns.ShareString
    if not share then return nil, "SHARE_NO_CODEC" end
    return share.Decode(text, spec.prefix, spec.validate)
end

--- 宿主快捷构造 spec。
function M.Spec(prefix, group, fields, schemaVersion, validate)
    return {
        prefix = prefix,
        plainPrefix = prefix .. "P1:\n",
        group = group,
        fields = fields,
        schemaVersion = schemaVersion,
        validate = validate,
    }
end

return M
