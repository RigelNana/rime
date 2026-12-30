-- 青简日语 · 薙刀式 10 亿语料退火 B（默认） / 官方薙刀式 v16 / 罗马字 三态同时打键处理器
-- 【默认 · 青简退火 B (10.29 亿真实日语语料 C4+FineWeb2+维基+青空文库 UniDic 全量退火)】：
--   ・10 亿语料全面优于官方 v16：単打 58.0% (>57.1%)、Space 26.6% (<27.5%)、中排 58.1% (+8.6%)、
--     跨指同指率 6.54% (-52%)、2 排大跳 0.51% (-73%)、滚键撞和弦 1.42% (-50%)、左右手 49.5%:50.5%！
--   ・完全保留薙刀式零死记机制：Space センターシフト（兼容 Shift SandS）+ 连续シフト + J/F 异手浊音 + M/V 半浊音 + Q 小書き + 2/3 键拗音 + 外来音
--   ・青简联动：假名后按单引号 ' 进入 ; 青简形码消歧区（和鸣繁 / 鸣玉简双兼容），音节首按 ` 直出 10 万汉字并反查日语读音
--   ・快捷键：Ctrl+Shift+N 三态循环（青简退火B → 官方v16 → 罗马字）| Ctrl+O (新/旧字体) | Ctrl+J (形码隐/显)
local M = {}

local kRejected = 0
local kAccepted = 1
local kNoop = 2

local MASK_SET = {
  q = true, w = true, e = true, r = true, t = true,
  y = true, u = true, i = true, o = true, p = true,
  a = true, s = true, d = true, f = true, g = true,
  h = true, j = true, k = true, l = true, [";"] = true,
  z = true, x = true, c = true, v = true, b = true,
  n = true, m = true, [","] = true, ["."] = true, ["/"] = true,
  [" "] = true,
}

local SHIFT_BASE = {
  Q = "q", W = "w", E = "e", R = "r", T = "t",
  Y = "y", U = "u", I = "i", O = "o", P = "p",
  A = "a", S = "s", D = "d", F = "f", G = "g",
  H = "h", J = "j", K = "k", L = "l", [":"] = ";",
  Z = "z", X = "x", C = "c", V = "v", B = "b",
  N = "n", M = "m", ["<"] = ",", [">"] = ".", ["?"] = "/",
}

-- ===== 1. 青简退火 B（10.29 亿真实日语语料，178 条规则零冲突） =====
local NGDIC_SA = {
  { pre = {}, keys = { "u" }, act = "bs" }, -- bs
  { pre = {}, keys = { " " }, act = "space" }, -- space
  { pre = {}, keys = { "m", "v" }, act = "enter" }, -- enter
  { pre = {}, keys = { "t" }, act = "prev" }, -- prev
  { pre = {}, keys = { "y" }, act = "next" }, -- next
  { pre = {}, keys = { "j" }, romaji = "a" }, -- あ
  { pre = {}, keys = { "d" }, romaji = "i" }, -- い
  { pre = {}, keys = { "i" }, romaji = "u" }, -- う
  { pre = { " " }, keys = { "a" }, romaji = "e" }, -- え
  { pre = { " " }, keys = { "h" }, romaji = "o" }, -- お
  { pre = {}, keys = { "l" }, romaji = "ka" }, -- か
  { pre = { " " }, keys = { "d" }, romaji = "ki" }, -- き
  { pre = {}, keys = { "e" }, romaji = "ku" }, -- く
  { pre = {}, keys = { "c" }, romaji = "ke" }, -- け
  { pre = {}, keys = { "h" }, romaji = "ko" }, -- こ
  { pre = {}, keys = { "n" }, romaji = "sa" }, -- さ
  { pre = {}, keys = { "s" }, romaji = "si" }, -- し
  { pre = {}, keys = { "w" }, romaji = "su" }, -- す
  { pre = {}, keys = { "v" }, romaji = "se" }, -- せ
  { pre = {}, keys = { "o" }, romaji = "so" }, -- そ
  { pre = {}, keys = { "m" }, romaji = "ta" }, -- た
  { pre = {}, keys = { "x" }, romaji = "ti" }, -- ち
  { pre = { " " }, keys = { "i" }, romaji = "tu" }, -- つ
  { pre = {}, keys = { "f" }, romaji = "te" }, -- て
  { pre = {}, keys = { "g" }, romaji = "to" }, -- と
  { pre = { " " }, keys = { "j" }, romaji = "na" }, -- な
  { pre = {}, keys = { "r" }, romaji = "ni" }, -- に
  { pre = { " " }, keys = { "/" }, romaji = "nu" }, -- ぬ
  { pre = {}, keys = { "b" }, romaji = "ne" }, -- ね
  { pre = {}, keys = { "a" }, romaji = "no" }, -- の
  { pre = {}, keys = { ";" }, romaji = "ha" }, -- は
  { pre = { " " }, keys = { "z" }, romaji = "hi" }, -- ひ
  { pre = {}, keys = { "/" }, romaji = "hu" }, -- ふ
  { pre = { " " }, keys = { "." }, romaji = "he" }, -- へ
  { pre = { " " }, keys = { "r" }, romaji = "ho" }, -- ほ
  { pre = {}, keys = { "." }, romaji = "ma" }, -- ま
  { pre = { " " }, keys = { "c" }, romaji = "mi" }, -- み
  { pre = { " " }, keys = { "n" }, romaji = "mu" }, -- む
  { pre = { " " }, keys = { ";" }, romaji = "me" }, -- め
  { pre = { " " }, keys = { "l" }, romaji = "mo" }, -- も
  { pre = { " " }, keys = { "u" }, romaji = "ya" }, -- や
  { pre = {}, keys = { "p" }, romaji = "yu" }, -- ゆ
  { pre = { " " }, keys = { "o" }, romaji = "yo" }, -- よ
  { pre = { " " }, keys = { "f" }, romaji = "ra" }, -- ら
  { pre = { " " }, keys = { "e" }, romaji = "ri" }, -- り
  { pre = {}, keys = { "," }, romaji = "ru" }, -- る
  { pre = { " " }, keys = { "w" }, romaji = "re" }, -- れ
  { pre = {}, keys = { "z" }, romaji = "ro" }, -- ろ
  { pre = { " " }, keys = { "m" }, romaji = "wa" }, -- わ
  { pre = { " " }, keys = { "g" }, romaji = "wo" }, -- を
  { pre = {}, keys = { "k" }, romaji = "nn" }, -- ん
  { pre = { " " }, keys = { "k" }, romaji = "xtu" }, -- っ
  { pre = { " " }, keys = { "," }, romaji = "-" }, -- ー
  { pre = { " " }, keys = { "s" }, commit = "、" }, -- 、
  { pre = { " " }, keys = { "v" }, commit = "。" }, -- 。
  { pre = { " " }, keys = { "p" }, romaji = "yu" }, -- ゆ
  { pre = { " " }, keys = { "x" }, romaji = "ti" }, -- ち
  { pre = { " " }, keys = { "b" }, romaji = "ne" }, -- ね
  { pre = {}, keys = { "f", "l" }, romaji = "ga" }, -- が
  { pre = {}, keys = { "j", "d" }, romaji = "gi" }, -- ぎ
  { pre = {}, keys = { "j", "e" }, romaji = "gu" }, -- ぐ
  { pre = {}, keys = { "j", "c" }, romaji = "ge" }, -- げ
  { pre = {}, keys = { "f", "h" }, romaji = "go" }, -- ご
  { pre = {}, keys = { "f", "n" }, romaji = "za" }, -- ざ
  { pre = {}, keys = { "j", "s" }, romaji = "zi" }, -- じ
  { pre = {}, keys = { "j", "w" }, romaji = "zu" }, -- ず
  { pre = {}, keys = { "j", "v" }, romaji = "ze" }, -- ぜ
  { pre = {}, keys = { "f", "o" }, romaji = "zo" }, -- ぞ
  { pre = {}, keys = { "f", "m" }, romaji = "da" }, -- だ
  { pre = {}, keys = { "j", "x" }, romaji = "di" }, -- ぢ
  { pre = {}, keys = { "f", "i" }, romaji = "du" }, -- づ
  { pre = {}, keys = { "j", "f" }, romaji = "de" }, -- で
  { pre = {}, keys = { "j", "g" }, romaji = "do" }, -- ど
  { pre = {}, keys = { "f", ";" }, romaji = "ba" }, -- ば
  { pre = {}, keys = { "j", "z" }, romaji = "bi" }, -- び
  { pre = {}, keys = { "f", "/" }, romaji = "bu" }, -- ぶ
  { pre = {}, keys = { "f", "." }, romaji = "be" }, -- べ
  { pre = {}, keys = { "j", "r" }, romaji = "bo" }, -- ぼ
  { pre = {}, keys = { "f", "i", "," }, romaji = "vu" }, -- ゔ
  { pre = {}, keys = { "v", ";" }, romaji = "pa" }, -- ぱ
  { pre = {}, keys = { "m", "z" }, romaji = "pi" }, -- ぴ
  { pre = {}, keys = { "v", "/" }, romaji = "pu" }, -- ぷ
  { pre = {}, keys = { "v", "." }, romaji = "pe" }, -- ぺ
  { pre = {}, keys = { "m", "r" }, romaji = "po" }, -- ぽ
  { pre = {}, keys = { "q", "u" }, romaji = "xya" }, -- ゃ
  { pre = {}, keys = { "q", "p" }, romaji = "xyu" }, -- ゅ
  { pre = {}, keys = { "q", "o" }, romaji = "xyo" }, -- ょ
  { pre = {}, keys = { "q", "j" }, romaji = "xa" }, -- ぁ
  { pre = {}, keys = { "q", "d" }, romaji = "xi" }, -- ぃ
  { pre = {}, keys = { "q", "i" }, romaji = "xu" }, -- ぅ
  { pre = {}, keys = { "q", "a" }, romaji = "xe" }, -- ぇ
  { pre = {}, keys = { "q", "h" }, romaji = "xo" }, -- ぉ
  { pre = {}, keys = { "q", "m" }, romaji = "xwa" }, -- ゎ
  { pre = {}, keys = { "q", "l" }, romaji = "xka" }, -- ヵ
  { pre = {}, keys = { "q", "c" }, romaji = "xke" }, -- ヶ
  { pre = {}, keys = { "q", "w" }, romaji = "wyi" }, -- ゐ
  { pre = {}, keys = { "q", "e" }, romaji = "wye" }, -- ゑ
  { pre = {}, keys = { "s", "u" }, romaji = "sya" }, -- しゃ
  { pre = {}, keys = { "s", "p" }, romaji = "syu" }, -- しゅ
  { pre = {}, keys = { "s", "o" }, romaji = "syo" }, -- しょ
  { pre = {}, keys = { "j", "s", "u" }, romaji = "zya" }, -- じゃ
  { pre = {}, keys = { "j", "s", "p" }, romaji = "zyu" }, -- じゅ
  { pre = {}, keys = { "j", "s", "o" }, romaji = "zyo" }, -- じょ
  { pre = {}, keys = { "d", "u" }, romaji = "kya" }, -- きゃ
  { pre = {}, keys = { "d", "p" }, romaji = "kyu" }, -- きゅ
  { pre = {}, keys = { "d", "o" }, romaji = "kyo" }, -- きょ
  { pre = {}, keys = { "j", "d", "u" }, romaji = "gya" }, -- ぎゃ
  { pre = {}, keys = { "j", "d", "p" }, romaji = "gyu" }, -- ぎゅ
  { pre = {}, keys = { "j", "d", "o" }, romaji = "gyo" }, -- ぎょ
  { pre = {}, keys = { "x", "u" }, romaji = "tya" }, -- ちゃ
  { pre = {}, keys = { "x", "p" }, romaji = "tyu" }, -- ちゅ
  { pre = {}, keys = { "x", "o" }, romaji = "tyo" }, -- ちょ
  { pre = {}, keys = { "j", "x", "u" }, romaji = "dya" }, -- ぢゃ
  { pre = {}, keys = { "j", "x", "p" }, romaji = "dyu" }, -- ぢゅ
  { pre = {}, keys = { "j", "x", "o" }, romaji = "dyo" }, -- ぢょ
  { pre = {}, keys = { "r", "u" }, romaji = "nya" }, -- にゃ
  { pre = {}, keys = { "r", "p" }, romaji = "nyu" }, -- にゅ
  { pre = {}, keys = { "r", "o" }, romaji = "nyo" }, -- にょ
  { pre = {}, keys = { "z", "u" }, romaji = "hya" }, -- ひゃ
  { pre = {}, keys = { "z", "p" }, romaji = "hyu" }, -- ひゅ
  { pre = {}, keys = { "z", "o" }, romaji = "hyo" }, -- ひょ
  { pre = {}, keys = { "j", "z", "u" }, romaji = "bya" }, -- びゃ
  { pre = {}, keys = { "j", "z", "p" }, romaji = "byu" }, -- びゅ
  { pre = {}, keys = { "j", "z", "o" }, romaji = "byo" }, -- びょ
  { pre = {}, keys = { "m", "z", "u" }, romaji = "pya" }, -- ぴゃ
  { pre = {}, keys = { "m", "z", "p" }, romaji = "pyu" }, -- ぴゅ
  { pre = {}, keys = { "m", "z", "o" }, romaji = "pyo" }, -- ぴょ
  { pre = {}, keys = { "c", "u" }, romaji = "mya" }, -- みゃ
  { pre = {}, keys = { "c", "p" }, romaji = "myu" }, -- みゅ
  { pre = {}, keys = { "c", "o" }, romaji = "myo" }, -- みょ
  { pre = {}, keys = { "e", "u" }, romaji = "rya" }, -- りゃ
  { pre = {}, keys = { "e", "p" }, romaji = "ryu" }, -- りゅ
  { pre = {}, keys = { "e", "o" }, romaji = "ryo" }, -- りょ
  { pre = {}, keys = { "m", "f", "d" }, romaji = "thi" }, -- てぃ
  { pre = {}, keys = { "m", "f", "p" }, romaji = "thu" }, -- てゅ
  { pre = {}, keys = { "j", "f", "d" }, romaji = "dhi" }, -- でぃ
  { pre = {}, keys = { "j", "f", "p" }, romaji = "dhu" }, -- でゅ
  { pre = {}, keys = { "m", "g", "i" }, romaji = "twu" }, -- とぅ
  { pre = {}, keys = { "j", "g", "i" }, romaji = "dwu" }, -- どぅ
  { pre = {}, keys = { "m", "s", "a" }, romaji = "sye" }, -- しぇ
  { pre = {}, keys = { "m", "x", "a" }, romaji = "tye" }, -- ちぇ
  { pre = {}, keys = { "j", "s", "a" }, romaji = "zye" }, -- じぇ
  { pre = {}, keys = { "j", "x", "a" }, romaji = "dye" }, -- ぢぇ
  { pre = {}, keys = { "v", "/", "j" }, romaji = "fa" }, -- ふぁ
  { pre = {}, keys = { "v", "/", "d" }, romaji = "fi" }, -- ふぃ
  { pre = {}, keys = { "v", "/", "a" }, romaji = "fe" }, -- ふぇ
  { pre = {}, keys = { "v", "/", "h" }, romaji = "fo" }, -- ふぉ
  { pre = {}, keys = { "v", "/", "p" }, romaji = "fyu" }, -- ふゅ
  { pre = {}, keys = { "m", "d", "a" }, romaji = "ye" }, -- いぇ
  { pre = {}, keys = { "v", "i", "d" }, romaji = "wi" }, -- うぃ
  { pre = {}, keys = { "v", "i", "a" }, romaji = "we" }, -- うぇ
  { pre = {}, keys = { "v", "i", "h" }, romaji = "who" }, -- うぉ
  { pre = {}, keys = { "f", "i", "j" }, romaji = "va" }, -- ゔぁ
  { pre = {}, keys = { "f", "i", "d" }, romaji = "vi" }, -- ゔぃ
  { pre = {}, keys = { "f", "i", "a" }, romaji = "ve" }, -- ゔぇ
  { pre = {}, keys = { "f", "i", "h" }, romaji = "vo" }, -- ゔぉ
  { pre = {}, keys = { "f", "i", "p" }, romaji = "vyu" }, -- ゔゅ
  { pre = {}, keys = { "v", "e", "j" }, romaji = "qa" }, -- くぁ
  { pre = {}, keys = { "v", "e", "d" }, romaji = "qi" }, -- くぃ
  { pre = {}, keys = { "v", "e", "a" }, romaji = "qe" }, -- くぇ
  { pre = {}, keys = { "v", "e", "h" }, romaji = "qo" }, -- くぉ
  { pre = {}, keys = { "v", "e", "m" }, romaji = "kuxwa" }, -- くゎ
  { pre = {}, keys = { "f", "e", "j" }, romaji = "gwa" }, -- ぐぁ
  { pre = {}, keys = { "f", "e", "d" }, romaji = "gwi" }, -- ぐぃ
  { pre = {}, keys = { "f", "e", "a" }, romaji = "gwe" }, -- ぐぇ
  { pre = {}, keys = { "f", "e", "h" }, romaji = "gwo" }, -- ぐぉ
  { pre = {}, keys = { "f", "e", "m" }, romaji = "guxwa" }, -- ぐゎ
  { pre = {}, keys = { "v", "i", "j" }, romaji = "tsa" }, -- つぁ
  { pre = { "j", "k" }, keys = { "d" }, commit = "？" }, -- ？
  { pre = { "j", "k" }, keys = { "c" }, commit = "！" }, -- ！
  { pre = { "j", "k" }, keys = { "t" }, commit = "・" }, -- ・
  { pre = { "j", "k" }, keys = { "a" }, commit = "……" }, -- ……
  { pre = { "j", "k" }, keys = { "z" }, commit = "――" }, -- ――
  { pre = { "j", "k" }, keys = { "w" }, commit = "／" }, -- ／
  { pre = { "j", "k" }, keys = { "f" }, commit = "「" }, -- 「
  { pre = { "j", "k" }, keys = { "v" }, commit = "」" }, -- 」
  { pre = { "j", "k" }, keys = { "s" }, commit = "『" }, -- 『
  { pre = { "j", "k" }, keys = { "x" }, commit = "』" }, -- 』
  { pre = { "j", "k" }, keys = { "g" }, commit = "（" }, -- （
  { pre = { "j", "k" }, keys = { "b" }, commit = "）" }, -- ）
  { pre = { "j", "k" }, keys = { "e" }, commit = "《》" }, -- 《》
}

-- ===== 2. 官方薙刀式 v16 快速版（Ctrl+Shift+N 可一键切回） =====
local NGDIC_V16 = {
  -- 控制 / 特殊单打与和弦
  { pre = {}, keys = { "u" }, act = "bs" },
  { pre = {}, keys = { " " }, act = "space" },
  { pre = {}, keys = { "m", "v" }, act = "enter" },
  { pre = {}, keys = { "t" }, act = "prev" },
  { pre = {}, keys = { "y" }, act = "next" },

  -- 长音 & 句读点
  { pre = {}, keys = { ";" }, romaji = "-" },      -- ー
  { pre = { " " }, keys = { "v" }, commit = "、" }, -- 、
  { pre = { " " }, keys = { "m" }, commit = "。" }, -- 。

  -- 清音 46 假名（単打 + センターシフト，薙刀式 v16 快速版）
  { pre = {}, keys = { "j" }, romaji = "a" },       -- あ
  { pre = {}, keys = { "k" }, romaji = "i" },       -- い
  { pre = {}, keys = { "l" }, romaji = "u" },       -- う
  { pre = { " " }, keys = { "o" }, romaji = "e" },  -- え
  { pre = { " " }, keys = { "n" }, romaji = "o" },  -- お
  { pre = {}, keys = { "f" }, romaji = "ka" },      -- か
  { pre = {}, keys = { "w" }, romaji = "ki" },      -- き
  { pre = {}, keys = { "h" }, romaji = "ku" },      -- く
  { pre = {}, keys = { "s" }, romaji = "ke" },      -- け
  { pre = {}, keys = { "v" }, romaji = "ko" },      -- こ
  { pre = { " " }, keys = { "u" }, romaji = "sa" }, -- さ
  { pre = {}, keys = { "r" }, romaji = "si" },      -- し
  { pre = {}, keys = { "o" }, romaji = "su" },      -- す
  { pre = { " " }, keys = { "a" }, romaji = "se" }, -- せ
  { pre = {}, keys = { "b" }, romaji = "so" },      -- そ
  { pre = {}, keys = { "n" }, romaji = "ta" },      -- た
  { pre = { " " }, keys = { "g" }, romaji = "ti" }, -- ち
  { pre = { " " }, keys = { "l" }, romaji = "tu" }, -- つ
  { pre = {}, keys = { "e" }, romaji = "te" },      -- て
  { pre = {}, keys = { "d" }, romaji = "to" },      -- と
  { pre = {}, keys = { "m" }, romaji = "na" },      -- な
  { pre = { " " }, keys = { "d" }, romaji = "ni" }, -- に
  { pre = { " " }, keys = { "w" }, romaji = "nu" }, -- ぬ
  { pre = { " " }, keys = { "," }, romaji = "ne" }, -- ね (v16)
  { pre = { " " }, keys = { "j" }, romaji = "no" }, -- の
  { pre = {}, keys = { "c" }, romaji = "ha" },      -- は
  { pre = {}, keys = { "x" }, romaji = "hi" },      -- ひ
  { pre = { " " }, keys = { "x" }, romaji = "hi" }, -- ひ (シフト同位)
  { pre = { " " }, keys = { ";" }, romaji = "hu" }, -- ふ
  { pre = {}, keys = { "p" }, romaji = "he" },      -- へ
  { pre = {}, keys = { "z" }, romaji = "ho" },      -- ほ
  { pre = { " " }, keys = { "z" }, romaji = "ho" }, -- ほ (シフト同位)
  { pre = { " " }, keys = { "f" }, romaji = "ma" }, -- ま
  { pre = { " " }, keys = { "s" }, romaji = "mi" }, -- み (v16)
  { pre = { " " }, keys = { "b" }, romaji = "mu" }, -- む (v16)
  { pre = { " " }, keys = { "r" }, romaji = "me" }, -- め (v16)
  { pre = { " " }, keys = { "k" }, romaji = "mo" }, -- も
  { pre = { " " }, keys = { "h" }, romaji = "ya" }, -- や
  { pre = { " " }, keys = { "p" }, romaji = "yu" }, -- ゆ
  { pre = { " " }, keys = { "i" }, romaji = "yo" }, -- よ
  { pre = {}, keys = { "." }, romaji = "ra" },      -- ら
  { pre = { " " }, keys = { "e" }, romaji = "ri" }, -- り
  { pre = {}, keys = { "i" }, romaji = "ru" },      -- る
  { pre = {}, keys = { "/" }, romaji = "re" },      -- れ
  { pre = { " " }, keys = { "/" }, romaji = "re" }, -- れ (シフト同位)
  { pre = {}, keys = { "a" }, romaji = "ro" },      -- ろ
  { pre = { " " }, keys = { "." }, romaji = "wa" }, -- わ
  { pre = { " " }, keys = { "c" }, romaji = "wo" }, -- を
  { pre = {}, keys = { "," }, romaji = "nn" },      -- ん
  { pre = {}, keys = { "g" }, romaji = "xtu" },     -- っ (促音単打)

  -- 濁音（异手食指 J / F 同时打键）
  { pre = {}, keys = { "j", "f" }, romaji = "ga" },      -- が
  { pre = {}, keys = { "j", "w" }, romaji = "gi" },      -- ぎ
  { pre = {}, keys = { "f", "h" }, romaji = "gu" },      -- ぐ
  { pre = {}, keys = { "j", "s" }, romaji = "ge" },      -- げ
  { pre = {}, keys = { "j", "v" }, romaji = "go" },      -- ご
  { pre = {}, keys = { "f", "u" }, romaji = "za" },      -- ざ
  { pre = {}, keys = { "j", "r" }, romaji = "zi" },      -- じ
  { pre = {}, keys = { "f", "o" }, romaji = "zu" },      -- ず
  { pre = {}, keys = { "j", "a" }, romaji = "ze" },      -- ぜ
  { pre = {}, keys = { "j", "b" }, romaji = "zo" },      -- ぞ
  { pre = {}, keys = { "f", "n" }, romaji = "da" },      -- だ
  { pre = {}, keys = { "j", "g" }, romaji = "di" },      -- ぢ
  { pre = {}, keys = { "f", "l" }, romaji = "du" },      -- づ
  { pre = {}, keys = { "j", "e" }, romaji = "de" },      -- で
  { pre = {}, keys = { "j", "d" }, romaji = "do" },      -- ど
  { pre = {}, keys = { "j", "c" }, romaji = "ba" },      -- ば
  { pre = {}, keys = { "j", "x" }, romaji = "bi" },      -- び
  { pre = {}, keys = { "f", ";" }, romaji = "bu" },      -- ぶ
  { pre = {}, keys = { "f", "p" }, romaji = "be" },      -- べ
  { pre = {}, keys = { "j", "z" }, romaji = "bo" },      -- ぼ
  { pre = {}, keys = { "f", "l", ";" }, romaji = "vu" }, -- ゔ (v16)

  -- 半濁音（异手下排食指 M / V 同时打键）
  { pre = {}, keys = { "m", "c" }, romaji = "pa" }, -- ぱ
  { pre = {}, keys = { "m", "x" }, romaji = "pi" }, -- ぴ
  { pre = {}, keys = { "v", ";" }, romaji = "pu" }, -- ぷ
  { pre = {}, keys = { "v", "p" }, romaji = "pe" }, -- ぺ
  { pre = {}, keys = { "m", "z" }, romaji = "po" }, -- ぽ

  -- 小書き（Q 同时打键）
  { pre = {}, keys = { "q", "h" }, romaji = "xya" }, -- ゃ
  { pre = {}, keys = { "q", "p" }, romaji = "xyu" }, -- ゅ
  { pre = {}, keys = { "q", "i" }, romaji = "xyo" }, -- ょ
  { pre = {}, keys = { "q", "j" }, romaji = "xa" },  -- ぁ
  { pre = {}, keys = { "q", "k" }, romaji = "xi" },  -- ぃ
  { pre = {}, keys = { "q", "l" }, romaji = "xu" },  -- ぅ
  { pre = {}, keys = { "q", "o" }, romaji = "xe" },  -- ぇ
  { pre = {}, keys = { "q", "n" }, romaji = "xo" },  -- ぉ
  { pre = {}, keys = { "q", "." }, romaji = "xwa" }, -- ゎ
  { pre = {}, keys = { "q", "f" }, romaji = "xka" }, -- ヵ
  { pre = {}, keys = { "q", "s" }, romaji = "xke" }, -- ヶ
  { pre = {}, keys = { "q", "w" }, romaji = "wyi" }, -- ゐ (古典零冲突扩展)
  { pre = {}, keys = { "q", "e" }, romaji = "wye" }, -- ゑ (古典零冲突扩展)

  -- 拗音（2 键清音 / 3 键浊音与半浊音：H=ゃ P=ゅ I=ょ）
  { pre = {}, keys = { "r", "h" }, romaji = "sya" },      -- しゃ
  { pre = {}, keys = { "r", "p" }, romaji = "syu" },      -- しゅ
  { pre = {}, keys = { "r", "i" }, romaji = "syo" },      -- しょ
  { pre = {}, keys = { "j", "r", "h" }, romaji = "zya" }, -- じゃ
  { pre = {}, keys = { "j", "r", "p" }, romaji = "zyu" }, -- じゅ
  { pre = {}, keys = { "j", "r", "i" }, romaji = "zyo" }, -- じょ
  { pre = {}, keys = { "w", "h" }, romaji = "kya" },      -- きゃ
  { pre = {}, keys = { "w", "p" }, romaji = "kyu" },      -- きゅ
  { pre = {}, keys = { "w", "i" }, romaji = "kyo" },      -- きょ
  { pre = {}, keys = { "j", "w", "h" }, romaji = "gya" }, -- ぎゃ
  { pre = {}, keys = { "j", "w", "p" }, romaji = "gyu" }, -- ぎゅ
  { pre = {}, keys = { "j", "w", "i" }, romaji = "gyo" }, -- ぎょ
  { pre = {}, keys = { "g", "h" }, romaji = "tya" },      -- ちゃ
  { pre = {}, keys = { "g", "p" }, romaji = "tyu" },      -- ちゅ
  { pre = {}, keys = { "g", "i" }, romaji = "tyo" },      -- ちょ
  { pre = {}, keys = { "j", "g", "h" }, romaji = "dya" }, -- ぢゃ
  { pre = {}, keys = { "j", "g", "p" }, romaji = "dyu" }, -- ぢゅ
  { pre = {}, keys = { "j", "g", "i" }, romaji = "dyo" }, -- ぢょ
  { pre = {}, keys = { "d", "h" }, romaji = "nya" },      -- にゃ
  { pre = {}, keys = { "d", "p" }, romaji = "nyu" },      -- にゅ
  { pre = {}, keys = { "d", "i" }, romaji = "nyo" },      -- にょ
  { pre = {}, keys = { "x", "h" }, romaji = "hya" },      -- ひゃ
  { pre = {}, keys = { "x", "p" }, romaji = "hyu" },      -- ひゅ
  { pre = {}, keys = { "x", "i" }, romaji = "hyo" },      -- ひょ
  { pre = {}, keys = { "j", "x", "h" }, romaji = "bya" }, -- びゃ
  { pre = {}, keys = { "j", "x", "p" }, romaji = "byu" }, -- びゅ
  { pre = {}, keys = { "j", "x", "i" }, romaji = "byo" }, -- びょ
  { pre = {}, keys = { "m", "x", "h" }, romaji = "pya" }, -- ぴゃ
  { pre = {}, keys = { "m", "x", "p" }, romaji = "pyu" }, -- ぴゅ
  { pre = {}, keys = { "m", "x", "i" }, romaji = "pyo" }, -- ぴょ
  { pre = {}, keys = { "s", "h" }, romaji = "mya" },      -- みゃ (v16)
  { pre = {}, keys = { "s", "p" }, romaji = "myu" },      -- みゅ (v16)
  { pre = {}, keys = { "s", "i" }, romaji = "myo" },      -- みょ (v16)
  { pre = {}, keys = { "e", "h" }, romaji = "rya" },      -- りゃ
  { pre = {}, keys = { "e", "p" }, romaji = "ryu" },      -- りゅ
  { pre = {}, keys = { "e", "i" }, romaji = "ryo" },      -- りょ

  -- 外来音（3 键同时打键）
  { pre = {}, keys = { "m", "e", "k" }, romaji = "thi" },   -- てぃ
  { pre = {}, keys = { "m", "e", "p" }, romaji = "thu" },   -- てゅ
  { pre = {}, keys = { "j", "e", "k" }, romaji = "dhi" },   -- でぃ
  { pre = {}, keys = { "j", "e", "p" }, romaji = "dhu" },   -- でゅ
  { pre = {}, keys = { "m", "d", "l" }, romaji = "twu" },   -- とぅ
  { pre = {}, keys = { "j", "d", "l" }, romaji = "dwu" },   -- どぅ
  { pre = {}, keys = { "m", "r", "o" }, romaji = "sye" },   -- しぇ
  { pre = {}, keys = { "m", "g", "o" }, romaji = "tye" },   -- ちぇ
  { pre = {}, keys = { "j", "r", "o" }, romaji = "zye" },   -- じぇ
  { pre = {}, keys = { "j", "g", "o" }, romaji = "dye" },   -- ぢぇ
  { pre = {}, keys = { "v", ";", "j" }, romaji = "fa" },    -- ふぁ
  { pre = {}, keys = { "v", ";", "k" }, romaji = "fi" },    -- ふぃ
  { pre = {}, keys = { "v", ";", "o" }, romaji = "fe" },    -- ふぇ
  { pre = {}, keys = { "v", ";", "n" }, romaji = "fo" },    -- ふぉ
  { pre = {}, keys = { "v", ";", "p" }, romaji = "fyu" },   -- ふゅ
  { pre = {}, keys = { "v", "k", "o" }, romaji = "ye" },    -- いぇ
  { pre = {}, keys = { "v", "l", "k" }, romaji = "wi" },    -- うぃ
  { pre = {}, keys = { "v", "l", "o" }, romaji = "we" },    -- うぇ
  { pre = {}, keys = { "v", "l", "n" }, romaji = "who" },   -- うぉ
  { pre = {}, keys = { "f", "l", "j" }, romaji = "va" },    -- ゔぁ (v16)
  { pre = {}, keys = { "f", "l", "k" }, romaji = "vi" },    -- ゔぃ (v16)
  { pre = {}, keys = { "f", "l", "o" }, romaji = "ve" },    -- ゔぇ (v16)
  { pre = {}, keys = { "f", "l", "n" }, romaji = "vo" },    -- ゔぉ (v16)
  { pre = {}, keys = { "f", "l", "p" }, romaji = "vyu" },   -- ゔゅ (v16)
  { pre = {}, keys = { "v", "h", "j" }, romaji = "qa" },    -- くぁ
  { pre = {}, keys = { "v", "h", "k" }, romaji = "qi" },    -- くぃ
  { pre = {}, keys = { "v", "h", "o" }, romaji = "qe" },    -- くぇ
  { pre = {}, keys = { "v", "h", "n" }, romaji = "qo" },    -- くぉ
  { pre = {}, keys = { "v", "h", "." }, romaji = "kuxwa" }, -- くゎ
  { pre = {}, keys = { "f", "h", "j" }, romaji = "gwa" },   -- ぐぁ
  { pre = {}, keys = { "f", "h", "k" }, romaji = "gwi" },   -- ぐぃ
  { pre = {}, keys = { "f", "h", "o" }, romaji = "gwe" },   -- ぐぇ
  { pre = {}, keys = { "f", "h", "n" }, romaji = "gwo" },   -- ぐぉ
  { pre = {}, keys = { "f", "h", "." }, romaji = "guxwa" }, -- ぐゎ
  { pre = {}, keys = { "v", "l", "j" }, romaji = "tsa" },   -- つぁ

  -- 文学标点扩展和弦（J+K 前置 + 左手键，严格对齐官方 v16；保留 j+k+e = でぃ 零冲突）
  { pre = { "j", "k" }, keys = { "d" }, commit = "？" },
  { pre = { "j", "k" }, keys = { "c" }, commit = "！" },
  { pre = { "j", "k" }, keys = { "t" }, commit = "・" },
  { pre = { "j", "k" }, keys = { "a" }, commit = "……" },
  { pre = { "j", "k" }, keys = { "z" }, commit = "――" },
  { pre = { "j", "k" }, keys = { "w" }, commit = "／" },
  { pre = { "j", "k" }, keys = { "f" }, commit = "「" },
  { pre = { "j", "k" }, keys = { "v" }, commit = "」" },
  { pre = { "j", "k" }, keys = { "s" }, commit = "『" },
  { pre = { "j", "k" }, keys = { "x" }, commit = "』" },
  { pre = { "j", "k" }, keys = { "g" }, commit = "（" },
  { pre = { "j", "k" }, keys = { "b" }, commit = "）" },
}

local function make_sig(list)
  local seen, copy = {}, {}
  for i = 1, #list do
    local k = list[i]
    if not seen[k] then
      seen[k] = true
      copy[#copy + 1] = k
    end
  end
  table.sort(copy)
  return table.concat(copy, "\0")
end

local function compile_table(dic)
  local single_map, shift_map, chord2_map, chord3_map, pair3_prefix, jk_map = {}, {}, {}, {}, {}, {}
  for i = 1, #dic do
    local e = dic[i]
    local pre_len = #e.pre
    local key_len = #e.keys
    if pre_len == 0 then
      if key_len == 1 then
        single_map[e.keys[1]] = e
      elseif key_len == 2 then
        chord2_map[make_sig(e.keys)] = e
      elseif key_len == 3 then
        chord3_map[make_sig(e.keys)] = e
        local a, b, c = e.keys[1], e.keys[2], e.keys[3]
        pair3_prefix[make_sig({ a, b })] = true
        pair3_prefix[make_sig({ a, c })] = true
        pair3_prefix[make_sig({ b, c })] = true
      end
    elseif pre_len == 1 and e.pre[1] == " " and key_len == 1 then
      shift_map[e.keys[1]] = e
    elseif pre_len == 2 and ((e.pre[1] == "j" and e.pre[2] == "k") or (e.pre[1] == "k" and e.pre[2] == "j")) and key_len == 1 then
      jk_map[e.keys[1]] = e
    end
  end
  return {
    single_map = single_map,
    shift_map = shift_map,
    chord2_map = chord2_map,
    chord3_map = chord3_map,
    pair3_prefix = pair3_prefix,
    jk_map = jk_map,
  }
end

local TBL_SA = compile_table(NGDIC_SA)
local TBL_V16 = compile_table(NGDIC_V16)

-- ===== 零延迟「瞬发并击 v3」状态机参数 =====
-- 原理：所有假名单键 KeyDown 0ms 立刻上屏/入码；若在并击时间窗内按下第 2/3 键（且同时按住），
--       立刻以 ctx:pop_input + ctx:push_input 无感升级为和弦结果；彻底消灭等松手延迟与 43 组高频滚键卡顿！
local CHORD_MS = 72       -- 2 键并击最大按下时差 (ms)：超过即判为高速顺序滚键，防误成弦
local CHORD3_MS = 125     -- 3 键并击最大总跨度 (ms)
local REV_SPACE_MS = 65   -- 双向 Space/Shift 容错窗 (ms)：键早于 Space/Shift 65ms 内落地仍自动升层
local JK_PUNCT_MS = 650   -- j+k 同时按住后，敲左手文学标点的宽容窗口 (ms)
local SPACE_TAP_MAX = 380 -- 单独按住 Space 超过 380ms 视为犹豫取消，松手不误确认
local SHIFT_TAP_MAX = 280 -- 单独轻点 Shift <= 280ms 才切中/英文，与 Shift+键(SandS) 零冲突

local CONT_MOD_SET = { j = true, f = true, m = true, v = true, q = true }

local function now_ms()
  if rime_api and rime_api.get_time_ms then
    return rime_api.get_time_ms()
  end
  return math.floor(os.clock() * 1000)
end

local function sig2(a, b)
  if a < b then return a .. "\0" .. b end
  return b .. "\0" .. a
end

local function sig3(a, b, c)
  if a > b then a, b = b, a end
  if b > c then b, c = c, b end
  if a > b then a, b = b, a end
  return a .. "\0" .. b .. "\0" .. c
end

local function ensure_state(env)
  if not env.ng_init then
    env.ng_init = true
    env.pressed = {}       -- key -> down_ms
    env.chord = nil        -- 当前活跃的瞬发和弦窗口
    env.active_mod = nil   -- 连续シフト已激活的修饰键 ("j"/"f"/"m"/"v"/"q"/"jk")
    env.undo_stack = {}    -- 原子退格栈 { before, after }
    env.space_down_ms = nil
    env.space_used = false
    env.shift_down_ms = nil
    env.shift_used = false
  end
end

local function clear_chord_state(env)
  env.pressed = {}
  env.chord = nil
  env.active_mod = nil
  env.space_down_ms = nil
  env.space_used = false
end

local function push_undo(env, before, after)
  local st = env.undo_stack
  while #st > 0 and #st[#st].after >= #after do st[#st] = nil end
  st[#st + 1] = { before = before, after = after }
end

local function trim_undo_to(env, before)
  local st = env.undo_stack
  local blen = #before
  while #st > 0 and #st[#st].after > blen do st[#st] = nil end
end

local function try_atomic_backspace(env, ctx)
  local st = env.undo_stack
  if not st or #st == 0 then return false end
  local inp = ctx.input or ""
  local top = st[#st]
  if top and top.after == inp then
    st[#st] = nil
    local pop_n = #inp - #top.before
    if pop_n > 0 then
      ctx:pop_input(pop_n)
    else
      ctx.input = top.before
    end
    return true
  end
  return false
end

local function undo_speculative(env, ctx, before, emitted)
  if not emitted or emitted == "" then return true end
  local inp = ctx.input or ""
  if inp == before .. emitted then
    ctx:pop_input(#emitted)
    trim_undo_to(env, before)
    return true
  end
  return false
end

local function exec_rule(env, ctx, a)
  if not a then return "" end
  if a.romaji then
    local before = ctx.input or ""
    if before == "" then env.undo_stack = {} end
    local after = before .. a.romaji
    push_undo(env, before, after)
    ctx:push_input(a.romaji)
    return a.romaji
  elseif a.commit then
    if ctx:is_composing() then ctx:commit() end
    env.undo_stack = {}
    env.engine:commit_text(a.commit)
    return ""
  elseif a.act == "space" then
    if ctx:is_composing() then
      ctx:confirm_current_selection()
    else
      env.engine:commit_text(ctx:get_option("full_shape") and "　" or " ")
    end
    return ""
  elseif a.act == "enter" then
    if ctx:is_composing() then
      ctx:commit()
      env.undo_stack = {}
    end
    return ""
  elseif a.act == "bs" then
    if ctx:is_composing() then
      if not try_atomic_backspace(env, ctx) then ctx:pop_input(1) end
    end
    return ""
  elseif a.act == "prev" or a.act == "next" then
    if ctx:has_menu() then
      local seg = ctx.composition:back()
      if seg and seg.menu then
        local cur = seg.selected_index or 0
        if a.act == "prev" and cur > 0 then
          seg.selected_index = cur - 1
          ctx:refresh_non_confirmed_composition()
        elseif a.act == "next" and seg.menu:get_candidate_at(cur + 1) then
          seg.selected_index = cur + 1
          ctx:refresh_non_confirmed_composition()
        end
      end
    end
    return ""
  end
  return ""
end

-- 如果此前按了 u（防误删暂缓退格），在非成弦场景下立刻补执行原子退格
local function flush_deferred_u(env, ctx)
  if env.chord and env.chord.kind == "deferred_u" then
    env.chord = nil
    exec_rule(env, ctx, { act = "bs" })
  end
end

local function all_chord_keys_held(env, chord)
  if not chord or not chord.keys then return false end
  for i = 1, #chord.keys do
    if not env.pressed[chord.keys[i]] then return false end
  end
  return true
end

local function key_in_list(list, k)
  for i = 1, #list do
    if list[i] == k then return true end
  end
  return false
end

-- 尝试把刚刚 0ms 瞬发的单键在 REV_SPACE_MS 内反序升级为 Space/Shift 双层假名
local function try_reverse_shift(env, ctx, tbl, t)
  local ch = env.chord
  if not ch or (ch.kind ~= "single" and ch.kind ~= "deferred_u") then return false end
  local k1 = ch.keys[1]
  if not env.pressed[k1] or (t - ch.first_ms) > REV_SPACE_MS then return false end
  local hit = tbl.shift_map[k1]
  if not hit then return false end
  if ch.emitted ~= "" then
    if not undo_speculative(env, ctx, ch.before, ch.emitted) then return false end
  end
  exec_rule(env, ctx, hit)
  env.chord = nil
  return true
end

local function ngpress(env, ctx, tbl, kc)
  if env.pressed[kc] then return end -- 拦截系统长按连发 repeat
  local t = now_ms()
  env.pressed[kc] = t

  -- 1. 按下 Space：先检查是否与刚落下的单键构成反序双向并击 (如 k+Space -> っ)
  if kc == " " then
    env.space_down_ms = t
    env.space_used = false
    if try_reverse_shift(env, ctx, tbl, t) then
      env.space_used = true
      return
    end
    flush_deferred_u(env, ctx)
    env.chord = nil
    return
  end

  -- 2. 按住 Space 期间按其他键：0ms 瞬发双层假名（支持按住 Space 连续シフト！）
  if env.pressed[" "] then
    local hit = tbl.shift_map[kc]
    if hit then
      env.space_used = true
      env.chord = nil
      exec_rule(env, ctx, hit)
      return
    end
  end

  -- 3. 已激活的 J+K 连续文学标点模式
  if env.active_mod == "jk" and env.pressed["j"] and env.pressed["k"] then
    local hit = tbl.jk_map[kc]
    if hit then
      env.chord = nil
      exec_rule(env, ctx, hit)
      return
    end
  end

  -- 4. 尝试将当前仍按住的瞬发和弦 0ms 升级为 2 键 / 3 键和弦
  local ch = env.chord
  if ch and all_chord_keys_held(env, ch) and not key_in_list(ch.keys, kc) then
    local dt = t - ch.first_ms

    -- 4a. J+K 已同按，第 3 键命中标点
    if ch.kind == "jk_pair" and dt <= JK_PUNCT_MS then
      local hit = tbl.jk_map[kc]
      if hit and undo_speculative(env, ctx, ch.before, ch.emitted) then
        exec_rule(env, ctx, hit)
        env.active_mod = "jk"
        env.chord = nil
        return
      end
    end

    -- 4b. Q 小書き前缀等待（按住 Q 不限时长，随时接母音 0ms 直出小假名）
    if ch.kind == "q_wait" then
      local hit = tbl.chord2_map[sig2("q", kc)]
      if hit then
        exec_rule(env, ctx, hit)
        env.active_mod = "q"
        env.chord = nil
        return
      end
    end

    -- 4c. 2 键 → 3 键升级（如 j+s -> j+s+o じょ，或 m+f -> m+f+d てぃ）
    if (ch.kind == "pair2" or ch.kind == "pair_split") and dt <= CHORD3_MS then
      local hit3 = tbl.chord3_map[sig3(ch.keys[1], ch.keys[2], kc)]
      if hit3 and undo_speculative(env, ctx, ch.before, ch.emitted) then
        local rom = exec_rule(env, ctx, hit3)
        env.chord = nil
        for _, m in ipairs({ ch.keys[1], ch.keys[2], kc }) do
          if CONT_MOD_SET[m] then env.active_mod = m; break end
        end
        return
      end
      -- 若为 pair_split 且第 2 键与当前键恰好成 2 键和弦（如 g→d+o ときょ），降级到 tail 继续匹配 2 键
      if ch.kind == "pair_split" and ch.tail and (t - ch.tail.ms) <= CHORD_MS then
        local hit2_tail = tbl.chord2_map[sig2(ch.tail.key, kc)]
        if hit2_tail and undo_speculative(env, ctx, ch.tail.before, ch.tail.emitted) then
          local rom = exec_rule(env, ctx, hit2_tail)
          if hit2_tail.act == "enter" or hit2_tail.commit then
            env.chord = nil
          else
            env.chord = {
              keys = { ch.tail.key, kc },
              first_ms = ch.tail.ms,
              before = ch.tail.before,
              emitted = rom,
              kind = "pair2",
            }
            if CONT_MOD_SET[ch.tail.key] then env.active_mod = ch.tail.key
            elseif CONT_MOD_SET[kc] then env.active_mod = kc end
          end
          return
        end
      end
    end

    -- 4d. 单键 → 2 键升级（含 u+s=しゃ、j+s=じ、d+o=きょ、m+v=Enter、j+k 标点前缀）
    if (ch.kind == "single" or ch.kind == "deferred_u") and dt <= CHORD_MS then
      local k1 = ch.keys[1]
      local s2 = sig2(k1, kc)
      local hit2 = tbl.chord2_map[s2]

      if hit2 then
        if ch.emitted ~= "" then
          if not undo_speculative(env, ctx, ch.before, ch.emitted) then
            env.chord = nil
            goto fresh_key
          end
        end
        local rom = exec_rule(env, ctx, hit2)
        if hit2.act == "enter" or hit2.commit then
          env.chord = nil
        else
          env.chord = {
            keys = { k1, kc },
            first_ms = ch.first_ms,
            before = ch.before,
            emitted = rom,
            kind = "pair2",
          }
          if CONT_MOD_SET[k1] then env.active_mod = k1
          elseif CONT_MOD_SET[kc] then env.active_mod = kc end
        end
        return
      end

      -- j+k 文学标点双键前缀：先 0ms 输出单打（滚键 あん 零延迟！），同时保留 3 键标点升级窗口
      if (k1 == "j" and kc == "k") or (k1 == "k" and kc == "j") then
        local s_rule = tbl.single_map[kc]
        local before_kc = ctx.input or ""
        local rom_kc = exec_rule(env, ctx, s_rule)
        env.chord = {
          keys = { k1, kc },
          first_ms = ch.first_ms,
          before = ch.before,
          emitted = ch.emitted .. rom_kc,
          kind = "jk_pair",
          tail = { key = kc, ms = t, before = before_kc, emitted = rom_kc },
        }
        return
      end

      -- 3 键前缀（如 g+i とう / f+d てい / m+f たて）：立刻 0ms 输出第 2 键，绝不卡住！
      -- 仅在 3 键同时按住且在 CHORD3_MS 内按下第 3 键时，才无感升级成 3 键外来音/拗音！
      if tbl.pair3_prefix[s2] and ch.kind ~= "deferred_u" and kc ~= "u" and kc ~= "q" then
        local s_rule = tbl.single_map[kc]
        if s_rule and s_rule.romaji then
          local before_kc = ctx.input or ""
          local rom_kc = exec_rule(env, ctx, s_rule)
          env.chord = {
            keys = { k1, kc },
            first_ms = ch.first_ms,
            before = ch.before,
            emitted = ch.emitted .. rom_kc,
            kind = "pair_split",
            tail = { key = kc, ms = t, before = before_kc, emitted = rom_kc },
          }
          return
        end
      end
    end
  end

  ::fresh_key::
  -- 5. 连续シフト：按住已激活的修饰键 (j/f/m/v/q) 连续敲击多拍（无时间窗限制）
  local mod = env.active_mod
  if mod and mod ~= "jk" and env.pressed[mod] and kc ~= mod then
    local hit2 = tbl.chord2_map[sig2(mod, kc)]
    if hit2 then
      flush_deferred_u(env, ctx)
      local before_now = ctx.input or ""
      local rom = exec_rule(env, ctx, hit2)
      if hit2.act == "enter" or hit2.commit then
        env.chord = nil
      else
        env.chord = {
          keys = { mod, kc },
          first_ms = t,
          before = before_now,
          emitted = rom,
          kind = "pair2",
        }
      end
      return
    end
  end

  -- 6. 全新单键：0ms 立刻出假名！（u 暂缓防误删，q 纯前缀不输出）
  flush_deferred_u(env, ctx)
  env.chord = nil

  if kc == "q" then
    env.chord = { keys = { "q" }, first_ms = t, before = ctx.input or "", emitted = "", kind = "q_wait" }
    return
  end

  local s_rule = tbl.single_map[kc]
  if not s_rule then return end
  if s_rule.act == "bs" then
    env.chord = { keys = { kc }, first_ms = t, before = ctx.input or "", emitted = "", kind = "deferred_u" }
    return
  end
  if s_rule.act == "prev" or s_rule.act == "next" then
    exec_rule(env, ctx, s_rule)
    return
  end
  if s_rule.romaji then
    local before_now = ctx.input or ""
    local rom = exec_rule(env, ctx, s_rule)
    env.chord = { keys = { kc }, first_ms = t, before = before_now, emitted = rom, kind = "single" }
  end
end

local function ngrelease(env, ctx, tbl, kc)
  local down_t = env.pressed[kc]
  if not down_t then return end
  env.pressed[kc] = nil

  if env.active_mod == kc then env.active_mod = nil end
  if env.active_mod == "jk" and (kc == "j" or kc == "k") then env.active_mod = nil end

  -- Space 松手：仅在未被双层消费且未超长按取消阈值时，触发确认 / 空格
  if kc == " " then
    local held = now_ms() - (env.space_down_ms or down_t)
    if not env.space_used and held <= SPACE_TAP_MAX then
      exec_rule(env, ctx, { act = "space" })
    end
    env.space_used = false
    env.space_down_ms = nil
    return
  end

  local ch = env.chord
  if ch and key_in_list(ch.keys, kc) then
    if ch.kind == "deferred_u" and kc == "u" then
      env.chord = nil
      exec_rule(env, ctx, { act = "bs" })
    elseif (ch.kind == "pair_split" or ch.kind == "jk_pair") and ch.keys[1] == kc and ch.tail and env.pressed[ch.tail.key] then
      -- 第 1 键松开后，保留第 2 键作为新 single 窗口（支持 g→d+o 丝滑衔接）
      env.chord = {
        keys = { ch.tail.key },
        first_ms = ch.tail.ms,
        before = ch.tail.before,
        emitted = ch.tail.emitted,
        kind = "single",
      }
    else
      env.chord = nil
    end
  end
end

local function toggle_opt(ctx, name)
  ctx:set_option(name, not ctx:get_option(name))
  ctx:refresh_non_confirmed_composition()
end

-- 三态循环：青简退火B (jp_ng_sa) → 官方v16 (jp_ng_v16) → 罗马字 (jp_ng_romaji)
local function cycle_ng_mode(ctx)
  if ctx:get_option("jp_ng_sa") then
    ctx:set_option("jp_ng_sa", false)
    ctx:set_option("jp_ng_v16", true)
    ctx:set_option("jp_ng_romaji", false)
  elseif ctx:get_option("jp_ng_v16") then
    ctx:set_option("jp_ng_sa", false)
    ctx:set_option("jp_ng_v16", false)
    ctx:set_option("jp_ng_romaji", true)
  else
    ctx:set_option("jp_ng_sa", true)
    ctx:set_option("jp_ng_v16", false)
    ctx:set_option("jp_ng_romaji", false)
  end
  ctx:refresh_non_confirmed_composition()
end

local function active_table(ctx)
  if ctx:get_option("jp_ng_romaji") then return nil end
  if ctx:get_option("jp_ng_v16") then return TBL_V16 end
  return TBL_SA
end

local function key_to_char(key)
  local kc = key.keycode
  if kc == 0x20 then return " " end
  if kc >= 0x21 and kc <= 0x7e then return string.char(kc) end
  return nil
end

function M.func(key, env)
  ensure_state(env)
  local ctx = env.engine.context
  local repr = key:repr()
  local kc = key.keycode

  -- 0. 单独接管 Shift_L / Shift_R：
  --    ・Shift + 任意键（含 Left Shift + k = っ）：零延迟 SandS，松开 Shift 绝不误切英文/误上屏！
  --    ・反序 键 + Shift（65ms 内同时按住）：同样自动升层成双层假名！
  --    ・单独轻点 Shift（<=280ms 未按其他键）：照常切换 日/英（ascii_mode，保留原习惯）！
  if kc == 0xffe1 or kc == 0xffe2 then
    local tbl_s = active_table(ctx)
    if key:release() then
      local down_t = env.shift_down_ms
      local used = env.shift_used
      env.shift_down_ms = nil
      env.shift_used = false
      if not used and down_t and (now_ms() - down_t) <= SHIFT_TAP_MAX and not key:ctrl() and not key:alt() and not key:super() then
        clear_chord_state(env)
        if ctx:is_composing() and not ctx:get_option("ascii_mode") then
          ctx:commit()
          env.undo_stack = {}
        end
        ctx:set_option("ascii_mode", not ctx:get_option("ascii_mode"))
      end
      return kNoop
    else
      if not env.shift_down_ms then
        local t = now_ms()
        env.shift_down_ms = t
        env.shift_used = false
        if tbl_s and not ctx:get_option("ascii_mode") then
          if try_reverse_shift(env, ctx, tbl_s, t) then
            env.shift_used = true
          end
        end
      end
      return kNoop
    end
  end

  -- 任何非 Shift 键按下时，若 Shift 正在按住，立即标记 shift_used = true（防止松 Shift 误切英文）
  if not key:release() and (env.shift_down_ms or key:shift()) then
    env.shift_used = true
  end

  -- 1. 专属快捷键
  if not key:release() and key:ctrl() and not key:alt() and not key:super() then
    if key:shift() and (kc == 78 or kc == 110) then -- Ctrl+Shift+N: 青简退火B → 官方v16 → 罗马字
      clear_chord_state(env)
      cycle_ng_mode(ctx)
      return kAccepted
    end
    if ctx:is_composing() and not key:shift() then
      if kc == 79 or kc == 111 then
        toggle_opt(ctx, "qj_jp_kyuji")
        return kAccepted
      elseif kc == 74 or kc == 106 then
        toggle_opt(ctx, "qj_jp_hint")
        return kAccepted
      end
    end
    clear_chord_state(env)
    return kNoop
  end

  if key:ctrl() or key:alt() or key:super() then
    if not key:release() then clear_chord_state(env) end
    return kNoop
  end

  -- 2. 英文模式 / 罗马字模式：完全旁路
  local tbl = active_table(ctx)
  if ctx:get_option("ascii_mode") or not tbl then
    if not key:release() then clear_chord_state(env) end
    return kNoop
  end

  local inp = ctx.input or ""
  if inp == "" then env.undo_stack = {} end

  -- 3. 反引号青简直出模式或分号青简形码消歧区：透传标准 QWERTY 字母
  if inp:sub(1, 1) == "`" or inp:find(";", 1, true) then
    if not key:release() then clear_chord_state(env) end
    return kNoop
  end

  -- 4. 物理 BackSpace 键
  if repr == "BackSpace" or kc == 0xff08 then
    if key:release() then return kNoop end
    clear_chord_state(env)
    if ctx:is_composing() and try_atomic_backspace(env, ctx) then
      return kAccepted
    end
    return kNoop
  end

  -- 5. Escape 键
  if repr == "Escape" or kc == 0xff1b then
    clear_chord_state(env)
    env.undo_stack = {}
    return kNoop
  end

  -- 6. 单引号 ' 进入 ; 青简形码消歧区
  if kc == 0x27 and not key:shift() then
    if key:release() then return kNoop end
    flush_deferred_u(env, ctx)
    clear_chord_state(env)
    if ctx:is_composing() then
      ctx:push_input(";")
      return kAccepted
    end
    return kNoop
  end

  -- 7. 反引号 ` 透传进入青简直出
  if kc == 0x60 and not key:shift() then
    if key:release() then return kNoop end
    flush_deferred_u(env, ctx)
    clear_chord_state(env)
    return kNoop
  end

  local ch = key_to_char(key)

  -- 8. Shift+键 (SandS 0ms 瞬发，跨手 Left Shift + k = っ 绝佳替补！)
  local shift_base = ch and (SHIFT_BASE[ch] or (key:shift() and tbl.shift_map[ch] and ch)) or nil
  if shift_base then
    if key:release() then
      if env.pressed[shift_base] then ngrelease(env, ctx, tbl, shift_base) end
      return kAccepted
    end
    env.shift_used = true
    flush_deferred_u(env, ctx)
    env.chord = nil
    local hit = tbl.shift_map[shift_base]
    if hit then exec_rule(env, ctx, hit) end
    return kAccepted
  end

  -- 9. 薙刀式 30 键 + Space 零延迟瞬发并击核心
  if ch and MASK_SET[ch] then
    if key:release() then
      ngrelease(env, ctx, tbl, ch)
    else
      ngpress(env, ctx, tbl, ch)
    end
    return kAccepted
  end

  -- 10. 其余控制键
  if not key:release() then
    flush_deferred_u(env, ctx)
    clear_chord_state(env)
  end
  return kNoop
end

return M
