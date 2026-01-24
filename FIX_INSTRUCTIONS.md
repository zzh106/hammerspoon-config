# 🔧 修复说明 - v1.3.4

## 🐛 问题诊断结果

根据你的日志，问题已经确认：

### 事件序列
```
#3 [22:49:25] screensDidSleep (屏幕熄灭)
#4 [22:49:25] screensDidLock (屏幕锁定) ← 间隔: 0.0秒
```

**问题**：`screensDidSleep` 和 `screensDidLock` **同时触发**（间隔 0.0 秒）

**原因**：虽然你设置了"永不"要求密码，但 macOS 仍然触发了锁屏事件。这可能是：
1. 系统设置未生效
2. macOS 版本的 Bug
3. 其他安全策略覆盖了设置

## ✅ 解决方案

修改逻辑：**只要有 `screensDidSleep` 标志，就不断网**，无论 `screensDidLock` 何时触发。

### 关键修改

```lua
if state.screenDidSleep then
    -- 只要熄屏标志存在，就不断网
    log.i(">>> LOCK after SLEEP (auto-lock) - No Disconnect <<<")
    hs.alert.show("Auto Lock - No Disconnect")
    state.screenDidSleep = false
else
    -- 只有单独的锁屏事件才断网
    log.i(">>> DIRECT LOCK (Cmd+Ctrl+Q) - Manual Lock - Disconnecting <<<")
    disconnectAll()
end
```

## 📝 修复步骤

### 方法 1：手动替换（推荐）

1. **备份当前配置**：
   ```bash
   cp ~/.hammerspoon/init.lua ~/.hammerspoon/init.lua.backup.$(date +%Y%m%d)
   ```

2. **打开 init.lua**：
   ```bash
   open -a TextEdit ~/.hammerspoon/init.lua
   ```

3. **找到锁屏监听器部分**：
   - 搜索：`_G.lockWatcher = hs.caffeinate.watcher.new`
   - 这部分代码大约在第 260-380 行

4. **替换为 `init_fixed.lua` 中的代码**：
   - 复制 `init_fixed.lua` 的全部内容
   - 替换掉原来的 `_G.lockWatcher` 整个函数

5. **保存并重新加载**：
   - 保存文件
   - Hammerspoon 菜单 → Reload Config

### 方法 2：使用脚本自动替换

```bash
# 1. 进入项目目录
cd /path/to/hammerspoon-project

# 2. 备份
cp ~/.hammerspoon/init.lua ~/.hammerspoon/init.lua.backup.$(date +%Y%m%d)

# 3. 复制修复后的完整文件（如果你有完整版本）
cp init.lua ~/.hammerspoon/init.lua

# 4. 重新加载 Hammerspoon
```

## 🧪 测试步骤

### 测试 1：屏幕自动熄灭

1. 等待 5 分钟让屏幕自动熄灭
2. 应该看到提示："Auto Lock - No Disconnect"
3. 网络应该保持连接 ✅
4. 移动鼠标唤醒，不需要输入密码

### 测试 2：手动锁屏

1. 按 `Cmd+Ctrl+Q` 手动锁屏
2. 应该看到提示："LOCK - Disconnecting..."
3. 网络应该断开 ✅
4. 输入密码解锁
5. 2 秒后网络自动恢复 ✅

### 测试 3：查看日志

打开 Hammerspoon Console，应该看到：

**屏幕自动熄灭时**：
```
=== SCREEN EVENT: 3 (screensDidSleep) ===
>>> SCREEN SLEEP DETECTED <<<
=== SCREEN EVENT: 10 (screensDidLock) ===
>>> LOCK DETECTED <<<
>>> LOCK after SLEEP (auto-lock) - No Disconnect <<<
```

**手动锁屏时**：
```
=== SCREEN EVENT: 10 (screensDidLock) ===
>>> LOCK DETECTED <<<
>>> DIRECT LOCK (Cmd+Ctrl+Q) - Manual Lock - Disconnecting <<<
```

## 📊 预期行为对比

| 场景 | 事件 | v1.3.3（旧） | v1.3.4（新） |
|------|------|-------------|-------------|
| 屏幕自动熄灭 | `screensDidSleep` + `screensDidLock` | ❌ 断网 | ✅ 不断网 |
| 手动锁屏 | `screensDidLock` | ✅ 断网 | ✅ 断网 |
| 移动鼠标唤醒 | `screensDidWake` | ✅ 不恢复 | ✅ 不恢复 |
| 输入密码解锁 | `screensDidUnlock` | ✅ 恢复网络 | ✅ 恢复网络 |

## 🔍 技术细节

### 为什么这样修复有效？

1. **`screensDidSleep` 总是先触发**（或同时触发）
2. **设置标志** `state.screenDidSleep = true`
3. **`screensDidLock` 检查标志**：
   - 如果标志为 `true` → 自动锁屏 → 不断网
   - 如果标志为 `false` → 手动锁屏 → 断网
4. **0.5 秒后重置标志**（如果没有锁屏事件）

### 为什么改为 0.5 秒？

根据你的日志，两个事件间隔是 **0.0 秒**（同时触发），所以：
- 0.5 秒足够捕获同时触发的事件
- 不会太长，不影响手动锁屏的响应速度

## ⚠️ 注意事项

### 如果修复后仍然断网

1. **检查日志**：
   - 打开 Console
   - 查看是否显示 "Auto Lock - No Disconnect"
   - 如果没有，说明标志没有正确设置

2. **检查代码**：
   - 确认 `state.screenDidSleep` 变量已定义
   - 确认在 `screensDidSleep` 事件中设置为 `true`

3. **联系我**：
   - 提供完整的 Console 日志
   - 说明具体的问题现象

## 📦 文件清单

- `init_fixed.lua` - 修复后的锁屏监听器代码
- `FIX_INSTRUCTIONS.md` - 本文件（修复说明）
- `diagnose_screen_events.lua` - 诊断脚本（可保留用于后续调试）

## 🎯 下一步

1. **应用修复**（按照上面的步骤）
2. **测试功能**（屏幕自动熄灭 + 手动锁屏）
3. **确认正常后**，可以删除诊断脚本
4. **更新 CHANGELOG.md**，记录此次修复

## 📞 需要帮助？

如果修复后仍有问题，请提供：
1. 完整的 Console 日志
2. 系统设置截图
3. macOS 版本信息

我会继续帮你解决！
