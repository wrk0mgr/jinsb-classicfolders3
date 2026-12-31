# ClassicFolders 3 for jinsb (Modern Mode)

适配 [jinsb](https://github.com/34306/jinsb)（iOS 27.0+）的 **ClassicFolders 3 现代模式**独立插件源，无需重新打包或重签 `jinsb` IPA。

## 添加源地址（推荐）

打开原版 **jinsb** → **软件源（Sources）** → 点击右上角 **+**，添加以下地址即可直接安装：

```text
https://raw.githubusercontent.com/wrk0mgr/jinsb-classicfolders3/main
```

> 如果已在仓库 Settings → Pages 中开启 `main` 分支根目录部署，也可以使用：
> `https://wrk0mgr.github.io/jinsb-classicfolders3`

## 功能特点

- **纯代码绘制现代模式**：使用 `UIVisualEffectView`（支持自动 / 浅色 / 深色 / 轻薄 / 液态玻璃）与 `CAShapeLayer` 单块圆角+三角缺口遮罩，无外部图片资源。
- **主屏与 Dock 双向适配**：主屏幕文件夹向下展开、Dock 文件夹向上翻转展开，自动平移主屏与 Dock 图标（使用叠加 `CGAffineTransform`，兼容 `AtriaLite` 等布局插件）。
- **原生交互保留**：直接复用系统文件夹标题编辑（抖动模式重命名）与点击外部关闭手势；App 资源库文件夹不受影响。
- **无残留切换**：在 `jinsb` 的插件列表关闭开关即可实时恢复系统原生文件夹；退出 `jinsb` 时通过 `whenGone` 自动还原文件夹网格列数。

## 本地重建源索引

修改 `src/tweaks/ClassicFolders3/tweak.js` 或 `package.json` 后，运行：

```bash
python tools/make_source.py src -o .
```

然后提交并推送到 `main` 分支，在 `jinsb` 中刷新源即可在线更新。

## 致谢

- ClassicFolders 3 原始设计：[CoolStar](https://github.com/coolstar/classicfolders2) / [Lizynz/classicfolders3-oss](https://github.com/Lizynz/classicfolders3-oss)
- 运行时与软件源格式：[34306/jinsb](https://github.com/34306/jinsb)
