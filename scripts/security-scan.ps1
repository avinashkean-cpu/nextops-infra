<#
.SYNOPSIS
  Runs local Terraform formatting, validation, TFLint, Checkov, and Trivy security scans.
#>
$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $RepoRoot

try {
  Write-Host "=== 1. Terraform Format Check ===" -ForegroundColor Cyan
  terraform fmt -check -recursive
  if ($LASTEXITCODE -ne 0) { throw "terraform fmt failed." }

  foreach ($envName in @("dev", "qa", "prod")) {
    Write-Host "=== 2. Terraform Validate ($envName) ===" -ForegroundColor Cyan
    Push-Location (Join-Path $RepoRoot "environment\$envName")
    try {
      terraform init -backend=false -input=false | Out-Null
      if ($LASTEXITCODE -ne 0) { throw "terraform init failed for $envName." }
      terraform validate
      if ($LASTEXITCODE -ne 0) { throw "terraform validate failed for $envName." }
    } finally {
      Pop-Location
    }
  }

  if (Get-Command tflint -ErrorAction SilentlyContinue) {
    Write-Host "=== 3. TFLint Recursive Scan ===" -ForegroundColor Cyan
    tflint --init --config="$RepoRoot\.tflint.hcl"
    tflint --recursive --config="$RepoRoot\.tflint.hcl"
    if ($LASTEXITCODE -ne 0) { throw "tflint failed." }
  } else {
    Write-Warning "tflint not found in PATH; skipping."
  }

  if (Get-Command checkov -ErrorAction SilentlyContinue) {
    Write-Host "=== 4. Checkov Security Scan ===" -ForegroundColor Cyan
    checkov --config-file "$RepoRoot\.checkov.yaml"
    if ($LASTEXITCODE -ne 0) { throw "checkov failed." }
  } else {
    Write-Warning "checkov not installed locally; runs automatically in CI (.github/workflows/terraform-security.yml)."
  }

  if (Get-Command trivy -ErrorAction SilentlyContinue) {
    Write-Host "=== 5. Trivy Config & Secret Scan ===" -ForegroundColor Cyan
    trivy config --config "$RepoRoot\trivy.yaml" "$RepoRoot"
    if ($LASTEXITCODE -ne 0) { throw "trivy failed." }
  } else {
    Write-Warning "trivy not installed locally; runs automatically in CI (.github/workflows/terraform-security.yml)."
  }

  Write-Host "`nAll available local checks passed!" -ForegroundColor Green
} finally {
  Pop-Location
}
