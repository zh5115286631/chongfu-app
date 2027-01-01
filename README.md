# 重复提取 · 安卓安装包

纯粹打包用仓库：网页版在 [chongfu-tiqu](https://github.com/zh5115286631/chongfu-tiqu)，这里把它包成 APK。

## 当前版本：1.4（versionCode 5）

结果区三个开关：**生肖 / 波色 / 家禽野兽**，横排在标题下方，默认都开，状态各自记住。

- 波色：红波/蓝波/绿波直接染在号码和号框上
- 家禽野兽：号码前多一个小标（家=琥珀、野=蓝）
  - 家禽 25 个：01 06 08 09 10 12 13 18 20 21 22 24 25 30 32 33 34 36 37 42 44 45 46 48 49
  - 野兽 24 个：02 03 04 05 07 11 14 15 16 17 19 23 26 27 28 29 31 35 38 39 40 41 43 47
- 单双筛选、一键复制（每行 8 个，带生肖/家野/波色）保留

## 安装包在哪里

1. 右侧 **Releases** → `v1.4.0` → 下载 `chongfu-tiqu.apk`
2. 仓库内直链：`dist/chongfu-tiqu-1.4.apk`（每次构建自动归档，不用进 Releases 也能拿）

> 首次安装需在手机上允许「安装未知应用」。云端每次重新构建会重新签名，装过旧版要先卸载。

## 怎么打包的

不用 Gradle，也不需要本地安卓环境，GitHub Actions 云端执行 `build.sh`：

1. `icon.b64` 解码成启动图标，并写一份 `assets/icon.png` 给页面用
2. 拉取网页版的 `index.html` 放进 `assets/`（并用 grep 校验带波色/家禽野兽代码，不对就当场失败）
3. `aapt2` 编译资源、链接 APK
4. `javac` 编译 `MainActivity.java`（WebView 加载本地页面）
5. `d8` 转 dex、`zipalign` 对齐、`apksigner` 签名
6. 发 Release，并把 apk 归档回仓库 `dist/`

## 文件

| 文件 | 作用 |
|---|---|
| `AndroidManifest.xml` | 应用名「重复提取」、图标、最小 SDK 21 |
| `src/com/duwo/chongfu/MainActivity.java` | WebView 壳，加载 `file:///android_asset/index.html` |
| `build.sh` | 命令行打包脚本 |
| `icon.b64` | 图标（base64 文本，构建时解码为 png） |
| `.github/workflows/build-apk.yml` | 云端自动构建、发 Release、归档到 dist |
| `dist/chongfu-tiqu-1.4.apk` | 最新安装包（构建时自动写入） |

## 注意

- 应用不申请 INTERNET 权限，完全离线运行
- 输入记录存在本机（localStorage）
- 内部计算工具，结果仅供参考
