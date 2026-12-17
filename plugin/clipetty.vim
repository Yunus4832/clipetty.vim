if exists('g:loaded_clipetty') || has('gui_running') || !has('vim9script')
      \ || !has('clipboard_provider') || !exists('v:clipproviders') || !exists('+clipmethod')
      \ || !exists('*str2blob') || !exists('*base64_encode') || !exists('*echoraw')
  finish
endif
let g:loaded_clipetty = 1
let v:clipproviders['clipetty'] = {
      \ 'available': {-> !has('gui_running')},
      \ 'copy': {'+': 'clipetty#copy', '*': 'clipetty#copy'},
      \ 'paste': {'+': 'clipetty#paste', '*': 'clipetty#paste'},
      \ }

" Leave non-default provider choices alone.
let s:default_method = has('unix') ? 'wayland,x11' : (has('vms') ? 'x11' : '')
if get(g:, 'clipetty_auto_enable', 1) && &clipmethod ==# s:default_method
  set clipmethod=clipetty
endif
