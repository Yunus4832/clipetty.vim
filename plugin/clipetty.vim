if exists('g:loaded_clipetty') || !has('clipboard_provider') || has('gui_running')
  finish
endif
let g:loaded_clipetty = 1
let v:clipproviders['clipetty'] = {
      \ 'available': {-> !has('gui_running') && exists('*base64_encode') && exists('*echoraw')},
      \ 'copy': {'+': 'clipetty#copy', '*': 'clipetty#copy'},
      \ 'paste': {'+': 'clipetty#paste', '*': 'clipetty#paste'},
      \ }

" Leave non-default provider choices alone.
let s:default_method = has('unix') ? 'wayland,x11' : (has('vms') ? 'x11' : '')
if get(g:, 'clipetty_auto_enable', 1) && &clipmethod ==# s:default_method
      \ && v:clipproviders.clipetty.available()
  set clipmethod=clipetty
endif
