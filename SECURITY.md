# Security Architecture Explanation

## Overview

This project implements a **secure AWS VPC architecture** using defense-in-depth principles.

---

## Architecture Diagram

cat > SECURITY.md << 'EOF'
# Security Architecture Explanation

## Overview

This project implements a **secure AWS VPC architecture** using defense-in-depth principles.

---

## Architecture Diagram
```
┌─────────────────────────────────────────────────────────────┐
│                     VPC (10.0.0.0/16)                       │
│                                                             │
│  ┌─────────────────────┐    ┌─────────────────────┐        │
│  │   Public Subnet     │    │   Private Subnet    │        │
│  │   (10.0.1.0/24)     │    │   (10.0.2.0/24)     │        │
│  │                     │    │                     │        │
│  │  ┌─────────────┐    │    │  ┌─────────────┐    │        │
│  │  │   Bastion   │────┼────┼──│  Private    │    │        │
│  │  │    Host     │    │    │  │    EC2      │    │        │
│  │  │ (Public IP) │    │    │  │ (No Public) │    │        │
│  │  └─────────────┘    │    │  └─────────────┘    │        │
│  └─────────┬───────────┘    └─────────┬───────────┘        │
│            │                          │                     │
│     Internet Gateway             NAT Gateway                │
│            │                          │                     │
└────────────┼──────────────────────────┼─────────────────────┘
             │                          │
         Internet                   Internet
        (inbound)                  (outbound only)
```

---

## Security Controls Implemented

### 1. Network Segmentation

| Subnet | Purpose | Public IP |
|--------|---------|-----------|
| Public (10.0.1.0/24) | Bastion Host | Yes |
| Private (10.0.2.0/24) | Application Server | No |

**Why?** Isolates sensitive workloads from direct internet access.

---

### 2. Bastion Host (Jump Server)

- Only entry point to private resources
- Single point to monitor and audit
- Reduces attack surface

**Access Path:**
```
Internet → Bastion → Private EC2
```

---

### 3. Security Groups (Minimal Access)

| Security Group | Inbound Rule | Source |
|----------------|--------------|--------|
| Bastion SG | SSH (22) | 0.0.0.0/0 (Internet) |
| Private SG | SSH (22) | Bastion SG only |

**Why?** Private EC2 only accepts connections from Bastion, not the internet.

---

### 4. NAT Gateway

- Allows private EC2 to reach internet (updates, patches)
- Does NOT allow inbound connections from internet
- One-way outbound traffic only

---

## Defense-in-Depth Layers

1. **VPC** — Isolated network
2. **Subnets** — Public/Private separation
3. **Security Groups** — Instance-level firewall
4. **No Public IP** — Private EC2 unreachable from internet
5. **Bastion Host** — Controlled entry point

---

## Verification Tests Performed

| Test | Command | Result |
|------|---------|--------|
| Private EC2 has no public IP | `curl metadata/public-ipv4` | Empty |
| Private EC2 can reach internet | `ping google.com` | Success |
| SSH to Private EC2 | Direct from internet | Blocked |
| SSH to Private EC2 | Via Bastion | Success |

---

## Best Practices Applied

- ✅ Least privilege security groups
- ✅ Private subnet for sensitive workloads
- ✅ Bastion host for controlled access
- ✅ NAT Gateway for outbound-only internet
- ✅ All resources tagged for identification
