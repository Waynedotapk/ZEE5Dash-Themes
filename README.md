# ZEE5Dash-Themes

**ZEE5Dash（极核 AE5i 6.2" 原生并行 1024×480 / 1024×600）独立热加载主题仓库**。  
全仓 **40 套**仪表主题均已升级为**单 `.nd` 文件原生自适应 `1024×480` 与 `1024×600` 双分辨率**，彻底实现 App 本体与主题生态解耦：新增主题或视觉迭代均通过在线索引 `dist/index.v1.json` 与 `.nd` 热加载包在 App 内 1 秒生效，无需重新编译发布 APK。

## 目录结构

```text
ZEE5Dash-Themes/
├── dist/
│   └── index.v1.json        # ZEE5Dash App「在线主题库」自动拉取的索引清单（全量 40 套 dualres 主题）
├── themes/
│   ├── outrun/              # Gemini Neon
│   ├── solar_eclipse/       # Solar Eclipse 日蚀光轨
│   ├── ae5i_chroma_shift/   # AE5i 小米车漆三合一
│   └── ...                  # 共 40 套独立主题（theme.json + *.swift + *.webp）
└── tools/
    └── pack-theme.ps1       # 一键打包 .nd / 刷新 index.v1.json / ADB 推送 / Wi-Fi 零点击热重载
```

## 3 种零重编上机方式

1. **应用内在线热更新（推荐，ZEE5Dash `v1.8.17-zee5+`）**：
   - App 空闲回前台时自动静默检测本仓 `dist/index.v1.json` 版本变化（投屏骑行中绝不打扰）；
   - 打开「主题」页或「在线主题库」顶部液态玻璃更新条，即可**单套更新或一键全部热更新**（支持多路 GitHub 加速镜像自动回退 + SHA-256 校验，旧版 `.nd` 手动导入的主题同样自动接入云端 OTA）。
2. **微信 / 文件管理器一键热装**：前往本仓库 [Releases](https://github.com/Waynedotapk/ZEE5Dash-Themes/releases) 下载对应 `.nd` 包，在手机端选择「用 ZEE5Dash 打开」即可秒装并原地覆盖升级（不产生重复卡片）。
3. **本机 1 秒零点击热重载（开发调试）**：在手机 App 打开「设置 → HTTP 预览服务」并连 USB，本机直接运行：
   ```powershell
   .\tools\pack-theme.ps1 solar_eclipse -HotPush
   ```
   1 秒自动打包并推送到手机实时生效！

## 许可证

GPL-3.0-only（与 [ZEE5Dash](https://github.com/Waynedotapk/ZEE5Dash) 主仓库保持一致）。
