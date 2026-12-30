-- 青简日语 v2.0 · 小鹤日语双拼 (B2-P 拼音直觉全开版) / 零冲突 AZIK / 标准罗马字 三态处理器
-- 【小鹤日语双拼 B2-P】（默认开启，Ctrl+Shift+A 三态循环：小鹤双拼 → 罗马字 → AZIK）
--   1. 小鹤韵母直迁（10 键原位 + 3 键避促音）：
--      单元音：a i u e o（零声母直接 1 键）
--      复合韵：d=ai  w=ei  z=ou  v=uu  j=an  b=in  y=un  f=en  l=on
--      拗音韵：x=ya  r=yu  m=yo  n=you(ょう)  q=yuu(ゅう)
--   2. 四组中文拼音直觉声母（同时 100% 兼容训令式 si/ti/tu/zi）：
--      x=し行：xi=し xa=しゃ xu=しゅ xo=しょ xe=しぇ | xb=しん xz/xn=しょう xv/xq=しゅう xy=しゅん xj=しゃん xl=しょん | xx=っし
--      q=ち行：qi=ち qa=ちゃ qu=ちゅ qo=ちょ qe=ちぇ | qb=ちん qn/qz=ちょう qv=ちゅう qy=ちゅん qj=ちゃん ql=ちょん | qq=っち
--      c=つ行：ci/cu=つ ca=つぁ ce=つぇ co=つぉ | cv=つう cy=つん | cc=っつ
--      j=じ行：ji=じ ja=じゃ ju=じゅ jo=じょ je=じぇ | jb=じん jz/jn=じょう jv/jq=じゅう jy=じゅん jj=じゃん jl=じょん
--   3. 音节首功能键与促音：
--      音节首：l=ん(nn, 如 alxb=安心 olgaku=音楽) | v=っ(xtu, 外来语浊音促音如 bevdo=ベッド kivzu=キッズ) | -=ー(长音如 ra-mf=ラーメン)
--      本土促音：直接双击辅音 kk/ss/tt/pp/gg/xx/qq/cc（gakkz=学校, ixxo=一緒, maqqa=抹茶, micci=三つ, matte=待って, nippl=日本）
--   4. 快捷键：Ctrl+Shift+A (小鹤双拼→罗马字→AZIK) | Ctrl+O (新字体↔旧字体) | Ctrl+J (形码隐↔形码显)
local M = {}

local kRejected = 0
local kAccepted = 1
local kNoop = 2

-- ===== 1. 轻量零冲突 AZIK 展开表 =====
local AZIK_CODA = {
  q = "ai",
  v = "ei",
  p = "ou",
  f = "uu",
  z = "ann",
  k = "inn",
  j = "unn",
  d = "enn",
  l = "onn",
}

local AZIK_FULL_CONS = {
  k = true, s = true, t = true, h = true, m = true, r = true,
  g = true, z = true, d = true, b = true, p = true, f = true,
  j = true, c = true,
}

local AZIK_Y_CODA = { q = "ai", p = "ou", f = "uu", z = "ann", j = "unn", l = "onn" }
local AZIK_W_CODA = { q = "ai", z = "ann" }
local VOWEL = { a = true, i = true, u = true, e = true, o = true }

-- ===== 2. 小鹤日语双拼 B2-P 展开表 =====
local SP_VOWEL_RIME = {
  d = "ai",
  w = "ei",
  z = "ou",
  v = "uu",
  j = "ann",
  b = "inn",
  y = "unn",
  f = "enn",
  l = "onn",
}

local SP_PAL_RIME = {
  x = "ya",
  r = "yu",
  m = "yo",
  n = "you",
  q = "yuu",
}

-- B2-P 全部 19 个单字母声母（标准 16 + 拼音直觉 x=し / q=ち / c=つ）
local SP_CONS = {
  k = true, s = true, t = true, n = true, h = true, m = true,
  y = true, r = true, w = true, g = true, z = true, d = true,
  b = true, p = true, f = true, j = true,
  x = true, q = true, c = true,
}

-- x = し行（pop 掉悬空 x 后推入标准 jaroomaji 音节）
local X_MAP = {
  i = "si",   a = "sya",  u = "syu",  o = "syo",  e = "sye",
  d = "syai", w = "syei", z = "syou", n = "syou", v = "syuu", q = "syuu",
  j = "syann", b = "sinn", y = "syunn", f = "syenn", l = "syonn",
  r = "syu",  m = "syo",
  x = "xtux", -- 双击 xx → っ + 悬空 x（一緒=ixxo, 雑誌=zaxxi, 発信=haxxb）
}

-- q = ち行（pop 掉悬空 q 后推入标准 jaroomaji 音节）
local Q_MAP = {
  i = "ti",   a = "tya",  u = "tyu",  o = "tyo",  e = "tye",
  d = "tyai", w = "tyei", z = "tyou", n = "tyou", v = "tyuu",
  j = "tyann", b = "tinn", y = "tyunn", f = "tyenn", l = "tyonn",
  x = "tya",  r = "tyu",  m = "tyo",
  q = "xtuq", -- 双击 qq → っ + 悬空 q（抹茶=maqqa, 出張=xuqqn, 一致=iqqi）
}

-- c = つ行（pop 掉悬空 c 后推入标准 jaroomaji 音节；ci 与 cu 零冲突互为别名！）
local C_MAP = {
  i = "tu",   u = "tu",   a = "tsa",  e = "tse",  o = "tso",
  v = "tuu",  y = "tunn",
  d = "tsai", f = "tsenn",
  c = "xtuc", -- 双击 cc → っ + 悬空 c（三つ=micci/miccu, 四つ=yocci/yoccu）
}

local function toggle_opt(ctx, name)
  ctx:set_option(name, not ctx:get_option(name))
  ctx:refresh_non_confirmed_composition()
end

-- 记录一次展开操作，供 BackSpace 做到「一击键一退格」（按 v 退格直接清空，绝不残留 xt / n / sy）
local function push_undo(env, before, after)
  local st = env.undo_stack
  if not st then
    st = {}
    env.undo_stack = st
  end
  while #st > 0 and #st[#st].after >= #after do
    st[#st] = nil
  end
  st[#st + 1] = { before = before, after = after }
end

local function apply_replace(env, ctx, inp, pop_n, push_str)
  local before = inp
  local prefix = pop_n > 0 and inp:sub(1, #inp - pop_n) or inp
  local after = prefix .. push_str
  if pop_n > 0 then ctx:pop_input(pop_n) end
  if #push_str > 0 then ctx:push_input(push_str) end
  push_undo(env, before, after)
end

local function try_atomic_backspace(env, ctx)
  local st = env.undo_stack
  if not st or #st == 0 then return false end
  local inp = ctx.input or ""
  if inp == "" or ctx.caret_pos ~= #inp then
    env.undo_stack = {}
    return false
  end
  while #st > 0 and #st[#st].after > #inp do
    st[#st] = nil
  end
  local top = st[#st]
  if not top or top.after ~= inp then return false end
  st[#st] = nil
  local before = top.before
  -- 计算共同前缀长度，最小改动恢复至上一次物理击键前的精确输入
  local common = 0
  local min_len = #before < #inp and #before or #inp
  while common < min_len and before:byte(common + 1) == inp:byte(common + 1) do
    common = common + 1
  end
  local del = #inp - common
  local ins = before:sub(common + 1)
  if del > 0 then ctx:pop_input(del) end
  if #ins > 0 then ctx:push_input(ins) end
  return true
end

function M.init(env)
  env.undo_stack = {}
end

function M.fini(env)
  env.undo_stack = nil
end

-- 三态循环：小鹤双拼(B2-P) → 罗马字 → AZIK → 小鹤双拼(B2-P)
local function cycle_jp_mode(ctx)
  if ctx:get_option("jp_mode_sp") then
    ctx:set_option("jp_mode_sp", false)
    ctx:set_option("jp_mode_azik", false)
    ctx:set_option("jp_mode_romaji", true)
  elseif ctx:get_option("jp_mode_romaji") then
    ctx:set_option("jp_mode_romaji", false)
    ctx:set_option("jp_mode_sp", false)
    ctx:set_option("jp_mode_azik", true)
  else
    ctx:set_option("jp_mode_romaji", false)
    ctx:set_option("jp_mode_azik", false)
    ctx:set_option("jp_mode_sp", true)
  end
  ctx:refresh_non_confirmed_composition()
end

-- 判断 B2-P 模式下 inp 末尾是否悬空单辅音（通过末尾连续 n 的奇偶性精准区分 nn=ん 与 声母 n）
local function sp_trailing_cons(inp)
  local len = #inp
  if len == 0 then return nil, "" end
  local last = inp:sub(len, len)
  if last == "n" then
    local cnt = 0
    local i = len
    while i >= 1 and inp:sub(i, i) == "n" do
      cnt = cnt + 1
      i = i - 1
    end
    if cnt % 2 == 1 then
      local prev = i >= 1 and inp:sub(i, i) or ""
      return "n", prev
    end
    return nil, ""
  end
  if SP_CONS[last] then
    local prev = len >= 2 and inp:sub(len - 1, len - 1) or ""
    return last, prev
  end
  return nil, ""
end

local function handle_shuangpin_b2p(env, ctx, inp, ch)
  local cons, prev = sp_trailing_cons(inp)

  -- 状态 0：音节开头（无悬空辅音）
  if not cons then
    if ch == "l" then
      apply_replace(env, ctx, inp, 0, "nn") -- 单键拨音 ん（alxb=安心, olgaku=音楽, alnd=案内）
      return kAccepted
    elseif ch == "v" then
      apply_replace(env, ctx, inp, 0, "xtu") -- 外来语浊音单键促音 っ（bevdo=ベッド, kivzu=キッズ, evzi=エッジ, sutavfu=スタッフ）
      return kAccepted
    end
    -- a/i/u/e/o(单元音)、-(长音ー)、19 声母 均原样透传
    return kNoop
  end

  -- 状态 1A：三组中文拼音直觉声母 x(し行) / q(ち行) / c(つ行)
  if cons == "x" then
    local rep = X_MAP[ch]
    if rep then
      apply_replace(env, ctx, inp, 1, rep)
      return kAccepted
    end
    return kNoop
  end
  if cons == "q" then
    local rep = Q_MAP[ch]
    if rep then
      apply_replace(env, ctx, inp, 1, rep)
      return kAccepted
    end
    return kNoop
  end
  if cons == "c" then
    local rep = C_MAP[ch]
    if rep then
      apply_replace(env, ctx, inp, 1, rep)
      return kAccepted
    end
    return kNoop
  end

  -- 状态 1B：标准 16 声母（k s t n h m y r w g z d b p f j）
  -- 保护古典假名 wyi(ゐ) / wye(ゑ)
  if cons == "w" and ch == "y" then
    return kNoop
  end

  -- 9 个复合元音 / 拨音韵母
  local vr = SP_VOWEL_RIME[ch]
  if vr then
    apply_replace(env, ctx, inp, 0, vr)
    return kAccepted
  end

  -- 5 个拗音韵母（排除 y / w 与二合容错辅音 sh / th / dh / wh / ts）
  local pr = SP_PAL_RIME[ch]
  if pr then
    if cons == "y" or cons == "w" then
      return kNoop
    end
    if cons == "h" and (prev == "s" or prev == "t" or prev == "d" or prev == "w") then
      return kNoop
    end
    if cons == "s" and prev == "t" then
      return kNoop
    end
    apply_replace(env, ctx, inp, 0, pr)
    return kAccepted
  end

  -- 其余按键（基础元音 a/i/u/e/o、本土双击促音 kk/ss/tt/pp/gg、容错 sh/th/dh/ts）原样透传
  return kNoop
end

local function handle_azik(env, ctx, inp, ch)
  if inp == "" then return kNoop end
  local last = inp:sub(-1)
  local prev2 = #inp >= 2 and inp:sub(-2, -2) or ""

  if ch == "q" and VOWEL[last] then
    apply_replace(env, ctx, inp, 0, "nn")
    return kAccepted
  end
  if ch == last then return kNoop end

  if last == "n" then
    if prev2 == "n" then
      return kNoop
    elseif VOWEL[prev2] then
      if ch == "q" then
        apply_replace(env, ctx, inp, 0, "ai")
        return kAccepted
      end
      return kNoop
    elseif #inp == 1 then
      local exp = AZIK_CODA[ch]
      if exp then
        apply_replace(env, ctx, inp, 0, exp)
        return kAccepted
      end
      return kNoop
    else
      return kNoop
    end
  end

  if last == "y" then
    if prev2 == "x" then return kNoop end
    local exp = AZIK_Y_CODA[ch]
    if exp then
      apply_replace(env, ctx, inp, 0, exp)
      return kAccepted
    end
    return kNoop
  end

  if last == "w" then
    if prev2 == "x" then return kNoop end
    local exp = AZIK_W_CODA[ch]
    if exp then
      apply_replace(env, ctx, inp, 0, exp)
      return kAccepted
    end
    return kNoop
  end

  if AZIK_FULL_CONS[last] then
    if prev2 == "x" then return kNoop end
    local exp = AZIK_CODA[ch]
    if exp then
      apply_replace(env, ctx, inp, 0, exp)
      return kAccepted
    end
  end

  return kNoop
end

function M.func(key, env)
  if key:release() then return kNoop end
  local ctx = env.engine.context
  local repr = key:repr()

  -- 原子退格：撤销最近一次多字符展开（按 v 退格直接清空，绝不残留 xt；al/tz/xa/ixxo 均 1 键退 1 键）
  if (repr == "BackSpace" or key.keycode == 0xff08)
    and not key:ctrl() and not key:alt() and not key:shift() and not key:super()
    and ctx:is_composing()
  then
    if try_atomic_backspace(env, ctx) then
      return kAccepted
    end
    return kNoop
  end

  -- 专属快捷键（Ctrl+Shift+A 三态切换；Ctrl+O / Ctrl+J 仅在编码中拦截）
  if key:ctrl() and not key:alt() and not key:super() then
    local kc = key.keycode
    if key:shift() and (kc == 65 or kc == 97) then -- Ctrl+Shift+A
      cycle_jp_mode(ctx)
      return kAccepted
    end
    if ctx:is_composing() and not key:shift() then
      if kc == 79 or kc == 111 then -- Ctrl+O
        toggle_opt(ctx, "qj_jp_kyuji")
        return kAccepted
      elseif kc == 74 or kc == 106 then -- Ctrl+J
        toggle_opt(ctx, "qj_jp_hint")
        return kAccepted
      end
    end
    return kNoop
  end

  -- 仅在假名模式下处理普通无修饰小写字母（Shift 大写强制片假名原样透传）
  if ctx:get_option("ascii_mode") then return kNoop end
  if key:ctrl() or key:alt() or key:shift() or key:super() then return kNoop end

  local ch = repr
  if #ch ~= 1 then return kNoop end
  local b = ch:byte(1)
  if b < 97 or b > 122 then return kNoop end

  -- 处于反引号青简直出模式或分号青简形码消歧区时，绝不展开双拼/AZIK
  local inp = ctx.input or ""
  if inp == "" then env.undo_stack = {} end
  if inp:sub(1, 1) == "`" then return kNoop end
  if inp:find(";", 1, true) then return kNoop end

  if ctx:get_option("jp_mode_sp") then
    return handle_shuangpin_b2p(env, ctx, inp, ch)
  elseif ctx:get_option("jp_mode_azik") then
    return handle_azik(env, ctx, inp, ch)
  end

  return kNoop
end

return M
