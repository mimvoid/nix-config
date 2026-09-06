{ pkgs, config, ... }:
let
  historyIgnore = [
    "ls" "la" "ll" "eza"
    ".." "..." "z" "-"
    "yazi" "yy"
    "nhos" "nhh"
    "exit"
    "lg"
  ];

  plugins = {
    zsh-autopair = {
      directory = "${pkgs.zsh-autopair}/share/zsh/zsh-autopair";
      file = "autopair.zsh";
    };
    zsh-nix-shell = {
      directory = "${pkgs.zsh-nix-shell}/share/zsh-nix-shell";
      file = "nix-shell.plugin.zsh";
    };
    zsh-vi-mode = {
      directory = "${pkgs.zsh-vi-mode}/share/zsh-vi-mode";
      file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
    };
    zsh-help = {
      directory = "${pkgs.voids.zsh-help}";
      file = "zsh-help.plugin.zsh";
    };
  };
in
{
  files.".profile".text = /* bash */ ''
    # Only execute once per shell.
    if [ -n "$__HOME_PROFILE_SOURCED" ]; then return; fi
    export __HOME_PROFILE_SOURCED=1

    # Compatibility with home manager
    [[ -f ~/.nix-profile/etc/profile.d/hm-session-vars.sh ]] && . ~/.nix-profile/etc/profile.d/hm-session-vars.sh
    . ${config.environment.loadEnv}
    . ${./shells/profile.sh}
  '';

  ## bash

  # Include .profile and .bashrc if they exist.
  files.".bash_profile".text = /* bash */ ''
    [[ -f ~/.profile ]] && . ~/.profile
    [[ -f ~/.bashrc ]] && . ~/.bashrc
  '';
  files.".bashrc".text = /* bash */ ''
    # Commands that should be applied only for interactive shells.
    [[ $- == *i* ]] || return

    HISTFILESIZE=10000
    HISTSIZE=10000
    HISTIGNORE=${builtins.concatStringsSep ":" historyIgnore}

    if [[ ! -v BASH_COMPLETION_VERSINFO ]]; then
      . "${pkgs.bash-completion}/etc/profile.d/bash_completion.sh"
    fi

    shopt -s \
      histappend \
      extglob \
      globstar \
      cdspell \
      autocd \
      checkwinsize \
      checkjobs

    . ${./shells/aliases.sh}

    if [[ :$SHELLOPTS: =~ :(vi|emacs): ]]; then
      command -v fzf >/dev/null && eval "$(fzf --bash)"
      command -v navi >/dev/null && eval "$(navi widget bash)"
    fi

    if test -n "$KITTY_INSTALLATION_DIR"; then
      export KITTY_SHELL_INTEGRATION="no-rc no-cursor"
      source "$KITTY_INSTALLATION_DIR/shell-integration/bash/kitty.bash"
    fi

    command -v direnv >/dev/null && eval "$(direnv hook bash)"
    command -v zoxide >/dev/null && eval "$(zoxide init bash)"
    command -v oh-my-posh >/dev/null && eval "$(oh-my-posh init bash --config '${./ohmyposh/config.yaml}')"
  '';

  ## zsh

  files.".zshenv".text = "source ${config.xdg.config.directory}/zsh/.zshenv";
  xdg.config.files."zsh/.zprofile".source = ./shells/profile.sh;
  xdg.config.files."zsh/.zshenv".text = ''
    [[ -f ~/.profile ]] && . ~/.profile

    # Only source once.
    if [[ -z "''${__ZSH_VI_MODE_SESS_VARS_SOURCED-}" ]]; then
      export __ZSH_VI_MODE_SESS_VARS_SOURCED=1
      export ZVM_CURSOR_STYLE_ENABLED=false
      export ZVM_VI_HIGHLIGHT_FOREGROUND="yellow"
      export ZVM_VI_HIGHLIGHT_BACKGROUND="black"
    fi

    export ZDOTDIR="${config.xdg.config.directory}/zsh"
  '';

  xdg.config.files."zsh/plugins/zsh-autopair".source = plugins.zsh-autopair.directory;
  xdg.config.files."zsh/plugins/zsh-nix-shell".source = plugins.zsh-nix-shell.directory;
  xdg.config.files."zsh/plugins/zsh-vi-mode".source = plugins.zsh-vi-mode.directory;
  xdg.config.files."zsh/plugins/zsh-help".source = plugins.zsh-help.directory;

  xdg.config.files."zsh/.zshrc".text = ''
    typeset -U path cdpath fpath manpath
    for profile in ''${(z)NIX_PROFILES}; do
      fpath+=($profile/share/zsh/site-functions $profile/share/zsh/$ZSH_VERSION/functions $profile/share/zsh/vendor-completions)
    done

    HELPDIR="${pkgs.zsh}/share/zsh/$ZSH_VERSION/help"

    # Set shell options
    set_opts=(
      autocd
      correct # offer to correct mistyped commands
      HIST_FCNTL_LOCK HIST_EXPIRE_DUPS_FIRST HIST_FIND_NO_DUPS HIST_IGNORE_ALL_DUPS
      HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_SAVE_NO_DUPS SHARE_HISTORY
      NO_APPEND_HISTORY NO_EXTENDED_HISTORY
    )
    for opt in "''${set_opts[@]}"; do
      setopt "$opt"
    done
    unset opt set_opts

    # Add plugins to PATH and fpath, and source them
    ${builtins.concatStringsSep "\n" (
      builtins.attrValues (
        builtins.mapAttrs (
          name: value:
          let
            plugin-dir = "${config.xdg.config.directory}/zsh/plugins/${name}";
          in
          ''
            path+="${plugin-dir}"
            fpath+="${plugin-dir}"

            [[ -f "${plugin-dir}/${value.file}" ]] && source "${plugin-dir}/${value.file}"
          ''
        ) plugins
      )
    )}

    HISTSIZE="10000"
    SAVEHIST="10000"
    HISTORY_IGNORE='(${builtins.concatStringsSep "|" historyIgnore})'
    HISTFILE="$XDG_STATE_HOME/zsh/.zsh_history"
    mkdir -p "$(dirname "$HISTFILE")"

    # Expand aliases with TAB
    zstyle ':completion:*' completer _expand_alias _complete _ignored
    zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
    zstyle ':completion:*' menu no

    # History substring search
    source ${pkgs.zsh-history-substring-search}/share/zsh-history-substring-search/zsh-history-substring-search.zsh
    bindkey "^[OA" history-substring-search-up
    bindkey "^[OB" history-substring-search-down
    # integrate with vi mode
    bindkey -M vicmd 'k' history-substring-search-up
    bindkey -M vicmd 'j' history-substring-search-up

    source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    ZSH_HIGHLIGHT_HIGHLIGHTERS=(main)

    . ${./shells/aliases.sh}

    # make zsh-help work with -h flag
    alias -g -- -h=--help

    autoload -U compinit && compinit
    command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

    if [[ $options[zle] = on ]]; then
      command -v fzf >/dev/null && source <(fzf --zsh)
      command -v navi >/dev/null && eval "$(navi widget zsh)"
    fi

    if test -n "$KITTY_INSTALLATION_DIR"; then
      export KITTY_SHELL_INTEGRATION="no-rc no-cursor"
      autoload -Uz -- "$KITTY_INSTALLATION_DIR"/shell-integration/zsh/kitty-integration
      kitty-integration
      unfunction kitty-integration
    fi

    command -v direnv >/dev/null && eval "$(direnv hook zsh)"

    if command -v oh-my-posh >/dev/null; then
      eval "$(oh-my-posh init zsh --config '${./ohmyposh/config.yaml}')"
    else
      # Set basic prompt
      PS1="%n%F{blue}@%f%m %F{cyan}%~%f" # user@host directory
      PS1+="%(?.%F{yellow}.%F{blue})❯%f " # change prompt based on last exit code
    fi
  '';
}
