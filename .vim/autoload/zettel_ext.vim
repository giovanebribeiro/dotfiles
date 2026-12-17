" Extension of vim-zettel: create a note straight from the [[ fzf search.
"
" In the fzf window:
"   <CR>    link the selected note(s), same as stock vim-zettel
"   <C-n>   create a new note titled with the typed query, link it, and open
"           the note in a new tab (go back with gT)
" If <CR> is pressed with no match, the typed query is used to create the note.

let s:create_key = 'ctrl-n'

function! zettel_ext#search() abort
  let l:base = get(g:, 'zettel_fzf_options', ['--exact', '--tiebreak=end'])
  let l:extra = {
        \ 'options': l:base + [
        \   '--print-query',
        \   '--expect=' . s:create_key,
        \   '--header', 'enter: link | ctrl-n: create note from query',
        \ ]}
  call zettel#fzf#sink_multifile('', 'zettel_ext#sink', l:extra)
endfunction

" With --print-query and --expect, fzf output is: [query, key, selection...]
function! zettel_ext#sink(lines, ...) abort
  let l:query = get(a:lines, 0, '')
  let l:key = get(a:lines, 1, '')
  let l:selected = filter(a:lines[2:], 'v:val !=# ""')

  if l:key ==# s:create_key || (empty(l:selected) && !empty(l:query))
    call s:create_and_link(l:query)
  elseif !empty(l:selected)
    call zettel#fzf#wiki_search(l:selected)
  endif
endfunction

function! s:create_and_link(title) abort
  let l:title = trim(a:title)
  if empty(l:title)
    echohl WarningMsg | echomsg 'zettel: type a title before pressing ' . s:create_key | echohl None
    call feedkeys('a', 'n')
    return
  endif

  " the new note's own template needs the parent's data and a saved buffer
  silent! update
  let l:variables = zettel#vimwiki#prepare_template_variables(expand('%'), l:title)

  " same path computation as zettel#vimwiki#zettel_new_selected()
  let l:wiki_nr = vimwiki#vars#get_bufferlocal('wiki_nr')
  let l:name = zettel#vimwiki#new_zettel_name(l:title)
  let l:prefix = zettel#vimwiki#get_option('rel_path', l:wiki_nr)
  let l:target = zettel#vimwiki#path(l:wiki_nr) . l:prefix . l:name
  let l:link = zettel#vimwiki#format_search_link(l:target, l:title)

  " replace the [[ left by the mapping with the link (same as wiki_search)
  let l:line = getline('.')
  let l:caret = col('.')
  call setline('.', strpart(l:line, 0, l:caret - 2) . l:link . strpart(l:line, l:caret))
  silent! update

  " open the new note in its own tab so the parent stays untouched in this one;
  " 'tab split' keeps a wiki buffer in the new tab, so zettel_new still opens
  " the note through vimwiki and keeps its navigation commands working
  tab split
  call zettel#vimwiki#zettel_new(l:title, l:variables)
endfunction
