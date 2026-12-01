# Audio Toggle

Switch the default Windows audio output between two devices with one hotkey - for example, Bluetooth earbuds and wired headphones.

- One hotkey toggles between two devices (default: `Ctrl + ~`)
- Devices and hotkey are chosen from the tray menu - no file editing needed
- No console windows - just a small tooltip near the cursor
- Works with any keyboard layout

## Requirements

- Windows 10 / 11
- [AutoHotkey v2](https://www.autohotkey.com/)
- PowerShell module [AudioDeviceCmdlets](https://www.powershellgallery.com/packages/AudioDeviceCmdlets)

## Installation

1. Install AutoHotkey v2 and the PowerShell module:

   ```powershell
   winget install AutoHotkey.AutoHotkey
   Install-Module AudioDeviceCmdlets -Scope CurrentUser
   ```

2. Clone the repository:

   ```powershell
   git clone https://github.com/Daswwy/audio-toggle.git
   ```

3. Connect both audio devices and run `audio-hotkey.ahk` (double-click). An "H" icon appears in the tray.

4. On the first run the **Choose devices** window opens. Pick the two devices and click **Save**.

5. Press the hotkey - the output switches and a tooltip shows the new device.

## Tray menu

Right-click the tray icon:

| Item | Action |
|---|---|
| Switch audio | Toggle the output (also on double-click of the icon) |
| Choose devices... | Pick the two devices to switch between |
| Change hotkey... | Press a new key combination and click **Save** |
| Open config.ini | Edit settings by hand |
| Reload | Re-read `config.ini` |
| Exit | Close the program |

All changes made from the menu apply immediately and are saved to `config.ini`.

## Autostart

Press `Win + R`, type `shell:startup` and put a shortcut to `audio-hotkey.ahk` into the opened folder.

## Configuration

`config.ini`:

| Key | Description | Default |
|---|---|---|
| `Device1`, `Device2` | Device ID (set by **Choose devices...**) or any part of the device name | empty |
| `Key` | Hotkey in AutoHotkey v2 syntax | `^vkC0` (Ctrl + ~) |
| `TooltipMs` | How long the tooltip is shown, ms | `1500` |

To see device names and IDs, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\list-devices.ps1
```

Hotkey modifiers: `^` Ctrl, `!` Alt, `+` Shift, `#` Win. Examples: `^!vk41` - Ctrl + Alt + A, `#F1` - Win + F1.

## How it works

`audio-hotkey.ahk` registers the hotkey and runs `toggle-audio.ps1` in a hidden window. The PowerShell script reads `config.ini`, checks the current default playback device and switches to the other one using AudioDeviceCmdlets. The result is written to a temp file, and AutoHotkey shows it as a tooltip.

## Troubleshooting

- **Hotkey does nothing.** Make sure the "H" icon is in the tray. AutoHotkey cannot catch keys while a window running as administrator is active - click the desktop and try again. Another program may use the same hotkey - change it in the tray menu.
- **A device is missing in Choose devices.** Only connected and enabled devices are listed. Connect the device, or open `mmsys.cpl`, right-click an empty area, enable **Show Disabled Devices** and enable it.
- **"Target device is not connected".** The other device is turned off or disconnected (for example, the earbuds are in the case).
- **"AudioDeviceCmdlets module is not installed".** Run `Install-Module AudioDeviceCmdlets -Scope CurrentUser`.
- **An app keeps playing to the old device.** Set the output device in that app (Discord, Zoom, etc.) to **Default**.

---

## Кратко на русском

Переключает вывод звука в Windows между двумя устройствами по горячей клавише (по умолчанию `Ctrl + Ё`).

1. Установи AutoHotkey v2 и модуль: `winget install AutoHotkey.AutoHotkey` и `Install-Module AudioDeviceCmdlets -Scope CurrentUser`.
2. Подключи оба устройства и запусти `audio-hotkey.ahk`. При первом запуске откроется окно выбора устройств.
3. Сменить устройства или горячую клавишу: правый клик по иконке в трее.
4. Для автозапуска положи ярлык на `audio-hotkey.ahk` в `shell:startup`.

## License

[MIT](LICENSE)
