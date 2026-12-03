{
  description = "AkironZsh zsh configuration flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      ...
    }:
    let
      mkDefaultPackages =
        pkgs: with pkgs; [
          zsh
          curl
          git
          fd
          fzf
          file
          lua
          bat
          eza
        ];
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      flake.homeManagerModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.programs.akzsh;
          defaultPackages = mkDefaultPackages pkgs;
          hasLsd = lib.any (p: (p.pname or (lib.getName p)) == "lsd") cfg.extraPackages;
        in
        {
          options.programs.akzsh = {
            enable = lib.mkEnableOption "AkironZsh Zsh configuration";

            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
              defaultText = lib.literalExpression "inputs.akiron-zsh.packages.\${pkgs.stdenv.hostPlatform.system}.default";
              description = "The AkironZsh package to link into the Home Manager configuration directory.";
            };

            configDir = lib.mkOption {
              type = lib.types.str;
              default = ".config/akzsh";
              example = ".config/akzsh";
              description = "Path relative to the user's home directory where AkironZsh is linked.";
            };

            extraPackages = lib.mkOption {
              type = lib.types.listOf lib.types.package;
              default = [ ];
              example = lib.literalExpression "with pkgs; [ lsd jq chafa ]";
              description = "Additional optional packages for AkironZsh integrations.";
            };

            grepExcludeFolders = lib.mkOption {
              type = lib.types.str;
              default = "{.bzr,CVS,.git,.hg,.svn,.idea,.tox}";
              example = "{.git,.hg,.svn,.idea,.tox,node_modules,target}";
              description = "Directories to exclude from grep searches (sets AKZSH_GREP_EXCLUDE_FOLDERS).";
            };

            zshCacheDir = lib.mkOption {
              type = lib.types.str;
              default = "$HOME/.cache/akzsh";
              example = "$HOME/.cache/my-zsh";
              description = "Directory for zsh cache files (sets AKZSH_CACHE).";
            };

            caseSensitive = lib.mkOption {
              type = lib.types.bool;
              default = false;
              example = true;
              description = "Whether tab completion should be case-sensitive (sets AKZSH_CASE_SENSITIVE).";
            };

            autoInLastDir = lib.mkOption {
              type = lib.types.bool;
              default = false;
              example = true;
              description = "Whether to automatically enter the last working directory on shell start (sets AKZSH_IN_LASTDIR).";
            };

            historyShow = lib.mkOption {
              type = lib.types.bool;
              default = true;
              example = false;
              description = "Whether to bind Ctrl+R to fzf-powered history search (sets AKZSH_HISTORY_SHOW).";
            };

            promptStyle = lib.mkOption {
              type = lib.types.enum [
                "compact"
                "segments"
              ];
              default = "compact";
              example = "segments";
              description = "Prompt display style (sets AKZSH_PROMPT_STYLE).";
            };

            imagePreviewer = lib.mkOption {
              type = lib.types.enum [
                "auto"
                "chafa"
                "ueberzugpp"
              ];
              default = "auto";
              example = "chafa";
              description = "Image preview backend for fzf (sets AKZSH_IMAGE_PREVIEWER).";
            };

            extraZimrc = lib.mkOption {
              type = lib.types.lines;
              default = "";
              example = "zmodule zsh-users/zsh-completions";
              description = "Additional zimrc lines loaded before syntax highlighting (sets AKZSH_EXTRA_ZIMRC).";
            };

            extraConfig = lib.mkOption {
              type = lib.types.lines;
              default = "";
              example = "alias mycmd='echo hello'";
              description = "Extra zsh configuration appended after sourcing AkironZsh.";
            };
          };

          config = lib.mkIf cfg.enable {
            home.file.${cfg.configDir}.source = cfg.package;

            home.packages = defaultPackages ++ cfg.extraPackages;

            programs.zsh.enable = lib.mkDefault true;
            programs.zsh.enableCompletion = lib.mkDefault false;
            programs.zsh.envExtra = lib.mkAfter ''
              skip_global_compinit=1
              (( ''${+NOSYSZSHRC} )) || NOSYSZSHRC=1
            '';
            programs.zsh.initContent = lib.mkAfter ''
              export AKZSH_GREP_EXCLUDE_FOLDERS="${cfg.grepExcludeFolders}"
              export AKZSH_CACHE="${cfg.zshCacheDir}"
              export AKZSH_CASE_SENSITIVE="${if cfg.caseSensitive then "true" else "false"}"
              export AKZSH_IN_LASTDIR="${if cfg.autoInLastDir then "true" else "false"}"
              export AKZSH_HISTORY_SHOW="${if cfg.historyShow then "true" else "false"}"
              export AKZSH_PROMPT_STYLE="${cfg.promptStyle}"
              export AKZSH_IMAGE_PREVIEWER="${cfg.imagePreviewer}"
              ${lib.optionalString (cfg.extraZimrc != "") ''
                export AKZSH_EXTRA_ZIMRC="${pkgs.writeText "akzsh-extra-zimrc" cfg.extraZimrc}"
              ''}
              source "${config.home.homeDirectory}/${cfg.configDir}/init.zsh"
              ${cfg.extraConfig}
            '';

            programs.lsd = lib.mkIf hasLsd {
              enable = lib.mkDefault true;
              settings.date = lib.mkDefault "+%Y-%m-%d %H:%M:%S";
            };
          };
        };

      perSystem =
        { pkgs, ... }:
        let
          defaultPackages = mkDefaultPackages pkgs;

          akironZshPackage = pkgs.stdenvNoCC.mkDerivation {
            pname = "akiron-zsh";
            version = "2026.12.03";
            src = self;

            dontConfigure = true;
            dontBuild = true;

            installPhase = ''
              runHook preInstall

              mkdir -p $out
              cp -R init.zsh zimrc modules $out/

              runHook postInstall
            '';
          };
        in
        {
          packages.default = akironZshPackage;

          devShells.default = pkgs.mkShell {
            packages = defaultPackages ++ [ pkgs.nix ];
          };

          checks.package-build =
            pkgs.runCommand "akiron-zsh-package-build-check"
              {
                nativeBuildInputs = [ pkgs.zsh ];
              }
              ''
                test -f ${akironZshPackage}/init.zsh
                test -f ${akironZshPackage}/zimrc
                test -d ${akironZshPackage}/modules/akzsh
                test -f ${akironZshPackage}/modules/akzsh/init.zsh
                test -f ${akironZshPackage}/modules/asciiship/init.zsh
                test -f ${akironZshPackage}/modules/dev/init.zsh
                test ! -e ${akironZshPackage}/modules/fzf-tab-hook
                find ${akironZshPackage} -type f \( -name '*.zsh' -o -name 'zimrc' -o -path '*/functions/_*' \) -exec zsh -n {} \;
                touch $out
              '';
        };
    };
}
