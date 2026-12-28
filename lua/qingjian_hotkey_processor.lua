-- 青简输入法 · 三态循环快捷键处理器（严格仅在 Ctrl 组合键 + composing 生效，普通按键零字符串分配）
-- 1. Ctrl+H / Ctrl+Shift+H：循环字集遮罩（常用 core2022 -> 基本区 -> 全字集）
-- 2. Ctrl+Shift+C：循环简词三态（简词关 -> 简词出全 -> 简词不出全）
-- 3. Ctrl+Shift+J：循环单字简全（出简不出全 -> 出简让全 -> 简全共存）
-- 4. Ctrl+Shift+K：循环补全提示（补全关 -> 空码补全 -> 全程提示）
local M = {}

local CHARSET_GROUP = { "qj_cs_core", "qj_cs_basic", "qj_cs_all" }
local JIANCI_GROUP  = { "qj_jc_off", "qj_jc_keep", "qj_jc_bcq" }
local SHORT_GROUP   = { "qj_cjbcq", "qj_cjrf", "qj_full_keep" }
local COMP_GROUP    = { "qj_comp_off", "qj_comp_empty", "qj_comp_all" }

local function cycle_group(ctx, opts)
  local cur = 1
  for i, name in ipairs(opts) do
    if ctx:get_option(name) then
      cur = i
      break
    end
  end
  local nxt = (cur % #opts) + 1
  for i, name in ipairs(opts) do
    ctx:set_option(name, i == nxt)
  end
  if ctx.refresh_non_confirmed_composition then
    ctx:refresh_non_confirmed_composition()
  end
end

function M.func(key, env)
  if key:release() or not key:ctrl() or key:alt() or key:super() then
    return 2 -- kNoop
  end
  local ctx = env.engine.context
  if not ctx:is_composing() then
    return 2 -- kNoop
  end
  local kc = key.keycode
  if kc == 72 or kc == 104 then -- Ctrl+H / Ctrl+Shift+H
    cycle_group(ctx, CHARSET_GROUP)
    return 1 -- kAccepted
  end
  if key:shift() then
    if kc == 67 or kc == 99 then -- Ctrl+Shift+C
      cycle_group(ctx, JIANCI_GROUP)
      return 1 -- kAccepted
    end
    if kc == 74 or kc == 106 then -- Ctrl+Shift+J
      cycle_group(ctx, SHORT_GROUP)
      return 1 -- kAccepted
    end
    if kc == 75 or kc == 107 then -- Ctrl+Shift+K
      cycle_group(ctx, COMP_GROUP)
      return 1 -- kAccepted
    end
  end
  return 2 -- kNoop
end

return M
