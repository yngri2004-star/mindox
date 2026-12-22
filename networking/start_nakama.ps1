$ErrorActionPreference = "Stop"
$Host.UI.RawUI.WindowTitle = "MINDOX - Servidor Nakama"

$pgBin = "C:\Program Files\PostgreSQL\16\bin"
$nakamaExe = Join-Path $PSScriptRoot "nakama_server\nakama.exe"

if (-not (Test-Path $nakamaExe)) {
    Write-Host "ERROR: No se encontro nakama.exe en $nakamaExe" -ForegroundColor Red
    pause
    exit 1
}

$secPass = Read-Host "Ingresa la contrasena del usuario 'postgres' de PostgreSQL" -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secPass)
$pgPass = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

$env:PGPASSWORD = $pgPass
$psql = Join-Path $pgBin "psql.exe"

Write-Host "Verificando base de datos 'nakama'..." -ForegroundColor Cyan
$exists = (& $psql -U postgres -h 127.0.0.1 -p 5432 -tAc "SELECT 1 FROM pg_database WHERE datname = 'nakama'" 2>$null)
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: No se pudo conectar a PostgreSQL (contrasena incorrecta o servicio detenido)." -ForegroundColor Red
    $env:PGPASSWORD = ""
    pause
    exit 1
}

if ("$exists".Trim() -ne "1") {
    Write-Host "Creando base de datos 'nakama'..." -ForegroundColor Yellow
    & $psql -U postgres -h 127.0.0.1 -p 5432 -c "CREATE DATABASE nakama;"
}
$env:PGPASSWORD = ""

$escapedPass = [System.Uri]::EscapeDataString($pgPass)
$dbAddr = "postgres:${escapedPass}@127.0.0.1:5432/nakama"

Write-Host "Aplicando migraciones de Nakama..." -ForegroundColor Cyan
& $nakamaExe migrate up --database.address $dbAddr
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR en la migracion de base de datos." -ForegroundColor Red
    pause
    exit 1
}

Write-Host "Iniciando servidor Nakama en http://127.0.0.1:7350 (Consola: http://127.0.0.1:7351)..." -ForegroundColor Green
& $nakamaExe --name mindox-node --database.address $dbAddr --logger.level INFO --session.token_expiry_sec 7200
