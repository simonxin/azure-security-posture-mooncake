<#
.SYNOPSIS
    Deploy the Security Posture workbook to Azure China.
.DESCRIPTION
    Deploys or updates the CSPM compliance workbook as an Azure Workbook resource.
.PARAMETER SubscriptionId
    Target Azure China subscription ID.
.PARAMETER ResourceGroup
    Resource group for the workbook.
.PARAMETER Location
    Azure region. Defaults to chinaeast2.
.PARAMETER WorkbookPath
    Path to workbook JSON. Defaults to ../workbook/security-posture-workbook.json.
.PARAMETER WorkbookName
    Workbook resource GUID. Auto-generated if not specified.
.EXAMPLE
    .\deploy-workbook.ps1 -SubscriptionId "<sub-id>" -ResourceGroup "security-rg" -Location "chinaeast2"
#>
param(
    [Parameter(Mandatory)]
    [string]$SubscriptionId,

    [Parameter(Mandatory)]
    [string]$ResourceGroup,

    [string]$Location = "chinaeast2",

    [string]$WorkbookPath,

    [string]$WorkbookName
)

$ErrorActionPreference = "Stop"

# Resolve paths
$scriptDir = $PSScriptRoot
if (-not $WorkbookPath) {
    $WorkbookPath = Join-Path $scriptDir "..\workbook\security-posture-workbook.json"
}
$WorkbookPath = Resolve-Path $WorkbookPath

if (-not $WorkbookName) {
    $WorkbookName = [guid]::NewGuid().ToString()
    Write-Verbose "Generated workbook name: $WorkbookName"
}

# Read workbook content
try {
    $wbContent = Get-Content $WorkbookPath -Raw -Encoding UTF8
    $null = $wbContent | ConvertFrom-Json -Depth 100
    Write-Verbose "Workbook JSON validated ($($wbContent.Length) chars)"
}
catch {
    Write-Error "Invalid workbook JSON: $_"
    return
}

# Get access token
try {
    $tokenResult = Get-AzAccessToken -ResourceUrl "https://management.chinacloudapi.cn" -AsSecureString
    $token = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($tokenResult.Token)
    )
}
catch {
    Write-Error "Failed to get access token. Please run Connect-AzAccount -Environment AzureChinaCloud first. Error: $_"
    return
}

# Deploy workbook
try {
    $body = @{
        location   = $Location
        kind       = "shared"
        properties = @{
            displayName    = "Security Posture Management"
            serializedData = $wbContent
            sourceId       = "azure monitor"
            category       = "security"
        }
    } | ConvertTo-Json -Depth 5

    $uri = "https://management.chinacloudapi.cn/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Insights/workbooks/${WorkbookName}?api-version=2022-04-01"

    $response = Invoke-RestMethod -Uri $uri -Method Put -Body $body `
        -Headers @{ Authorization = "Bearer $token"; "Content-Type" = "application/json" }

    Write-Verbose "Workbook deployed successfully"
    Write-Verbose "  Name: $($response.properties.displayName)"
    Write-Verbose "  ID:   $($response.id)"
    Write-Verbose "  URL:  https://portal.azure.cn/#@/resource$($response.id)"
}
catch {
    Write-Error "Failed to deploy workbook: $_"
}
