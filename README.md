# Laboratorio Active Directory — TintaHub

Despliegue completo de una infraestructura Active Directory sobre Windows Server 2019, virtualizada con VMware Workstation Pro, simulando la red interna de **TintaHub**: una infraestructura open source de autopublicación y difusión literaria en español.

> Proyecto de portfolio realizado tras finalizar el CFGS de Administración de Sistemas Informáticos en Red (ASIR), como demostración práctica de despliegue, administración y resolución de incidencias en un entorno de Directorio Activo.

## Índice

- [Escenario](#escenario)
- [Arquitectura](#arquitectura)
- [Estructura de Unidades Organizativas](#estructura-de-unidades-organizativas)
- [Fases del proyecto](#fases-del-proyecto)
- [Scripts incluidos](#scripts-incluidos)
- [Problemas encontrados y solución](#problemas-encontrados-y-solución)
- [Decisiones de arquitectura](#decisiones-de-arquitectura)
- [Qué añadiría en producción real](#qué-añadiría-en-producción-real)
- [Capturas](#capturas)

## Escenario

**TintaHub** es una plataforma digital donde escritores suben sus obras (PDF, EPUB, MOBI) directamente para su difusión. No monetiza mediante suscripciones ni publicidad intrusiva: su sostenibilidad se basa en mecenazgo de usuarios e instituciones que apoyan la cultura hispanohablante, concursos literarios patrocinados, y publicidad no intrusiva que no compromete la experiencia de lectura.

Como parte de su crecimiento, la empresa necesita digitalizar la gestión de identidades e infraestructura interna de sus ~15 empleados repartidos en 8 departamentos. Este repositorio documenta el despliegue de ese Active Directory desde cero.

**Nota de arquitectura:** el servidor de producción real de TintaHub (Ubuntu Server, servicios web expuestos a Internet — ver [tintahub.es](https://tintahub.es)) se mantiene deliberadamente **fuera** de este dominio interno, siguiendo el principio de segmentación entre red corporativa interna y servicios de cara al público. Ver [Decisiones de arquitectura](#decisiones-de-arquitectura).

## Arquitectura

```mermaid
graph TB
    subgraph "Red aislada VMware — VMnet2 (192.168.10.0/24)"
        DC01["🖥️ DC01<br/>Windows Server 2019<br/>AD DS + DNS + DHCP<br/>192.168.10.1"]
        CLIENT01["💻 CLIENT01<br/>Windows 10 Pro<br/>192.168.10.10"]
        POOL["📡 Rango DHCP<br/>192.168.10.100–200"]
        HOST["🏠 Host físico<br/>(adaptador VMware)<br/>192.168.10.254"]
    end

    DC01 -->|Autentica / resuelve DNS| CLIENT01
    DC01 -.->|Reparte IP| POOL
    HOST -.->|Acceso desde el host| DC01

    style DC01 fill:#2b6cb0,color:#fff
    style CLIENT01 fill:#4299e1,color:#fff
    style POOL fill:#718096,color:#fff
    style HOST fill:#a0aec0,color:#fff
```

| Elemento | Valor |
|---|---|
| Dominio | `tintahub.local` |
| NetBIOS | `TINTAHUB` |
| Red | `192.168.10.0/24` (VMnet2, Custom, aislada) |
| DC01 | `192.168.10.1` — Windows Server 2019 Standard (Desktop Experience), AD DS + DNS + DHCP |
| CLIENT01 | `192.168.10.10` — Windows 10 Pro, unido al dominio |
| Rango DHCP | `192.168.10.100`–`192.168.10.200` |
| Hipervisor | VMware Workstation Pro 17.5 |

## Estructura de Unidades Organizativas

```mermaid
graph LR
    ROOT["tintahub.local"] --> EMP["OU: TintaHub-Empresa"]
    EMP --> ADM["OU: _Admins"]
    EMP --> EQ["OU: Equipos"]
    EMP --> GR["OU: Grupos"]
    EMP --> DEP["OU: Departamentos"]

    EQ --> EQ1["Servidores"]
    EQ --> EQ2["Equipos-Usuarios"]

    GR --> GR1["Grupos-Seguridad"]
    GR --> GR2["Grupos-Distribucion"]

    DEP --> D1["Direccion"]
    DEP --> D2["IT"]
    DEP --> D3["Desarrollo"]
    DEP --> D4["ContenidoComunidad"]
    DEP --> D5["Marketing"]
    DEP --> D6["AlianzasInversion"]
    DEP --> D7["AtencionUsuario"]
    DEP --> D8["Administracion"]
```

**Decisiones de diseño:**
- **OU raíz propia** (`TintaHub-Empresa`) en vez de usar las carpetas integradas `Users`/`Computers`, que no admiten vinculación directa de GPOs.
- **`_Admins` separada** de los departamentos, con guion bajo para ordenarla primero alfabéticamente y aislar cuentas privilegiadas (principio de mínimo privilegio).
- **Equipos separados de Usuarios**: las GPOs de equipo y de usuario tienen ámbitos distintos, separarlos da control más fino.
- **Un grupo de seguridad Global por departamento** (modelo AGDLP), en vez de asignar permisos directamente a usuarios individuales.

## Fases del proyecto

| # | Fase | Contenido |
|---|---|---|
| 1 | Diseño | Topología de red, estructura de OUs, modelo de negocio de TintaHub aplicado al organigrama |
| 2 | Virtualización | VM DC01 (Windows Server 2019) en VMware, red Custom aislada (VMnet2) |
| 3 | Promoción a DC | Instalación de AD DS + DNS, creación del bosque `tintahub.local` |
| 4 | Estructura organizativa | OUs, 9 grupos de seguridad, 16 usuarios (manual + script vía CSV) |
| 5 | Cliente | VM CLIENT01 (Windows 10 Pro), unión al dominio, verificación de login |
| 6 | Políticas de contraseñas | Ajuste de la Default Domain Policy (longitud mínima, vigencia) |
| 7 | GPOs | Fondo de escritorio corporativo + restricción de Panel de Control con excepción para IT (Security Filtering) |
| 8 | DHCP | Rol instalado, autorizado en AD, ámbito configurado |

## Scripts incluidos

Todos los scripts usados están en [`/scripts`](./scripts), documentados y listos para reutilizar:

| Script | Qué hace |
|---|---|
| `00-Deploy-ADDSForest.ps1` | Script autogenerado por el asistente gráfico al promocionar DC01 — evidencia de que GUI y PowerShell son equivalentes |
| `01-Crear-Estructura-OUs-TintaHub.ps1` | Crea las 13 OUs del árbol organizativo |
| `02-Crear-Grupos-Seguridad-TintaHub.ps1` | Crea los 8 grupos de seguridad departamentales (modelo AGDLP) |
| `03-Crear-Usuarios-TintaHub.ps1` + `Usuarios-TintaHub.csv` | Creación masiva de usuarios desde CSV, con asignación automática a OU y grupo |

## Problemas encontrados y solución

Documentar el troubleshooting real es, para mí, la parte más valiosa de este proyecto — cualquiera puede seguir un tutorial paso a paso, pero diagnosticar con criterio cuando algo falla es lo que demuestra comprensión real.

### 1. Conflicto de IP duplicada entre host y DC01

**Síntoma:** tras la promoción a DC, `dcdiag /test:dns /v` reportaba fallos de conectividad LDAP y los registros SRV (`_sites`, `_tcp`, `_udp`) nunca se generaban en la zona DNS.

**Diagnóstico:** `ipconfig /all` mostraba la IP de DC01 marcada como **"(Duplicado)"**, con el adaptador cayendo a una IP APIPA de emergencia.

**Causa raíz:** el adaptador virtual del host (`VMware Network Adapter VMnet2`) tenía asignada por VMware la misma IP que habíamos fijado para DC01 (`192.168.10.1`).

**Solución:** reasignación de la IP del adaptador del host a `192.168.10.254`, liberando `192.168.10.1` en exclusiva para DC01, seguido de registro forzado de DNS (`ipconfig /registerdns`, reinicio de servicios DNS y Netlogon).

### 2. Herencia de permisos NTFS rota al mover un archivo entre carpetas

**Síntoma:** la GPO de fondo de escritorio se aplicaba (el fondo cambiaba a negro), pero la imagen no se cargaba — los usuarios estándar no podían acceder al recurso compartido.

**Diagnóstico:** `Get-Acl` sobre el archivo `.jpg` mostraba permisos solo para `SYSTEM`, `Administradores` y `Administrador` — el grupo `BUILTIN\Usuarios` no aparecía, a pesar de que la carpeta contenedora sí lo tenía.

**Causa raíz:** al mover el archivo con `Move-Item` desde el escritorio personal de Administrador (con ACL restrictiva propia) hasta la carpeta compartida, el archivo conservó los permisos de su ubicación de origen en vez de heredar los de la carpeta destino.

**Solución:** `icacls "C:\GPO-Resources\Wallpaper" /reset /T` para forzar la herencia correcta desde la carpeta padre.

### 3. GPO no se aplicaba a ningún usuario tras ajustar el Security Filtering

**Síntoma:** la GPO de restricción de Panel de Control no aparecía ni como aplicada ni como filtrada en `gpresult /r` — no se estaba evaluando en absoluto.

**Diagnóstico:** al revisar los permisos avanzados (Delegation) de la GPO, faltaba cualquier entidad con permiso de **Lectura** que cubriera a la cuenta de equipo (`CLIENT01$`).

**Causa raíz:** al configurar el Security Filtering para excluir cuentas de equipo del ámbito de aplicación, se sustituyó por completo el grupo `Authenticated Users` por `Domain Users` — pero esto eliminó también el permiso de **lectura** que la propia cuenta de equipo necesita para poder *descargar* la GPO desde SYSVOL, independientemente de a quién se le aplique después.

**Solución:** separar explícitamente las dos capas de permisos — `Domain Users` con permiso de **Aplicar directiva de grupo** (quién recibe la configuración) y `Authenticated Users` con permiso de solo **Lectura** (quién puede descargar el objeto GPO, incluyendo equipos).

## Decisiones de arquitectura

- **DNS del propio DC apuntando a sí mismo (`127.0.0.1`)**: un Domain Controller debe resolver contra su propio servicio DNS (o el de otro DC del dominio) para poder resolver correctamente sus propios registros SRV.
- **Red completamente aislada, sin salida a Internet**: coherente con la práctica real de que un Domain Controller nunca debería tener acceso directo a redes públicas, reduciendo superficie de ataque.
- **Servidor de producción de TintaHub fuera del dominio**: el servidor Ubuntu que sirve la plataforma pública vive en su propia red, sin relación con este AD interno — el AD gestiona únicamente equipos y usuarios de la organización, no infraestructura expuesta a Internet.
- **"User must change password at next logon"** en todas las cuentas creadas: el administrador nunca "conoce" la contraseña definitiva del usuario.
- **Política de contraseñas**: longitud mínima subida de 7 a 12 caracteres (por debajo del estándar actual recomendado por NIST 800-63B); vigencia máxima ajustada a 90 días.

## Qué añadiría en producción real

- Un segundo Domain Controller para redundancia (single point of failure actualmente).
- Fine-Grained Password Policies en vez de una única política de dominio, para dar más exigencia a `GS_IT_Admins`.
- Segmentación en VLANs reales en vez de una única subred plana.
- Auditoría activada sobre cambios en objetos de AD (actualmente solo hay una política de auditoría sin definir).
- Copias de seguridad automatizadas del estado de AD (System State).

## Capturas

Las capturas del proceso están en [`/docs/screenshots`](./docs/screenshots) — instalación, promoción a DC, estructura de OUs, verificación de GPOs y el output de los comandos de diagnóstico (`dcdiag`, `gpresult`) usados durante el troubleshooting.

---

**Stack:** Windows Server 2019 · Active Directory Domain Services · DNS · DHCP · Group Policy · PowerShell · VMware Workstation Pro 17.5

**Autor:** Luis Rodrigo Guillén Calderón
