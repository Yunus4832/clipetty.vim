if exists('g:loaded_clipetty') || !has('clipboard_provider') || has('gui_running')
  finish
endif
let g:loaded_clipetty = 1
let v:clipproviders['clipetty'] = {
      \ 'available': {-> !has('gui_running') && exists('*base64_encode') && exists('*echoraw')},
      \ 'copy': {'+': 'clipetty#copy', '*': 'clipetty#copy'},
      \ 'paste': {'+': 'clipetty#paste', '*': 'clipetty#paste'},
      \ }
if &clipmethod =~# '\<clipetty\>'
  clipreset
endif
