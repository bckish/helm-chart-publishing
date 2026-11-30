#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ -z ${DOCKER_HOST:-} || $DOCKER_HOST == unix://* ]]
[[ $(docker context inspect --format '{{.Endpoints.docker.Host}}') == unix://* ]]
tmp=$(mktemp -d)
container=''
cleanup(){ if [[ -n "$container" ]]; then docker rm -fv "$container" >/dev/null 2>&1 || true; fi; rm -rf "$tmp"; }
trap cleanup EXIT
container=$(docker run -d -p 127.0.0.1::5000 registry:3.1.2@sha256:82f6ff4a7f982960c8aa51617fea3aabc485df6e55cce80d22deb1de36f1bc3c)
host=$(docker port "$container" 5000/tcp)
[[ $host =~ ^127\.0\.0\.1:[0-9]+$ ]]
for attempt in {1..30}; do
  if curl -fsS "http://$host/v2/" >/dev/null 2>&1; then break; fi
  sleep 1
done
curl -fsS "http://$host/v2/" >/dev/null
mkdir "$tmp/published" "$tmp/fetched"
for chart in go-portfolio-app tetris-game; do
  helm lint "$chart"
  helm package "$chart" --destination "$tmp/published"
  name=$(helm show chart "$chart" | awk '/^name:/{print $2}')
  version=$(helm show chart "$chart" | awk '/^version:/{print $2}')
  package="$tmp/published/$name-$version.tgz"
  helm push "$package" "oci://$host/portfolio" --plain-http --registry-config "$tmp/registry.json"
  digest=$(python3 - "$host" "$name" "$version" "$package" <<'PY'
import hashlib, json, sys, urllib.request
from pathlib import Path
host, name, version, package = sys.argv[1:]
request = urllib.request.Request(f'http://{host}/v2/portfolio/{name}/manifests/{version}', headers={'Accept':'application/vnd.oci.image.manifest.v1+json'})
with urllib.request.urlopen(request, timeout=10) as response:
    body = response.read()
    digest = 'sha256:' + hashlib.sha256(body).hexdigest()
    assert digest == response.headers['Docker-Content-Digest']
manifest = json.loads(body)
layer = next(x for x in manifest['layers'] if x['mediaType']=='application/vnd.cncf.helm.chart.content.v1.tar+gzip')
assert layer['digest'] == 'sha256:' + hashlib.sha256(Path(package).read_bytes()).hexdigest()
print(digest)
PY
)
  mkdir "$tmp/fetched/$name"
  helm pull "oci://$host/portfolio/$name@$digest" --plain-http --destination "$tmp/fetched/$name" --registry-config "$tmp/registry.json"
  # Helm versions use different filenames for a digest-addressed pull.
  fetched=("$tmp/fetched/$name/"*.tgz)
  [[ ${#fetched[@]} == 1 && -f ${fetched[0]} ]]
  cmp "$package" "${fetched[0]}"
  helm template lab "$package" > "$tmp/local.yaml"
  helm template lab "${fetched[0]}" > "$tmp/registry.yaml"
  cmp "$tmp/local.yaml" "$tmp/registry.yaml"
  if helm pull "oci://$host/portfolio/$name@sha256:$(printf '%064d' 0)" --plain-http --destination "$tmp/fetched" --registry-config "$tmp/registry.json" >/dev/null 2>&1; then
    echo 'Unexpected pull of nonexistent digest' >&2; exit 1
  fi
  echo "PASS: $name $version OCI manifest and chart digest, pull, render, absent digest rejected"
done
