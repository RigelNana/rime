-- 青简日语 v2.0 · 青简双码(和鸣+明宇)形码消歧 + 反查日语读音 + JIS 新旧字体滤镜
local M = {}

local SHIN_TO_KYU = {
  ["亜"]="亞",["悪"]="惡",["圧"]="壓",["囲"]="圍",["医"]="醫",["為"]="爲",["壱"]="壹",["逸"]="逸",
  ["隠"]="隱",["栄"]="榮",["営"]="營",["衛"]="衞",["駅"]="驛",["謁"]="謁",["円"]="圓",["塩"]="鹽",
  ["縁"]="緣",["艶"]="艷",["応"]="應",["欧"]="歐",["殴"]="毆",["桜"]="櫻",["奥"]="奧",["横"]="橫",
  ["温"]="溫",["穏"]="穩",["仮"]="假",["価"]="價",["禍"]="禍",["画"]="畫",["会"]="會",["回"]="囘",
  ["壊"]="壞",["懐"]="懷",["絵"]="繪",["慨"]="槪",["概"]="槪",["拡"]="擴",["殻"]="殼",["覚"]="覺",
  ["学"]="學",["岳"]="嶽",["楽"]="樂",["喝"]="喝",["渇"]="渴",["褐"]="褐",["缶"]="罐",["巻"]="卷",
  ["陥"]="陷",["勧"]="勸",["寛"]="寬",["漢"]="漢",["関"]="關",["歓"]="歡",["観"]="觀",["気"]="氣",
  ["祈"]="祈",["既"]="旣",["帰"]="歸",["亀"]="龜",["偽"]="僞",["戯"]="戲",["犠"]="犧",["旧"]="舊",
  ["拠"]="據",["挙"]="舉",["虚"]="虛",["峡"]="峽",["挟"]="挾",["狭"]="狹",["郷"]="鄕",["響"]="響",
  ["暁"]="曉",["勤"]="勤",["謹"]="謹",["区"]="區",["駆"]="驅",["勲"]="勳",["薫"]="薰",["径"]="徑",
  ["茎"]="莖",["恵"]="惠",["掲"]="揭",["渓"]="溪",["経"]="經",["蛍"]="螢",["軽"]="輕",["継"]="繼",
  ["鶏"]="鷄",["芸"]="藝",["撃"]="擊",["欠"]="缺",["研"]="硏",["県"]="縣",["倹"]="儉",["剣"]="劍",
  ["険"]="險",["圏"]="圈",["検"]="檢",["権"]="權",["献"]="獻",["顕"]="顯",["験"]="驗",["厳"]="嚴",
  ["広"]="廣",["効"]="效",["恒"]="恆",["黄"]="黃",["鉱"]="鑛",["号"]="號",["国"]="國",["黒"]="黑",
  ["穀"]="穀",["砕"]="碎",["済"]="濟",["斎"]="齋",["剤"]="劑",["殺"]="殺",["雑"]="雜",["参"]="參",
  ["桟"]="棧",["蚕"]="蠶",["惨"]="慘",["賛"]="贊",["残"]="殘",["糸"]="絲",["祉"]="祉",["視"]="視",
  ["歯"]="齒",["児"]="兒",["辞"]="辭",["湿"]="濕",["実"]="實",["写"]="寫",["社"]="社",["者"]="者",
  ["煮"]="煮",["釈"]="釋",["寿"]="壽",["収"]="收",["臭"]="臭",["従"]="從",["渋"]="澁",["獣"]="獸",
  ["縦"]="縱",["祝"]="祝",["粛"]="肅",["処"]="處",["暑"]="暑",["署"]="署",["緒"]="緖",["諸"]="諸",
  ["叙"]="敍",["将"]="將",["称"]="稱",["焼"]="燒",["証"]="證",["奨"]="獎",["条"]="條",["状"]="狀",
  ["乗"]="乘",["浄"]="淨",["剰"]="剩",["畳"]="疊",["嬢"]="孃",["譲"]="讓",["醸"]="釀",["嘱"]="囑",
  ["触"]="觸",["寝"]="寢",["慎"]="愼",["真"]="眞",["尽"]="盡",["図"]="圖",["粋"]="粹",["酔"]="醉",
  ["穂"]="穗",["随"]="隨",["髄"]="髓",["枢"]="樞",["数"]="數",["瀬"]="瀨",["声"]="聲",["斉"]="齊",
  ["静"]="靜",["窃"]="竊",["摂"]="攝",["節"]="節",["専"]="專",["浅"]="淺",["戦"]="戰",["践"]="踐",
  ["銭"]="錢",["潜"]="潛",["繊"]="纖",["禅"]="禪",["祖"]="祖",["双"]="雙",["壮"]="壯",["争"]="爭",
  ["荘"]="莊",["捜"]="搜",["挿"]="插",["巣"]="巢",["曽"]="曾",["痩"]="瘦",["装"]="裝",["僧"]="僧",
  ["層"]="層",["総"]="總",["騒"]="騷",["増"]="增",["憎"]="憎",["蔵"]="藏",["贈"]="贈",["臓"]="臟",
  ["即"]="卽",["属"]="屬",["続"]="續",["堕"]="墮",["対"]="對",["体"]="體",["帯"]="帶",["滞"]="滯",
  ["台"]="臺",["滝"]="瀧",["択"]="擇",["沢"]="澤",["単"]="單",["担"]="擔",["胆"]="膽",["団"]="團",
  ["弾"]="彈",["断"]="斷",["痴"]="癡",["遅"]="遲",["昼"]="晝",["虫"]="蟲",["鋳"]="鑄",["著"]="著",
  ["庁"]="廳",["徴"]="徵",["聴"]="聽",["懲"]="懲",["勅"]="敕",["鎮"]="鎭",["塚"]="塚",["逓"]="遞",
  ["鉄"]="鐵",["転"]="轉",["点"]="點",["伝"]="傳",["都"]="都",["党"]="黨",["盗"]="盜",["灯"]="燈",
  ["当"]="當",["闘"]="鬪",["徳"]="德",["独"]="獨",["読"]="讀",["突"]="突",["届"]="屆",["難"]="難",
  ["弐"]="貳",["悩"]="惱",["脳"]="腦",["覇"]="霸",["廃"]="廢",["拝"]="拜",["売"]="賣",["梅"]="梅",
  ["麦"]="麥",["発"]="發",["髪"]="髮",["抜"]="拔",["繁"]="繁",["晩"]="晚",["蛮"]="蠻",["卑"]="卑",
  ["秘"]="祕",["碑"]="碑",["浜"]="濱",["賓"]="賓",["頻"]="頻",["敏"]="敏",["瓶"]="甁",["侮"]="侮",
  ["福"]="福",["払"]="拂",["仏"]="佛",["併"]="倂",["並"]="竝",["塀"]="塀",["辺"]="邊",["変"]="變",
  ["勉"]="勉",["歩"]="步",["宝"]="寶",["豊"]="豐",["褒"]="襃",["墨"]="墨",["没"]="沒",["翻"]="飜",
  ["毎"]="每",["万"]="萬",["満"]="滿",["免"]="免",["黙"]="默",["餅"]="餠",["戻"]="戾",["弥"]="彌",
  ["薬"]="藥",["訳"]="譯",["予"]="豫",["余"]="餘",["与"]="與",["誉"]="譽",["揺"]="搖",["様"]="樣",
  ["謡"]="謠",["来"]="來",["頼"]="賴",["乱"]="亂",["欄"]="欄",["覧"]="覽",["略"]="畧",["隆"]="隆",
  ["竜"]="龍",["虜"]="虜",["両"]="兩",["猟"]="獵",["緑"]="綠",["涙"]="淚",["塁"]="壘",["類"]="類",
  ["励"]="勵",["礼"]="禮",["隷"]="隸",["霊"]="靈",["齢"]="齡",["暦"]="曆",["歴"]="歷",["恋"]="戀",
  ["練"]="練",["錬"]="鍊",["炉"]="爐",["労"]="勞",["郎"]="郞",["朗"]="朗",["廊"]="廊",["楼"]="樓",
  ["録"]="錄",["湾"]="灣",["渉"]="涉",["弁"]="辯",
}

local function to_kyujitai(text)
  local out = {}
  local changed = false
  for _, cp in utf8.codes(text) do
    local ch = utf8.char(cp)
    local rep = SHIN_TO_KYU[ch]
    if rep then
      out[#out + 1] = rep
      changed = true
    else
      out[#out + 1] = ch
    end
  end
  return changed and table.concat(out) or text
end

local function is_kanji(cp)
  return (cp >= 0x4E00 and cp <= 0x9FFF)
    or (cp >= 0x3400 and cp <= 0x4DBF)
    or (cp >= 0xF900 and cp <= 0xFAFF)
    or (cp >= 0x20000 and cp <= 0x3347F)
    or cp == 0x3005
end

-- 同时获取单字的「和鸣繁(h)」与「明宇简(m)」4 码（带缓存，零 GC）
local function get_qj_pair(env, ch)
  local hit = env.code_cache[ch]
  if hit ~= nil then return hit or nil end
  if not env.cf_db then
    env.cf_db = ReverseDb("build/qj_cf.reverse.bin")
  end
  local raw = env.cf_db and env.cf_db:lookup(ch) or ""
  if raw == "" then
    env.code_cache[ch] = false
    return nil
  end
  local parts = {}
  local pos = 1
  while true do
    local s = raw:find("|", pos, true)
    if not s then
      parts[#parts + 1] = raw:sub(pos)
      break
    end
    parts[#parts + 1] = raw:sub(pos, s - 1)
    pos = s + 1
  end
  local mcode = parts[2]
  local hcode = (parts[4] and parts[4] ~= "") and parts[4] or mcode
  if hcode and #hcode >= 2 then
    local pair = { h = hcode, m = (mcode and #mcode >= 2) and mcode or hcode }
    env.code_cache[ch] = pair
    return pair
  end
  env.code_cache[ch] = false
  return nil
end

-- 反查单字的日语假名读音（用于 ` 青简直出模式）
local function get_jp_yomi(env, ch)
  local hit = env.yomi_cache[ch]
  if hit ~= nil then return hit or nil end
  if not env.yomi_db then
    env.yomi_db = ReverseDb("build/qj_jp_yomi.reverse.bin")
  end
  local raw = env.yomi_db and env.yomi_db:lookup(ch) or ""
  if raw ~= "" then
    env.yomi_cache[ch] = raw
    return raw
  end
  env.yomi_cache[ch] = false
  return nil
end

-- 提取候选文本中全部汉字的和鸣码列表 hcodes 与明宇码列表 mcodes
local function extract_kanji_codes(env, text)
  local hcodes, mcodes = {}, {}
  local last_h, last_m = nil, nil
  for _, cp in utf8.codes(text) do
    if cp == 0x3005 and last_h then
      hcodes[#hcodes + 1] = last_h
      mcodes[#mcodes + 1] = last_m
    elseif is_kanji(cp) then
      local pair = get_qj_pair(env, utf8.char(cp))
      if pair then
        hcodes[#hcodes + 1] = pair.h
        mcodes[#mcodes + 1] = pair.m
        last_h, last_m = pair.h, pair.m
      end
    end
  end
  return hcodes, mcodes
end

-- 单套青简码（和鸣或明宇）匹配打分：1=精准首位，2=次级匹配，nil=不匹配
local function match_single(codes, aux)
  local n = #codes
  if n == 0 then return nil end
  local alen = #aux
  local c1 = codes[1]

  if alen == 1 then
    if c1:sub(1, 1) == aux then return 1 end
    for i = 2, n do
      if codes[i]:sub(1, 1) == aux then return 2 end
    end
    return nil
  end

  if alen == 2 then
    -- 2字及以上汉字词：优先「字1首码 + 字2首码」（如 考証=pd, 高尚=eq, 交渉=mv, 関心=au/lu）
    if n >= 2 and (c1:sub(1, 1) .. codes[2]:sub(1, 1)) == aux then return 1 end
    -- 单汉字词精确前2码（如 橋=et, 箸=wp, 端=md）；多字词首字前2码归次级
    if c1:sub(1, 2) == aux then return n == 1 and 1 or 2 end
    -- 次字前2码或任意相邻两字首码（便于首字相同的词直接按第二字精筛，如 修正/修整）
    for i = 2, n do
      if codes[i]:sub(1, 2) == aux then return 2 end
      if (codes[i - 1]:sub(1, 1) .. codes[i]:sub(1, 1)) == aux then return 2 end
    end
    return nil
  end

  -- 3~4 位：单字全码 / 青简标准词组编码（2字:2+2, 3字:1+1+2, 4+字:1+1+1+末1）/ 双字1+2追筛
  if c1:sub(1, alen) == aux then return 1 end
  if n == 2 then
    local w4 = c1:sub(1, 2) .. codes[2]:sub(1, 2)
    if w4:sub(1, alen) == aux then return 1 end
    local w12 = c1:sub(1, 1) .. codes[2]:sub(1, 2)
    if alen == 3 and w12 == aux then return 2 end
  elseif n == 3 then
    local w4 = c1:sub(1, 1) .. codes[2]:sub(1, 1) .. codes[3]:sub(1, 2)
    if w4:sub(1, alen) == aux then return 1 end
  elseif n >= 4 then
    local w4 = c1:sub(1, 1) .. codes[2]:sub(1, 1) .. codes[3]:sub(1, 1) .. codes[n]:sub(1, 1)
    if w4:sub(1, alen) == aux then return 1 end
  end
  return nil
end

-- 双码联合匹配（和鸣与明宇精准命中同为第 1 梯队，保留 Mozc 词频排序，避免低频词压过高频词！）
-- 返回 1=精准命中(和鸣或明宇), 2=次级匹配, nil=不匹配
local function match_dual(hcodes, mcodes, aux)
  local rh = match_single(hcodes, aux)
  local rm = match_single(mcodes, aux)
  if rh == 1 or rm == 1 then return 1 end
  if rh == 2 or rm == 2 then return 2 end
  return nil
end

local function build_tag(codes)
  local n = #codes
  if n == 0 then return nil end
  if n == 1 then return codes[1]:sub(1, 2) end
  local s = {}
  local lim = n <= 4 and n or 4
  for i = 1, lim do s[i] = codes[i]:sub(1, 1) end
  return table.concat(s)
end

-- 生成简明提示（若和鸣与明宇提示不同，紧凑显示如 au/lu，零心智负担）
local function build_hint(hcodes, mcodes)
  local ht = build_tag(hcodes)
  if not ht then return nil end
  local mt = build_tag(mcodes)
  if mt and mt ~= ht then
    return ht .. "/" .. mt
  end
  return ht
end

function M.init(env)
  env.cf_db = nil
  env.yomi_db = nil
  env.code_cache = {}
  env.yomi_cache = {}
end

function M.func(input, env)
  local ctx = env.engine.context
  local full_inp = ctx.input or ""
  local is_direct = full_inp:sub(1, 1) == "`"
  local use_kyuji = ctx:get_option("qj_jp_kyuji")
  local show_hint = ctx:get_option("qj_jp_hint")

  -- 情形 0：反引号 ` 青简直出模式（同时支持和鸣+明宇，并附带日语汉字音训读反查！）
  if is_direct then
    for cand in input:iter() do
      local yomi = get_jp_yomi(env, cand.text)
      if yomi then
        local cmt = cand.comment or ""
        local next_cmt = cmt ~= "" and (cmt .. " 〔" .. yomi .. "〕") or ("〔" .. yomi .. "〕")
        local nc = Candidate(cand.type, cand.start, cand._end, cand.text, next_cmt)
        nc.quality = cand.quality
        yield(nc)
      else
        yield(cand)
      end
    end
    return
  end

  local aux = nil
  local full_len = #full_inp
  local semi = full_inp:find(";", 1, true)
  if semi and semi > 1 then
    aux = full_inp:sub(semi + 1):lower()
  end

  local function format_cand(cand, extra_hint, extend_end, aux_str)
    local text = use_kyuji and to_kyujitai(cand.text) or cand.text
    local comment = cand.comment or ""
    if extra_hint and extra_hint ~= "" then
      comment = comment ~= "" and (comment .. " [" .. extra_hint .. "]") or ("[" .. extra_hint .. "]")
    end
    if extend_end or text ~= cand.text or comment ~= (cand.comment or "") then
      local end_pos = extend_end and full_len or cand._end
      local nc = Candidate(cand.type, cand.start, end_pos, text, comment)
      nc.quality = cand.quality
      if extend_end and aux_str ~= nil then
        local base_pre = cand.preedit or ""
        nc.preedit = base_pre .. "〔形:" .. aux_str .. "〕"
      end
      return nc
    end
    return cand
  end

  -- 情形 A：无 `;` 尾码，流式透传（按需旧字体 & 形码提示）
  if aux == nil then
    for cand in input:iter() do
      local hint = nil
      if show_hint then
        local target_text = use_kyuji and to_kyujitai(cand.text) or cand.text
        local hc, mc = extract_kanji_codes(env, target_text)
        hint = build_hint(hc, mc)
      end
      yield(format_cand(cand, hint, false, nil))
    end
    return
  end

  -- 情形 B：刚按分号尚未输形码：即时展开候选的青简双码提示 [和鸣/明宇]
  if aux == "" then
    for cand in input:iter() do
      local target_text = use_kyuji and to_kyujitai(cand.text) or cand.text
      local hc, mc = extract_kanji_codes(env, target_text)
      yield(format_cand(cand, build_hint(hc, mc), true, ""))
    end
    return
  end

  -- 情形 C：分号 + 1~4 位青简形码：400 候选深度扫描，和鸣/明宇双码同级精准筛出（保留 Mozc 词频序）！
  local t1, t2, fallback = {}, {}, {}
  local seen = 0
  local MAX_SCAN = 400
  for cand in input:iter() do
    seen = seen + 1
    local target_text = use_kyuji and to_kyujitai(cand.text) or cand.text
    local hc, mc = extract_kanji_codes(env, target_text)
    local rk = match_dual(hc, mc, aux)
    if rk == 1 then
      t1[#t1 + 1] = format_cand(cand, build_hint(hc, mc), true, aux)
    elseif rk == 2 then
      t2[#t2 + 1] = format_cand(cand, build_hint(hc, mc), true, aux)
    elseif #fallback < 6 then
      fallback[#fallback + 1] = format_cand(cand, "无匹配:" .. aux, false, nil)
    end
    if seen >= MAX_SCAN and (#t1 >= 9 or (#t1 + #t2) >= 18) then
      break
    end
  end

  if #t1 > 0 or #t2 > 0 then
    for i = 1, #t1 do yield(t1[i]) end
    for i = 1, #t2 do yield(t2[i]) end
  else
    for i = 1, #fallback do yield(fallback[i]) end
  end
end

function M.fini(env)
  env.cf_db = nil
  env.yomi_db = nil
  env.code_cache = {}
  env.yomi_cache = {}
end

return M
