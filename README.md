# Dotfiles

> [!NOTE]
> This's my personal configuration setup, the one that works on my machine. Check well if you are going to use it on yours


This is my personal dotfiles configs.
I don't like a complex systems for my personal use, so i try to make things simple and easy to mantain. The complex systems distract me a lot.

All i want is a terminal and clear minimalistic interface to interact with.

So the minimal here is a minimal configuration for:

- Neovim
- Ghostty
- Fastfetch
- Zsh (+ Powerlevel10k prompt)
- Lazygit

Everything is managed by GNU Stow

```mermaid
flowchart TD
    A[dotfiles/] --> B[nvim/]
    A --> D[ghostty/]

    B --> B1[".config/"]
    B1 --> B2[nvim/]

    D --> D1[".config/"]
    D1 --> D2[ghostty/]
    D2 --> D3[config]
```
        
Each directory is independent Stow package

---

## Graphite

A dark and light palette for Ghostty and its terminal tools.

| Token      | Dark      | Light     | Used for                                  |
|------------|-----------|-----------|-------------------------------------------|
| background | `#101114` | `#FAFAFB` | editor, terminal                          |
| surface    | `#1B1D22` | `#F1F2F5` | popups, menus, pickers                    |
| raised     | `#24272D` | `#E6E8EC` | selected item, mode pill                  |
| border     | `#2C3038` | `#D9DCE2` | hairlines, ANSI 0                         |
| foreground | `#D8DCE3` | `#262A31` | text                                      |
| muted      | `#7D8490` | `#6B717D` | comments, metadata, ANSI 8                |
| accent     | `#8DAEF5` | `#3D68D8` | focus: cursor, selection, prompt, matches |

The 16 ANSI colors live in `ghostty/.config/ghostty/themes/graphite-{dark,light}`.
The prompt (p10k), fzf, lazygit, bat and eza follow the terminal palette and
switch with macOS light/dark automatically.

Neovim uses Gruvbox. See [the Neovim configuration](nvim/.config/nvim/README.md).

---

## Dependencies needed:

```bash
brew install git stow neovim lazygit ripgrep fzf bat eza
brew install --cask ghostty
```

## Clonse repository

```bash
git clone <repo-url> "$HOME/dotfiles"
cd "$HOME/dotfiles"
```

## Create the symlinks

```bash
stow --verbose --target="$HOME" \
    nvim ghostty zsh lazygit fastfetch
```

`zsh` also links `~/.p10k.zsh` and `lazygit` links
`~/Library/Application Support/lazygit/config.yml`: move any existing file
out of the way first, Stow won't overwrite it.
