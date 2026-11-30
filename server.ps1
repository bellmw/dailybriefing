# Tiny local web server for the Daily Briefing page.
# Serves index.html at http://localhost:8765/ and fetches news feeds on the page's behalf
# (browsers block pages from reading RSS feeds on other sites directly).
$port = 8765
$root = $PSScriptRoot
$allowedHosts = @('news.google.com', 'www.cbc.ca', 'bsquarebulletin.com', 'lscluster.hockeytech.com', 'site.api.espn.com', 'api-web.nhle.com')

$imageHosts = @('i.cbc.ca', 'storage.ghost.io', 'bsquarebulletin.com', 'radar.weather.gov')

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
try { $listener.Start() } catch { exit }   # already running

while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $req = $ctx.Request; $res = $ctx.Response
    $res.Headers.Add('Access-Control-Allow-Origin', '*')
    try {
        if ($req.Url.AbsolutePath -eq '/ping') {
            $bytes = [Text.Encoding]::UTF8.GetBytes('ok')
        } elseif ($req.Url.AbsolutePath -eq '/calendar') {
            # Your calendar's private ICS link(s) live in calendar.txt (one per line); this file is never uploaded to GitHub.
            $cfg = Join-Path $root 'calendar.txt'
            $urls = @()
            if (Test-Path $cfg) { $urls = @(Get-Content $cfg | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') }) }
            if (-not $urls.Count) {
                $res.StatusCode = 404; $bytes = [Text.Encoding]::UTF8.GetBytes('calendar not set up')
            } else {
                $text = ''
                foreach ($u in $urls) {
                    $u = $u -replace '^webcal://', 'https://'
                    $r = Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 20
                    $text += $(if ($r.Content -is [byte[]]) { [Text.Encoding]::UTF8.GetString($r.Content) } else { $r.Content }) + "`r`n"
                }
                $bytes = [Text.Encoding]::UTF8.GetBytes($text)
                $res.ContentType = 'text/calendar; charset=utf-8'
            }
        } elseif ($req.Url.AbsolutePath -eq '/img') {
            # Relays story photos from news sites that don't allow embedding elsewhere.
            $target = [Uri]$req.QueryString['url']
            if ($target.Scheme -ne 'https' -or $imageHosts -notcontains $target.Host) {
                $res.StatusCode = 403; $bytes = [Text.Encoding]::UTF8.GetBytes('host not allowed')
            } else {
                $r = Invoke-WebRequest -Uri $target -UseBasicParsing -TimeoutSec 15 -Headers @{ 'User-Agent' = 'Mozilla/5.0 DailyBriefing' }
                $bytes = $r.RawContentStream.ToArray()
                $res.ContentType = $r.Headers['Content-Type']
                $res.Headers.Add('Cache-Control', 'max-age=3600')
            }
        } elseif ($req.Url.AbsolutePath -eq '/ogimage') {
            # Returns the share image (og:image) of an article page, for the lead-story photo.
            $target = [Uri]$req.QueryString['url']
            $img = ''
            if ($target.Scheme -eq 'https' -and $allowedHosts -contains $target.Host) {
                $html = (Invoke-WebRequest -Uri $target -UseBasicParsing -TimeoutSec 10 -Headers @{ 'User-Agent' = 'Mozilla/5.0 DailyBriefing' }).Content
                if ($html -match '<meta[^>]+property="og:image"[^>]+content="([^"]+)"') { $img = $Matches[1] }
            }
            $bytes = [Text.Encoding]::UTF8.GetBytes($img)
            $res.ContentType = 'text/plain; charset=utf-8'
        } elseif ($req.Url.AbsolutePath -eq '/proxy') {
            $target = [Uri]$req.QueryString['url']
            if ($target.Scheme -ne 'https' -or $allowedHosts -notcontains $target.Host) {
                $res.StatusCode = 403; $bytes = [Text.Encoding]::UTF8.GetBytes('host not allowed')
            } else {
                $r = Invoke-WebRequest -Uri $target -UseBasicParsing -TimeoutSec 15 -Headers @{ 'User-Agent' = 'Mozilla/5.0 DailyBriefing' }
                $bytes = $r.RawContentStream.ToArray()
                $res.ContentType = 'application/xml; charset=utf-8'
                if ($target.Host -eq 'lscluster.hockeytech.com') {
                    # PWHL feed sends accented names in Latin-1; re-encode as UTF-8 so they display correctly.
                    $bytes = [Text.Encoding]::UTF8.GetBytes($r.Content)
                    $res.ContentType = 'application/json; charset=utf-8'
                }
            }
        } elseif ($req.Url.AbsolutePath -in @('/', '/index.html')) {
            $bytes = [IO.File]::ReadAllBytes((Join-Path $root 'index.html'))
            $res.ContentType = 'text/html; charset=utf-8'
            $res.Headers.Add('Cache-Control', 'no-store')
        } else {
            $res.StatusCode = 404; $bytes = [Text.Encoding]::UTF8.GetBytes('not found')
        }
    } catch {
        $res.StatusCode = 502; $bytes = [Text.Encoding]::UTF8.GetBytes("$_")
    }
    $res.OutputStream.Write($bytes, 0, $bytes.Length)
    $res.Close()
}
