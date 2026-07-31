# Azure Security Posture Management for Mooncake (21Vianet)

A comprehensive Cloud Security Posture Management (CSPM) solution for Azure China (21Vianet), built on Azure-native services to provide continuous security compliance monitoring and reporting.

## Screenshots

### Secure Score & Controls Overview
![Secure Score Overview](docs/images/secure-score-overview.png)

### Recommendations & Affected Resources
![Recommendations Drilldown](docs/images/recommendations-drilldown.png)
## Background

Microsoft Defender for Cloud (MDC) in Azure China (21Vianet) is scheduled for retirement on **2026-08-18**. This project provides a replacement solution for MDC's security posture management capabilities using Azure-native services that will continue to operate after MDC retirement.

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                  Compliance Dashboard                    │
│              (Azure Workbook / Web App)                  │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ Azure Policy  │  │ Log Analytics│  │  Azure        │  │
│  │ (Initiative)  │  │  (Metadata)  │  │  Resource     │  │
│  │ 170 policies  │  │              │  │  Graph        │  │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  │
│         │                  │                  │          │
│  ┌──────┴──────────────────┴──────────────────┴───────┐ │
│  │              Data Sources                           │ │
│  ├─────────────────────────────────────────────────────┤ │
│  │ • Azure Policy Built-in    (141 policies)           │ │
│  │ • Tag-based Custom         (22 policies)            │ │
│  │ • Not Applicable           (7 policies)             │ │
│  └─────────────────────────────────────────────────────┘ │
│                                                          │
│  ┌─────────────────────────────────────────────────────┐ │
│  │           Companion Automation                       │ │
│  ├─────────────────────────────────────────────────────┤ │
│  │ • Entra ID Runbooks        (Graph API → Tags)       │ │
│  │ • ARM Config Runbooks      (Resource checks → Tags) │ │
│  │ • Network Watcher Runbooks (NSG analysis → Tags)    │ │
│  │ • CSSC Pipeline            (Trivy scan → Tags)      │ │
│  │ • Update Manager Runbook   (Patch status → Tags)    │ │
│  └─────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

## Repository Structure

```
├── policy/
│   ├── definitions/
│   │   ├── tag-based/          # 22 custom policies (check resource tags)
│   │   └── not-applicable/     # 7 policies (MDC features unavailable in 21V)
│   ├── initiative/             # Policy Set Definition (170 policies)
│   └── assignments/            # Policy assignment templates
│
├── workbook/
│   ├── security-posture-workbook.json   # Azure Workbook (main dashboard)
│   └── queries/                         # Standalone KQL queries
│       ├── compliance-score.kql         # Overall compliance score
│       ├── controls.kql                 # Control-level summary
│       ├── resources.kql               # Resource-level compliance
│       ├── remediation-query.kql        # Remediation steps lookup
│       └── mdc-recommendation-metadata.json  # 161 recommendation metadata
│
├── automation/
│   ├── runbooks/               # Azure Automation Runbooks for tag updates
│   └── cssc/                   # Container Supply Chain Security pipeline
│
├── deployment/
│   ├── deploy-policies.ps1     # Deploy policy definitions + initiative
│   ├── deploy-workbook.ps1     # Deploy workbook
│   └── deploy-all.ps1          # Full deployment script
│
└── docs/
    ├── data-source-mapping.md  # Policy → data source dependency mapping
    └── policy-control-mapping.csv  # Policy → MDC control mapping
```

## Components

### 1. Azure Policy Initiative (170 policies)

A custom Policy Set Definition aligned with **Microsoft Cloud Security Benchmark (MCSB)**, combining:

- **141 Built-in policies** — Azure-native compliance checks (no MDC dependency)
- **22 Tag-based custom policies** — Check resource tags set by companion automation
- **7 Not-applicable policies** — MDC features unavailable in Azure China (always compliant)

### 2. Compliance Dashboard (Azure Workbook)

An Azure Workbook providing:

- **Compliance Score** — Overall security posture percentage
- **Control Groups** — Grouped by MCSB control domains
- **Recommendations** — Per-policy compliance status with severity
- **Affected Resources** — Drill-down to non-compliant resources
- **Remediation Steps** — Actionable fix guidance for each recommendation

### 3. Companion Automation

Tag-based policies require external automation to evaluate security state and write tags. Automation components include:

| Data Source | Policies | Automation Type |
|-------------|----------|-----------------|
| Entra ID (Graph API) | 7 | Runbook: query Graph API for role assignments, blocked accounts |
| ARM Config (ARG Query) | 5 | Runbook: check DDoS, Subnet-NSG, IP forwarding, Bastion |
| Network Watcher | 4 | Runbook: NSG flow analysis, management port exposure |
| CSSC (Container Security) | 2 | Pipeline: Trivy scan for ACR/AKS vulnerabilities |
| Azure Update Manager | 1 | Runbook: patch compliance check |
| SQL VA (Classic) | 1 | Runbook: SQL Vulnerability Assessment status |
| N/A (MDC-specific) | 2 | No automation needed (marked N/A) |

## Prerequisites

- Azure China (21Vianet) subscription
- Contributor role on subscription (for policy deployment)
- Log Analytics workspace (for metadata storage)
- Azure Automation account (for runbooks)
- PowerShell Az module with Azure China support

## Quick Start

```powershell
# 1. Deploy policy definitions and initiative
.\deployment\deploy-policies.ps1 -SubscriptionId "<sub-id>"

# 2. Deploy compliance workbook
.\deployment\deploy-workbook.ps1 -SubscriptionId "<sub-id>" -ResourceGroup "<rg>" -Location "chinaeast2"

# 3. Assign initiative to subscription
.\deployment\assign-initiative.ps1 -SubscriptionId "<sub-id>"
```

## Data Source Availability (Post-MDC Retirement)

| Data Source | Status | Notes |
|-------------|--------|-------|
| Azure Policy Built-in | ✅ Available | No MDC dependency |
| Entra ID (Graph API) | ✅ Available | Independent service |
| ARM Config / ARG | ✅ Available | Native Azure capability |
| Network Watcher | ✅ Available | Independent service |
| Azure Update Manager | ✅ Available | Independent service |
| SQL VA (Classic mode) | ⚠️ Partial | Only Classic config, not Express/MDC-managed |
| CSSC (Trivy) | ✅ Available | Open-source, self-managed pipeline |
| MDC JIT | ❌ Retired | Replaced with Azure Bastion check |
| MDC Defender Plans | ❌ Retired | 7 policies marked N/A |

## License

MIT License - See [LICENSE](LICENSE) for details.
