-- coc-settings.json is static JSON — it can't do "find gopls wherever this
-- machine happens to have it installed". This computes the OS-dependent bits
-- (LSP binary paths, JDK home) at startup by resolving them through $PATH /
-- the OS's own tools, and injects them via g:coc_user_config, which coc.nvim
-- merges on top of coc-settings.json. That's what makes the same config work
-- on macOS, Linux and Windows without editing paths per machine.
local user_config = {}

local function exepath(name)
  local path = vim.fn.exepath(name)
  return path ~= '' and path or nil
end

-- go.goplsPath / kotlin.languageServer.path: point coc-go/coc-kotlin at an
-- already-installed binary when there is one, instead of letting them
-- silently download and manage their own private copy on first use.
local gopls = exepath('gopls')
if gopls then
  user_config['go.goplsPath'] = gopls
end

local kotlin_ls = exepath('kotlin-language-server')
if kotlin_ls then
  user_config['kotlin.languageServer.path'] = kotlin_ls
end

-- java.jdt.ls.java.home: JDT-LS (coc-java) needs a JDK 17+ to run itself,
-- regardless of what a given project targets. $JAVA_HOME is the portable
-- source of truth if set; macOS additionally has /usr/libexec/java_home,
-- which correctly resolves Homebrew's nested `libexec/openjdk.jdk/Contents/
-- Home` layout (naively deriving it from the `java` binary's own path does
-- not, on macOS). Elsewhere, `<JAVA_HOME>/bin/java(.exe)` is flat enough
-- that going up two directories from the resolved binary works fine.
--
-- /usr/libexec/java_home spawns a real subprocess (~20ms) and this file
-- must run before lazy.setup(), i.e. on every single startup — so the
-- result is cached to disk and only re-detected if the cached path stops
-- existing (e.g. after a JDK upgrade moves it).
local cache_file = vim.fn.stdpath('cache') .. '/coc_portable_java_home.txt'

local function cached_java_home()
  if vim.fn.filereadable(cache_file) == 1 then
    local cached = vim.fn.readfile(cache_file, '', 1)[1]
    if cached and cached ~= '' and vim.fn.isdirectory(cached) == 1 then
      return cached
    end
  end
  return nil
end

local function detect_java_home()
  local java_home = vim.fn.getenv('JAVA_HOME')
  if java_home ~= vim.NIL and java_home ~= '' then
    return java_home
  end

  local cached = cached_java_home()
  if cached then
    return cached
  end

  local function detected()
    if vim.fn.has('mac') == 1 and vim.fn.executable('/usr/libexec/java_home') == 1 then
      local result = vim.fn.system('/usr/libexec/java_home'):gsub('%s+$', '')
      if vim.v.shell_error == 0 and result ~= '' then
        return result
      end
    end

    local java_bin = exepath('java')
    if java_bin then
      local home = vim.fn.fnamemodify(java_bin, ':h:h')
      if vim.fn.isdirectory(home) == 1 then
        return home
      end
    end

    return nil
  end

  local home = detected()
  if home then
    vim.fn.writefile({ home }, cache_file)
  end
  return home
end

local java_home = detect_java_home()
if java_home then
  user_config['java.jdt.ls.java.home'] = java_home
  user_config['java.configuration.runtimes'] = {
    { name = 'JavaSE-21', path = java_home, default = true },
  }
end

-- python.analysis.extraPaths: Django no trae tipos, así que Pyright los deduce
-- de su código y da falsos positivos (p. ej. `default=0` en un Field: "not
-- assignable to type[NOT_PROVIDED]"). Esta carpeta global tiene django-stubs
-- para todos los proyectos. Si falta (instalación nueva), se instala sola en
-- segundo plano con uv (o pip) y se reinicia Pyright al terminar. Para
-- actualizarla: borrar la carpeta y abrir Neovim, o a mano:
--   uv pip install --target ~/.local/share/nvim/python-stubs --no-deps --upgrade django-stubs django-stubs-ext
-- --no-deps: sin él se instalaría Django ahí y taparía el del proyecto.
-- Se instala en <carpeta>.tmp y se renombra al final, así una instalación
-- cortada a medias no deja la carpeta "existente" pero incompleta.
local python_stubs = vim.fn.stdpath('data') .. '/python-stubs'
user_config['python.analysis.extraPaths'] = { python_stubs }

local function install_python_stubs()
  local tmp = python_stubs .. '.tmp'
  local packages = { 'django-stubs', 'django-stubs-ext' }
  local cmd
  if exepath('uv') then
    cmd = { 'uv', 'pip', 'install', '--quiet', '--no-deps', '--target', tmp }
  else
    local python = exepath('python3') or exepath('python')
    if not python then
      return
    end
    cmd = { python, '-m', 'pip', 'install', '--quiet', '--no-deps', '--target', tmp }
  end
  vim.list_extend(cmd, packages)

  vim.fn.delete(tmp, 'rf')
  vim.system(cmd, { text = true }, vim.schedule_wrap(function(result)
    if result.code ~= 0 or vim.fn.rename(tmp, python_stubs) ~= 0 then
      vim.fn.delete(tmp, 'rf')
      vim.notify('No se pudo instalar django-stubs:\n' .. (result.stderr or ''), vim.log.levels.WARN)
      return
    end
    vim.notify('django-stubs instalado para Pyright')
    if vim.g.coc_service_initialized == 1 then
      pcall(vim.cmd, 'silent! CocCommand pyright.restartserver')
    end
  end))
end

-- Un .tmp reciente = otra instancia de Neovim instalando ahora mismo; uno de
-- más de 10 min = instalación cortada, se reintenta.
local function install_in_progress()
  local stat = (vim.uv or vim.loop).fs_stat(python_stubs .. '.tmp')
  return stat ~= nil and os.time() - stat.mtime.sec < 600
end

if vim.fn.isdirectory(python_stubs) == 0 and not install_in_progress() then
  install_python_stubs()
end

if next(user_config) ~= nil then
  vim.g.coc_user_config = vim.tbl_deep_extend('force', vim.g.coc_user_config or {}, user_config)
end
