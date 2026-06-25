Start-Sleep -Seconds 2

$MaxAttempts = 5
$Gateway = Get-NetRoute -DestinationPrefix "0.0.0.0/0" |
    Where-Object { $_.InterfaceAlias -match "Wi-Fi" } |
    Select-Object -ExpandProperty NextHop -First 1

if (-not $Gateway) { exit }

$Mac = $null
for ($i = 0; $i -lt $MaxAttempts; $i++) {
    $ArpEntry = arp -a | Select-String $Gateway
    if ($ArpEntry) {
        $Mac = ([regex]"([0-9a-fA-F]{2}-){5}[0-9a-fA-F]{2}").Match($ArpEntry).Value
        if ($Mac) { break }
    }
    Start-Sleep -Seconds 2
}

if ($Mac) {
    netsh interface ipv4 delete neighbors "Wi-Fi" $Gateway 2>$null
    netsh interface ipv4 add neighbors "Wi-Fi" $Gateway $Mac
    Write-Output "$(Get-Date) - Locked $Gateway to $Mac on Wi-Fi" |
        Out-File "C:\Scripts\arp_log.txt" -Append
} else {
    Write-Output "$(Get-Date) - Failed to resolve MAC for $Gateway" |
        Out-File "C:\Scripts\arp_log.txt" -Append
}
