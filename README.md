# dotfiles

Powered by [chezmoi](https://www.chezmoi.io/) and [mise](https://mise.jdx.dev/).

## New machine setup

1. Run the bootstrap script:

   ```bash
   wget -qO- https://raw.githubusercontent.com/thewalterman/dotfiles/main/install.sh | bash
   ```

2. Reboot.

3. Apply dotfiles (requires an SSH key authorized on GitHub for this account):

   ```bash
   mise x chezmoi -- chezmoi init --apply git@github.com:thewalterman/dotfiles.git
   ```

4. Let mise install all tools:

   ```bash
   mise install
   ```

5. Open Neovim and wait for plugins to install:

   ```bash
   nvim
   ```
