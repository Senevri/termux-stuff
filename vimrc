colorscheme desert
colorscheme retrobox
imap <c-<> <esc>
imap ii <esc>
imap jj <esc>
set number
set relativenumber

set path+=**
set wildmenu 

set showmatch
set ruler
set showcmd

set encoding=utf8

set incsearch
set smartcase
set tabstop=4
set softtabstop=4
set shiftwidth=4
set autoindent
set expandtab
set cursorline

syntax enable
filetype plugin indent on

highlight ColorColumn ctermbg=magenta
call matchadd('ColorColumn', '\%101v', 100)
