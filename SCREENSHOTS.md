# 📸 功能演示

本文档展示 Hammerspoon 自动化配置的各项功能。

## 🔒 锁屏自动断网

### 锁屏时

![锁屏断网](https://via.placeholder.com/800x400/FF6B6B/FFFFFF?text=LOCK+-+Disconnecting...)

**操作**：按 `Cmd+Ctrl+Q` 锁定屏幕

**效果**：
- 显示 "LOCK - Disconnecting..." 提示
- Wi-Fi 和以太网自动断开
- 网络图标显示断开状态

### 解锁时

![解锁恢复](https://via.placeholder.com/800x400/4ECDC4/FFFFFF?text=UNLOCK+-+Restoring...)

**操作**：输入密码解锁

**效果**：
- 显示 "UNLOCK - Restoring..." 提示
- 2 秒后自动恢复网络连接
- 网络图标恢复正常

---

## ⌨️ 快捷键功能

### F1 - Clash Verge 开关

![F1 功能](https://via.placeholder.com/600x300/95E1D3/FFFFFF?text=Clash+ON+%2F+OFF)

**操作**：按 `F1`

**效果**：
- 未运行 → 启动 Clash Verge
- 正在运行 → 关闭 Clash Verge

### F2 - Chrome 最小化/恢复

![F2 功能](https://via.placeholder.com/600x300/F38181/FFFFFF?text=Chrome+ON+%2F+OFF)

**操作**：按 `F2`

**效果**：
- 所有窗口显示 → 全部最小化
- 所有窗口最小化 → 全部恢复

### F3 - 窗口布局切换

![F3 功能](https://via.placeholder.com/800x400/AA96DA/FFFFFF?text=Window+Layout+Cycle)

**操作**：按 `F3` 循环切换

**效果**：
1. 左半屏 (50%)
2. 右半屏 (50%)
3. 全屏 (100%)
4. 居中 (70%)

### F7 - 剪贴板历史

![F7 功能](https://via.placeholder.com/800x500/FCBAD3/FFFFFF?text=Clipboard+History)

**操作**：按 `F7`

**效果**：
- 显示最近 20 条复制记录
- 支持搜索和快速粘贴
- 再按 `F7` 或 `ESC` 关闭

---

## 🖥️ Hammerspoon Console

### 日志输出

![Console 日志](https://via.placeholder.com/800x500/A8E6CF/000000?text=Hammerspoon+Console+Logs)

**查看方式**：Hammerspoon 菜单 → Console

**日志内容**：
- 锁屏/解锁事件
- 网络操作结果
- 快捷键触发记录
- 错误和警告信息

---

## 📋 配置文件

### init.lua 结构

```lua
-- ============================================================================
-- 配置常量
-- ============================================================================
local WIFI_DEVICE = "en1"
local ETHER_SERVICE = "Ethernet"
local CLASH_APP_NAME = "Clash Verge"

-- ============================================================================
-- 锁屏监听器
-- ============================================================================
_G.lockWatcher = hs.caffeinate.watcher.new(function(event)
    if event == hs.caffeinate.watcher.screensDidLock then
        disconnectAll()
    end
end)

-- ============================================================================
-- 快捷键绑定
-- ============================================================================
_G.f1Hotkey = hs.hotkey.bind({}, "F1", function()
    -- F1 功能代码
end)
```

---

## 🎯 使用场景

### 场景 1：公共场所办公

**问题**：在咖啡厅工作，离开座位时担心网络安全

**解决方案**：
1. 离开前按 `Cmd+Ctrl+Q` 锁屏
2. 自动断开网络，防止攻击
3. 回来后解锁，2 秒后自动恢复网络

### 场景 2：多任务工作

**问题**：频繁切换应用和窗口布局，效率低下

**解决方案**：
1. 按 `F1-F6` 快速切换常用应用
2. 按 `F3` 快速调整窗口布局
3. 按 `F7` 快速访问剪贴板历史

### 场景 3：开发调试

**问题**：需要频繁刷新页面和切换终端

**解决方案**：
1. 按 `F5` 快速刷新页面
2. 按 `F6` 快速调出终端
3. 修改配置文件自动重载

---

## 📊 性能表现

### 响应速度

| 操作 | 响应时间 | 说明 |
|------|----------|------|
| 锁屏断网 | < 1 秒 | 立即执行 + 1 秒验证 |
| 解锁恢复 | 2-3 秒 | 2 秒延迟 + 1 秒验证 |
| 快捷键响应 | < 100ms | 防抖保护 300-700ms |
| 配置重载 | < 500ms | 文件监听自动触发 |

### 资源占用

- **内存占用**：约 20-30 MB
- **CPU 占用**：空闲时 < 0.1%
- **启动时间**：< 1 秒

---

## 🔍 调试技巧

### 查看事件日志

```lua
-- 在 Console 中查看所有事件
log.i("=== SCREEN EVENT: " .. event .. " ===")
```

### 测试网络命令

```bash
# 测试 Wi-Fi 控制
sudo -n /usr/sbin/networksetup -setairportpower en1 off

# 查看 Wi-Fi 状态
networksetup -getairportpower en1

# 查看路由表
route -n get default
```

### 查看应用名称

```lua
-- 在 Console 中执行
for _, app in ipairs(hs.application.runningApplications()) do
    print(app:name())
end
```

---

## 📝 注意事项

1. **截图说明**：本文档中的截图为占位图，实际使用时请替换为真实截图
2. **隐私保护**：上传截图前请注意隐藏个人信息
3. **版本差异**：不同 macOS 版本界面可能略有不同

---

## 🎬 视频演示

如需录制演示视频，推荐使用：
- [Kap](https://getkap.co/) - 开源屏幕录制工具
- [QuickTime Player](https://support.apple.com/guide/quicktime-player/welcome/mac) - macOS 自带
- [OBS Studio](https://obsproject.com/) - 专业录制工具

---

<div align="center">

**[⬆ 返回主文档](README.md)**

</div>
