""""""""
""" 
""" .vimrc
""" 
""""""""

" Sometimes useless. Reason: https://stackoverflow.com/a/5845583
set nocompatible
" Filetype detection. It's needed when working with plugin managers
filetype off

""
" Plugin list (After update this list, just reload this file before use 'PluginInstall)
""
set rtp+=$HOME/.vim/bundle/Vundle.vim
call vundle#begin('$HOME/.vim/bundle/')

" Vundle manages vundle
Plugin 'VundleVim/Vundle.vim' 

"
" Git support
"

" set git marks for file modifications
Plugin 'airblade/vim-gitgutter'                                     
" a better git status
Plugin 'jreybert/vimagit'                                           
" more git funcionality, specially git blame
Plugin 'tpope/vim-fugitive'
" Provides a function to get the git branch name
Plugin 'itchyny/vim-gitbranch'

"
" Editor 
"

" automatic closure for (, {, [, etc
Plugin 'jiangmiao/auto-pairs'
" I can see clearly now ... the indent lines
Plugin 'nathanaelkane/vim-indent-guides'  
" a Fuzzy finder
Plugin 'junegunn/fzf', { 'dir': '~/.fzf', 'do': './install --all' } 
" vim plugin for fzf
Plugin 'junegunn/fzf.vim'
" editorConfig (https://editorconfig.org/) support
Plugin 'editorconfig/editorconfig-vim'
" A nice markdown preview
Plugin 'skanehira/preview-markdown.vim'
" A better file finder
Plugin 'ctrlpvim/ctrlp.vim'

"
" Wiki/Zettelkasten
"
Plugin 'vimwiki/vimwiki'
Plugin 'michal-h21/vim-zettel'
" Must come before vim-markdown
Plugin 'godlygeek/tabular'

"
" General programming
"

" A solid language pack
Plugin 'sheerun/vim-polyglot'
" Code Completion engine
Plugin 'vim-scripts/VimCompletesMe'
" Syntax checker
Plugin 'vim-syntastic/syntastic'
" REST Client
Plugin 'diepm/vim-rest-console'
" Github Codeowners
Plugin 'mrded/vim-github-codeowners', {'do': 'npm install'}

" 
" Appearance
"

" retro theme
Plugin 'morhetz/gruvbox'                                            
" theme for statusbar
Plugin 'itchyny/lightline.vim'                                      
" lightline theme for gruvbox
Plugin 'shinchu/lightline-gruvbox.vim'                              

"
" Utils
"

" lorem ipsum dolor sit amet....
Plugin 'vim-scripts/loremipsum'                                     
" Some nice startup page
Plugin 'mhinz/vim-startify'
" Chordpro support
Plugin 'vim-scripts/chordpro.vim'
Plugin 'itchyny/calendar.vim'

call vundle#end()            " required
filetype plugin indent on    " required
" End of plugin list

"" 
" Functions
""
function! ShowDigraphs()
    digraphs
    call getchar()
    return "\<C-K>"
endfunction

""
" Performance configurations
""
"more characters will be sent to the screen for redrawing
set ttyfast
"time waited for key press(es) to complete. It makes for a faster key response
set ttimeout
set ttimeoutlen=50
"disable file backup (if you don't need it)
set nobackup
set noswapfile
" Update sign column every quarter of second
set updatetime=250


""
" General configurations
""
" file encoding
set encoding=utf-8
set fileencoding=utf-8
set backspace=indent,eol,start " make backspace behave properly in insert mode
set showcmd " display incomplete commands

" a better menu in command mode
set wildmenu
set wildmode=longest:full,full
set hidden " hide buffers instead of closing them even if they contain unwritten changes
set nowrap " disable soft wrap for lines
set relativenumber " display relative line numbers (much better to make jumps between lines)

" new splits will be at the bottom or to the right side of the screen
set splitbelow
set splitright
set autoindent " always set autoindenting on
set pastetoggle=<F5> " allow paste with the mouse when press F5 (in insert mode)

" incremental search
set incsearch
highlight search
set hlsearch 

" searches are case insensitive unless they contain at least one capital letter
set ignorecase
set smartcase

set t_ut=      " cleaning this var to fix vim background inside tmux (https://superuser.com/a/562423)
let vim_markdown_preview_toggle=2 " specific for vim-markdown-preview: enable preview on buffer write (:w)

" textwidth
set textwidth=200

" vim sessions
let g:sessions_dir = '$HOME/.vim/sessions'

" syntastic configurations
try
  set statusline+=%#warningmsg#
  set statusline+=%{SyntasticStatuslineFlag()}
  set statusline+=%*

  let g:syntastic_javascript_checkers = [ "eslint" ]
  let g:syntastic_python_checkers = [ "flake8" ]
  let g:syntastic_always_populate_loc_list = 1
  let g:syntastic_auto_loc_list = 1
  let g:syntastic_check_on_open = 1
  let g:syntastic_check_on_wq = 0
catch /^Vim\%((\a\+)\)\=:E185/
  " deal with it
endtry

" Ctrl-P
let g:ctrlp_map = '<c-p>'
let g:ctrlp_cmd = 'CtrlP'

" REST client
let g:vrc_horizontal_split=1
" Automatically format JSON responses
let g:vrc_response_default_content_type = 'application/json'
let g:vrc_output_buffers_custom_mapping = {
  \ 'application/json': 'jq .',
  \ 'application/vnd.trillia+json': 'jq .',
  \ }

" Text-based browser via lynx -dump, rendered into a vim buffer (like webBrowser.vim)
let g:WbDumpPath = expand('~/.cache/vim-webbrowser/')

function! s:WbExtractUrl() abort
  let l:line  = getline('.')
  let l:col   = col('.')
  let l:start = 0
  while 1
    let l:mpos = matchstrpos(l:line, '\[.\{-}\]([^)]\+)', l:start)
    if l:mpos[1] == -1 | break | endif
    if l:col >= l:mpos[1] + 1 && l:col <= l:mpos[2]
      return matchstr(l:mpos[0], '(\zs[^)]\+\ze)')
    endif
    let l:start = l:mpos[2]
  endwhile
  let l:url = expand('<cfile>')
  return l:url =~# '^https\?://' ? l:url : ''
endfunction

function! WbOpen(url) abort
  if !isdirectory(g:WbDumpPath)
    call mkdir(g:WbDumpPath, 'p')
  endif
  let l:dumpFile = g:WbDumpPath . substitute(a:url, '[/:?=&%#*<>|"\\]', '_', 'g')
  call system('lynx -dump ' . shellescape(a:url) . ' > ' . shellescape(l:dumpFile))
  tabnew
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  execute 'silent 0read ' . fnameescape(l:dumpFile)
  call setline(1, a:url)
  normal! gg
  syntax reset
  syntax match Title /\%1l.*/
  syntax match Keyword /\[\d\+\]/
  " <space>l — follow numbered link under cursor
  nnoremap <buffer> <space>l :call <SID>WbFollowLink()<CR>
  " <space>j / <space>k — jump to next / previous link reference
  nnoremap <buffer> <space>j /\[\d\+\]<CR>
  nnoremap <buffer> <space>k ?\[\d\+\]<CR>
endfunction

function! s:WbFollowLink() abort
  let l:ref = matchstr(expand('<cword>'), '\d\+')
  if l:ref ==# '' | echo 'Cursor not on a link number' | return | endif
  let l:url = matchstr(join(getline(1, '$'), "\n"),
        \ '\.' . l:ref . '\.\s*\zshttps\?://\S\+')
  if l:url ==# '' | echo 'Link ' . l:ref . ' not found' | return | endif
  call WbOpen(l:url)
endfunction

function! s:OpenLinkInLynx() abort
  let l:url = s:WbExtractUrl()
  if l:url ==# ''
    echo 'No link found under cursor'
    return
  endif
  call WbOpen(l:url)
endfunction

augroup markdown_gx
  autocmd!
  autocmd FileType markdown,vimwiki nnoremap <buffer> gx :call <SID>OpenLinkInLynx()<CR>
augroup END

" Keep vim folds on save
augroup remember_folds
  autocmd!
  autocmd BufWinLeave * if expand('%') != '' && &buftype == '' | silent! mkview | endif
  autocmd BufWinEnter * if expand('%') != '' && &buftype == '' | silent! loadview | endif
augroup END

" Calendar
let g:calendar_locale='default'
let g:calendar_first_day='sunday'

function! s:CalendarOpenDiary()
  let [y, m, d] = b:calendar.day().get_ymd()
  let l:date = printf('%04d-%02d-%02d', y, m, d)
  call vimwiki#diary#make_note(0, 0, l:date)
endfunction

augroup CalendarVimwiki
  autocmd!
  autocmd FileType calendar nnoremap <buffer><silent> <CR> :call <SID>CalendarOpenDiary()<CR>
augroup END

"Zettelkasten
let g:nv_search_paths = ['~/org/']
let nested_syntaxes = {'python': 'python', 'c++': 'cpp', 'java': 'java'}
let g:vimwiki_list = [
            \ {'path': '~/org/', 'syntax': 'markdown', 'ext': 'md', 'nested_sintaxes': nested_syntaxes, 'diary_start_week_day': 'sunday', 'diary_rel_path': '00-inbox/'}
            \ ,{'path': '~/org/index/', 'syntax': 'markdown', 'ext': 'md'}
            \ ,{'path': '~/org/refs/', 'syntax': 'markdown', 'ext': 'md', 'nested_sintaxes': nested_syntaxes}
            \ ]
let g:vimwiki_global_ext = 0
let g:vimwiki_use_calendar = 1
let g:zettel_format = "%y%m%d-%H%M-%title"
let g:zettel_options = [
            \ { "template": '~/org/utils/templates/default.tmpl' }
            \ ,{ "template": '~/org/utils/templates/index.tmpl' }
            \ ,{ "template": '~/org/utils/templates/ref.tmpl' }
            \ ]

" File names: the title part has no spaces or hyphens (Bruce Lee -> brucelee);
" see ~/.vim/after/plugin/zettel_filename.vim

""
" Look and Feel
""
set noshowmode           " removes the -- INSERT -- (we don't needed it, right?)
"needed to enable italic in vim
let &t_ZH="\e[3m"
let &t_ZR="\e[23m"
syntax on                " enable syntax
set t_Co=256             " terminal colors
set background=dark      " background color :P
try                      " put inside try block all gruvbox configs
  let g:gruvbox_italic=1 " this must be BEFORE colorscheme
  colorscheme gruvbox    " vim theme of choice
catch /^Vim\%((\a\+)\)\=:E185/
  " deal with it
endtry
set laststatus=2 " always display the status line
let g:lightline = {}
let g:lightline.colorscheme = 'gruvbox'
let g:lightline.active = {}
let g:lightline.active.left = [ [ 'mode', 'paste' ], [ 'gitbranch', 'readonly', 'filename', 'modified' ] ]
let g:lightline.active.right = [['codeowners']]
let g:lightline.component_function = {}
let g:lightline.component_function.gitbranch = 'gitbranch#name'
let g:lightline.component_function.codeowners = 'codeowners#whoBufname'
set guifont=JetBrainsMonoNerdFont:h12

" netrw (vim native file explorer)
let g:netrw_liststyle=3
let g:netrw_browse_split=4
let g:netrw_winsize=25
let g:netrw_altv=0
" code indentation (https://stackoverflow.com/a/1878983)
set ts=4 sw=4 et
let g:indent_guides_enable_on_vim_startup = 1
let g:indent_guides_start_level=2
let g:indent_guides_guide_size=1

""
" Shortcuts and keybindings
""

" Disable the arrow keys 
inoremap <Up> <NOP>
inoremap <Down> <NOP>
inoremap <Left> <NOP>
inoremap <Right> <NOP>
noremap <Up> <NOP>
noremap <Down> <NOP>
noremap <Left> <NOP>
noremap <Right> <NOP>

" shortcuts using the leader key
let mapleader=","                                                               " behold the new <Leader> key
nmap <Leader>r  :source %<CR>                                                   " reload the current file
nmap <Leader>c  :tabe ~/.vimrc<CR>                                              " Open the config file
nmap <Leader>gn <Plug>GitGutterNextHunk                                         " git next
nmap <Leader>gp <Plug>GitGutterPrevHunk                                         " git previous
nmap <Leader>ga <Plug>GitGutterStageHunk                                        " git add (chunk)
nmap <Leader>gu <Plug>GitGutterUndoHunk                                         " git undo (chunk)
nmap <Leader>gs :Magit<CR>      	                                            " git status
nmap <Leader>gb :Gblame<CR>                                                     " git blame
nmap <Leader>gc :Gcommit %<CR>                                                  " git commit the current file
nmap <Leader>e  :Vexplore<CR>                                                   " show file explorer
nmap <Leader>i  gg=G                                                            " fix file indentation
nmap <Leader>a  ggVG                                                            " Select all
noremap <Leader>Y "+y
noremap <Leader>X "+x
noremap <Leader>P "+p
" ** Zettelkasten note
noremap <leader>zn :ZettelNew<space> 
noremap <leader>zo :ZettelOpen<CR> 
"nnoremap H ^

"Better scrolling
noremap <C-j> 10<C-e>
noremap <C-k> 10<C-y>

" Useful functions
" :FormatJSON
com! FormatJSON %!python3 -m json.tool  

" The Silver Searcher (source: https://thoughtbot.com/blog/faster-grepping-in-vim)
if executable('ag')
  " Use ag over grep
  set grepprg=ag\ --nogroup\ --nocolor

  " Use ag in CtrlP for listing files. Lightning fast and respects .gitignore
  let g:ctrlp_user_command = 'ag %s -l --nocolor -g ""'

  " ag is fast enough that CtrlP doesn't need to cache
  let g:ctrlp_use_caching = 0
endif

" bind K to grep word under cursor
nnoremap K :grep! "\b<C-R><C-W>\b"<CR>:cw<CR>

" Save session
exec 'noremap <Leader>ss :mks! ' . g:sessions_dir . '/*.vim<C-D><BS><BS><BS><BS><BS>'    
" Restore session
exec 'noremap <Leader>sr :so ' . g:sessions_dir . '/*.vim<C-D><BS><BS><BS><BS><BS>'     

" Mapping selecting mappings
nmap <leader><tab> <plug>(fzf-maps-n)
xmap <leader><tab> <plug>(fzf-maps-x)
omap <leader><tab> <plug>(fzf-maps-o)

" Insert mode completion
imap <c-x><c-w> <plug>(fzf-complete-word)
imap <c-x><c-p> <plug>(fzf-complete-path)
imap <c-x><c-f> <plug>(fzf-complete-file-ag)
imap <c-x><c-l> <plug>(fzf-complete-line)

" Toggle search highlighting
nmap <F3> :set hlsearch!<CR>

inoremap <expr> <C-K> ShowDigraphs() 
