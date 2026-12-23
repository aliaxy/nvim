{
  pkgs,
  lib,
  config,
  ...
}:
let
  nvimBin = lib.getExe pkgs.neovim;
  nvimRuntime = "${pkgs.neovim-unwrapped}/share/nvim/runtime";
  rumdlOptions = [
    "--config"
    "line-length = 120"
    "--config"
    ''disable = ["MD033", "MD041"]''
    "--config"
    ''extend-enable = ["MD060", "MD089"]''
    "--config"
    ''MD060.style = "aligned"''
  ];
in
{
  name = "nvim";

  packages = [
    pkgs.fd
    pkgs.git
    pkgs.jq
    pkgs.lua-language-server
    pkgs.ripgrep
    pkgs.tree-sitter
  ]
  ++ lib.attrValues config.treefmt.config.build.programs;

  treefmt = {
    enable = true;
    config = {
      programs = {
        nixfmt.enable = true;
        rumdl-format.enable = true;
        stylua.enable = true;
      };
      settings = {
        formatter.rumdl-format.options = lib.mkAfter rumdlOptions;
        global.excludes = [
          ".devenv/**"
          ".direnv/**"
          ".claude/**"
          ".zed/**"
          ".pre-commit-config.yaml"
          ".luarc.json"
          ".env*"
          "*.lock"
          "lazy-lock.json"
          "LICENSE"
        ];
      };
    };
  };

  git-hooks = {
    # prek 0.6.1 + git 2.56+ registers config-based hooks in .git/config instead
    # of .git/hooks/pre-commit, which trips devenv 2.4.0's hook manifest check.
    package = pkgs.pre-commit;
    hooks = {
      treefmt.enable = true;
      deadnix.enable = true;
      statix.enable = true;
      detect-private-keys.enable = true;
      rumdl-check = {
        enable = true;
        name = "rumdl-check";
        entry = "${lib.getExe pkgs.rumdl} check";
        files = "\\.md$";
      };
    };
  };

  scripts = {
    nvim-dev = {
      description = "Launch Neovim using this repo in an isolated NVIM_APPNAME=nvim-v2 profile";
      exec = ''
        exec env NVIM_APPNAME=nvim-v2 ${nvimBin} -u "$DEVENV_ROOT/init.lua" "$@"
      '';
    };

    nvim-smoke = {
      description = "Run headless smoke tests (standalone, relative path, and NVIM_NIX read-only mode)";
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT"

        NVIM_APPNAME=nvim-v2 ${nvimBin} --headless -u "$DEVENV_ROOT/init.lua" \
          -c 'lua local s=require("utils.system"); assert(s.config_dir==vim.fs.normalize(vim.env.DEVENV_ROOT), s.config_dir); assert(s.is_nix==false and s.config_writable==true); assert(vim.v.errmsg=="", vim.v.errmsg)' \
          -c 'qa!'

        NVIM_APPNAME=nvim-v2 ${nvimBin} --headless -u init.lua \
          -c 'lua local s=require("utils.system"); assert(s.config_dir==vim.fs.normalize(vim.env.DEVENV_ROOT), s.config_dir); assert(vim.v.errmsg=="", vim.v.errmsg)' \
          -c 'qa!'

        NVIM_APPNAME=nvim-v2 NVIM_NIX=1 ${nvimBin} --headless -u "$DEVENV_ROOT/init.lua" \
          -c 'lua local s=require("utils.system"); assert(s.is_nix==true and s.config_writable==false); assert(vim.v.errmsg=="", vim.v.errmsg)' \
          -c 'qa!'

        echo "nvim-smoke: PASS"
      '';
    };

    nvim-check-lua = {
      description = "Run lua-language-server static diagnostics against init.lua and lua/";
      exec = ''
        set -euo pipefail
        cd "$DEVENV_ROOT"
        lua-language-server --check="$DEVENV_ROOT" --configpath="$DEVENV_ROOT/.luarc.json" --checklevel=Warning
      '';
    };

    nvim-clean = {
      description = "Remove isolated NVIM_APPNAME=nvim-v2 data, state, and cache directories";
      exec = ''
        set -euo pipefail
        rm -rf \
          "''${XDG_DATA_HOME:-$HOME/.local/share}/nvim-v2" \
          "''${XDG_STATE_HOME:-$HOME/.local/state}/nvim-v2" \
          "''${XDG_CACHE_HOME:-$HOME/.cache}/nvim-v2"
        echo "nvim-clean: removed nvim-v2 state/data/cache"
      '';
    };
  };

  # Keep gitignored `.luarc.json` synced to the active Neovim runtime so editors
  # (e.g. Zed) never hit stale /nix/store paths after upgrades. Pass individual
  # plugin `lua/` dirs with `runtime.pathStrict = true` so nested plugin modules
  # (e.g. `nui/utils/keymap.lua`) cannot shadow our `lua/utils/*` modules.
  enterShell = ''
    lazy_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/nvim-v2/lazy"
    if [ ! -d "$lazy_dir" ]; then
      lazy_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy"
    fi
    libs=("${nvimRuntime}")
    if [ -d "$lazy_dir" ]; then
      for dir in "$lazy_dir"/*/lua; do
        [ -d "$dir" ] && libs+=("$dir")
      done
    fi
    tmp_luarc="$(mktemp)"
    printf '%s\0' "''${libs[@]}" | jq -Rs --arg rt "${nvimRuntime}" '
      split("\u0000")[:-1] as $libs |
      {
        "$schema": "https://raw.githubusercontent.com/LuaLS/vscode-lua/master/setting/schema.json",
        "runtime.version": "LuaJIT",
        "runtime.path": ["lua/?.lua", "lua/?/init.lua", "?.lua", "?/init.lua"],
        "runtime.pathStrict": true,
        "diagnostics.globals": ["vim"],
        "workspace.checkThirdParty": false,
        "workspace.library": $libs,
        "telemetry.enable": false
      }
    ' > "$tmp_luarc"
    if [ ! -f "$DEVENV_ROOT/.luarc.json" ] || ! cmp -s "$tmp_luarc" "$DEVENV_ROOT/.luarc.json"; then
      mv "$tmp_luarc" "$DEVENV_ROOT/.luarc.json"
    else
      rm -f "$tmp_luarc"
    fi
  '';

  enterTest = ''
    set -euo pipefail
    nvim-smoke
    nvim-check-lua
  '';
}
