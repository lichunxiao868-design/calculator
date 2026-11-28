# 计算器 · iOS 原生 App

SwiftUI 写的单机计算器，无任何第三方依赖、不联网、无广告。
支持 `+ − × ÷`、括号、百分号、正负号、退格、清空。

```
IosCalculatorNative/
├── CalculatorApp/
│   ├── CalculatorApp.swift    App 入口
│   ├── ContentView.swift      界面与按键逻辑
│   └── Calculator.swift       表达式解析（递归下降，不用 NSExpression）
├── project.yml                XcodeGen 配置（云编译用）
├── .github/workflows/ios.yml  GitHub Actions 云编译
└── README.md
```

> 这份工程**没有在本机编译过**：编译 iOS 必须有 macOS + Xcode，而当前机器是 Windows。
> 代码是按可编译写的，但第一次构建可能需要微调，报错发我即可。

---

## 路线 A：你有 Mac（最快，10 分钟）

1. 打开 Xcode → **File → New → Project… → iOS → App**
   - Product Name：`Calculator`
   - Interface：**SwiftUI**
   - Language：**Swift**
   - 取消勾选 Core Data / Tests
2. 删掉 Xcode 自动生成的 `ContentView.swift`（Move to Trash）。
3. 把本目录 `CalculatorApp/` 里的三个 `.swift` 文件拖进工程（勾选 *Copy items if needed*，Target 选 Calculator）。
4. 选中工程 → **Signing & Capabilities** → Team 选你的 Apple ID（没有就 Add Account）。
   如果提示 bundle id 冲突，把 `com.local.calculator` 改成 `com.你的名字.calculator`。
5. iPhone 用数据线连上 Mac，顶部设备选你的 iPhone → 点 ▶ 运行。
6. 首次运行需要在 iPhone 上信任开发者：
   **设置 → 通用 → VPN与设备管理 → 开发者App → 信任**。

免费 Apple ID 的限制：**签名 7 天过期**，到期后手机上的 App 打不开，需要重新连 Mac 跑一次。
加入 Apple Developer Program（$99/年）后可以 1 年有效，也能用 TestFlight 装。

---

## 路线 B：你没有 Mac（云编译 + Windows 签名）

### B1. 用一个 GitHub 仓库编译

1. 注册/登录 GitHub，新建一个**私有**仓库（private，源码不外泄）。
2. 把本目录所有文件传上去（网页拖拽上传即可，注意 `.github/workflows/ios.yml` 要保留目录结构）。
3. 进入仓库 **Actions** 标签 → 左侧 `build-ios` → 右侧 **Run workflow**。
4. 等 3~6 分钟，任务完成后在页面底部 **Artifacts** 下载 `Calculator-unsigned-ipa`。
5. 解压得到 `Calculator-unsigned.ipa`（未签名，直接装会失败，下一步签名）。

### B2. 在 Windows 上签名并装进 iPhone

1. 装 **Apple Devices**（微软商店搜 "Apple Devices"）或 iTunes，用来让电脑识别 iPhone。
2. 装 **Sideloadly**（sideloadly.io），打开后：
   - IPA 选刚才那个文件；
   - Apple ID 填你的（普通账号即可，不要开双重认证的备用密码，用主密码）；
   - 连上 iPhone，点 Start，输入 Apple ID 密码。
3. 装完后同样要信任：**设置 → 通用 → VPN与设备管理 → 开发者App → 信任**。
4. 7 天后 App 会打不开，重新用 Sideloadly 签一次（同一个 Apple ID、同一个 bundle id，会覆盖安装，数据保留）。

免费账号的硬限制（苹果定的，绕不过）：

- 签名 **7 天**过期；
- 同时最多 **3 个**自签 App；
- 每周要重新签一次（Sideloadly 有自动续签功能，但电脑得开着）。

想彻底摆脱 7 天：加入 Apple Developer Program（$99/年），签名 1 年有效。

---

## 关于 iOS 26

你的机器是 iPhone 13 / iOS 26.2.1：

- TrollStore 那类"永久签名"工具只支持到 iOS 17.0，**26 用不了**；
- 所以要么 7 天重签，要么 $99/年，没有第三条路；
- 好消息是：用 iOS 17 SDK 编译的 App 在 iOS 26 上正常运行，不需要改代码。

---

## 常见报错

| 报错 | 原因 | 处理 |
|---|---|---|
| `No signing certificate found` | 没选 Team | Signing & Capabilities 里选 Apple ID |
| `The app ID cannot be registered` | bundle id 被别人占用 | 改成 `com.你的名字.calculator` |
| `Untrusted Developer` | 没信任证书 | 设置 → 通用 → VPN与设备管理 → 信任 |
| `Unable to install`（Sideloadly） | 手机没解锁 / 没信任电脑 | 解锁手机，点"信任此电脑" |
| 云编译 `xcodegen: command not found` | brew 步骤失败 | 重跑一次 workflow |

---

## 想改成别的 App

这套工程就是"一个 App 的最小骨架"：入口 + 一个界面 + 一份纯逻辑。
换成记账、单位换算、报价工具，只需要替换 `ContentView.swift` 和业务逻辑文件，编译/签名流程完全不变。
