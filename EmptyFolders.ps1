# フォルダの中身だけを空にする小さなアプリ
# フォルダ自体は残し、その中にあるファイルと子フォルダだけを削除します。

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName Microsoft.VisualBasic

[System.Windows.Forms.Application]::EnableVisualStyles()

function Normalize-Path {
    param([string]$Path)
    $full = [System.IO.Path]::GetFullPath($Path)
    $root = [System.IO.Path]::GetPathRoot($full)
    if ($full.Length -gt $root.Length) {
        $full = $full.TrimEnd('\')
    }
    return $full
}

function Test-DangerousPath {
    param([string]$Path)
    $normalized = Normalize-Path $Path
    $root = [System.IO.Path]::GetPathRoot($normalized)
    if ($normalized -eq $root.TrimEnd('\') -or $normalized -eq $root) {
        return $true
    }

    $protected = @(
        $env:SystemRoot,
        $env:ProgramFiles,
        ${env:ProgramFiles(x86)},
        $env:ProgramData,
        $env:USERPROFILE,
        $env:PUBLIC,
        "C:\Users"
    ) | Where-Object { $_ }

    foreach ($item in $protected) {
        try {
            if ($normalized -ieq (Normalize-Path $item)) {
                return $true
            }
        } catch {
        }
    }
    return $false
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "フォルダ空っぽ"
$form.Size = New-Object System.Drawing.Size(760, 600)
$form.MinimumSize = New-Object System.Drawing.Size(640, 520)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(255, 250, 246)
$form.Font = New-Object System.Drawing.Font("Yu Gothic UI", 10)

$title = New-Object System.Windows.Forms.Label
$title.Text = "フォルダの中身だけ、空にします"
$title.Font = New-Object System.Drawing.Font("Yu Gothic UI", 16, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(92, 52, 72)
$title.Location = New-Object System.Drawing.Point(24, 18)
$title.AutoSize = $true
$form.Controls.Add($title)

$guide = New-Object System.Windows.Forms.Label
$guide.Text = "空にしたいフォルダを下の枠へドラッグ＆ドロップしてください。フォルダ自体は残ります。"
$guide.Location = New-Object System.Drawing.Point(26, 56)
$guide.AutoSize = $true
$form.Controls.Add($guide)

$list = New-Object System.Windows.Forms.ListBox
$list.Location = New-Object System.Drawing.Point(24, 88)
$list.Size = New-Object System.Drawing.Size(696, 190)
$list.Anchor = "Top,Left,Right"
$list.AllowDrop = $true
$list.SelectionMode = "MultiExtended"
$list.HorizontalScrollbar = $true
$form.Controls.Add($list)

$addButton = New-Object System.Windows.Forms.Button
$addButton.Text = "フォルダを追加"
$addButton.Location = New-Object System.Drawing.Point(24, 290)
$addButton.Size = New-Object System.Drawing.Size(150, 36)
$form.Controls.Add($addButton)

$removeButton = New-Object System.Windows.Forms.Button
$removeButton.Text = "選択を外す"
$removeButton.Location = New-Object System.Drawing.Point(186, 290)
$removeButton.Size = New-Object System.Drawing.Size(130, 36)
$form.Controls.Add($removeButton)

$clearButton = New-Object System.Windows.Forms.Button
$clearButton.Text = "リストを空にする"
$clearButton.Location = New-Object System.Drawing.Point(328, 290)
$clearButton.Size = New-Object System.Drawing.Size(160, 36)
$form.Controls.Add($clearButton)

$recycleCheck = New-Object System.Windows.Forms.CheckBox
$recycleCheck.Text = "ごみ箱へ送る（おすすめ）"
$recycleCheck.Checked = $true
$recycleCheck.Location = New-Object System.Drawing.Point(24, 340)
$recycleCheck.AutoSize = $true
$form.Controls.Add($recycleCheck)

$warning = New-Object System.Windows.Forms.Label
$warning.Text = "チェックを外すと完全削除になります。戻せません。"
$warning.ForeColor = [System.Drawing.Color]::FromArgb(160, 64, 64)
$warning.Location = New-Object System.Drawing.Point(250, 342)
$warning.AutoSize = $true
$form.Controls.Add($warning)

$runButton = New-Object System.Windows.Forms.Button
$runButton.Text = "中身だけ空にする"
$runButton.Location = New-Object System.Drawing.Point(24, 378)
$runButton.Size = New-Object System.Drawing.Size(220, 48)
$runButton.Font = New-Object System.Drawing.Font("Yu Gothic UI", 12, [System.Drawing.FontStyle]::Bold)
$runButton.BackColor = [System.Drawing.Color]::FromArgb(166, 84, 117)
$runButton.ForeColor = [System.Drawing.Color]::White
$runButton.FlatStyle = "Flat"
$form.Controls.Add($runButton)

$log = New-Object System.Windows.Forms.TextBox
$log.Location = New-Object System.Drawing.Point(24, 442)
$log.Size = New-Object System.Drawing.Size(696, 96)
$log.Anchor = "Top,Left,Right,Bottom"
$log.Multiline = $true
$log.ReadOnly = $true
$log.ScrollBars = "Vertical"
$form.Controls.Add($log)

function Write-Log {
    param([string]$Message)
    $log.AppendText($Message + [Environment]::NewLine)
    [System.Windows.Forms.Application]::DoEvents()
}

function Add-FolderPath {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        Write-Log "フォルダではないため追加しませんでした: $Path"
        return
    }

    $normalized = Normalize-Path $Path
    if (Test-DangerousPath $normalized) {
        [System.Windows.Forms.MessageBox]::Show(
            "安全のため、この場所は対象にできません。`r`n$normalized",
            "追加できません",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        ) | Out-Null
        return
    }

    foreach ($existing in $list.Items) {
        if ([string]$existing -ieq $normalized) {
            Write-Log "すでに追加されています: $normalized"
            return
        }
    }

    [void]$list.Items.Add($normalized)
    Write-Log "追加しました: $normalized"
}

$list.Add_DragEnter({
    param($sender, $eventArgs)
    if ($eventArgs.Data.GetDataPresent([System.Windows.Forms.DataFormats]::FileDrop)) {
        $eventArgs.Effect = [System.Windows.Forms.DragDropEffects]::Copy
    } else {
        $eventArgs.Effect = [System.Windows.Forms.DragDropEffects]::None
    }
})

$list.Add_DragDrop({
    param($sender, $eventArgs)
    $paths = $eventArgs.Data.GetData([System.Windows.Forms.DataFormats]::FileDrop)
    foreach ($path in $paths) {
        Add-FolderPath $path
    }
})

$addButton.Add_Click({
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = "中身を空にしたいフォルダを選んでください"
    $dialog.ShowNewFolderButton = $false
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        Add-FolderPath $dialog.SelectedPath
    }
    $dialog.Dispose()
})

$removeButton.Add_Click({
    for ($i = $list.SelectedIndices.Count - 1; $i -ge 0; $i--) {
        $list.Items.RemoveAt($list.SelectedIndices[$i])
    }
})

$clearButton.Add_Click({
    $list.Items.Clear()
})

$runButton.Add_Click({
    if ($list.Items.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show(
            "先にフォルダを追加してください。",
            "フォルダがありません",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null
        return
    }

    $folders = @($list.Items | ForEach-Object { [string]$_ })
    $mode = if ($recycleCheck.Checked) { "ごみ箱へ送ります" } else { "完全削除します（戻せません）" }
    $message = "次のフォルダの中身だけを空にします。フォルダ自体は残ります。`r`n`r`n" +
        ($folders -join "`r`n") +
        "`r`n`r`n削除方法: $mode`r`n実行しますか？"

    $answer = [System.Windows.Forms.MessageBox]::Show(
        $message,
        "確認",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) {
        return
    }

    $addButton.Enabled = $false
    $removeButton.Enabled = $false
    $clearButton.Enabled = $false
    $recycleCheck.Enabled = $false
    $runButton.Enabled = $false

    $successCount = 0
    $failureCount = 0

    try {
        foreach ($folder in $folders) {
            if (-not (Test-Path -LiteralPath $folder -PathType Container)) {
                Write-Log "見つかりませんでした: $folder"
                $failureCount++
                continue
            }

            Write-Log "空にしています: $folder"
            try {
                $items = @(Get-ChildItem -LiteralPath $folder -Force -ErrorAction Stop)
            } catch {
                Write-Log "  読み取れませんでした: $($_.Exception.Message)"
                $failureCount++
                continue
            }

            if ($items.Count -eq 0) {
                Write-Log "  すでに空でした。"
                continue
            }

            foreach ($item in $items) {
                try {
                    $isReparsePoint = (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)
                    if ($isReparsePoint) {
                        # リンク先を消さないよう、リンク自体だけを外します。
                        if ($item.PSIsContainer) {
                            [System.IO.Directory]::Delete($item.FullName, $false)
                        } else {
                            [System.IO.File]::Delete($item.FullName)
                        }
                    } elseif ($recycleCheck.Checked) {
                        if ($item.PSIsContainer) {
                            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory(
                                $item.FullName,
                                [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs,
                                [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin
                            )
                        } else {
                            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile(
                                $item.FullName,
                                [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs,
                                [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin
                            )
                        }
                    } else {
                        Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop
                    }
                    $successCount++
                } catch {
                    $failureCount++
                    Write-Log "  消せませんでした: $($item.FullName)"
                    Write-Log "    $($_.Exception.Message)"
                }
                [System.Windows.Forms.Application]::DoEvents()
            }
            Write-Log "  終わりました。"
        }
    } finally {
        $addButton.Enabled = $true
        $removeButton.Enabled = $true
        $clearButton.Enabled = $true
        $recycleCheck.Enabled = $true
        $runButton.Enabled = $true
    }

    $summary = "終わりました。削除できた項目: $successCount 件 / 失敗: $failureCount 件"
    Write-Log $summary
    [System.Windows.Forms.MessageBox]::Show(
        $summary,
        "完了",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    ) | Out-Null
})

Write-Log "準備できました。フォルダを枠へ入れてください。"
[void]$form.ShowDialog()
$form.Dispose()
