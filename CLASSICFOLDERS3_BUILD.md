# ClassicFolders 3 (Modern Mode) for jinsb (iOS 27)

本项目基于 [34306/jinsb](https://github.com/34306/jinsb) 与 [Lizynz/classicfolders3-oss](https://github.com/Lizynz/classicfolders3-oss)，针对 **iOS 27 SpringBoardHome**（已在 iPhone19,2 / iOS 27.0.1 实机导出全部类与方法签名）以及 **jinsb 跨进程桥接架构** 完成了 Modern 模式专项适配。

## 关键适配改动

1. **纯 Modern 模式、零外部图片依赖** (`tweak_sources/ClassicFolders3/Tweak.x`)
   - 移除旧版 `Icon.x`、Classic/Legacy/Mavericks 贴图、`UIImage+ClassicFolders` 分类与本地 CoreGraphics `flipImage:`（在 jinsb 跨进程下会导致分类失效或远程 `CGImageRef` 崩溃）。
   - 使用单个 `UIVisualEffectView`（支持自动/轻薄/深色/浅色毛玻璃以及 iOS 26/27 原生 `UIGlassEffect` 液态玻璃）配合单个连续 `CAShapeLayer` 圆角+三角形指示角路径，无接缝且支持主屏（上指）与程序坞（下指）自动翻转。
2. **修正 iOS 26/27 失效的 SpringBoardHome 接口**
   - `SBIconController` 不再持有 `_rootFolderController` / `contentView`，改为通过 `SBIconController.sharedInstance.iconManager.rootFolderController` 访问。
   - `SBFolderIconListView` 与 `SBUIController` 在 iOS 27 已移除：文件夹图标列表改为直接配置 `SBIconLocationFolder` 对应的 `SBIconListGridLayoutConfiguration`（通过 `rl_when_app_gone` 在 `jinsb` 退出时自动恢复原 3×3 网格）；应用启动自动关闭文件夹改为挂钩 `-[SBFolderController prepareToLaunchTappedIcon:completionHandler:]`。
   - `CSClassicFolderView` 改为继承 `SBFloatyFolderView`（而非旧版 `SBFolderView`），完整兼容 iOS 27 `SBFloatyFolderController` 协议与 `jinsb` dead-man 回退机制。
   - `-[SBFolderController popFolderAnimated:completion:]` 返回类型修正为 `void`；页面指示器与搜索胶囊改用 `SBRootFolderView.scrollAccessoryView` 统一淡入淡出。
3. **跨进程性能优化与 Atria / AtriaLite 兼容**
   - 所有文件夹状态保存在 `jinsb` 本地进程内存（`CF3FolderState`），零远程关联对象 IPC 开销。
   - 打开/关闭文件夹时通过保存并叠加 `CGAffineTransform` 实现主屏图标与 Dock 原生 120Hz 推开动画，不挂钩高频的 `SBRootFolderView -layoutSubviews` / `SBIconListView -layoutIconsNow`，且完整保留 `Atria` / `AtriaLite` 的图标缩放。
4. **内置设置面板** (`jinsb/Prefs.m` + `jinsb/zh-Hans.lproj/Localizable.strings`)
   - 在 `jinsb` → **插件 (Tweaks)** 中可直接开关 **ClassicFolders3** 并配置材质、标题颜色、列数（4 列 / 3 列）、主屏压暗、壁纸模糊、打开应用自动关闭与动画时长倍率。

## Windows 用户构建 IPA 指南（使用 GitHub Actions）

无需 Mac，直接借助 GitHub Actions 的 `macos-latest` 自动编译包含 `arm64e` + `arm64e.x1`（subtype 12，适配 iPhone 18 / iPhone19,x）双切片的未签名 IPA：

1. 在 GitHub 上新建一个仓库（公开或私有均可），将本目录推送上去：
   ```powershell
   cd D:\repo\jinsb-classicfolders3
   git remote set-url origin https://github.com/<你的用户名>/<你的仓库名>.git
   git add -A
   git commit -m "Add ClassicFolders3 Modern mode for jinsb iOS 27"
   git push -u origin main
   ```
2. 打开 GitHub 仓库的 **Actions** 页面 → 选择 **Build jinsb (ClassicFolders3) IPA**（推送后会自动触发，也可点击 **Run workflow** 手动触发）。
3. 构建完成后，在底部 **Artifacts** 下载 `jinsb-ClassicFolders3-ipa`，解压得到 `jinsb-ClassicFolders3.ipa`。
4. **安装注意事项**：请使用**保留 `arm64e`（及 `arm64e.x1`）架构**的签名/侧载工具直接安装 IPA（不要放入 LiveContainer）。
5. 打开 `jinsb` → **插件 (Tweaks)** → 打开 **ClassicFolders3** 开关（可点进去调材质和列数）→ 回到 **日志 (Log)** 点按 **注入 (Inject)** → 返回主屏幕点开文件夹体验。

## 调试排查

若真机上遇到显示异常或未生效，请在 `jinsb` 的 **日志 (Log)** 页面点击右上角分享按钮导出 `jinsb_log.txt`，查看包含 `[ClassicFolders3]` 与 `[HOOK]` 的日志行即可精确定位。
