# LIVE FIRE local server for Windows without Node.js (used by PLAY.bat). Serves the repo and opens the game.
# The game is ES modules, which browsers refuse to load from a file opened directly (file://), so it needs a local web server.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$mime = @{ '.html'='text/html'; '.js'='text/javascript'; '.mjs'='text/javascript'; '.css'='text/css'; '.json'='application/json';
  '.png'='image/png'; '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.webp'='image/webp'; '.svg'='image/svg+xml'; '.glb'='model/gltf-binary';
  '.gltf'='model/gltf+json'; '.ktx2'='image/ktx2'; '.wav'='audio/wav'; '.ogg'='audio/ogg'; '.mp3'='audio/mpeg'; '.txt'='text/plain'; '.ico'='image/x-icon' }
$listener = $null; $port = 8080
for ($i = 0; $i -lt 20; $i++, $port++) {
  try { $l = New-Object System.Net.HttpListener; $l.Prefixes.Add("http://localhost:$port/"); $l.Start(); $listener = $l; break } catch { }
}
if (-not $listener) { Write-Host 'LIVE FIRE: could not open a local port (8080-8099).'; exit 1 }
$link = "http://localhost:$port/"
Write-Host "LIVE FIRE server on $link"
Write-Host 'Opening the game in your browser. Keep this window open while you play; close it to stop the server.'
Start-Process $link
while ($listener.IsListening) {
  $ctx = $listener.GetContext(); $res = $ctx.Response
  try {
    $p = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath); if ($p.EndsWith('/')) { $p += 'index.html' }
    $f = [IO.Path]::GetFullPath((Join-Path $root $p.TrimStart('/')))
    if (-not $f.StartsWith($root) -or -not [IO.File]::Exists($f)) { $res.StatusCode = 404; $b = [Text.Encoding]::UTF8.GetBytes('not found') }
    else {
      $ext = [IO.Path]::GetExtension($f).ToLower(); $res.ContentType = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' }
      $res.Headers.Add('Cache-Control', 'no-store'); $b = [IO.File]::ReadAllBytes($f)
    }
    $res.ContentLength64 = $b.Length; $res.OutputStream.Write($b, 0, $b.Length)
  } catch { } finally { try { $res.Close() } catch { } }
}
