[Portfolio](../README.md) · [Detections](README.md)

# Hunt | Which outbound request is missing?

**Hypothesis.** Each of three test processes should have a matching Defender network event. I used the December 28 window from 19:41 to 19:46 UTC on one host.

- The [original anti-join](KQL/unmatched-curl.kql) returned PID 1860.
- A broader search for that PID, source port 57208, destination address or hostname returned no matching row in the interval.
- Windows Security recorded the request arguments. Windows Firewall logged outbound TCP/443. The command returned HTTP 200.

The request succeeded. Its corresponding network row was absent from the returned Defender results. This observation does not distinguish a collection issue from an ingestion or query issue. On recurrence, save exact timestamps and the source port, compare a later query, then check host reporting health before changing any detection thresholds.

[Run the offline comparison](Replay/README.md)
