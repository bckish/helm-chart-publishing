#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
mkdir "$tmp/repo" "$tmp/downloads"
server_pid=''
trap 'if [[ -n $server_pid ]]; then kill "$server_pid" 2>/dev/null || true; fi; rm -rf "$tmp/repo" "$tmp/downloads"; rm -f "$tmp/server.log"; rmdir "$tmp"' EXIT
for chart in go-portfolio-app tetris-game; do
  helm lint "$chart"
  helm template "$chart" "$chart" >/dev/null
  helm package "$chart" --destination "$tmp/repo"
done
python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",18088)); s.close()'
helm repo index "$tmp/repo" --url http://127.0.0.1:18088
python3 -m http.server 18088 --bind 127.0.0.1 --directory "$tmp/repo" > "$tmp/server.log" 2>&1 &
server_pid=$!
for _ in {1..20}; do if curl -fsS http://127.0.0.1:18088/index.yaml >/dev/null; then break; fi; sleep 1; done
for chart in go-portfolio-app tetris-game; do
  helm pull "$chart" --repo http://127.0.0.1:18088 --version 0.1.0 --destination "$tmp/downloads"
  cmp "$tmp/repo/$chart-0.1.0.tgz" "$tmp/downloads/$chart-0.1.0.tgz"
  helm template "$chart" "$tmp/downloads/$chart-0.1.0.tgz" >/dev/null
done
echo 'PASS: charts linted, packaged, indexed, fetched over localhost and rendered; archives match byte-for-byte'
