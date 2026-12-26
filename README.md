personal dot files

- requirements
    - neovim (0.12+, the config uses `vim.pack` and `vim.lsp.config`)
        - $ brew install tree-sitter-cli ripgrep fd lazygit
        - clangd: ships with the Xcode command line tools
        - mason installs the rest of the language servers and formatters on
          first launch; `:Mason` shows what it has

- neovim layout
    - `init.lua` loads `lua/config/*` in order
    - `keymaps.lua`    every global mapping (LSP ones are in `lsp.lua`, they
                       only exist once a server attaches)
    - `options.lua`    editor options
    - `autocmds.lua`   yank highlight, autopairs, restore cursor position
    - `plugins.lua`    the single `vim.pack.add()` call, then oil + telescope
    - `lsp.lua`        mason, servers, diagnostics, LSP keymaps
    - `completion.lua` blink.cmp
    - `format.lua`     conform; format-on-save is off, `<leader>uf` toggles it
    - `editor.lua`     snacks, which-key, gitsigns, flash, trouble, mini.*
    - `statusline.lua` hand-rolled statusline

- vscode / vscodium
    - stow these with `--no-folding` so only the config files get linked and
      the editor's caches and state stay out of the repo:
        - $ stow --no-folding vscode vscodium
    - linux reads ~/.config/Code and ~/.config/VSCodium natively
    - macOS hardcodes ~/Library/Application Support/VSCodium, so on a new mac
      move it under ~/.config once (quit VSCodium first, before stowing):
        - $ d=~/Library/Application\ Support/VSCodium
        - $ mv "$d" ~/.config/VSCodium && ln -s ~/.config/VSCodium "$d"
        - $ rm ~/.config/VSCodium/User/settings.json   (stow won't overwrite it)

- tern
    - only `settings.json` is tracked; daemon, session, and cache state stays
      machine-local in `~/.config/tern`
    - preserve an existing config and link it into place:
        - $ stow --adopt --no-folding tern

- ghostty
    - `config` plus `tabs.css`, which makes the selected tab black and the
      others grey; `omarchy restart terminal` applies edits to open windows
    - on a new machine, move aside an existing `~/.config/ghostty/config`
      first, then link:
        - $ stow --no-folding --target="$HOME" ghostty

- hyprland input / trackpad (Omarchy)
    - `hypr-input/.config/hypr/input.lua` holds the 'real' settings:
      natural scrolling, clickfinger, per-app scroll speeds, three-finger
      workspace swipes, and device-specific pointer speed/acceleration.
    - Brave's `brave_scroll = 0.10` is the shared reference for the listed
      Chromium/Electron apps, including Claude, ChatGPT, Obsidian, native
      Discord/Vesktop, and Brave/Chrome/Chromium web apps. The old Discord-only
      exception is covered by the general browser-app rule.
    - Other app values are intentional toolkit/scroll-distance compensation:
      Spotify 0.15, Evince/Xournal++ 0.20, Code 0.30, Files 0.45, Zed 0.55,
      Alacritty/Kitty/Foot 0.80, Tern 1.00; unmatched apps keep the 0.25 default.
      Equal numbers do not guarantee equal on-screen travel. Live settings are
      verified; perceived cross-app consistency still needs a swipe comparison.
    - The Logitech G305 X SL has a separate pointer sensitivity of -0.3;
      trackpad pointer acceleration and mouse wheel settings are independent.
    - restore on an Omarchy install from `~/stowdots`:
        - back up and move aside an existing `~/.config/hypr/input.lua` first;
          `--adopt` would import that machine's settings over the saved version.
        - $ stow --no-folding --target="$HOME" hypr-input
        - the main Hyprland config must load `require("hypr.input")` after
          Omarchy's defaults.
    - Framework 13 touchpad device: `pixa3854:00-093a:0274-touchpad`.
