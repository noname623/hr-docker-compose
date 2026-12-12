$composeFile = Join-Path $PSScriptRoot 'compose.yaml'
& docker compose -f $composeFile build @args
exit $LASTEXITCODE
