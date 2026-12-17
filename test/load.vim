" Load for this Vim process only, after the user's normal vimrc.
execute 'set runtimepath^=' . fnameescape(expand('<sfile>:p:h:h'))
runtime plugin/clipetty.vim
if !exists("g:loaded_clipetty")
  finish
endif
set clipboard=unnamedplus
set clipmethod=clipetty
