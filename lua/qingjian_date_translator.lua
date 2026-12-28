-- 青简输入法 · 跨平台零依赖快捷日期 / 时间 / 星期 / 时间戳翻译器
-- 触发码：/rq (日期) · /sj (时间) · /xq (星期) · /dt (日期时间) · /ts (Unix 时间戳)
-- 与 shijian2.lua (/date /time /week /cdate /fjq) 完全互补，无任何 26 键编码冲突
local M = {}

local WEEK_CN = { "日", "一", "二", "三", "四", "五", "六" }

function M.func(input, seg)
  if input:byte(1) ~= 47 then -- '/'
    return
  end
  if input == "/rq" then
    yield(Candidate("date", seg.start, seg._end, os.date("%Y-%m-%d"), "〔日期〕"))
    yield(Candidate("date", seg.start, seg._end, os.date("%Y年%m月%d日"), "〔日期〕"))
    yield(Candidate("date", seg.start, seg._end, os.date("%Y/%m/%d"), "〔日期〕"))
    yield(Candidate("date", seg.start, seg._end, os.date("%Y%m%d"), "〔日期〕"))
  elseif input == "/sj" then
    yield(Candidate("time", seg.start, seg._end, os.date("%H:%M:%S"), "〔时间〕"))
    yield(Candidate("time", seg.start, seg._end, os.date("%H:%M"), "〔时间〕"))
    yield(Candidate("time", seg.start, seg._end, os.date("%H时%M分%S秒"), "〔时间〕"))
  elseif input == "/dt" then
    yield(Candidate("datetime", seg.start, seg._end, os.date("%Y-%m-%d %H:%M:%S"), "〔日期时间〕"))
    yield(Candidate("datetime", seg.start, seg._end, os.date("%Y-%m-%d %H:%M"), "〔日期时间〕"))
    yield(Candidate("datetime", seg.start, seg._end, os.date("%Y年%m月%d日 %H:%M"), "〔日期时间〕"))
  elseif input == "/xq" then
    local w = tonumber(os.date("%w")) + 1
    yield(Candidate("week", seg.start, seg._end, "星期" .. WEEK_CN[w], "〔星期〕"))
    yield(Candidate("week", seg.start, seg._end, "周" .. WEEK_CN[w], "〔星期〕"))
    yield(Candidate("week", seg.start, seg._end, os.date("%A"), "〔星期〕"))
  elseif input == "/ts" then
    yield(Candidate("timestamp", seg.start, seg._end, tostring(os.time()), "〔Unix秒〕"))
  end
end

return M
