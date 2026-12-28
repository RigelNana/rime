-- 青简输入法 · 数字后自动半角小数点/冒号处理器（3.14 / 10:30 / 192.168.1.1 直接半角输出）
-- 严格仅在空闲态键入 0-9 后紧跟 '.' 或 ':' 时生效；选重数字（composing=true）绝不误触发！
local M = {}

function M.init(env)
  env.after_digit = false
  env.digit_ts = 0
end

function M.func(key, env)
  if key:release() then
    return 2 -- kNoop
  end
  local kc = key.keycode
  -- 忽略纯修饰键（如输入 ':' 前先按下的 Shift_L / Shift_R）
  if kc >= 0xffe1 and kc <= 0xffee then
    return 2 -- kNoop
  end
  local ctx = env.engine.context
  if ctx:is_composing() or ctx:get_option("ascii_mode") or ctx:get_option("ascii_punct") or key:ctrl() or key:alt() then
    env.after_digit = false
    return 2 -- kNoop
  end
  -- 主键盘 0-9 (0x30..0x39) 或小键盘 KP_0..KP_9 (0xffb0..0xffb9)
  if (kc >= 0x30 and kc <= 0x39) or (kc >= 0xffb0 and kc <= 0xffb9) then
    env.after_digit = true
    env.digit_ts = os.time()
    return 2 -- kNoop
  end
  if env.after_digit and (os.time() - env.digit_ts) <= 3 and (kc == 0x2e or kc == 0x3a) then -- '.' or ':'
    env.after_digit = false
    env.engine:commit_text(kc == 0x2e and "." or ":")
    return 1 -- kAccepted
  end
  env.after_digit = false
  return 2 -- kNoop
end

return M
