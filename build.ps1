$ErrorActionPreference = 'Stop'
foreach ($source in 'hr-account/gradlew', 'ht-account-front/package.json') {
    if (!(Test-Path -LiteralPath (Join-Path $PSScriptRoot $source))) {
        $module = $source.Split('/')[0]
        & git -C $PSScriptRoot submodule update --init --recursive -- $module
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
}

& docker compose -f (Join-Path $PSScriptRoot 'compose.yaml') build @args
exit $LASTEXITCODE
