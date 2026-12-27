-- 青简输入法 · 极速实时遮罩过滤器（基于原生 mmap ReverseDb，零 Lua 大表 GC 开销）
-- 1. 字集三档循环 (Ctrl+H / F4)：
--    - qj_cs_core  (常用，默认)：虎码/蓝三同款 core2022 9,762 字（完整含通规 8,105；和鸣繁额外含 1,110 核心繁 = 10,872 字）
--    - qj_cs_basic (基本区)：CJK 基本区 U+4E00..U+9FFF + core2022（约 21,500 字，含全 GBK 与基本区古籍繁简）
--    - qj_cs_all   (全字集)：放行全部 102,389 字（直达 CJK 扩展全集）
-- 2. dz_ci (字词混输 / 纯单字)：合入本滤镜一次遍历完成，省去重复 Lua 协程开销
-- 3. qj_jianci (简词关 / 简词开)：控制空三码位高频简词
-- 4. qj_cjbcq / qj_cjrf / qj_full_keep：出简不出全 / 出简让全 / 简全共存
-- 5. 空码提示：纯编码输入无候选时在编码旁提示〔空码〕（不生成假候选，不触发误顶屏/误上屏）
local M = {}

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

function M.init(env)
  env.meta_db = get_meta_db()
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
  local allow_jianci = ctx:get_option("qj_jianci")
  local full_keep    = ctx:get_option("qj_full_keep")
  local yield_full   = ctx:get_option("qj_cjrf")
  local no_full      = ctx:get_option("qj_cjbcq") or (not full_keep and not yield_full)

  local deferred = nil
  local yielded = 0

  for cand in input:iter() do
    local genuine = cand:get_genuine()
    local gtype = genuine.type
    if gtype ~= "table" and gtype ~= "user_table" then
      yielded = yielded + 1
      yield(cand)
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

    local text = cand.text
    local clen = utf8.len(text) or 1

    -- 1. 纯单字 / 空三码位简词优先 O(1) 拦截
    if clen >= 2 then
      if single_only then
        goto continue
      end
      if seg_len <= 3 and not allow_jianci then
        goto continue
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
      yielded = yielded + 1
      yield(cand)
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
      if not full_keep and scode and seg_len > #scode then
        if no_full then
          goto continue
        elseif yield_full and seg_len >= 4 then
          if not deferred then deferred = {} end
          deferred[#deferred + 1] = cand
          goto continue
        end
      end
    elseif need_cs and not cp_basic then
      goto continue
    end

    yielded = yielded + 1
    yield(cand)
    ::continue::
  end

  if deferred then
    for i = 1, #deferred do
      yielded = yielded + 1
      yield(deferred[i])
    end
  end

  -- 3. 纯编码空码提示：无候选时在行内编码旁显示〔空码〕，有候选时立即清除
  if all_alpha then
    local seg = ctx.composition:back()
    if seg and seg:has_tag("abc") and not seg:has_tag("reverse_lookup") then
      if yielded == 0 then
        seg.prompt = "〔空码〕"
      elseif seg.prompt == "〔空码〕" then
        seg.prompt = ""
      end
    end
  end
end

return M
