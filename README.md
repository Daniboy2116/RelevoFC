<div align="center">

# RelevoFC

**Copia y mueve archivos en el Explorador de Windows hasta ~5× más rápido, sin cambiar cómo trabajas.**

[![Release](https://img.shields.io/github/v/release/Daniboy2116/RelevoFC?include_prereleases&label=versi%C3%B3n&color=0a7cff)](https://github.com/Daniboy2116/RelevoFC/releases/latest)
[![Descargas](https://img.shields.io/github/downloads/Daniboy2116/RelevoFC/total?label=descargas&color=2ea44f)](https://github.com/Daniboy2116/RelevoFC/releases)
[![Windows 11](https://img.shields.io/badge/Windows%2011-Home%20%7C%20Pro-0078D4?logo=windows11&logoColor=white)](#compatibilidad)
![x64](https://img.shields.io/badge/arquitectura-x64-555)
![Lenguaje C](https://img.shields.io/badge/hecho%20en-C-A8B9CC?logo=c&logoColor=white)
[![Licencia MIT](https://img.shields.io/github/license/Daniboy2116/RelevoFC?label=licencia&color=yellow)](LICENSE)

[**Descargar**](https://github.com/Daniboy2116/RelevoFC/releases/latest) ·
[Características](#características) ·
[Instalación](#instalación) ·
[Compatibilidad](#compatibilidad) ·
[Cómo funciona](#cómo-funciona) ·
[Compilar](#compilar)

</div>

---

RelevoFC es un motor de copia y movimiento de archivos que sustituye al del **Explorador de Windows**. No hay que abrir ningún programa: arrastrar, `Ctrl+C`, `Ctrl+X`, `Ctrl+V` y el menú contextual funcionan igual que siempre, pero la copia la hace RelevoFC, en paralelo, con verificación y con una ventana de progreso al estilo de Windows 11.

> [!NOTE]
> **Probado y funcionando en Windows 11 Home, Windows 11 Pro y Windows 11 IoT Enterprise LTSC 2024 (x64).** Es un proyecto joven: lee los [riesgos](#riesgos) antes de instalarlo.

El nombre viene de **Relevo** (toma el relevo de la copia de Windows y se lo devuelve cuando no está seguro) y **FC**, de *fast copy*. Antes se llamaba FastCopy-Win; no tiene relación con el programa FastCopy de otro autor.

## Rendimiento

Copiando una carpeta de **3001 archivos (2,1 GB)** de un NVMe a otro, con el mismo gesto del Explorador (`Ctrl+C` / `Ctrl+V`):

| | Tiempo | |
|---|---:|---|
| Windows (nativo) | 7,20 s | |
| **RelevoFC** | **1,49 s** | **~4,8× más rápido** |

Ambas copias con el origen en caché y verificadas: mismos archivos y mismos bytes. El copiado del Explorador es casi en serie y pasa todo por la caché del sistema; RelevoFC copia en paralelo y sin caché para archivos grandes. Con archivos enormes en frío la diferencia es menor, porque ahí manda el disco.

| Caso | Windows | RelevoFC |
|---|---:|---:|
| 20 archivos de 10 MB a pendrive USB 3.0 | 11 MB/s | 16 MB/s |
| 20 archivos de 10 MB a disco duro USB | 18 MB/s | 32 MB/s |
| 2 GB dentro de un volumen ReFS / Dev Drive | — | 0,14 s (clonado de bloques) |

## Características

### ⚡ Rápido
- **Copia en paralelo** (hasta 8 archivos a la vez) y **sin caché** para archivos de más de 256 MB.
- **Se adapta al disco:** en pendrives, tarjetas SD y discos duros, los archivos de 2 MB o más van de uno en uno y los pequeños en paralelo; en SSD y NVMe, todo en paralelo. Un SSD por USB se detecta por su soporte de TRIM y sigue en paralelo.
- **Clonado de bloques** en ReFS y Dev Drive: copiar dentro del mismo volumen es instantáneo y no ocupa espacio.
- **Mover dentro del mismo disco** es un renombrado instantáneo, como en Windows.

### 🛡️ Seguro con tus datos
- **Mover entre discos verifica byte a byte** antes de borrar el original. Si algo falla, el original se queda donde estaba.
- **Un error no para todo:** si un archivo falla (abierto en otro programa, sin permiso…), el resto se copia igual y al final se muestra cuál falló y por qué, con **Omitir** o **Reintentar** (solo los que fallaron).
- **Si se va el disco, espera:** ante un disco desconectado, unidad no lista, disco lleno o red caída, se detiene en **«Detenido al N %»** con el motivo. Al reconectar y reintentar, sigue desde ahí. Probado desenchufando un USB a mitad de copia.
- **Si no lo tiene claro, se lo deja a Windows.** RelevoFC planifica toda la operación antes de escribir nada. Si encuentra algo que no maneja, no toca nada y copia Windows como siempre:
  - copiar en la misma carpeta («nombre - Copia»), mover dentro del mismo disco sobre un nombre que ya existe, o un archivo contra una carpeta del mismo nombre,
  - rutas de red, móviles, ZIP y otras carpetas virtuales,
  - enlaces simbólicos y puntos de unión,
  - falta de espacio en el destino,
  - operaciones que mezclan copiar con borrar, renombrar, etc.

### 🪟 Se siente nativo
- **Ventana de progreso estilo Windows 11** (tema claro/oscuro, color de acento) con velocidad, tiempo restante, **pausar/reanudar** y **cancelar**, y progreso en el icono de la barra de tareas. Solo aparece si la operación dura más de medio segundo.
- **Varias operaciones en una sola ventana**, un panel por operación con su propia gráfica de velocidad (media y máxima), elementos restantes, tiempo y ruta. Desplazamiento con rueda, touchpad (DirectManipulation) o barra.
- **Archivos que ya existen:** **Reemplazar**, **Omitir** o **Conservar ambos** para todos, o **Elegir archivos…** para decidir uno a uno viendo tamaño, fecha y cuál es más reciente. Las carpetas con el mismo nombre se combinan.
- **`Ctrl+Z` deshace** la última copia o movimiento: una copia va a la papelera (si se combinó con una carpeta existente, solo lo añadido) y un movimiento vuelve a su sitio.
- **Rutas largas:** más allá de los 260 caracteres (hasta unos 32.000).
- **Carpetas protegidas:** al copiar a `Program Files`, `C:\`…, pide permiso con UAC y hace la copia desde `RelevoFC.exe`.
- Las animaciones respetan la opción «Efectos de animación» de Windows.

### 🔄 Se actualiza solo
Una vez al día mira si hay una release nueva (también pre-release) y **pregunta antes de nada**. Al aceptar descarga el ZIP, comprueba su SHA-256 con el que publica GitHub y lo instala. Si eliges No, no vuelve a avisar de esa versión.

## Instalación

1. Descarga **`RelevoFC.zip`** de la [última release](https://github.com/Daniboy2116/RelevoFC/releases/latest).
2. Clic derecho sobre el ZIP → **Extraer todo…**
3. Doble clic en **`Instalar.bat`**. Windows pedirá permiso de administrador una vez y el Explorador se reiniciará (se cierran las ventanas de carpetas abiertas).

Listo. Para quitarlo, doble clic en **`Desinstalar.bat`**.

> [!TIP]
> Windows puede mostrar un aviso de SmartScreen porque los archivos no están firmados: pulsa **Más información → Ejecutar de todos modos**.

Si tenías instalada la versión anterior (FastCopy-Win), instala esta encima: el instalador quita la tarea y la carpeta antiguas.

### Apagado de emergencia

Si algo va mal, crea un archivo vacío llamado `relevofc_off` en tu carpeta temporal y todas las operaciones vuelven a ser de Windows al instante:

```powershell
New-Item "$env:TEMP\relevofc_off" -ItemType File
```

Bórralo para volver a activar RelevoFC. Reiniciar el Explorador sin el agente también lo desactiva.

## Configuración

Opcional, en `%APPDATA%\RelevoFC\settings.ini` (se lee en cada operación):

```ini
[engine]
threads=8          ; archivos a la vez (1-16)
big_file_mb=256    ; por encima, copia sin caché
verify_copies=0    ; 1 = verificar también las copias (más lento, al mover siempre se verifica)
big_files_one_at_a_time=-1  ; -1 = según el disco (recomendado), 0 = nunca, 1 = siempre

[updates]
check=1            ; 0 = no buscar versiones nuevas
```

Comprobar actualizaciones en el momento:

```powershell
& "C:\Program Files\RelevoFC\fc_agent.exe" --check-update
```

Todo lo que hace RelevoFC queda en `%TEMP%\relevofc.log`: qué operaciones hizo él, cuáles devolvió a Windows y por qué, y la velocidad de cada una.

## Compatibilidad

RelevoFC engancha `IFileOperation`, la interfaz pública que el Explorador usa para copiar y mover desde Windows Vista, así que no depende de una versión concreta.

| Sistema | Estado |
|---|---|
| Windows 11 Home, x64 | ✅ Probado, funciona |
| Windows 11 Pro, x64 | ✅ Probado, funciona |
| Windows 11 IoT Enterprise LTSC 2024 (24H2, build 26100), x64 | ✅ Probado, funciona |
| Windows 11 Enterprise y Education, x64 | 🟡 Debería funcionar (mismo Explorador que Pro), sin probar |
| Windows 11 Insider (26H2) | 🟡 Sin probar. Microsoft está rediseñando el diálogo de copia; un cambio en el motor del Explorador podría saltarse RelevoFC |
| Windows 10 1809 a 22H2, x64 | 🟡 Debería funcionar, sin probar (iconos y barra de título oscura adaptados) |
| Windows Server 2019, 2022 y 2025 con experiencia de escritorio | 🟡 Debería funcionar, sin probar |
| Windows Server Core | ❌ No tiene Explorador |
| Windows en ARM (ARM64) | ❌ MinHook no soporta ARM64; haría falta [Microsoft Detours](https://github.com/microsoft/Detours) |
| Smart App Control en modo «Activado» | ❌ Bloquea la DLL porque no está firmada. En «Evaluación» o desactivado funciona |
| Windows de 32 bits | ❌ No se compila para x86 |

¿Lo has probado en otra versión? [Abre un issue](https://github.com/Daniboy2116/RelevoFC/issues/new) contando cómo fue y adjunta `%TEMP%\relevofc.log`.

## Cómo funciona

```
 Explorador (explorer.exe)
 ┌──────────────────────────────────────────────┐
 │  arrastrar / Ctrl+V / menú contextual         │
 │        │                                      │
 │        ▼                                      │
 │  IFileOperation  ──hook──►  fc_hook.dll       │
 │  (CopyItems, MoveItems,     ├─ anota qué copiar
 │   PerformOperations)        ├─ motor propio (paralelo, verificación)
 │                             └─ ventana de progreso
 └──────────────────────────────────────────────┘
          ▲
          │ carga la DLL al iniciar sesión y si el Explorador se reinicia
   fc_agent.exe  (tu usuario, sin privilegios)
```

1. El Explorador usa la interfaz pública `IFileOperation` (en `windows.storage.dll`) para copiar y mover. RelevoFC intercepta sus métodos con [MinHook](https://github.com/TsudaKageyu/minhook).
2. Mientras el Explorador encola archivos (`CopyItems`, `MoveItems`), RelevoFC los anota. Windows también los encola, para poder devolverle la operación si hace falta.
3. Cuando el Explorador pide ejecutar (`PerformOperations`), RelevoFC copia con su motor y responde «hecho». Si la operación no es de las que maneja, llama al `PerformOperations` original y copia Windows.
4. `fc_agent.exe` corre con tu usuario (tarea programada al iniciar sesión) y se asegura de que la DLL esté cargada en el Explorador, también después de reiniciarlo.

## Riesgos

> [!WARNING]
> - **Se ejecuta código dentro del Explorador.** Un fallo en la DLL puede cerrar el Explorador. Windows lo reinicia solo y el agente vuelve a cargar RelevoFC.
> - **Antivirus y Smart App Control.** Cargar una DLL en otro proceso es una técnica que también usa el malware. Defender no lo bloqueó en las pruebas, pero otros antivirus o Smart App Control en modo «Activado» podrían hacerlo, porque los binarios no están firmados.
> - **`Ctrl+Z` solo en la lista de archivos:** no aparece en el menú «Deshacer» del clic derecho ni se rehace con `Ctrl+Y`. No se deshacen las operaciones con errores, canceladas o hechas como administrador.
> - Como con cualquier herramienta que mueve archivos: los datos importantes, con copia de seguridad.

RelevoFC está diseñado para no perder datos: nunca borra el original de un movimiento sin haber verificado la copia byte a byte, y ante cualquier duda deja la operación en manos de Windows.

## Compilar

Requisitos: Visual Studio 2022 Build Tools con el componente de C++ (MSVC) y el Windows SDK.

```powershell
git clone --recursive https://github.com/Daniboy2116/RelevoFC.git
cd RelevoFC
.\build.bat
```

`--recursive` es necesario: MinHook está como submódulo en `third_party/minhook`. Si ya clonaste sin él: `git submodule update --init`.

`build.bat` genera en `bin\`:

| Archivo | Qué es |
|---|---|
| `fc_hook.dll` | El hook, el motor y la ventana de progreso; se carga dentro del Explorador |
| `fc_agent.exe` | El agente que carga la DLL en el Explorador |
| `engine_test.exe` | Tests del motor (no toca el Explorador) |
| `bench.exe` | Mide una copia con el motor real: `bench.exe <hilos> <origen> <carpeta destino> [verify] [lane=0\|1]` |
| `ui_demo.exe` | Abre la ventana de progreso real fuera del Explorador: `ui_demo.exe <destino> <archivo> [<archivo>...]` |

<details>
<summary><b>Instalar desde el código, empaquetar y probar</b></summary>

Instalar lo compilado (en lugar de `Instalar.bat`):

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Copia los archivos a `C:\Program Files\RelevoFC`, registra la tarea programada `RelevoFCAgent` (arranca al iniciar sesión con tu usuario) y arranca el agente. Para quitarlo todo:

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

`package.bat v0.5.0` compila y deja en `dist\RelevoFC.zip` lo que se sube a Releases. La versión que le pasas tiene que ser la etiqueta de la release: es la que lleva dentro el agente para saber si hay una más nueva. Sin argumento no empaqueta; `build.bat` solo toma la versión de `git describe`.

Tests (usan una carpeta temporal y, si existe, el disco `D:` para probar entre volúmenes):

```powershell
.\bin\engine_test.exe
```

- Escribe un número N en `%TEMP%\relevofc_slow` y cada archivo se copiará a N MB/s como mucho (también dentro del Explorador), para ver la ventana con discos rápidos. Bórralo para volver a la normalidad.
- Define `RELEVOFC_TEST_FAIL=N` antes de lanzar `ui_demo.exe` y el archivo número N fallará una vez como si se hubiera desconectado el disco, para ver el panel de «Detenido».

</details>

<details>
<summary><b>Estructura del proyecto</b></summary>

```
src/
  hook/fchook.c    hooks de IFileOperation dentro del Explorador
  hook/ui.c        ventana de progreso
  engine/engine.c  motor de copia/movimiento (planificación, copia paralela, verificación)
  engine/log.c     registro en %TEMP%\relevofc.log
  agent/agent.c    agente que carga la DLL en el Explorador
  agent/update.c   busca releases nuevas en GitHub y las instala (preguntando)
  admin/admin.c    RelevoFC.exe: hace las copias que necesitan permisos de administrador
  hook/elevate.c   lanza RelevoFC.exe con UAC y muestra su progreso en la ventana
tests/
  engine_test.c    tests del motor
  ui_demo.c        ventana de progreso fuera del Explorador
third_party/
  minhook/         submódulo de MinHook
build.bat          compila todo en bin\
install.ps1        instala en Program Files y registra la tarea de inicio
uninstall.ps1      lo quita todo
```

</details>

## Hoja de ruta

- [x] Windows 11 Home y Pro
- [ ] Probar en Windows 10 y Windows Server
- [ ] Soporte para ARM64 (cambiar MinHook por Detours)
- [ ] Firmar los binarios, para que Smart App Control y los antivirus no los bloqueen

## Política de firma de código

Firma de código gratuita proporcionada por [SignPath.io](https://about.signpath.io), certificado de [SignPath Foundation](https://signpath.org).

Las releases se compilan en GitHub Actions desde este repositorio ([`release.yml`](.github/workflows/release.yml)) y solo se firma lo que sale de esa compilación.

- Autores y revisores (committers, reviewers): [Daniboy2116](https://github.com/Daniboy2116)
- Aprobadores (approvers): [Daniboy2116](https://github.com/Daniboy2116)

**Privacidad:** RelevoFC no envía ningún dato a otros sistemas. Su única conexión de red es la comprobación diaria de actualizaciones, que consulta las releases públicas de este repositorio en GitHub (`api.github.com`) y, si aceptas actualizar, descarga el ZIP desde ahí.

## Licencia

RelevoFC se distribuye bajo la [licencia MIT](LICENSE). Incluye [MinHook](https://github.com/TsudaKageyu/minhook), con licencia BSD-2-Clause.
