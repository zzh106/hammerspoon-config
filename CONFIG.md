# 配置参考文档

本文档详细说明 `init.lua` 中所有可配置的参数和选项。

## 网络配置

### 锁屏事件说明

Hammerspoon 的 `hs.caffeinate.watcher` 提供多种屏幕事件：

| 事件 | 说明 | 是否断网 |
|------|------|----------|
| `screensDidLock` | 真正锁屏，需要输入密码（Cmd+Ctrl+Q） | ✅ 是 |
| `screensDidUnlock` | 解锁，输入密码后 | ✅ 恢复网络 |
| `screensDidSleep` | 屏幕节能熄屏，不需要密码 | ❌ 否 |
| `screensDidWake` | 屏幕唤醒，从节能熄屏恢复 | ❌ 否 |

**当前配置**：只在 `screensDidLock` 时断网，`screensDidSleep` 不触发任何操作。

### Wi-Fi 设备

```lua
local WIFI_DEVICE = "en1"
```

**说明**：Wi-Fi 网卡的设备名称

**查看方法**：
```bash
networksetup -listallhardwareports
```

**常见值**：
- `en0` - 通常是以太网或主 Wi-Fi
- `en1` - 通常是 Wi-Fi（MacBook）
- `en2` - 其他网络接口

### 以太网服务

```lua
local ETHER_SERVICE = "Ethernet"
```

**说明**：以太网服务的名称

**查看方法**：
```bash
networksetup -listallnetworkservices
```

**常见值**：
- `Ethernet` - 标准以太网
- `USB 10/100/1000 LAN` - USB 网卡
- `Thunderbolt Ethernet` - 雷雳网卡

### 恢复延迟

```lua
local RESTORE_DELAY_SEC = 2
```

**说明**：解锁后多少秒恢复网络连接

**推荐值**：1-5 秒
- 太短：系统可能还未完全就绪
- 太长：用户等待时间过长

## 应用配置

### Clash Verge

```lua
local CLASH_APP_NAME = "Clash Verge"
```

**说明**：F1 快捷键控制的应用名称

**查看应用名称**：
```lua
-- 在 Hammerspoon Console 中执行
for _, app in ipairs(hs.application.runningApplications()) do
    print(app:name())
end
```

**常见 Clash 应用名称**：
- `Clash Verge` - Clash Verge
- `ClashX` - ClashX
- `Clash for Windows` - CFW

### Chrome 浏览器

```lua
local CHROME_APP_NAME = "Google Chrome"
```

**说明**：F2 快捷键控制的浏览器名称

**常见浏览器名称**：
- `Google Chrome` - Chrome
- `Safari` - Safari
- `Firefox` - Firefox
- `Microsoft Edge` - Edge
- `Arc` - Arc 浏览器

### Kiro 编辑器

```lua
local KIRO_APP_NAME = "Kiro"
```

**说明**：F4 快捷键控制的编辑器名称

**常见编辑器名称**：
- `Kiro` - Kiro
- `Visual Studio Code` - VS Code
- `Cursor` - Cursor
- `Sublime Text` - Sublime Text

### 终端应用

```lua
local TERMINAL_APP_NAME = "iTerm"
```

**说明**：F6 快捷键控制的终端应用名称

**常见终端名称**：
- `iTerm` - iTerm2
- `Terminal` - macOS 自带终端
- `Warp` - Warp 终端
- `Alacritty` - Alacritty

## 剪贴板配置

### 历史记录数量

```lua
local CLIPBOARD_SIZE = 20
```

**说明**：保存的剪贴板历史条目数量

**推荐值**：10-50
- 太少：可能找不到需要的历史记录
- 太多：占用内存，选择时不便

## 防抖配置

### 标准防抖时间

```lua
-- 在各个快捷键函数中
hs.timer.doAfter(0.7, function()
    state.f1Locked = false
end)
```

**说明**：防止快速连按的锁定时间（秒）

**当前值**：
- F1, F2, F4, F6：0.7 秒（700ms）
- F5（刷新）：0.3 秒（300ms）

**调整建议**：
- 增加：如果仍然出现重复触发
- 减少：如果觉得响应太慢

## 窗口布局配置

### 居中窗口大小

```lua
-- 在 F3 快捷键函数中
local size = 0.7  -- 70% 大小
```

**说明**：居中模式下窗口占屏幕的比例

**推荐值**：0.6-0.8
- 0.6：60% 大小，周围留白较多
- 0.7：70% 大小，平衡
- 0.8：80% 大小，接近全屏

## 日志配置

### 日志级别

```lua
local log = hs.logger.new("locknet","info")
```

**说明**：日志记录器的级别

**可选值**：
- `"verbose"` - 详细模式，记录所有信息
- `"debug"` - 调试模式，记录调试信息
- `"info"` - 信息模式，记录一般信息（默认）
- `"warning"` - 警告模式，只记录警告和错误
- `"error"` - 错误模式，只记录错误

## 自定义快捷键

### 修改快捷键绑定

当前快捷键都是单键（F1-F7），可以修改为组合键：

```lua
-- 原始：单键 F1
_G.f1Hotkey = hs.hotkey.bind({}, "F1", function()
    -- ...
end)

-- 修改为：Cmd+F1
_G.f1Hotkey = hs.hotkey.bind({"cmd"}, "F1", function()
    -- ...
end)

-- 修改为：Cmd+Shift+C
_G.f1Hotkey = hs.hotkey.bind({"cmd", "shift"}, "C", function()
    -- ...
end)
```

**修饰键选项**：
- `"cmd"` - Command 键
- `"alt"` - Option/Alt 键
- `"ctrl"` - Control 键
- `"shift"` - Shift 键

### 添加新的快捷键

参考现有快捷键的模式，添加新功能：

```lua
-- F8：开关自定义应用
local CUSTOM_APP = "Postman"

_G.f8Hotkey = hs.hotkey.bind({}, "F8", function()
    local app = hs.application.get(CUSTOM_APP)
    if app then
        app:kill()
        hs.alert.show(CUSTOM_APP .. " OFF")
    else
        hs.application.launchOrFocus(CUSTOM_APP)
        hs.alert.show(CUSTOM_APP .. " ON")
    end
end)
```

## 网络验证配置

### 验证重试次数

```lua
-- 在 disconnectAll() 和 restoreAll() 函数中
hs.timer.doAfter(1, function()
    -- 验证逻辑
end)
```

**说明**：执行网络操作后，等待多久进行验证

**当前值**：1 秒

**调整建议**：
- 网络响应慢：增加到 2-3 秒
- 网络响应快：可减少到 0.5 秒

## 性能优化配置

### 预加载扩展

```lua
hs.timer.usleep(1)
hs.application.applicationsForBundleID("com.apple.finder")
hs.window.focusedWindow()
```

**说明**：启动时预加载常用扩展，避免延迟加载影响事件监听

**注意**：不建议修改此部分

## 配置模板

### 最小化配置

只保留锁屏断网和 F1/F2 功能：

```lua
local WIFI_DEVICE = "en1"
local ETHER_SERVICE = "Ethernet"
local CLASH_APP_NAME = "Clash Verge"
local CHROME_APP_NAME = "Google Chrome"
```

### 完整配置

包含所有功能的配置（当前版本）

### 自定义配置示例

```lua
-- 网络配置
local WIFI_DEVICE = "en0"              -- 修改为你的 Wi-Fi 设备
local ETHER_SERVICE = "USB Ethernet"   -- 修改为你的以太网服务
local RESTORE_DELAY_SEC = 3            -- 增加恢复延迟

-- 应用配置
local CLASH_APP_NAME = "ClashX"        -- 使用 ClashX
local CHROME_APP_NAME = "Arc"          -- 使用 Arc 浏览器
local KIRO_APP_NAME = "Cursor"         -- 使用 Cursor 编辑器
local TERMINAL_APP_NAME = "Warp"       -- 使用 Warp 终端

-- 剪贴板配置
local CLIPBOARD_SIZE = 50              -- 增加历史记录数量

-- 日志配置
local log = hs.logger.new("locknet","debug")  -- 使用调试级别
```

## 故障排查配置

### 启用详细日志

```lua
local log = hs.logger.new("locknet","verbose")
```

### 测试网络命令

在终端中测试：

```bash
# 测试 Wi-Fi 控制
sudo -n /usr/sbin/networksetup -setairportpower en1 off
sudo -n /usr/sbin/networksetup -setairportpower en1 on

# 测试以太网控制
sudo -n /usr/sbin/networksetup -setnetworkserviceenabled "Ethernet" off
sudo -n /usr/sbin/networksetup -setnetworkserviceenabled "Ethernet" on

# 查看 Wi-Fi 状态
networksetup -getairportpower en1

# 查看路由表
route -n get default
```

## 配置文件位置

- **用户配置**：`~/.hammerspoon/init.lua`
- **日志文件**：通过 Hammerspoon Console 查看
- **系统日志**：`~/Library/Logs/Hammerspoon/`

## 备份配置

建议定期备份配置文件：

```bash
# 备份当前配置
cp ~/.hammerspoon/init.lua ~/.hammerspoon/init.lua.backup

# 恢复配置
cp ~/.hammerspoon/init.lua.backup ~/.hammerspoon/init.lua
```
