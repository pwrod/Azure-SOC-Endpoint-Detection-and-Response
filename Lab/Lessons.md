[Portfolio](../README.md) · [Lab](README.md)

# What I changed after testing

| Observation | Adjustment |
|---|---|
| A supposed negative test generated two matches because the same shell performed both actions. | I used separate PowerShell processes and verified their PIDs before repeating the test. |
| Two PIDs had different owners within minutes. | I included process creation time and device identity in both joins. |
| A command-line search for cmd.exe also matched dsregcmd.exe. | For executable-name fields I now use exact case-insensitive comparisons. |
| A later snapshot missed short-lived processes. | I started with historical event 4688 and used the live process snapshot as corroboration. |
| A local check first ran on the analysis workstation. | I added a target-host check to the [baseline helper](baseline.ps1). |
| Isolation removed my RDP session. | I kept an authenticated Serial Console session open and verified recovery from the management portal. |

Next time I would collect action submission and completion timestamps at second-level precision, then record the first successful reconnect separately. The current screenshots establish an approximate interval between status updates.
