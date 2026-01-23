<div align="center">

# 🚀 Hammerspoon 自动化配置

**macOS 效率提升利器 | 锁屏断网 | 快捷键管理 | 窗口布局**

[English](README.md) | 简体中文

[![macOS](https://img.shields.io/badge/macOS-10.12+-blue.svg)](https://www.apple.com/macos/)
[![Hammerspoon](https://img.shields.io/badge/Hammerspoon-0.9.97+-orange.svg)](https://www.hammerspoon.org/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.3.2-brightgreen.svg)](CHANGELOG.md)

</div>

---

## ✨ 核心功能

### 🔒 智能锁屏断网

- ✅ 真正锁屏（`Cmd+Ctrl+Q`）→ 自动断网
- ✅ 解锁后 2 秒 → 自动恢复网络
- ❌ 屏幕节能熄屏 → 不触发断网
- 🔍 带验证和重试机制

> 在公共场所或办公室，锁屏时自动断网可以防止网络攻击和数据泄露。

### ⌨️ 快捷键管理

| 快捷键 | 功能 | 说明 |
|:------:|------|------|
| **F1** | Clash Verge | 启动/关闭 |
| **F2** | Chrome | 显示/最小化 |
| **F3** | 窗口布局 | 左半→右半→全屏→居中 |
| **F4** | Kiro | 显示/最小化 |
| **F5** | 刷新页面 | 模拟 Cmd+R |
| **F6** | 终端 | 启动/关闭 |
| **F7** | 剪贴板历史 | 显示/隐藏（20条） |

### 🪟 窗口管理

按 **F3** 循环切换：左半屏 → 右半屏 → 全屏 → 居中 70%

### 📋 剪贴板历史

- 自动记录最近 20 条
- 按 **F7** 快速调出
- 支持搜索和粘贴

---

## 🚀 快速开始

### 1. 安装 Hammerspoon

```bash
brew install --cask hammerspoon
```

### 2. 克隆配置

```bash
git clone https://github.com/YOUR_USERNAME/hammerspoon-config.git
cp hammerspoon-config/init.lua ~/.hammerspoon/init.lua
```

### 3. 配置 sudo 免密码

```bash
sudo visudo
```

添加（替换 `YOUR_USERNAME` 为你的用户名）：

```
YOUR_USERNAME ALL=(ALL) NOPASSWD: /usr/sbin/networksetup
```

### 4. 授予权限

系统偏好设置 → 安全性与隐私 → 隐私 → 辅助功能 → 勾选 Hammerspoon

### 5. 重新加载

点击菜单栏 Hammerspoon 图标 → Reload Config

---

## ⚙️ 自定义配置

### 修改网络设备

```lua
local WIFI_DEVICE = "en1"           -- Wi-Fi 设备
local ETHER_SERVICE = "Ethernet"    -- 以太网服务
```

查看设备名称：`networksetup -listallhardwareports`

### 修改应用名称

```lua
local CLASH_APP_NAME = "Clash Verge"
local CHROME_APP_NAME = "Google Chrome"
local KIRO_APP_NAME = "Kiro"
local TERMINAL_APP_NAME = "iTerm"
```

更多配置选项请查看 [CONFIG.md](CONFIG.md)

---

## 📖 文档

- [完整文档](README.md) - 详细的功能说明和使用指南
- [配置参考](CONFIG.md) - 所有可配置参数说明
- [更新日志](CHANGELOG.md) - 版本更新记录
- [测试指南](TESTING.md) - 功能测试方法
- [功能演示](SCREENSHOTS.md) - 截图和使用场景

---

## ❓ 常见问题

**Q: 锁屏时没有断网？**  
A: 检查 sudo 免密码配置，测试命令：`sudo -n /usr/sbin/networksetup -setairportpower en1 off`

**Q: 屏幕熄灭时也断网了？**  
A: 检查系统设置："进入睡眠或开始屏幕保护程序后"是否设置为"立即"

**Q: 快捷键不工作？**  
A: 检查应用名称是否匹配，在 Hammerspoon Console 中查看日志

更多问题请查看 [完整文档](README.md#-常见问题)

---

## 🗺️ 路线图

### v1.3 ✅
- [x] 锁屏自动断网
- [x] F1-F7 快捷键
- [x] 窗口布局切换
- [x] 剪贴板历史
- [x] 区分锁屏和熄屏

### v2.0 🚧
- [ ] F8-F12 更多快捷键
- [ ] 多显示器支持
- [ ] VPN 自动管理
- [ ] 剪贴板图片支持
- [ ] 自动化场景
- [ ] 系统监控

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建特性分支
3. 提交更改
4. 推送到分支
5. 开启 Pull Request

---

## 📄 许可证

[MIT License](LICENSE)

---

## 🙏 致谢

- [Hammerspoon](https://www.hammerspoon.org/) - 强大的 macOS 自动化工具
- 所有贡献者和使用者

---

<div align="center">

**如果这个项目对你有帮助，请给个 Star ⭐️**

Made with ❤️ by [Your Name](https://github.com/YOUR_USERNAME)

</div>
