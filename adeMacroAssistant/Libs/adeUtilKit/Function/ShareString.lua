-- adeUtilKit / Function/ShareString.lua — 配置导入/导出字符串（碎片化单拷）
-- 从 _backup/ADEv6-2026-12-01/ade_UIKit/Function/ShareString.lua:20-65 原样迁入，
-- 只改命名空间绑定；C_EncodingUtil CBOR → CompressString → EncodeBase64，前缀由宿主提供。
-- 每步 pcall，失败返回 nil, err（err 为本地化 key，宿主自行 L[] 转换）。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local Share = {}
ns.ShareString = Share

--- 把 payload 编成可分享字符串。
---@param prefix string 宿主前缀（如 "ADEMA!"），导出串必以此开头
---@param payload table 需含 schemaVersion(number)
---@return string|nil str
---@return string|nil err 本地化 key
function Share.Encode(prefix, payload)
    if type(prefix) ~= "string" or prefix == "" then return nil, "SHARE_BAD_PREFIX" end
    if type(payload) ~= "table" or type(payload.schemaVersion) ~= "number" then
        return nil, "SHARE_BAD_PAYLOAD"
    end
    if not (C_EncodingUtil and C_EncodingUtil.SerializeCBOR) then
        return nil, "SHARE_NO_CODEC"
    end
    local ok, cbor = pcall(C_EncodingUtil.SerializeCBOR, payload)
    if not ok or not cbor then return nil, "SHARE_SERIALIZE_FAILED" end
    local ok2, compressed = pcall(C_EncodingUtil.CompressString, cbor)
    if not ok2 or not compressed then return nil, "SHARE_COMPRESS_FAILED" end
    local ok3, base64 = pcall(C_EncodingUtil.EncodeBase64, compressed)
    if not ok3 or not base64 then return nil, "SHARE_ENCODE_FAILED" end
    return prefix .. base64
end

--- 把字符串解回 payload。
---@param text string 分享字符串
---@param prefix string 期望前缀
---@param validate fun(payload:table):boolean|nil 可选结构校验
---@return table|nil payload
---@return string|nil err 本地化 key
function Share.Decode(text, prefix, validate)
    if type(text) ~= "string" then return nil, "SHARE_EMPTY" end
    text = text:gsub("%s+", "")
    if text == "" then return nil, "SHARE_EMPTY" end
    if type(prefix) ~= "string" or text:sub(1, #prefix) ~= prefix then
        return nil, "SHARE_BAD_PREFIX"
    end
    if not (C_EncodingUtil and C_EncodingUtil.DecodeBase64) then
        return nil, "SHARE_NO_CODEC"
    end
    local body = text:sub(#prefix + 1)
    local ok, compressed = pcall(C_EncodingUtil.DecodeBase64, body)
    if not ok or not compressed then return nil, "SHARE_DECODE_FAILED" end
    local ok2, cbor = pcall(C_EncodingUtil.DecompressString, compressed)
    if not ok2 or not cbor then return nil, "SHARE_DECOMPRESS_FAILED" end
    local ok3, data = pcall(C_EncodingUtil.DeserializeCBOR, cbor)
    if not ok3 or type(data) ~= "table" then return nil, "SHARE_DESERIALIZE_FAILED" end
    if type(data.schemaVersion) ~= "number" then return nil, "SHARE_BAD_PAYLOAD" end
    if validate and validate(data) == false then return nil, "SHARE_VALIDATE_FAILED" end
    return data
end

ns.ShareString = Share
return Share
