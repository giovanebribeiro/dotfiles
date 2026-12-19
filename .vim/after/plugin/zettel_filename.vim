" Titles become file names without spaces, hyphens or punctuation:
"   "Bruce Lee" -> 261217-1544-brucelee.md
" vimwiki's links_space_char cannot be empty, so vim-zettel's function is
" overridden here. after/plugin runs once vimwiki and vim-zettel are set up;
" the call forces the autoload file to load first, so it cannot overwrite us.
if exists('g:loaded_zettel') || exists(':ZettelNew')
  silent! call zettel#vimwiki#escape_filename('')
  function! zettel#vimwiki#escape_filename(name) abort
    return fnameescape(tolower(substitute(a:name, '[[:space:]%.,?!:-]', '', 'g')))
  endfunction
endif
