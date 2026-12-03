{ pkgs, lib, ... }:
let
  name = "Umut Dag";
  email = "me@umtdg.com";

  shellEnv = ''
    function insert_path() {
      local new_path="$1"
      local prepend="$2"
    }

    case ":$PATH:" in
      *:"$new_path":*) ;;
      *)
        if [ -z "$prepend" ]; then
          PATH="''${PATH:+$PATH:}''${new_path}"
        else
          PATH="''${new_path}''${PATH:+:$PATH}"
        fi
        ;;
    esac

    insert_path "$HOME/.local/share/bin"
    insert_path "$HOME/.nix-profile/bin" 1
    export PATH

    export EDITOR="nvim"
    export VISUAL="nvim"

    export LESS='-iFNR --use-color -Dd+r$Du+b'
    export LESS_TERMCAP_mb=$'\E[1;31m'
    export LESS_TERMCAP_md=$'\E[1;36m'
    export LESS_TERMCAP_me=$'\E[0m'
    export LESS_TERMCAP_so=$'\E[01;33m'
    export LESS_TERMCAP_se=$'\E[0m'
    export LESS_TERMCAP_us=$'\E[1;32m'
    export LESS_TERMCAP_ue=$'\E[0m'

    export MANPAGER="less -R --use-color -Dd+r -Du+b"

    export CMAKE_C_COMPILER_LAUNCHER=ccache
    export CMAKE_CXX_COMPILER_LAUNCHER=ccache
  '';

  shellAliases = {
    ls = "ls --color=auto";
    l = "ls --color=auto -lh";
    ll = "ls --color=auto -lhA";
    grep = "grep --color=auto";
    diff = "diff --color=auto";
    ip = "ip -c";
    wget = "wget -q --show-progress";
    df = "df -h";
    du = "du -h";
    vi = "vim";
    tmux = "tmux -u -2";
    top = "btop";
    ssh_hosts = "grep -iP -A1 '^Host\\s+' ~/.ssh/config";
    ps_by_mem = "ps -eo pid,rss,comm= | awk '{proc[$3]+=$2} END {for (p in proc) {printf \"%-30s %10.2f MB\\n\", p, proc[p]/1024}}' | sort -k2nr | head 20";
    gls = "git log --pretty=oneline --abbrev-commit | fzf --ansi --preview 'echo {} | cut -f 1 -d \" \" | xargs git show --color=always'";
  }
  // lib.optinalAttrs pkgs.stdenv.hostPlatform.isLinux {
    osinfo = ''printf "%s %s" "$(grep "^NAME=.*$" /etc/os-release | xargs | cut -d="=" -f2)" "$(uname -rm)"'';

    dockup = "sudo systemctl start docker.service";
    dockdown = "sudo systemctl stop docker.socket docker.service";
    dockyeet = "docker system prune -af";
    dockbuild = "docker build -f ./Dockerfile -t";
  };
in
{
  zsh = {
    enable = true;
    autocd = false;
    history = {
      save = 100000;
      size = 1000;
      append = true;
      share = true;
      extended = true;
      expireDuplicatesFirst = true;
      ignoreDups = true;
      ignoreSpace = true;
    };

    enableCompletion = true;

    autosuggestion = {
      enable = true;
      highlight = "fg=#999";
    };

    syntaxHighlighting = {
      enable = true;
      highlighters = [
        "brackets"
        "pattern"
      ];
      styles = {
        default = "none";
        unknown-token = "fg=red,bold";
        reserved-word = "fg=cyan,bold";
        suffix-alias = "fg=green,underline";
        global-alias = "fg=magenta";
      };
    };

    plugins = [
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
      {
        name = "powerlevel10k-config";
        src = lib.cleanSource ./config;
        file = "p10k.zsh";
      }
    ];

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
      extraConfig = ''
        # Display red dots while waiting for completion
        COMPLETION_WAITING_DOTS="true"
      '';
    };

    envExtra = lib.mkBefore ''
      function insert_path() {
        local new_path="$1"
        local prepend="$2"

        case ":$PATH:" in
          *:"$new_path":*) ;;
          *)
            if [ -z "$prepend" ]; then
              PATH="''${PATH:+$PATH:}''${new_path}"
            else
              PATH="''${new_path}''${PATH:+:$PATH}"
            fi
            ;;
        esac
      }

      [[ -d ~/.zsh/functions ]] && fpath=(~/.zsh/functions(:A) $fpath)

      insert_path "$HOME/.local/share/bin"
      insert_path "$HOME/.nix-profile/bin" 1
      export PATH

      export EDITOR="nvim"

      # Less colors
      export LESS='-iFNR --use-color -Dd+r$Du+b'
      export LESS_TERMCAP_mb=$'\E[1;31m'
      export LESS_TERMCAP_md=$'\E[1;36m'
      export LESS_TERMCAP_me=$'\E[0m'
      export LESS_TERMCAP_so=$'\E[01;33m'
      export LESS_TERMCAP_se=$'\E[0m'
      export LESS_TERMCAP_us=$'\E[1;32m'
      export LESS_TERMCAP_ue=$'\E[0m'

      export MANPAGER="less -R --use-color -Dd+r -Du+b"
    '';

    initContent = lib.mkBefore ''
      if [[ -r "$HOME/.cache/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
        source "$HOME/.cache/p10k-instant-prompt-''${(%):-%n}.zsh";
      fi

      if [[ -f /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
        . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
        . /nix/var/nix/profiles/default/etc/profile.d/nix.sh
      fi
    '';
  };

  git = {
    enable = true;
    ignores = [ "*.swp" ];

    signing = {
      key = "7ACF523C6B63264D!";
      signByDefault = true;
    };

    settings = {
      user = {
        inherit name email;
      };

      color = {
        ui = true;
        diff = "always";
      };

      init = {
        defaultBranch = "main";
      };

      merge.tool = "vimdiff";

      diff.wsErrorHighlight = "all";

      tag.forceSignAnnotated = false;

      url = {
        "git@github.com:" = {
          insteadof = "github:";
        };
        "git@gitlab.com:" = {
          insteadof = "gitlab:";
        };

        "git@github.com:umtdg/" = {
          insteadof = "umtdg:";
        };

        "git@gitlab.archlinux.org:archlinux/" = {
          insteadof = "arch:";
        };
        "git@gitlab.archlinux.org:archlinux/packaging/packages/" = {
          insteadof = "archpkg:";
        };
        "ssh://aur@aur.archlinux.org/" = {
          insteadof = "aur:";
        };
      };
    };
  };

  lazygit = {
    enable = true;
    settings = {
      customCommands = [
        {
          key = "F";
          command = "git fetch --prune --all";
          context = "localBranches";
          description = "Fetch with prune";
          output = "log";
        }
      ];
    };
  };

  ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "github.com" = {
        User = "git";
        IdentitiesOnly = true;
        IdentityFile = "~/.ssh/id_github.pub";
      };
      "gitlab.com" = {
        User = "git";
        IdentitiesOnly = true;
        IdentityFile = "~/.ssh/id_gitlab.pub";
      };
      "gitlab.archlinux.org" = {
        User = "git";
        IdentitiesOnly = true;
        IdentityFile = "~/.ssh/id_arch_gitlab.pub";
      };
      "aur.archlinux.org" = {
        User = "git";
        IdentitiesOnly = true;
        IdentityFile = "~/.ssh/id_arch_aur.pub";
      };
      "hf.co" = {
        User = "git";
        IdentitiesOnly = true;
        IdentityFile = "~/.ssh/id_huggingface.pub";
      };
    };
  };

  tmux = {
    enable = true;
    terminal = "tmux-256color";
    historyLimit = 50000;
    clock24 = true;
    focusEvents = true;
    keyMode = "vi";
    extraConfig = ''
      set -as terminal-features ',xterm-256color:RGB'
      set -g renumber-windows on

      set -g status-right ' #{?client_prefix,#[reverse]Locked#[noreverse] ,}"#{=21:pane_title}" %H:%M %d-%b-%y'

      # -----------------------------------------------------------------------------
      # Key bindings
      # -----------------------------------------------------------------------------

      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      source-file ~/.config/tmux/tokyonight-night.conf
    '';
  };

  vim = {
    enable = true;
    plugins = with pkgs.vimPlugins; [
      vim-airline
      vim-airline-themes
      vim-startify
      vim-tmux-navigator
    ];
    settings = {
      ignorecase = true;
    };
    extraConfig = ''
      set nocompatible

      " Options
      let mapleader = ' '

      set number
      set relativenumber

      set mouse=a

      set noshowmode

      if has('clipboard')
          set clipboard=unnamedplus
      endif

      set breakindent

      set undofile

      set ignorecase
      set smartcase

      set signcolumn=yes

      set updatetime=250
      set timeoutlen=300

      set splitright
      set splitbelow

      set list
      set listchars=tab:»\ ,trail:·,nbsp:␣

      set cursorline

      set scrolloff=10

      set confirm

      set sw=4 ts=4 sts=4 et ai

      set incsearch
      set hlsearch

      " tokyonight-night colors
      set termguicolors

      let s:tokyonight_path = expand('~/.vim/colors/tokyonight-night.vim')
      if !filereadable(s:tokyonight_path)
          silent execute '!curl --create-dirs -fLo '
              \ . shellescape(s:tokyonight_path)
              \ . ' https://raw.githubusercontent.com/folke/tokyonight.nvim/refs/heads/main/extras/vim/colors/tokyonight-night.vim'
      endif

      colorscheme tokyonight-night

      " Keymaps

      nmap <Esc> <cmd>nohlsearch<CR>

      nmap <C-h> <C-w><C-h>
      nmap <C-j> <C-w><C-j>
      nmap <C-k> <C-w><C-k>
      nmap <C-l> <C-w><C-l>

      " vim-plug
      let s:plug_path = expand('~/.vim/autoload/plug.vim')
      if !filereadable(s:plug_path)
          silent execute '!curl --create-dirs -fLo '
              \ . shellescape(s:plug_path)
              \ . ' https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
      endif

      autocmd VimEnter * if len(filter(values(g:plugs), '!isdirectory(v:val.dir)'))
          \| PlugInstall --sync | source $MYVIMRC
      \| endif

      call plug#begin()

      Plug 'tpope/vim-surround'

      Plug 'tpope/vim-fugitive'

      Plug 'scrooloose/syntastic'

      Plug 'vim-airline/vim-airline'
      Plug 'vim-airline/vim-airline-themes'

      Plug 'neoclide/coc.nvim', {'branch': 'release'}

      Plug 'vim-polyglot/vim-polyglot'

      call plug#end()

      " vim-airline
      let g:airline_theme='onedark'

      " vim-surround
      let g:surround_no_mappings = 0
      nmap sd <Plug>Dsurround
      nmap sr <Plug>Csurround
      nmap sR <Plug>CSurround
      nmap sa <Plug>Ysurround
      nmap sA <Plug>YSurround
      xmap sa <Plug>VSurround
      xmap sA <Plug>VgSurround

      " vim: sw=4 ts=4 sts=4 et
    '';
  };

  alacritty = {
    enable = true;
    settings = {
      general = {
        import = [
          "~/.config/alacritty/tokyonight_night.toml"
        ];
        live_config_reload = true;
      };

      env.TERM = "xterm-256color";

      window = {
        dynamic_title = true;
        padding = {
          x = 5;
          y = 5;
        };
      };
    };
  };
}
