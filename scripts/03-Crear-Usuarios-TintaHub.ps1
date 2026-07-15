# ============================================================
# Script: 03-Crear-Usuarios-TintaHub.ps1
# Descripción: Creación masiva de usuarios desde CSV,
#              asignación a OU de departamento y grupo de seguridad
# ============================================================

Import-Module ActiveDirectory

$CSVPath = "C:\Scripts\Usuarios-TintaHub.csv"
$Usuarios = Import-Csv -Path $CSVPath -Encoding UTF8

# Contraseña temporal común para los usuarios de ejemplo del lab
# (en un entorno real, se generaría una distinta por usuario)
$PasswordTemporal = ConvertTo-SecureString "Tintahub2026!" -AsPlainText -Force

$BaseDepartamentosDN = "OU=Departamentos,OU=TintaHub-Empresa,DC=tintahub,DC=local"

foreach ($Usuario in $Usuarios) {

    $NombreCompleto = "$($Usuario.Nombre) $($Usuario.Apellido)"
    $RutaOU = "OU=$($Usuario.Departamento),$BaseDepartamentosDN"

    try {
        New-ADUser -Name $NombreCompleto `
                    -GivenName $Usuario.Nombre `
                    -Surname $Usuario.Apellido `
                    -SamAccountName $Usuario.LogonName `
                    -UserPrincipalName "$($Usuario.LogonName)@tintahub.local" `
                    -Path $RutaOU `
                    -AccountPassword $PasswordTemporal `
                    -ChangePasswordAtLogon $true `
                    -Enabled $true `
                    -Title $Usuario.Cargo `
                    -Department $Usuario.Departamento `
                    -Company "TintaHub" `
                    -ErrorAction Stop

        Add-ADGroupMember -Identity $Usuario.Grupo -Members $Usuario.LogonName -ErrorAction Stop

        Write-Host "Usuario creado y añadido a grupo: $NombreCompleto ($($Usuario.Grupo))" -ForegroundColor Green
    }
    catch {
        Write-Host "Error al crear $NombreCompleto : $_" -ForegroundColor Red
    }
}

Write-Host "`nProceso completado." -ForegroundColor Cyan
