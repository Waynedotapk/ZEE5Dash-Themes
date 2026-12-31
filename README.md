# ZEE5Dash-Themes

**ZEE5Dash（极核 AE5i 6.2" 1024×480）独立热加载主题仓库**。  
从此 App 本体与仪表主题完全解耦：新增主题或迭代改版均通过 `.nd` 热加载包与在线索引 `dist/index.v1.json` 1 秒生效，无需重新编译发布 APK。

## 目录结构

```text
ZEE5Dash-Themes/
├── dist/
│   └── index.v1.json        # ZEE5Dash App「在线主题库」自动拉取的索引清单
├── themes/
│   └── solar_eclipse/       # 每个子目录一套独立主题（theme.json + *.swift + *.webp）
└── tools/
    └── pack-theme.ps1       # 一键打包 .nd / 刷新 index.v1.json / ADB 推送 / Wi-Fi 零点击热重载
```

## 3 种零重编上机方式

1. **在线热更新（推荐分发）**：推送本仓库到 GitHub 后，在 ZEE5Dash App「主题页 → + 导入 → 在线主题库」直接一键拉取或更新。
2. **微信 / 文件管理器一键热装**：把 `packages/<主题>.nd` 发给自己或推到手机 `Download/ZEE5Dash-Themes/`，点开选择「用 ZEE5Dash 打开」即可秒装并覆盖升级（自动原地升级，不产生重复卡片）。
3. **本机 1 秒零点击热重载（开发神器）**：在手机 App 打开「设置 → HTTP 预览服务」并连 USB，本机直接运行：
   ```powershell
   .\tools\pack-theme.ps1 solar_eclipse -HotPush
   ```
   1 秒自动打包并推送到手机实时生效！

## 许可证

GPL-3.0-only（与 ZEE5Dash 主仓库保持一致）。
