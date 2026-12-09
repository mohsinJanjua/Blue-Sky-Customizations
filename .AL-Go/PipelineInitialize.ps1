Param(
    [Hashtable] $parameters
)

# Downloads the ALCops analyzers (the maintained successor of BusinessCentral.LinterCop) into .alcops/
# before compilation, matching the AL compiler of the BC artifact used by this build.
# The analyzer DLLs are referenced from customCodeCops in .AL-Go/settings.json.
# Runs only in GitHub Actions, so local runs such as localDevEnv.ps1 are unaffected.

if ($env:GITHUB_ACTIONS -ne 'true') {
    Write-Host "Not running in GitHub Actions; skipping the ALCops download."
    return
}

$ErrorActionPreference = 'Stop'
$alcopsFolder = Join-Path $env:GITHUB_WORKSPACE '.alcops'

Write-Host "Downloading ALCops analyzers to $alcopsFolder for artifact $($env:artifact)"
npx --yes @alcops/core download --output $alcopsFolder --detect-using $env:artifact --detect-from bc-artifact
if ($LASTEXITCODE -ne 0) {
    throw "Downloading the ALCops analyzers failed with exit code $LASTEXITCODE."
}

Get-ChildItem -Path $alcopsFolder -Filter '*.dll' | ForEach-Object { Write-Host "  $($_.Name)" }
