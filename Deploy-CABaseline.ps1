#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Identity.SignIns
<#
.SYNOPSIS
    Deploys a baseline set of Conditional Access policies in REPORT-ONLY mode.

.DESCRIPTION
    Creates three policies (plus one named location) in a LAB tenant:
      CA001  Block legacy authentication
      CA002  Block sign-ins from outside the allowed countries
      CA003  Require a compliant device for Microsoft 365 apps

    Safety rules built in:
      * Policies are created report-only (or disabled). This script never enforces.
      * A break-glass group is required and excluded from every policy.
      * Policies that already exist (same display name) are skipped, so it is safe to re-run.
      * Supports -WhatIf so you can preview before creating anything.

.PARAMETER BreakGlassGroupId
    Object ID of the group that holds your emergency-access accounts.

.PARAMETER AllowedCountries
    Two-letter country codes that are allowed to sign in. Default: US.

.PARAMETER State
    'enabledForReportingButNotEnforced' (default, report-only) or 'disabled'.

.EXAMPLE
    .\Deploy-CABaseline.ps1 -BreakGlassGroupId 00000000-0000-0000-0000-000000000000 -WhatIf

.NOTES
    Scopes: Policy.ReadWrite.ConditionalAccess, Policy.Read.All, Application.Read.All
    Licensing: Conditional Access needs Microsoft Entra ID P1 or higher
    (included with Microsoft 365 Business Premium).
    Streaming tip: this script does not print tenant IDs, but check your screen anyway.
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$')]
    [string]$BreakGlassGroupId,

    [ValidatePattern('^[A-Za-z]{2}$')]
    [string[]]$AllowedCountries = @('US'),

    [ValidateSet('enabledForReportingButNotEnforced', 'disabled')]
    [string]$State = 'enabledForReportingButNotEnforced'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function New-CAPolicyIfMissing {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$DisplayName,
        [Parameter(Mandatory)][hashtable]$Body
    )

    $existing = Get-MgIdentityConditionalAccessPolicy -All |
        Where-Object { $_.DisplayName -eq $DisplayName }

    if ($existing) {
        Write-Host "SKIP  $DisplayName (already exists)"
        return
    }

    if ($PSCmdlet.ShouldProcess($DisplayName, "Create Conditional Access policy ($State)")) {
        New-MgIdentityConditionalAccessPolicy -BodyParameter $Body | Out-Null
        Write-Host "OK    $DisplayName created ($State)"
    }
}

Connect-MgGraph -Scopes 'Policy.ReadWrite.ConditionalAccess', 'Policy.Read.All', 'Application.Read.All' -NoWelcome
Write-Host 'Connected to Microsoft Graph.'

# Every policy excludes the break-glass group so you can never lock yourself out.
$users = @{
    includeUsers  = @('All')
    excludeGroups = @($BreakGlassGroupId)
}

# --- CA001: Block legacy authentication ---------------------------------------
New-CAPolicyIfMissing -DisplayName 'CA001 - Block legacy authentication' -Body @{
    displayName   = 'CA001 - Block legacy authentication'
    state         = $State
    conditions    = @{
        clientAppTypes = @('exchangeActiveSync', 'other')
        applications   = @{ includeApplications = @('All') }
        users          = $users
    }
    grantControls = @{ operator = 'OR'; builtInControls = @('block') }
}

# --- CA002: Block sign-ins from outside allowed countries ---------------------
$locationName = 'CA - Allowed countries'
$location = Get-MgIdentityConditionalAccessNamedLocation -All |
    Where-Object { $_.DisplayName -eq $locationName }

if (-not $location) {
    if ($PSCmdlet.ShouldProcess($locationName, 'Create named location')) {
        $location = New-MgIdentityConditionalAccessNamedLocation -BodyParameter @{
            '@odata.type'                     = '#microsoft.graph.countryNamedLocation'
            displayName                       = $locationName
            countriesAndRegions               = @($AllowedCountries | ForEach-Object { $_.ToUpper() })
            includeUnknownCountriesAndRegions = $false
        }
    }
}

if ($location) {
    New-CAPolicyIfMissing -DisplayName 'CA002 - Block sign-ins outside allowed countries' -Body @{
        displayName   = 'CA002 - Block sign-ins outside allowed countries'
        state         = $State
        conditions    = @{
            applications = @{ includeApplications = @('All') }
            users        = $users
            locations    = @{
                includeLocations = @('All')
                excludeLocations = @($location.Id)
            }
        }
        grantControls = @{ operator = 'OR'; builtInControls = @('block') }
    }
}
else {
    Write-Host 'PREVIEW  CA002 skipped because the named location was not created (-WhatIf).'
}

# --- CA003: Require a compliant device for Microsoft 365 apps -----------------
New-CAPolicyIfMissing -DisplayName 'CA003 - Require compliant device for Microsoft 365' -Body @{
    displayName   = 'CA003 - Require compliant device for Microsoft 365'
    state         = $State
    conditions    = @{
        applications = @{ includeApplications = @('Office365') }
        users        = $users
    }
    grantControls = @{ operator = 'OR'; builtInControls = @('compliantDevice') }
}

Write-Host ''
Write-Host 'Done. Review results in Entra admin center > Conditional Access > Insights and reporting before enforcing anything.'
