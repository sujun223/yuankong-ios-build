# 远控 · iOS 主控端 App（Xcode 工程）

这是 iPhone 主控端的原生 App 工程：一个 WKWebView 外壳 + 地址设置页，把网页控制台包成能装在桌面上的 App。

**为什么不是直接给你一个 `.ipa`**：iOS 的安装包必须在 macOS 上用 Xcode 编译 + 苹果签名，Windows 编译不出 iOS 的二进制文件，这不是靠装工具能解决的。所以这里给你的是**完整可编译的工程**，下面三条路任选一条，都能拿到装进 iPhone 的 App。

- 服务器交互、触控手势、画质切换这些逻辑都在网页控制台里，App 只负责「外壳 + 全屏 + 记住地址 + 关掉浏览器手势干扰」，所以它和 Safari 版看到的是同一套功能，但体验是 App 的体验。

## 工程结构

```
ios/
├── project.yml                 # XcodeGen 工程描述（生成 .xcodeproj）
├── Sources/
│   ├── RemoteCtrlApp.swift     # App 入口
│   ├── RootView.swift          # 主界面：全屏 WebView + 右上角齿轮
│   ├── SetupView.swift         # 服务器地址设置页
│   ├── RemoteWebView.swift     # WKWebView 封装（禁长按菜单/禁缩放/失败提示）
│   ├── Info.plist              # 允许 http 明文、禁状态栏、横竖屏
│   └── Assets.xcassets/        # 1024 图标
└── github-actions/
    └── build-ipa.yml           # 在 GitHub 的 macOS 机器上自动出 ipa
```

App 内已处理好的细节：

- `NSAllowsArbitraryLoads`：否则 iOS 会直接拦掉 `http://` 的自建服务器
- 禁用长按弹菜单、双击缩放、橡皮筋回弹，避免和「长按=右键」的远控手势冲突
- 屏幕常亮，控制过程中不会自动锁屏
- 连不上时显示中文错误页，而不是白屏黑屏
- 地址自动补 `http://` 和结尾 `/`，记住上次连接的服务器

## 路线一：借一台 Mac（最快，10 分钟）

1. Mac 上装 [XcodeGen](https://github.com/yonaskolb/XcodeGen)：`brew install xcodegen`
2. 把本 `ios` 目录拷到 Mac，进入目录执行 `xcodegen generate`
3. 双击生成的 `RemoteCtrl.xcodeproj`
4. Xcode → 左侧选中工程 → Signing & Capabilities → Team 选你自己的 Apple ID（没有就 Add Account 登录，免费账号即可）→ Bundle Identifier 改成一个独一无二的，例如 `com.你的名字.remote`
5. iPhone 用数据线连 Mac，Xcode 顶部设备选你的 iPhone → 点 ▶️ 运行
6. 手机上首次会提示「不受信任的开发者」：设置 → 通用 → VPN 与设备管理 → 信任你自己的证书

装好后有效期 7 天（免费账号限制），到期前重新连 Mac 跑一次即可。

## 路线二：云 Mac（不想借机器）

MacinCloud、MacStadium 这类按小时计费（约 ¥5–10/小时），远程桌面进去后步骤和路线一完全一样。一小时够装完并跑通。

## 路线三：GitHub Actions 自动出包（免费，不用 Mac）

**详细点击级步骤见同目录的 `iOS打包-照着点.md`**，下面是要点：

1. 注册 GitHub，新建一个**私有**仓库
2. 把本 `ios` 目录里的文件推到仓库**根目录**（`project.yml`、`Sources/` 要在根上）
3. `.github/workflows/build-ipa.yml` 已经随工程提供；如果上传时漏了点开头的目录，按文档第 2 步在网页上新建粘贴即可
4. 仓库页面 → **Actions** → 左边选 `build-ios-ipa` → **Run workflow**
5. 等 3–5 分钟，进入这次运行 → 页面底部 **Artifacts** → 下载 `RemoteCtrl-unsigned-ipa`
6. 解压得到 `RemoteCtrl-unsigned.ipa`

这个 ipa 是**未签名**的，不能直接装。签名有两个办法：

- **爱思助手**（Windows 可用）：工具 → IPA 签名 → 导入这个 ipa → 用你的 Apple ID 登录签名 → 装到手机。免费账号同样是 7 天
- **签名服务**：淘宝/第三方 iOS 签名站，把 ipa 发过去，他们用企业证书签，装上能长期用（一年几十到几百元）

## 参数速查

| 项 | 值 |
| --- | --- |
| Bundle ID | `com.yuankong.remote`（可改） |
| 最低系统 | iOS 15.0 |
| 设备 | 仅 iPhone |
| 版本 | 2.0 (1) |
| 编译方式 | XcodeGen + xcodebuild，无需 CocoaPods |

## 常见问题

- **白屏**：地址没填对，或电脑上 `RemoteServer.exe` 没启动。点右上角齿轮改地址重连。
- **提示「本地网络」权限**：允许，否则连不上局域网里的电脑。
- **Tailscale 的 100.x 地址连不上**：先确认 iPhone 上 Tailscale 处于已连接状态，电脑端也登录了同一账号。
- **App 里长按变成系统菜单**：已经禁用了，如果还出现说明系统版本行为变化，反馈我改。 
- **装完图标是白块**：用路线三打包时如果 Xcode 版本较新，可能是图标编译没生效，改用路线一在 Xcode 里直接运行即可。