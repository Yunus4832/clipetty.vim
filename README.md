# clipetty.vim

为终端 Vim 提供系统剪贴板访问。复制通过 OSC 52 发往当前终端，在 tmux 内自动封装一次 DCS。读取本地 Wayland 剪贴板时，插件按需查询窗格所属会话的环境，避免沿用旧 SSH 窗格里的显示器信息。

需要 Vim9 脚本、`+clipboard_provider`、`v:clipproviders`、`clipmethod`、`str2blob()`、`base64_encode()` 和 `echoraw()`（已测试 Vim 9.2）。缺少任一必要接口时插件直接退出，不修改剪贴板配置。终端需允许 OSC 52 写入。tmux 需要开启 `allow-passthrough`。读取 Wayland 剪贴板需要 `wl-paste`。

## 临时试用

在项目根目录运行 `vim -S test/load.vim`，保留原 vimrc，仅对本次 Vim 进程生效。用 `:echo v:clipmethod` 查看当前提供程序。

## 使用 vim-plug 安装

在 plug#begin 和 plug#end 之间加入

```vim
Plug 'Yunus4832/clipetty.vim'
```

在 plug#end 之后设置默认寄存器

```vim
set clipboard=unnamedplus
```

终端 Vim 加载插件时，若 `clipmethod` 仍是平台默认值，插件会自动选用 `clipetty`。设置 `let g:clipetty_auto_enable = 0` 可只注册而不自动启用。

`yy` 复制整行，选中文本后用 `y` 复制选区。使用 `"+` 访问系统剪贴板，`"*` 访问主选区。设为 unnamedplus 后，删除等更新无名寄存器的操作也可能写入剪贴板。

## 限制

- OSC 52 回读默认关闭。终端直连时可用 `let g:clipetty_osc52_paste = 1` 开启。tmux 远程会话可用终端粘贴快捷键。读取不可用时保留 Vim 寄存器原值。
- tmux 内按会话环境判断读取位置。多个客户端同时连接时，会话环境可能只反映最近连接的客户端，终端输出也可能到达多个客户端。
- 终端可能限制 OSC 52 长度或禁止写入。插件无法得知终端是否接受了请求。
- SSH 外侧还有 tmux 时需要手动指定透传层数。配置详见 [帮助](doc/clipetty.txt)。

## 测试

```sh
vim -Nu test/init.vim -i NONE -es -S test/test.vim
vim -Nu test/init.vim -i NONE -es --cmd "let g:clipetty_auto_enable = 0" -S test/startup.vim
vim -Nu test/init.vim -i NONE -es --cmd "set clipmethod=x11" -S test/startup.vim
```

自动测试验证编码、寄存器、换行、嵌套封装、长度限制和远程读取策略，不写系统剪贴板。手工验证可在支持 OSC 52 的终端以及 tmux 中分别运行临时试用命令，复制中文整行和部分选区，在另一个终端用 `wl-paste -n` 检查结果。重新连接 tmux 后，在同一个 Vim 中重复操作。
