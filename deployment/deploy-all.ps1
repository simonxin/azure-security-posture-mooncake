<#
.SYNOPSIS
    Full deployment: policies + initiative + workbook.
.DESCRIPTION
    Orchestrates deployment of all CSPM components to Azure China subscription.
.PARAMETER SubscriptionId
    Target Azure China subscription ID.
.PARAMETER ResourceGroup
    Resource group for the workbook.
.PARAMETER Location
    Azure region. Defaults to chinaeast2.
.PARAMETER SkipPolicies
    Skip policy deployment.
.PARAMETER SkipWorkbook
    Skip workbook deployment.
.EXAMPLE
    .\deploy-all.ps1 -SubscriptionId "<sub-id>" -ResourceGroup "security-rg"
#>
param(
    [Parameter(Mandatory)]
    [string]$SubscriptionId,

    [Parameter(Mandatory)]
    [string]$ResourceGroup,

    [string]$Location = "chinaeast2",

    [switch]$SkipPolicies,

    [switch]$SkipWorkbook
)

$ErrorActionPreference = "Stop"
$scriptDir = $PSScriptRoot

# Step 1: Deploy policies and initiative
if (-not $SkipPolicies) {
    Write-Verbose "=== Step 1: Deploying policies and initiative ==="
    & "$scriptDir\deploy-policies.ps1" -SubscriptionId $SubscriptionId -Verbose:$VerbosePreference
}
else {
    Write-Verbose "=== Step 1: Skipped (policies) ==="
}

# Step 2: Deploy workbook
if (-not $SkipWorkbook) {
    Write-Verbose "=== Step 2: Deploying workbook ==="
    & "$scriptDir\deploy-workbook.ps1" -SubscriptionId $SubscriptionId -ResourceGroup $ResourceGroup -Location $Location -Verbose:$VerbosePreference
}
else {
    Write-Verbose "=== Step 2: Skipped (workbook) ==="
}

Write-Verbose "=== Deployment complete ==="
