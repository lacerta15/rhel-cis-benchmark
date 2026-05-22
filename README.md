# rhel-cis-benchmark
Automated CIS Benchmark hardening and compliance checks for RHEL 7, 8, and 9.

## Usage
```bash
# Run audit only (no changes)
./scripts/cis_audit.sh

# Apply hardening (review script first!)
./scripts/cis_harden.sh

# Generate HTML report
./scripts/cis_report.sh > /tmp/cis_report.html
```

## CIS Categories Covered
- Section 1: Initial Setup (filesystem, software updates)
- Section 2: Services (disable unused services)
- Section 3: Network Configuration
- Section 4: Logging and Auditing
- Section 5: Access, Auth, and Authorization
- Section 6: System Maintenance
