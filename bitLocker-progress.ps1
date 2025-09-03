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
Write-Progress -Activity "BitLocker Decryption on $drive" -Status "Starting..." -PercentComplete (100 - $startPercentage)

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

    $msg = "{0:T} | {1:N1}% Encrypted | Avg Speed: {2:N3}%/min" -f $now,$currPercentage,$avgSpeed
    Write-Host $msg
    Write-Progress -Activity "BitLocker Decryption on $drive" -Status $msg -PercentComplete (100 - $currPercentage)

    if ($currPercentage -eq 0) {
        Write-Progress -Activity "BitLocker Decryption on $drive" -Completed -Status "Decryption complete!"
        Write-Host "Decryption complete!"
        break
    }
}
