# 2026 与父母欧洲火车之旅

🚆 一份用真实铁路轨迹绘制的交互式行程地图。

[**▶︎ 在线预览**](https://vezarachan.github.io/EuropeTravelWIthParents2026/)

## 行程

```
Munich → Zurich → Interlaken Ost → Grindelwald → Jungfraujoch
       → Lauterbrunnen → Interlaken Ost → Bellinzona → Milano
       → Genoa ⛴️ Camogli → San Fruttuoso → Portofino → Genoa
       → Ventimiglia → Nice → Monaco → Menton → Èze-sur-Mer
       → Nice → Cannes → Antibes → Nice → Paris → Munich
```

总里程约 **3,256 km**（火车 3,201 km + 船 55 km），24 段轨迹。

## 数据来源

- **铁路几何**：[OpenStreetMap](https://www.openstreetmap.org/) 真实铁轨数据，通过：
  - [signal.eu.org](https://signal.eu.org/osm/) 火车路径规划服务（多数段）
  - [Overpass API](https://overpass-api.de/) 直接拉取 OSM ways + Dijkstra 自算最短路（阿尔卑斯齿轨段、Zurich-Interlaken IC81 段）
- **底图**：Esri World Street / Topo / Imagery（在网页右上切换）
- **铁路网叠加层**：[OpenRailwayMap](https://www.openrailwaymap.org/)
- **船程几何**：手动按利古里亚海岸地理设置，绕 Promontorio di Portofino 海岬

## 文件

| 文件 | 说明 |
|---|---|
| `index.html` | 主页面（Leaflet 地图） |
| `routes.js` | 24 段轨迹几何数据（`window.ROUTES = [...]`） |
| `routes.json` | 同上，纯 JSON 格式（备用） |
| `fetch_routes.sh` | 重新抓取数据的脚本（基于 signal.eu.org） |

## 本地预览

直接在浏览器打开 `index.html` 即可。所有数据都是本地静态文件，不需服务器。

## 部署到 GitHub Pages

1. Settings → Pages → Source: `Deploy from a branch` → `main` / root
2. 几分钟后访问 `https://<用户名>.github.io/<仓库名>/`

## 技术栈

- [Leaflet 1.9.4](https://leafletjs.com/) — 交互地图
- 纯 HTML/JS，无构建过程

## 已知限制

- 极少数终点站（如 Stuttgart Hbf）会在轨迹上有小段反向几何 —— 这是火车物理换向的真实写照，不是 bug
- 船程几何为手绘近似海路，非 GPS 精度
