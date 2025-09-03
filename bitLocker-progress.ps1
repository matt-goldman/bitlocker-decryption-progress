# BitLocker-Progress.ps1
$drive = "D:"
$interval = 10   # seconds between checks

function Get-BitLockerPercentage($drive) {
    $status = manage-bde -status $drive
    foreach ($line in $status) {
        if ($line -match "Percentage Encrypted") {
            return [double]($line -replace "[^\d\.]", "")
        }
    }
    return $null
}

# Initial values
$startPercentage = Get-BitLockerPercentage $drive
$startTime = Get-Date

if ($null -eq $startPercentage) {
    Write-Host "Could not read BitLocker status for $drive"
    exit
}

Write-Host ("{0:T} | {1:N1}% Encrypted | Speed: N/A (initial)" -f $startTime,$startPercentage)
Write-Progress -Activity "BitLocker on $drive" -Status "Starting..." -PercentComplete (100 - $startPercentage)

while ($true) {
    Start-Sleep -Seconds $interval

    $currPercentage = Get-BitLockerPercentage $drive
    $now = Get-Date

    if ($null -eq $currPercentage) {
        Write-Host "Could not read BitLocker status."
        continue
    }

    # Calculate cumulative speed
    $elapsedMinutes = ($now - $startTime).TotalMinutes
    $deltaTotal = $startPercentage - $currPercentage
    $avgSpeed = if ($elapsedMinutes -gt 0) { $deltaTotal / $elapsedMinutes } else { 0 }

    # Estimate time remaining
    $remainingPercentage = $currPercentage
    if ($avgSpeed -gt 0) {
        $estimatedMinutesRemaining = $remainingPercentage / $avgSpeed
        $etaTime = $now.AddMinutes($estimatedMinutesRemaining).ToString("T")

        $hours = [math]::Floor($estimatedMinutesRemaining / 60)
        $minutes = [math]::Round($estimatedMinutesRemaining % 60)

        # Short, clean display for Write-Progress
        if ($hours -eq 0 -and $minutes -eq 0) {
            $timeLeft = "<1m"
        } elseif ($hours -eq 0) {
            $timeLeft = "{0}m" -f $minutes
        } elseif ($minutes -eq 0) {
            $timeLeft = "{0}h" -f $hours
        } else {
            $timeLeft = "{0}h {1}m" -f $hours, $minutes
        }
    } else {
        $etaTime = "Calculating..."
        $timeLeft = "Calculating..."
    }

    # Display progress
    $msg = "{0:T} | {1:N1}% Encrypted | Avg Speed: {2:N3}%/min | ETA: {3} | Time Left: {4}" -f $now,$currPercentage,$avgSpeed,$etaTime,$timeLeft
    Write-Host $msg
    Write-Progress -Activity "BitLocker on $drive" -Status $msg -PercentComplete (100 - $currPercentage)

    if ($currPercentage -eq 0) {
        Write-Progress -Activity "BitLocker on $drive" -Completed -Status "Decryption complete!"
        Write-Host "Decryption complete!"
        break
    }
}
