# BitLocker Decrypt Progress

![BitLocker Progress](screenshot.png)

A lightweight PowerShell script to monitor **BitLocker decryption progress** on Windows.  
It shows the current percentage, cumulative decryption speed, a live progress bar, and estimated time remaining directly in the console.

This is useful if:

- You are decrypting a BitLocker drive (with `manage-bde`).
- You don’t have the BitLocker GUI available (e.g., on Windows Home edition).
- You want to keep track of speed, progress, and ETA.

---

## Features

- ✅ Runs in a simple PowerShell console (no extra tools required).
- ✅ Shows **current encrypted percentage**.
- ✅ Tracks **cumulative average decryption speed (%/minute)**.
- ✅ Displays a **progress bar** that updates periodically.
- ✅ Shows **estimated time remaining (ETA)** until decryption completes.
- ✅ Stops automatically when decryption completes.

---

## Example Output

```
1:20:00 PM | 43.0% Encrypted | Avg Speed: 0.123%/min | ETA: 4h 32m
BitLocker Decryption on D: [ 43.0% Encrypted | Avg Speed: 0.123%/min | ETA: 4h 32m ]
```

---

## Usage

### 1. Start decryption

If you’re on **Windows Home** or don’t see BitLocker in the GUI, start decryption via command line:

```powershell
manage-bde -status
```

> This shows you encryption status of all drives

```powershell
manage-bde -off D:
```

> Replace `D:` with your actual drive letter.  
> This begins decrypting the drive in the background.

### 2. Monitor progress

Run the script in an Administrator PowerShell window:

```powershell
.\bitLocker-progress.ps1
```

The script will:

- Print current encrypted percentage, average speed, and ETA every few seconds.
- Update a progress bar in real time.
- Stop automatically when decryption finishes.

---

## Requirements

- Windows with BitLocker enabled.
- PowerShell 5+ (default on Windows 10/11).
- Administrative privileges.

---

## Notes

- The speed shown is **cumulative average speed** since monitoring started.
- Adjust the update interval inside the script (`$interval = 10`) for more/less frequent updates.
- The script does **not** start decryption — use `manage-bde -off` for that.

---

## License

MIT License. Free to use and modify.
