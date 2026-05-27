$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$python = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $python)) {
    $python = "python"
}

$dataDir = Join-Path $PSScriptRoot "data\db"
New-Item -ItemType Directory -Force -Path $dataDir | Out-Null

$mongod = Get-ChildItem "C:\Program Files\MongoDB\Server\*\bin\mongod.exe" -ErrorAction SilentlyContinue |
    Sort-Object { [version]($_.Directory.Parent.Name) } -Descending |
    Select-Object -First 1

if ($mongod) {
    $mongoRunning = $false
    try {
        & $python -c "from pymongo import MongoClient; MongoClient('mongodb://localhost:27017/', serverSelectionTimeoutMS=2000).admin.command('ping'); print('ok')" 2>$null
        if ($LASTEXITCODE -eq 0) { $mongoRunning = $true }
    } catch { }

    if (-not $mongoRunning) {
        Write-Host "Starting MongoDB..."
        Start-Process -FilePath $mongod.FullName -ArgumentList @("--dbpath", $dataDir) -WindowStyle Hidden
        Start-Sleep -Seconds 4
    }
} else {
    Write-Warning "MongoDB not found. Install MongoDB Server or run: winget install MongoDB.Server"
}

Write-Host "Starting Flask at http://127.0.0.1:5000"
& $python app.py
