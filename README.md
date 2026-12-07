# EmptyFolders

A small Windows app that empties folders while keeping the folders themselves.

## What it does

- Drag folders into the app window, or add them with the folder picker.
- Review the list before running it.
- The app deletes the files and subfolders inside each selected folder.
- The selected folders themselves remain in place.
- By default, deleted items are sent to the Recycle Bin.
- Dangerous locations such as drive roots and system folders are blocked.

## Why I made it

I needed to clear out several working folders without deleting and recreating the folders themselves. This keeps the folder structure ready for the next use.

## How to run

1. Download `EmptyFolders.bat` and `EmptyFolders.ps1` into the same folder.
2. Double-click `EmptyFolders.bat`.
3. Add the folders you want to empty.
4. Check the list and press the run button.

## Requirements

- Windows
- Windows PowerShell
- No installation required
