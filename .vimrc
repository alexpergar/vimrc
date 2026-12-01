" =============================================================================
" vimrc: single-file, plugin-free configuration for Vim 8.2+ / Vim 9
" Install:  cp vimrc ~/.vimrc      (then restart Vim)
" Leader key is <Space>.  Sections: Basics, UI, Search, Indent, Files,
" Editing, Mappings, Statusline, Autocommands.
" =============================================================================

" ---- Basics -----------------------------------------------------------------
set nocompatible                  " use Vim defaults, not old vi behaviour
filetype plugin indent on         " per-language plugins and indentation
syntax enable
set encoding=utf-8
set hidden                        " switch buffers without saving first
set autoread                      " reload files changed outside Vim
set updatetime=300                " faster swap writes / CursorHold events
set ttimeout ttimeoutlen=50       " no lag after pressing <Esc>
set belloff=all
set history=1000

" ---- UI ---------------------------------------------------------------------
set number relativenumber         " absolute number on current line, relative elsewhere
set cursorline
set scrolloff=8                   " keep 8 lines of context around the cursor
set sidescrolloff=8
set laststatus=2                  " always show the status line
set showcmd
set wildmenu wildmode=longest:full,full   " better :command completion
set mouse=a
set title
set signcolumn=number
set display+=lastline             " show as much of a long last line as possible
set splitright splitbelow         " new splits open right / below

if has('termguicolors') && $COLORTERM =~# 'truecolor\|24bit'
  set termguicolors
endif
" Bold / italic syntax. Defined BEFORE the colorscheme is loaded, and re-applied
" on every :colorscheme change (schemes reset highlights). Only the font style
" is changed; the scheme's colors are kept.
if &term !~# 'linux'            " the raw Linux console can't do italics
  let &t_ZH = "\e[3m"           " terminal codes: italics on / off
  let &t_ZR = "\e[23m"
endif
augroup vimrc_highlights
  autocmd!
  autocmd ColorScheme * highlight Comment                       cterm=italic gui=italic
  autocmd ColorScheme * highlight Todo                          cterm=bold,italic gui=bold,italic
  autocmd ColorScheme * highlight Statement                     cterm=bold gui=bold
  autocmd ColorScheme * highlight Conditional                   cterm=bold gui=bold
  autocmd ColorScheme * highlight Repeat                        cterm=bold gui=bold
  autocmd ColorScheme * highlight Exception                     cterm=bold gui=bold
  autocmd ColorScheme * highlight Title                         cterm=bold gui=bold
  autocmd ColorScheme * highlight CursorLineNr                  cterm=bold gui=bold
augroup END

set background=light
try
  colorscheme default
catch
  colorscheme default
endtry

" Show invisible characters (tabs, trailing spaces)
set list
set listchars=tab:▸\ ,trail:·,nbsp:␣,extends:›,precedes:‹

" Line wrapping that doesn't cut words, and keeps indentation
set wrap linebreak breakindent
set showbreak=↪\

" Cursor shape per mode in xterm-compatible terminals (bar / block / underline)
if &term =~# 'xterm\|tmux\|screen\|alacritty\|kitty\|foot' || exists('$TMUX')
  let &t_SI = "\e[6 q"            " insert  -> bar
  let &t_EI = "\e[2 q"            " normal  -> block
  let &t_SR = "\e[4 q"            " replace -> underline
endif

" ---- Search -----------------------------------------------------------------
set incsearch                     " show matches while typing
set hlsearch                      " highlight all matches
set ignorecase smartcase          " case-insensitive unless you type a capital
set wrapscan

" ---- Indentation ------------------------------------------------------------
set expandtab                     " spaces instead of tabs
set tabstop=4 shiftwidth=4 softtabstop=4
set autoindent smartindent
set shiftround                    " round indent to a multiple of shiftwidth
set backspace=indent,eol,start    " make <BS> work everywhere

" ---- Files, undo, backups ---------------------------------------------------
" Keep swap/undo/backup files out of your project folders.
let s:vimdir = expand('~/.vim')
for s:d in ['undo', 'swap', 'backup']
  if !isdirectory(s:vimdir . '/' . s:d)
    silent! call mkdir(s:vimdir . '/' . s:d, 'p', 0700)
  endif
endfor
let &undodir   = s:vimdir . '/undo//'
let &directory = s:vimdir . '/swap//'
let &backupdir = s:vimdir . '/backup//'
set undofile                      " undo history survives closing the file
set backup writebackup

set path+=**                      " :find searches recursively from cwd
set wildignore+=*/.git/*,*/node_modules/*,*/__pycache__/*,*.o,*.pyc,*.swp

" ---- Editing ----------------------------------------------------------------
set nrformats-=octal              " Ctrl-A on 007 gives 008, not 010
set formatoptions+=j              " remove comment leader when joining lines
set completeopt=menuone,noinsert,noselect
if has('unnamedplus')
  set clipboard=unnamedplus       " yank/paste use the system clipboard
elseif has('clipboard')
  set clipboard=unnamed
endif

" Built-in file explorer (netrw): tidy look
let g:netrw_banner = 0
let g:netrw_liststyle = 3         " tree view
let g:netrw_winsize = 25

" ---- Mappings ---------------------------------------------------------------
let mapleader = " "

" Clear search highlight
nnoremap <silent> <Esc><Esc> :nohlsearch<CR>

" Move by visual line when text wraps (counts like 5j still work)
nnoremap <expr> j v:count ? 'j' : 'gj'
nnoremap <expr> k v:count ? 'k' : 'gk'

" Y yanks to end of line, like D and C
nnoremap Y y$

" Keep search matches centered
nnoremap n nzzzv
nnoremap N Nzzzv

" Window navigation with Ctrl + h/j/k/l
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Files
nnoremap <leader>e :20Lexplore<CR>
nnoremap <leader>f :find<Space>

" Keep selection after indenting in visual mode
vnoremap < <gv
vnoremap > >gv

" Move selected lines up/down and re-indent
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

" Replace the word under the cursor (whole file), then type the replacement
nnoremap <leader>s :%s/\<<C-r><C-w>\>//g<Left><Left>

" Toggle helpers
nnoremap <silent> <leader>n :set number! relativenumber!<CR>
nnoremap <silent> <leader>l :set list!<CR>
nnoremap <silent> <leader>p :set paste!<CR>

" ---- Statusline -------------------------------------------------------------
set statusline=
set statusline+=\ %f\ %m%r%h%w                " file, modified/readonly flags
set statusline+=%=                            " right-align the rest
set statusline+=%y\ [%{&fileformat}]\ %{&fileencoding?&fileencoding:&encoding}
set statusline+=\ \ %l:%c\ /\ %L\ (%p%%)\

" ---- Autocommands -----------------------------------------------------------
augroup vimrc_autocmds
  autocmd!

  " Reopen files at the last cursor position
  autocmd BufReadPost *
        \ if line("'\"") >= 1 && line("'\"") <= line("$") && &ft !~# 'commit'
        \ |   execute "normal! g`\""
        \ | endif

  " Strip trailing whitespace on save (skipped for Markdown and diffs,
  " where trailing spaces can be meaningful)
  autocmd BufWritePre * if &ft !~# 'markdown\|diff\|gitcommit' | call s:TrimWhitespace() | endif

  " 2-space indent for web / config languages, real tabs for Makefiles and Go
  autocmd FileType html,css,scss,javascript,typescript,json,yaml,lua,vim
        \ setlocal shiftwidth=2 tabstop=2 softtabstop=2
  autocmd FileType make,go setlocal noexpandtab

  " Don't auto-continue comments when pressing o/O
  autocmd FileType * setlocal formatoptions-=o

  " Spell-check prose
  autocmd FileType markdown,text,gitcommit setlocal spell spelllang=en_us

  " Rebalance splits when the terminal is resized
  autocmd VimResized * wincmd =

  " Check for external file changes when focusing Vim
  autocmd FocusGained,BufEnter * silent! checktime
augroup END

function! s:TrimWhitespace() abort
  let l:view = winsaveview()
  keeppatterns %s/\s\+$//e
  call winrestview(l:view)
endfunction
