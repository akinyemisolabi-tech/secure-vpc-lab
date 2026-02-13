# Security Fixes Documentation

## Scan Tool Used
- **Tool:** tfsec v1.28.14
- **Date:** February 2026
- **Scanned By:** Akin

---

## Summary

| Metric | Before | After |
|--------|--------|-------|
| Critical | 3 | 0 fixed, 4 accepted |
| High | 5 | 4 fixed, 2 accepted |
| Medium | 1 | 1 fixed |
| Low | 0 | 1 accepted |

---

## Issues Fixed

### 1. SSH Open to Internet (CRITICAL → FIXED)
**File:** `security_groups.tf`  
**Before:** `cidr_blocks = ["0.0.0.0/0"]`  
**After:** `cidr_blocks = ["76.67.4.87/32"]`  
**Risk:** Anyone could attempt brute force SSH attacks  
**Fix:** Restricted to trusted IP only

### 2. Root Volume Not Encrypted (HIGH → FIXED)
**File:** `ec2.tf`  
**Before:** No encryption specified  
**After:** Added `root_block_device { encrypted = true }`  
**Risk:** Data at rest could be read if disk stolen  
**Fix:** Enabled encryption on all EC2 root volumes

### 3. IMDSv1 Allowed (HIGH → FIXED)
**File:** `ec2.tf`  
**Before:** Default metadata settings  
**After:** Added `metadata_options { http_tokens = "required" }`  
**Risk:** SSRF attacks could steal IAM credentials  
**Fix:** Required IMDSv2 tokens for metadata access

### 4. No VPC Flow Logs (MEDIUM → FIXED)
**File:** `vpc.tf`  
**Before:** No flow logs configured  
**After:** Added CloudWatch Log Group + Flow Log resource  
**Risk:** No visibility into network traffic for incident response  
**Fix:** Enabled VPC Flow Logs with 30-day retention

---

## Issues Accepted (Risk Acknowledged)

### 1. Egress to 0.0.0.0/0 on Ports 80/443 (CRITICAL)
**Decision:** ACCEPT  
**Reason:** Required for package updates (yum, apt). Traffic limited to HTTP/HTTPS only.

### 2. IAM Policy Wildcard for Flow Logs (HIGH)
**Decision:** ACCEPT  
**Reason:** AWS standard pattern. Role scoped to vpc-flow-logs.amazonaws.com only.

### 3. Public Subnet Auto-Assigns Public IP (HIGH)
**Decision:** ACCEPT  
**Reason:** Required for bastion host to be reachable from internet.

### 4. CloudWatch Logs Not Encrypted with CMK (LOW)
**Decision:** ACCEPT  
**Reason:** AWS encrypts logs by default. CMK adds cost with minimal benefit.

---

## Pre-Commit Checks Implemented

1. `terraform fmt` — Auto-format code
2. `terraform validate` — Check syntax
3. `tfsec .` — Security scan

---

## Lessons Learned

1. **Least Privilege:** Restrict to specific IPs/ports when possible
2. **Encrypt Everything:** Enable encryption at rest by default
3. **Defense in Depth:** Multiple security layers (SG + private subnet + bastion)
4. **Document Decisions:** Accepted risks must be documented with justification
5. **Automate Checks:** Pre-commit hooks catch issues before production
