# Send-Toast

A PowerShell function for sending customizable Windows toast notifications with a title, message, subtext, an action button, sound, and optional hero/badge images.

## Features

- Custom title, message, and subtext
- Action button with configurable text, style (`Success` / `Critical`), and click action (protocol/URI)
- Selectable notification sound (`Default`, `IM`, `Mail`, `Reminder`)
- Optional hero image and app logo (badge) image
- Configurable App User Model ID (AUMID) as the notification source

## Requirements

- Windows 10/11
- PowerShell 5.1+

## Setup

### 1. Find or register an App User Model ID (AUMID)

List existing AUMIDs registered on your system:

```powershell
(Get-ChildItem 'HKLM:\Software\Classes\AppUserModelId\').Name
```

To register a custom AUMID for your own notifications, create a registry entry:

```powershell
New-Item -Path "HKLM:\Software\Classes\AppUserModelId\MyApp.Notifier" -Force
New-ItemProperty -Path "HKLM:\Software\Classes\AppUserModelId\MyApp.Notifier" -Name "DisplayName" -Value "My App" -PropertyType String
New-ItemProperty -Path "HKLM:\Software\Classes\AppUserModelId\MyApp.Notifier" -Name "IconUri" -Value "C:\temp\logo.png" -PropertyType String
```

Then pass your AUMID via the `-AppId` parameter (defaults to `Windows.SystemToast.Winlogon`).

### 2. Set image paths

`-BadgeImage` defaults to `C:\temp\logo.png`. Update this or pass your own path. `-HeroImage` is optional and omitted if not specified.

## Usage

```powershell
. .\Send-Toast.ps1

Send-Toast -Title "Build Complete" -Message "Your deployment finished successfully." `
    -Subtext "Project: MyApp" -ButtonText "Open Logs" -ButtonColor Success -Sound IM `
    -ButtonAction "https://example.com/logs"
```

## Parameters

| Parameter      | Required | Default                          | Description |
|----------------|----------|-----------------------------------|-------------|
| `Title`        | Yes      | —                                   | Notification title text |
| `Message`      | Yes      | —                                   | Main notification message |
| `Subtext`      | No       | —                                   | Smaller text below the message |
| `ButtonText`   | Yes      | —                                   | Label for the action button |
| `ButtonColor`  | No       | `Success`                           | `Success` or `Critical` button style |
| `ButtonAction` | No       | (none)                              | Protocol/URI activated on button click |
| `Sound`        | No       | `Default`                           | `Default`, `IM`, `Mail`, or `Reminder` |
| `HeroImage`    | No       | (none)                              | Path to a hero/banner image |
| `BadgeImage`   | No       | `C:\temp\logo.png`                  | Path to the circular app logo override image |
| `AppId`        | No       | `Windows.ActionCenter.UrgentNotification`     | AUMID used as the notification source |

## License

MIT
