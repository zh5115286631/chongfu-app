# 重复提取 · 安卓安装包

纯粹打包用仓库：网页版在 [chongfu-tiqu](https://github.com/zh5115286631/chongfu-tiqu)，这里把它包成 APK。

## 安装包在哪里

右侧 **Releases** → 最新一版 → 下载 `chongfu-tiqu.apk`，手机点开安装。

> 首次安装需在手机上允许「安装未知应用」。每次重新构建会重新签名，装过旧版要先卸载。

## 怎么打包的

不用 Gradle，也不需要本地安卓环境，GitHub Actions 云端执行 `build.sh`：

1. `icon.b64` 解码成启动图标
2. 拉取网页版的 `index.html` 放进 `assets/`
3. `aapt2` 编译资源、链接 APK
4. `javac` 编译 `MainActivity.java`（WebView 加载本地页面）
5. `d8` 转 dex、`zipalign` 对齐、`apksigner` 签名

## 文件

| 文件 | 作用 |
|---|---|
| `AndroidManifest.xml` | 应用名「重复提取」、图标、最小 SDK 21 |
| `src/com/duwo/chongfu/MainActivity.java` | WebView 壳，加载 `file:///android_asset/index.html` |
| `build.sh` | 命令行打包脚本 |
| `icon.b64` | 图标（base64 文本，构建时解码为 png） |
| `.github/workflows/build-apk.yml` | 云端自动构建并发 Release |

## 注意

- 应用不申请 INTERNET 权限，完全离线运行
- 输入记录存在本机（localStorage）
- 内部计算工具，结果仅供参考
