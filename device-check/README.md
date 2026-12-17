# Device assignment check

Six laptops are ready for a rollout. The [shipping plan](plan.csv) and the [assignment export](assignments.csv) both list two devices for each team. Checking the totals alone would miss a swap between Finance and Support.

The [PowerShell script](Compare-DeviceAssignment.ps1) matches devices by serial number, so the order of the rows doesn’t matter. All records in this example are fictional. The script only reads local CSV files and returns PowerShell objects.

## Run the example

With Git and PowerShell installed, open PowerShell in a folder where you want to keep the example.

```powershell
git clone --depth 1 https://github.com/MrBroderick/MrBroderick.git
Set-Location ./MrBroderick/device-check
./Compare-DeviceAssignment.ps1
```

| Serial | Planned | Assigned | Result |
| --- | --- | --- | --- |
| DEMO-02 | Finance | Support | Team mismatch |
| DEMO-05 | Support | Finance | Team mismatch |

Before shipping, I’d check the labels on those two laptops against the approved plan. That tells me whether the physical labels or the assignment records need correction. The script leaves both files untouched.

## Try a change

In a copy of `assignments.csv`, change the team for `DEMO-02` to `Finance` and `DEMO-05` to `Support`. Save the copy as `corrected.csv` in the same folder, then run these two commands.

```powershell
./Compare-DeviceAssignment.ps1 -Assignments ./corrected.csv
./Compare-DeviceAssignment.ps1 -Assignments ./corrected.csv -IncludeMatches
```

The first command returns no rows when the files agree. The second shows all six devices with a result of `Match`.

## How it handles messy data

- Both files need a header row with `Serial` and `Team`. Extra columns are ignored. Empty files and missing values stop the comparison.
- Serial numbers stay as text to preserve leading zeroes. Comparisons ignore case and surrounding spaces.
- A serial in only one file is flagged as an unplanned device or a missing assignment. A duplicate calls for review, even if both entries name the same team.

Tested on Windows PowerShell 5.1 and PowerShell 7.
