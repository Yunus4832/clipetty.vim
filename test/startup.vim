" Run with test/init.vim and --cmd to set the desired startup policy.
call assert_true(has_key(v:clipproviders, 'clipetty'))
call assert_equal(g:expected_method, &clipmethod)
if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr')
  cquit
endif
qa!
