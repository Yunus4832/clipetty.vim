def clipetty#sequence(reg: string, kind: string, lines: list<string>): string
  var data = str2blob(lines + (kind ==# 'V' ? [''] : []))
  var limit = get(g:, 'clipetty_max_bytes', 0)
  if limit > 0 && len(data) > limit
    return ''
  endif
  var target = reg ==# '*' ? 'p' : 'c'
  var seq = "\e]52;" .. target .. ';' .. base64_encode(data) .. "\e\\"
  var depth = get(g:, 'clipetty_tmux_depth', empty($TMUX) ? 0 : 1)
  if type(depth) != v:t_number || depth < 0 || depth > 8
    throw 'clipetty: g:clipetty_tmux_depth must be between 0 and 8'
  endif
  for i in range(depth)
    seq = "\ePtmux;" .. substitute(seq, "\e", "\e\e", 'g') .. "\e\\"
  endfor
  return seq
enddef

def clipetty#copy(reg: string, kind: string, lines: list<string>)
  var seq = clipetty#sequence(reg, kind, lines)
  if empty(seq)
    echohl WarningMsg
    echomsg 'clipetty: selection exceeds g:clipetty_max_bytes'
    echohl None
    return
  endif
  echoraw(seq)
enddef

" Query on paste because the attached client can change while Vim stays open.
def s:Display(): string
  if empty($TMUX)
    return empty($SSH_CONNECTION) ? $WAYLAND_DISPLAY : ''
  endif
  if empty($TMUX_PANE) || !executable('tmux')
    return ''
  endif
  var cmd = 'tmux show-environment -t ' .. shellescape($TMUX_PANE)
  silent var ssh = systemlist(cmd .. ' SSH_CONNECTION 2>/dev/null')
  if v:shell_error || get(ssh, 0, '') =~# '^SSH_CONNECTION=.'
    return ''
  endif
  silent var wl = systemlist(cmd .. ' WAYLAND_DISPLAY 2>/dev/null')
  return v:shell_error ? '' : matchstr(get(wl, 0, ''), '^WAYLAND_DISPLAY=\zs.*')
enddef

def clipetty#paste(reg: string): any
  var display = s:Display()
  if !empty(display) && executable('wl-paste')
    var cmd = 'env WAYLAND_DISPLAY=' .. shellescape(display) .. ' wl-paste --no-newline'
    silent var data = system(cmd .. (reg ==# '*' ? ' --primary' : ''))
    if v:shell_error
      return null
    endif
    var lines = split(data, "\n", 1)
    if data =~# "\n$"
      remove(lines, -1)
      return ['V', lines]
    endif
    return ['v', lines]
  endif
  if get(g:, 'clipetty_osc52_paste', 0) && empty($TMUX)
    if !has_key(v:clipproviders, 'osc52')
      silent! packadd osc52
    endif
    var Paste = get(get(get(v:clipproviders, 'osc52', {}), 'paste', {}), reg, null)
    if type(Paste) == v:t_func
      return Paste(reg)
    endif
  endif
  return null
enddef
