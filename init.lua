--[[
================================================================================
Hammerspoon 自动化配置脚本
================================================================================

【功能说明】
1. 锁屏自动断网：真正锁屏（需要输入密码）时自动断开 Wi-Fi 和以太网，解锁后 2 秒自动恢复
   注意：屏幕节能熄屏（不需要密码）不会触发断网
2. F1 快捷键：开关 Clash Verge（按一次启动，再按一次关闭）
3. F2 快捷键：开关 Chrome（按一次显示，再按一次最小化所有窗口）
4. F3 窗口管理：循环切换窗口布局（左半屏 → 右半屏 → 全屏 → 居中 → 左半屏...）
5. F4 快捷键：开关 Kiro（按一次启动，再按一次最小化）
6. F5 快捷键：刷新当前页面（模拟 Cmd+R）
7. F6 快捷键：开关终端（按一次启动，再按一次关闭）
8. F7 快捷键：开关剪贴板历史（按一次显示，再按一次关闭）
9. 自动重载配置：修改此文件后自动重新加载，无需手动刷新

【安装步骤】
1. 安装 Hammerspoon
   - 访问官网：https://www.hammerspoon.org/
   - 下载 dmg 文件并安装
   - 或使用 Homebrew 安装：brew install --cask hammerspoon

2. 配置 sudo 免密码（必需，用于网络控制）
   打开终端，执行以下命令：
   
   sudo visudo
   
   在文件末尾添加以下行（将 YOUR_USERNAME 替换为你的用户名）：
   YOUR_USERNAME ALL=(ALL) NOPASSWD: /usr/sbin/networksetup
   
   保存并退出（按 ESC，输入 :wq，回车）

3. 导入此配置文件
   方法一：直接替换
   - 将此文件保存为 init.lua
   - 复制到 ~/.hammerspoon/ 目录
   - 如果目录不存在，创建它：mkdir -p ~/.hammerspoon/
   
   方法二：通过 Hammerspoon 菜单
   - 启动 Hammerspoon
   - 点击菜单栏图标 → Open Config
   - 将此文件内容复制粘贴到打开的 init.lua 文件中
   - 保存文件

4. 重新加载配置
   - 点击 Hammerspoon 菜单栏图标 → Reload Config
   - 或者保存文件后会自动重载（如果已启用自动重载）

5. 授予权限
   - 首次运行时，系统会提示授予辅助功能权限
   - 前往：系统偏好设置 → 安全性与隐私 → 隐私 → 辅助功能
   - 勾选 Hammerspoon

【配置说明】
如果你的网络设备名称不同，请修改以下常量：
- WIFI_DEVICE：Wi-Fi 设备名称（默认 "en1"）
- ETHER_SERVICE：以太网服务名称（默认 "Ethernet"）

查看你的网络设备名称：
networksetup -listallhardwareports

【使用说明】
- 锁屏（Command + Control + Q）：自动断开网络（仅真正锁屏，需要输入密码时）
- 屏幕节能熄屏：不会断开网络
- 解锁：2 秒后自动恢复网络
- 按 F1：启动/关闭 Clash Verge
- 按 F2：显示/最小化 Chrome
- 按 F3：循环切换窗口布局（左半屏 → 右半屏 → 全屏 → 居中）
- 按 F4：启动/最小化 Kiro
- 按 F5：刷新当前页面（Cmd+R）
- 按 F6：启动/关闭终端
- 按 F7：显示/关闭剪贴板历史选择器
- 修改此文件：自动重新加载配置

【注意事项】
1. 确保已配置 sudo 免密码，否则网络控制无法工作
2. 如果应用名称不同，请修改 CLASH_APP_NAME 和 CHROME_APP_NAME
3. 所有操作都有防抖保护，快速连按只会执行一次
4. 日志可在 Hammerspoon Console 中查看（菜单 → Console）

【故障排除】
- 锁屏不断网：检查 sudo 免密码配置是否正确
- F1/F2 不工作：检查应用名称是否正确
- 查看日志：Hammerspoon 菜单 → Console

【作者信息】
创建日期：2026-01-02
最后更新：2026-01-24
版本：1.3.4
适用系统：macOS

================================================================================
]]--

-- 初始化日志记录器
local log = hs.logger.new("locknet","info")
hs.alert.show("INIT OK")
log.i("init.lua loaded (start)")

-- 预加载所有需要的扩展，避免延迟加载影响事件监听
hs.timer.usleep(1)
hs.application.applicationsForBundleID("com.apple.finder")
hs.window.focusedWindow()

-- ============================================================================
-- 配置常量（可根据实际情况修改）
-- ============================================================================
local RESTORE_DELAY_SEC = 2              -- 解锁后多少秒恢复网络
local WIFI_DEVICE = "en1"                -- Wi-Fi 设备名称
local ETHER_SERVICE = "Ethernet"         -- 以太网服务名称
local CLASH_APP_NAME = "Clash Verge"     -- Clash 应用名称
local CHROME_APP_NAME = "Google Chrome"  -- Chrome 应用名称

-- 新增功能配置
local KIRO_APP_NAME = "Kiro"                  -- Kiro 应用名称
local TERMINAL_APP_NAME = "iTerm"             -- 终端应用名称（iTerm 或 Terminal）
local CLIPBOARD_SIZE = 20                     -- 剪贴板历史保存数量

-- ============================================================================
-- 全局状态管理
-- ============================================================================
local state = {
    unlockTimer = nil,    -- 解锁恢复定时器
    f1Locked = false,     -- F1 按键锁（防止重复触发）
    f2Locked = false,     -- F2 按键锁（防止重复触发）
    f4Locked = false,     -- F4 按键锁（防止重复触发）
    f5Locked = false,     -- F5 按键锁（防止重复触发）
    f6Locked = false,     -- F6 按键锁（防止重复触发）
    clipboardHistory = {},-- 剪贴板历史记录
    clipboardChooser = nil,-- 剪贴板选择器实例
    windowLayout = 1,     -- 窗口布局状态：1=左半屏, 2=右半屏, 3=全屏, 4=居中
    screenDidSleep = false,-- 屏幕是否已休眠（用于区分熄屏和锁屏）
    lockTimer = nil       -- 锁屏延迟定时器
}

-- ============================================================================
-- 工具函数
-- ============================================================================

-- 执行 shell 命令并返回结果
-- @param cmd 要执行的命令
-- @return ok 是否成功, out 输出内容
local function exec(cmd)
    local out, ok, _ = hs.execute(cmd, true)
    if out == nil then out = "" end
    return ok, out
end

-- 控制 Wi-Fi 开关
-- @param on true 为开启，false 为关闭
local function wifiPower(on)
    local state = on and "on" or "off"
    local ok, out = exec(string.format("sudo -n /usr/sbin/networksetup -setairportpower %s %s",
        WIFI_DEVICE, state))
    log.i(string.format("Wi-Fi (%s) power => %s (%s)", WIFI_DEVICE, state, ok and "OK" or "FAIL"))
    if not ok and #out > 0 then log.e(out) end
end

-- 控制以太网开关
-- @param on true 为开启，false 为关闭
local function ethernetEnable(on)
    local state = on and "on" or "off"
    local ok, out = exec(string.format("sudo -n /usr/sbin/networksetup -setnetworkserviceenabled %q %s",
        ETHER_SERVICE, state))
    log.i(string.format("Ethernet service => %s (%s)", state, ok and "OK" or "FAIL"))
    if not ok and #out > 0 then log.e(out) end
end

-- 检查 Wi-Fi 是否已关闭
-- @return true 表示已关闭，false 表示开启
local function isWifiOff()
    local ok, out = exec(string.format("/usr/sbin/networksetup -getairportpower %s", WIFI_DEVICE))
    if not ok then return false end
    out = (out or ""):lower()
    return out:find("off") ~= nil
end

-- 检查是否有默认路由（判断网络是否真正断开）
-- @return true 表示有网络连接，false 表示已断开
local function hasDefaultRoute()
    local _, out = exec("/sbin/route -n get default 2>/dev/null | egrep 'interface:|gateway:' || true")
    out = (out or ""):gsub("%s+", "")
    return #out > 0
end

-- ============================================================================
-- 网络控制函数
-- ============================================================================

-- 断开所有网络连接（锁屏时调用）
local function disconnectAll()
    log.i("=== START disconnectAll ===")
    
    -- 取消之前的恢复定时器（如果存在）
    if state.unlockTimer then
        state.unlockTimer:stop()
        state.unlockTimer = nil
        log.i("Cancelled unlock timer")
    end
    
    -- 立即断开以太网和 Wi-Fi
    log.i("Disabling Ethernet...")
    ethernetEnable(false)
    
    log.i("Disabling Wi-Fi...")
    wifiPower(false)
    
    -- 1 秒后验证是否断开成功
    hs.timer.doAfter(1, function()
        local wifi_off = isWifiOff()
        local no_route = not hasDefaultRoute()
        log.i(string.format("VERIFY: wifi_off=%s, no_route=%s", tostring(wifi_off), tostring(no_route)))
        
        if wifi_off and no_route then
            log.i("LOCK -> disconnect SUCCESS")
        else
            -- 如果未完全断开，重试一次
            log.w("LOCK -> disconnect may not be complete, retrying...")
            ethernetEnable(false)
            wifiPower(false)
        end
    end)
end

-- 恢复所有网络连接（解锁时调用）
local function restoreAll()
    log.i("=== START restoreAll ===")
    
    -- 立即恢复以太网和 Wi-Fi
    log.i("Enabling Ethernet...")
    ethernetEnable(true)
    
    log.i("Enabling Wi-Fi...")
    wifiPower(true)
    
    -- 1 秒后验证是否恢复成功
    hs.timer.doAfter(1, function()
        local wifi_on = not isWifiOff()
        log.i(string.format("VERIFY: wifi_on=%s", tostring(wifi_on)))
        
        if wifi_on then
            log.i("UNLOCK -> restore SUCCESS")
        else
            -- 如果未完全恢复，重试一次
            log.w("UNLOCK -> restore may not be complete, retrying...")
            ethernetEnable(true)
            wifiPower(true)
        end
    end)
end

-- ============================================================================
-- 屏幕锁定监听器（核心功能）- 修复版 v1.3.4
-- ============================================================================

-- 创建屏幕锁定/解锁事件监听器
-- 使用全局变量 _G 存储，防止被垃圾回收
-- 注意：只在真正锁屏（需要输入密码）时断网，屏幕节能熄屏不触发
-- 修复：处理 screensDidSleep 和 screensDidLock 同时触发的情况
_G.lockWatcher = hs.caffeinate.watcher.new(function(event)
    -- 详细的事件日志，用于调试
    local eventNames = {
        [hs.caffeinate.watcher.screensDidSleep] = "screensDidSleep",
        [hs.caffeinate.watcher.screensDidWake] = "screensDidWake",
        [hs.caffeinate.watcher.screensDidLock] = "screensDidLock",
        [hs.caffeinate.watcher.screensDidUnlock] = "screensDidUnlock",
        [hs.caffeinate.watcher.systemDidWake] = "systemDidWake",
        [hs.caffeinate.watcher.systemWillSleep] = "systemWillSleep",
        [hs.caffeinate.watcher.systemWillPowerOff] = "systemWillPowerOff"
    }
    
    local eventName = eventNames[event] or "UNKNOWN"
    log.i(string.format("=== SCREEN EVENT: %d (%s) ===", event, eventName))
    
    -- 只处理屏幕相关事件，忽略系统睡眠事件
    if event == hs.caffeinate.watcher.screensDidSleep then
        -- 屏幕休眠事件（节能熄屏）
        log.i(">>> SCREEN SLEEP DETECTED <<<")
        state.screenDidSleep = true
        
        -- 取消之前的锁屏定时器（如果存在）
        if state.lockTimer then
            log.i("Cancelling previous lock timer")
            state.lockTimer:stop()
            state.lockTimer = nil
        end
        
        -- 设置定时器，0.5秒后重置标志
        -- 如果在0.5秒内触发了 screensDidLock，标志仍然为 true，不会断网
        log.i("Starting 0.5s timer to reset sleep flag...")
        state.lockTimer = hs.timer.doAfter(0.5, function()
            log.i("Timer expired - resetting sleep flag...")
            if state.screenDidSleep then
                log.i(">>> CONFIRMED: Screen sleep only (No lock) - No Disconnect <<<")
                hs.alert.show("Screen Sleep - No Disconnect")
                state.screenDidSleep = false
            end
        end)
        
    elseif event == hs.caffeinate.watcher.screensDidLock then
        -- 屏幕锁定事件（需要输入密码的锁屏）
        log.i(">>> LOCK DETECTED <<<")
        
        -- 关键修复：检查 screenDidSleep 标志
        -- 如果标志为 true，说明是屏幕熄灭后的自动锁屏，不断网
        if state.screenDidSleep then
            -- 熄屏+锁屏组合（系统自动锁屏），不断网
            log.i(">>> LOCK after SLEEP (auto-lock) - No Disconnect <<<")
            hs.alert.show("Auto Lock - No Disconnect")
            
            -- 取消定时器
            if state.lockTimer then
                state.lockTimer:stop()
                state.lockTimer = nil
            end
            
            -- 重置状态
            state.screenDidSleep = false
        else
            -- 单独的锁屏事件（Cmd+Ctrl+Q 手动锁屏），执行断网
            log.i(">>> DIRECT LOCK (Cmd+Ctrl+Q) - Manual Lock - Disconnecting <<<")
            
            -- 取消定时器
            if state.lockTimer then
                state.lockTimer:stop()
                state.lockTimer = nil
            end
            
            -- 执行断网操作
            hs.alert.show("LOCK - Disconnecting...")
            disconnectAll()
        end
        
    elseif event == hs.caffeinate.watcher.screensDidWake then
        -- 屏幕唤醒事件（从节能熄屏恢复）
        log.i(">>> SCREEN WAKE DETECTED <<<")
        
        -- 取消锁屏定时器
        if state.lockTimer then
            log.i("Cancelling lock timer on wake")
            state.lockTimer:stop()
            state.lockTimer = nil
        end
        
        -- 重置熄屏状态
        state.screenDidSleep = false
        
        -- 不执行恢复网络操作（只有解锁才恢复）
        log.i(">>> Screen wake only (No network restore) <<<")
        
    elseif event == hs.caffeinate.watcher.screensDidUnlock then
        -- 屏幕解锁事件
        log.i(">>> UNLOCK DETECTED <<<")
        
        -- 重置所有状态
        state.screenDidSleep = false
        if state.lockTimer then
            log.i("Cancelling lock timer on unlock")
            state.lockTimer:stop()
            state.lockTimer = nil
        end
        
        -- 取消之前的恢复定时器（如果存在）
        if state.unlockTimer then
            state.unlockTimer:stop()
        end
        
        -- 延迟恢复网络，避免系统刚解锁时不稳定
        hs.alert.show("UNLOCK - Restoring...")
        state.unlockTimer = hs.timer.doAfter(RESTORE_DELAY_SEC, restoreAll)
        
    elseif event == hs.caffeinate.watcher.systemWillSleep then
        -- 系统睡眠事件（整个系统进入睡眠，不是屏幕熄灭）
        log.i(">>> SYSTEM WILL SLEEP (Ignore - not screen lock) <<<")
        -- 不处理，这是系统睡眠，不是锁屏
        
    elseif event == hs.caffeinate.watcher.systemDidWake then
        -- 系统唤醒事件
        log.i(">>> SYSTEM DID WAKE (Ignore - not screen wake) <<<")
        -- 不处理，这是系统唤醒，不是屏幕唤醒
        
    else
        -- 其他事件
        log.i(string.format(">>> OTHER EVENT: %d (%s) - Ignored <<<", event, eventName))
    end
end)

log.i("Starting lock watcher...")
_G.lockWatcher:start()
log.i("Lock watcher started successfully (Fixed: handle simultaneous events)")

-- ============================================================================
-- F1 快捷键：开关 Clash Verge
-- ============================================================================

-- 绑定 F1 键，用于启动/关闭 Clash Verge
-- 使用全局变量 _G 存储，防止被垃圾回收
_G.f1Hotkey = hs.hotkey.bind({}, "F1", function()
    -- 防抖检查：如果正在处理，直接返回
    if state.f1Locked then
        return
    end
    
    -- 锁定 700ms，防止重复触发
    state.f1Locked = true
    
    -- 获取 Clash Verge 应用
    local app = hs.application.get(CLASH_APP_NAME)
    if app then
        -- 应用正在运行 → 关闭
        app:kill()
        hs.alert.show("Clash OFF")
        log.i("Clash Verge killed")
    else
        -- 应用未运行 → 启动
        hs.application.launchOrFocus(CLASH_APP_NAME)
        hs.alert.show("Clash ON")
        log.i("Clash Verge launched")
    end
    
    -- 700ms 后解锁，允许下次操作
    hs.timer.doAfter(0.7, function()
        state.f1Locked = false
    end)
end)

-- ============================================================================
-- F2 快捷键：开关 Chrome
-- ============================================================================

-- 绑定 F2 键，用于显示/最小化 Chrome
-- 使用全局变量 _G 存储，防止被垃圾回收
_G.f2Hotkey = hs.hotkey.bind({}, "F2", function()
    -- 防抖检查：如果正在处理，直接返回
    if state.f2Locked then
        return
    end
    
    -- 锁定 700ms，防止重复触发
    state.f2Locked = true
    
    -- 获取 Chrome 应用
    local app = hs.application.get(CHROME_APP_NAME)
    if app then
        -- Chrome 正在运行
        local wins = app:allWindows()
        local allMinimized = true
        
        -- 检查是否所有窗口都已最小化
        if wins and #wins > 0 then
            for _, win in ipairs(wins) do
                if not win:isMinimized() then
                    allMinimized = false
                    break
                end
            end
        end
        
        if allMinimized then
            -- 所有窗口都最小化 → 恢复并激活
            app:activate(true)
            if wins and #wins > 0 then
                for _, win in ipairs(wins) do
                    win:unminimize()
                end
                local mainWin = app:mainWindow() or wins[1]
                if mainWin then mainWin:focus() end
            end
            hs.alert.show("Chrome ON")
            log.i("Chrome restored")
        else
            -- 有窗口显示 → 全部最小化
            if wins then
                for _, win in ipairs(wins) do
                    win:minimize()
                end
            end
            hs.alert.show("Chrome OFF")
            log.i("Chrome minimized")
        end
    else
        -- Chrome 未运行 → 启动
        hs.application.launchOrFocus(CHROME_APP_NAME)
        hs.alert.show("Chrome ON")
        log.i("Chrome launched")
    end
    
    -- 700ms 后解锁，允许下次操作
    hs.timer.doAfter(0.7, function()
        state.f2Locked = false
    end)
end)

-- ============================================================================
-- F3 快捷键：循环切换窗口布局
-- ============================================================================

-- F3：循环切换窗口布局
_G.f3Hotkey = hs.hotkey.bind({}, "F3", function()
    local win = hs.window.focusedWindow()
    if not win then return end
    
    local screen = win:screen()
    local max = screen:frame()
    
    -- 根据当前状态切换到下一个布局
    if state.windowLayout == 1 then
        -- 左半屏
        win:setFrame({
            x = max.x,
            y = max.y,
            w = max.w / 2,
            h = max.h
        })
        hs.alert.show("← Left Half")
        log.i("Window layout: Left Half")
        state.windowLayout = 2
        
    elseif state.windowLayout == 2 then
        -- 右半屏
        win:setFrame({
            x = max.x + (max.w / 2),
            y = max.y,
            w = max.w / 2,
            h = max.h
        })
        hs.alert.show("→ Right Half")
        log.i("Window layout: Right Half")
        state.windowLayout = 3
        
    elseif state.windowLayout == 3 then
        -- 全屏
        win:maximize()
        hs.alert.show("⬜ Maximized")
        log.i("Window layout: Maximized")
        state.windowLayout = 4
        
    else
        -- 居中（70% 大小）
        local size = 0.7
        win:setFrame({
            x = max.x + (max.w * (1 - size) / 2),
            y = max.y + (max.h * (1 - size) / 2),
            w = max.w * size,
            h = max.h * size
        })
        hs.alert.show("◉ Centered")
        log.i("Window layout: Centered")
        state.windowLayout = 1  -- 循环回到第一个
    end
end)

log.i("Window management hotkey bound (F3 - cycle layouts)")

-- ============================================================================
-- F4 快捷键：开关 Kiro（最小化模式）
-- ============================================================================

-- F4：开关 Kiro（最小化/恢复模式，不是 kill）
_G.f4Hotkey = hs.hotkey.bind({}, "F4", function()
    -- 防抖检查：如果正在处理，直接返回
    if state.f4Locked then
        return
    end
    
    -- 锁定 700ms，防止重复触发
    state.f4Locked = true
    
    -- 获取 Kiro 应用
    local app = hs.application.get(KIRO_APP_NAME)
    if app then
        -- Kiro 正在运行
        local wins = app:allWindows()
        local allMinimized = true
        
        -- 检查是否所有窗口都已最小化
        if wins and #wins > 0 then
            for _, win in ipairs(wins) do
                if not win:isMinimized() then
                    allMinimized = false
                    break
                end
            end
        end
        
        if allMinimized then
            -- 所有窗口都最小化 → 恢复并激活
            app:activate(true)
            if wins and #wins > 0 then
                for _, win in ipairs(wins) do
                    win:unminimize()
                end
                local mainWin = app:mainWindow() or wins[1]
                if mainWin then mainWin:focus() end
            end
            hs.alert.show("Kiro ON")
            log.i("Kiro restored")
        else
            -- 有窗口显示 → 全部最小化
            if wins then
                for _, win in ipairs(wins) do
                    win:minimize()
                end
            end
            hs.alert.show("Kiro OFF")
            log.i("Kiro minimized")
        end
    else
        -- Kiro 未运行 → 启动
        hs.application.launchOrFocus(KIRO_APP_NAME)
        hs.alert.show("Kiro ON")
        log.i("Kiro launched")
    end
    
    -- 700ms 后解锁，允许下次操作
    hs.timer.doAfter(0.7, function()
        state.f4Locked = false
    end)
end)

-- ============================================================================
-- F5 快捷键：刷新当前页面
-- ============================================================================

-- F5：刷新当前页面（模拟 Cmd+R）
_G.f5Hotkey = hs.hotkey.bind({}, "F5", function()
    -- 防抖检查：如果正在处理，直接返回
    if state.f5Locked then
        return
    end
    
    -- 锁定 300ms，防止重复触发（刷新操作用较短的防抖时间）
    state.f5Locked = true
    
    -- 模拟按下 Cmd+R
    hs.eventtap.keyStroke({"cmd"}, "r")
    hs.alert.show("⟳ Refresh")
    log.i("Page refreshed (Cmd+R)")
    
    -- 300ms 后解锁，允许下次操作
    hs.timer.doAfter(0.3, function()
        state.f5Locked = false
    end)
end)

-- ============================================================================
-- F6 快捷键：开关终端
-- ============================================================================

-- F6：开关终端（与 F1 逻辑一致）
_G.f6Hotkey = hs.hotkey.bind({}, "F6", function()
    -- 防抖检查：如果正在处理，直接返回
    if state.f6Locked then
        return
    end
    
    -- 锁定 700ms，防止重复触发
    state.f6Locked = true
    
    -- 获取终端应用
    local app = hs.application.get(TERMINAL_APP_NAME)
    if app then
        -- 应用正在运行 → 关闭
        app:kill()
        hs.alert.show("Terminal OFF")
        log.i("Terminal killed")
    else
        -- 应用未运行 → 启动
        hs.application.launchOrFocus(TERMINAL_APP_NAME)
        hs.alert.show("Terminal ON")
        log.i("Terminal launched")
    end
    
    -- 700ms 后解锁，允许下次操作
    hs.timer.doAfter(0.7, function()
        state.f6Locked = false
    end)
end)

-- ============================================================================
-- F7 快捷键：剪贴板历史
-- ============================================================================

-- 监听剪贴板变化
_G.clipboardWatcher = hs.pasteboard.watcher.new(function()
    local content = hs.pasteboard.getContents()
    if not content or content == "" then return end
    
    -- 检查是否已存在
    for i, item in ipairs(state.clipboardHistory) do
        if item == content then
            -- 如果已存在，移到最前面
            table.remove(state.clipboardHistory, i)
            table.insert(state.clipboardHistory, 1, content)
            return
        end
    end
    
    -- 添加到历史记录
    table.insert(state.clipboardHistory, 1, content)
    
    -- 限制历史记录数量
    if #state.clipboardHistory > CLIPBOARD_SIZE then
        table.remove(state.clipboardHistory)
    end
    
    log.d("Clipboard updated, history size: " .. #state.clipboardHistory)
end)
_G.clipboardWatcher:start()

-- F7：开关剪贴板历史选择器（切换模式）
_G.clipboardHotkey = hs.hotkey.bind({}, "F7", function()
    -- 如果选择器已经显示，关闭它
    if state.clipboardChooser then
        state.clipboardChooser:hide()
        state.clipboardChooser = nil
        hs.alert.show("Clipboard OFF")
        log.i("Clipboard chooser hidden")
        return
    end
    
    -- 检查历史是否为空
    if #state.clipboardHistory == 0 then
        hs.alert.show("剪贴板历史为空")
        return
    end
    
    -- 构建选择器选项
    local choices = {}
    for i, item in ipairs(state.clipboardHistory) do
        -- 截取前 100 个字符显示
        local preview = item:sub(1, 100)
        if #item > 100 then
            preview = preview .. "..."
        end
        -- 替换换行符为空格
        preview = preview:gsub("\n", " "):gsub("\r", " ")
        
        table.insert(choices, {
            text = preview,
            subText = "第 " .. i .. " 条 · " .. #item .. " 字符",
            index = i
        })
    end
    
    -- 创建选择器
    state.clipboardChooser = hs.chooser.new(function(choice)
        -- 清理选择器引用
        state.clipboardChooser = nil
        
        if not choice then 
            log.i("Clipboard chooser cancelled")
            return 
        end
        
        -- 将选中的内容复制到剪贴板
        local content = state.clipboardHistory[choice.index]
        hs.pasteboard.setContents(content)
        
        -- 模拟粘贴（Cmd+V）
        hs.eventtap.keyStroke({"cmd"}, "v")
        
        hs.alert.show("已粘贴")
        log.i("Pasted from clipboard history: " .. choice.index)
    end)
    
    state.clipboardChooser:choices(choices)
    state.clipboardChooser:placeholderText("选择要粘贴的内容... (按 ESC 或 F7 关闭)")
    state.clipboardChooser:rows(10)
    state.clipboardChooser:show()
    
    hs.alert.show("Clipboard ON")
    log.i("Clipboard chooser shown")
end)

log.i("Clipboard history enabled (F7 - toggle)")

-- ============================================================================
-- 配置文件自动重载
-- ============================================================================

-- 监听 ~/.hammerspoon/ 目录下的 .lua 文件变化
-- 文件修改后自动重新加载配置
_G.configWatcher = hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", function(files)
    for _, file in pairs(files) do
        if file:sub(-4) == ".lua" then
            log.i("Config file changed, reloading...")
            hs.reload()
            break
        end
    end
end)
_G.configWatcher:start()

-- ============================================================================
-- 启动完成提示
-- ============================================================================

log.i("LockNet ready: Wi-Fi(en1) + Ethernet, F1 Clash, F2 Chrome")
log.i("Window management: F3 (cycle layouts)")
log.i("Quick launch: F4 Kiro (minimize), F5 Refresh, F6 Terminal")
log.i("Clipboard history: F7 (toggle)")
log.i("Auto-reload enabled")
log.i("All watchers stored in _G to prevent GC")
