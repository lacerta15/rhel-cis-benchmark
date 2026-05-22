#!/usr/bin/env bash
# Apply CIS hardening settings — REVIEW BEFORE RUNNING IN PRODUCTION
set -euo pipefail
echo "[WARN] This script will modify system settings!"
echo "       Run cis_audit.sh first to assess current state."
read -rp "Continue? [y/N] " ans; [ "$ans" != "y" ] && exit 0

echo "--- Applying kernel parameters ---"
cat >> /etc/sysctl.d/99-cis.conf << 'SYSCTL'
net.ipv4.ip_forward = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.all.log_martians = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.tcp_syncookies = 1
net.ipv6.conf.all.accept_ra = 0
kernel.randomize_va_space = 2
SYSCTL
sysctl -p /etc/sysctl.d/99-cis.conf

echo "--- Hardening SSH ---"
sed -i 's/^#*\s*X11Forwarding.*/X11Forwarding no/'                 /etc/ssh/sshd_config
sed -i 's/^#*\s*MaxAuthTries.*/MaxAuthTries 4/'                    /etc/ssh/sshd_config
sed -i 's/^#*\s*PermitEmptyPasswords.*/PermitEmptyPasswords no/'   /etc/ssh/sshd_config
sed -i 's/^#*\s*PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config
grep -q "^LogLevel" /etc/ssh/sshd_config || echo "LogLevel INFO" >> /etc/ssh/sshd_config
systemctl reload sshd && echo "[OK] SSH hardened"

echo "--- Enabling auditd ---"
systemctl enable --now auditd && echo "[OK] auditd enabled"

echo "--- Setting file permissions ---"
chmod 644 /etc/passwd /etc/group
chmod 000 /etc/shadow /etc/gshadow 2>/dev/null || chmod 640 /etc/shadow
echo "[OK] File permissions set"

echo "Hardening complete. Run cis_audit.sh to verify."
