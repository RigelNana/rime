$ErrorActionPreference = 'Stop'
$RimeDir = Join-Path $env:APPDATA "Rime"
$Src = Split-Path -Parent $MyInvocation.MyCommand.Path

Copy-Item (Join-Path $Src "qingjian_jp.schema.yaml") $RimeDir -Force
Copy-Item (Join-Path $Src "qingjian_naginata.schema.yaml") $RimeDir -Force
Copy-Item (Join-Path $Src "qj_jp_classic.schema.yaml") $RimeDir -Force
Copy-Item (Join-Path $Src "qj_jp_classic.dict.yaml") $RimeDir -Force
Copy-Item (Join-Path $Src "qj_jp_yomi.schema.yaml") $RimeDir -Force
Copy-Item (Join-Path $Src "qj_jp_yomi.dict.yaml") $RimeDir -Force
New-Item -ItemType Directory -Force -Path (Join-Path $RimeDir "lua") | Out-Null
Copy-Item (Join-Path $Src "lua\*.lua") (Join-Path $RimeDir "lua") -Force

$defCustom = Join-Path $RimeDir "default.custom.yaml"
if (Test-Path $defCustom) {
  $lines = [System.Collections.Generic.List[string]]::new()
  foreach ($l in (Get-Content $defCustom -Encoding UTF8)) {
    if ($l -match 'schema:\s*qingjian_jp\b') { continue }
    if ($l -match 'schema:\s*qingjian_naginata\b') { continue }
    $lines.Add($l)
    if ($l -match 'schema:\s*qingjian\s*\}') {
      $lines.Add('    - {schema: qingjian_jp}')
      $lines.Add('    - {schema: qingjian_naginata}')
    }
  }
  [System.IO.File]::WriteAllText($defCustom, ($lines -join [Environment]::NewLine) + [Environment]::NewLine, (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "已将 qingjian_jp 与 qingjian_naginata 注册至 $defCustom"
}
Write-Host "✓ 青简日语双方案（小鹤双拼 qingjian_jp + 薙刀式 v16 qingjian_naginata）已安全安装到: $RimeDir"
