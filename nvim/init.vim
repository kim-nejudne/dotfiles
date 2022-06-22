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
call plug#begin(expand('~/.vim/plugged'))

"" Airline
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'powerline/powerline-fonts'

"" Treesitter
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}

"" Syntax plugins
Plug 'hail2u/vim-css3-syntax'
Plug 'pantharshit00/vim-prisma'
Plug 'tiagofumo/vim-nerdtree-syntax-highlight'
Plug 'styled-components/vim-styled-components'

"" Colorschemes
Plug 'joshdick/onedark.vim'
Plug 'morhetz/gruvbox'
Plug 'flazz/vim-colorschemes'
Plug 'rakr/vim-one'

"" Fuzzyfind
if isdirectory('/usr/local/opt/fzf')
  Plug '/usr/local/opt/fzf' | Plug 'junegunn/fzf.vim'
else
  Plug 'junegunn/fzf', { 'dir': '~/.fzf', 'do': './install --bin' }
  Plug 'junegunn/fzf.vim'
endif

"" Conquer of Completion
Plug 'neoclide/coc.nvim', {'branch': 'release'}

"" Utilities
Plug 'mattn/emmet-vim'
Plug 'jremmen/vim-ripgrep'
Plug 'Raimondi/delimitMate'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-repeat'
Plug 'qpkorr/vim-bufkill'
Plug 'junegunn/goyo.vim'
Plug 'machakann/vim-highlightedyank'
Plug 'takac/vim-hardtime'
Plug 'editorconfig/editorconfig-vim'
Plug 'airblade/vim-gitgutter'
Plug 'tpope/vim-fugitive'
Plug 'scrooloose/nerdtree'
Plug 'SirVer/ultisnips'
Plug 'ryanoasis/vim-devicons'
Plug 'vim-scripts/restore_view.vim'

call plug#end()

"" ===========================================
"" Basic Setup
"" ===========================================
filetype plugin indent on
syntax on
let g:one_allow_italics = 1

set viewoptions=cursor,folds,slash,unix
set encoding=utf-8
set t_Co=256
set updatetime=50
set timeoutlen=1000
set ttimeoutlen=0
set scrolloff=15
set nocompatible
set hidden
set clipboard=unnamed
set termguicolors
set bg=dark
set cursorline
set number
set relativenumber
set ruler
set autoindent
set expandtab
set shiftwidth=2
set softtabstop=2
set tabstop=2
set hlsearch
set ignorecase
set incsearch
set smartcase
set signcolumn=yes
set foldmethod=manual
set nowrap
set formatoptions-=t
set noswapfile
set guicursor=n-c-v:block-nCursor
set lazyredraw

" colorscheme one
colorscheme gruvbox

let g:highlightedyank_highlight_duration = 200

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

set includeexpr=substitute(substitute(v:fname,'^\\~\/','resources/assets/js/',''),'^\\~sass/\\(.*\\)/\\(.*\\)$','resources/assets/sass/\\1/_\\2','')
set suffixesadd=.js,.ts,.scss,.jsx,.tsx

set t_ZH=^[[3m
set t_ZR=^[[23m

" error highlighting for CoC
hi CocErrorHighlight guifg=#e74c3c cterm=underline,italic gui=underline,italic
hi CocUnusedHighlight guifg=#a9cce3 cterm=underline,italic gui=underline,italic

highlight Comment cterm=italic gui=italic

let g:UltiSnipsSnippetDirectories=["UltiSnips"]
let g:UltiSnipsExpandTrigger="<tab>"
let g:UltiSnipsJumpForwardTrigger="<tab>"
let g:UltiSnipsJumpBackwardTrigger="<c-b>"
let g:UltiSnipsEditSplit="vertical"

"" Prepend node v16 directory to $PATH
let $PATH = '/home/kim***REMOVED***/.nvm/versions/node/v16.15.1/bin:' . $PATH

"" ===========================================
"" Tree Sitter
"" ===========================================
lua <<EOF
require'nvim-treesitter.configs'.setup {
  ensure_installed = "c", "cpp",     -- one of "all", "language", or a list of languages
  highlight = {
    enable = true,              -- false will disable the whole extension
    disable = {},  -- list of language that will be disabled
  },
  indent = {
    enable = true,
    disable = {},
  },
  ensure_installed = {
    "javascript",
    "typescript",
    "tsx",
    "toml",
    "json",
    "yaml",
    "html",
    "scss",
    "prisma",
    "markdown"
  },
  autotag = {
    enable = true,
  }
}
EOF


"" ===========================================
"" Mappings
"" ===========================================
let mapleader=','

nnoremap <leader><space> :nohl<cr>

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

"" Prettier
nnoremap <leader>pp :CocCommand eslint.executeAutofix<cr>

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
" let g:airline_theme = 'onedark'
let g:airline_theme = 'gruvbox'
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

"" ===========================================
"" CoC
"" ===========================================
let g:coc_global_extensions = ['coc-tsserver', 'coc-eslint', 'coc-html', 'coc-json', 'coc-prisma', 'coc-emmet', 'coc-tailwindcss', 'coc-prettier']

" Setup Prettier command
command! -nargs=0 Prettier :CocCommand prettier.forceFormatDocument

" Give more space for displaying messages.
set cmdheight=2

" Don't pass messages to |ins-completion-menu|.
set shortmess+=c

" Use tab for trigger completion with characters ahead and navigate.
" NOTE: Use command ':verbose imap <tab>' to make sure tab is not mapped by
" other plugin before putting this into your config.
inoremap <silent><expr> <TAB>
      \ pumvisible() ? "\<C-n>" :
      \ <SID>check_back_space() ? "\<TAB>" :
      \ coc#refresh()
inoremap <expr><S-TAB> pumvisible() ? "\<C-p>" : "\<C-h>"

function! s:check_back_space() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" Use <c-l> to trigger completion.
inoremap <silent><expr> <c-l> coc#refresh()

" Use K to show documentation in preview window
nnoremap <silent> K :call <SID>show_documentation()<CR>

function! s:show_documentation()
  if (index(['vim','help'], &filetype) >= 0)
    execute 'h '.expand('<cword>')
  else
    call CocAction('doHover')
  endif
endfunction

" Use `[g` and `]g` to navigate diagnostics
" Use `:CocDiagnostics` to get all diagnostics of current buffer in location list.
nmap <silent> [g <Plug>(coc-diagnostic-prev)
nmap <silent> ]g <Plug>(coc-diagnostic-next)

" GoTo code navigation.
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)

" Use K to show documentation in preview window.
nnoremap <silent> K :call <SID>show_documentation()<CR>

function! s:show_documentation()
  if (index(['vim','help'], &filetype) >= 0)
    execute 'h '.expand('<cword>')
  elseif (coc#rpc#ready())
    call CocActionAsync('doHover')
  else
    execute '!' . &keywordprg . " " . expand('<cword>')
  endif
endfunction

" Highlight the symbol and its references when holding the cursor.
autocmd CursorHold * silent call CocActionAsync('highlight')

" Symbol renaming.
nmap <leader>rn <Plug>(coc-rename)

" Formatting selected code.
xmap <leader>f  <Plug>(coc-format-selected)
nmap <leader>f  <Plug>(coc-format-selected)

augroup mygroup
  autocmd!
  " Setup formatexpr specified filetype(s).
  autocmd FileType typescript,json setl formatexpr=CocAction('formatSelected')
  " Update signature help on jump placeholder.
  autocmd User CocJumpPlaceholder call CocActionAsync('showSignatureHelp')
augroup end

" Applying codeAction to the selected region.
" Example: `<leader>aap` for current paragraph
xmap <leader>a  <Plug>(coc-codeaction-selected)
nmap <leader>a  <Plug>(coc-codeaction-selected)

" Remap keys for applying codeAction to the current buffer.
nmap <leader>ac  <Plug>(coc-codeaction)

" Apply AutoFix to problem on the current line.
nmap <leader>fq  <Plug>(coc-fix-current)

" Add `:Format` command to format current buffer.
command! -nargs=0 Format :call CocAction('format')

" Add `:Fold` command to fold current buffer.
command! -nargs=? Fold :call     CocAction('fold', <f-args>)

" Add `:OR` command for organize imports of the current buffer.
command! -nargs=0 OR   :call     CocActionAsync('runCommand', 'editor.action.organizeImport')

