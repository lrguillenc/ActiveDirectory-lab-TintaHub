# ============================================================
# Script: 02-Crear-Grupos-Seguridad-TintaHub.ps1
# Descripción: Creación automatizada de grupos de seguridad
#              por departamento en tintahub.local (modelo AGDLP)
# ============================================================

Import-Module ActiveDirectory

$RutaGrupos = "OU=Grupos-Seguridad,OU=Grupos,OU=TintaHub-Empresa,DC=tintahub,DC=local"

$GruposSeguridad = @(
    "GS_Direccion",
    "GS_IT",
    "GS_Desarrollo",
    "GS_ContenidoComunidad",
    "GS_Marketing",
    "GS_AlianzasInversion",
    "GS_AtencionUsuario",
    "GS_Administracion"
)

foreach ($Grupo in $GruposSeguridad) {
    New-ADGroup -Name $Grupo `
                -Path $RutaGrupos `
                -GroupScope Global `
                -GroupCategory Security `
                -Description "Grupo de seguridad del departamento correspondiente a $Grupo"

    Write-Host "Grupo creado: $Grupo" -ForegroundColor Green
}

Write-Host "`nTodos los grupos de seguridad se han creado correctamente." -ForegroundColor Cyan

# Nota: GS_IT_Admins se crea aparte, en la OU _Admins, para separar
# la administracion delegada de los grupos de seguridad departamentales:
#
# New-ADGroup -Name "GS_IT_Admins" `
#             -Path "OU=_Admins,OU=TintaHub-Empresa,DC=tintahub,DC=local" `
#             -GroupScope Global -GroupCategory Security
