@echo off
rem ------------------------------------------------------------------
rem  Local web server for index.html (same as GitHub Pages)
rem  Open http://localhost:8000/  /  Stop: Ctrl+C or close this window
rem  Uses Python if available, otherwise PowerShell (no install needed)
rem ------------------------------------------------------------------
setlocal
cd /d "%~dp0"
set PORT=8000
set URL=http://localhost:%PORT%/

start "" cmd /c "timeout /t 2 /nobreak >nul & start "" %URL%"
echo Serving %CD% at %URL%
echo Press Ctrl+C to stop.

python --version >nul 2>nul
if not errorlevel 1 (
  python -m http.server %PORT% --bind 127.0.0.1
  goto :eof
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$root=(Get-Location).Path; $l=New-Object Net.HttpListener; $l.Prefixes.Add('%URL%'); $l.Start(); while($l.IsListening){ $c=$l.GetContext(); $p=[Uri]::UnescapeDataString($c.Request.Url.AbsolutePath).TrimStart('/'); if(-not $p){$p='index.html'}; $f=[IO.Path]::GetFullPath((Join-Path $root $p)); if($f.StartsWith($root) -and (Test-Path -LiteralPath $f -PathType Leaf)){ $b=[IO.File]::ReadAllBytes($f); $t='application/octet-stream'; if($f -like '*.html'){$t='text/html; charset=utf-8'}; $c.Response.ContentType=$t; $c.Response.OutputStream.Write($b,0,$b.Length) } else { $c.Response.StatusCode=404 }; $c.Response.Close() }"
