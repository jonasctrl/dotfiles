{ config, lib, pkgs, local, ... }:

{
  imports = [ ./zsh.nix ];

  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
    zoxide
    bat
    gh
    lazydocker
    neovim
    tree-sitter
    stylua
    prettier
    k9s
    btop
    htop
    imagemagick
    graphviz
    nmap
    xh
    shfmt
    semgrep
    jq
    sd
    parallel
    tmux
    mise
    uv
    poetry
    pnpm
    nh
    yazi
    zsh-autosuggestions
    zsh-fzf-tab
  ];

  home.sessionVariables = {
    NH_DARWIN_FLAKE = "$HOME/.config#darwin";
  };

  programs.git = {
    enable = true;
    settings.user.name = local.gitName;
    settings.user.email = local.gitEmail;
    settings.pull.rebase = false;
    settings.push.autoSetupRemote = true;
    # settings.fetch.prune = true;
    # settings.merge.conflictStyle = "zdiff3";
    settings.rerere.enabled = true;
    settings.help.autocorrect = "prompt";
    ignores = [
      ".DS_Store"
      "._*"
      ".Trashes"
      ".vscode"
      ".idea"
      "*.swp"
      "*~"
      ".direnv/"
      ".claude"
      ".codegraph"
      ".scratch"
    ];
  };

  home.file.".claude/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/claude/settings.json";

  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/agents/AGENTS.md";

  home.activation.tmuxPlugins = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    TPM_DIR="$HOME/.config/tmux/plugins/tpm"
    if [ ! -d "$TPM_DIR" ]; then
      run ${pkgs.git}/bin/git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM_DIR" \
        && run env TERM=xterm-256color PATH="${pkgs.tmux}/bin:$PATH" "$TPM_DIR/bin/install_plugins" \
        || echo "tmux TPM bootstrap incomplete; run 'prefix + I' in tmux later"
    fi
  '';
}
