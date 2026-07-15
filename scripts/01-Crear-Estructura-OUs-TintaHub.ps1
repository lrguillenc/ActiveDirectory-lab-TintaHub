# ============================================================
# Script: 01-Crear-Estructura-OUs-TintaHub.ps1
# Descripción: Despliegue automatizado de la estructura de OUs
#              para el dominio tintahub.local
# ============================================================

Import-Module ActiveDirectory

$DominioDN = "DC=tintahub,DC=local"

# --- Nivel 1: OU raíz ---
New-ADOrganizationalUnit -Name "TintaHub-Empresa" -Path $DominioDN -ProtectedFromAccidentalDeletion $true

$RaizDN = "OU=TintaHub-Empresa,$DominioDN"

# --- Nivel 2: Sub-OUs principales ---
New-ADOrganizationalUnit -Name "_Admins" -Path $RaizDN -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Equipos" -Path $RaizDN -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Grupos" -Path $RaizDN -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Departamentos" -Path $RaizDN -ProtectedFromAccidentalDeletion $true

# --- Nivel 3: Sub-OUs de Equipos ---
$EquiposDN = "OU=Equipos,$RaizDN"
New-ADOrganizationalUnit -Name "Servidores" -Path $EquiposDN -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Equipos-Usuarios" -Path $EquiposDN -ProtectedFromAccidentalDeletion $true

# --- Nivel 3: Sub-OUs de Grupos ---
$GruposDN = "OU=Grupos,$RaizDN"
New-ADOrganizationalUnit -Name "Grupos-Seguridad" -Path $GruposDN -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Grupos-Distribucion" -Path $GruposDN -ProtectedFromAccidentalDeletion $true

# --- Nivel 3: Departamentos ---
$DepartamentosDN = "OU=Departamentos,$RaizDN"
$Departamentos = @(
    "Direccion",
    "IT",
    "Desarrollo",
    "ContenidoComunidad",
    "Marketing",
    "AlianzasInversion",
    "AtencionUsuario",
    "Administracion"
)

foreach ($Depto in $Departamentos) {
    New-ADOrganizationalUnit -Name $Depto -Path $DepartamentosDN -ProtectedFromAccidentalDeletion $true
}

Write-Host "Estructura de OUs creada correctamente." -ForegroundColor Green
