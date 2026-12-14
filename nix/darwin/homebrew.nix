{ config, user, ... }:

{
  nix-homebrew = {
    enable = true;
    inherit user;
    autoMigrate = true;
    enableZshIntegration = false;
  };

  homebrew = {
    enable = true;
    onActivation = {
      cleanup = "zap";
      # IMPORTANT: Brew is not snapshotted; every switch updates and upgrades to latest.
      autoUpdate = true;
      upgrade = true;
      # Activation drops XDG_CONFIG_HOME, which splits brew tap trust between two files.
      extraEnv.XDG_CONFIG_HOME = "${config.users.users.${user}.home}/.config";
    };

    taps = [
      "datawire/blackbird"   # telepresence (k8s)
      "metalbear-co/mirrord" # mirrord      (k8s)
      "minio/stable"         # mc (MinIO client)
      "nats-io/nats-tools"   # nats CLI
      "nikitabobko/tap"      # aerospace
    ];

    brews = [
      "colima"
      "docker"
      "docker-buildx"
      "docker-compose"
      "go-size-analyzer"
      "mariadb"
      "minio/stable/mc"
      "merve"
      "metalbear-co/mirrord/mirrord"
      "mole"
      "nats-io/nats-tools/nats"
      "redis"
      "datawire/blackbird/telepresence"
      "xcodegen"
    ];

    casks = [
      "nikitabobko/tap/aerospace"
      "android-studio"
      "anki"
      "bitwarden"
      "brave-browser"
      "bruno"
      "claude"
      "copilot-cli"
      "dbeaver-community"
      "excalidrawz"
      "font-meslo-lg-nerd-font"
      "ghostty"
      "keymapp"
      "nordlayer"
      "obs"
      "obsidian"
      "raycast"
      "rectangle"
      "rex-app"
      "slack"
      "spotify"
      "the-unarchiver"
      "visual-studio-code"
      "zen"
    ];
  };
}
