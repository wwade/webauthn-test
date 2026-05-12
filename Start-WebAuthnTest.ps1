$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = if ($env:WEBAUTHN_TEST_PORT) { [int]$env:WEBAUTHN_TEST_PORT } else { 8765 }
$url = "http://localhost:$port/index.html"

function Find-CommandPath($names) {
    foreach ($name in $names) {
        $command = Get-Command $name -ErrorAction SilentlyContinue
        if ($command) { return $command.Source }
    }
    return $null
}

function Start-LocalServer {
    $python = Find-CommandPath @('python.exe', 'py.exe')
    if ($python) {
        return Start-Process -FilePath $python -ArgumentList @('-m', 'http.server', $port.ToString(), '--bind', 'localhost') -WorkingDirectory $root -PassThru -WindowStyle Minimized
    }

    $node = Find-CommandPath @('node.exe')
    if ($node) {
        $script = @"
const http = require('http');
const fs = require('fs');
const path = require('path');
const root = process.cwd();
const server = http.createServer((req, res) => {
  const urlPath = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
  const filePath = path.join(root, urlPath === '/' ? 'index.html' : urlPath.slice(1));
  if (!filePath.startsWith(root)) { res.writeHead(403); res.end('Forbidden'); return; }
  fs.readFile(filePath, (err, data) => {
    if (err) { res.writeHead(404); res.end('Not found'); return; }
    res.writeHead(200, { 'Content-Type': filePath.endsWith('.html') ? 'text/html; charset=utf-8' : 'application/octet-stream' });
    res.end(data);
  });
});
server.listen($port, 'localhost');
"@
        $serverScript = Join-Path $env:TEMP "webauthn-test-server-$port.js"
        Set-Content -Path $serverScript -Value $script -Encoding ASCII
        return Start-Process -FilePath $node -ArgumentList @($serverScript) -WorkingDirectory $root -PassThru -WindowStyle Minimized
    }

    throw 'Could not find python.exe, py.exe, or node.exe. Start any local server yourself and open index.html from http://localhost.'
}

function Find-Browser {
    $candidates = @(
        'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
        'C:\Program Files\Microsoft\Edge\Application\msedge.exe',
        'C:\Program Files\Google\Chrome\Application\chrome.exe',
        'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe'
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) { return $candidate }
    }
    return Find-CommandPath @('msedge.exe', 'chrome.exe')
}

$server = Start-LocalServer
Start-Sleep -Seconds 1

$browser = Find-Browser
if (-not $browser) { throw 'Could not find Microsoft Edge or Google Chrome.' }

$profile = Join-Path $env:TEMP 'webauthn-test-browser-profile'
New-Item -ItemType Directory -Path $profile -Force | Out-Null

Start-Process -FilePath $browser -ArgumentList @(
    '--disable-extensions',
    '--user-data-dir=' + $profile,
    '--no-first-run',
    $url
)

Write-Host "Opened $url with extensions disabled."
Write-Host "Server process ID: $($server.Id)"
Write-Host "When finished, close the browser and stop the server with: Stop-Process -Id $($server.Id)"
