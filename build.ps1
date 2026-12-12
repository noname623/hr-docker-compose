$ErrorActionPreference = 'Stop'

Push-Location -LiteralPath $PSScriptRoot
try {
    & docker compose build @args
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
