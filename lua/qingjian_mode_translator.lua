-- 青简输入法 · 鸣玉(简) / 和鸣(简繁) + 百万大词库 (qj_big) 实时路由翻译器
-- 优化：
--   1. 直接复用主方案的 translator (qj_mingyu)，零额外 Schema 解析；
--   2. 和鸣(qj_heming) 与 百万大词库(qj_big) 均按需懒加载，关闭时零内存、零开销；
--   3. 开启大词库 (Ctrl+Shift+B / F4) 时严格保留标准 20 万词库全部候选在前，仅在 4 码非纯单字时追加。
local M = {}

function M.init(env)
  env.mingyu = Component.Translator(env.engine, "", "table_translator@translator")
  env.heming = nil
  env.big = nil
end

function M.func(input, segment, env)
  if not segment:has_tag("abc") then
    return
  end
  local ctx = env.engine.context
  local tr
  if ctx:get_option("qj_heming") then
    if not env.heming then
      env.heming = Component.Translator(env.engine, Schema("qj_heming"), "", "table_translator@translator")
    end
    tr = env.heming
  else
    tr = env.mingyu
  end
  if tr then
    local translation = tr:query(input, segment)
    if translation then
      for cand in translation:iter() do
        yield(cand)
      end
    end
  end

  if #input == 4 and ctx:get_option("qj_big") and not ctx:get_option("dz_ci") then
    if not env.big then
      env.big = Component.Translator(env.engine, Schema("qj_big"), "", "table_translator@translator")
    end
    if env.big then
      local btr = env.big:query(input, segment)
      if btr then
        for cand in btr:iter() do
          yield(cand)
        end
      end
    end
  end
end

function M.fini(env)
  env.mingyu = nil
  env.heming = nil
  env.big = nil
end

return M
