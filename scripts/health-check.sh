#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────
# COMPONENT: HolyArrs NAS health check
# ───────────────────────────────────────────────────────────────
# Read-only check of the DS224+ media stack, run from the Mac on the home network.
# The LAN checks need nothing; the NAS-side checks need the "nas" SSH control socket
# to be open (the operator types `ssh -fN nas` once, then it lasts 4 hours).
# Prints one line per check.
#
# Exit Codes:
#   0 - every check passed, or the NAS-side checks were skipped
#   1 - at least one check failed

set -euo pipefail

# ───────────────────────────────────────────────────────────────
# 1. CONFIGURATION
# ───────────────────────────────────────────────────────────────

readonly NAS_IP="192.168.50.136"
readonly HA_URL="http://192.168.50.88:8123"
readonly TRACE_URL="https://www.cloudflare.com/cdn-cgi/trace"

failures=0

# ───────────────────────────────────────────────────────────────
# 2. HELPERS
# ───────────────────────────────────────────────────────────────

report() {
  local status="$1" name="$2" detail="$3"
  printf '%-4s %-14s %s\n' "$status" "$name" "$detail"
  if [[ "$status" == "FAIL" ]]; then failures=$((failures + 1)); fi
}

http_code() {
  curl -sk -o /dev/null -m 8 -w '%{http_code}' "$1" 2>/dev/null || true
}

check_http() {
  local name="$1" url="$2" expected="$3" code
  code="$(http_code "$url")"
  if [[ "$code" =~ ^($expected)$ ]]; then
    report "ok" "$name" "$url answered $code"
  else
    report "FAIL" "$name" "$url answered ${code:-nothing} (expected $expected)"
  fi
}

# ───────────────────────────────────────────────────────────────
# 3. LAN CHECKS
# ───────────────────────────────────────────────────────────────

# No login needed.
check_http "dsm" "http://$NAS_IP:5000/" "200|301|302"
check_http "plex" "http://$NAS_IP:32400/identity" "200"
check_http "holyarrs" "http://$NAS_IP:6262/" "200|303"
check_http "qbittorrent" "http://$NAS_IP:8080/" "200"
check_http "homeassistant" "$HA_URL/" "200|302"

# ───────────────────────────────────────────────────────────────
# 4. NAS-SIDE CHECKS
# ───────────────────────────────────────────────────────────────

# Only through an already open SSH control socket, never a password prompt.
if ! ssh -o BatchMode=yes -o ConnectTimeout=5 nas true 2>/dev/null; then
  report "skip" "nas-side" "SSH needs the operator's password: ask them to run 'ssh -fN nas'"
  exit $(( failures > 0 ? 1 : 0 ))
fi

remote="$(ssh nas 'D=/usr/local/bin/docker
for c in gluetun qbittorrent holyarrs; do echo "container $c $(sudo -n "$D" inspect -f "{{.State.Status}}/{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}" "$c" 2>/dev/null || echo missing)"; done
echo "home_ip $(curl -s -m 15 '"$TRACE_URL"' | sed -n "s/^ip=//p")"
echo "vpn_ip $(sudo -n "$D" exec qbittorrent curl -s -m 15 '"$TRACE_URL"' 2>/dev/null | sed -n "s/^ip=//p")"
echo "fwd_port $(sudo -n "$D" exec gluetun cat /tmp/gluetun/forwarded_port 2>/dev/null)"
sudo -n "$D" exec qbittorrent curl -s -m 10 http://localhost:8080/api/v2/transfer/info 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); print(\"qb_status\", d[\"connection_status\"], d[\"dht_nodes\"])" 2>/dev/null || echo "qb_status unknown"
sudo -n "$D" exec qbittorrent curl -s -m 10 http://localhost:8080/api/v2/app/preferences 2>/dev/null | python3 -c "import json,sys; print(\"qb_port\", json.load(sys.stdin)[\"listen_port\"])" 2>/dev/null || echo "qb_port unknown"
echo "mirror $(grep -A1 "^md2" /proc/mdstat | grep -o "\[[U_]*\]" | tail -1)"
echo "ha_vm $(sudo -n /usr/syno/bin/synowebapi --exec api=SYNO.Virtualization.Guest method=list version=1 2>/dev/null | grep -m1 "\"status\"" | tr -d " \",")"
echo "last_check $(sudo -n grep "vpn-check:" /volume1/docker/update.log | tail -1)"
' 2>/dev/null)"

value() { awk -v k="$1" '$1 == k { $1 = ""; sub(/^ /, ""); print; exit }' <<<"$remote"; }

for c in gluetun qbittorrent holyarrs; do
  state="$(awk -v c="$c" '$1 == "container" && $2 == c { print $3 }' <<<"$remote")"
  if [[ "$state" == running/healthy || "$state" == running/none ]]; then
    report "ok" "$c" "$state"
  else
    report "FAIL" "$c" "${state:-unknown}"
  fi
done

home_ip="$(value home_ip)"
vpn_ip="$(value vpn_ip)"
if [[ -z "$vpn_ip" ]]; then
  report "FAIL" "vpn" "qBittorrent has no internet (VPN down or still connecting); nothing can leak"
elif [[ "$vpn_ip" == "$home_ip" ]]; then
  report "FAIL" "vpn" "LEAK: qBittorrent uses the home IP; stop it: ssh nas 'sudo /usr/local/bin/docker stop qbittorrent'"
else
  report "ok" "vpn" "qBittorrent and HolyArrs leave via the VPN, not the home IP"
fi

read -r qb_state qb_dht <<<"$(value qb_status)"
fwd_port="$(value fwd_port)"
qb_port="$(value qb_port)"
if [[ "${qb_state:-}" == "connected" && -n "$fwd_port" && "$fwd_port" == "$qb_port" ]]; then
  report "ok" "torrent-port" "connected, $qb_dht DHT nodes, port $qb_port forwarded"
else
  report "FAIL" "torrent-port" "status ${qb_state:-unknown}, qBittorrent port ${qb_port:-?}, forwarded ${fwd_port:-?} (run vpn-check.sh)"
fi

mirror="$(value mirror)"
if [[ "$mirror" == "[UU]" ]]; then report "ok" "mirror" "md2 $mirror"; else report "FAIL" "mirror" "md2 ${mirror:-unknown}: an SSD is missing or rebuilding"; fi

ha_vm="$(value ha_vm)"
if [[ "$ha_vm" == "status:running" ]]; then report "ok" "ha-vm" "running"; else report "FAIL" "ha-vm" "${ha_vm:-unknown}"; fi

report "info" "last-vpn-check" "$(value last_check)"

exit $(( failures > 0 ? 1 : 0 ))
