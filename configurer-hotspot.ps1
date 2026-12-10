# Met à jour le point d'accès mobile Windows avec le SSID et le mot de passe du concours, puis le démarre.
# Appelé par le lanceur : powershell -File configurer-hotspot.ps1 -Ssid ... -MotDePasse ...
# Avec -Arreter, coupe simplement le point d'accès (à l'arrêt du serveur).
param(
    [string]$Ssid,
    [string]$MotDePasse,
    [switch]$Arreter
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Networking.Connectivity.NetworkInformation, Windows.Networking.Connectivity, ContentType = WindowsRuntime]
$null = [Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager, Windows.Networking.NetworkOperators, ContentType = WindowsRuntime]

$methodeOperation = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
} | Select-Object -First 1
$methodeAction = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction'
} | Select-Object -First 1

function Attendre-Operation($operation, [Type]$type) {
    $tache = $methodeOperation.MakeGenericMethod($type).Invoke($null, @($operation))
    $tache.Wait(-1) | Out-Null
    return $tache.Result
}

function Attendre-Action($action) {
    $tache = $methodeAction.Invoke($null, @($action))
    $tache.Wait(-1) | Out-Null
}

try {
    $profil = [Windows.Networking.Connectivity.NetworkInformation]::GetInternetConnectionProfile()
    if ($null -eq $profil) {
        if ($Arreter) { Write-Output "Aucune connexion active : rien à arrêter."; exit 0 }
        Write-Output "Aucune connexion active : point d'accès à configurer à la main avec SSID '$Ssid' et ce mot de passe : $MotDePasse"
        exit 2
    }
    $gestionnaire = [Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager]::CreateFromConnectionProfile($profil)

    if ($Arreter) {
        if ($gestionnaire.TetheringOperationalState -eq 'On') {
            $arret = Attendre-Operation ($gestionnaire.StopTetheringAsync()) ([Windows.Networking.NetworkOperators.NetworkOperatorTetheringOperationResult])
            Write-Output "Point d'accès arrêté : $($arret.Status)"
        } else {
            Write-Output "Point d'accès déjà arrêté."
        }
        exit 0
    }

    if (-not $Ssid -or -not $MotDePasse) { Write-Output "SSID et mot de passe requis."; exit 4 }
    $config = $gestionnaire.GetCurrentAccessPointConfiguration()
    $config.Ssid = $Ssid
    $config.Passphrase = $MotDePasse
    Attendre-Action ($gestionnaire.ConfigureAccessPointAsync($config))
    Write-Output "Point d'accès mis à jour : SSID $Ssid"

    if ($gestionnaire.TetheringOperationalState -ne 'On') {
        $resultat = Attendre-Operation ($gestionnaire.StartTetheringAsync()) ([Windows.Networking.NetworkOperators.NetworkOperatorTetheringOperationResult])
        if ($resultat.Status -ne 'Success') {
            Write-Output "Démarrage du point d'accès impossible : $($resultat.Status)"
            exit 3
        }
    }
    Write-Output "Point d'accès mobile démarré."
    exit 0
}
catch {
    Write-Output "Point d'accès : $($_.Exception.Message)"
    exit 1
}
