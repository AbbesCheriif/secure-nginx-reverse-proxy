#!/bin/bash
URL="https://localhost"
echo "=== Security Headers Check: $URL ==="
curl -sk -I "$URL" | grep -E "Strict-Transport|X-Frame|X-Content|X-XSS|Content-Security|Referrer|Permissions"
echo "---"
echo "Run https://securityheaders.com/?q=$URL for full report"
