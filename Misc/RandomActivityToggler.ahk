#Requires AutoHotkey v2.0
; Random Gaming Activity Toggler
; Simulates light mouse movement and clicks so a remote PC sees ongoing activity.
; GUI and controls mirror the Diablo IV Individual Key Toggler pattern.

global isScriptEnabled := false
global moveEnabled := true
global moveInterval := 3500
global leftClickEnabled := true
global leftClickInterval := 6000
global rightClickEnabled := false
global rightClickInterval := 8000
global jiggleEnabled := true
global jiggleInterval := 900
global jiggleMaxPx := 12
global maxMovePx := 80
global jitterMs := 400
global moveSpeedMax := 8
global globalToggleHotkey := "F1"
global configPath := A_ScriptDir . "\activity_config.ini"

global moveTimerFn := ""
global leftClickTimerFn := ""
global rightClickTimerFn := ""
global jiggleTimerFn := ""
global statusText

LoadConfig() {
    global moveEnabled, moveInterval, leftClickEnabled, leftClickInterval
    global rightClickEnabled, rightClickInterval, jiggleEnabled, jiggleInterval, jiggleMaxPx
    global maxMovePx, jitterMs, moveSpeedMax, globalToggleHotkey

    if !FileExist(configPath)
        return

    moveEnabled := (IniRead(configPath, "RandomMove", "Enabled", moveEnabled ? "1" : "0") = "1")
    moveInterval := Integer(IniRead(configPath, "RandomMove", "Interval", moveInterval))

    leftClickEnabled := (IniRead(configPath, "LeftClick", "Enabled", leftClickEnabled ? "1" : "0") = "1")
    leftClickInterval := Integer(IniRead(configPath, "LeftClick", "Interval", leftClickInterval))

    rightClickEnabled := (IniRead(configPath, "RightClick", "Enabled", rightClickEnabled ? "1" : "0") = "1")
    rightClickInterval := Integer(IniRead(configPath, "RightClick", "Interval", rightClickInterval))

    jiggleEnabled := (IniRead(configPath, "MicroJiggle", "Enabled", jiggleEnabled ? "1" : "0") = "1")
    jiggleInterval := Integer(IniRead(configPath, "MicroJiggle", "Interval", jiggleInterval))
    jiggleMaxPx := Integer(IniRead(configPath, "MicroJiggle", "MaxPx", jiggleMaxPx))

    maxMovePx := Integer(IniRead(configPath, "Advanced", "MaxMovePx", maxMovePx))
    jitterMs := Integer(IniRead(configPath, "Advanced", "JitterMs", jitterMs))
    moveSpeedMax := Integer(IniRead(configPath, "Advanced", "MoveSpeedMax", moveSpeedMax))
    globalToggleHotkey := IniRead(configPath, "Advanced", "GlobalToggleHotkey", globalToggleHotkey)
}

SaveConfig(*) {
    global moveEnabled, moveInterval, leftClickEnabled, leftClickInterval
    global rightClickEnabled, rightClickInterval, jiggleEnabled, jiggleInterval, jiggleMaxPx
    global maxMovePx, jitterMs, moveSpeedMax, globalToggleHotkey

    IniWrite (moveEnabled ? "1" : "0"), configPath, "RandomMove", "Enabled"
    IniWrite moveInterval, configPath, "RandomMove", "Interval"

    IniWrite (leftClickEnabled ? "1" : "0"), configPath, "LeftClick", "Enabled"
    IniWrite leftClickInterval, configPath, "LeftClick", "Interval"

    IniWrite (rightClickEnabled ? "1" : "0"), configPath, "RightClick", "Enabled"
    IniWrite rightClickInterval, configPath, "RightClick", "Interval"

    IniWrite (jiggleEnabled ? "1" : "0"), configPath, "MicroJiggle", "Enabled"
    IniWrite jiggleInterval, configPath, "MicroJiggle", "Interval"
    IniWrite jiggleMaxPx, configPath, "MicroJiggle", "MaxPx"

    IniWrite maxMovePx, configPath, "Advanced", "MaxMovePx"
    IniWrite jitterMs, configPath, "Advanced", "JitterMs"
    IniWrite moveSpeedMax, configPath, "Advanced", "MoveSpeedMax"
    IniWrite globalToggleHotkey, configPath, "Advanced", "GlobalToggleHotkey"

    if IsSet(statusText)
        statusText.Text := "Status: Settings saved to activity_config.ini"
}

LoadConfig()

MyGui := Gui("+AlwaysOnTop +Resize", "Random Gaming Activity Toggler")
MyGui.SetFont("s10")

MyGui.Add("Text", "x10 y10 w480 Center", "Random Gaming Activity Toggler")
MyGui.Add("Text", "x10 y+10 w480 Center", "Keep a remote session active with random mouse activity")

MyGui.Add("Text", "x10 y+20", "Master Toggle:")
masterToggle := MyGui.Add("Checkbox", "x+10", "Enable Script")
masterToggle.OnEvent("Click", ToggleMasterScript)

MyGui.Add("Text", "x10 y+10", "Global Toggle Key:")
globalToggleInput := MyGui.Add("Hotkey", "x+10 w100", globalToggleHotkey)
globalToggleInput.OnEvent("Change", UpdateGlobalToggleHotkey)

MyGui.Add("Text", "x10 y+20 w450", "──────────────────────────────────────────────────")
MyGui.Add("Text", "x10 y+10 w450", "Interval: Action rate in milliseconds (lower = more frequent)")

MyGui.Add("Text", "x10 y+15", "Max Move (px):")
maxMoveInput := MyGui.Add("Edit", "x+5 w60", maxMovePx)
maxMoveInput.OnEvent("Change", UpdateMaxMovePx)
MyGui.Add("Text", "x+10", "Jitter (+/- ms):")
jitterInput := MyGui.Add("Edit", "x+5 w60", jitterMs)
jitterInput.OnEvent("Change", UpdateJitterMs)
MyGui.Add("Text", "x+10", "Move Speed:")
moveSpeedInput := MyGui.Add("Edit", "x+5 w50", moveSpeedMax)
moveSpeedInput.OnEvent("Change", UpdateMoveSpeedMax)

MyGui.Add("Text", "x10 y+20 w450", "──────────────────────────────────────────────────")

moveCheckbox := MyGui.Add("Checkbox", "x10 y+15", "Random Move")
moveCheckbox.Value := moveEnabled ? 1 : 0
moveCheckbox.OnEvent("Click", ToggleRandomMove)
MyGui.Add("Text", "x+10", "Interval:")
moveIntervalInput := MyGui.Add("Edit", "x+5 w70", moveInterval)
moveIntervalInput.OnEvent("Change", UpdateMoveInterval)

jiggleCheckbox := MyGui.Add("Checkbox", "x10 y+15", "Micro Jiggle")
jiggleCheckbox.Value := jiggleEnabled ? 1 : 0
jiggleCheckbox.OnEvent("Click", ToggleMicroJiggle)
MyGui.Add("Text", "x+10", "Interval:")
jiggleIntervalInput := MyGui.Add("Edit", "x+5 w70", jiggleInterval)
jiggleIntervalInput.OnEvent("Change", UpdateJiggleInterval)
MyGui.Add("Text", "x+10", "Max (px):")
jiggleMaxInput := MyGui.Add("Edit", "x+5 w50", jiggleMaxPx)
jiggleMaxInput.OnEvent("Change", UpdateJiggleMaxPx)

MyGui.Add("Text", "x10 y+20 w450", "──────────────────────────────────────────────────")

leftClickCheckbox := MyGui.Add("Checkbox", "x10 y+15", "Left Click")
leftClickCheckbox.Value := leftClickEnabled ? 1 : 0
leftClickCheckbox.OnEvent("Click", ToggleLeftClick)
MyGui.Add("Text", "x+10", "Interval:")
leftClickIntervalInput := MyGui.Add("Edit", "x+5 w70", leftClickInterval)
leftClickIntervalInput.OnEvent("Change", UpdateLeftClickInterval)

rightClickCheckbox := MyGui.Add("Checkbox", "x10 y+15", "Right Click")
rightClickCheckbox.Value := rightClickEnabled ? 1 : 0
rightClickCheckbox.OnEvent("Click", ToggleRightClick)
MyGui.Add("Text", "x+10", "Interval:")
rightClickIntervalInput := MyGui.Add("Edit", "x+5 w70", rightClickInterval)
rightClickIntervalInput.OnEvent("Change", UpdateRightClickInterval)

MyGui.Add("Button", "x10 y+30 w100", "Start All").OnEvent("Click", StartAllFeatures)
MyGui.Add("Button", "x+10 w100", "Stop All").OnEvent("Click", StopAllFeatures)
MyGui.Add("Button", "x+10 w100", "Save Settings").OnEvent("Click", SaveConfig)
MyGui.Add("Button", "x+10 w100", "Exit").OnEvent("Click", (*) => ExitApp())

statusText := MyGui.Add("Text", "x10 y+20 w450", "Status: Script Disabled")
MyGui.Show("w470 h520")

ToggleMasterScript(*) {
    global isScriptEnabled, globalToggleHotkey

    isScriptEnabled := masterToggle.Value

    if isScriptEnabled {
        try
            Hotkey globalToggleHotkey, ToggleMasterScriptHotkey, "On"
        catch {
            statusText.Text := "Status: Invalid global hotkey"
            masterToggle.Value := 0
            isScriptEnabled := false
            return
        }
        StartAllFeatures()
        statusText.Text := "Status: Script Enabled - Press " globalToggleHotkey " to toggle"
    } else {
        StopAllFeatures()
        try
            Hotkey globalToggleHotkey, ToggleMasterScriptHotkey, "Off"
        catch
            ; Hotkey may not be registered yet.
        statusText.Text := "Status: Script Disabled"
    }
}

ToggleMasterScriptHotkey(*) {
    masterToggle.Value := !masterToggle.Value
    ToggleMasterScript()
}

UpdateGlobalToggleHotkey(*) {
    global globalToggleHotkey
    newHotkey := globalToggleInput.Value
    if newHotkey = ""
        return

    if isScriptEnabled {
        try {
            Hotkey globalToggleHotkey, ToggleMasterScriptHotkey, "Off"
            Hotkey newHotkey, ToggleMasterScriptHotkey, "On"
            globalToggleHotkey := newHotkey
        } catch {
            globalToggleInput.Value := globalToggleHotkey
        }
    } else {
        globalToggleHotkey := newHotkey
    }
}

ToggleRandomMove(*) {
    global moveEnabled
    moveEnabled := moveCheckbox.Value
    if isScriptEnabled {
        if moveEnabled {
            ScheduleRandomMove()
            statusText.Text := "Status: Random Move enabled"
        } else {
            StopTimerFn(moveTimerFn)
            statusText.Text := "Status: Random Move disabled"
        }
    } else {
        statusText.Text := "Status: Random Move toggled (script disabled)"
    }
}

UpdateMoveInterval(*) {
    global moveInterval
    try {
        newInterval := Integer(moveIntervalInput.Value)
        if newInterval >= 100 {
            moveInterval := newInterval
            if moveEnabled && isScriptEnabled {
                StopTimerFn(moveTimerFn)
                ScheduleRandomMove()
            }
        }
    } catch {
        moveIntervalInput.Value := moveInterval
    }
}

ToggleMicroJiggle(*) {
    global jiggleEnabled
    jiggleEnabled := jiggleCheckbox.Value
    if isScriptEnabled {
        if jiggleEnabled {
            ScheduleMicroJiggle()
            statusText.Text := "Status: Micro Jiggle enabled"
        } else {
            StopTimerFn(jiggleTimerFn)
            statusText.Text := "Status: Micro Jiggle disabled"
        }
    } else {
        statusText.Text := "Status: Micro Jiggle toggled (script disabled)"
    }
}

UpdateJiggleInterval(*) {
    global jiggleInterval
    try {
        newInterval := Integer(jiggleIntervalInput.Value)
        if newInterval >= 50 {
            jiggleInterval := newInterval
            if jiggleEnabled && isScriptEnabled {
                StopTimerFn(jiggleTimerFn)
                ScheduleMicroJiggle()
            }
        }
    } catch {
        jiggleIntervalInput.Value := jiggleInterval
    }
}

UpdateJiggleMaxPx(*) {
    global jiggleMaxPx
    try {
        newVal := Integer(jiggleMaxInput.Value)
        if newVal >= 1
            jiggleMaxPx := newVal
    } catch {
        jiggleMaxInput.Value := jiggleMaxPx
    }
}

ToggleLeftClick(*) {
    global leftClickEnabled
    leftClickEnabled := leftClickCheckbox.Value
    if isScriptEnabled {
        if leftClickEnabled {
            ScheduleLeftClick()
            statusText.Text := "Status: Left Click enabled"
        } else {
            StopTimerFn(leftClickTimerFn)
            statusText.Text := "Status: Left Click disabled"
        }
    } else {
        statusText.Text := "Status: Left Click toggled (script disabled)"
    }
}

UpdateLeftClickInterval(*) {
    global leftClickInterval
    try {
        newInterval := Integer(leftClickIntervalInput.Value)
        if newInterval >= 100 {
            leftClickInterval := newInterval
            if leftClickEnabled && isScriptEnabled {
                StopTimerFn(leftClickTimerFn)
                ScheduleLeftClick()
            }
        }
    } catch {
        leftClickIntervalInput.Value := leftClickInterval
    }
}

ToggleRightClick(*) {
    global rightClickEnabled
    rightClickEnabled := rightClickCheckbox.Value
    if isScriptEnabled {
        if rightClickEnabled {
            ScheduleRightClick()
            statusText.Text := "Status: Right Click enabled"
        } else {
            StopTimerFn(rightClickTimerFn)
            statusText.Text := "Status: Right Click disabled"
        }
    } else {
        statusText.Text := "Status: Right Click toggled (script disabled)"
    }
}

UpdateRightClickInterval(*) {
    global rightClickInterval
    try {
        newInterval := Integer(rightClickIntervalInput.Value)
        if newInterval >= 100 {
            rightClickInterval := newInterval
            if rightClickEnabled && isScriptEnabled {
                StopTimerFn(rightClickTimerFn)
                ScheduleRightClick()
            }
        }
    } catch {
        rightClickIntervalInput.Value := rightClickInterval
    }
}

UpdateMaxMovePx(*) {
    global maxMovePx
    try {
        newVal := Integer(maxMoveInput.Value)
        if newVal >= 1
            maxMovePx := newVal
    } catch {
        maxMoveInput.Value := maxMovePx
    }
}

UpdateJitterMs(*) {
    global jitterMs
    try {
        newVal := Integer(jitterInput.Value)
        if newVal >= 0
            jitterMs := newVal
    } catch {
        jitterInput.Value := jitterMs
    }
}

UpdateMoveSpeedMax(*) {
    global moveSpeedMax
    try {
        newVal := Integer(moveSpeedInput.Value)
        if newVal >= 0 && newVal <= 100
            moveSpeedMax := newVal
    } catch {
        moveSpeedInput.Value := moveSpeedMax
    }
}

StartAllFeatures(*) {
    if !isScriptEnabled {
        statusText.Text := "Status: Enable script first"
        return
    }

    if moveEnabled
        ScheduleRandomMove()
    if jiggleEnabled
        ScheduleMicroJiggle()
    if leftClickEnabled
        ScheduleLeftClick()
    if rightClickEnabled
        ScheduleRightClick()

    statusText.Text := "Status: All enabled features started"
}

StopAllFeatures(*) {
    StopTimerFn(moveTimerFn)
    StopTimerFn(jiggleTimerFn)
    StopTimerFn(leftClickTimerFn)
    StopTimerFn(rightClickTimerFn)
    statusText.Text := "Status: All features stopped"
}

StopTimerFn(fn) {
    if fn != ""
        SetTimer fn, 0
}

NextInterval(base) {
    global jitterMs
    offset := 0
    if jitterMs > 0
        offset := Random(-jitterMs, jitterMs)
    next := base + offset
    return next < 50 ? 50 : next
}

ClampMousePos(&x, &y) {
    MonitorGetWorkArea(, &left, &top, &right, &bottom)
    if x < left
        x := left
    if y < top
        y := top
    if x > right
        x := right
    if y > bottom
        y := bottom
}

MoveMouseRandom(maxPx) {
    global moveSpeedMax
    MouseGetPos(&x, &y)
    newX := x + Random(-maxPx, maxPx)
    newY := y + Random(-maxPx, maxPx)
    ClampMousePos(&newX, &newY)
    speed := moveSpeedMax > 0 ? Random(1, moveSpeedMax) : 0
    MouseMove(newX, newY, speed)
}

RunRandomMove() {
    global moveEnabled, isScriptEnabled, maxMovePx
    if !(isScriptEnabled && moveEnabled)
        return
    MoveMouseRandom(maxMovePx)
}

RunMicroJiggle() {
    global jiggleEnabled, isScriptEnabled, jiggleMaxPx
    if !(isScriptEnabled && jiggleEnabled)
        return
    MoveMouseRandom(jiggleMaxPx)
}

RunLeftClick() {
    global leftClickEnabled, isScriptEnabled
    if !(isScriptEnabled && leftClickEnabled)
        return
    if Random(1, 4) = 1
        MoveMouseRandom(20)
    Click
}

RunRightClick() {
    global rightClickEnabled, isScriptEnabled
    if !(isScriptEnabled && rightClickEnabled)
        return
    if Random(1, 4) = 1
        MoveMouseRandom(20)
    Click "Right"
}

ScheduleRandomMove() {
    global moveTimerFn
    if !(isScriptEnabled && moveEnabled)
        return
    StopTimerFn(moveTimerFn)
    fn := (*) => (RunRandomMove(), ScheduleRandomMove())
    moveTimerFn := fn
    SetTimer fn, -NextInterval(moveInterval)
}

ScheduleMicroJiggle() {
    global jiggleTimerFn
    if !(isScriptEnabled && jiggleEnabled)
        return
    StopTimerFn(jiggleTimerFn)
    fn := (*) => (RunMicroJiggle(), ScheduleMicroJiggle())
    jiggleTimerFn := fn
    SetTimer fn, -NextInterval(jiggleInterval)
}

ScheduleLeftClick() {
    global leftClickTimerFn
    if !(isScriptEnabled && leftClickEnabled)
        return
    StopTimerFn(leftClickTimerFn)
    fn := (*) => (RunLeftClick(), ScheduleLeftClick())
    leftClickTimerFn := fn
    SetTimer fn, -NextInterval(leftClickInterval)
}

ScheduleRightClick() {
    global rightClickTimerFn
    if !(isScriptEnabled && rightClickEnabled)
        return
    StopTimerFn(rightClickTimerFn)
    fn := (*) => (RunRightClick(), ScheduleRightClick())
    rightClickTimerFn := fn
    SetTimer fn, -NextInterval(rightClickInterval)
}

OnExit(StopAllFeatures)