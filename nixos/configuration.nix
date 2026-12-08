
# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page.

{ config, pkgs, ... }:

let
  unstable = import <nixos-unstable> {
    config.allowUnfree = true;
  };
in
{
  # ---------------------------------------------------------------------------
  # Imports
  # ---------------------------------------------------------------------------

  imports = [
    ./hardware-configuration.nix
    ./SilentSDDM/nix/module.nix
    (builtins.getFlake "github:poeck/claude-desktop-nix-flake").nixosModules.default
  ];

  # ---------------------------------------------------------------------------
  # Bootloader - GRUB (Minegrub)
  # ---------------------------------------------------------------------------

  boot.loader = {
    timeout = 10;

    efi.canTouchEfiVariables = true;

    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;

      useOSProber = true;
      fsIdentifier = "provided";

      theme = ./minegrub-theme/minegrub;
      timeoutStyle = "menu";

      gfxmodeEfi = "1920x1080, auto";
      gfxmodeBios = "1920x1080, auto";

      # Preservar o framebuffer gráfico
      gfxpayloadBios = "keep";
    };
  };

  # Kernel recente: melhor suporte ao hardware e ao driver samsung-galaxybook
  boot.kernelPackages = pkgs.linuxPackages_latest;


  # ------------------------------------------------------------

  programs.claude-desktop.enable = true;

  # ---------------------------------------------------------------------------
  # Sistema e rede
  # ---------------------------------------------------------------------------

  networking.hostName = "notebook";
  networking.networkmanager.enable = true;

  time.timeZone = "America/Sao_Paulo";

  i18n.defaultLocale = "pt_BR.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # ---------------------------------------------------------------------------
  # Usuários
  # ---------------------------------------------------------------------------

  users.users.guigas = {
    isNormalUser = true;
    description = "guigas";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video" # brightnessctl sem sudo
    ];
    packages = with pkgs; [ ];
  };

  # Fish
  programs.fish.enable = true;
  users.users.guigas.shell = pkgs.fish;

  # ---------------------------------------------------------------------------
  # Teclado
  # ---------------------------------------------------------------------------

  # Layout X11
  services.xserver.xkb = {
    layout = "br";
    variant = "";
  };

  # Layout do console
  console.keyMap = "br-abnt2";

  # Servidor X11 para o SDDM
  services.xserver.enable = true;

  # ---------------------------------------------------------------------------
  # Gerenciador de login - SilentSDDM
  # ---------------------------------------------------------------------------

  programs.silentSDDM = {
    enable = true;

    # Visual padrão do repositório
    theme = "default";

    # Imagem do usuário
    profileIcons = {
      guigas = ./face.jpg;
    };

    # Personalização
    settings = {
      "LoginScreen.LoginArea.Avatar" = {
        shape = "circle";
        active-size = 120;
        active-border-color = "#D32F2F";
        active-border-size = 2;
      };

      "LockScreen.Date" = {
        locale = "pt_BR";
      };
    };
  };

  # Gerenciador de login - SDDM
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false;
  };

  # ---------------------------------------------------------------------------
  # AppImage
  # ---------------------------------------------------------------------------

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # ---------------------------------------------------------------------------
  # Pacotes
  # ---------------------------------------------------------------------------

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    # Aplicativos gerais
    neovim
    wget
    unstable.kitty
    waybar
    firefox
    git
    stow
    fastfetch
    rofi
    unstable.yazi
    kdePackages.dolphin
    btop
    brightnessctl
    grim
    slurp
    swappy
    playerctl
    discord
    easyeffects
    ripdrag
    unstable.gpu-screen-recorder-ui

    # Aplicativos dos dotfiles
    cava
    libqalculate
    spotatui
    wiremix
    mangohud
    qutebrowser

    # Hyprland
    hyprpaper
    hyprlock

    # Dependências multimídia
    mpv
    yt-dlp
    ffmpeg

    # SDKs .NET 9 e 10
    (dotnetCorePackages.combinePackages [
      dotnet-sdk_10
      dotnet-sdk_9
    ])

    # Entity Framework Core CLI
    dotnet-ef

    # Go
    go

    # Node.js 24 + npm
    nodejs_24

    # Neovim: compilação e ferramentas
    gcc
    tree-sitter
    unzip

    (python3.withPackages (ps: [
      ps.debugpy
      ps.pytest
    ]))

    # Language servers
    gopls
    jdt-language-server
    vtsls
    basedpyright
    lua-language-server
    clang-tools
    bash-language-server
    vscode-langservers-extracted
    marksman
    taplo
    yaml-language-server

    # Formatadores e linters
    csharpier
    gofumpt
    prettier
    ruff
    google-java-format
    stylua
    shfmt
    shellcheck
    cspell
    eslint_d

    # Debuggers
    netcoredbg
    delve
    vscode-js-debug

    # Utilitários
    fd
    fzf
    bat
    ripgrep
    wl-clipboard
    lazygit

    # Adaptador CodeLLDB
    (writeShellScriptBin "codelldb" ''
      exec ${vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb "$@"
    '')

    # Jogos
    protonup-qt
    steam-run

    # Produtividade
    obsidian

    # Gerenciamento de discos
    kdePackages.partitionmanager

    # Autenticação gráfica
    hyprpolkitagent

    # Mouse
    bibata-cursors

    # Claudao
    unstable.claude-code
  ];

  # ---------------------------------------------------------------------------
  # GPU Screen Recorder
  # ---------------------------------------------------------------------------

  programs.gpu-screen-recorder.enable = true;

  # ---------------------------------------------------------------------------
  # Neovim
  # ---------------------------------------------------------------------------

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  # ---------------------------------------------------------------------------
  # Navegador
  # ---------------------------------------------------------------------------

  programs.firefox.enable = true;

  environment.sessionVariables.BROWSER = "firefox";

  # Aplicações padrão para links
  xdg.mime.defaultApplications = {
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
    "x-scheme-handler/about" = "firefox.desktop";
    "x-scheme-handler/unknown" = "firefox.desktop";
  };

  # ---------------------------------------------------------------------------
  # Steam e jogos
  # ---------------------------------------------------------------------------

  programs.steam.enable = true;
  programs.gamemode.enable = true;

  # ---------------------------------------------------------------------------
  # Segurança
  # ---------------------------------------------------------------------------

  security.polkit.enable = true;

  # ---------------------------------------------------------------------------
  # Java
  # ---------------------------------------------------------------------------

  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  # ---------------------------------------------------------------------------
  # Fontes
  # ---------------------------------------------------------------------------

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # ---------------------------------------------------------------------------
  # Áudio - PipeWire
  # ---------------------------------------------------------------------------

  security.rtkit.enable = true;

  services.pulseaudio.enable = false;

  services.pipewire = {
    enable = true;

    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;

    # Estabilidade de áudio e microfone
    extraConfig.pipewire."99-audio-clock" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.allowed-rates" = [ 48000 ];
        "default.clock.quantum" = 1024;
        "default.clock.min-quantum" = 512;
        "default.clock.max-quantum" = 2048;
      };
    };
  };

  # ---------------------------------------------------------------------------
  # Vídeo - Intel (Galaxy Book 4)
  # ---------------------------------------------------------------------------

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # aceleração de vídeo (VA-API)
      vpl-gpu-rt # Quick Sync
    ];
  };

  services.xserver.videoDrivers = [ "modesetting" ];

  # ---------------------------------------------------------------------------
  # Notebook - Samsung Galaxy Book 4
  # ---------------------------------------------------------------------------

  # Firmware (Wi-Fi, Bluetooth) e microcode da Intel
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;

  # Firmware de áudio Intel SOF (alto-falantes e microfone)
  hardware.firmware = [ pkgs.sof-firmware ];

  # Touchpad
  services.libinput.enable = true;

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Bateria e temperatura
  services.upower.enable = true;
  services.thermald.enable = true;
  powerManagement.enable = true;

  # Perfis de energia (usados pelo KDE Plasma)
  services.power-profiles-daemon.enable = true;

  # ---------------------------------------------------------------------------
  # KDE Plasma
  # ---------------------------------------------------------------------------

  # Aparece no SDDM junto com a sessão do Hyprland
  services.desktopManager.plasma6.enable = true;

  # ---------------------------------------------------------------------------
  # Hyprland
  # ---------------------------------------------------------------------------

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  # ---------------------------------------------------------------------------
  # Nix
  # ---------------------------------------------------------------------------

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # ---------------------------------------------------------------------------
  # Versão inicial do sistema
  # ---------------------------------------------------------------------------

  system.stateVersion = "26.05";
}

