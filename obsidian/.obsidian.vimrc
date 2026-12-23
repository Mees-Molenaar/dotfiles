" Obsidian Vimrc Support (CodeMirror, not Neovim)
set clipboard=unnamedplus
unmap <Space>
nmap <Esc> :nohlsearch<CR>

" Search and navigation
" Keep native Ctrl-D / Ctrl-U half-page motions; free Ctrl-D in hotkeys.json.
nmap <C-o> :obcommand<Space>app:go-back<CR>
nmap <C-i> :obcommand<Space>app:go-forward<CR>
nmap <Space>sf :obcommand<Space>switcher:open<CR>
nmap <Space>s. :obcommand<Space>switcher:open<CR>
nmap <Space>sg :obcommand<Space>global-search:open<CR>
vmap <Space>sg :obcommand<Space>global-search:open<CR>
nmap <Space>sw viw<Space>sg
nmap <Space>/ :obcommand<Space>editor:open-search<CR>
" Desktop Obsidian has no native tab picker.
nmap <Space><Space> :obcommand<Space>workspace:next-tab<CR>
nmap gd :obcommand<Space>editor:follow-link<CR>
nmap gr :obcommand<Space>backlink:open<CR>
nmap <Space>rn :obcommand<Space>workspace:edit-file-title<CR>
nmap <Space>ds :obcommand<Space>outline:open<CR>

" Notes (select text with v or V before extracting)
nmap <Space>nn :obcommand<Space>file-explorer:new-file<CR>
nmap <Space>nd :obcommand<Space>daily-notes<CR>
nmap <Space>nm :obcommand<Space>file-explorer:move-file<CR>
vmap <Space>ne :obcommand<Space>note-composer:split-file<CR>
nmap <Space>nt :obcommand<Space>insert-template<CR>
nmap <Space>nr :obcommand<Space>random-note<CR>
nmap <Space>nl :obcommand<Space>outgoing-links:open<CR>
nmap <Space>nb :obcommand<Space>backlink:open<CR>

" Toggles (Ctrl-E to return from reading view)
nmap <Space>tp :obcommand<Space>markdown:toggle-preview<CR>
nmap <Space>tl :obcommand<Space>app:toggle-left-sidebar<CR>
nmap <Space>tr :obcommand<Space>app:toggle-right-sidebar<CR>
