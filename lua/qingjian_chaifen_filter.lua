-- 青简输入法 · 拆分注释、简码提示 & 拼音反查滤镜（全懒加载 + 原生 mmap ReverseDb，切换方案 0ms）
-- 1. 反引号 ` 拼音反查：懒加载 ReverseLookup 显示当前激活成员（鸣玉/和鸣）精确编码
-- 2. Ctrl+J 开启「拆显」：懒加载 build/qj_cf.reverse.bin，1ms 内就绪，追加 `〔字根 · 全码 · 简xx〕`（覆盖 10.2 万全集）
-- 3. 拆显关闭但在「出简让全 / 简全共存」模式下敲出简码字全码时，自动追加轻量 `〔简xx〕` 提示
local M = {}

local CACHE = {
  cf_db = nil,
  meta_db = nil,
  rev_mingyu = nil,
  rev_heming = nil,
  rev_big = nil,
}

local function get_cf_db()
  if CACHE.cf_db == nil then
    local ok, db = pcall(ReverseDb, "build/qj_cf.reverse.bin")
    CACHE.cf_db = (ok and db) or false
  end
  return CACHE.cf_db or nil
end

local function get_meta_db()
  if CACHE.meta_db == nil then
    local ok, db = pcall(ReverseDb, "build/qj_meta.reverse.bin")
    CACHE.meta_db = (ok and db) or false
  end
  return CACHE.meta_db or nil
end

local function get_rev_db(heming)
  local key = heming and "rev_heming" or "rev_mingyu"
  if CACHE[key] == nil then
    local ok, db = pcall(ReverseLookup, heming and "qj_heming" or "qj_mingyu")
    CACHE[key] = (ok and db) or false
  end
  return CACHE[key] or nil
end

local function get_rev_big_db()
  if CACHE.rev_big == nil then
    local ok, db = pcall(ReverseLookup, "qj_big")
    CACHE.rev_big = (ok and db) or false
  end
  return CACHE.rev_big or nil
end

local function is_heming(env, ctx)
  local sid = env.engine.schema.schema_id
  if sid == "qj_heming" then return true end
  if sid == "qj_mingyu" then return false end
  return ctx:get_option("qj_heming")
end

local function lookup_short(meta_db, text, heming)
  if not meta_db then return nil end
  local val = meta_db:lookup(text)
  if not val or #val <= 1 then return nil end
  local c1, c2 = val:match("^.:([^:]*):([^:]*)$")
  if c1 then
    local sc = heming and c2 or c1
    return sc ~= "" and sc or nil
  end
  local sc = val:sub(3)
  return sc ~= "" and sc or nil
end

local function format_cf(cf_db, text, heming)
  if not cf_db then return nil end
  local val = cf_db:lookup(text)
  if not val or val == "" then return nil end
  local roots, f1, s1, f2, s2 = val:match("^([^|]+)|([^|]+)|([^|]*)|([^|]+)|([^|]*)$")
  local full, sh
  if roots then
    if heming then full, sh = f2, s2 else full, sh = f1, s1 end
  else
    roots, full, sh = val:match("^([^|]+)|([^|]+)|([^|]*)$")
    if not roots then
      roots, full = val:match("^([^|]+)|([^|]+)$")
      sh = ""
    end
  end
  if not roots or not full then return nil end
  if sh and sh ~= "" then
    return "〔" .. roots .. " · " .. full .. " · 简" .. sh .. "〕"
  end
  return "〔" .. roots .. " · " .. full .. "〕"
end

function M.init(env)
  -- 零初始化开销：所有词库均在真正触发拆显 / 拼音反查 / 简码提示时懒加载并全局缓存
end

function M.tags_match(seg, env)
  local ctx = env.engine.context
  local is_rev = seg:has_tag("reverse_lookup")
  if is_rev then
    local sid = env.engine.schema.schema_id
    return sid == "qingjian" or sid == "qj_mingyu" or sid == "qj_heming" or ctx:get_option("chaifen")
  end
  local is_qj = seg:has_tag("abc")
    or seg:has_tag("qingjian")
    or seg:has_tag("qj_mingyu")
    or seg:has_tag("qj_heming")
  if not is_qj then
    return false
  end
  return ctx:get_option("chaifen")
    or ctx:get_option("qj_cjrf")
    or ctx:get_option("qj_full_keep")
end

function M.func(input, env)
  local ctx = env.engine.context
  local sid = env.engine.schema.schema_id
  local seg = ctx.composition:back()
  local is_rev = seg and seg:has_tag("reverse_lookup")
  local show_cf = ctx:get_option("chaifen")
  local need_dyn_rev = (sid == "qingjian") and is_rev
  local need_big_rev = is_rev and (sid == "qingjian" or sid == "qj_mingyu" or sid == "qj_heming")
  local show_short_hint = (not show_cf) and (not is_rev) and (ctx:get_option("qj_cjrf") or ctx:get_option("qj_full_keep"))

  if not need_dyn_rev and not need_big_rev and not show_cf and not show_short_hint then
    for cand in input:iter() do
      yield(cand)
    end
    return
  end

  local heming = is_heming(env, ctx)
  local cf_db = show_cf and get_cf_db() or nil
  local rev_db = need_dyn_rev and get_rev_db(heming) or nil
  local rev_big_db = nil
  local big_on = need_big_rev and ctx:get_option("qj_big") or false
  local meta_db = show_short_hint and get_meta_db() or nil
  local allow_jianci = not ctx:get_option("qj_jc_off")

  for cand in input:iter() do
    local text = cand.text
    local comment = cand.comment or ""
    local changed = false
    local clen = utf8.len(text) or 1

    -- 1. 拼音反查编码（优先标准库鸣玉/和鸣；未命中多字词时自动回落查 88 万 qj_big 大词库）
    local hit_std = false
    if need_dyn_rev and rev_db then
      local codes = rev_db:lookup(text)
      if not codes or codes == "" then
        local genuine = cand:get_genuine()
        if genuine and genuine.text and genuine.text ~= text then
          codes = rev_db:lookup(genuine.text)
        end
      end
      if codes and codes ~= "" then
        hit_std = true
        if clen >= 2 and not allow_jianci then
          local kept = {}
          for tok in codes:gmatch("%S+") do
            if #tok >= 4 then
              kept[#kept + 1] = tok
            end
          end
          if #kept > 0 then
            codes = table.concat(kept, " ")
          end
        end
        if comment == "" then
          comment = " " .. codes
        else
          comment = " " .. codes .. " " .. comment
        end
        changed = true
      end
    end

    if need_big_rev and clen >= 2 and not hit_std and (need_dyn_rev or comment == "") then
      if rev_big_db == nil then
        rev_big_db = get_rev_big_db() or false
      end
      if rev_big_db then
        local bcodes = rev_big_db:lookup(text)
        if not bcodes or bcodes == "" then
          local genuine = cand:get_genuine()
          if genuine and genuine.text and genuine.text ~= text then
            bcodes = rev_big_db:lookup(genuine.text)
          end
        end
        if bcodes and bcodes ~= "" then
          local label = big_on and bcodes or (bcodes .. "〔大词库〕")
          if comment == "" then
            comment = " " .. label
          else
            comment = " " .. label .. " " .. comment
          end
          changed = true
        end
      end
    end

    -- 2. 拆显注释（已内嵌简码提示：〔字根 · 全码 · 简xx〕）
    if show_cf and cf_db and clen == 1 then
      local split = format_cf(cf_db, text, heming)
      if split then
        comment = comment ~= "" and (comment .. " " .. split) or split
        changed = true
      end
    elseif show_short_hint and meta_db and clen == 1 then
      -- 3. 拆显关闭时，出简让全 / 简全共存敲全码自动提示轻量简码〔简xx〕
      local seg_len = cand._end - cand.start
      local scode = lookup_short(meta_db, text, heming)
      if scode and seg_len > #scode then
        local tag = "〔简" .. scode .. "〕"
        comment = comment ~= "" and (comment .. " " .. tag) or tag
        changed = true
      end
    end

    if changed then
      yield(ShadowCandidate(cand, cand.type, text, comment, false))
    else
      yield(cand)
    end
  end
end

return M
