#Requires -Modules Microsoft.Graph.Authentication
<#
.SYNOPSIS
    Exports Conditional Access policies to JSON and makes a sanitized copy for GitHub.

.DESCRIPTION
    Writes two copies of each policy:
      .\exports   RAW copy. Contains real IDs. Git-ignored. Never commit or show on stream.
      .\policies  SANITIZED copy. Removes id and timestamps and replaces every GUID with zeros.

    ALWAYS open the sanitized files and read them before committing. Policy names or
    descriptions can still contain company-specific wording.

.EXAMPLE
    .\Export-CAPolicies.ps1

.NOTES
    Scope: Policy.Read.All. PowerShell 7 recommended (clean UTF-8 output).
#>

[CmdletBinding()]
param(
    [string]$RawPath = '.\exports',
    [string]$SanitizedPath = '.\policies'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Connect-MgGraph -Scopes 'Policy.Read.All' -NoWelcome

foreach ($path in @($RawPath, $SanitizedPath)) {
    if (-not (Test-Path $path)) { New-Item -ItemType Directory -Path $path | Out-Null }
}

# Page through all policies
$uri = 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies'
$policies = @()
while ($uri) {
    $page = Invoke-MgGraphRequest -Method GET -Uri $uri
    $policies += $page.value
    $uri = if ($page.ContainsKey('@odata.nextLink')) { $page['@odata.nextLink'] } else { $null }
}

$guidPattern = '[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}'
$emptyGuid = '00000000-0000-0000-0000-000000000000'

foreach ($policy in $policies) {
    $safeName = ($policy.displayName -replace '[^\w\-]+', '-').Trim('-')

    # Raw copy (git-ignored)
    $policy | ConvertTo-Json -Depth 20 |
        Set-Content -Path (Join-Path $RawPath "$safeName.json") -Encoding utf8

    # Sanitized copy (safe to review and commit)
    foreach ($key in 'id', 'createdDateTime', 'modifiedDateTime') {
        if ($policy.ContainsKey($key)) { $policy.Remove($key) }
    }
    $clean = ($policy | ConvertTo-Json -Depth 20) -replace $guidPattern, $emptyGuid
    Set-Content -Path (Join-Path $SanitizedPath "$safeName.json") -Value $clean -Encoding utf8
}

Write-Host "Exported $($policies.Count) policies."
Write-Host "Review every file in $SanitizedPath before committing."
