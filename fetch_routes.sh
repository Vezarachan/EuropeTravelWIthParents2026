#!/bin/bash
# 从 signal.eu.org 的铁路路径服务抓取每段真实轨迹
# 输出: routes.json

set -e
cd "$(dirname "$0")"

API="https://signal.eu.org/osm/eu/route/v1/train"
OUT="routes.json"

# 每段格式: name|color|dash|coords (coords 是 "lon,lat;lon,lat;..." via-points)
# 注：signal.eu.org 用经度,纬度顺序
SEGMENTS=(
  "Munich → Interlaken|#e67e22|0|11.5586,48.1402;9.6916,47.5591;8.5417,47.3769;7.4474,46.9480;7.8632,46.6863"
  "Interlaken → Grindelwald|#c0392b|0|7.8696,46.6902;8.0414,46.6241"
  "Grindelwald → Jungfraujoch|#c0392b|0|8.0414,46.6241;7.9852,46.5475"
  "Jungfraujoch → Lauterbrunnen|#c0392b|0|7.9852,46.5475;7.9610,46.5840;7.9223,46.6054;7.9085,46.5937"
  "Lauterbrunnen → Interlaken|#c0392b|1|7.9085,46.5937;7.8696,46.6902"
  "Interlaken → Bellinzona|#16a085|0|7.8696,46.6902;8.3093,47.0502;9.0175,46.1944"
  "Bellinzona → Milano|#16a085|0|9.0175,46.1944;8.9524,46.0044;9.0300,45.8350;9.2050,45.4863"
  "Milano → Genoa|#16a085|0|9.1900,45.4642;9.1582,45.1847;8.9463,44.4056"
  "Genoa → Nice|#2980b9|0|8.9463,44.4056;8.4809,44.3086;7.6085,43.7906;7.4246,43.7384;7.2620,43.7102"
  "Nice → Monaco|#8e44ad|0|7.2620,43.7102;7.3117,43.7040;7.3619,43.7279;7.4246,43.7384"
  "Monaco → Menton|#8e44ad|0|7.4246,43.7384;7.5000,43.7747"
  "Menton → Eze|#8e44ad|0|7.5000,43.7747;7.4246,43.7384;7.3636,43.7211"
  "Eze → Nice|#8e44ad|1|7.3636,43.7211;7.2620,43.7102"
  "Nice → Cannes|#8e44ad|0|7.2620,43.7102;7.1251,43.5808;7.0174,43.5528"
  "Cannes → Antibes|#8e44ad|0|7.0174,43.5528;7.1251,43.5808"
  "Antibes → Nice|#8e44ad|1|7.1251,43.5808;7.2620,43.7102"
  "Nice → Paris|#2c3e50|0|7.2620,43.7102;5.9280,43.1257;5.3809,43.3030;4.8597,45.7614;2.3738,48.8447"
  "Paris → Munich|#e67e22|1|2.3590,48.8768;7.7491,48.5839;9.1816,48.7835;11.5586,48.1402"
)

echo "[" > "$OUT"
i=0
total=${#SEGMENTS[@]}
for s in "${SEGMENTS[@]}"; do
  i=$((i+1))
  IFS='|' read -r name color dash coords <<< "$s"
  echo "[$i/$total] $name ..."
  url="$API/$coords?overview=full&geometries=geojson&steps=false"
  resp=$(curl -sL --max-time 90 "$url")
  ok=$(echo "$resp" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('code'))" 2>/dev/null || echo "ERR")
  if [ "$ok" != "Ok" ]; then
    echo "  ⚠️  failed: $ok"
    geom='null'
    dist=0
  else
    geom=$(echo "$resp" | python3 -c "import sys,json; d=json.load(sys.stdin); print(json.dumps(d['routes'][0]['geometry']))")
    dist=$(echo "$resp" | python3 -c "import sys,json; d=json.load(sys.stdin); print(int(d['routes'][0]['distance']))")
    pts=$(echo "$geom" | python3 -c "import sys,json; print(len(json.load(sys.stdin)['coordinates']))")
    km=$(python3 -c "print(round($dist/1000,1))")
    echo "  ✅ $pts 点  $km km"
  fi
  comma=","
  [ $i -eq $total ] && comma=""
  cat >> "$OUT" <<EOF
  {"name": $(python3 -c "import json,sys; print(json.dumps('$name'))"), "color": "$color", "dash": $dash, "geometry": $geom}$comma
EOF
  sleep 0.3
done
echo "]" >> "$OUT"
echo "→ $OUT"
ls -lh "$OUT"
