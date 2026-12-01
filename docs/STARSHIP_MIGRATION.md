# Guía de Migración y Actualización de Starship (`v1.0.0` → `v1.27.0`)

Documento técnico de referencia para actualizar la configuración de Starship en `.myshell` ([starship.toml](file:///home/franco/.myshell/starship/starship.toml), [.zshrc](file:///home/franco/.myshell/zsh/.zshrc) y [Microsoft.PowerShell_profile.ps1](file:///home/franco/.myshell/powershell/Microsoft.PowerShell_profile.ps1)), originalmente escrita en **enero de 2022 (~v1.2.1)**, hasta **v1.27.0**.

---

## 1. Resumen Ejecutivo y Recomendaciones Prioritarias

### 1.1 Correcciones rápidas sobre `starship/starship.toml` (P0)

1. **Python en Ubuntu 24.04 / 26.04 ([starship.toml#L188](file:///home/franco/.myshell/starship/starship.toml#L188)):**
   - Actualmente tiene `python_binary = "python"`. En Ubuntu moderno solo viene `python3` por defecto, por lo que Starship no detecta Python salvo que exista `python-is-python3`.
   - **Acción:** eliminar esa línea o usar `python_binary = ["python3", "python"]` (la sintaxis de lista/argumentos en `python_binary` además fue reforzada en v1.23.0 y v1.25.1).

2. **Icono roto de Node.js en Nerd Fonts v3 ([starship.toml#L194](file:///home/franco/.myshell/starship/starship.toml#L194)):**
   - `symbol = ""` (`U+F898`) pertenece a Nerd Fonts v2 y fue **eliminado en Nerd Fonts v3.0** (ahora `update.sh` instala `JetBrainsMono` v3.5.1).
   - **Acción:** reemplazar por `symbol = ""` (`U+E718`, estándar en Starship desde v1.3.0 / v1.15.0) o `"⬢"`.

3. **Schema de validación JSON ([starship.toml#L1](file:///home/franco/.myshell/starship/starship.toml#L1)):**
   - Desde v1.6.0 Starship publica su JSON Schema oficial. Agregar `"$schema"` habilita autocompletado y detección de claves inválidas o deprecadas en VS Code / editores:
     ```toml
     "$schema" = 'https://starship.rs/config-schema.json'
     ```

4. **Timeouts (`scan_timeout` y `command_timeout`):**
   - `scan_timeout = 200` ya fue agregado (`8cb1a7e`) para evitar `[WARN] Scanning current directory timed out` en VPS.
   - `command_timeout = 60000` (60 s) es excesivo y contradice el comentario `# Change command timeout from 500 to 1000 ms`; conviene bajarlo a `2000` ms para que un repo lento o montaje de red no congele el prompt.

---

### 1.2 Módulos nuevos recomendados para tu flujo (Servidores SSH + Dev) (P1)

Tu `format` ([starship.toml#L10-L12](file:///home/franco/.myshell/starship/starship.toml#L10-L12)) lista los módulos manualmente uno por uno (no usa `$all`), por lo que **ningún módulo nuevo agregado por Starship desde 2022 aparece hasta que lo incorpores en `format`**:

- **`[container]`** *(v1.3.0+, mejorado en v1.13.0, v1.19.0, v1.24.0)*: detecta Docker, Podman, LXC, `systemd-nspawn` e Incus y muestra nombre del contenedor si está disponible. Evita ejecutar comandos creyendo que estás en el host.
- **`[localip]`** *(v1.3.0+, `disabled = true` por defecto desde v1.4.0)*: con `ssh_only = true` muestra la IP local del servidor al entrar por SSH (ideal con múltiples pestañas hacia distintos VPS).
- **`[direnv]`** *(v1.17.0+, JSON status en v1.18.0, env vars en v1.22.0)*: muestra si `.envrc` fue cargado o bloqueado.
- **Toolchains modernos:**
  - `[bun]` *(v1.10.0, `bun.lock` texto en v1.22.0, desactiva `nodejs` en proyectos Bun desde v1.23.0)*
  - `[mise]` *(v1.23.0, reemplazo moderno de `nvm`/`asdf`)*
  - `[c]` *(v1.6.0)* y `[cpp]` *(v1.23.0)*
  - `[gradle]` *(v1.13.0)*, `[pixi]` *(v1.23.0 / v1.26.0)*, `[typst]` *(v1.17.0)*, `[maven]` *(v1.25.0)*
- **`[os]` nativo** *(v1.12.0, ampliado en v1.18.0 y v1.27.0)*: reemplaza el `case $_distro` de 25 distros en [.zshrc](file:///home/franco/.myshell/zsh/.zshrc#L211-L234) y `$env:STARSHIP_DISTRO` en [Microsoft.PowerShell_profile.ps1](file:///home/franco/.myshell/powershell/Microsoft.PowerShell_profile.ps1#L1).

---

### 1.3 Mejoras de diseño y ergonomía (P2)

- **`right_format` (prompt derecho):** soportado en Zsh, PowerShell y desde v1.27.0 también en Bash (vía Flyline). Permite mover `$time`, `$cmd_duration` o `$memory_usage` a la derecha para acortar la línea izquierda.
- **Paletas centralizadas (`palette` / `[palettes.<nombre>]`):** introducido en v1.11.0; permite definir colores semánticos reutilizables desde un único bloque.
- **Alerta de temperatura de CPU (`[custom.cpu_temp]`):** recupera la función `my_cpu_temp` del antiguo `.p10k.zsh` usando un módulo `[custom]` que solo aparece si la CPU supera 60 °C / 80 °C.

---

## 2. Análisis Exhaustivo Versión por Versión (`v1.0.0` → `v1.27.0`)

### `v1.0.0` (2021-11-09) — Inicio de SemVer
- **Novedades principales:**
  - Adopción oficial de SemVer.
  - Nuevo módulo **`[pulumi]`**.
  - Soporte de `starship_precmd_user_func` en PowerShell.
  - `[directory]`: estilo específico para la raíz de repos Git (`repo_root_style`, `repo_root_format`).
  - `[python]`: muestra `PYENV_VERSION` cuando está definida.
  - `[ruby]`: detección por variables de entorno.
  - `[shell]`: opción `style` configurable.
  - `[fill]`: opción `disabled` y argumento `--terminal-width`.
  - `[memory_usage]`: corregido doble `%` en el formato.
  - `[status]`: no se muestra si todos los exit codes son `0`.
- **Impacto en `.myshell`:** tu configuración ya partía de esta base (usa `[pulumi]`, `[status]`, `[memory_usage]`).

### `v1.1.0` / `v1.1.1` (2021-12-21)
- **Novedades principales:**
  - Nuevo módulo **`[azure]`**.
  - Nuevo módulo **`[sudo]`** (`disabled = true` por defecto; avisa cuando hay credenciales cacheadas de `sudo`).
  - `[status]`: agrega variable `$hex_status`.
  - `[package]`: soporte para proyectos `sbt`.
  - CLI: `starship print-config` permite imprimir subconjuntos de configuración.
  - PowerShell: preserva `$?` y `$LASTEXITCODE` al inicio del prompt.
- **Impacto en `.myshell`:** ya tenés `[sudo]` habilitado (`disabled = false`) en [starship.toml#L166-L171](file:///home/franco/.myshell/starship/starship.toml#L166-L171); `[azure]` falta en tu `format` si trabajás con Azure CLI.

### `v1.2.0` / `v1.2.1` (2022-01-14 / 2022-01-15) — *Base aproximada de `.myshell`*
- **Novedades principales:**
  - Soporte para `cmd` (Windows) y `rprompt` en `xonsh`.
  - Prompt de continuación (`continuation_prompt`) para shells compatibles.
  - `[deno]`: detecta `deno.json` y `deno.jsonc`.
  - `[package]`: soporte para `dart pub`.
  - `[rust]`: más rápido usando `rustup default`.
  - `[git_status]`: optimización omitiendo info innecesaria.
- **Impacto en `.myshell`:** fecha en la que se creó originalmente `starship/starship.toml` (2022-01-23).

### `v1.3.0` (2022-02-07)
- **Novedades principales:**
  - Nuevo módulo **`[container]`** (indicador de Docker/Podman/LXC/systemd-nspawn).
  - Nuevo módulo **`[localip]`** (IPv4 local).
  - `[nodejs]`: cambia el símbolo por defecto a `e718` (``) — tu `starship.toml` quedó con el viejo `""`.
  - `[cmd_duration]`: `notification_timeout` configurable + soporte de notificaciones en Linux (`notify-rust`).
  - `[pulumi]`: agrega variable `$username`.
  - Zsh: usa `add-zsh-hook` en lugar de registrar hooks manualmente.
  - PowerShell: establece `ExtraPromptLineCount` y `STARSHIP_SHELL=pwsh` en PS >5.
- **Impacto en `.myshell`:** incorporar `[container]` y `[localip]`, y corregir el símbolo de `[nodejs]`.

### `v1.4.0` / `v1.4.1` / `v1.4.2` (2022-03-09 / 2022-03-10)
- **Novedades principales:**
  - **Breaking / cambio de default en `[localip]`:** pasa a `disabled = true` por defecto (debe habilitarse explícitamente con `disabled = false` y `ssh_only = true`).
  - `[kubernetes]`: agrega variables `$user` y `$cluster`.
  - `[aws]`: solo se muestra si hay credenciales configuradas.
  - `[git_status]`: opción para usar el `starship.exe` de Windows al renderizar dentro de WSL.
  - PowerShell: usa `$global:error[0]` para el último error.
- **Impacto en `.myshell`:** si activás `[localip]`, recordar `disabled = false` y `ssh_only = true`.

### `v1.5.4` (2022-03-24)
- **Novedades principales:**
  - Nuevos módulos: **`[buf]`** (Protobuf) y **`[haskell]`**.
  - `[aws]`: `profile_aliases` y soporte para credenciales SSO.
  - `[git_branch]`: opción `ignore_branches`.
  - `[nodejs]`: detecta archivos `.mts` y `.cts`.
  - `[status]`: funciona también cuando el exit status es `0` (`success_symbol`).
- **Impacto en `.myshell`:** ya usás `success_symbol = "✅"` en `[status]`. Podés sumar `[haskell]` y `[buf]` si los usás.

### `v1.6.0` / `v1.6.1` / `v1.6.2` / `v1.6.3` (2022-04-14 → 2022-04-26)
- **Novedades principales:**
  - Nuevos módulos: **`[c]`** y **`[spack]`**.
  - **JSON Schema oficial:** `starship print-config` / descarga de `config-schema.json` (`"$schema"`).
  - `[aws]`: opción `force_display` para forzar visualización.
  - `[username]`: detecta permisos de Administrador en Windows.
  - `[docker_context]`: ignora el contexto `"default"` (reduce ruido).
  - `[directory]`: `repo_root_style` funciona incluso con `truncation_length = 0`.
  - Bash: asegura `checkwinsize` para `$COLUMNS`.
- **Impacto en `.myshell`:** agregar `"$schema"` arriba de `starship.toml` y considerar `[c]` en `format`.

### `v1.7.0` / `v1.7.1` (2022-05-24)
- **Novedades principales:**
  - `[golang]`: detecta `go.work` (workspaces de Go).
  - `[hostname]`: agrega `ssh_symbol` para conexiones SSH.
  - `[package]`: extrae versión desde `pyproject.toml` (PEP 621).
  - `[rust]`: muestra el nombre del toolchain activo.
- **Impacto en `.myshell`:** podés personalizar `ssh_symbol` en `[hostname]` (por defecto `🌐` o `📡`).

### `v1.8.0` (2022-06-16)
- **Novedades principales:**
  - Nuevo módulo: **`[daml]`**.
  - `[kubernetes]`: soporta `user_aliases`.
  - Windows: instaladores `.msi` oficiales.
  - Fish: detección correcta de modo Vi.
- **Impacto en `.myshell`:** sin cambios obligatorios salvo que uses Daml o Kubernetes con `user_aliases`.

### `v1.9.0` / `v1.9.1` (2022-06-26 / 2022-06-27)
- **Novedades principales:**
  - Nuevo módulo: **`[raku]`**.
  - Release: publicación oficial en **Winget** (`winget`).
  - `[character]`: estandarización de nombres de configuración Vim.
- **Impacto en `.myshell`:** en Windows (`install.ps1`), Starship ya está disponible vía Winget además de Chocolatey.

### `v1.10.0` / `v1.10.1` / `v1.10.2` / `v1.10.3` (2022-08-14 → 2022-09-07)
- **Novedades principales:**
  - Nuevo módulo: **`[bun]`**.
  - Nuevo subcomando **`starship preset`** para explorar/aplicar presets integrados.
  - **Motor Git migrado de `libgit2` (`git2`) a `gitoxide` (`git-repository`)**: mayor velocidad y menos dependencias C.
  - Estilos nuevos: `blink`, `hidden` y `strikethrough`.
  - `detect_extensions` inverso: permite evitar que un módulo se active ante ciertas extensiones (`!ext`).
  - Transience habilitada en `cmd` y PowerShell.
  - `[status]`: opción `pipestatus_segment_format`.
  - `[package]`: versiones en workspaces de Cargo.
- **Impacto en `.myshell`:** agregar `[bun]` al `format`.

### `v1.11.0` (2022-10-14)
- **Novedades principales:**
  - **Paletas de colores definidas por el usuario (`palette` + `[palettes.<nombre>]`)**.
  - Nuevo módulo: **`[meson]`** (indicador de `devenv`).
  - **Schema estricto:** `deny unknown keys` en validación de schema (detecta errores de tipeo en `starship.toml`).
  - `[status]`: `pipestatus_separator`.
  - `[directory]`: optimización evitando resolver el repo Git si el formato de `[directory]` no lo usa.
- **Impacto en `.myshell`:** podés centralizar tus colores en `[palettes]` y validar el TOML con `"$schema"`.

### `v1.12.0` (2022-12-13)
- **Novedades principales:**
  - Nuevos módulos: **`[os]`** (reemplaza `STARSHIP_DISTRO` manual), **`[haxe]`**, **`[guix_shell]`** y **`[opa]`** (Open Policy Agent).
  - Presets nuevos: `no-nerd-font` y `no-empty-icons`.
  - `[directory]`: agrega `before_repo_root_style`.
  - `[git_commit]`: soporta lightweight tags.
  - `[package]`: lee versión de `gradle.properties`.
  - `[container]`: evita falsos positivos detectando WSL como `systemd-container`.
  - Config: propiedades no reconocidas dejan de provocar error fatal en runtime (avisan sin romper el prompt).
  - Nushell: habilita `right_format`.
- **Impacto en `.myshell`:** **oportunidad clave** de migrar el bloque `STARSHIP_DISTRO` de [.zshrc](file:///home/franco/.myshell/zsh/.zshrc#L211-L234) y [Microsoft.PowerShell_profile.ps1](file:///home/franco/.myshell/powershell/Microsoft.PowerShell_profile.ps1#L1) al módulo nativo `[os]`.

### `v1.13.0` / `v1.13.1` (2023-02-24 / 2023-02-26)
- **Novedades principales:**
  - **Perfiles (`--profile <nombre>` y `[profiles.<nombre>]`):** permite tener prompts alternativos (ej. `transient`, `minimal`).
  - Nuevos módulos: **`[gradle]`**, **`[fennel]`**, **`[fossil_branch]`**, **`[pijul_channel]`**.
  - `[env_var]`: soporte explícito de `env_var.<VAR>` en `format` (ej. `$env_var.STARSHIP_DISTRO` o `$env_var.FREE_SPACE_GREEN` por separado en lugar de `$env_var` genérico).
  - `[container]`: reduce confusión entre Docker, Podman y systemd.
  - `[java]`: soporte de `.sdkmanrc`.
  - `[nix_shell]`: soporte para el nuevo comando `nix shell`.
- **Impacto en `.myshell`:** agregar `[gradle]` si trabajás con Java/Kotlin/Android. También podés referenciar `$env_var.FREE_SPACE_GREEN` explícitamente si querés ordenar su posición exacta.

### `v1.14.0` / `v1.14.1` / `v1.14.2` (2023-04-10 → 2023-04-12)
- **Novedades principales:**
  - `[aws]`: soporte de `source_profile` y `AWS_CREDENTIAL_EXPIRATION`.
  - `[custom]`: opción para verificar si `$PWD` está dentro de un repositorio (`use_stdin`/repo check).
  - `[fossil_branch]`: detección en subdirectorios.
- **Impacto en `.myshell`:** útil si usás módulos `[custom]`.

### `v1.15.0` (2023-06-06) — *Migración a Nerd Fonts v3.0*
- **Novedades principales:**
  - **Actualización oficial de símbolos por defecto y presets a Nerd Fonts v3.0** (varios codepoints de v2 quedaron rotos o cambiaron de posición).
  - Nuevo módulo: **`[solidity]`**.
  - `[git_status]`: agrega estado `typechange`.
  - `[git_metrics]`: opción `ignore_submodules`.
  - `[golang]`: variable `$mod_version`.
  - `[nodejs]`: variable `$expected_version` (desde `.nvmrc`, `package.json`, etc.).
  - `[aws]`: soporte de AWS SSO con refresh automático.
  - `[azure]`: `subscription_aliases`.
  - `[gcloud]`: opción `detect_env_vars`.
- **Impacto en `.myshell`:** **crítico para Nerd Fonts v3** (`[nodejs] symbol = ""` y revisión de símbolos PUA en `starship.toml`).

### `v1.16.0` (2023-07-30)
- **Novedades principales:**
  - PowerShell: soporte para indicador de modo Vi (`vim_symbol` en `[character]`).
  - `[shlvl]`: opción `repeat_offset` para el símbolo repetido.
  - `[git_status]`: consulta `stash` usando `gitoxide` (más rápido).
  - `rprompt`: excluye módulos de `lprompt` de `$all` en `right_format`.
- **Impacto en `.myshell`:** mejora directa en PowerShell y velocidad de Git.

### `v1.17.0` / `v1.17.1` (2023-12-28 / 2024-01-02)
- **Novedades principales:**
  - Nuevos módulos: **`[direnv]`**, **`[typst]`**, **`[fossil_metrics]`**.
  - `scan`: opción `follow_symlinks = false` en configuración global para evitar escaneos lentos o bucles en symlinks.
  - `[hostname]`: opción `detect_env_vars`.
  - `[kubernetes]`: estilos condicionales según el contexto activo (`context_aliases` / styles por contexto).
  - `[shell]`: distingue entre `pwsh` (PowerShell 7+) y `powershell` (Windows PowerShell 5).
  - `[status]`: más significados de códigos de salida desde `libc`.
  - Zsh: optimización en `starship init zsh` (elimina indirección innecesaria).
- **Impacto en `.myshell`:** sumar `[direnv]` y `[typst]`, y evaluar `follow_symlinks = false` en VPS con enlaces simbólicos complejos.

### `v1.18.0` / `v1.18.1` / `v1.18.2` (2024-03-21 → 2024-03-29)
- **Novedades principales:**
  - Nuevo módulo: **`[quarto]`**.
  - **Bash:** soporte inicial de `right_format` y transience, y uso de `PS0` para `preexec`.
  - `[os]`: nuevos símbolos de distros/SO.
  - `[direnv]`: lee estado JSON en `direnv >= 2.33.0`.
  - `[ruby]`: agrega variable `$gemset`.
  - `[username]`: agrega `detect_env_vars`.
  - Script de instalación oficial de Starship agrega opción `--version` (`-V`).
- **Impacto en `.myshell`:** más cobertura de iconos en `[os]`.

### `v1.19.0` (2024-05-15)
- **Novedades principales:**
  - Nuevos módulos: **`[gleam]`**, **`[nats]`** y **`[odin]`**.
  - `[container]`: muestra el nombre del contenedor si está disponible.
  - `[username]`: soporta `aliases`.
  - `[kubernetes]`: agrega `detect_env_vars`.
  - `[bun]`: cambia icono por defecto.
- **Impacto en `.myshell`:** `[container]` ahora es aún más útil en servidores con varios contenedores.

### `v1.20.0` / `v1.20.1` (2024-07-26)
- **Novedades principales:**
  - **Colores dinámicos `prev_fg` y `prev_bg`:** permiten encadenar segmentos estilo Powerline heredando el color anterior sin repetir códigos de color.
  - `[gcloud]`: se desactiva automáticamente si no hay configuración activa.
  - `[dotnet]`: corrige `v` duplicada en la versión.
  - `[kubernetes]`: mejora de rendimiento al leer `kubeconfig`.
- **Impacto en `.myshell`:** útil si alguna vez armás un estilo Powerline con `prev_bg`/`prev_fg`.

### `v1.21.0` / `v1.21.1` (2024-10-17 / 2024-10-18)
- **Novedades principales:**
  - Nuevo módulo: **`[mojo]`**.
  - `[hostname]`: opción `aliases` para reemplazar hostnames largos por alias legibles.
  - `[python]`: opción `detect_env_vars` y detección de `pixi` e `.ipynb`.
  - `[deno]`: agrega `deno.lock` a `detect_files`.
  - `[docker_context]`: ignora `"desktop-linux"` (Docker Desktop).
  - Windows: binarios firmados (codesign).
- **Impacto en `.myshell`:** `hostname.aliases` es muy práctico si tus VPS tienen hostnames largos tipo `ip-172-31-...` o FQDNs extensos.

### `v1.22.0` / `v1.22.1` (2025-01-11)
- **Novedades principales:**
  - `[status]`: agrega `success_style` y `failure_style`.
  - `[battery]`: usa el *best match* en `battery.display` en lugar del primer umbral que coincida (corrige orden de umbrales).
  - `[bun]`: detecta el nuevo lockfile en texto `bun.lock`.
  - `[direnv]`: permite detectar variables de entorno.
  - `[shlvl]`: opción explícita para manejar variaciones de `$SHLVL` en Bash.
- **Impacto en `.myshell`:** en tu `starship.toml` ya usás `[[battery.display]]` con `20`, `40`, `100` — con `1.22+` la selección de umbral es más consistente.

### `v1.23.0` (2025-04-27)
- **Novedades principales:**
  - Nuevos módulos: **`[mise]`**, **`[pixi]`**, **`[cpp]`** (`c++`) y **`[netns]`** (network namespace en Linux).
  - `[nodejs]`: se desactiva automáticamente si detecta archivos de proyecto Bun.
  - `[python]`: `python_binary` acepta argumentos en configuración (ej. `["python", "-V"]`).
  - `[package]`: soporte para paquetes JSR (`jsr.json`).
  - Rendimiento: `git_status` y `git_metrics` migrados completamente a `gitoxide` (`gix`).
- **Impacto en `.myshell`:** agregar `[mise]`, `[pixi]`, `[cpp]` y opcionalmente `[netns]` (útil en networking Linux).

### `v1.24.0` / `v1.24.1` / `v1.24.2` (2025-10-25 → 2025-12-30) — *Versión instalada actualmente (`1.24.2`)*
- **Novedades principales:**
  - Nuevos módulos: **`[fortran]`**, **`[xmake]`** y **`[hg_state]`**.
  - `[container]`: detecta contenedores **Incus**.
  - `[git_branch]`: opción `ignore_bare_repo`.
  - `[aws]`: soporte de `$duration` para AWS SSO.
  - `[terraform]`: detecta versión de **OpenTofu**.
  - `[docker_context]`: detecta `compose.yml` y `compose.yaml`.
  - Rendimiento: paralelización de submódulos `env_var` y `custom`, y mejora de `git_status` cuando `core.fsmonitor` está activo.
  - `1.24.1`: mejora el mensaje de warning de `scan_timeout` (el que viste al entrar por SSH).
- **Impacto en `.myshell`:** `scan_timeout = 200` ya está resuelto. La paralelización de `env_var`/`custom` hace que agregar `[custom.cpu_temp]` prácticamente no agregue latencia.

### `v1.25.0` / `v1.25.1` (2026-04-18 / 2026-04-30)
- **Novedades principales:**
  - Nuevos módulos: **`[maven]`** y **`[vcs]`** (módulo unificado de control de versiones).
  - Nuevo subcomando **`starship statusline`** (para integrar barra de estado en Claude Code).
  - `[python]`: opción para reemplazar nombres genéricos de venv (`.venv`/`venv`) por el nombre del directorio padre.
  - `[git_status]`: variables separadas para cambios en *worktree* e *index*.
  - `[directory]`: soporte de expresiones regulares en `substitutions`.
  - `[env_var]`: incluye `$symbol` en el formato por defecto.
  - `1.25.1`: alinea el schema de `python_binary` con soporte de argumentos.
- **Impacto en `.myshell`:** `python` mostrando el nombre del proyecto en lugar de `(.venv)` mejora mucho la legibilidad.

### `v1.26.0` (2026-06-28)
- **Novedades principales:**
  - `[git]`: soporte para repositorios Git con **SHA-256**.
  - `[git_state]`: muestra progreso de `git am`.
  - `[nix_shell]`: variable `$level` para mostrar profundidad de shells Nix anidados.
  - `[pixi]`: expone `$PIXI_PROJECT_NAME`.
  - `[time]`: migración al crate `jiff` para manejo de zonas horarias más rápido y robusto.
  - `[nodejs]`: evita dispararse en archivos de Deno.
- **Impacto en `.myshell`:** mejor precisión en `[time]` y menos falsos positivos en `[nodejs]`.

### `v1.27.0` (2026-10-17) — *Última release estable*
- **Novedades principales:**
  - Nuevos módulos de **Jujutsu (`jj`)**: **`[jj_bookmark]`**, **`[jj_change]`**, **`[jj_metrics]`**, **`[jj_status]`**, además de soporte `jj` en **`[vcs]`**.
  - **Bash:** soporte de `right_format` en Bash vía Flyline.
  - `[claude_model]`: variable `effort` para statusline.
  - `[git_branch]`: opción `ignore_remotes`.
  - `[terraform]`: detecta archivos `.tofu` de OpenTofu.
  - `[package]`: detecta versión Zig desde `build.zig.zon`.
  - **Seguridad y estabilidad críticos:**
    - Evita ejecución de comandos git sensibles en repositorios no confiables (`db847dd`).
    - Evita lecturas ilimitadas de archivos (`187e183`).
    - `[sudo]`: deja de ensuciar `journalctl` / logs del sistema cuando falla la verificación de credenciales.
    - `[hostname]`: verifica `SSH_CLIENT` y `SSH_TTY` además de `SSH_CONNECTION`.
- **Impacto en `.myshell`:** al correr `ushell`/`pshell`, `starship` se actualizará a `v1.27.0` (corrigiendo también los logs de `[sudo]` en `journalctl`).

---

## 3. Inventario de Módulos Faltantes en `format`

En [starship.toml#L10-L12](file:///home/franco/.myshell/starship/starship.toml#L10-L12), tu `format` incluye actualmente **49** módulos explícitos. De los **~98** módulos disponibles entre `v1.24` y `v1.27`, faltan los siguientes:

| Categoría | Módulos faltantes | Recomendación para `.myshell` |
| :--- | :--- | :--- |
| **Sistema / Red / Contenedores** | `os`, `container`, `localip`, `netns`, `fill`, `line_break` | **Sí:** `os`, `container`, `localip` (`ssh_only = true`). Opcional: `netns`. |
| **Entornos / Cloud / Config** | `azure`, `direnv`, `mise`, `guix_shell`, `opa`, `custom.*` | **Sí:** `direnv`, `mise`, `azure`, `custom.cpu_temp`. |
| **Lenguajes populares** | `c`, `cpp`, `bun`, `gradle`, `maven`, `pixi`, `typst`, `solidity`, `fortran`, `quarto`, `mojo` | **Sí:** `c`, `cpp`, `bun`, `gradle`, `maven`, `pixi`, `typst`. |
| **Otros lenguajes / VCS** | `buf`, `daml`, `fennel`, `gleam`, `haskell`, `haxe`, `meson`, `nats`, `odin`, `raku`, `spack`, `xmake`, `fossil_branch`, `fossil_metrics`, `hg_state`, `pijul_channel`, `vcs`, `jj_*`, `claude_model` | Agregar solo si usás alguno de esos ecosistemas (p. ej. `jj_*` si usás Jujutsu). |

---

## 4. Bloques de Código Listos para Aplicar

### 4.1 Bloque P0 + P1 para [starship.toml](file:///home/franco/.myshell/starship/starship.toml)

```toml
"$schema" = 'https://starship.rs/config-schema.json'

add_newline = true
command_timeout = 2000
scan_timeout = 200
follow_symlinks = false

format = """[╭┤](bold dimmed green) $os$container$env_var$memory_usage$battery$username$hostname$localip
[│](bold dimmed green)$time$shlvl$singularity$kubernetes$vcsh$git_branch$git_commit$git_state$git_metrics$git_status$hg_branch$docker_context$package$c$cpp$cmake$cobol$dart$deno$dotnet$elixir$elm$erlang$golang$gradle$maven$helm$java$julia$kotlin$lua$nim$nodejs$bun$ocaml$perl$php$pulumi$purescript$python$pixi$rlang$red$ruby$rust$scala$swift$terraform$typst$vlang$vagrant$zig$nix_shell$conda$mise$direnv$aws$gcloud$openstack$azure$crystal$custom$sudo$cmd_duration$jobs$directory
[╰─](bold dimmed green)$status$character"""
```

Ajustes y módulos nuevos a agregar en `starship.toml`:

```toml
[os]
disabled = false
format = "[$symbol](bold white)"

[os.symbols]
Ubuntu = ""
Debian = ""
Arch = ""
Fedora = ""
Alpine = ""
Windows = ""
Macos = ""
Linux = ""

[container]
disabled = false
format = " [$symbol \\[$name\\]]($style)"

[localip]
ssh_only = true
disabled = false
format = " [🌐$localipv4](bold cyan)"

[direnv]
disabled = false

[python]
format = ' via [${symbol}${pyenv_prefix}(${version} )(\($virtualenv\))]($style)'
python_binary = ["python3", "python"]
symbol = "🐍"

[nodejs]
format = " via [$symbol$version]($style)"
disabled = false
symbol = ""

[bun]
format = " via [$symbol($version)]($style)"
symbol = "🍞"

[c]
format = " via [$symbol($version(-$name))]($style)"
symbol = " "

[cpp]
disabled = false
format = " via [$symbol($version(-$name))]($style)"
symbol = " "

[mise]
disabled = false
```

### 4.2 Opcional P2 — `right_format`, `palettes` y `[custom.cpu_temp]`

```toml
# Prompt derecho opcional (descomentar y quitar $time/$cmd_duration de `format` si lo movés aquí)
# right_format = """$cmd_duration$time"""

# Ejemplo de alerta de temperatura de CPU (portado de .p10k.zsh)
[custom.cpu_temp]
command = """
t=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
c=$((t / 1000))
if [ "$c" -ge 80 ]; then echo "🔥${c}°C"; elif [ "$c" -ge 60 ]; then echo "🌡${c}°C"; fi
"""
when = "test -r /sys/class/thermal/thermal_zone0/temp"
os = "linux"
format = " [$output](bold red)"
```

### 4.3 Limpieza en [.zshrc](file:///home/franco/.myshell/zsh/.zshrc) y [Microsoft.PowerShell_profile.ps1](file:///home/franco/.myshell/powershell/Microsoft.PowerShell_profile.ps1) (si activás `[os]`)

- En `.zshrc`: podés eliminar el bloque `case "$_distro"` (líneas 195–239) y `export STARSHIP_DISTRO="$ICON"`.
- En `Microsoft.PowerShell_profile.ps1`: podés eliminar `$env:STARSHIP_DISTRO = "";`.
- En `starship.toml`: quitar `[env_var.STARSHIP_DISTRO]` (el bloque `[os]` lo reemplaza de forma nativa en Linux, macOS y Windows).
