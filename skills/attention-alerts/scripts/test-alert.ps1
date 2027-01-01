# Sends one test pop-up on Windows. Changes no settings.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$icon = New-Object System.Windows.Forms.NotifyIcon
try {
    $icon.Icon = [System.Drawing.SystemIcons]::Information
    $icon.Visible = $true
    $icon.ShowBalloonTip(5000, 'Claude test alert', 'If you can see this, pop-ups work.', 'Info')
    Start-Sleep -Seconds 6
    Write-Output 'test_popup: sent'
} finally {
    $icon.Dispose()
}
Write-Output 'do_not_disturb: unknown (check Settings > System > Notifications by hand)'
