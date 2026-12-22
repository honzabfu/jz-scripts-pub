#requires -Version 5.1
<#
.SYNOPSIS
Lists existing AD objects created and changed within the given time window (inclusive).
.DESCRIPTION
The window runs from Since to Until; without Until, the current time is used.
If Since or Until has no time zone, local time is used. Output times are UTC.
whenChanged is local to the queried DC and also reflects creation and replication.
whenChanged holds only the last change, so an object changed in the window and
changed again after Until is not listed as changed.
The ExistingOnly switch limits the second list to objects created before Since.
Deleted objects are not included.
.PARAMETER Since
Start of the period (inclusive), e.g. '2026-03-01T08:00:00+01:00'.
.PARAMETER Until
End of the period (inclusive). Defaults to the current time.
.PARAMETER Server
Domain controller to query. Defaults to a discovered writable DC.
.PARAMETER ExcludeConfiguration
Search only the domain naming context. By default the configuration
naming context is searched too.
.PARAMETER IncludeConfiguration
Obsolete and ignored: the configuration naming context is now searched by default.
Kept so that existing calls keep working.
.PARAMETER ExistingOnly
List as changed only objects that were created before Since.
.PARAMETER CsvDirectory
Folder for CSV exports (semicolon-delimited, UTF-8). Created if it does not exist.
.EXAMPLE
.\Get-jzADChanges.ps1 -Since '2026-03-01T08:00:00+01:00' -CsvDirectory .\Report
.EXAMPLE
.\Get-jzADChanges.ps1 -Since '2026-03-01T08:00:00+01:00' -Until '2026-03-01T17:00:00+01:00' -ExcludeConfiguration
.NOTES
Author:  Jan Zak (honzabfu)
Date:    2026-12-21
Version: 1.2.0
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [datetimeoffset]$Since,
    [string]$Server,
    [switch]$ExcludeConfiguration,
    [Parameter(DontShow)]
    [switch]$IncludeConfiguration,
    [switch]$ExistingOnly,
    [string]$CsvDirectory,
    [datetimeoffset]$Until = [datetimeoffset]::Now
)
$ErrorActionPreference = 'Stop'
if ($Until -lt $Since) { throw "Until ($Until) is earlier than Since ($Since)." }
Import-Module ActiveDirectory
if (-not $Server) {
    $Server = (Get-ADDomainController -Discover -Writable).HostName | Select-Object -First 1
}
$root = Get-ADRootDSE -Server $Server
$dc = $root.dnsHostName
$bases = @($root.defaultNamingContext)
if (-not $ExcludeConfiguration) { $bases += $root.configurationNamingContext }
$utc = $Since.UtcDateTime
$untilUtc = $Until.UtcDateTime
$stamp = $utc.ToString('yyyyMMddHHmmss.0Z', [cultureinfo]::InvariantCulture)
$untilStamp = $untilUtc.ToString('yyyyMMddHHmmss.0Z', [cultureinfo]::InvariantCulture)
Write-Host "DC: $dc | Since (UTC): $($utc.ToString('u')) | Until (UTC): $($untilUtc.ToString('u'))"
$rows = @(
    foreach ($base in $bases) {
        $query = @{
            Server = $dc
            SearchBase = $base
            SearchScope = 'Subtree'
            LDAPFilter = "(|(&(whenCreated>=$stamp)(whenCreated<=$untilStamp))(&(whenChanged>=$stamp)(whenChanged<=$untilStamp)))"
            Properties = @('whenCreated','whenChanged')
            ResultPageSize = 500
        }
        Get-ADObject @query | ForEach-Object {
            [pscustomobject]@{
                CreatedUTC = $_.whenCreated.ToUniversalTime()
                ChangedUTC = $_.whenChanged.ToUniversalTime()
                Name = $_.Name
                ObjectClass = $_.ObjectClass
                DistinguishedName = $_.DistinguishedName
                ObjectGUID = $_.ObjectGUID
                DC = $dc
            }
        }
    }
)
$created = @($rows | Where-Object { $_.CreatedUTC -ge $utc -and $_.CreatedUTC -le $untilUtc } | Sort-Object CreatedUTC)
$modified = @($rows | Where-Object {
    $_.ChangedUTC -ge $utc -and $_.ChangedUTC -le $untilUtc -and (-not $ExistingOnly -or $_.CreatedUTC -lt $utc)
} | Sort-Object ChangedUTC)

if ($CsvDirectory) {
    [void][IO.Directory]::CreateDirectory($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($CsvDirectory))
    $run = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
}
function Show-ADChangeReport {
    param([string]$Title, [array]$Items)
    Write-Host "`n$Title ($($Items.Count))"
    $display = @($Items | Select-Object -Property @(@{n='CreatedUTC';e={$_.CreatedUTC.ToString('u')}},
        @{n='ChangedUTC';e={$_.ChangedUTC.ToString('u')}}, 'Name', 'ObjectClass', 'DistinguishedName', 'ObjectGUID', 'DC'))
    if ($CsvDirectory) {
        $path = Join-Path $CsvDirectory "$Title-$run.csv"
        if ($display.Count) {
            $display | Export-Csv -LiteralPath $path -Delimiter ';' -Encoding UTF8 -NoTypeInformation -NoClobber
        } else {
            'CreatedUTC;ChangedUTC;Name;ObjectClass;DistinguishedName;ObjectGUID;DC' |
                Out-File -LiteralPath $path -Encoding UTF8 -NoClobber
        }
        Write-Host $path
    }
    $display | Format-Table -Property @('CreatedUTC','ChangedUTC','ObjectClass','DistinguishedName') -Wrap | Out-Host
}
Show-ADChangeReport -Title 'Created' -Items $created
Show-ADChangeReport -Title 'Changed' -Items $modified
