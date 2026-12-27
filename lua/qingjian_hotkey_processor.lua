-- 青简输入法丛 · 简全三态快捷键处理器（严格仅在 Ctrl+Shift 组合键 + composing 生效，普通按键零字符串分配）
local M = {}

local SHORT_GROUP = { "qj_cjbcq", "qj_cjrf", "qj_full_keep" }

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
  if key:release() or not key:ctrl() or not key:shift() then
    return 2 -- kNoop
  end
  local ctx = env.engine.context
  if not ctx:is_composing() then
    return 2 -- kNoop
  end
  local repr = key:repr()
  if repr == "Control+Shift+J" or repr == "Control+Shift+j" then
    cycle_group(ctx, SHORT_GROUP)
    return 1 -- kAccepted
  end
  return 2 -- kNoop
end

return M
