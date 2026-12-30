[Portfolio](../README.md) · [Lab](README.md)

# Scope and evidence handling

**Objective** — Determine whether a Windows endpoint investigation can connect a user session, file creation and outbound activity, then validate the effect of containment.

The project used one Azure VM under the operator's control. It combined recorded lab actions with tabletop cases. The [case index](../README.md) distinguishes those sources. The simulated tickets describe analyst decisions. Their counts do not measure attacks on this server.

| Acceptance criterion | Evidence |
|---|---|
| Confirm sensor and antivirus health | [Deployment validation](README.md) |
| Demonstrate a true match and a negative control | [Test results](../Detections/README.md) |
| Reconcile independent logs | [Offline check](../Detections/Replay/README.md) |
| Confirm release and recovery | [Response evidence](../Endpoint/Containment.md) |

## Publication boundary

Screenshots are selected and cropped. Tables are transcribed and minimized. Full investigation packages, raw Security logs, private workstation details, subscription identifiers and unredacted screenshots remain outside the repository. I used AI assistance to edit reports and prepare reproducible examples. The case summaries preserve the distinction between performed work and recommendations.

The lab excludes the separate Splunk project. No production monitoring coverage, production response times or Azure resource cleanup are claimed here.
