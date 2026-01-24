# v1.3.4 测试说明

## 修复内容

修复了屏幕节能熄屏误触发断网的问题。

## 测试步骤

### 1. 部署修复版本

将项目中的 `init.lua` 复制到 `~/.hammerspoon/init.lua`：

```bash
cp init.lua ~/.hammerspoon/init.lua
```

然后重载 Hammerspoon 配置（`Cmd + Ctrl + R`）

### 2. 测试场景 A：屏幕自动熄屏（不应断网）

1. 等待 5 分钟让显示器自动熄屏
2. 观察是否弹出提示：`Auto Lock - No Disconnect`
3. 移动鼠标唤醒屏幕
4. 检查网络是否仍然连接（应该保持连接）

**预期结果**：
- 屏幕熄屏时不断网
- 唤醒后网络仍然正常

### 3. 测试场景 B：手动锁屏（应该断网）

1. 按 `Cmd + Ctrl + Q` 手动锁屏
2. 观察是否弹出提示：`LOCK - Disconnecting...`
3. 等待 2-3 秒，检查网络是否已断开
4. 输入密码解锁
5. 观察是否弹出提示：`UNLOCK - Restoring...`
6. 等待 2 秒，检查网络是否已恢复

**预期结果**：
- 手动锁屏时断网
- 解锁后 2 秒恢复网络

### 4. 查看日志（可选）

打开 Console.app 或 Hammerspoon Console，搜索 `locknet`，查看详细日志：

**屏幕自动熄屏的日志**：
```
=== SCREEN EVENT: 1 (screensDidSleep) ===
>>> SCREEN SLEEP DETECTED <<<
=== SCREEN EVENT: 3 (screensDidLock) ===
>>> LOCK DETECTED <<<
>>> LOCK after SLEEP (auto-lock) - No Disconnect <<<
```

**手动锁屏的日志**：
```
=== SCREEN EVENT: 3 (screensDidLock) ===
>>> LOCK DETECTED <<<
>>> DIRECT LOCK (Cmd+Ctrl+Q) - Manual Lock - Disconnecting <<<
```

## 关键改进

### v1.3.3 的问题

使用时间间隔判断（1 秒），但实际上 `screensDidSleep` 和 `screensDidLock` 是同时触发的（间隔 0.0 秒），导致判断失效。

### v1.3.4 的解决方案

直接检查 `state.screenDidSleep` 标志：
- 如果 `screensDidLock` 触发时标志为 true → 自动熄屏 → 不断网
- 如果 `screensDidLock` 触发时标志为 false → 手动锁屏 → 断网

## 故障排查

### 问题：屏幕熄屏仍然断网

**检查**：
1. 确认已部署 v1.3.4 版本
2. 确认已重载配置（`Cmd + Ctrl + R`）
3. 查看 Console 日志，确认看到 `Auto Lock - No Disconnect` 提示

### 问题：手动锁屏不断网

**检查**：
1. 确认使用 `Cmd + Ctrl + Q` 锁屏（不是合上盖子）
2. 查看 Console 日志，确认看到 `DIRECT LOCK` 提示
3. 检查 sudo 免密码配置是否正确

## 完成

测试通过后，可以删除以下临时文件：
- `init_fixed.lua`
- `FIX_INSTRUCTIONS.md`
- `diagnose_screen_events.lua`
- `DIAGNOSE_README.md`
- `TEST_v1.3.4.md`（本文件）

或者保留 `diagnose_screen_events.lua` 和 `DIAGNOSE_README.md` 用于未来调试。
