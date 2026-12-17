function! clipetty#sequence(reg, type, lines) abort
  let data = str2blob(a:lines + (a:type ==# 'V' ? [''] : []))
  let limit = get(g:, 'clipetty_max_bytes', 0)
  if limit > 0 && len(data) > limit
    return ''
  endif
  let target = a:reg ==# '*' ? 'p' : 'c'
  let seq = "\e]52;" . target . ';' . base64_encode(data) . "\e\\"
  let depth = get(g:, 'clipetty_tmux_depth', empty($TMUX) ? 0 : 1)
  if type(depth) != v:t_number || depth < 0 || depth > 8
    throw 'clipetty: g:clipetty_tmux_depth must be between 0 and 8'
  endif
  for i in range(depth)
    let seq = "\ePtmux;" . substitute(seq, "\e", "\e\e", 'g') . "\e\\"
  endfor
  return seq
endfunction

function! clipetty#copy(reg, type, lines) abort
  let seq = clipetty#sequence(a:reg, a:type, a:lines)
  if empty(seq)
    echohl WarningMsg
    echomsg 'clipetty: selection exceeds g:clipetty_max_bytes'
    echohl None
    return
  endif
  call echoraw(seq)
endfunction

" Query on paste because the attached client can change while Vim stays open.
function! s:display() abort
  if empty($TMUX)
    return empty($SSH_CONNECTION) ? $WAYLAND_DISPLAY : ''
  endif
  if empty($TMUX_PANE) || !executable('tmux')
    return ''
  endif
  let cmd = 'tmux show-environment -t ' . shellescape($TMUX_PANE)
  silent let ssh = systemlist(cmd . ' SSH_CONNECTION 2>/dev/null')
  if v:shell_error || get(ssh, 0, '') =~# '^SSH_CONNECTION=.'
    return ''
  endif
  silent let wl = systemlist(cmd . ' WAYLAND_DISPLAY 2>/dev/null')
  return v:shell_error ? '' : matchstr(get(wl, 0, ''), '^WAYLAND_DISPLAY=\zs.*')
endfunction

function! clipetty#paste(reg) abort
  let display = s:display()
  if !empty(display) && executable('wl-paste')
    let cmd = 'env WAYLAND_DISPLAY=' . shellescape(display) . ' wl-paste --no-newline'
    silent let data = system(cmd . (a:reg ==# '*' ? ' --primary' : ''))
    if v:shell_error
      return v:null
    endif
    let lines = split(data, "\n", 1)
    if data =~# "\n$"
      call remove(lines, -1)
      return ['V', lines]
    endif
    return ['v', lines]
  endif
  if get(g:, 'clipetty_osc52_paste', 0) && empty($TMUX)
    if !has_key(v:clipproviders, 'osc52')
      packadd osc52
    endif
    let Paste = get(get(v:clipproviders.osc52, 'paste', {}), a:reg, v:null)
    if type(Paste) == v:t_func
      return Paste(a:reg)
    endif
  endif
  return v:null
endfunction
