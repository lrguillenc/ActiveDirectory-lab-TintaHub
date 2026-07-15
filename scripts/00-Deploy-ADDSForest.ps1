# ============================================================
# Script: 00-Deploy-ADDSForest.ps1
# Descripción: Script autogenerado por el asistente de Windows
#              al promocionar DC01 a controlador de dominio.
#              Crea el bosque "tintahub.local" desde cero.
# ============================================================

Import-Module ADDSDeployment

Install-ADDSForest `
    -CreateDnsDelegation:$false `
    -DatabasePath "C:\Windows\NTDS" `
    -DomainMode "WinThreshold" `
    -DomainName "tintahub.local" `
    -DomainNetbiosName "TINTAHUB" `
    -ForestMode "WinThreshold" `
    -InstallDns:$true `
    -LogPath "C:\Windows\NTDS" `
    -NoRebootOnCompletion:$false `
    -SysvolPath "C:\Windows\SYSVOL" `
    -Force:$true
