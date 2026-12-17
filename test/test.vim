call assert_equal('clipetty', v:clipmethod)
let g:clipetty_tmux_depth = 0
let plain = "\e]52;c;YWJjCg==\e\\"
call assert_equal(plain, clipetty#sequence('+', 'V', ['abc']))
call assert_equal("\e]52;p;5Lit\e\\", clipetty#sequence('*', 'v', ['中']))
call assert_equal("\e]52;c;YQpi\e\\", clipetty#sequence('+', 'v', ['a','b']))
call assert_equal("\e]52;c;YQoK\e\\", clipetty#sequence('+', 'V', ['a','']))
defcompile clipetty#copy
let g:clipetty_tmux_depth = 1
let wrapped = "\ePtmux;\e\e]52;c;YWJjCg==\e\e\\\e\\"
call assert_equal(wrapped, clipetty#sequence('+', 'V', ['abc']))
let g:clipetty_tmux_depth = 2
call assert_equal(wrapped, substitute(clipetty#sequence('+','V',['abc'])[7:-3], "\e\e", "\e", 'g'))
let g:clipetty_max_bytes = 3
call assert_equal('', clipetty#sequence('+', 'V', ['abc']))
call assert_notequal('', clipetty#sequence('+', 'v', ['中']))
let $TMUX = ''
let $SSH_CONNECTION = 'remote'
call assert_true(clipetty#paste('+') is v:null)
if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr')
  cquit
endif
qa!
