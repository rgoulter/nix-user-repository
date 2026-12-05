{
  pkgs,
  makeEmacsChemacsProfile,
}: let
  # emacs-pgtk for native Wayland on Linux; plain emacs is the Cocoa build on macOS
  emacsBase =
    if pkgs.stdenv.hostPlatform.isLinux
    then pkgs.emacs-pgtk
    else pkgs.emacs;
  emacsWithPackages = (pkgs.emacsPackagesFor emacsBase).emacsWithPackages (epkgs: [
    epkgs.ghostel
    epkgs.treesit-grammars.with-all-grammars
    epkgs.vterm
  ]);
  emacsWithProfileDoomApplication = makeEmacsChemacsProfile {
    profileName = "doom";
    displayName = "Doom";
    emacs = emacsWithPackages;
  };
  # h/t https://nixos.org/manual/nixpkgs/stable/#sec-gnu-info-setup
  myProfile = pkgs.writeText "my-profile" ''
    export PATH=$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/sbin:/bin:/usr/sbin:/usr/bin
    export MANPATH=$HOME/.nix-profile/share/man:/nix/var/nix/profiles/default/share/man:/usr/share/man
    export INFOPATH=$HOME/.nix-profile/share/info:/nix/var/nix/profiles/default/share/info:/usr/share/info
  '';
  aspellWithMyDicts = pkgs.aspellWithDicts (d: [
    d.en
    d.vi
  ]);
in
  pkgs.buildEnv {
    name = "workstation";
    paths = with pkgs;
      [
        (runCommand "profile" {} ''
          mkdir -p $out/etc/profile.d
          cp ${myProfile} $out/etc/profile.d/my-profile.sh
        '')
        aspellWithMyDicts
        awscli2
        aws-mfa
        babelfish
        bashInteractive
        bat
        bottom
        broot
        comma
        # Unfree software; requires config.allowUnfree = true
        copilot-language-server
        coreutils
        csvkit
        ctags
        delta
        devenv
        difftastic
        direnv
        docker
        duckdb
        emacs-all-the-icons-fonts
        emacsWithPackages
        emacsWithProfileDoomApplication
        eza
        fd
        findutils
        fish
        fzf
        gawk
        gh
        git
        git-absorb
        glances
        gnupg
        helix
        htop
        jq
        jujutsu
        just
        kitty
        kubectl
        k9s
        lazydocker
        lazygit
        ledger
        less
        lnav
        mcfly
        navi
        # Node.js for Doom's :lang javascript nodejs-repl
        nodejs
        neovim
        openssh
        pass
        procps
        # Python 3 needed for Tmux extracto
        python3
        rclone
        ripgrep
        # ruby needed for tmux-jump
        ruby
        skim
        starship
        tig
        tio
        tldr
        tmux
        tmuxPlugins.tmux-thumbs
        uv
        watchexec
        wget
        which
        xh
        yq
        zellij
        zk
      ]
      ++ (lib.optionals true [
        ])
      ++ (lib.optionals stdenv.hostPlatform.isDarwin [
        blueutil
        colima
        # 2022-02-06: macOS testykchallengeresponsekey is failing
        # 2022-05-10: KeePass needs newer macOS
        # (keepassxc.overrideAttrs (_: { doCheck = false; }))
        pinentry_mac
        # Unfree software; requires config.allowUnfree = true
        # 2026-07-21: fails at patchPhase
        # vscode
        # (vscode-with-extensions.override {
        #   vscodeExtensions = with vscode-extensions; [
        #     matklad.rust-analyzer
        #     ms-python.python
        #     # mkhl.direnv
        #   ] ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
        #     {
        #       name = "direnv";
        #       publisher = "mkhl";
        #       version = "0.6.1";
        #       sha256 = "sha256-5/Tqpn/7byl+z2ATflgKV1+rhdqj+XMEZNbGwDmGwLQ=";
        #     }
        #   ];
        # })
      ])
      ++ (lib.optionals stdenv.hostPlatform.isLinux [
        desktop-file-utils
        (firefox.override {
          nativeMessagingHosts = [
            tridactyl-native
          ];
        })
        # Unfree software; requires config.allowUnfree = true
        google-chrome
        (gimp-with-plugins.override {
          plugins = with gimpPlugins; [
            # 2026-06-21: bimp package broken
            # bimp
          ];
        })
        inkscape
        keepassxc
        kicad
        openscad
        photoqt
        pinentry-gnome3
        # lowPrio yields bin/pinentry{,-curses,-tty} to -gnome3; this adds bin/pinentry-qt
        (pkgs.lib.lowPrio pinentry-qt)
        # qmk: works on macOS, too,
        # but my macOS is not very powerful
        qmk
        slirp4netns
        # Unfree software; requires config.allowUnfree = true
        slack
        # Unfree software; requires config.allowUnfree = true
        spotify
        telegram-desktop
        vlc
        # Unfree software; requires config.allowUnfree = true
        vscode
        # xclip for X11/XWayland, wl-clipboard for native Wayland
        wl-clipboard
        xclip
        yubikey-touch-detector
      ]);
    extraOutputsToInstall = ["man" "doc" "info"];
    pathsToLink =
      [
        "/bin"
        "/etc"
        "/lib"
        "/share"
      ]
      ++ (with pkgs;
        lib.optionals stdenv.hostPlatform.isDarwin [
          "/Applications"
          "/Library"
        ]);
    postBuild = ''
      if [ -x $out/bin/install-info -a -w $out/share/info ]; then
        shopt -s nullglob
        for i in $out/share/info/*.info $out/share/info/*.info.gz; do
            $out/bin/install-info $i $out/share/info/dir
        done
      fi
    '';
  }
