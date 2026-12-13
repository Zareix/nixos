{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
in {
  # sops-nix manages ~/.zshenv with decrypted secrets (HM zsh module targets "./.zshenv" when dotDir = $HOME)
  home.file."./.zshenv".enable = false;

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = ["--cmd" "cd"];
  };

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    enableCompletion = true;

    history = {
      size = 5000;
      save = 5000;
      path = "${config.home.homeDirectory}/.zsh_history";
      append = true;
      share = true;
      ignoreSpace = true;
      ignoreAllDups = true;
      saveNoDups = true;
      ignoreDups = true;
      findNoDups = true;
    };

    profileExtra = lib.optionalString isDarwin ''
      eval "$(/opt/homebrew/bin/brew shellenv)"
    '';

    shellAliases =
      {
        grep = "grep --color";
        json = "jq";
        ".." = "cd ..";
        ls = "eza --icons --group-directories-first";
        ll = "ls -l";
        lsl = "ls -l";
        lslg = "ls -lg";
        lsa = "ls -a";
        lsal = "ls -al";
        lsla = "ls -al";
        lsalg = "ls -alg";
        lslag = "ls -alg";
        lt = "ls --tree";
        tree = "lt";
        cat = "bat";
        py = "python3";
        tf = "tofu";
        d = "docker";
        dc = "docker compose";
        dup = "docker compose up -d";
        k = "kubectl";
        npkill = "bunx npkill -s last-mod";
        venv = "pyvenv";
      }
      // lib.optionalAttrs isLinux {
        python = "python3";
      }
      // lib.optionalAttrs isDarwin {
        bwsession = "bwses";
        bwunlock = "bwses";
        oif = "open .";
        ofd = "open .";
        rm = "trash";
        brew-update = "brew update && brew upgrade && brew cleanup";
        bumpversion = "${config.home.homeDirectory}/Developer/PROJECTS/bump-version/bin/bump-version";
        bump-version = "bumpversion";
        bump = "bumpversion";
      };

    initContent = lib.mkMerge [
      (lib.mkOrder 500 ''
        export DISTRO="${
          if isDarwin
          then "macos"
          else "nixos"
        }"
        export DISTRO_ICON="${
          if isDarwin
          then ""
          else ""
        }"

        # Prompt fastfetch before the instant prompt so its output doesn't invalidate it
        if command -v fastfetch &>/dev/null && [[ "$TERM_PROGRAM" != "vscode" && "$TERM_PROGRAM" != "zed" ]]; then
          fastfetch --logo "$DISTRO"
        fi

        if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
          source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
        fi

        source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      '')

      (lib.mkOrder 1000 ''
        export EDITOR=nano
        export LANGUAGE=en_US.UTF-8
        export LANG=en_US.UTF-8
        export LC_CTYPE=en_US.UTF-8

        export BUN_INSTALL="$HOME/.bun"
        export PATH="$BUN_INSTALL/bin:$PATH"

        if [ "$EUID" -eq 0 ]; then
          alias sudo=""
        fi

        function dc-dev() {
          if [ -f "docker-compose.dev.yml" ]; then
            docker compose -f docker-compose.dev.yml "$@"
          elif [ -f "docker-compose.dev.yaml" ]; then
            docker compose -f docker-compose.dev.yaml "$@"
          elif [ -f "compose.dev.yaml" ]; then
            docker compose -f compose.dev.yaml "$@"
          elif [ -f "compose.dev.yml" ]; then
            docker compose -f compose.dev.yml "$@"
          else
            echo "No docker-compose.dev.yml / docker-compose.dev.yaml / compose.dev.yaml / compose.dev.yml found"
          fi
        }

        function dup-dev() {
          dc-dev up -d "$@"
        }

        function ippublic() {
          curl -fsS https://ident.me
        }

        function iplocal() {
          if command -v ip &>/dev/null; then
            ip -4 -o addr show scope global | awk '{print $4}' | cut -d/ -f1
          else
            ifconfig | awk '/inet / && $2 != "127.0.0.1" {print $2}'
          fi
        }

        function p() {
          if [[ -f pnpm-lock.yaml ]]; then
            command pnpm "$@"
          elif [[ -f yarn.lock ]]; then
            command yarn "$@"
          elif [[ -f package-lock.json ]]; then
            command npm "$@"
          else
            command bun "$@"
          fi
        }

        function px() {
          if [[ -f pnpm-lock.yaml ]]; then
            command pnpx "$@"
          elif [[ -f yarn.lock ]] || [[ -f package-lock.json ]]; then
            command npx "$@"
          else
            command bunx "$@"
          fi
        }

        _p() {
          if [[ -f pnpm-lock.yaml ]]; then
            words[1]="pnpm"
          elif [[ -f yarn.lock ]]; then
            words[1]="yarn"
          elif [[ -f package-lock.json ]]; then
            words[1]="npm"
          else
            words[1]="bun"
          fi
          _normal
        }
        compdef _p p

        _px() {
          if [[ -f pnpm-lock.yaml ]]; then
            words[1]="pnpx"
          elif [[ -f yarn.lock ]] || [[ -f package-lock.json ]]; then
            words[1]="npx"
          else
            words[1]="bunx"
          fi
          _normal
        }
        compdef _px px

        function pyvenv() {
          if [ ! -d ".venv" ]; then
            uv venv "$@"
          fi
          source .venv/bin/activate
        }

        # bun completions
        [ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
      '')

      (lib.mkIf isDarwin (lib.mkOrder 1050 ''
        # Added by OrbStack: command-line tools and integration
        source ~/.orbstack/shell/init.zsh 2>/dev/null || :

        # Load cargo/rust
        [[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

        # Load libpq
        export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

        # pnpm
        export PNPM_HOME="$HOME/Library/pnpm"
        case ":$PATH:" in
          *":$PNPM_HOME:"*) ;;
          *) export PATH="$PNPM_HOME:$PATH" ;;
        esac

        # Java
        export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"

        # go
        export GOPATH="$HOME/go"
        export PATH="$GOPATH/bin:$PATH"

        export PATH="$HOME/.local/bin:$PATH"

        # sops
        export SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt"

        function pfd() {
          osascript 2>/dev/null <<EOF
            tell application "Finder"
              return POSIX path of (insertion location as alias)
            end tell
        EOF
        }

        function cdf() {
          cd "$(pfd)"
        }

        function clipcopy() {
          pbcopy <"''${1:-/dev/stdin}"
        }

        function copypath {
          local file="''${1:-.}"
          [[ $file = /* ]] || file="$PWD/$file"
          print -n "''${file:a}" | clipcopy || return 1
          echo "\"''${file:a}\" copied to clipboard."
        }

        function bwses() {
          BW_SESSION=$(bw unlock --raw)
          export BW_SESSION
        }
      ''))

      (lib.mkOrder 1500 ''
        source ${./zsh/p10k.zsh}
        source ${./zsh/p10k-custom.zsh}
      '')
    ];
  };
}
