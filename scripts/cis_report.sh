#!/usr/bin/env bash
# Generate CIS compliance HTML report
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
HOST=$(hostname)

run_audit() { bash "$(dirname $0)/cis_audit.sh" 2>&1; }

AUDIT_OUTPUT=$(run_audit)
TOTAL=$(echo "$AUDIT_OUTPUT" | grep -c "\[PASS\]\|\[FAIL\]" || true)
PASSED=$(echo "$AUDIT_OUTPUT" | grep -c "\[PASS\]" || true)
FAILED=$(echo "$AUDIT_OUTPUT" | grep -c "\[FAIL\]" || true)
PCT=$(python3 -c "print(f'{$PASSED/$TOTAL*100:.0f}' if $TOTAL else '0')")

cat << HTML
<!DOCTYPE html><html><head><title>CIS Report — $HOST</title>
<style>body{font-family:monospace;background:#1a1a2e;color:#eee;padding:20px}
h1{color:#4fc3f7}.pass{color:#66bb6a}.fail{color:#ef5350}
table{width:100%;border-collapse:collapse}td,th{padding:6px 10px;border:1px solid #333}
tr:nth-child(even){background:#0d1117}.score{font-size:3em;font-weight:bold}
</style></head><body>
<h1>CIS Benchmark Report</h1>
<p>Host: <b>$HOST</b> | Generated: $TIMESTAMP</p>
<p class="score" style="color:$([ $PCT -ge 80 ] && echo '#66bb6a' || echo '#ef5350')">${PCT}%</p>
<p>✅ Passed: $PASSED / $TOTAL &nbsp; ❌ Failed: $FAILED</p>
<table><tr><th>Result</th><th>Check</th></tr>
$(echo "$AUDIT_OUTPUT" | grep "PASS\|FAIL" | sed 's/\[PASS\]/<tr><td class="pass">PASS<\/td><td>/;s/\[FAIL\]/<tr><td class="fail">FAIL<\/td><td>/;s/$/<\/td><\/tr>/')
</table></body></html>
HTML
