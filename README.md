# Mi configuración de Neovim

Config personal de Neovim armada sobre [lazy.nvim](https://github.com/folke/lazy.nvim)
(gestor de plugins) y [coc.nvim](https://github.com/neoclide/coc.nvim) (LSP,
autocompletado, formateo, snippets). Funciona en macOS, Linux y Windows.

## Instalación

### Requisitos

Lo que necesita la config, en cualquier sistema operativo. Los scripts de
macOS y Windows instalan casi todo esto solos; en Linux se instala a mano
(ver abajo).

| Herramienta | Para qué | Versión mínima |
|---|---|---|
| Neovim | El editor | **0.12** (lo exige nvim-treesitter) |
| git, curl, tar | Clonar el repo, lazy.nvim y los parsers | — |
| Compilador C (clang/gcc/MSVC) y `make` | Compilar parsers de treesitter, fzf y vim-hexokinase | — |
| `tree-sitter` CLI | Instalar los parsers de treesitter (resaltado) | **0.26.1**, del gestor de paquetes, no de npm |
| Node.js + yarn | coc.nvim (autocompletado y LSP) | **Node 24.12** |
| Python 3 + pip | coc-pyright, pynvim | — |
| ripgrep, fzf, the_silver_searcher (`ag`) | Buscar archivos y texto (`Ctrl+K`, `Ctrl+J`) | — |
| watchman | Que los LSP vean archivos nuevos sin `:CocRestart` | — |
| uv (opcional) | Instalar `django-stubs` para Pyright (si falta, usa pip) | — |
| Nerd Font (FiraCode Nerd Font) | Iconos del árbol, bufferline y lualine | — |

Por lenguaje (solo si lo usás): Go (`go`, `gopls`), Java (JDK 17+; 21
recomendado), Kotlin (`kotlinc`, `kotlin-language-server`), `black` para
formatear Python. C/C++ no necesita nada: `coc-clangd` descarga su propio
`clangd`.

### macOS (script, probado de punta a punta)

1. Abrí la Terminal y corré:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/sergionvte/nvim-config/main/scripts/setup-macos.sh | bash
   ```

   O, si preferís revisar el script antes de correrlo:

   ```bash
   git clone https://github.com/sergionvte/nvim-config.git ~/.config/nvim
   bash ~/.config/nvim/scripts/setup-macos.sh
   ```

2. Si te pide instalar las **Xcode Command Line Tools**, aceptá en la
   ventana que aparece y, cuando termine, volvé a correr el paso 1.
3. Si al final avisa que `openjdk@21` no está en tu `PATH`, agregá a tu
   `~/.zshrc` la línea que te muestra y abrí una terminal nueva.
4. En tu terminal (Terminal, iTerm2, Ghostty…), elegí **FiraCode Nerd Font**
   como fuente.
5. Seguí con [Después de instalar](#después-de-instalar).

El script se puede correr de nuevo sin problema: todos los pasos son
idempotentes.

### Windows (script, sin probar en una máquina real)

1. Instalá **App Installer** desde la Microsoft Store si `winget` no existe
   en tu PowerShell.
2. Abrí PowerShell y corré:

   ```powershell
   git clone https://github.com/sergionvte/nvim-config.git "$env:LOCALAPPDATA\nvim"
   & "$env:LOCALAPPDATA\nvim\scripts\setup-windows.ps1"
   ```

   Si `git` todavía no está instalado, instalalo primero con
   `winget install --id Git.Git -e` y abrí una PowerShell nueva.
   Si PowerShell no deja ejecutar el script, permitilo para tu usuario con
   `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`.
3. Cerrá y abrí una terminal nueva para que se actualice el `PATH`, y volvé
   a correr el script si algo falló la primera vez.
4. El script **no** instala estas herramientas; instalalas a mano:
   - **`tree-sitter` CLI** (0.26.1+): descargá el binario de Windows desde
     las [releases de tree-sitter](https://github.com/tree-sitter/tree-sitter/releases)
     y dejalo en una carpeta del `PATH`.
   - **Compilador C**: las *Build Tools for Visual Studio* con "Desktop
     development with C++", o `zig`/`gcc` en el `PATH`.
   - **yarn**: `npm install -g yarn`.
   - **uv** (opcional): ver [docs.astral.sh/uv](https://docs.astral.sh/uv/getting-started/installation/).
   - **vim-hexokinase** necesita un binario precompilado en Windows (ver
     `:h hexokinase-installation`).
   - **watchman** no se instala en Windows: cuando crees un archivo nuevo y
     Pyright no lo encuentre, corré `:CocRestart`.
5. En Windows Terminal, elegí **FiraCode Nerd Font** como fuente del perfil.
6. Seguí con [Después de instalar](#después-de-instalar).

### Linux (manual)

No hay script para Linux; estos son los pasos equivalentes.

1. **Neovim 0.12 o superior.** Los repositorios de muchas distros traen una
   versión más vieja (comprobalo con `nvim --version`). Si es así, usá la
   versión oficial:

   ```bash
   # x86_64 (en ARM: nvim-linux-arm64.tar.gz)
   curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
   sudo rm -rf /opt/nvim-linux-x86_64
   sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
   echo 'export PATH="/opt/nvim-linux-x86_64/bin:$PATH"' >> ~/.bashrc   # o ~/.zshrc
   ```

2. **Herramientas base**, según tu distro:

   ```bash
   # Debian / Ubuntu
   sudo apt install git curl tar build-essential python3 python3-pip python3-venv \
     ripgrep fzf silversearcher-ag watchman xclip unzip

   # Fedora
   sudo dnf install git curl tar gcc make python3 python3-pip \
     ripgrep fzf the_silver_searcher xclip unzip

   # Arch
   sudo pacman -S git curl tar base-devel python python-pip \
     ripgrep fzf the_silver_searcher xclip unzip tree-sitter-cli
   ```

   En Wayland, cambiá `xclip` por `wl-clipboard` (lo usa el portapapeles
   del sistema, `clipboard=unnamedplus`).

   `watchman` puede no estar en los repositorios oficiales de Fedora o Arch:
   buscá el paquete en tu distro o usá el binario de las
   [releases de watchman](https://github.com/facebook/watchman/releases).
   Sin él la config funciona igual; solo vas a necesitar `:CocRestart`
   después de crear archivos nuevos.

3. **`tree-sitter` CLI 0.26.1+** (en Arch ya quedó instalado en el paso 2).
   Si tu gestor de paquetes no lo tiene o trae una versión más vieja,
   descargá el binario de Linux desde las
   [releases de tree-sitter](https://github.com/tree-sitter/tree-sitter/releases)
   y copialo a `~/.local/bin` (que tiene que estar en tu `PATH`). No uses la
   versión de npm.

4. **Node.js 24.12 o superior y yarn.** Las versiones de apt/dnf suelen
   quedarse cortas; lo más simple es [nvm](https://github.com/nvm-sh/nvm):

   ```bash
   nvm install --lts
   npm install -g yarn
   ```

5. **uv** (opcional, para los tipos de Django):

   ```bash
   curl -LsSf https://astral.sh/uv/install.sh | sh
   ```

6. **Lenguajes que uses** (opcional): Go (`go` + `gopls`), un JDK 17+,
   Kotlin (`kotlinc` + `kotlin-language-server`) y `black` para Python.
   Sin Go, `vim-hexokinase` no se compila y no vas a ver los colores en el
   código; el resto funciona igual.

7. **pynvim** (host de Python para Neovim):

   ```bash
   python3 -m pip install --user pynvim
   ```

   Si tu distro bloquea `pip install --user` ("externally-managed-environment"),
   instalalo con el paquete del sistema (`python3-pynvim` en Debian/Ubuntu,
   `python3-neovim` en Fedora, `python-pynvim` en Arch).

8. **Esta config y los plugins:**

   ```bash
   git clone https://github.com/sergionvte/nvim-config.git ~/.config/nvim
   nvim --headless "+Lazy! sync" +qall
   ```

9. **Fuente:** instalá FiraCode Nerd Font desde
   [nerdfonts.com](https://www.nerdfonts.com/font-downloads), copiá los
   `.ttf` a `~/.local/share/fonts`, corré `fc-cache -f` y elegila en tu
   terminal.
10. Seguí con [Después de instalar](#después-de-instalar).

### Después de instalar

1. Abrí Neovim. La primera vez tarda un poco más: lazy.nvim termina de
   instalar plugins, coc instala sus extensiones y en segundo plano se
   instalan los tipos de Django (aparece "django-stubs instalado para
   Pyright").
2. Corré `:CheckTools`. Te dice, lenguaje por lenguaje, si falta algún
   compilador, LSP o formateador (y si falta watchman). Si está todo
   instalado, solo te confirma que no falta nada.
3. Si algo no anda, revisá:
   - `:Lazy` — plugins instalados o con errores.
   - `:CocList extensions` — extensiones de coc.
   - `:checkhealth` — diagnóstico general de Neovim (portapapeles, Python,
     Node, treesitter).

Además, si abrís un archivo de un lenguaje al que le falta algo, te avisa
una sola vez (no en cada archivo).

Para actualizar la config en una máquina que ya la tiene:

```bash
cd ~/.config/nvim && git pull     # en Windows: cd $env:LOCALAPPDATA\nvim
nvim --headless "+Lazy! restore" +qall
```

`Lazy! restore` deja los plugins en las versiones de `lazy-lock.json`.

## Estructura de archivos

```
init.lua                    Punto de entrada. Bootstrap de lazy.nvim, config
                             de plugins que deben leerse ANTES de que carguen
                             (ver "Un gotcha recurrente" abajo), y el orden en
                             que se cargan editor.vim/plugins.vim/lua/*.
editor.vim                   Opciones y atajos "core", no ligados a un plugin
                             específico (movimiento, edición, indentación).
plugins.vim                   Config en VimScript de los plugins que no tienen
                             su propio módulo en lua/plugins/.
coc-settings.json            Config de coc.nvim (LSP, formateo, diagnósticos).
lua/plugins/spec.lua          La lista de plugins que instala lazy.nvim.
lua/plugins/<nombre>.lua      Config en Lua de un plugin puntual.
lua/config/<nombre>.lua       Utilidades propias, sin plugin externo detrás
                             (autoguardado, chequeo de herramientas, correr
                             el archivo actual, rutas portables para coc).
UltiSnips/*.snippets          Snippets propios (formato UltiSnips), además de
                             los que ya trae honza/vim-snippets.
scripts/                     Scripts para preparar una máquina nueva.
graphify-out/, .opencode/     Metadata de herramientas de IA (no versionada,
                             ver .gitignore) — no forman parte de la config.
```

## Lenguajes soportados

| Lenguaje         | Resaltado (treesitter) | LSP (coc)                          | Formateo              | Ejecutar (Ctrl+Enter) |
|------------------|:----------------------:|-------------------------------------|------------------------|:---------------------:|
| Python           | ✓                       | coc-pyright                         | black                  | `python3`/`python`    |
| JS/TS/JSX/TSX    | ✓                       | coc-tsserver, coc-eslint, coc-tailwindcss | prettier, eslint | `node`                |
| Java             | ✓                       | coc-java (Eclipse JDT)               | integrado              | `java`                |
| Go               | ✓                       | coc-go (gopls)                       | integrado (gopls)      | `go run`              |
| Kotlin           | ✓                       | coc-kotlin (kotlin-language-server)  | integrado              | `kotlinc` + `java -jar`|
| C/C++            | —                       | coc-clangd                          | integrado (clangd)     | —                      |
| HTML/CSS/JSON    | ✓                       | coc-html, coc-css, coc-json          | prettier               | —                      |

`coc-clangd` descarga su propio `clangd` la primera vez que hace falta (o usa
el del sistema, p. ej. el de Xcode Command Line Tools en macOS) — no hace
falta instalar nada aparte para C/C++.

Para Python/Django, `lua/config/coc_portable.lua` instala `django-stubs` (los
tipos de Django) en `~/.local/share/nvim/python-stubs` la primera vez que se
abre Neovim, con `uv` (o `pip` si no hay `uv`); sin ellos Pyright da falsos
positivos como `default=0` en un campo de modelo. Para actualizarlos, borrá
esa carpeta y volvé a abrir Neovim.

`watchman` (ver [Instalación](#instalación)) es lo que usa coc para
avisarle a los LSP de archivos nuevos: sin él, Pyright no resuelve un módulo
recién creado (`from app.forms import ...`) hasta `:CocRestart`.

## Atajos principales

Leader = `\`.

**Multicursor** (estilo VSCode, vía vim-visual-multi):
- `Alt+J` / `Alt+K` — agregar cursor en la línea de abajo/arriba
- `Alt+D` — agregar cursor en la siguiente coincidencia de la palabra/selección
- `c` (con cursores activos) — reemplazar el texto en todos a la vez
- `x`/`d` — borrar en todos a la vez
- `Ctrl+X` — saltar la coincidencia actual
- `Esc` — salir del modo multicursor

**Mover líneas/bloques**: `Alt+Shift+J` / `Alt+Shift+K` (abajo/arriba).

**Envolver selección** (vim-surround, sin pasar por `S`): en modo visual,
selecciona texto y escribe directo `"`, `'`, `(`, `)`, `{`, `}`, `[` o `]`.
Los de apertura agregan espacio interno (`( texto )`), los de cierre no
(`(texto)`).

**Archivo/buffers**:
- `Ctrl+N` / `Ctrl+B` — abrir/cerrar el árbol de archivos
- `Ctrl+K` — buscar archivos (fzf)
- `Ctrl+J` — buscar texto en el proyecto (Ag)
- `Enter` (en normal) — lista de buffers abiertos
- `Tab` / `Shift+Tab` — siguiente/anterior buffer
- `Ctrl+X` / `\x` — cerrar el buffer actual

**Comentarios**: `Ctrl+C` (normal o visual) — toggle de comentario.

**Git** (gitsigns.nvim — marca líneas agregadas/modificadas/borradas en el
margen contra HEAD):
- `]c` / `[c` — saltar al siguiente/anterior cambio
- `\gs` / `\gr` — stage / reset del hunk bajo el cursor
- `\gp` — preview del hunk
- `\gb` — mostrar/ocultar blame en línea

**Atajos disponibles** (`which-key.nvim`): dejá una tecla a medio camino
(leader, `g`, `]`, `[`, etc.) y aparece un popup con lo que sigue.

**Ejecutar el archivo actual**: `Ctrl+Enter` (corre y cierra el split al
salir) / `Ctrl+Alt+Enter` (deja el split abierto). Ver
[lua/config/run_file.lua](lua/config/run_file.lua).

**Capturas de código** (CodeSnap, estilo polacode): selecciona en visual y
`\cs` copia la imagen al portapapeles, `\cS` la guarda en
`~/Pictures/CodeSnap/`. Sin marca de agua, fondo transparente, con ligaduras
de FiraCode y la paleta de colores One Dark Pro.

**Formateo y autoguardado**:
- Guardar manualmente (`:w`) limpia espacios al final de línea y formatea
  con el LSP correspondiente.
- El autoguardado (2s de inactividad) es silencioso a propósito — guarda con
  `:noautocmd write`, sin tocar formato ni espacios, para no interrumpirte a
  mitad de una línea. Ver [lua/plugins/autosave.lua](lua/plugins/autosave.lua).
- `\f` — activar/desactivar el formateo al guardar.

**Otros**: `\\` recarga toda la config sin reiniciar Neovim · `\h` muestra/
oculta inlay hints · `Ctrl+F` (flash.nvim) salta a cualquier parte visible
de la pantalla escribiendo 1-2 letras.

## Apariencia

Tema **One Dark Pro** (`onedark.nvim`, estilo `darker`, fondo transparente).
Paréntesis/llaves/corchetes coloreados por nivel de anidación
(rainbow-delimiters.nvim, mismos colores de la paleta). Iconos vía
`nvim-web-devicons` — necesita una Nerd Font instalada en la terminal
(FiraCode Nerd Font en macOS, ver `scripts/setup-macos.sh`).

## Un gotcha recurrente: orden de carga

Varios plugins de VimScript (`vim-visual-multi`, `nerdcommenter`) leen su
configuración (`g:VM_maps`, `g:NERDCreateDefaultMappings`, etc.) **una sola
vez, al cargar**, no cada vez que Neovim arranca de nuevo esa variable.
`coc.nvim` (`g:coc_user_config`) también entra en esta categoría.

Si esa configuración vive en `editor.vim` o `plugins.vim` — que se cargan
recién *después* de `require('lazy').setup(...)` en `init.lua` — llega
demasiado tarde: el plugin ya leyó el valor por defecto y no vuelve a mirar
la variable después. El síntoma es sutil porque no tira error, simplemente
el plugin se comporta como si nunca hubieras puesto esa configuración.

**Regla práctica**: si agregás un plugin nuevo y necesitás configurarlo con
una variable global (`g:algo`) *antes* de que arranque, ponla en `init.lua`,
arriba de la llamada a `require('lazy').setup(...)`, no en `editor.vim` ni
`plugins.vim`. Si tenés dudas sobre si un plugin lee su config así, probá
cambiar el valor y confirmá con un test real (no alcanza con que no tire
error) — esto costó bastante tiempo de debugging más de una vez.

## Multiplataforma

Nada en esta config asume macOS: las rutas de LSPs (`gopls`,
`kotlin-language-server`, JDK) se resuelven vía `$PATH`/variables de entorno
en tiempo de arranque ([lua/config/coc_portable.lua](lua/config/coc_portable.lua)),
no están fijas a `/opt/homebrew/...`. Ídem para `python3` vs `python`, y las
rutas temporales (usa `stdpath('cache')`, no `/tmp`).
