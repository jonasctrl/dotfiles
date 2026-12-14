{
  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      "com.apple.swipescrolldirection" = false;
    };

    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.0;
      tilesize = 46;
      show-recents = false;

      # Group windows by application in Mission Control; otherwise aerospace's
      # corner-stashed windows make all thumbnails unreadably small.
      expose-group-apps = true;
    };

    # Turns off "Displays have separate Spaces". AeroSpace recommends one
    # Space across all monitors because separate Spaces cause focus bugs.
    spaces.spans-displays = true;

    finder.FXPreferredViewStyle = "Nlsv";

    controlcenter.BatteryShowPercentage = true;

    WindowManager = {
      EnableTiledWindowMargins = false;
      EnableTopTilingByEdgeDrag = false;
    };

    CustomUserPreferences = {
      # Replaces the whole dict: unlisted shortcuts reset to macOS defaults on switch.
      "com.apple.symbolichotkeys".AppleSymbolicHotKeys = {
        # Disable built-in Spotlight.
        "64".enabled = false;
      };
      "com.raycast.macos" = {
        # Enable Raycast cmd+space shortcut.
        raycastGlobalHotkey = "Command-49";
      };
      "com.knollsoft.Rectangle" = {
        launchOnLogin = true;
        hideMenubarIcon = true;
        allowAnyShortcut = true;
        gapSize = 26;
        # Shortcut for max window: cmd+opt+return
        maximize = { keyCode = 36; modifierFlags = 1572864; };
      };

      # The theme is rex/themes/Ayu, imported once with client.theme.import,
      # because Rex selects an imported theme by an ID it generates.
      "com.superlogical.rex" = {
        "Workspace.terminalFontName" = "MesloLGS Nerd Font Mono";
        "Workspace.terminalFontPointSize" = 14.0;
        "Workspace.terminalAllowsLigatures" = false;
        # 0 turns cursor blinking off.
        "Workspace.terminalCursorBlinkIntervalMilliseconds" = 0;
        # Unfocused panes draw at full opacity instead of dimming.
        "Workspace.inactivePaneContentOpacity" = 1.0;
        "Workspace.inactivePaneSurfaceOpacity" = 1.0;
      };
    };
  };
}
