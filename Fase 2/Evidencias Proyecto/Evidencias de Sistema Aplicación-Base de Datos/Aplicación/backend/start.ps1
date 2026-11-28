$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function New-CoreStreamVenv {
    foreach ($version in @("-3.13", "-3.12", "-3.11", "-3")) {
        & py $version -c "import sys" *> $null
        if ($LASTEXITCODE -ne 0) {
            continue
        }
        & py $version -m venv .venv | Out-Host
        if ($LASTEXITCODE -eq 0) {
            return $true
        }
    }
    return $false
}

$python = ".venv\Scripts\python.exe"
if (-not (Test-Path -LiteralPath $python -PathType Leaf)) {
    if ($env:CORESTREAM_PYTHON) {
        if (-not (Test-Path -LiteralPath $env:CORESTREAM_PYTHON -PathType Leaf)) {
            throw "CORESTREAM_PYTHON debe apuntar a un archivo python.exe."
        }
        & $env:CORESTREAM_PYTHON -m venv .venv
        $venvCreated = $LASTEXITCODE -eq 0
    } elseif (Get-Command py -CommandType Application -ErrorAction SilentlyContinue) {
        $venvCreated = New-CoreStreamVenv
    } else {
        $systemPython = Get-Command python -CommandType Application -ErrorAction SilentlyContinue
        if (-not $systemPython -or $systemPython.Source -like "*WindowsApps*") {
            throw "No se encontro Python. Instalalo o indica python.exe en CORESTREAM_PYTHON."
        }
        & $systemPython.Source -m venv .venv
        $venvCreated = $LASTEXITCODE -eq 0
    }
    if (-not $venvCreated -or -not (Test-Path -LiteralPath $python -PathType Leaf)) {
        throw "No se pudo crear el entorno de Python. Verifica tu instalacion de Python."
    }
}

& $python -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) {
    throw "No se pudieron instalar las dependencias del backend."
}

if ($env:DATABASE_URL) {
    Write-Host "Base de datos: PostgreSQL"
} else {
    Write-Host "Base de datos: SQLite local (Base de datos\corestream.db)"
}

& $python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
