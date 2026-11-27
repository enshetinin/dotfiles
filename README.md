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

One visual language for the whole workspace: a quiet dark interface (light variant
included) in the spirit of Linear, Vercel and Raycast.

| Token      | Dark      | Light     | Used for                                  |
|------------|-----------|-----------|-------------------------------------------|
| background | `#101114` | `#FAFAFB` | editor, terminal                          |
| surface    | `#1B1D22` | `#F1F2F5` | popups, menus, pickers                    |
| raised     | `#24272D` | `#E6E8EC` | selected item, mode pill                  |
| border     | `#2C3038` | `#D9DCE2` | hairlines, ANSI 0                         |
| foreground | `#D8DCE3` | `#262A31` | text                                      |
| muted      | `#7D8490` | `#6B717D` | comments, metadata, ANSI 8                |
| accent     | `#8DAEF5` | `#3D68D8` | focus: cursor, selection, prompt, matches |

Where the colors live:

- `ghostty/.config/ghostty/themes/graphite-{dark,light}`: the 16 ANSI colors.
  The prompt (p10k), fzf, lazygit, bat and eza only use ANSI indices, so they
  follow these files and switch with macOS light/dark automatically.
- `nvim/.config/nvim/colors/graphite.lua`: the same hex values for Neovim (it also
  sets `:terminal`'s palette and, through snacks, lazygit inside Neovim).

Change a color in both places and everything stays in sync.

---

## Dependencies needed:

```bash
brew install git stow neovim lazygit ripgrep llvm fzf bat eza
brew install --cask ghostty
```

Install Rust with **rustup**, then install the required components:

```bash
rustup update stable
rustup components add \
    rust-analyzer \
    rust-src \
    rustfmt \
    clippy
```

For C# / .NET, install the [.NET SDK](https://dotnet.microsoft.com/download)
(10 or newer), then the global tools:

```bash
dotnet tool install -g EasyDotnet                          # easy-dotnet server
dotnet tool install -g roslyn-language-server --prerelease # C# LSP
dotnet tool install -g csharpier                           # formatter (projects that use it)
dotnet tool install -g dotnet-ef                           # EF Core migrations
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
