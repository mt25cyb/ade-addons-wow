-- adeUtilKit / Function/PlainCodec.lua — 明文配置串编解码（单功能）
-- 格式：prefix + 每行 `entryKey|field1|field2|...`，字段类型由 spec.fields 决定。
-- 转义：\| 视为普通分隔符（不切分），\n 转真换行，\\ 转反斜杠。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local M = {}
ns.PlainCodec = M

local function Escape(s)
    s = tostring(s or "")
    return (s:gsub("\\", "\\\\"):gsub("|", "\\|"):gsub("\n", "\\n"):gsub("\r", ""))
end

local function Unescape(s)
    s = tostring(s or "")
    return (s:gsub("\\n", "\n"):gsub("\\|", "|"):gsub("\\\\", "\\"))
end

local function EncodeValue(value, kind)
    if kind == "boolean" then return value and "1" or "0" end
    if kind == "number" then return tostring(tonumber(value) or 0) end
    return Escape(value)
end

local function DecodeValue(text, kind)
    if kind == "boolean" then return text == "1" end
    if kind == "number" then return tonumber(text) or 0 end
    return Unescape(text)
end

--- 按未转义的 | 切分一行（\| 视为普通字符）。
local function SplitCells(line)
    local cells, cur, escaped = {}, {}, false
    for i = 1, #line do
        local ch = line:sub(i, i)
        if escaped then
            cur[#cur + 1] = "\\" .. ch
            escaped = false
        elseif ch == "\\" then
            escaped = true
        elseif ch == "|" then
            cells[#cells + 1] = table.concat(cur)
            cur = {}
        else
            cur[#cur + 1] = ch
        end
    end
    cells[#cells + 1] = table.concat(cur)
    return cells
end

function M.Encode(payload, spec)
    if type(payload) ~= "table" or type(spec) ~= "table" then return nil, "SHARE_BAD_PAYLOAD" end
    local group = payload[spec.group]
    if type(group) ~= "table" then return nil, "SHARE_BAD_PAYLOAD" end
    local lines = {}
    for entryKey, cfg in pairs(group) do
        local cells = { tostring(entryKey) }
        for _, field in ipairs(spec.fields or {}) do
            cells[#cells + 1] = EncodeValue(cfg[field.key], field.type)
        end
        lines[#lines + 1] = table.concat(cells, "|")
    end
    table.sort(lines)
    return spec.plainPrefix .. table.concat(lines, "\n")
end

function M.Decode(text, spec)
    if type(text) ~= "string" then return nil, "SHARE_EMPTY" end
    local prefix = spec.plainPrefix
    if text:sub(1, #prefix) ~= prefix then return nil, "SHARE_BAD_PREFIX" end
    local body = text:sub(#prefix + 1)
    local group = {}
    for line in body:gmatch("[^\n]+") do
        local cells = SplitCells(line)
        local entryKey = Unescape(cells[1] or "")
        if not entryKey or entryKey == "" then return nil, "SHARE_BAD_PAYLOAD" end
        local cfg = {}
        for i, field in ipairs(spec.fields or {}) do
            cfg[field.key] = DecodeValue(cells[i + 1] or "", field.type)
        end
        group[entryKey] = cfg
    end
    local data = { schemaVersion = spec.schemaVersion }
    data[spec.group] = group
    if spec.validate and spec.validate(data) == false then return nil, "SHARE_VALIDATE_FAILED" end
    return data
end

M.Escape, M.Unescape = Escape, Unescape
return M
