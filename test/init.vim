set nocompatible
let g:expected_method = &clipmethod
execute 'set runtimepath^=' . fnameescape(expand('<sfile>:p:h:h'))
set clipboard=unnamedplus
