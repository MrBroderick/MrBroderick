# Compare a shipment plan with an assignment export. Both CSVs use Serial,Team.
[CmdletBinding()]
param(
    [string] $Plan,
    [string] $Assignments,
    [switch] $IncludeMatches
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (-not $Plan) { $Plan = Join-Path $PSScriptRoot 'plan.csv' }
if (-not $Assignments) { $Assignments = Join-Path $PSScriptRoot 'assignments.csv' }

function Import-AssignmentIndex {
    param([string] $Path)

    $index = @{}
    $record = 0
    foreach ($row in (Import-Csv -LiteralPath $Path -Encoding UTF8)) {
        $record++
        foreach ($field in 'Serial', 'Team') {
            if ($field -notin $row.PSObject.Properties.Name -or
                [string]::IsNullOrWhiteSpace($row.$field)) {
                throw "Missing $field in data record $record of $Path"
            }
        }

        # Keep every value so a duplicate never silently replaces an assignment.
        $serial = $row.Serial.Trim().ToUpperInvariant()
        if (-not $index.ContainsKey($serial)) {
            $index[$serial] = [System.Collections.Generic.List[string]]::new()
        }
        $index[$serial].Add($row.Team.Trim())
    }
    if ($record -eq 0) { throw "No data records in $Path" }
    return $index
}

$planned = Import-AssignmentIndex -Path $Plan
$actual = Import-AssignmentIndex -Path $Assignments
$serials = @($planned.Keys) + @($actual.Keys) | Sort-Object -Unique

foreach ($serial in $serials) {
    $expected = $planned[$serial]
    $assigned = $actual[$serial]
    $issues = @()

    if ($null -eq $expected) { $issues += 'Unplanned device' }
    elseif ($expected.Count -gt 1) { $issues += 'Duplicate in plan' }

    if ($null -eq $assigned) { $issues += 'Missing assignment' }
    elseif ($assigned.Count -gt 1) { $issues += 'Duplicate in assignments' }

    # Comparing teams is meaningful only when each file has one unique match.
    if ($issues.Count -eq 0 -and $expected[0] -ne $assigned[0]) {
        $issues += 'Team mismatch'
    }
    if ($issues.Count -eq 0 -and -not $IncludeMatches) { continue }

    [pscustomobject]@{
        Serial   = $serial
        Planned  = $expected -join ', '
        Assigned = $assigned -join ', '
        Result   = if ($issues.Count) { $issues -join ' / ' } else { 'Match' }
    }
}
