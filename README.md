<div align="center">

# 🚀 Hammerspoon 自动化配置

**macOS 效率提升利器 | 锁屏断网 | 快捷键管理 | 窗口布局**

[![macOS](https://img.shields.io/badge/macOS-10.12+-blue.svg)](https://www.apple.com/macos/)
[![Hammerspoon](https://img.shields.io/badge/Hammerspoon-0.9.97+-orange.svg)](https://www.hammerspoon.org/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.3.2-brightgreen.svg)](CHANGELOG.md)

[功能特性](#-功能特性) • [快速开始](#-快速开始) • [配置说明](#-配置说明) • [常见问题](#-常见问题) • [更新日志](CHANGELOG.md)

</div>

---

## ✨ 功能特性

### 🔒 智能锁屏断网

真正锁屏（需要输入密码）时自动断开网络，解锁后 2 秒自动恢复。

- ✅ 真正锁屏（`Cmd+Ctrl+Q`）→ 自动断网
- ✅ 解锁后 2 秒 → 自动恢复网络
- ❌ 屏幕节能熄屏 → 不触发断网（v1.3 优化）
- 🔍 带验证和重试机制，确保网络真正断开

> **为什么需要这个功能？**  
> 在公共场所或办公室，锁屏时自动断网可以防止网络攻击和数据泄露，提升安全性。

### ⌨️ 快捷键管理

### ⌨️ 快捷键管理

一键控制常用应用，提升工作效率。所有快捷键都有防抖保护，避免误触发。

| 快捷键 | 功能 | 模式 | 说明 |
|:------:|------|:----:|------|
| **F1** | Clash Verge | 🔄 Kill | 按一次启动，再按关闭 |
| **F2** | Chrome | 📦 最小化 | 显示/最小化所有窗口 |
| **F3** | 窗口布局 | 🔁 循环 | 左半→右半→全屏→居中 |
| **F4** | Kiro | 📦 最小化 | 显示/最小化（不关闭） |
| **F5** | 刷新页面 | ⟳ 刷新 | 模拟 `Cmd+R` |
| **F6** | 终端 | 🔄 Kill | 按一次启动，再按关闭 |
| **F7** | 剪贴板历史 | 📋 切换 | 显示/隐藏历史记录 |

### 🪟 智能窗口管理

按 **F3** 循环切换窗口布局，无需记忆复杂快捷键：

```
左半屏 → 右半屏 → 全屏 → 居中 70% → 左半屏 ...
```

### 📋 剪贴板历史

- 自动记录最近 20 条复制内容
- 按 **F7** 快速调出历史记录
- 支持搜索和快速粘贴
- 再按 **F7** 或 **ESC** 关闭

### 🔄 自动重载配置

修改 `init.lua` 后自动重新加载，无需手动刷新，开发调试更方便。

---

## 🚀 快速开始

## 🚀 快速开始

### 前置要求

- macOS 10.12 或更高版本
- [Hammerspoon](https://www.hammerspoon.org/) 0.9.97+

### 一键安装

```bash
# 1. 安装 Hammerspoon
brew install --cask hammerspoon

# 2. 克隆本仓库
git clone https://github.com/YOUR_USERNAME/hammerspoon-config.git

# 3. 复制配置文件
cp hammerspoon-config/init.lua ~/.hammerspoon/init.lua

# 4. 重新加载配置
# 点击菜单栏 Hammerspoon 图标 → Reload Config
```

### 配置 sudo 免密码（必需）

锁屏断网功能需要 sudo 权限：

```bash
sudo visudo
```

在文件末尾添加（将 `YOUR_USERNAME` 替换为你的用户名）：

```
YOUR_USERNAME ALL=(ALL) NOPASSWD: /usr/sbin/networksetup
```

保存退出：按 `ESC`，输入 `:wq`，回车。

### 授予权限

首次运行时，系统会提示授予辅助功能权限：

1. 打开 **系统偏好设置** → **安全性与隐私** → **隐私** → **辅助功能**
2. 勾选 **Hammerspoon**

### 验证安装

1. 按 `Cmd+Ctrl+Q` 锁屏，应该看到 "LOCK - Disconnecting..." 提示
2. 解锁后应该看到 "UNLOCK - Restoring..." 提示
3. 按 `F1` 测试快捷键功能

---

## ⚙️ 配置说明

## ⚙️ 配置说明

### 自定义网络设备

如果你的网络设备名称不同，修改 `init.lua` 中的常量：

```lua
local WIFI_DEVICE = "en1"           -- Wi-Fi 设备名称
local ETHER_SERVICE = "Ethernet"    -- 以太网服务名称
```

**查看设备名称**：

```bash
networksetup -listallhardwareports
```

### 自定义应用名称

修改快捷键控制的应用：

```lua
local CLASH_APP_NAME = "Clash Verge"     -- F1 控制的应用
local CHROME_APP_NAME = "Google Chrome"  -- F2 控制的应用
local KIRO_APP_NAME = "Kiro"             -- F4 控制的应用
local TERMINAL_APP_NAME = "iTerm"        -- F6 控制的应用
```

**查看应用名称**：

在 Hammerspoon Console 中执行：

```lua
for _, app in ipairs(hs.application.runningApplications()) do
    print(app:name())
end
```

### 更多配置选项

详见 [CONFIG.md](CONFIG.md) 文档，包括：
- 防抖时间调整
- 窗口布局大小
- 剪贴板历史数量
- 日志级别设置
- 自定义快捷键

---

## 🎯 使用技巧

### 锁屏断网最佳实践

1. **区分锁屏和熄屏**：
   - 锁屏（`Cmd+Ctrl+Q`）→ 断网 ✅
   - 屏幕节能熄屏 → 不断网 ❌

2. **系统设置建议**：
   - 系统偏好设置 → 安全性与隐私 → 通用
   - "进入睡眠或开始屏幕保护程序后" → 设置为 5 分钟或更长
   - 这样可以更好地区分熄屏和锁屏

3. **查看日志**：
   - Hammerspoon 菜单 → Console
   - 查看详细的事件日志

### 快捷键使用建议

- **F1-F2**：常用应用快速切换
- **F3**：窗口布局快速调整，适合多任务工作
- **F4**：编辑器快速隐藏/显示，保持专注
- **F5**：快速刷新，适合开发调试
- **F6**：终端快速调用
- **F7**：剪贴板历史，提升复制粘贴效率

---

## 🔧 技术实现

## 🔧 技术实现

### 防抖机制

所有快捷键都实现了防抖保护，防止快速连按导致的重复触发：

```lua
-- F1-F6: 700ms 防抖
state.f1Locked = true
hs.timer.doAfter(0.7, function()
    state.f1Locked = false
end)

-- F5 刷新: 300ms 防抖（更快响应）
```

### 垃圾回收保护

所有监听器和热键都存储在全局变量 `_G` 中，防止被 Lua 垃圾回收：

```lua
_G.lockWatcher      -- 锁屏监听器
_G.f1Hotkey         -- F1 热键
_G.configWatcher    -- 配置文件监听器
_G.clipboardWatcher -- 剪贴板监听器
```

### 网络断开验证

锁屏断网后会验证是否真正断开，确保安全性：

1. ✅ 检查 Wi-Fi 是否关闭
2. ✅ 检查是否有默认路由
3. ✅ 如果未完全断开，自动重试

### 事件监听

使用 `hs.caffeinate.watcher` 监听屏幕事件：

| 事件 | 说明 | 操作 |
|------|------|------|
| `screensDidLock` | 真正锁屏（需要密码） | 🔒 断网 |
| `screensDidUnlock` | 解锁 | 🔓 恢复网络 |
| `screensDidSleep` | 屏幕节能熄屏 | ⏸️ 无操作 |
| `screensDidWake` | 屏幕唤醒 | ⏸️ 无操作 |

---

## ❓ 常见问题

## ❓ 常见问题

<details>
<summary><b>Q: 锁屏时没有断网？</b></summary>

**可能原因**：sudo 免密码配置不正确

**解决方法**：
1. 检查 `/etc/sudoers` 文件配置
2. 确保用户名正确
3. 测试命令：
   ```bash
   sudo -n /usr/sbin/networksetup -setairportpower en1 off
   ```
4. 如果提示需要密码，说明配置未生效

</details>

<details>
<summary><b>Q: 屏幕熄灭时也断网了？</b></summary>

**说明**：如果系统设置了"显示器进入睡眠时要求输入密码"为"立即"，屏幕熄灭会同时触发锁屏。

**解决方法**：
- 系统偏好设置 → 安全性与隐私 → 通用
- "进入睡眠或开始屏幕保护程序后" → 设置为 5 分钟或更长

</details>

<details>
<summary><b>Q: 快捷键不工作？</b></summary>

**可能原因**：应用名称不匹配

**解决方法**：
1. 打开 Hammerspoon Console（菜单 → Console）
2. 查看日志中的错误信息
3. 使用以下命令查看应用名称：
   ```lua
   for _, app in ipairs(hs.application.runningApplications()) do
       print(app:name())
   end
   ```
4. 修改 `init.lua` 中的应用名称常量

</details>

<details>
<summary><b>Q: 如何查看日志？</b></summary>

**方法**：
1. 点击菜单栏 Hammerspoon 图标
2. 选择 "Console"
3. 查看实时日志输出

**日志级别**：
- `log.i()` - 信息
- `log.w()` - 警告
- `log.e()` - 错误
- `log.d()` - 调试

</details>

<details>
<summary><b>Q: 如何自定义快捷键？</b></summary>

参考 [CONFIG.md](CONFIG.md) 文档中的"自定义快捷键"章节。

示例：将 F1 改为 `Cmd+Shift+C`：

```lua
_G.f1Hotkey = hs.hotkey.bind({"cmd", "shift"}, "C", function()
    -- 功能代码
end)
```

</details>

---

## 📁 项目结构

```
.
├── init.lua           # 主配置文件（Lua 脚本）
├── README.md          # 项目说明文档（本文件）
├── CHANGELOG.md       # 版本更新日志
├── CONFIG.md          # 详细配置参考
└── TESTING.md         # 测试指南
```

---

## 🗺️ 路线图

## 🗺️ 路线图

### v1.x 已完成

- [x] 锁屏自动断网
- [x] F1-F7 快捷键管理
- [x] 窗口布局切换
- [x] 剪贴板历史
- [x] 自动重载配置
- [x] 区分锁屏和熄屏（v1.3）

### v2.0 计划中

- [ ] **更多应用快捷键**
  - F8-F12 可绑定更多应用
  - 支持自定义快捷键组合

- [ ] **智能窗口管理**
  - 记住每个应用的窗口布局偏好
  - 多显示器支持
  - 窗口历史记录

- [ ] **网络管理增强**
  - 支持更多网络接口
  - VPN 自动管理
  - 网络状态监控

- [ ] **剪贴板增强**
  - 支持图片历史
  - 剪贴板搜索功能
  - 云同步支持

- [ ] **自动化场景**
  - 时间段自动执行任务
  - 应用启动时自动布局
  - 工作/娱乐模式切换

- [ ] **系统监控**
  - CPU/内存使用率显示
  - 网络流量监控
  - 电池状态提醒

---

## 🤝 贡献指南

欢迎提交 Issue 和 Pull Request！

### 如何贡献

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

### 开发规范

- 修改 `init.lua` 文件
- 测试功能是否正常
- 更新 `README.md` 文档
- 更新 `CHANGELOG.md` 版本日志
- 遵循现有代码风格

---

## 📄 许可证

本项目采用 [MIT License](LICENSE) 开源协议。

---

## 🙏 致谢

- [Hammerspoon](https://www.hammerspoon.org/) - 强大的 macOS 自动化工具
- 所有贡献者和使用者

---

## 📮 联系方式

- 提交 Issue: [GitHub Issues](https://github.com/YOUR_USERNAME/hammerspoon-config/issues)
- 讨论交流: [GitHub Discussions](https://github.com/YOUR_USERNAME/hammerspoon-config/discussions)

---

## ⭐ Star History

如果这个项目对你有帮助，请给个 Star ⭐️

[![Star History Chart](https://api.star-history.com/svg?repos=YOUR_USERNAME/hammerspoon-config&type=Date)](https://star-history.com/#YOUR_USERNAME/hammerspoon-config&Date)

---

<div align="center">

**[⬆ 回到顶部](#-hammerspoon-自动化配置)**

Made with ❤️ by [Your Name](https://github.com/YOUR_USERNAME)

</div>
