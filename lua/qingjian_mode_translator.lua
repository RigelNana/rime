-- 青简输入法丛 · 鸣玉(简) / 和鸣(简繁) 实时路由翻译器
-- 优化：直接复用主方案的 translator (qj_mingyu)，零额外 Schema 解析；和鸣(qj_heming) 仅在切换后按需懒加载。
local M = {}

function M.init(env)
  env.mingyu = Component.Translator(env.engine, "", "table_translator@translator")
  env.heming = nil
end

function M.func(input, segment, env)
  if not segment:has_tag("abc") then
    return
  end
  local tr
  if env.engine.context:get_option("qj_heming") then
    if not env.heming then
      env.heming = Component.Translator(env.engine, Schema("qj_heming"), "", "table_translator@translator")
    end
    tr = env.heming
  else
    tr = env.mingyu
  end
  if not tr then
    return
  end
  local translation = tr:query(input, segment)
  if translation then
    for cand in translation:iter() do
      yield(cand)
    end
  end
end

function M.fini(env)
  env.mingyu = nil
  env.heming = nil
end

return M
