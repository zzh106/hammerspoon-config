# 屏幕事件诊断工具 / Screen Event Diagnostic Tool

## 用途 / Purpose

这个诊断脚本用于识别和记录 macOS 屏幕事件的触发顺序和时间间隔，帮助区分：
- **自动熄屏**（省电模式，5分钟不活跃）
- **手动锁屏**（Cmd+Ctrl+Q，需要密码）

This diagnostic script identifies and logs macOS screen event trigger sequences and timing to distinguish between:
- **Auto screen sleep** (power saving, 5 min inactivity)
- **Manual lock** (Cmd+Ctrl+Q, requires password)

---

## 安装步骤 / Installation Steps

### 1. 保存诊断脚本
将 `diagnose_screen_events.lua` 复制到 Hammerspoon 配置目录：

```bash
cp diagnose_screen_events.lua ~/.hammerspoon/
```

### 2. 加载诊断脚本
在 `~/.hammerspoon/init.lua` 文件**开头**添加：

```lua
-- 加载诊断脚本 (临时调试用)
require("diagnose_screen_events")
```

### 3. 重载配置
按 `Cmd + Ctrl + R` 重载 Hammerspoon 配置

---

## 使用方法 / Usage

### 测试场景 A：自动熄屏（不应断网）

1. 打开 **Console.app** (控制台应用) 或 **Hammerspoon Console**
2. 等待 **5分钟** 让显示器自动熄屏
3. 观察控制台输出的事件序列
4. 移动鼠标唤醒屏幕

**预期结果**：
```
#1 [22:45:30] screensDidSleep (屏幕熄灭)
#2 [22:45:30] screensDidLock (屏幕锁定) ← 间隔: 0.0秒
⚠️  警告: 锁定事件在熄屏后 0.0 秒触发 (可能是自动熄屏)
```

如果看到 `screensDidLock` 紧跟在 `screensDidSleep` 之后（间隔 < 2秒），说明这是**自动熄屏**，不应该触发断网。

---

### 测试场景 B：手动锁屏（应该断网）

1. 按 `Cmd + Ctrl + Q` 手动锁屏
2. 观察控制台输出的事件序列
3. 输入密码解锁

**预期结果**：
```
#3 [22:50:15] screensDidLock (屏幕锁定)
#4 [22:50:45] screensDidUnlock (屏幕解锁) ← 间隔: 30.0秒
```

如果 `screensDidLock` **单独出现**（没有紧跟在 `screensDidSleep` 之后），说明这是**手动锁屏**，应该触发断网。

---

## 查看历史记录 / View History

在 Hammerspoon Console 中输入：

```lua
showEventHistory()
```

输出示例：
```
========== 事件历史记录 / Event History ==========
#1 [22:45:30] screensDidSleep (屏幕熄灭)
#2 [22:45:30] screensDidLock (屏幕锁定) (间隔: 0.0s)
#3 [22:45:35] screensDidWake (屏幕唤醒) (间隔: 5.0s)
#4 [22:50:15] screensDidLock (屏幕锁定) (间隔: 280.0s)
==================================================
```

---

## 清除历史记录 / Clear History

```lua
clearEventHistory()
```

---

## 事件代码说明 / Event Code Reference

| 代码 | 事件名称 | 说明 |
|------|----------|------|
| 1 | screensDidSleep | 屏幕熄灭（省电或锁屏） |
| 2 | screensDidWake | 屏幕唤醒 |
| 3 | screensDidLock | 屏幕锁定（需要密码） |
| 4/11 | screensDidUnlock | 屏幕解锁 |

---

## 诊断结果分析 / Diagnostic Analysis

### 情况 1：自动熄屏（不应断网）
```
screensDidSleep → screensDidLock (间隔 < 2秒)
```
- 这是**显示器省电**触发的事件
- **不应该**断开网络
- 需要在代码中添加逻辑跳过此场景

### 情况 2：手动锁屏（应该断网）
```
screensDidLock (单独出现，或间隔 > 2秒)
```
- 这是**用户主动锁屏** (Cmd+Ctrl+Q)
- **应该**断开网络
- 这是我们想要的触发条件

---

## 卸载诊断脚本 / Uninstall

完成诊断后，从 `~/.hammerspoon/init.lua` 中删除：

```lua
-- require("diagnose_screen_events")  -- 已注释
```

然后重载配置 (`Cmd + Ctrl + R`)

---

## 故障排查 / Troubleshooting

### 问题：看不到任何输出

**解决方案**：
1. 打开 **Console.app** (系统应用)
2. 在搜索框输入 `diagnose`
3. 或者打开 **Hammerspoon Console** (菜单栏图标 → Console)

### 问题：事件没有被记录

**检查**：
1. 确认 `diagnose_screen_events.lua` 在 `~/.hammerspoon/` 目录
2. 确认 `init.lua` 中有 `require("diagnose_screen_events")`
3. 确认已重载配置 (`Cmd + Ctrl + R`)

---

## 下一步 / Next Steps

根据诊断结果，我们需要修改 `init.lua` 中的锁屏逻辑：

```lua
-- 修改前 (错误逻辑)
if eventType == hs.caffeinate.watcher.screensDidLock then
    -- 总是断网 (错误!)
end

-- 修改后 (正确逻辑)
if eventType == hs.caffeinate.watcher.screensDidLock then
    -- 检查是否是自动熄屏后的锁定事件
    if state.screenDidSleep then
        -- 这是自动熄屏，不断网
        log.i("Auto Lock - No Disconnect")
        state.screenDidSleep = false
        return
    end
    -- 这是手动锁屏，执行断网
    disconnectAll()
end
```

---

## 技术细节 / Technical Details

### macOS 系统行为

即使在系统偏好设置中设置了"需要密码：永不"，macOS 仍然会在显示器熄屏时触发 `screensDidLock` 事件。这是 macOS 的内部行为，无法通过设置禁用。

Even with "Require password: Never" in System Preferences, macOS still fires the `screensDidLock` event when the display sleeps. This is internal macOS behavior that cannot be disabled via settings.

### 解决方案

通过检测事件的**时间间隔**和**顺序**来区分：
- 如果 `screensDidLock` 紧跟在 `screensDidSleep` 之后 → 自动熄屏
- 如果 `screensDidLock` 单独出现 → 手动锁屏

By detecting event **timing** and **sequence**:
- If `screensDidLock` immediately follows `screensDidSleep` → auto sleep
- If `screensDidLock` appears alone → manual lock

---

**版本**: 1.0  
**日期**: 2026-01-24  
**作者**: Hammerspoon Automation Project
