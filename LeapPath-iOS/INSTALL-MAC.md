# 在 Mac 上装到 iPhone（约 5 分钟）

我无法远程操作你的 Xcode。仓库里已经带好 **`LeapPath.xcodeproj`**，你双击即可打开，不必再装 XcodeGen。

## 1. 拉取最新代码

在终端：

```bash
cd ~/你放仓库的路径/Temp
git fetch origin
git checkout cursor/leap-path-checkin-3728
git pull origin cursor/leap-path-checkin-3728
```

或用 GitHub Desktop / Cursor 打开同一分支。

## 2. 用 Xcode 打开工程

```bash
open LeapPath-iOS/LeapPath.xcodeproj
```

也可在 Finder 里双击：`Temp/LeapPath-iOS/LeapPath.xcodeproj`

## 3. 签名（装到真机必须）

1. 左侧点最上方蓝色 **LeapPath** 工程  
2. 选 TARGET **LeapPath** → **Signing & Capabilities**  
3. 勾选 **Automatically manage signing**  
4. **Team** 选你的 Apple ID（没有就：Xcode → Settings → Accounts → `+` → Apple ID）  
5. 若 Bundle Identifier 冲突，改成例如：`com.你的名字.leappath`

## 4. 装到 iPhone

1. 用数据线连 iPhone，解锁，点「信任」  
2. Xcode 顶部设备列表选你的 **iPhone**（不要选 Simulator 若你要真机）  
3. 按 ▶ **Run**  
4. 若提示「未受信任的开发者」：  
   **设置 → 通用 → VPN与设备管理 → 开发者 App → 信任**

完成后主屏会出现 **「跃径」**。

## 常见问题

| 现象 | 处理 |
|------|------|
| Team 灰色 / 无法签名 | 先在 Xcode → Settings → Accounts 登录 Apple ID |
| iPhone 灰掉不可选 | 线连好、解锁、信任电脑；iOS 需开启开发者模式（设置 → 隐私与安全性） |
| App Icon 警告 | 可忽略，Debug 安装不受影响 |
| 需要 Xcode 15+ / iOS 17+ | 本工程最低 iOS 17 |

装好后若编译报错，把 Xcode 红色报错全文发我即可继续改。
