" Configuración "core" del editor: opciones generales, atajos de movimiento
" y edición que no son específicos de ningún plugin. La config de cada
" plugin vive en su propio archivo:
"   - plugins.vim         -> plugins en VimScript
"   - lua/plugins/*.lua    -> plugins en Lua
"   - lua/config/*.lua     -> utilidades propias (sin plugin externo)
" Todo se carga desde init.lua. Ver el README.md en la raíz del repo para
" una explicación completa de la config y sus atajos.

" Define leader key
let mapleader = "\\"

" Buscar la palabra sobre la que esta el cursor
nnoremap /. :let @/=expand('<cword>')<CR>n

" Function to reload configuration
if !exists('*ReloadConfig')
  function! ReloadConfig()
    let l:config_dir = stdpath('config')
    execute 'source ' . l:config_dir . '/init.lua'
    execute 'source ' . l:config_dir . '/editor.vim'
    execute 'source ' . l:config_dir . '/plugins.vim'
  endfunction
endif

" Asignar <leader><leader> para recargar la configuración
nnoremap <leader><leader> :call ReloadConfig()<CR>

" Format on save toggle
let g:format_on_save = 1
command! ToggleFormat let g:format_on_save = !g:format_on_save | echo "Format on save: " . (g:format_on_save ? "Enabled" : "Disabled")
nnoremap <leader>f :ToggleFormat<CR>

" Editor settings
lua vim.opt.fillchars:append({ eob = " " })
set termguicolors
set numberwidth=1
set expandtab
set mouse=a
set ts=4
set shiftwidth=4
set softtabstop=4
set noshowmode
set clipboard=unnamedplus
set number relativenumber
set ignorecase smartcase
set hidden
set cursorline
set timeoutlen=300
set ttimeoutlen=10
set updatetime=100
set undofile

autocmd FileType python setlocal tabstop=4 shiftwidth=4
" neo-tree is excluded: its own FileType autocmd (lua/plugins/neo-tree.lua)
" turns number/relativenumber off for that buffer, and this BufEnter/
" FocusGained toggle would otherwise flip relativenumber back on every time
" the tree window gets focus.
autocmd BufEnter,FocusGained,InsertLeave * if &filetype !=# 'neo-tree' | set relativenumber | endif
autocmd BufLeave,FocusLost,InsertEnter * set norelativenumber
function! s:StripTrailingWhitespace()
  let l:view = winsaveview()
  keeppatterns %s/\s\+$//e
  call winrestview(l:view)
endfunction
autocmd BufWritePre * call s:StripTrailingWhitespace()

" Mappings
noremap <space> :
nnoremap w e
nnoremap e w
nmap <silent>// :nohlsearch<CR>
nmap ñ $
nmap Ñ 0
nmap J G
nmap K gg
nmap L $
nmap H 0
nmap ,, ciw
nmap .. #
nmap -- cs
nnoremap U <C-r>
vnoremap w e
vnoremap e w
vmap ñ $
vmap ' $
vmap L $
vmap H 0
vmap J G
vmap K gg

" coc.nvim carga en BufReadPre/BufNewFile (spec.lua) — esos eventos nunca
" disparan en un buffer nuevo sin nombre (`nvim` sin archivo), así que las
" funciones coc#... de abajo pueden no existir todavía. exists('*coc#...')
" solo no alcanza como guarda: para un plugin agregado al runtimepath
" *después* del arranque (como pasa acá, vía lazy.nvim), Neovim no siempre
" encuentra su autoload/coc.vim hasta que algo lo fuerza a re-buscar —
" comprobado: exists() daba 0 con coc.nvim ya cargado, y pasaba a 1 recién
" después de un `:runtime autoload/coc.vim` manual. NvimConfigCocFn hace ese
" refresh una sola vez si hace falta, así el resultado es confiable en vez
" de un falso negativo que apagaría estos atajos también con coc ya
" andando. Función GLOBAL a propósito, no `s:`/`<SID>`: cada `:source` de
" este archivo (p. ej. ReloadConfig, `\\`) le asigna un SID nuevo, y un
" mapping ya definido con el `<SID>` viejo queda apuntando a un script-id
" que ya no existe — confirmado en vivo: "E117: Unknown function:
" <SNR>74_CocFn" al aceptar un autocomplete después de recargar. Una
" función global no tiene ese problema.
function! NvimConfigCocFn(name) abort
  if exists('*' . a:name)
    return 1
  endif
  silent! execute 'runtime autoload/coc.vim'
  return exists('*' . a:name)
endfunction

" coc dibuja su propio popup: pumvisible() siempre da 0 con él, hay que usar
" coc#pum#visible(). coc reescribe solo los mapeos con pumvisible() al
" arrancar, pero NO al recargar este archivo (`\\`), y ahí Tab dejaba de
" aceptar. CocPum() evita el error si coc (lazy) aún no cargó.
function! CocPum() abort
  return exists('g:did_coc_loaded') && coc#pum#visible()
endfunction

" Usar Tab para aceptar sugerencia, Shift+Tab para navegar hacia atrás
inoremap <silent><expr> <TAB> CocPum() ? coc#_select_confirm() : "\<TAB>"
inoremap <silent><expr> <S-TAB> CocPum() ? coc#pum#prev(1) : "\<C-h>"

" Shift+Enter también acepta la sugerencia
inoremap <silent><expr> <S-CR> CocPum() ? coc#_select_confirm() : "\<CR>"

" Enter acepta si hay popup; si no, salto de línea normal
inoremap <silent><expr> <cr> CocPum() ? coc#pum#confirm() : "\<C-g>u\<CR>" . (NvimConfigCocFn('coc#on_enter') ? "\<c-r>=coc#on_enter()\<CR>" : "")

" Navegación entre buffers
nnoremap <silent><Tab> :BufferLineCycleNext<CR>
nnoremap <silent><S-Tab> :BufferLineCyclePrev<CR>
nnoremap <silent><leader>x :bdelete<CR>
nnoremap <silent><C-x> :bdelete<CR>

" Snippets
imap <C-l> <Plug>(coc-snippets-expand)
vmap <C-j> <Plug>(coc-snippets-select)
let g:coc_snippet_next = '<c-j>'
let g:coc_snippet_prev = '<c-k>'
imap <C-j> <Plug>(coc-snippets-expand-jump)


" Ejecutar el archivo actual con Ctrl+Enter / Ctrl+Alt+Enter: ver
" lua/config/run_file.lua (portable entre Python3/Python y sin rutas /tmp
" fijas, para que funcione igual en Windows/Linux/macOS).

" Mover línea (normal) o bloque seleccionado (visual) hacia arriba/abajo con
" alt+shift+j/k. == / gv=gv reindenta después de mover.
nnoremap <silent> <M-J> :m .+1<CR>==
nnoremap <silent> <M-K> :m .-2<CR>==
xnoremap <silent> <M-J> :m '>+1<CR>gv=gv
xnoremap <silent> <M-K> :m '<-2<CR>gv=gv

" Borrar palabra hacia atras
imap <A-BS> <C-w>
imap <Esc><BS> <C-w>

" CoC
nmap <leader>h :CocCommand document.toggleInlayHint<CR>

" Alt+i: mostrar info (hover, vía LSP) del símbolo bajo el cursor — K queda
" libre porque ya está remapeado a `gg` más arriba. silent! por si coc
" todavía no terminó de levantar el server (CocAction, a diferencia de las
" coc#... de arriba, sí es una función global normal disponible apenas
" carga el plugin, pero puede tirar "not ready" si el server no arrancó del
" todo — silent! lo ignora en vez de mostrar el error).
nnoremap <silent> <M-i> :call NvimShowHover()<CR>
function! NvimShowHover() abort
  if !exists('*CocActionAsync')
    return
  endif
  silent! call CocActionAsync('doHover')
endfunction

" Multicursor (vim-visual-multi): la configuración de sus teclas vive en
" init.lua, ANTES de que lazy.nvim cargue los plugins — VM lee g:VM_maps una
" sola vez al arrancar, así que definirla aquí (que se sourcea después) nunca
" surtía efecto.
