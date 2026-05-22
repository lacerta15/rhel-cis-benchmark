#!/usr/bin/env bash
# CIS Benchmark Audit for RHEL/CentOS/Rocky Linux
# Returns exit code 0 if all pass, 1 if any failures
set -uo pipefail
PASS=0; FAIL=0; WARN=0

chk() {
    local id="$1" desc="$2" cmd="$3" expected="${4:-0}"
    if eval "$cmd" &>/dev/null; then
        echo "  [PASS] $id $desc"; PASS=$((PASS+1))
    else
        echo "  [FAIL] $id $desc"; FAIL=$((FAIL+1))
    fi
}

echo "=== CIS RHEL Benchmark Audit — $(hostname) — $(date) ==="
echo ""
echo "--- Section 1: Filesystem ---"
chk "1.1.1"  "cramfs disabled"       "! lsmod | grep -q cramfs"
chk "1.1.2"  "squashfs disabled"     "! lsmod | grep -q squashfs"
chk "1.1.22" "sticky bit on world-writable dirs"     "[ \$(df --local -P | tail -n +2 | awk '{print \$6}' | xargs -I{} find {} -xdev -type d -perm -0002 -not -perm -1000 2>/dev/null | wc -l) -eq 0 ]"

echo ""
echo "--- Section 2: Services ---"
chk "2.1.1" "xinetd not installed"   "! rpm -q xinetd &>/dev/null"
chk "2.2.1" "NIS client not installed" "! rpm -q ypbind &>/dev/null"
chk "2.2.2" "rsh not installed"      "! rpm -q rsh &>/dev/null"
chk "2.2.3" "talk not installed"     "! rpm -q talk &>/dev/null"

echo ""
echo "--- Section 3: Network ---"
chk "3.1.1" "IP forwarding disabled"  "[ \$(sysctl net.ipv4.ip_forward | awk '{print \$3}') = '0' ]"
chk "3.1.2" "packet redirect disabled" "[ \$(sysctl net.ipv4.conf.all.send_redirects | awk '{print \$3}') = '0' ]"
chk "3.2.1" "source routed disabled"  "[ \$(sysctl net.ipv4.conf.all.accept_source_route | awk '{print \$3}') = '0' ]"
chk "3.2.2" "ICMP redirects disabled" "[ \$(sysctl net.ipv4.conf.all.accept_redirects | awk '{print \$3}') = '0' ]"
chk "3.2.4" "log suspicious packets"  "[ \$(sysctl net.ipv4.conf.all.log_martians | awk '{print \$3}') = '1' ]"
chk "3.3.1" "IPv6 router ads disabled" "[ \$(sysctl net.ipv6.conf.all.accept_ra 2>/dev/null | awk '{print \$3}') = '0' ]"

echo ""
echo "--- Section 4: Logging ---"
chk "4.1.1" "auditd installed"        "rpm -q audit &>/dev/null"
chk "4.1.2" "auditd running"          "systemctl is-active auditd &>/dev/null"
chk "4.2.1" "rsyslog installed"       "rpm -q rsyslog &>/dev/null"
chk "4.2.2" "rsyslog running"         "systemctl is-active rsyslog &>/dev/null"

echo ""
echo "--- Section 5: SSH ---"
chk "5.2.1"  "SSH Protocol 2"          "grep -qiE '^\s*Protocol\s+2' /etc/ssh/sshd_config 2>/dev/null || ! grep -qiE '^\s*Protocol\s+1' /etc/ssh/sshd_config"
chk "5.2.2"  "SSH LogLevel INFO"        "grep -qiE '^\s*LogLevel\s+INFO' /etc/ssh/sshd_config"
chk "5.2.4"  "SSH X11 forwarding off"   "grep -qiE '^\s*X11Forwarding\s+no' /etc/ssh/sshd_config"
chk "5.2.10" "SSH root login disabled"  "grep -qiE '^\s*PermitRootLogin\s+(no|prohibit-password)' /etc/ssh/sshd_config"
chk "5.2.11" "SSH empty passwords off"  "grep -qiE '^\s*PermitEmptyPasswords\s+no' /etc/ssh/sshd_config"
chk "5.2.13" "SSH MaxAuthTries <= 4"    "[ \$(grep -iE '^\s*MaxAuthTries' /etc/ssh/sshd_config | awk '{print \$2}') -le 4 ] 2>/dev/null"

echo ""
echo "--- Section 6: User Accounts ---"
chk "6.1.1" "passwd permissions 644"   "[ \$(stat -c %a /etc/passwd) = '644' ]"
chk "6.1.2" "shadow permissions 000"   "[ \$(stat -c %a /etc/shadow) = '000' ] || [ \$(stat -c %a /etc/shadow) = '640' ]"
chk "6.2.1" "no empty password fields" "[ \$(awk -F: '(\$2=="" || \$2=="!!"){print \$1}' /etc/shadow 2>/dev/null | wc -l) -eq 0 ]"
chk "6.2.2" "root is only UID 0"       "[ \$(awk -F: '\$3==0{print \$1}' /etc/passwd | grep -v root | wc -l) -eq 0 ]"

echo ""
echo "================================================"
echo "  Results: ✅ PASS: $PASS  ❌ FAIL: $FAIL  ⚠ WARN: $WARN"
echo "================================================"
[ $FAIL -gt 0 ] && exit 1 || exit 0
