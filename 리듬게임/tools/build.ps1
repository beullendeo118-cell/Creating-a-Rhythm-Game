# 만들기.html 생성 스크립트
# 사용: powershell -ExecutionPolicy Bypass -File tools\build.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$tpl  = Join-Path $PSScriptRoot 'template.html'
$src  = Join-Path $PSScriptRoot 'generator.src.html'
$dst  = Join-Path $root '만들기.html'

if (-not (Test-Path $tpl)) { throw "템플릿 없음: $tpl" }
if (-not (Test-Path $src)) { throw "소스 없음: $src" }

$bytes  = [System.IO.File]::ReadAllBytes($tpl)
if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
  $bytes = $bytes[3..($bytes.Length - 1)]   # BOM 제거
}
$b64 = [Convert]::ToBase64String($bytes)

$html = [System.IO.File]::ReadAllText($src, [System.Text.Encoding]::UTF8)
$token = '"__TEMPLATE_B64__"'
if (-not $html.Contains($token)) { throw "자리표시자 없음: $token" }
$html = $html.Replace($token, '"' + $b64 + '"')

[System.IO.File]::WriteAllText($dst, $html, [System.Text.UTF8Encoding]::new($false))
$fi = Get-Item $dst
"OK -> $($fi.FullName) ($([math]::Round($fi.Length/1KB,1)) KB)"
