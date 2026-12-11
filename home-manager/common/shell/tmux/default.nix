{
  enableSocklink ? false,
}:
{
  pkgs,
  lib,
  config,
  hostname,
  ...
}:
let
  configFiles = import ../../../config-files.nix {
    inherit
      pkgs
      config
      hostname
      ;
  };
in
{
  imports = lib.optional enableSocklink ./socklink;

  programs = {
    tmux = {
      enable = true;
      shell = "${pkgs.zsh}/bin/zsh";
      terminal = "tmux-256color";
      baseIndex = 1;
      keyMode = "vi";
      prefix = "C-s";
      mouse = true;
      historyLimit = 100000;
      escapeTime = 10;
      aggressiveResize = false;
      focusEvents = true;
      extraConfig = ''
        set-option -as terminal-features 'xterm-256color:RGB:extkeys'
        set-option -as terminal-features 'wezterm:RGB:extkeys'
        set-option -s extended-keys on
        set-option -s extended-keys-format csi-u
        set-option -s set-clipboard on
        set-option -g set-titles on
        bind-key w split-window -h -c "#{pane_current_path}"
        bind-key v split-window -v -c "#{pane_current_path}"
        bind-key h select-pane -L
        bind-key j select-pane -D
        bind-key k select-pane -U
        bind-key l select-pane -R
        bind-key -T edit-mode-vi WheelUpPane send-keys -X scroll-up
        bind-key -T edit-mode-vi WheelDownPane send-keys -X scroll-down
        bind-key r source-file $XDG_CONFIG_HOME/tmux/tmux.conf \; display "Reloaded"
        set-option -g display-panes-time 2147483647
        set-option -g message-command-style bg=black,fg=cyan
        set-option -g message-style         bg=black,fg=cyan
        set-option -g renumber-windows on
        set-window-option -g remain-on-exit off
        set-window-option -g monitor-bell on
        set-window-option -g monitor-activity off
        set-option -g bell-action any
        set-option -g visual-bell off
        set -g allow-passthrough on
        source-file "${config.xdg.configHome}/tmux/tmux-style.conf"
        run-shell ${pkgs.tmuxPlugins.cpu.rtp}
        run-shell ${pkgs.tmuxPlugins.pain-control.rtp}
        run-shell ${pkgs.tmuxPlugins.prefix-highlight.rtp}
      '';
    };
  };

  home.packages = with pkgs; [ bc ];

  xdg.configFile = with configFiles.dotConfigs; tmux;
}
