# Prepares a Windows PC for this project. Safe to re-run.
# Checks the tools first, and installs the project's packages only if they are all right.
# Run it in VS Code with Terminal > Run Task > Setup, or from PowerShell in the repository root:
#   powershell -ExecutionPolicy Bypass -File scripts/setup.ps1
# Keep this file ASCII and compatible with Windows PowerShell 5.1.
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

$problems = @()

function Test-Tool($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

function Write-Ok($message) { Write-Host "  OK       $message" -ForegroundColor Green }

function Write-Problem($message, $fix) {
  Write-Host "  PROBLEM  $message" -ForegroundColor Red
  Write-Host "           Fix: $fix"
  $script:problems += $message
}

function Invoke-Step($title, $folder, [scriptblock]$command) {
  Write-Host "`n== $title ==" -ForegroundColor Cyan
  Push-Location $folder
  try {
    & $command
    if ($LASTEXITCODE -ne 0) { throw "$title failed. See the messages above." }
  }
  finally { Pop-Location }
}

Write-Host '== Tools ==' -ForegroundColor Cyan

if (Test-Tool git) { Write-Ok (git --version) }
else { Write-Problem 'Git is not installed' 'winget install --id Git.Git --exact --source winget' }

if (Test-Tool gh) { Write-Ok (gh --version | Select-Object -First 1) }
else { Write-Problem 'The GitHub CLI is not installed' 'winget install --id GitHub.cli --exact --source winget' }

# dotnet itself applies global.json: it fails when no installed SDK is suitable.
$sdk = (Get-Content global.json -Raw | ConvertFrom-Json).sdk.version
$sdkFix = "winget install --id Microsoft.DotNet.SDK.$($sdk.Split('.')[0]) --exact --source winget"
if (-not (Test-Tool dotnet)) { Write-Problem '.NET SDK is not installed' $sdkFix }
else {
  $found = dotnet --version
  if ($LASTEXITCODE -eq 0) { Write-Ok ".NET SDK $found" }
  else { Write-Problem ".NET SDK $sdk or a later $($sdk.Substring(0, $sdk.LastIndexOf('.'))) band is needed" $sdkFix }
}

# Any release of the same major version works, if it is not older than .nvmrc.
$wanted = [version](Get-Content .nvmrc -TotalCount 1).Trim()
if (Test-Tool nvm) { $nodeFix = "nvm install $wanted, then: nvm use $wanted" }
else { $nodeFix = "winget install --id OpenJS.NodeJS.$($wanted.Major) --exact --source winget" }
if (-not (Test-Tool node)) { Write-Problem 'Node is not installed' $nodeFix }
else {
  $node = [version](node --version).TrimStart('v')
  if ($node.Major -eq $wanted.Major -and $node -ge $wanted) { Write-Ok "Node $node" }
  else { Write-Problem "Node is $node, but this project needs $($wanted.Major).x, at least $wanted" $nodeFix }
}

if ($problems.Count -gt 0) {
  Write-Host "`nFix the problems above, close every VS Code window, open the project again and re-run Setup." -ForegroundColor Yellow
  exit 1
}

Invoke-Step 'C# packages' '.' { dotnet restore }
foreach ($folder in 'src/scheduler-web', 'tests/e2e', 'tests/report', 'tests/requirements', 'tests/code-coverage') {
  if (Test-Path "$folder/package.json") { Invoke-Step "npm packages: $folder" $folder { npm ci } }
}
Invoke-Step 'Test browser' 'tests/e2e' { npx playwright install chromium }

Write-Host "`nReady. Run the tests with Terminal > Run Task > Test." -ForegroundColor Green
