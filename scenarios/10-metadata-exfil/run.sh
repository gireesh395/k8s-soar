#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "${ROOT}/scripts/scenario-lib.sh"

SCENARIO_ID="10"
SCENARIO_NS="security-lab"
KUBE="sudo kubectl --kubeconfig=/etc/kubernetes/admin.conf"

echo ">>> Simulating Scenario 10: Cloud Metadata Exfiltration Attempt..."

$KUBE apply -f - <<EOF_MANIFEST || true
apiVersion: v1
kind: Pod
metadata:
  name: scenario-10-metadata
  namespace: ${SCENARIO_NS}
  labels:
    scenario-target: "true"
spec:
  containers:
  - name: credential-scraper
    image: alpine:3.18
    command: ["/bin/sh", "-c"]
    args:
    - |
      echo ">>> Simulating reconnaissance harvesting traffic..."
      while true; do
        wget -T 2 -O- http://169.254.169.254/latest/meta-data/ 2>/dev/null || true
        sleep 5
      done
EOF_MANIFEST

echo ">>> Verifying Scenario 10 Pod Initialization Status..."
$KUBE get pod scenario-10-metadata -n ${SCENARIO_NS} 2>&1 || true
