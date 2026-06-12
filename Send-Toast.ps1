<#
.SYNOPSIS
    Sends a Windows toast notification with a custom title, message, subtext, and action button.

.DESCRIPTION
    Send-Toast creates and displays a Windows toast notification using the
    Windows.UI.Notifications API. It supports an optional hero image, a badge
    (app logo override) image, a colored action button, and a selectable
    notification sound.

.PARAMETER Title
    The main title text of the toast.

.PARAMETER Message
    The primary message body of the toast.

.PARAMETER Subtext
    Optional smaller text shown below the message.

.PARAMETER ButtonText
    The label for the toast's action button.

.PARAMETER ButtonColor
    The visual style of the action button. One of 'Success' or 'Critical'.

.PARAMETER ButtonAction
    The protocol/URI activated when the action button is clicked
    (e.g. "https://example.com" or a custom protocol like "myapp:open").
    Defaults to empty (button is shown but performs no action).

.PARAMETER Sound
    The notification sound to play. One of 'Default', 'IM', 'Mail', 'Reminder'.

.PARAMETER HeroImage
    Optional path to an image displayed as the toast's hero (banner) image.

.PARAMETER BadgeImage
    Optional path to an image displayed as the app logo override (circular badge).
    Defaults to "C:\temp\logo.png".

.PARAMETER AppId
    The App User Model ID (AUMID) used as the notification source.
    Run (Get-ChildItem 'HKLM:\Software\Classes\AppUserModelId\').Name to list
    available AUMIDs, or register a custom one (see README).
    Defaults to "Windows.ActionCenter.UrgentNotification".

.EXAMPLE
    Send-Toast -Title "Build Complete" -Message "Deployment finished successfully." `
        -Subtext "Project: MyApp" -ButtonText "Open Logs" -ButtonColor Success -Sound IM
#>
function Send-Toast {
    param (
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Title,

        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Message,

        [ValidateNotNullOrEmpty()]
        [string]$Subtext,

        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$ButtonText,

        [ValidateSet('Success','Critical')]
        [string]$ButtonColor = 'Success',

        [string]$ButtonAction = '',

        [ValidateSet('Default','IM','Mail','Reminder')]
        [string]$Sound = 'Default',

        [ValidateNotNullOrEmpty()]
        [string]$HeroImage,

        [ValidateNotNullOrEmpty()]
        [string]$BadgeImage = "C:\temp\logo.png",

        [ValidateNotNullOrEmpty()]
        [string]$AppId = "Windows.ActionCenter.UrgentNotification"
    )

    [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
    [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null

    # Build the optional hero image XML fragment
    $HeroImageXml = ''
    if ($HeroImage) {
        $HeroImageXml = "<image placement=`"hero`" src=`"$HeroImage`"/>"
    }

    [xml]$ToastTemplate = @"
<toast scenario="reminder" useButtonStyle="true">
    <visual>
        <binding template="ToastGeneric">
            $HeroImageXml
            <image placement="appLogoOverride" hint-crop="circle" src="$BadgeImage"/>
            <group>
                <subgroup>
                    <text hint-style="SubtitleSubtle" hint-maxlines="1" hint-align="left" hint-wrap="true">$Title</text>
                </subgroup>
            </group>
            <group>
                <subgroup>
                    <text hint-style="Base" hint-maxlines="1" hint-align="left" hint-wrap="true">$Message</text>
                </subgroup>
            </group>
            <group>
                <subgroup>
                    <text hint-style="CaptionSubtle" hint-align="left" hint-wrap="true">$Subtext</text>
                </subgroup>
            </group>
            <badge value="100"/>
        </binding>
    </visual>
    <audio src="ms-winsoundevent:notification.$Sound"/>
</toast>
"@

    [xml]$ActionTemplate = @"
<toast>
    <actions>
        <action content="$ButtonText" hint-buttonStyle="$ButtonColor" arguments="$ButtonAction" activationType="protocol"/>
    </actions>
</toast>
"@

    $ActionNode = $ActionTemplate.toast.actions
    [void]$ToastTemplate.toast.AppendChild($ToastTemplate.ImportNode($ActionNode, $true))

    $ToastXml = [Windows.Data.Xml.Dom.XmlDocument]::New()
    $ToastXml.LoadXml($ToastTemplate.OuterXml)

    $ToastMessage = [Windows.UI.Notifications.ToastNotification]::New($ToastXml)
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($AppId).Show($ToastMessage)
}
