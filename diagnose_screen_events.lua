-- ============================================================================
-- 屏幕事件诊断脚本 / Screen Event Diagnostic Script
-- ============================================================================
-- 用途: 诊断屏幕熄灭/锁定事件的触发顺序和时间间隔
-- Purpose: Diagnose screen sleep/lock event trigger sequence and timing
--
-- 使用方法 / Usage:
-- 1. 将此文件保存到 ~/.hammerspoon/diagnose_screen_events.lua
-- 2. 在 ~/.hammerspoon/init.lua 中添加: require("diagnose_screen_events")
-- 3. 重载 Hammerspoon 配置 (Cmd+Ctrl+R)
-- 4. 观察控制台输出 (Console.app 或 Hammerspoon Console)
--
-- 测试场景 / Test Scenarios:
-- A) 等待5分钟让显示器自动熄屏 (不锁屏)
--    Wait 5 minutes for display to auto-sleep (no lock)
-- B) 手动锁屏 Cmd+Ctrl+Q
--    Manual lock with Cmd+Ctrl+Q
-- ============================================================================

local log = hs.logger.new('diagnose', 'info')

-- 事件计数器和时间戳
local eventCounter = 0
local lastEventTime = nil
local eventHistory = {}

-- 屏幕事件名称映射
local eventNames = {
    [1] = "screensDidSleep (屏幕熄灭)",
    [2] = "screensDidWake (屏幕唤醒)",
    [3] = "screensDidLock (屏幕锁定)",
    [4] = "screensDidUnlock (屏幕解锁)",
    [11] = "screensDidUnlock (屏幕解锁)",  -- 备用事件码
}

-- 记录事件
local function logEvent(eventType)
    eventCounter = eventCounter + 1
    local currentTime = os.time()
    local timeStr = os.date("%H:%M:%S")
    
    -- 计算与上一个事件的时间间隔
    local interval = ""
    if lastEventTime then
        local diff = currentTime - lastEventTime
        interval = string.format(" ← 间隔: %.1f秒", diff)
    end
    
    local eventName = eventNames[eventType] or string.format("Unknown Event (%d)", eventType)
    local logMsg = string.format("#%d [%s] %s%s", eventCounter, timeStr, eventName, interval)
    
    -- 输出到控制台
    log.i(logMsg)
    print(logMsg)
    
    -- 保存到历史记录
    table.insert(eventHistory, {
        counter = eventCounter,
        time = timeStr,
        timestamp = currentTime,
        eventType = eventType,
        eventName = eventName,
        interval = lastEventTime and (currentTime - lastEventTime) or 0
    })
    
    lastEventTime = currentTime
    
    -- 如果是锁定事件，检查是否紧跟在熄屏事件之后
    if eventType == 3 and #eventHistory >= 2 then
        local prevEvent = eventHistory[#eventHistory - 1]
        if prevEvent.eventType == 1 then
            local timeDiff = currentTime - prevEvent.timestamp
            if timeDiff < 2 then
                log.w(string.format("⚠️  警告: 锁定事件在熄屏后 %.1f 秒触发 (可能是自动熄屏)", timeDiff))
                print(string.format("⚠️  警告: 锁定事件在熄屏后 %.1f 秒触发 (可能是自动熄屏)", timeDiff))
            end
        end
    end
end

-- 创建屏幕监听器
local screenWatcher = hs.caffeinate.watcher.new(function(eventType)
    logEvent(eventType)
end)

-- 启动监听
screenWatcher:start()

-- 启动提示
log.i("========================================")
log.i("屏幕事件诊断已启动 / Screen Event Diagnosis Started")
log.i("========================================")
log.i("监听事件:")
log.i("  1 = screensDidSleep (屏幕熄灭)")
log.i("  2 = screensDidWake (屏幕唤醒)")
log.i("  3 = screensDidLock (屏幕锁定)")
log.i("  4/11 = screensDidUnlock (屏幕解锁)")
log.i("")
log.i("测试步骤:")
log.i("  1. 等待5分钟让显示器自动熄屏")
log.i("  2. 移动鼠标唤醒")
log.i("  3. 手动锁屏 (Cmd+Ctrl+Q)")
log.i("  4. 输入密码解锁")
log.i("========================================")

print("========================================")
print("屏幕事件诊断已启动 / Screen Event Diagnosis Started")
print("========================================")

-- 提供查看历史记录的函数
_G.showEventHistory = function()
    print("\n========== 事件历史记录 / Event History ==========")
    for i, event in ipairs(eventHistory) do
        local intervalStr = event.interval > 0 and string.format(" (间隔: %.1fs)", event.interval) or ""
        print(string.format("#%d [%s] %s%s", event.counter, event.time, event.eventName, intervalStr))
    end
    print("==================================================\n")
end

-- 提供清除历史记录的函数
_G.clearEventHistory = function()
    eventHistory = {}
    eventCounter = 0
    lastEventTime = nil
    print("事件历史已清除 / Event history cleared")
end

log.i("提示: 在 Hammerspoon Console 中输入 showEventHistory() 查看完整历史")
log.i("提示: 在 Hammerspoon Console 中输入 clearEventHistory() 清除历史")
