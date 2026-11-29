--[==[==========================================================================
    ade_FontPack / Libs/Util.lua — 精简公共纯函数（无 UIKit 依赖）

    底本（逐字摘取无副作用部分）：
      ade_UIKit/Function/Util.lua:16-58  GetPath/SetPath/Clamp/Clamp01/Round/SnapValue
      ade_UIKit/Function/Util.lua:151-186 DB.DeepCopy/DB.MergeDefaults（nil-merge 语义）
    不引入 ResolveBOFNamespace / BOF_LIBS 等全局名，挂到本插件私有 ns。
==========================================================================]==]
local _, ns = ...

local type, pairs, tonumber = type, pairs, tonumber
local floor = math.floor

local function SplitKey(key)
    return key:match("^([^%.]+)%.(.+)$")
end

ns.Util = ns.Util or {}
local U = ns.Util

function U.GetPath(tbl, key)
    if type(tbl) ~= "table" or type(key) ~= "string" then return nil end
    local first, rest = SplitKey(key)
    if rest then
        return type(tbl[first]) == "table" and U.GetPath(tbl[first], rest) or nil
    end
    return tbl[key]
end

function U.SetPath(tbl, key, value)
    if type(tbl) ~= "table" or type(key) ~= "string" then return end
    local first, rest = SplitKey(key)
    if rest then
        if type(tbl[first]) ~= "table" then tbl[first] = {} end
        U.SetPath(tbl[first], rest, value)
    else
        tbl[key] = value
    end
end

function U.Clamp(value, lo, hi)
    if math.clamp then return math.clamp(value, lo, hi) end
    if value < lo then return lo end
    if value > hi then return hi end
    return value
end

function U.Clamp01(value)
    return U.Clamp(value, 0, 1)
end

function U.Round(value)
    return floor((tonumber(value) or 0) + 0.5)
end

function U.SnapValue(value, step)
    if not step or step <= 0 then return value end
    return floor(value / step + 0.5) * step
end

ns.DB = ns.DB or {}
local DB = ns.DB

function DB.DeepCopy(t)
    local o = {}
    for k, v in pairs(t) do
        o[k] = type(v) == "table" and DB.DeepCopy(v) or v
    end
    return o
end

--- nil-merge：只补缺键，不动使用者已有值（含 false）。
function DB.MergeDefaults(dst, src, opts)
    local userSized = opts and opts.userSized
    local atomic = opts and opts.atomic
    local keepScalar = opts and opts.keepScalar
    for k, v in pairs(src) do
        local cur = dst[k]
        if type(v) == "table" then
            if userSized and userSized[k] and type(cur) == "table" and cur[1] ~= nil then
                for i = 1, #cur do
                    if type(cur[i]) == "table" and type(v[i]) == "table" then
                        DB.MergeDefaults(cur[i], v[i], opts)
                    end
                end
            elseif cur == nil then
                dst[k] = DB.DeepCopy(v)
            elseif type(cur) == "table" then
                if not (atomic and atomic[v]) then DB.MergeDefaults(cur, v, opts) end
            elseif not keepScalar then
                dst[k] = DB.DeepCopy(v)
            end
        elseif cur == nil then
            dst[k] = v
        end
    end
    return dst
end
