# ZolaPush

<p align="center">
  <strong>Thư viện động siêu nhẹ sửa lỗi thông báo đẩy Zalo tự ký · 超轻量级自签 Zalo 推送修复动态库 · Ultra-Lightweight Push Notification Fix for Sideloaded Zalo</strong>
</p>

<p align="center">
  <a href="#tiếng-việt">🇻🇳 Tiếng Việt</a> ·
  <a href="#中文说明">🇨🇳 中文说明</a> ·
  <a href="#english">🇺🇸 English</a> ·
  <a href="https://github.com/FadedRK/ZolaPush/releases">📦 Releases</a>
</p>

---

## Tiếng Việt

### Giới thiệu

**ZolaPush** là thư viện động siêu nhẹ (~69 KB, chỉ liên kết `Foundation` và `Security`, **không liên kết `UIKit`**), tiêu tốn cực ít RAM để chạy an toàn tuyệt đối trong giới hạn ~24 MB của iOS `NotificationServiceExtension`.

Thư viện giải quyết triệt để lỗi Zalo tự ký (qua **LCsign / ESign / GBox / KSign**) chỉ hiện dòng thông báo mặc định:
> `"You've got new notification"` thay vì nội dung tin nhắn và tên người gửi thật.

### Nguyên lý hoạt động

Bản Zalo gốc mã hóa cứng 6 App Groups (`group.vn.com.vng.zingalo`, `group.noti.vn.com.vng.zingalo`, `group.zsettings.*`, `group.zfriends.*`, `group.zcontacts.*`, `group.zgroups.*`) và Keychain Access Group (`CVB6BX97VM.group.keychain.vn.com.vng.zalo`). Khi tự ký bằng chứng chỉ khác, ứng dụng chính không thể lưu khóa giải mã đẩy (`ZSDSessionEntity.cryptKeyData`) và danh bạ vào App Group gốc, khiến tiện ích thông báo (`NotificationServiceExtension`) không giải mã được tin nhắn.

Khi chạy, **ZolaPush** tự động đọc `Entitlements` thật của chứng chỉ hiện tại (ưu tiên `LC_CODE_SIGNATURE` trong Mach-O, dự phòng `embedded.mobileprovision`) và chuyển hướng đối xứng ở cả 2 tiến trình:
- **App Group (gộp 6 vào 1 kèm thư mục con riêng biệt)**: Chặn `-[NSFileManager containerURLForSecurityApplicationGroupIdentifier:]` và ánh xạ mỗi Group gốc sang thư mục `<RealAppGroup>/ZolaPush_AG/<group_id>` để tránh xung đột dữ liệu MMKV / CoreData.
- **NSUserDefaults Suite**: Chặn `-[NSUserDefaults initWithSuiteName:]` sang App Group thật được cấp phép.
- **Keychain Access Group**: Chặn `SecItemAdd / CopyMatching / Update / Delete` bằng `fishhook`, chuyển sang Keychain Group dùng chung giữa ứng dụng chính & extension và tự động dự phòng khi gặp mã lỗi `-34018`.

### ⚠️ Yêu cầu bắt buộc trước khi ký

> [!IMPORTANT]
> 1. **Chứng chỉ ký phải có cả `Push Notifications` và `App Groups`** (chứng chỉ Apple Developer trả phí hoặc chứng chỉ doanh nghiệp hỗ trợ đẩy; **chứng chỉ Apple ID miễn phí 7 ngày không hoạt động**).
> 2. Khi ký, **TUYỆT ĐỐI KHÔNG** bật tùy chọn **"Xóa PlugIns / Remove PlugIns"** (phải giữ nguyên `NotificationServiceExtension`).
> 3. **Khi cài nhiều bản Zalo (nhân bản / clone)**: mỗi bản Zalo phải gán một **App Group riêng biệt**, tránh các bản ghi đè khóa phiên lẫn nhau.

### Hướng dẫn chèn bằng hình ảnh

#### 1. LCsign (Dùng 2 file `ZolaPushA.dylib` và `ZolaPushB.dylib`)

Do LCsign sẽ tự ghi đè nếu chèn 2 file trùng tên, bản phát hành cung cấp sẵn 2 file giống hệt chức năng nhưng tách biệt tên & `@rpath`:
1. Tải **`ZolaPushA.dylib`** và **`ZolaPushB.dylib`** (hoặc gói **`ZolaPush_v1.0.0.zip`**) tại [Releases](https://github.com/FadedRK/ZolaPush/releases).
2. Nhập **`ZolaPushA.dylib`**, giữ nguyên mục tiêu **`Qua LoadControl`** (hoặc ứng dụng chính).
3. Nhập **`ZolaPushB.dylib`**, bấm vào mục tiêu tiêm và tích chọn **`NotificationServiceExtension`** như hình bên dưới:

<p align="center">
  <img src="assets/lcsign_select_nse.jpg" alt="LCsign select NotificationServiceExtension" width="320" />
  &nbsp;&nbsp;
  <img src="assets/lcsign_overview.jpg" alt="LCsign injection overview" width="320" />
</p>

4. Ký, cài đặt và mở Zalo đăng nhập 1 lần để ứng dụng chính đồng bộ khóa phiên, sau đó thoát nền để kiểm tra thông báo đẩy.

#### 2. ESign / GBox / KSign

- Trong phần thêm thư viện (Libraries / Dylibs), có thể nhập **1 file** `ZolaPushA.dylib` rồi tích chọn đồng thời **cả ứng dụng chính (`Zalo`) và `NotificationServiceExtension.appex`**;
- Nếu công cụ ký của bạn không cho chọn nhiều mục tiêu trên cùng 1 dylib, hãy nhập riêng `ZolaPushA.dylib` vào ứng dụng chính và `ZolaPushB.dylib` vào `NotificationServiceExtension.appex` tương tự LCsign.

---

## 中文说明

### 项目简介

**ZolaPush** 是一个超轻量级 iOS 动态库（仅 ~69 KB，只链接 `Foundation` 与 `Security` 框架，**零 `UIKit` 依赖**，极低内存占用，安全适配 `NotificationServiceExtension` ~24 MB 内存上限），专门用于解决自签版 Zalo（**LCsign / ESign / GBox / KSign**）收到远程推送时只显示 `"You've got new notification"` 的问题。

### 工作原理

原版 Zalo 硬编码了 6 个 App Groups（`group.vn.com.vng.zingalo`、`group.noti.vn.com.vng.zingalo`、`group.zsettings.*`、`group.zfriends.*`、`group.zcontacts.*`、`group.zgroups.*`）和 Keychain Access Group（`CVB6BX97VM.group.keychain.vn.com.vng.zalo`）。重签后由于签名权限中不再包含这些原版 ID，主程序无法将推送解密密钥（`ZSDSessionEntity.cryptKeyData`）与好友昵称写入共享容器，通知扩展也读不到密钥，从而退化为默认占位提示。

**ZolaPush** 在进程启动时自动解析当前签名的真实 `Entitlements`（优先解析 Mach-O `LC_CODE_SIGNATURE`，兜底读取 `embedded.mobileprovision`），并在**主程序**与**通知扩展**两端对称执行：
- **App Group 6 合 1 子目录隔离重定向**：Hook `-[NSFileManager containerURLForSecurityApplicationGroupIdentifier:]`，将原版 6 个 Group 分别映射到 `<真实 App Group>/ZolaPush_AG/<原 Group ID>` 子目录，彻底避免 MMKV / CoreData 文件冲突；
- **NSUserDefaults Suite 重定向**：Hook `-[NSUserDefaults initWithSuiteName:]` 到当前真实 App Group（兼容 `cfprefsd` 严格校验）；
- **Keychain 访问组重定向与 `-34018` 容错**：通过轻量 `fishhook` 拦截 `SecItemAdd / CopyMatching / Update / Delete`，统一改写为主程序与扩展共有的 Keychain Access Group，遇 `errSecMissingEntitlement (-34018)` 自动降级重试。

### ⚠️ 使用前提（必读）

> [!IMPORTANT]
> 1. **证书权限要求**：签名证书必须同时包含 **Push Notifications (`aps-environment`)** 与 **App Groups (`com.apple.security.application-groups`)** 权限（**免费 7 天个人证书不可用**）。
> 2. **严禁删除扩展**：签名时**绝对不要**勾选「移除插件 / 删除扩展（Remove PlugIns）」，必须保留 `NotificationServiceExtension`。
> 3. **多开场景注意**：若安装多个 Zalo 分身，请为每个分身分配**各自独立的 App Group**，防止不同账号之间的推送密钥互相覆盖。

### 图文注入教程

#### 1. LCsign（使用双份文件 `ZolaPushA.dylib` + `ZolaPushB.dylib`）

为适配 LCsign 同名动态库会互相覆盖的机制，Release 提供内容相同、但 `@rpath` 独立的 A / B 两份文件：
1. 前往 [Releases](https://github.com/FadedRK/ZolaPush/releases) 下载 `ZolaPushA.dylib` 与 `ZolaPushB.dylib`（或合集包 `ZolaPush_v1.0.0.zip`）；
2. 导入 **`ZolaPushA.dylib`**，保持注入目标为 **`Qua LoadControl`**（或主程序）；
3. 导入 **`ZolaPushB.dylib`**，点击其注入目标并勾选 **`NotificationServiceExtension`**（见下方两张配置示意）：

<p align="center">
  <img src="assets/lcsign_select_nse.jpg" alt="LCsign 选择 NotificationServiceExtension" width="320" />
  &nbsp;&nbsp;
  <img src="assets/lcsign_overview.jpg" alt="LCsign 注入总览" width="320" />
</p>

4. 签名安装后，先打开一次 Zalo 主程序完成登录与本地会话同步，再切回后台测试远程消息推送。

#### 2. ESign / GBox / KSign

- 导入 `ZolaPushA.dylib`，在注入目标中同时勾选 **主程序（`Zalo`）** 与 **`NotificationServiceExtension.appex`**；
- 如当前工具不支持单份 dylib 同时勾选多个目标，直接像 LCsign 一样分别将 `ZolaPushA.dylib` 注入主程序、`ZolaPushB.dylib` 注入 `NotificationServiceExtension.appex` 即可。

---

## English

### Overview

**ZolaPush** is an ultra-lightweight iOS dynamic library (~69 KB, linked strictly against `Foundation` and `Security` with **zero `UIKit` dependency**), engineered to stay well within the ~24 MB memory ceiling of iOS `NotificationServiceExtension`. It fixes the `"You've got new notification"` fallback on sideloaded / self-signed Zalo IPAs (**LCsign / ESign / GBox / KSign**).

### How It Works

Stock Zalo hardcodes 6 App Groups (`group.vn.com.vng.zingalo`, `group.noti.vn.com.vng.zingalo`, `group.zsettings.*`, `group.zfriends.*`, `group.zcontacts.*`, `group.zgroups.*`) and a Keychain Access Group (`CVB6BX97VM.group.keychain.vn.com.vng.zalo`). When re-signed with a different certificate, the main app cannot persist its push decryption key (`ZSDSessionEntity.cryptKeyData`) and contact metadata into those groups, leaving `NotificationServiceExtension` unable to decrypt incoming APNs payloads.

At load time, **ZolaPush** dynamically reads the process's actual signed `Entitlements` (from Mach-O `LC_CODE_SIGNATURE`, falling back to `embedded.mobileprovision`) and symmetrically redirects both the main app and the extension:
- **6-into-1 Isolated App Group Containers**: Swizzles `-[NSFileManager containerURLForSecurityApplicationGroupIdentifier:]` into isolated `<RealAppGroup>/ZolaPush_AG/<group_id>` subdirectories to prevent MMKV / CoreData file collisions.
- **NSUserDefaults Suite Redirection**: Swizzles `-[NSUserDefaults initWithSuiteName:]` to the granted App Group ID.
- **Keychain Access Group Redirection**: Rebinds `SecItemAdd / CopyMatching / Update / Delete` via `fishhook` to the shared Keychain Access Group with automatic fallback retries on `errSecMissingEntitlement (-34018)`.

### ⚠️ Prerequisites

> [!IMPORTANT]
> 1. Your signing certificate **must** include **Push Notifications (`aps-environment`)** and **App Groups (`com.apple.security.application-groups`)** (free 7-day Apple ID certificates will not work).
> 2. **Do NOT** enable **"Remove PlugIns / Delete Extensions"** when signing — `NotificationServiceExtension` must be preserved.
> 3. For **cloned / multi-instance** installs, assign a **distinct App Group** to each clone so session keys do not overwrite one another.

### Injection Guide

- **LCsign**: Download `ZolaPushA.dylib` and `ZolaPushB.dylib` (separate `@rpath` IDs to avoid LCsign's same-filename overwrite). Keep `ZolaPushA.dylib` on `Qua LoadControl` / main binary, and assign `ZolaPushB.dylib` to `NotificationServiceExtension` (see screenshots above).
- **ESign / GBox / KSign**: Inject `ZolaPushA.dylib` into both the main `Zalo` binary and `NotificationServiceExtension.appex` (or inject `ZolaPushA.dylib` into main app and `ZolaPushB.dylib` into `NotificationServiceExtension.appex`).
- Launch Zalo once after installing so the main app syncs keys into the shared container, then background the app to verify notifications.

---

## Build From Source / 编译方法

Requires an iOS `arm64` clang toolchain (e.g., Theos / Xcode) and `ldid`:

```bash
# Build single ZolaPush.dylib
make clean && make && make verify

# Build dual-copy release (build/release/ZolaPushA.dylib, ZolaPushB.dylib, ZolaPush_v1.0.0.zip)
make release VERSION=1.0.0
```

Verify zero `UIKit` linkage:
```bash
otool -L build/release/ZolaPushA.dylib
```

---

## Credits & Disclaimer / 致谢与免责声明

- Symbol rebinding powered by Meta's [fishhook](https://github.com/facebook/fishhook) (BSD License), hardened for iOS 15–18+ `__DATA_CONST` & arm64e PAC.
- Released under the [MIT License](LICENSE).
- **Disclaimer**: This project is intended solely for educational research and personal compatibility restoration on self-signed iOS apps. It is not affiliated with or endorsed by VNG Corporation / Zalo.
