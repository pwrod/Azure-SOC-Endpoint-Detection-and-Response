[Portfolio](../README.md) · [OSINT](README.md)

# INV-005 · Threat actor intelligence and attribution

**ALT-005 · Simulated identity and endpoint alert · High priority**

**Decision.** Escalate a possible takeover of a Helpdesk Administrator account. A new authentication method preceded a sign-in from an unfamiliar device by two minutes and 35 seconds. I would verify the reset before assuming the remote session was authorized. Attribution remains unresolved.

| Scope | Scenario detail |
|---|---|
| Account | `j.smith` · IT Support · Helpdesk Administrator |
| Endpoint | `WS-IT-014` · Windows 11 |
| Sources | Simulated identity and endpoint monitoring |
| Response state | No remediation confirmed |

## Identity and endpoint timeline

| UTC | Event | Investigative significance |
|---|---|---|
| 09:02:00 | Help desk ticket created | Retrieve the request and identity verification record. |
| 09:08:14 | Password reset | Identify the approving operator. |
| 09:10:32 | Authentication method removed | Identify the removed method and initiating session. |
| 09:12:47 | New method registered | Verify who controls the replacement. |
| 09:15:22 | Successful sign-in from an unseen device | Compare device identity and session context with the request. |
| 09:18:09 | Microsoft 365 sign-in | Review the resources accessed. |
| 09:23:41 | Directory user enumeration | Check whether the activity fits the support task. |
| 09:31:02 | explorer.exe launched AnyDesk.exe | Verify remote support approval and session history. |
| 09:34:18 | AnyDesk.exe launched cmd.exe | Determine who controlled the session. |
| 09:34:21 | cmd.exe launched whoami.exe | Account discovery is plausible. |
| 09:34:27 | cmd.exe launched net.exe | Arguments are needed to identify the operation. |
| 09:36:42 | cmd.exe launched 7z.exe | Search for actual archive writes and subsequent transfers. |

## Comparing the scenario with public reporting

| Source | Relevant research | Limit in this case |
|---|---|---|
| [CISA joint advisory](https://www.cisa.gov/news-events/cybersecurity-advisories/aa23-320a) | Scattered Spider reporting describes help desk targeting and use of legitimate remote tools. | A ticket alone does not show impersonation. |
| [MITRE ATT&CK G1015](https://attack.mitre.org/groups/G1015/) | The group profile provided a reference for comparing social engineering and remote access behavior. | The tool names are common in administrative work. |
| [Microsoft Threat Intelligence](https://www.microsoft.com/en-us/security/blog/2023/10/25/octo-tempest-crosses-boundaries-to-facilitate-extortion-encryption-and-destruction/) | Microsoft described overlapping Octo Tempest activity involving social engineering and financial extortion. | No extortion demand, SIM swap or actor-specific infrastructure appeared in the ticket. |

![EVD-077 · Microsoft research used in the comparison](Evidence/077.png)

## Competing explanations and next steps

An authorized support technician could reset a password, enroll a replacement method and use AnyDesk. An attacker posing as the user could produce the same sequence. The key question is whether the requester, new authentication method and remote session were all authorized.

I would contact the account owner through a trusted channel, preserve the help desk and authentication records, then correlate sign-in and remote session identifiers. The sequence alone cannot tie the cloud sign-in to the person controlling AnyDesk. If unauthorized, escalate to identity response, revoke active sessions and verify recovery methods.

For the endpoint review I prepared separate [AnyDesk](../Detections/KQL/anydesk.kql) and [7-Zip](../Detections/KQL/7zip.kql) hunts. Their seven-day windows require retained telemetry for the period under review. Neither query establishes that this tabletop activity occurred on the Azure VM.
