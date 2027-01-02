#!/usr/bin/env bash
# Recreates the solution layout: projects, references, shared build settings, web app and e2e project.
# Existing files are never overwritten, so it is safe to re-run.
# Usage: ./scripts/scaffold.sh [target-directory]   (default: this repository)
# Requires: .NET SDK 10, Node 20.19+ (or 22.12+).
set -euo pipefail

ROOT="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
mkdir -p "$ROOT"
cd "$ROOT"

# write <path>: create a file from stdin, unless it already exists.
write() {
  if [ -e "$1" ]; then cat >/dev/null; return; fi
  mkdir -p "$(dirname "$1")"
  cat >"$1"
  echo "created $1"
}

# project <path> <sdk> [item...]: create a .csproj. An item is a project name or "pkg:<package>".
project() {
  local path="$1" sdk="$2" item
  shift 2
  {
    echo "<Project Sdk=\"$sdk\">"
    if [ $# -gt 0 ]; then
      printf '\n  <ItemGroup>\n'
      for item in "$@"; do
        case "$item" in
          pkg:*) echo "    <PackageReference Include=\"${item#pkg:}\" />" ;;
          *)
            case "$path" in
              src/*) echo "    <ProjectReference Include=\"..\\$item\\$item.csproj\" />" ;;
              *) echo "    <ProjectReference Include=\"..\\..\\src\\$item\\$item.csproj\" />" ;;
            esac ;;
        esac
      done
      printf '  </ItemGroup>\n'
    fi
    printf '\n</Project>\n'
  } | write "$path"
}

# ---- Shared standards ----
write global.json <<'JSON'
{
  "sdk": { "version": "10.0.400", "rollForward": "latestFeature" },
  "msbuild-sdks": { "Microsoft.Build.Sql": "2.4.0" }
}
JSON

write Directory.Build.props <<'XML'
<Project>

  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
    <!-- Known CVEs are judged by scripts/security-scan.sh, not by every local build. -->
    <WarningsNotAsErrors>NU1901;NU1902;NU1903;NU1904</WarningsNotAsErrors>
  </PropertyGroup>

</Project>
XML

write tests/Directory.Build.props <<'XML'
<Project>

  <Import Project="$([MSBuild]::GetPathOfFileAbove('Directory.Build.props', '$(MSBuildThisFileDirectory)../'))" />

  <PropertyGroup>
    <IsPackable>false</IsPackable>
    <IsTestProject>true</IsTestProject>
  </PropertyGroup>

  <ItemGroup>
    <PackageReference Include="Microsoft.NET.Test.Sdk" />
    <PackageReference Include="xunit" />
    <PackageReference Include="xunit.runner.visualstudio" />
    <PackageReference Include="coverlet.collector" />
    <PackageReference Include="Allure.Xunit" />
    <PackageReference Include="AwesomeAssertions" />
    <Using Include="Xunit" />
    <Using Include="AwesomeAssertions" />
    <Using Include="Allure.Net.Commons.Attributes" />
    <None Include="$(MSBuildThisFileDirectory)allureConfig.json" CopyToOutputDirectory="PreserveNewest" Visible="false" />
  </ItemGroup>

</Project>
XML

write tests/allureConfig.json <<'JSON'
{
  "allure": {
    "directory": "../../../../../TestResults/allure-results",
    "links": ["https://steevessaillant.atlassian.net/browse/{issue}"]
  }
}
JSON

write Directory.Packages.props <<'XML'
<Project>

  <PropertyGroup>
    <ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>
  </PropertyGroup>

  <ItemGroup Label="Application">
    <PackageVersion Include="Microsoft.Extensions.DependencyInjection.Abstractions" Version="10.0.16" />
    <PackageVersion Include="Microsoft.Extensions.Hosting" Version="10.0.16" />
    <PackageVersion Include="Swashbuckle.AspNetCore" Version="10.3.1" />
  </ItemGroup>

  <ItemGroup Label="Tests">
    <PackageVersion Include="Allure.Reqnroll" Version="2.15.0" />
    <PackageVersion Include="Allure.Xunit" Version="2.15.0" />
    <PackageVersion Include="AwesomeAssertions" Version="9.6.0" />
    <PackageVersion Include="coverlet.collector" Version="6.0.2" />
    <PackageVersion Include="Microsoft.AspNetCore.Mvc.Testing" Version="10.0.16" />
    <PackageVersion Include="Microsoft.NET.Test.Sdk" Version="17.11.1" />
    <PackageVersion Include="NSubstitute" Version="6.2.0" />
    <PackageVersion Include="Reqnroll.xUnit" Version="3.3.4" />
    <PackageVersion Include="xunit" Version="2.9.2" />
    <PackageVersion Include="xunit.runner.visualstudio" Version="2.8.2" />
  </ItemGroup>

</Project>
XML

# ---- Source projects ----
DI=pkg:Microsoft.Extensions.DependencyInjection.Abstractions
project src/Scheduler.Domain/Scheduler.Domain.csproj Microsoft.NET.Sdk
project src/Scheduler.Contracts/Scheduler.Contracts.csproj Microsoft.NET.Sdk
project src/Scheduler.Application/Scheduler.Application.csproj Microsoft.NET.Sdk Scheduler.Domain $DI
project src/Scheduler.Infrastructure/Scheduler.Infrastructure.csproj Microsoft.NET.Sdk Scheduler.Application $DI
project src/Scheduler.Api/Scheduler.Api.csproj Microsoft.NET.Sdk.Web \
  Scheduler.Application Scheduler.Contracts Scheduler.Infrastructure pkg:Swashbuckle.AspNetCore
project src/Scheduler.Worker/Scheduler.Worker.csproj Microsoft.NET.Sdk.Worker \
  Scheduler.Application Scheduler.Infrastructure pkg:Microsoft.Extensions.Hosting

write src/Scheduler.Api/Program.cs <<'CS'
var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();
app.Run();
CS

write src/Scheduler.Worker/Program.cs <<'CS'
var builder = Host.CreateApplicationBuilder(args);
builder.Build().Run();
CS

# ---- Database project (builds a .dacpac; holds the schema as SQL files) ----
write src/Scheduler.Database/Scheduler.Database.sqlproj <<'XML'
<Project>

  <Sdk Name="Microsoft.Build.Sql" />

  <PropertyGroup>
    <Name>Scheduler.Database</Name>
    <DSP>Microsoft.Data.Tools.Schema.Sql.Sql160DatabaseSchemaProvider</DSP>
    <ManagePackageVersionsCentrally>false</ManagePackageVersionsCentrally>
  </PropertyGroup>

</Project>
XML

write src/Scheduler.Database/Schemas/scheduling.sql <<'SQL'
CREATE SCHEMA [scheduling];
SQL

# ---- Test projects, one per pyramid layer ----
project tests/Scheduler.Domain.UnitTests/Scheduler.Domain.UnitTests.csproj Microsoft.NET.Sdk Scheduler.Domain
project tests/Scheduler.Application.UnitTests/Scheduler.Application.UnitTests.csproj Microsoft.NET.Sdk \
  Scheduler.Application pkg:NSubstitute
project tests/Scheduler.ArchitectureTests/Scheduler.ArchitectureTests.csproj Microsoft.NET.Sdk
project tests/Scheduler.Api.IntegrationTests/Scheduler.Api.IntegrationTests.csproj Microsoft.NET.Sdk \
  Scheduler.Api pkg:Microsoft.AspNetCore.Mvc.Testing pkg:Allure.Reqnroll pkg:Reqnroll.xUnit

# ---- Solution ----
if [ ! -f Scheduler.sln ]; then
  dotnet new sln -n Scheduler --format sln
  dotnet sln add src/*/*.csproj src/Scheduler.Database/Scheduler.Database.sqlproj --solution-folder src
  dotnet sln add tests/*/*.csproj --solution-folder tests
fi

# ---- Web app (React + TypeScript) ----
if [ ! -f src/scheduler-web/package.json ]; then
  (cd src && npm create vite@latest scheduler-web -- --template react-ts --no-interactive)
  (cd src/scheduler-web && npm install &&
    npm install -D vitest @vitest/coverage-v8 jsdom @testing-library/react @testing-library/jest-dom @testing-library/user-event \
      allure-vitest@3.17.0 allure-js-commons@3.17.0)
fi

# ---- End-to-end tests (Playwright + TypeScript) ----
write tests/e2e/package.json <<'JSON'
{
  "name": "scheduler-e2e",
  "private": true,
  "type": "module",
  "scripts": {
    "test": "bddgen && playwright test",
    "typecheck": "tsc --noEmit"
  },
  "devDependencies": {
    "@playwright/test": "1.63.0",
    "allure-js-commons": "3.17.0",
    "allure-playwright": "3.17.0",
    "@types/node": "^22.0.0",
    "playwright-bdd": "10.0.0",
    "typescript": "~5.9.0"
  }
}
JSON
[ -f tests/e2e/package-lock.json ] || (cd tests/e2e && npm install)

# ---- Test report (Allure) ----
write tests/report/package.json <<'JSON'
{
  "name": "scheduler-test-report",
  "private": true,
  "type": "module",
  "devDependencies": {
    "@cucumber/html-formatter": "23.1.0",
    "allure": "3.34.1"
  }
}
JSON
write tests/report/allurerc.mjs <<'JS'
import { defineConfig } from 'allure'

export default defineConfig({
  name: 'Scheduler test report',
  output: '../../TestResults/allure-report',
  historyPath: '../../TestResults/allure-history.jsonl',
  plugins: {
    awesome: {
      options: {
        singleFile: true,
        groupBy: ['layer', 'epic', 'feature', 'story'],
        charts: [
          { type: 'testingPyramid', title: 'Test pyramid', layers: ['unit', 'integration', 'e2e'] },
          { type: 'currentStatus', title: 'Current status' },
          { type: 'durations', title: 'Durations by layer', groupBy: 'layer' },
          { type: 'statusDynamics', title: 'Results over time' },
          { type: 'durationDynamics', title: 'Duration over time' },
        ],
      },
    },
  },
})
JS
[ -f tests/report/package-lock.json ] || (cd tests/report && npm install)

echo "Scaffold ready in $ROOT"
