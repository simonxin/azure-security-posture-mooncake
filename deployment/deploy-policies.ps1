<#
.SYNOPSIS
    Deploy CSPM custom policy definitions and initiative to Azure China subscription.
.DESCRIPTION
    Creates or updates all custom policy definitions (tag-based + not-applicable)
    and the CSPM Security Benchmark initiative (policy set definition).
.PARAMETER SubscriptionId
    Target Azure China subscription ID.
.PARAMETER DefinitionsPath
    Path to the policy definitions directory. Defaults to ../policy/definitions relative to script.
.PARAMETER InitiativePath
    Path to the initiative JSON file. Defaults to ../policy/initiative/cspm-security-benchmark.json.
.PARAMETER WhatIf
    Preview changes without applying.
.EXAMPLE
    .\deploy-policies.ps1 -SubscriptionId "00000000-0000-0000-0000-000000000000"
#>
param(
    [Parameter(Mandatory)]
    [string]$SubscriptionId,

    [string]$DefinitionsPath,

    [string]$InitiativePath,

    [switch]$WhatIf
)

$ErrorActionPreference = "Stop"

# Resolve paths
$scriptDir = $PSScriptRoot
if (-not $DefinitionsPath) {
    $DefinitionsPath = Join-Path $scriptDir "..\policy\definitions"
}
if (-not $InitiativePath) {
    $InitiativePath = Join-Path $scriptDir "..\policy\initiative\cspm-security-benchmark.json"
}

$DefinitionsPath = Resolve-Path $DefinitionsPath
$InitiativePath = Resolve-Path $InitiativePath

# Authenticate
try {
    $context = Get-AzContext
    if (-not $context -or $context.Subscription.Id -ne $SubscriptionId) {
        Write-Verbose "Setting subscription context to $SubscriptionId"
        Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    }
}
catch {
    Write-Error "Failed to set Azure context. Please run Connect-AzAccount -Environment AzureChinaCloud first. Error: $_"
    return
}

# Deploy policy definitions
$folders = @("tag-based", "not-applicable")
$deployedCount = 0
$errorCount = 0

foreach ($folder in $folders) {
    $folderPath = Join-Path $DefinitionsPath $folder
    if (-not (Test-Path $folderPath)) {
        Write-Verbose "Skipping $folder - directory not found"
        continue
    }

    $files = Get-ChildItem $folderPath -Filter "*.json"
    Write-Verbose "Processing $($files.Count) policies in $folder/"

    foreach ($file in $files) {
        try {
            $policy = Get-Content $file.FullName -Raw | ConvertFrom-Json
            $policyName = $policy.name

            if ($WhatIf) {
                Write-Verbose "[WhatIf] Would deploy policy: $policyName ($($policy.properties.displayName))"
                $deployedCount++
                continue
            }

            $existing = Get-AzPolicyDefinition -Name $policyName -SubscriptionId $SubscriptionId -ErrorAction SilentlyContinue

            $params = @{
                Name             = $policyName
                DisplayName      = $policy.properties.displayName
                Description      = $policy.properties.description
                Policy           = ($policy.properties.policyRule | ConvertTo-Json -Depth 20)
                Parameter        = ($policy.properties.parameters | ConvertTo-Json -Depth 20)
                Mode             = $policy.properties.mode
                SubscriptionId   = $SubscriptionId
            }

            if ($existing) {
                Write-Verbose "Updating policy: $policyName"
                Set-AzPolicyDefinition @params | Out-Null
            }
            else {
                Write-Verbose "Creating policy: $policyName"
                New-AzPolicyDefinition @params | Out-Null
            }

            $deployedCount++
        }
        catch {
            Write-Warning "Failed to deploy $($file.Name): $_"
            $errorCount++
        }
    }
}

Write-Verbose "Policy definitions: $deployedCount deployed, $errorCount errors"

# Deploy initiative
if (Test-Path $InitiativePath) {
    try {
        $initiative = Get-Content $InitiativePath -Raw | ConvertFrom-Json
        $initName = $initiative.name

        if ($WhatIf) {
            Write-Verbose "[WhatIf] Would deploy initiative: $initName ($($initiative.properties.displayName))"
        }
        else {
            $existing = Get-AzPolicySetDefinition -Name $initName -SubscriptionId $SubscriptionId -ErrorAction SilentlyContinue

            $initParams = @{
                Name              = $initName
                DisplayName       = $initiative.properties.displayName
                Description       = $initiative.properties.description
                PolicyDefinition  = ($initiative.properties.policyDefinitions | ConvertTo-Json -Depth 20)
                SubscriptionId    = $SubscriptionId
            }

            if ($initiative.properties.parameters) {
                $initParams.Parameter = ($initiative.properties.parameters | ConvertTo-Json -Depth 20)
            }

            if ($existing) {
                Write-Verbose "Updating initiative: $initName"
                Set-AzPolicySetDefinition @initParams | Out-Null
            }
            else {
                Write-Verbose "Creating initiative: $initName"
                New-AzPolicySetDefinition @initParams | Out-Null
            }

            Write-Verbose "Initiative deployed: $initName"
        }
    }
    catch {
        Write-Error "Failed to deploy initiative: $_"
    }
}

Write-Verbose "`nDeployment complete. Policies: $deployedCount, Errors: $errorCount"
