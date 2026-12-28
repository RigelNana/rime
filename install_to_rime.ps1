# 青简输入法 v2（纯音补双璧 · 原生 ReverseDb 极速版）· 安全一键部署至小狼毫 (Weasel) Rime 用户目录
$ErrorActionPreference = "Stop"
$src = $PSScriptRoot
$dst = Join-Path $env:APPDATA "Rime"
if (-not (Test-Path $dst)) { throw "未找到 Rime 用户目录: $dst" }

# 1. 清理已移除的旧版纯形文件、旧 Lua 大表与旧纯文本 OpenCC 拆表
foreach ($old in @(
  "qj_cangbi.dict.yaml", "qj_cangbi.schema.yaml", "qj_hebi.dict.yaml", "qj_hebi.schema.yaml",
  "build/qj_cangbi.table.bin", "build/qj_cangbi.prism.bin", "build/qj_cangbi.reverse.bin", "build/qj_cangbi.schema.yaml",
  "build/qj_hebi.table.bin", "build/qj_hebi.prism.bin", "build/qj_hebi.reverse.bin", "build/qj_hebi.schema.yaml",
  "lua/qingjian_data",
  "opencc/qj_mingyu_cf.json", "opencc/qj_mingyu_cf.txt",
  "opencc/qj_heming_cf.json", "opencc/qj_heming_cf.txt"
)) {
  $p = Join-Path $dst $old
  if (Test-Path $p) { Remove-Item $p -Recurse -Force }
}

# 2. 拷贝方案、码表、原生 ReverseDb 辅助词典与极速 Lua 模块
Copy-Item (Join-Path $src "*.yaml") $dst -Force
$cpDst = Join-Path $dst "qj_custom_phrase.txt"
if (-not (Test-Path $cpDst)) {
  Copy-Item (Join-Path $src "qj_custom_phrase.txt") $cpDst -Force
}
$dstLua = Join-Path $dst "lua"
New-Item -ItemType Directory -Force -Path $dstLua | Out-Null
Copy-Item (Join-Path $src "lua/*.lua") $dstLua -Force

Write-Host "✓ 青简输入法（鸣玉简 / 和鸣繁 · 原生 mmap 极速版）已安全部署到: $dst" -ForegroundColor Green
