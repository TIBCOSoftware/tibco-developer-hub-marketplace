# Example prompts

Describe what you want in plain language. Agents with Agent Skills support pick the matching skill
from its description; with other agents, add *"use the tibco-… skill"* or *"follow AGENTS.md"*.

!!! info "Nothing changes without your confirmation"
    Skills that change something always show you the plan and the exact target, and wait for your
    confirmation.

## Connect and explore

| Prompt | Skill |
|--------|-------|
| *Connect to my TIBCO Control Plane and check that everything works.* | `tibco-platform-connect` |
| *Set up the TIBCO MCP servers for this tool.* | `tibco-platform-connect` |
| *Give me an overview of my TIBCO Platform.* | `tibco-platform-overview` |
| *Which data planes are not green, and why?* | `tibco-platform-overview` |
| *Which capability versions can I upgrade to?* | `tibco-platform-overview` |
| *List the apps on data plane `<name>` with their status.* | `tibco-platform-overview` |

## Ask the documentation

| Prompt | Skill |
|--------|-------|
| *What are the prerequisites for registering a Kubernetes data plane?* | `tibco-platform-docs` |
| *How do I configure an Activation Server for EMS? Cite the docs.* | `tibco-platform-docs` |
| *What changed in Control Plane 1.22?* | `tibco-platform-docs` |
| *What does `tibcop tplatform:provision-capability` accept for BW6?* | `tibco-platform-docs` |

## Build and change

| Prompt | Skill |
|--------|-------|
| *Register a new data plane on my EKS cluster and provision Flogo on it.* | `tibco-provision` |
| *Provision TIBCO Developer Hub on data plane `<name>` — use the same storage and ingress as the existing capabilities.* | `tibco-provision` |
| *Add EMS to data plane `<name>`.* | `tibco-provision` |
| *Upgrade data plane `<name>` and all its capabilities to the latest version.* | `tibco-upgrade` |
| *Remove data plane `<name>`, including its apps, and clean up the cluster.* | `tibco-teardown` |
| *Install TIBCO Platform on my local Kubernetes cluster.* | `tibco-deploy-on-prem` |

## Observe and troubleshoot

| Prompt | Skill |
|--------|-------|
| *How healthy is app `<app>` — any threshold violations in the last 24 hours?* | `tibco-observability` |
| *Show CPU and memory for the Flogo apps on data plane `<name>`.* | `tibco-observability` |
| *What is actually running in the namespace of data plane `<name>`?* | `tibco-kubernetes-inspect` |
| *Why is the Developer Hub pod Pending?* | `tibco-kubernetes-inspect` |
| *The Developer Hub URL returns 404 — find the root cause.* | `tibco-root-cause-analysis` |
| *Data plane `<name>` turned red after the upgrade. What happened? Write an RCA report.* | `tibco-root-cause-analysis` |

## Chains

Skills hand over to each other. Some useful chains:

!!! note "Prompt — new environment"
    ```
    Connect to my Control Plane, register a data plane on my cluster, provision BW6 and Flogo,
    then show me the overview.
    ```

!!! note "Prompt — something broke"
    ```
    Check the platform status; if anything is red, find the root cause and propose a fix.
    ```

!!! note "Prompt — new release"
    ```
    Summarise what's new in the latest release notes, then plan the upgrade of data plane <name>.
    ```

!!! info "Where RCA reports go"
    RCA reports are written to `./tibco-rca-reports/`, which git ignores because they describe your
    environment.
