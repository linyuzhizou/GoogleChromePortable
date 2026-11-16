$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$appDir = Join-Path $root 'App'

$versions = @()
if (Test-Path $appDir) {
    Get-ChildItem -Path $appDir -Directory -Filter 'Chrome-bin*' | ForEach-Object {
        $dir = $_.FullName
        $exe = Get-ChildItem -Path $dir -Recurse -Depth 2 -Filter 'chrome.exe' -ErrorAction SilentlyContinue |
            Where-Object { $_.Directory.Name -notmatch '^\d+\.\d+\.\d+\.\d+$' } |
            Select-Object -First 1
        if (-not $exe) {
            $exe = Get-ChildItem -Path $dir -Recurse -Depth 2 -Filter 'chrome.exe' -ErrorAction SilentlyContinue |
                Select-Object -First 1
        }
        if ($exe) {
            $ver = $exe.VersionInfo.ProductVersion
            if (-not $ver) { $ver = ($_.Name -replace '^Chrome-bin-?', '') }
            $display = if ($_.Name -eq 'Chrome-bin') { $ver } else { "$ver   [$($_.Name)]" }
            $versions += [pscustomobject]@{ Version = $ver; Exe = $exe.FullName; Label = $display }
        }
    }
}
$versions = $versions | Sort-Object Version

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = '选择要启动的 Chrome 版本'
$form.Size = New-Object System.Drawing.Size(430, 430)
$form.StartPosition = 'CenterScreen'
$form.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 9)

$label = New-Object System.Windows.Forms.Label
$label.Text = '检测到以下版本（双击可直接启动）：'
$label.Location = New-Object System.Drawing.Point(16, 12)
$label.Size = New-Object System.Drawing.Size(390, 20)
$form.Controls.Add($label)

$list = New-Object System.Windows.Forms.ListBox
$list.Location = New-Object System.Drawing.Point(16, 38)
$list.Size = New-Object System.Drawing.Size(396, 250)
$list.DisplayMember = 'Label'
$form.Controls.Add($list)

foreach ($v in $versions) { [void]$list.Items.Add($v) }
if ($versions.Count -gt 0) { $list.SelectedIndex = 0 }

$check = New-Object System.Windows.Forms.CheckBox
$check.Text = '放宽安全策略启动（允许内网 ws:// 等混合内容，仅测试环境用）'
$check.Location = New-Object System.Drawing.Point(16, 300)
$check.Size = New-Object System.Drawing.Size(396, 40)
$form.Controls.Add($check)

$ok = New-Object System.Windows.Forms.Button
$ok.Text = '启动'
$ok.Location = New-Object System.Drawing.Point(226, 352)
$ok.Size = New-Object System.Drawing.Size(86, 30)
$ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.Controls.Add($ok)

$cancel = New-Object System.Windows.Forms.Button
$cancel.Text = '取消'
$cancel.Location = New-Object System.Drawing.Point(318, 352)
$cancel.Size = New-Object System.Drawing.Size(86, 30)
$cancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
$form.Controls.Add($cancel)

if ($versions.Count -eq 0) {
    [System.Windows.Forms.MessageBox]::Show("未在 App 目录下找到任何 Chrome-bin 文件夹。", '提示') | Out-Null
    return
}

$list.Add_DoubleClick({ $form.DialogResult = [System.Windows.Forms.DialogResult]::OK; $form.Close() })
$form.AcceptButton = $ok
$form.CancelButton = $cancel

$result = $form.ShowDialog()
if ($result -ne [System.Windows.Forms.DialogResult]::OK) { return }
if ($list.SelectedItem -eq $null) { return }

$selected = $versions[$list.SelectedIndex]
$safe = ($selected.Version -replace '[\\/:*?"<>|]', '_')
$profileDir = Join-Path $root "Data\Chrome-$safe"
New-Item -ItemType Directory -Force -Path $profileDir | Out-Null

$cliArgs = @("--user-data-dir=`"$profileDir`"", '--no-first-run')
if ($check.Checked) {
    $cliArgs += '--allow-running-insecure-content'
    $cliArgs += '--disable-web-security'
}
Start-Process -FilePath $selected.Exe -ArgumentList $cliArgs
