#Requires AutoHotkey v2.0
#SingleInstance Force

A_IconTip := "Audio Toggle"

configFile := A_ScriptDir "\config.ini"
scriptFile := A_ScriptDir "\toggle-audio.ps1"
resultFile := A_Temp "\audio-toggle.txt"

currentHotkey := IniRead(configFile, "Hotkey", "Key", "^vkC0")
tooltipMs := IniRead(configFile, "Hotkey", "TooltipMs", 1500)

try {
    Hotkey(currentHotkey, ToggleAudio, "On")
} catch {
    MsgBox("Invalid hotkey in config.ini: " currentHotkey "`nUse the tray menu to set a new one.", "Audio Toggle", "Icon!")
    currentHotkey := ""
}

A_TrayMenu.Delete()
A_TrayMenu.Add("Switch audio", ToggleAudio)
A_TrayMenu.Add("Choose devices...", ShowDevicesGui)
A_TrayMenu.Add("Change hotkey...", ShowHotkeyGui)
A_TrayMenu.Add("Open config.ini", (*) => Run('notepad.exe "' configFile '"'))
A_TrayMenu.Add()
A_TrayMenu.Add("Reload", (*) => Reload())
A_TrayMenu.Add("Exit", (*) => ExitApp())
A_TrayMenu.Default := "Switch audio"

if (IniRead(configFile, "Devices", "Device1", "") = "" || IniRead(configFile, "Devices", "Device2", "") = "")
    ShowDevicesGui()

ShowTip(text) {
    ToolTip(text)
    SetTimer(() => ToolTip(), -tooltipMs)
}

ToggleAudio(*) {
    try FileDelete(resultFile)
    RunWait('powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' scriptFile '"', , "Hide")
    ShowTip(FileExist(resultFile) ? Trim(FileRead(resultFile, "UTF-8"), " `r`n") : "Audio toggle failed")
}

HotkeyToText(hk) {
    text := ""
    while (hk != "" && InStr("^!+#", SubStr(hk, 1, 1))) {
        c := SubStr(hk, 1, 1)
        text .= c = "^" ? "Ctrl + " : c = "!" ? "Alt + " : c = "+" ? "Shift + " : "Win + "
        hk := SubStr(hk, 2)
    }
    return text StrUpper(GetKeyName(hk))
}

FindDeviceIndex(ids, names, spec) {
    if (spec = "")
        return 0
    for i, id in ids {
        if (id = spec || (SubStr(spec, 1, 1) != "{" && InStr(names[i], spec)))
            return i
    }
    return 0
}

ShowDevicesGui(*) {
    listFile := A_Temp "\audio-toggle-devices.txt"
    try FileDelete(listFile)
    RunWait('powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' A_ScriptDir '\list-devices.ps1" -OutFile "' listFile '"', , "Hide")
    if !FileExist(listFile) {
        MsgBox("Could not get the device list.`nIs the AudioDeviceCmdlets module installed?", "Audio Toggle", "Icon!")
        return
    }

    ids := []
    names := []
    for line in StrSplit(FileRead(listFile, "UTF-8"), "`n", "`r") {
        parts := StrSplit(line, "`t", , 2)
        if (parts.Length = 2) {
            ids.Push(parts[1])
            names.Push(parts[2])
        }
    }
    if (ids.Length < 2) {
        MsgBox("At least two connected output devices are needed.", "Audio Toggle", "Icon!")
        return
    }

    g := Gui("+AlwaysOnTop -MinimizeBox", "Choose devices")
    g.SetFont("s10", "Segoe UI")
    g.Add("Text", , "Device 1:")
    dd1 := g.Add("DropDownList", "w380", names)
    g.Add("Text", , "Device 2:")
    dd2 := g.Add("DropDownList", "w380", names)
    g.Add("Text", "cGray", "Only connected devices are listed.")
    dd1.Value := FindDeviceIndex(ids, names, IniRead(configFile, "Devices", "Device1", "")) || 1
    dd2.Value := FindDeviceIndex(ids, names, IniRead(configFile, "Devices", "Device2", "")) || 2
    g.Add("Button", "w110 Default", "Save").OnEvent("Click", Save)
    g.Add("Button", "x+20 w110", "Cancel").OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    g.Show()

    Save(*) {
        if (dd1.Value = dd2.Value) {
            MsgBox("Choose two different devices.", "Audio Toggle", "Icon! 262144")
            return
        }
        IniWrite(ids[dd1.Value], configFile, "Devices", "Device1")
        IniWrite(ids[dd2.Value], configFile, "Devices", "Device2")
        g.Destroy()
        ShowTip("Devices saved")
    }
}

ShowHotkeyGui(*) {
    global currentHotkey
    if currentHotkey
        Hotkey(currentHotkey, "Off")

    g := Gui("+AlwaysOnTop -MinimizeBox", "Change hotkey")
    g.SetFont("s10", "Segoe UI")
    g.Add("Text", , "Current: " (currentHotkey ? HotkeyToText(currentHotkey) : "none"))
    g.Add("Text", , "Press a new key combination:")
    hkCtrl := g.Add("Hotkey", "w240")
    winCb := g.Add("CheckBox", , "Add Win key")
    g.Add("Button", "w110 Default", "Save").OnEvent("Click", Save)
    g.Add("Button", "x+20 w110", "Cancel").OnEvent("Click", Close)
    g.OnEvent("Close", Close)
    g.OnEvent("Escape", Close)
    g.Show()

    Save(*) {
        global currentHotkey
        value := hkCtrl.Value
        if (value = "") {
            MsgBox("Press a key combination first.", "Audio Toggle", "Icon! 262144")
            return
        }
        mods := ""
        while InStr("^!+", SubStr(value, 1, 1)) {
            mods .= SubStr(value, 1, 1)
            value := SubStr(value, 2)
        }
        vk := GetKeyVK(value)
        newHotkey := (winCb.Value ? "#" : "") mods (vk ? Format("vk{:X}", vk) : value)
        try {
            Hotkey(newHotkey, ToggleAudio, "On")
        } catch {
            MsgBox("This hotkey can't be used: " newHotkey, "Audio Toggle", "Icon! 262144")
            return
        }
        currentHotkey := newHotkey
        IniWrite(newHotkey, configFile, "Hotkey", "Key")
        g.Destroy()
        ShowTip("Hotkey: " HotkeyToText(newHotkey))
    }

    Close(*) {
        global currentHotkey
        if currentHotkey
            Hotkey(currentHotkey, "On")
        g.Destroy()
    }
}
