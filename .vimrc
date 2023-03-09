" ░██   ██ ██            
" ░██  ██ ░░             
" ░██ ██   ██ ██████████ 
" ░████   ░██░░██░░██░░██
" ░██░██  ░██ ░██ ░██ ░██
" ░██░░██ ░██ ░██ ░██ ░██
" ░██ ░░██░██ ███ ░██ ░██
" ░░   ░░ ░░ ░░░  ░░  ░░ 
"  ████     ██            ██              ██                 
" ░██░██   ░██           ░░              ░██                 
" ░██░░██  ░██  █████     ██ ██   ██     ░██ ███████   █████ 
" ░██ ░░██ ░██ ██░░░██   ░██░██  ░██  ██████░░██░░░██ ██░░░██
" ░██  ░░██░██░███████   ░██░██  ░██ ██░░░██ ░██  ░██░███████
" ░██   ░░████░██░░░░  ██░██░██  ░██░██  ░██ ░██  ░██░██░░░░ 
" ░██    ░░███░░██████░░███ ░░██████░░██████ ███  ░██░░██████
" ░░      ░░░  ░░░░░░  ░░░   ░░░░░░  ░░░░░░ ░░░   ░░  ░░░░░░ 
"          ██                           
"         ░░                            
" ██    ██ ██ ██████████  ██████  █████ 
"░██   ░██░██░░██░░██░░██░░██░░█ ██░░░██
"░░██ ░██ ░██ ░██ ░██ ░██ ░██ ░ ░██  ░░ 
" ░░████  ░██ ░██ ░██ ░██ ░██   ░██   ██
"  ░░██   ░██ ███ ░██ ░██░███   ░░█████ 
"   ░░    ░░ ░░░  ░░  ░░ ░░░     ░░░░░  
                             
"" ===========================================
"" Vim Plug Core
"" ===========================================
let vimplug_exists=expand('~/.vim/autoload/plug.vim')

if !filereadable(vimplug_exists)
  if !executable("curl")
    echoerr "You have to install curl or first install vim-plug yourself!"
    execute "q!"
  endif
  echo "Installing Vim-Plug..."
  echo ""
  silent exec "!\curl -fLo " . vimplug_exists . " --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim"
  let g:not_finish_vimplug = "yes"

  autocmd VimEnter * PlugInstall
endif

" Required:
call plug#begin(expand('~/.vim/plugged'))

"" Airline
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'powerline/powerline-fonts'

"" Nerdtree
Plug 'scrooloose/nerdtree'

"" Git
Plug 'airblade/vim-gitgutter'
Plug 'tpope/vim-fugitive'

"" Syntax plugins
" Plug 'gorodinskiy/vim-coloresque'
" Plug 'hail2u/vim-css3-syntax'
" Plug 'pangloss/vim-javascript'
" Plug 'MaxMEllon/vim-jsx-pretty'
" Plug 'leafgarland/typescript-vim'
" Plug 'HerringtonDarkholme/yats.vim'
" Plug 'pantharshit00/vim-prisma'

"" EditorConfig
Plug 'editorconfig/editorconfig-vim'

"" Colorschemes
Plug 'joshdick/onedark.vim'
Plug 'flazz/vim-colorschemes'
Plug 'rakr/vim-one'
Plug 'arcticicestudio/nord-vim'
Plug 'olimorris/onedarkpro.nvim'

"" Emmet
Plug 'mattn/emmet-vim'

"" Ripgrep
Plug 'jremmen/vim-ripgrep'

"" Fuzzyfind
if isdirectory('/usr/local/opt/fzf')
  Plug '/usr/local/opt/fzf' | Plug 'junegunn/fzf.vim'
else
  Plug 'junegunn/fzf', { 'dir': '~/.fzf', 'do': './install --bin' }
  Plug 'junegunn/fzf.vim'
endif

"" Utilities
Plug 'Raimondi/delimitMate'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-repeat'
Plug 'SirVer/ultisnips'
Plug 'vim-scripts/restore_view.vim'
Plug 'qpkorr/vim-bufkill'
Plug 'junegunn/goyo.vim'
Plug 'machakann/vim-highlightedyank'
Plug 'takac/vim-hardtime'

call plug#end()



"" ===========================================
"" Basic Setup
"" ===========================================
"" use restore view
set viewoptions=cursor,folds,slash,unix

set encoding=utf-8
set t_Co=256
set updatetime=50
set timeoutlen=1000
set ttimeoutlen=0
set scrolloff=15

let g:highlightedyank_highlight_duration = 200

set nocompatible
filetype plugin indent on

"" Hide unsaved buffers
set hidden

"" Allow yank/paste from system clipboard
set clipboard=unnamed

"" Visual
syntax on

set termguicolors
let g:one_allow_italics = 1
set bg=dark
set cursorline
set number
set relativenumber
set ruler
" colorscheme nord
colorscheme onedark
" colorscheme one

" allow transparency for vim bg
hi Normal guibg=NONE ctermbg=NONE

"" Tabs
set autoindent
set expandtab
set shiftwidth=2
set softtabstop=2
set tabstop=2

"" Searching
set hlsearch
set ignorecase
set incsearch
set smartcase

"" GitGutter always show the sign column
set signcolumn=yes

"" Folds
set foldmethod=manual

"" Wraps
set nowrap
set formatoptions-=t

"" No swap files
set noswapfile

"" Ultisnips
let g:UltiSnipsExpandTrigger="<tab>"
let g:UltiSnipsJumpForwardTrigger="<tab>"
let g:UltiSnipsJumpBackwardTrigger="<c-b>"
let g:UltiSnipsEditSplit="vertical"

"" Emmet
let g:user_emmet_leader_key=','
let g:user_emmet_settings = {
\  'javascript.jsx' : {
\      'extends': 'jsx',
\      'quote_char': "'",
\  },
\  'typescript.tsx' : {
\      'extends': 'tsx',
\      'quote_char': "'",
\  },
\}

" wrap text on the quickfix window
autocmd FileType qf setlocal wrap

"" for gf 'go to file'
set includeexpr=substitute(substitute(v:fname,'^\\~\/','resources/assets/js/',''),'^\\~sass/\\(.*\\)/\\(.*\\)$','resources/assets/sass/\\1/_\\2','')
set suffixesadd=.js,.ts,.scss,.jsx,.tsx

"" ===========================================
"" Mappings
"" ===========================================
let mapleader=','

nnoremap <leader><space> :nohl<cr>

"" Bring up UltiSnipsEdit
nnoremap <leader>ue :UltiSnipsEdit<cr>

"" Splits
nnoremap <leader>h :split<cr>
nnoremap <leader>v :vsplit<cr>

"" Switching windows
noremap <c-j> <c-w>j
noremap <c-k> <c-w>k
noremap <c-l> <c-w>l
noremap <c-h> <c-w>h
noremap <c-q> <c-w>q

"" Move visual block
nnoremap j gj
nnoremap k gk

"" Move line up/down
nnoremap - :m .+1<cr>==
nnoremap _ :m .-2<cr>==

"" Scroll up/down 5 lines
nnoremap <c-y> 5<c-y>
nnoremap <c-e> 5<c-e>

"" Open vimrc in new split
nnoremap <leader>ev :vsplit $MYVIMRC<cr>
nnoremap <leader>sv :so $MYVIMRC<cr>:filetype detect<cr>:echo '.vimrc sourced'<cr>

"" Buffer navigation
nnoremap <leader>q :bp<cr>
nnoremap <leader>w :bn<cr>
" nnoremap <leader>c :bp<cr>:bd #<cr>
nnoremap <leader>c :bd<cr>

"" FZF
nnoremap <silent><c-p> :FZF<cr>

"" Git
noremap <leader>gs :G<cr>
noremap <leader>gb :Git blame<cr>
noremap <leader>gg :Git log<cr>
noremap <leader>gl :diffget //3<cr>
noremap <leader>gh :diffget //2<cr>
noremap <leader>gv :Gvdiffsplit!<cr>

"" Set working directory
nnoremap <leader>.. :lcd %:p:h<cr>

"" Insert current time
nnoremap <F3> "=strftime("%A, %d %B, %Y")<cr>P
inoremap <F3> <C-R>=strftime("%A, %d %B, %Y")<cr>
nnoremap <F4> "=strftime("%c")<cr>P
inoremap <F4> <C-R>=strftime("%c")<cr>
nnoremap <F5> "=strftime("%r")<cr>P
inoremap <F5> <C-R>=strftime("%r")<cr>
noremap <F12> "+y

"" Spacebar to toggle folds
nnoremap <space> za

"" ===========================================
"" FZF
"" ===========================================
"" fzf.vim
set wildmode=list:longest,list:full
set wildignore+=*.o,*.obj,.git,*.rbc,*.pyc,__pycache__
let $FZF_DEFAULT_COMMAND =  "find * -path '*/\.*' -prune -o -path 'node_modules/**' -prune -o -path 'target/**' -prune -o -path 'dist/**' -prune -o  -type f -print -o -type l -print 2> /dev/null"

" The Silver Searcher
if executable('ag')
  let $FZF_DEFAULT_COMMAND = 'ag --hidden --ignore .git -g ""'
  set grepprg=ag\ --nogroup\ --nocolor
endif

" ripgrep
if executable('rg')
  let $FZF_DEFAULT_COMMAND = 'rg --files --hidden --follow --glob "!.git/*"'
  set grepprg=rg\ --vimgrep
  command! -bang -nargs=* Find call fzf#vim#grep('rg --column --line-number --no-heading --fixed-strings --ignore-case --hidden --follow --glob "!.git/*" --color "always" '.shellescape(<q-args>).'| tr -d "\017"', 1, <bang>0)
endif

cnoremap <C-P> <C-R>=expand("%:p:h") . "/" <cr>
nnoremap <silent> <leader>b :Buffers<cr>
nnoremap <silent> <leader>e :FZF -m<cr>
"Recovery commands from history through FZF
nmap <leader>y :History:<cr>


"" ===========================================
"" NERDTree
"" ===========================================
let g:NERDTreeChDirMode=2
let g:NERDTreeIgnore=['\.rbc$', '\~$', '\.pyc$', '\.db$', '\.sqlite$', '__pycache__']
let g:NERDTreeSortOrder=['^__\.py$', '\/$', '*', '\.swp$', '\.bak$', '\~$']
let g:NERDTreeShowBookmarks=1
let g:nerdtree_tabs_focus_on_files=1
let g:NERDTreeMapOpenInTabSilent = '<RightMouse>'
let g:NERDTreeWinSize = 50
set wildignore+=*/tmp/*,*.so,*.swp,*.zip,*.pyc,*.db,*.sqlite
nnoremap <silent> <F2> :NERDTreeFind<cr>
nnoremap <silent> <F3> :NERDTreeToggle<cr>


"" ===========================================
"" Airline
"" ===========================================
let g:airline_theme = 'onedark'
" let g:airline_theme = 'nord'
let g:airline#extensions#branch#enabled = 1
let g:airline#extensions#ale#enabled = 1
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tagbar#enabled = 1
let g:airline_skip_empty_sections = 1
let g:airline_powerline_fonts = 1

if !exists('g:airline_symbols')
  let g:airline_symbols = {}
endif

if !exists('g:airline_powerline_fonts')
  let g:airline#extensions#tabline#left_sep = ' '
  let g:airline#extensions#tabline#left_alt_sep = '|'
  let g:airline_left_sep          = '▶'
  let g:airline_left_alt_sep      = '»'
  let g:airline_right_sep         = '◀'
  let g:airline_right_alt_sep     = '«'
  let g:airline#extensions#branch#prefix     = '⤴' "➔, ➥, ⎇
  let g:airline#extensions#readonly#symbol   = '⊘'
  let g:airline#extensions#linecolumn#prefix = '¶'
  let g:airline#extensions#paste#symbol      = 'ρ'
  let g:airline_symbols.linenr    = '␊'
  let g:airline_symbols.branch    = '⎇'
  let g:airline_symbols.paste     = 'ρ'
  let g:airline_symbols.paste     = 'Þ'
  let g:airline_symbols.paste     = '∥'
  let g:airline_symbols.whitespace = 'Ξ'
else
  let g:airline#extensions#tabline#left_sep = ''
  let g:airline#extensions#tabline#left_alt_sep = ''

  " powerline symbols
  let g:airline_left_sep = ''
  let g:airline_left_alt_sep = ''
  let g:airline_right_sep = ''
  let g:airline_right_alt_sep = ''
  let g:airline_symbols.branch = ''
  let g:airline_symbols.readonly = ''
  let g:airline_symbols.linenr = ''
endif
