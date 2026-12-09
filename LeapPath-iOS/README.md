# 跃径（LeapPath）iOS App

把转行计划（**阶段 0–2**）做成可在 iPhone 上打卡的 App：今日习惯、里程碑、阶段 2 十二周作战、第 12 周 A/B/C/D 门闸、无限小目标。数据存在手机本地。

## 在 Mac 上用 Xcode 打开（推荐）

### 方法 A：用 XcodeGen（最快）

1. 安装 [XcodeGen](https://github.com/yonaskolb/XcodeGen)（若未装）：
   ```bash
   brew install xcodegen
   ```
2. 进入本目录并生成工程：
   ```bash
   cd LeapPath-iOS
   xcodegen generate
   open LeapPath.xcodeproj
   ```
3. 在 Xcode 顶部选你的 **Team**（Signing & Capabilities），连上 iPhone 或选模拟器，按 ▶ Run。

### 方法 B：Xcode 新建工程后拖入源码

1. 打开 Xcode → **File → New → Project → iOS → App**
2. Product Name: `LeapPath`，Interface: **SwiftUI**，Language: **Swift**，最低 iOS **17.0**
3. 删掉自动生成的 `ContentView.swift` / 默认 App 文件内容
4. 把本仓库 `LeapPath-iOS/LeapPath/` 下全部文件拖进工程（勾选 Copy items if needed）
5. 确认 Target → Signing 选好 Team，Run

## App 里有什么

| Tab | 功能 |
|-----|------|
| **今日** | 按香港时区打卡；记录分钟；近 28 日热力；显示当前阶段时长建议 |
| **计划** | 阶段 0–2 里程碑勾选；Capstone D 组关键日期 |
| **参考** | 说唱／短写题／AML 指引／HKICPA／求职链接；点开跳转，看完勾选 |
| **阶段2** | 第 1–12 周作战记录；第 12 周门闸复盘（可自动建议 A/B/C/D） |
| **目标** | 无限添加小目标／习惯；可重置种子数据 |

## 成功定义（写在 App 里）

拿到 **KYC／CDD／EDD／AML 相关岗（含合约）** 即阶段 2 达标；可在「阶段2」页打开「已拿到相关 offer」。

## 注意

- 真机调试需要 Apple ID 免费或付费开发者账号签名。
- 本 App **不上架也可用**：用 Xcode 装到你的 iPhone 即可。
- 数据仅本地 Documents，卸装 App 会清空。
