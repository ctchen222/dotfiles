# Zsh configuration

These files are copied from the current local macOS shell setup:

- `.zshenv`
- `.zprofile`
- `.zshrc`
- `.p10k.zsh` (Powerlevel10k prompt)

From the root of this repository, install them in the home directory with:

```sh
ln -sfn "$(pwd)/zsh/.zshenv" "$HOME/.zshenv"
ln -sfn "$(pwd)/zsh/.zprofile" "$HOME/.zprofile"
ln -sfn "$(pwd)/zsh/.zshrc" "$HOME/.zshrc"
ln -sfn "$(pwd)/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
```

These commands replace existing symlinks. Back up regular files before replacing them.
Some entries refer to tools and paths installed on this Mac, such as Homebrew,
OrbStack, Java 21, Google Cloud SDK, and Windsurf. Review those paths and install
the corresponding tools on another machine before using this setup.
