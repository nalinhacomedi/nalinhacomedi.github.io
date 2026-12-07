# Servidor local simples para testar o PWA: http://localhost:8766
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$l = New-Object Net.HttpListener
$l.Prefixes.Add('http://localhost:8766/')
$l.Start()
Write-Output 'Servindo em http://localhost:8766'
$types = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript'; '.json'='application/manifest+json'; '.svg'='image/svg+xml' }
while ($l.IsListening) {
  $c = $l.GetContext()
  $p = $c.Request.Url.AbsolutePath.TrimStart('/'); if (-not $p) { $p = 'index.html' }
  $f = Join-Path $root $p
  if (Test-Path $f -PathType Leaf) {
    $b = [IO.File]::ReadAllBytes($f)
    $ext = [IO.Path]::GetExtension($f)
    if ($types.ContainsKey($ext)) { $c.Response.ContentType = $types[$ext] }
    $c.Response.OutputStream.Write($b, 0, $b.Length)
  } else { $c.Response.StatusCode = 404 }
  $c.Response.Close()
}
