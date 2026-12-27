-- 青简输入法丛 · 三态循环快捷键处理器（严格仅在 Ctrl 组合键 + composing 生效，普通按键零字符串分配）
-- 1. Ctrl+H / Ctrl+Shift+H：循环字集遮罩（常用 core2022 -> 基本区 -> 全字集）
-- 2. Ctrl+Shift+J：循环简全遮罩（出简不出全 -> 出简让全 -> 简全共存）
local M = {}

local CHARSET_GROUP = { "qj_cs_core", "qj_cs_basic", "qj_cs_all" }
local SHORT_GROUP   = { "qj_cjbcq", "qj_cjrf", "qj_full_keep" }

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
end

function M.func(key, env)
  if key:release() or not key:ctrl() then
    return 2 -- kNoop
  end
  local ctx = env.engine.context
  if not ctx:is_composing() then
    return 2 -- kNoop
  end
  local repr = key:repr()
  if repr == "Control+h" or repr == "Control+H" or repr == "Control+Shift+H" or repr == "Control+Shift+h" then
    cycle_group(ctx, CHARSET_GROUP)
    return 1 -- kAccepted
  end
  if key:shift() and (repr == "Control+Shift+J" or repr == "Control+Shift+j") then
    cycle_group(ctx, SHORT_GROUP)
    return 1 -- kAccepted
  end
  return 2 -- kNoop
end

return M
