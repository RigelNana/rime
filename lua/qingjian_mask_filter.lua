-- 青简输入法 · 极速实时遮罩过滤器（基于原生 mmap ReverseDb，零 Lua 大表 GC 开销）
-- 1. 字集三档循环 (Ctrl+H / F4)：
--    - qj_cs_core  (常用，默认)：虎码/蓝三同款 core2022 9,762 字（完整含通规 8,105；和鸣繁额外含 1,110 核心繁 = 10,872 字）
--    - qj_cs_basic (基本区)：CJK 基本区 U+4E00..U+9FFF + core2022（约 21,500 字，含全 GBK 与基本区古籍繁简）
--    - qj_cs_all   (全字集)：放行全部 103,404 字（Unicode 18.0 全 CJK 含兼容/兼补）
-- 2. dz_ci (字词混输 / 纯单字)：合入本滤镜一次遍历完成，省去重复 Lua 协程开销
-- 3. qj_jc_off / qj_jc_keep / qj_jc_bcq (Ctrl+Shift+C)：简词关 / 简词出全 / 简词不出全（默认，抑制简词4码全码，解放四码撞车词）
-- 4. qj_cjbcq / qj_cjrf / qj_full_keep：出简不出全 / 出简让全 / 简全共存
-- 5. qj_comp_off / qj_comp_empty / qj_comp_all (Ctrl+Shift+K)：补全关（默认，不显示补全候选）/ 空码补全（空码时浮窗提示下一码）/ 全程提示
-- 6. qj_dup_all (限3重 / 不限重，Ctrl+Shift+L)：默认不限重；切至限3重时最多显示 3 个精准候选（空格 / ; / ' 盲选直达，不截断空码补全与反查）
-- 7. 真死码提示：当无精准候选且无后续可补全编码时，在行内编码旁提示〔空码〕（不生成假候选，不触发误上屏）
local M = {}

local COMP_BUF_LIMIT = 48

-- 消解 librime TableTranslation 按字母分批 (约16条/批) 导致的后半字母高频词沉底问题：
-- 仅当原始补全 > 15 条且检测到严格递增的字母分界点时做分块交错，小词组保持原生词频序。
local function reorder_completions(buf, raw_seen)
  local n = #buf
  if raw_seen <= 15 or n <= 6 then
    return buf
  end
  local ch = {}
  for i = 1, n do
    local s = (buf[i].comment or ""):match("~([a-z])")
    ch[i] = s and s:byte(1) or 0
  end
  local pmax = {}
  local cur_max = 0
  for i = 1, n do
    if ch[i] > cur_max then cur_max = ch[i] end
    pmax[i] = cur_max
  end
  local smin = {}
  local cur_min = 255
  for i = n, 1, -1 do
    local v = ch[i] > 0 and ch[i] or 255
    if v < cur_min then cur_min = v end
    smin[i] = cur_min
  end
  local splits = { 0 }
  for i = 4, n - 3 do
    if pmax[i] > 0 and smin[i + 1] < 255 and pmax[i] < smin[i + 1] then
      splits[#splits + 1] = i
    end
  end
  if #splits == 1 then
    return buf
  end
  splits[#splits + 1] = n
  local groups = {}
  local max_len = 0
  for g = 1, #splits - 1 do
    local s, e = splits[g] + 1, splits[g + 1]
    groups[g] = { s = s, e = e }
    if (e - s + 1) > max_len then max_len = e - s + 1 end
  end
  local out = {}
  for k = 0, max_len - 1 do
    for g = 1, #groups do
      local idx = groups[g].s + k
      if idx <= groups[g].e then
        out[#out + 1] = buf[idx]
      end
    end
  end
  return out
end

local META_DB = nil
local function get_meta_db()
  if META_DB == nil then
    local ok, db = pcall(ReverseDb, "build/qj_meta.reverse.bin")
    META_DB = (ok and db) or false
  end
  return META_DB or nil
end

local function is_heming(env, ctx)
  local sid = env.engine.schema.schema_id
  if sid == "qj_heming" then return true end
  if sid == "qj_mingyu" then return false end
  return ctx:get_option("qj_heming")
end

local function is_basic_cp(cp)
  return cp >= 0x4E00 and cp <= 0x9FFF
end

-- 解析 qj_meta 值：flag(0/1/2) 与当前成员简码串（或 nil）
local function parse_meta(val, heming)
  if not val or val == "" then
    return 0, nil
  end
  local flag = val:byte(1) - 48
  if #val == 1 then
    return flag, nil
  end
  local c1, c2 = val:match("^.:([^:]*):([^:]*)$")
  if c1 then
    local sc = heming and c2 or c1
    return flag, (sc ~= "" and sc or nil)
  end
  local sc = val:sub(3)
  return flag, (sc ~= "" and sc or nil)
end

-- 解析 qj_meta 简词项：J:c3 或 J:mingyu_c3:heming_c3
local function parse_jc_meta(val, heming)
  if not val or #val < 3 or val:byte(1) ~= 74 then -- 'J'
    return nil
  end
  local c1, c2 = val:match("^J:([^:]*):([^:]*)$")
  if c1 then
    local sc = heming and c2 or c1
    return (sc ~= "" and sc or nil)
  end
  local sc = val:sub(3)
  return (sc ~= "" and sc or nil)
end

function M.init(env)
  env.meta_db = get_meta_db()
  local ok_lim, lim = pcall(function()
    return env.engine.schema.config:get_int("qingjian/max_dup")
  end)
  env.max_dup = (ok_lim and type(lim) == "number" and lim > 0) and lim or 3
end

function M.tags_match(seg, env)
  return seg:has_tag("abc")
    or seg:has_tag("qingjian")
    or seg:has_tag("qj_mingyu")
    or seg:has_tag("qj_heming")
end

function M.func(input, env)
  local ctx = env.engine.context
  local code = ctx.input or ""
  local all_alpha = (code ~= "" and code:match("^[a-z]+$") ~= nil)
  local heming = is_heming(env, ctx)
  local meta_db = env.meta_db or get_meta_db()

  local cs_all   = ctx:get_option("qj_cs_all")
  local cs_basic = (not cs_all) and ctx:get_option("qj_cs_basic")
  local cs_core  = (not cs_all) and (not cs_basic)
  local single_only  = ctx:get_option("dz_ci")
  local jc_off       = ctx:get_option("qj_jc_off")
  local jc_bcq       = (not jc_off) and ctx:get_option("qj_jc_bcq")
  local allow_jianci = not jc_off
  local full_keep    = ctx:get_option("qj_full_keep")
  local yield_full   = ctx:get_option("qj_cjrf")
  local no_full      = ctx:get_option("qj_cjbcq") or (not full_keep and not yield_full)
  local comp_empty   = ctx:get_option("qj_comp_empty")
  local comp_all     = (not comp_empty) and ctx:get_option("qj_comp_all")
  local comp_off     = (not comp_empty) and (not comp_all)
  local dup_limit    = (all_alpha and not ctx:get_option("qj_dup_all")) and (env.max_dup or 3) or 0

  local deferred = nil
  local deferred_flushed = false
  local comp_buf = nil
  local comp_raw_seen = 0
  local comp_flushed = false
  local yielded = 0
  local exact_yielded = 0
  local has_future = false
  local seen_exact = (dup_limit > 0) and {} or nil

  local function emit_exact(cand)
    if dup_limit > 0 then
      if exact_yielded >= dup_limit then
        return true
      end
      local t = cand.text
      if seen_exact[t] then
        return false
      end
      seen_exact[t] = true
    end
    exact_yielded = exact_yielded + 1
    yielded = yielded + 1
    yield(cand)
    return dup_limit > 0 and exact_yielded >= dup_limit
  end

  local function flush_deferred()
    if deferred and not deferred_flushed then
      deferred_flushed = true
      for i = 1, #deferred do
        if dup_limit > 0 and exact_yielded >= dup_limit then
          break
        end
        emit_exact(deferred[i])
      end
    end
  end

  local function flush_comp_buf()
    if comp_buf and not comp_flushed then
      comp_flushed = true
      local ordered = reorder_completions(comp_buf, comp_raw_seen)
      for i = 1, #ordered do
        yielded = yielded + 1
        yield(ordered[i])
      end
    end
  end

  for cand in input:iter() do
    local genuine = cand:get_genuine()
    local gtype = genuine.type
    local is_comp = (gtype == "completion")
    if not is_comp and dup_limit > 0 and exact_yielded >= dup_limit then
      if not comp_all then
        break
      end
      goto continue
    end
    -- 仅对主表/大词库 table 与补全执行遮罩；qj_custom_phrase (user_table) 及日期/计算器等非表候选无条件放行置顶
    if gtype ~= "table" and not is_comp then
      if emit_exact(cand) and not comp_all then
        break
      end
      goto continue
    end

    local seg_len = cand._end - cand.start
    if not all_alpha then
      local seg_code = code:sub(cand.start + 1, cand._end)
      if not seg_code:match("^[a-z]+$") then
        yielded = yielded + 1
        yield(cand)
        goto continue
      end
    end

    local eff_len = seg_len
    if is_comp then
      flush_deferred()
      if comp_off then
        if yielded > 0 or has_future or comp_raw_seen >= 32 then
          break
        end
      elseif comp_empty and yielded > 0 and not comp_buf then
        break
      end
      comp_raw_seen = comp_raw_seen + 1
      local suffix = (cand.comment or ""):match("~([a-z]+)") or ""
      eff_len = seg_len + #suffix
    end

    local text = cand.text
    local clen = utf8.len(text) or 1

    -- 1. 纯单字 / 空三码位简词优先 O(1) 拦截
    if clen >= 2 then
      if single_only then
        goto continue
      end
      if eff_len <= 3 and not allow_jianci then
        goto continue
      end
      if jc_bcq and eff_len >= 4 and meta_db then
        local jcode = parse_jc_meta(meta_db:lookup(text), heming)
        if jcode and eff_len > #jcode then
          goto continue
        end
      end
      if not cs_all and not heming then
        if cs_core and meta_db then
          for _, cp in utf8.codes(text) do
            local v = meta_db:lookup(utf8.char(cp))
            if not v or v == "" or v:byte(1) ~= 49 then -- '1' == core2022 9762
              goto continue
            end
          end
        elseif cs_basic then
          for _, cp in utf8.codes(text) do
            if not is_basic_cp(cp) then
              local v = meta_db and meta_db:lookup(utf8.char(cp))
              if not v or v == "" or v:byte(1) ~= 49 then
                goto continue
              end
            end
          end
        end
      end
      if is_comp then
        if comp_off then
          has_future = true
          break
        end
        if not comp_flushed then
          if not comp_buf then comp_buf = {} end
          comp_buf[#comp_buf + 1] = cand
          if #comp_buf >= COMP_BUF_LIMIT then flush_comp_buf() end
        else
          yielded = yielded + 1
          yield(cand)
        end
      else
        if emit_exact(cand) and not comp_all then
          break
        end
      end
      goto continue
    end

    -- 2. 单字：基本区快速码点判定 + 一次 mmap 查表完成 core2022/简全遮罩
    local need_cs = not cs_all
    local cp_basic = false
    if cs_basic then
      local cp = utf8.codepoint(text)
      if cp and is_basic_cp(cp) then
        cp_basic = true
        need_cs = false
      end
    end

    if meta_db and (need_cs or not full_keep) then
      local flag, scode = parse_meta(meta_db:lookup(text), heming)
      if need_cs then
        local ok_char = (flag == 1) or (heming and flag == 2)
        if not ok_char then
          goto continue
        end
      end
      if not full_keep and scode and eff_len > #scode then
        if no_full then
          goto continue
        elseif yield_full and not is_comp and eff_len >= 3 then
          if not deferred then deferred = {} end
          deferred[#deferred + 1] = cand
          goto continue
        end
      end
    elseif need_cs and not cp_basic then
      goto continue
    end

    if is_comp then
      if comp_off then
        has_future = true
        break
      end
      if not comp_flushed then
        if not comp_buf then comp_buf = {} end
        comp_buf[#comp_buf + 1] = cand
        if #comp_buf >= COMP_BUF_LIMIT then flush_comp_buf() end
      else
        yielded = yielded + 1
        yield(cand)
      end
    else
      if emit_exact(cand) and not comp_all then
        break
      end
    end
    ::continue::
  end

  flush_deferred()
  flush_comp_buf()

  -- 3. 真死码行内提示：无精准候选且无后续有效补全时才提示〔空码〕（正常3码前缀不误闪），有候选时立即清除
  if all_alpha then
    local seg = ctx.composition:back()
    if seg and seg:has_tag("abc") and not seg:has_tag("reverse_lookup") then
      if yielded == 0 and not has_future then
        seg.prompt = "〔空码〕"
      elseif seg.prompt == "〔空码〕" then
        seg.prompt = ""
      end
    end
  end
end

return M
