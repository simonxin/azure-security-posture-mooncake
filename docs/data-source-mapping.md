# Data Source Mapping

This document maps each tag-based custom policy to its data source and required automation.

## Tag-Based Policies (22 total)

### Entra ID — Graph API (7 policies)

| Policy | Tag Name | Check Logic |
|--------|----------|-------------|
| Deprecated accounts should be removed from your subscription | `MDC_Deprecated_accounts_should_be_removed_from_your_s_status` | Graph API: check for disabled/blocked user accounts with active role assignments |
| Deprecated accounts with owner permissions should be removed from your subscription | `MDC_Deprecated_accounts_with_owner_permissions_should_status` | Graph API: check for disabled/blocked accounts with Owner role |
| External accounts with owner permissions should be removed from your subscription | `MDC_External_accounts_with_owner_permissions_should_be_status` | Graph API: check for guest/external users with Owner role |
| External accounts with read permissions should be removed from your subscription | `MDC_External_accounts_with_read_permissions_should_be__status` | Graph API: check for guest/external users with Reader role |
| External accounts with write permissions should be removed from your subscription | `MDC_External_accounts_with_write_permissions_should_be_status` | Graph API: check for guest/external users with Contributor role |
| There should be more than one owner assigned to your subscription | `MDC_There_should_be_more_than_one_owner_assigned_to_yo_status` | Graph API: count users/groups with Owner role >= 2 |
| A maximum of 3 owners should be designated for your subscription | `MDC_A_maximum_of_3_owners_should_be_designated_for_you_status` | Graph API: count users/groups with Owner role <= 3 |

### ARM Config — ARG Query (5 policies)

| Policy | Tag Name | Check Logic |
|--------|----------|-------------|
| Virtual networks should be protected by Azure DDoS Protection | `MDC_Virtual_networks_should_be_protected_by_Azure_DDoS_status` | ARG: check VNet `ddosProtectionPlan` property |
| Subnets should be associated with a Network Security Group | `MDC_Subnets_should_be_associated_with_a_Network_Securi_status` | ARG: check each subnet has NSG association |
| IP Forwarding on your virtual machine should be disabled | `MDC_IP_Forwarding_on_your_virtual_machine_should_be_di_status` | ARG: check NIC `enableIPForwarding` == false |
| Management ports of VMs should be protected with Azure Bastion (replaces JIT) | `MDC_Management_ports_of_virtual_machines_should_be_pro_status` | ARG: check VM VNet has Bastion Host deployed |
| SQL databases should have vulnerability findings resolved | `MDC_SQL_databases_should_have_vulnerability_findings_r_status` | ARM: check SQL VA scan results (Classic mode only) |

### Network Watcher — NSG Analysis (4 policies)

| Policy | Tag Name | Check Logic |
|--------|----------|-------------|
| All network ports should be restricted on network security groups associated with your virtual machine | `MDC_All_network_ports_should_be_restricted_on_network__status` | NSG effective rules: check for overly permissive inbound rules |
| Internet-facing virtual machines should be protected with network security groups | `MDC_Internet_facing_virtual_machines_should_be_protect_status` | Check VMs with public IP have NSG associated |
| Non-internet-facing virtual machines should be protected with network security groups | `MDC_Non_internet_facing_virtual_machines_should_be_pro_status` | Check internal VMs have NSG associated |
| Management ports should be closed on your virtual machines | `MDC_Management_ports_should_be_closed_on_your_virtual__status` | NSG: check no inbound allow rules for ports 22, 3389 from Any |

### CSSC — Container Supply Chain Security (2 policies)

| Policy | Tag Name | Check Logic |
|--------|----------|-------------|
| Container registry images should have vulnerability findings resolved | `MDC_Container_registry_images_should_have_vulnerabilit_status` | Trivy scan: ACR image vulnerability assessment |
| Azure running container images should have vulnerabilities resolved | `MDC_Azure_running_container_images_should_have_vulnera_status` | Trivy scan: AKS running image vulnerability assessment |

### Azure Update Manager (1 policy)

| Policy | Tag Name | Check Logic |
|--------|----------|-------------|
| System updates should be installed on your machines | `MDC_System_updates_should_be_installed_on_your_machine_status` | Azure Update Manager: check pending updates |

### SQL Vulnerability Assessment — Classic (1 policy)

| Policy | Tag Name | Check Logic |
|--------|----------|-------------|
| SQL databases should have vulnerability findings resolved | `MDC_SQL_databases_should_have_vulnerability_findings_r_status` | SQL VA Classic: check scan results for active findings |

> **Note**: SQL VA Express mode (MDC-managed) will stop after MDC retirement. Only Classic VA configuration continues working.

### N/A — No Data Source (2 policies)

| Policy | Tag Name | Notes |
|--------|----------|-------|
| SQL servers on machines should have vulnerability findings resolved | `MDC_SQL_servers_on_machines_should_have_vulnerability__status` | Requires Defender for SQL on machines (retired) |
| Machines should have vulnerability findings resolved | (assessed by built-in) | Covered by built-in Azure Policy |

## Not-Applicable Policies (7 total)

These policies are always compliant because the corresponding MDC features were never available in Azure China (21Vianet).

| Policy | Reason |
|--------|--------|
| Azure Defender for Azure SQL Database servers should be enabled | Defender Plan not available in 21V |
| Microsoft Defender for Containers should be enabled | Defender Plan not available in 21V |
| Azure Defender for Resource Manager should be enabled | Defender Plan not available in 21V |
| Azure Defender for App Service should be enabled | Defender Plan not available in 21V |
| Subscriptions should have a contact email address for security issues | Security Contacts API not available in 21V |
| Email notification for high severity alerts should be enabled | Security Contacts API not available in 21V |
| Email notification to subscription owner for high severity alerts should be enabled | Security Contacts API not available in 21V |

## Tag Convention

All tag-based policies follow this pattern:

- **Tag name**: `MDC_{PolicyName_truncated}_status`
- **Healthy value**: `Healthy` → Policy evaluates as **Compliant**
- **Unhealthy value**: any other value or tag missing → Policy evaluates as **Non-Compliant**

Tags are updated by companion automation (Runbooks/Pipelines) on a scheduled basis.
