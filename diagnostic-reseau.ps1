# Diagnostic réseau du concours : cartes actives, adresses et passerelle.
# Sortie : une ligne par carte "ETHERNET;adresse;passerelle" ou "WIFI;adresse;passerelle",
# puis "HOTSPOT;1" si le point d'accès Windows (192.168.137.1) est déjà actif.
$ErrorActionPreference = 'SilentlyContinue'

Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
    $carte = $_
    $ip = Get-NetIPAddress -InterfaceIndex $carte.ifIndex -AddressFamily IPv4 |
        Where-Object { $_.IPAddress -notlike '169.254.*' -and $_.IPAddress -notlike '127.*' } |
        Select-Object -First 1
    if (-not $ip) { return }
    $route = Get-NetRoute -InterfaceIndex $carte.ifIndex -DestinationPrefix '0.0.0.0/0' | Select-Object -First 1
    $passerelle = if ($route) { $route.NextHop } else { '' }
    $type = if ($carte.MediaType -eq '802.3') { 'ETHERNET' } elseif ($carte.PhysicalMediaType -match '802.11' -or $carte.MediaType -match '802.11') { 'WIFI' } else { 'AUTRE' }
    if ($type -ne 'AUTRE') { Write-Output ('{0};{1};{2}' -f $type, $ip.IPAddress, $passerelle) }
}

if (Get-NetIPAddress -IPAddress 192.168.137.1 -ErrorAction SilentlyContinue) { Write-Output 'HOTSPOT;1' }
exit 0
