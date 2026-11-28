$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$backendScript = Join-Path $root "backend\start.ps1"

if ($env:CORESTREAM_FLUTTER) {
    $flutter = $env:CORESTREAM_FLUTTER
} else {
    $flutterCommand = Get-Command flutter -CommandType Application -ErrorAction SilentlyContinue
    if ($flutterCommand) {
        $flutter = $flutterCommand.Source
    } else {
        $flutter = Join-Path $env:USERPROFILE "flutter\bin\flutter.bat"
    }
}

if (-not (Test-Path -LiteralPath $flutter -PathType Leaf)) {
    throw "No se encontro Flutter. Agrega flutter\bin al PATH o indica flutter.bat en CORESTREAM_FLUTTER."
}
$flutter = (Resolve-Path -LiteralPath $flutter).Path

Start-Process powershell -WindowStyle Normal -ArgumentList @(
    "-NoExit",
    "-ExecutionPolicy", "Bypass",
    "-File", "`"$backendScript`""
)

Write-Host "Esperando al backend..."
$backendReady = $false
for ($attempt = 0; $attempt -lt 90; $attempt++) {
    try {
        $response = Invoke-WebRequest -UseBasicParsing -Uri "http://localhost:8000/health" -TimeoutSec 2
        if ($response.StatusCode -eq 200) {
            $backendReady = $true
            break
        }
    } catch {
        # El backend sigue iniciando.
    }
    Start-Sleep -Seconds 2
}

if (-not $backendReady) {
    throw "El backend no pudo iniciar. Revisa la otra ventana de PowerShell."
}

Set-Location (Join-Path $root "corestream_mobile")
& $flutter pub get
if ($LASTEXITCODE -ne 0) {
    throw "No se pudieron instalar las dependencias de Flutter."
}

& $flutter run -d edge --dart-define=CS_API_URL=http://localhost:8000
