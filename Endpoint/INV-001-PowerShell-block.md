[Portfolio](../README.md) · [Endpoint](README.md)

# INV-001 | Did Defender intervene in the PowerShell test?

**Controlled endpoint exercise · December 9, 2026 · Block observed**

I matched the Defender alert tree against the local Defender Operational log. The [process tree](Evidence/behavior.png) shows Explorer launching PowerShell PID 3688. Two descendant PowerShell instances, 1792 and 5868, appear alongside the blocked BmTestOfflineUI behavior.

| Evidence | Observation | Significance |
|---|---|---|
| EVD-060 | Events 1116 and 1117. The action record names PowerShell and both PIDs. | Local antivirus identified the controlled behavior and recorded remediation. |
| EVD-062 | The portal labeled the behavior blocked with low alert severity. | The cloud record preserves the parent and child context. |

The local threat severity was Severe. The portal's Low alert severity describes a different field. I used the behavior name, device and process IDs to connect the records. I did not infer a second infection from two process references. The available records support a successful control test. They do not establish remediation of any unrelated threat.
