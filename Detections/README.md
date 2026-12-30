[Portfolio](../README.md)

# Defender custom detections

Run each linked query separately. Both rules target `vm-endpoint-01` in KQL even though the portal scope showed all devices. Both used Medium severity, the Collection category and incident correlation.

| Saved KQL | Alert title | What triggers a match |
|---|---|---|
| [SOC-LAB-008](KQL/SOC-LAB-008-Suspicious-Data-Staging.kql) | Suspicious Data Staging Activity | A cmd.exe command line contains the lab marker INV008-LAB. |
| [DET-002](KQL/DET-002-Archive-Followed-By-Network-Activity.kql) | Potential Data Staging Followed by Network Activity | A process writes a ZIP, launches a child and that child makes a successful connection within five minutes of the ZIP event. |

## Why I changed the detection

The [continuous marker rule](Evidence/082.png) checked whether the lab generated an alert. On December 23, PowerShell PID 6328 launched cmd.exe PID 5548 to write the completion marker. The [marker alert](Evidence/083.png) carried the staging labels T1074 and T1074.001. An echo command alone would satisfy this query even if no ZIP existed.

DET-002 checks the sequence directly. It adds T1560 and T1560.001 to the staging labels. The five minutes constrain event order and elapsed time. The exact rule schedule was not captured. The saved query has no one-hour filter.

## DET-002 validation

[Final validation query](KQL/DET-002-validation.kql) reproduces the KQL embedded in the December 28 Advanced Hunting link, normalized to UTF-8 and LF. The last line isolates Final_Validation.zip. [Reusable hunt](KQL/archive-network.kql) keeps the same joins, grouping and five-minute condition and removes the trailing test-only steps. Neither file is an export of the portal rule settings. Both use the portal time picker. For a replay, select the relevant retained data and adjust the device name in all three inputs.

The first join matches the ZIP writer to the parent of a newly created process. The second joins that child to its own network event. The test used curl, but the query accepts any child executable. A long-lived shell could perform unrelated actions within the window. Review the command and destination before escalating.

| Historical run | Observed outcome | Lesson |
|---|---|---|
| Dec 23 · Business_Records.zip | Three connections and three initial alert IDs | Group by archive to reduce repeated alerts. |
| Dec 25 · Validation_Positive.zip | One connection after 16 seconds. Evidence appeared on an existing alert ID. | Compare AlertEvidence and AlertInfo before counting new alerts. |
| Dec 27 · Negative_Archive.zip | Both requests shared parent PID 6148. Two matches. | This test inadvertently met the detection condition. |
| Dec 27 · Isolated_Archive.zip | Archive writer 944 and curl parent 5388. Zero matches. | A separate shell supplied a valid negative control. |
| Dec 28 · Final_Validation.zip | Five connections, one grouped row and one observed alert | The grouped result retained the five commands. |

[Unmatched curl](KQL/unmatched-curl.kql) preserves the logic run during a separate connectivity test. The leftanti join returned PID 1860. It checks for any matching network row. Missing keys or a narrow time window can also produce unmatched rows. Review the [firewall evidence](Replay/Evidence/correlation.csv) before interpreting the result.

### From individual alerts to grouped results

[Three initial alerts](Evidence/detection.png) appeared for the December 23 run. On December 28 the [grouped result](Evidence/DET-002-validation.csv) recorded five destination IPs and the queue showed one alert. These were different test runs, so the counts do not establish a production alert reduction rate.

![December 28 alert queue showing one medium alert](Evidence/final.png)

## Interpreting a result

1. Find a ZIP creation and retain the writing process ID and start time.
2. On the same device, match a child whose parent has that exact identity. Require the child to start after or at archive creation.
3. Match successful network events to the child instance. Require the event to occur after or at child creation and within five minutes of the ZIP.
4. Group by archive event and parent. The latest network row supplies the timestamp and report ID. The command, address and PID sets are independent. Return to individual events for attribution.

The rule can match a legitimate backup followed by unrelated traffic from a sibling workflow in the same shell. It misses pre-existing processes, direct connections by the archive writer and events missing join keys. It has no upload or public-address condition. A connection count measures matching rows. A single connection can match multiple nearby archive creations.

[Session and tool pivots](KQL/session-tools.kql) is an adapted read-only hunt. It matches exact process names and can miss renamed tools. I have not run this adaptation in the lab.

## Additional seven-day hunts

[7-Zip](KQL/7zip.kql) checks for the exact executable name and retains parent command lines. [AnyDesk](KQL/anydesk.kql) searches for the product name anywhere in the filename. Both cover all devices in the selected scope. These are investigative queries. No matches are claimed for either tool.

## Investigate a gap in the network results

[Read the hunt](Missing-connection.md) or [run the local comparison](Replay/README.md). The three requests in this later test were separate from the five connections in the staged archive test.
