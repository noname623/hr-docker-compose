$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$tools = Join-Path $root 'tools'
$backend = Join-Path $root 'hr-account'
$frontend = Join-Path $root 'ht-account-front'
$gradle = Join-Path $tools 'gradle-8.14.5/bin/gradle.bat'
$node = Join-Path $tools 'node/node.exe'
$npmCli = Join-Path $tools 'npm/bin/npm-cli.js'
$vite = Join-Path $frontend 'node_modules/vite/bin/vite.js'

$gradleArgs = @('-p', $backend, '--console=plain', 'bootJar')
if (Test-Path -LiteralPath (Join-Path $tools 'gradle-home')) {
    $gradleArgs += '--offline'
    $env:GRADLE_USER_HOME = Join-Path $tools 'gradle-home'
}
if (Test-Path -LiteralPath (Join-Path $tools 'tmp')) {
    $env:TEMP = Join-Path $tools 'tmp'
    $env:TMP = $env:TEMP
    $env:JAVA_TOOL_OPTIONS = "$env:JAVA_TOOL_OPTIONS -Djava.io.tmpdir=$env:TEMP".Trim()
}
if (!(Test-Path -LiteralPath $gradle)) {
    $gradle = Join-Path $backend 'gradlew.bat'
}
if (!(Test-Path -LiteralPath $node)) {
    $node = (Get-Command node.exe).Source
}

& $gradle @gradleArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if (!(Test-Path -LiteralPath $vite)) {
    if (Test-Path -LiteralPath $npmCli) {
        & $node $npmCli --prefix $frontend --cache (Join-Path $tools 'npm-cache') ci --offline --no-audit --no-fund
    } else {
        & npm.cmd --prefix $frontend ci --no-audit --no-fund
    }
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
Push-Location -LiteralPath $frontend
try {
    & $node $vite build --configLoader native
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}
