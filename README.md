# dotfiles

Configurações pessoais do **guigas** para Linux (NixOS como sistema principal, Arch como alternativa) com Wayland: Hyprland ou Mango, Waybar, Kitty, Fish, Neovim, Yazi e outros.

Cada pasta na raiz é um pacote do [GNU Stow](https://www.gnu.org/software/stow/) e espelha a estrutura do `$HOME`:

```
hypr/.config/hypr/hyprland.conf  ->  ~/.config/hypr/hyprland.conf
```

| Pacote       | Para quê                                      |
| ------------ | --------------------------------------------- |
| `hypr`       | Hyprland, Hyprlock, Hyprpaper                 |
| `mango`      | Compositor Mango (alternativa ao Hyprland)    |
| `waybar`     | Barra                                         |
| `kitty`      | Terminal                                      |
| `fish`       | Shell                                         |
| `nvim`       | Neovim                                        |
| `yazi`       | Gerenciador de arquivos no terminal           |
| `rofi`       | Launcher                                      |
| `qutebrowser`| Navegador                                     |
| `btop`, `cava`, `fastfetch`, `wiremix`, `qalculate`, `spotatui`, `swappy`, `MangoHud`, `tuxedo` | Utilitários |
| `nixos`      | `configuration.nix`, tema do SDDM e do GRUB   |

## Hardware de referência (notebook)

Esta branch (`dotfiles/notebook`) é adaptada para o **Samsung Galaxy Book 4** (15.6" Full HD). A branch `main` é a do desktop.

| Componente | Modelo                                  |
| ---------- | --------------------------------------- |
| CPU / GPU  | Intel Core i5 (gráficos integrados Intel) |
| RAM        | 16 GB                                   |
| SSD        | 512 GB                                  |
| Tela       | 15.6" 1920x1080 @ 60 Hz (`eDP-1`)       |

O desktop (`main`) usa Ryzen 7 5700X, RTX 5060 Ti, SSD M.2 de 512 GB e HD de 1 TB.

Diferenças em relação ao desktop:

- **Sem mouse:** os atalhos não dependem de botões extras. O microfone é mutado com `SUPER + -` (a tecla `XF86AudioMicMute` também funciona) e a janela fecha com `SUPER + W`. O touchpad tem toque para clicar, rolagem natural, desativação ao digitar e gesto de 3 dedos para trocar de workspace.
- **Monitores:** a tela interna é `eDP-1`. Qualquer monitor externo é detectado sozinho, com resolução preferida, à direita da tela interna. O Waybar tem uma barra para o `eDP-1` com brilho e bateria, e o módulo de GPU NVIDIA foi removido.
- **NixOS:** Intel no lugar de NVIDIA, GRUB em UEFI, kernel recente, firmware de áudio SOF, Bluetooth, bateria, KDE Plasma 6 e Hyprland no SDDM. Não há HD secundário: os pontos de montagem `/mnt/HDD` e `/mnt/Backup` foram removidos.

## Pré-requisitos

### 1. Sistema

- **NixOS** (recomendado). Todo o software é declarado em `nixos/configuration.nix`.
- **Arch Linux** também funciona, instalando os mesmos programas com `pacman`/AUR (veja abaixo).

### 2. Programas necessários

Lista completa em `environment.systemPackages` do `nixos/configuration.nix`. Os principais:

| Categoria  | Programas                                                                 |
| ---------- | ------------------------------------------------------------------------- |
| Base       | `git`, `stow`, `fish`, `neovim`, `kitty`, `yazi`, `btop`, `fastfetch`     |
| Desktop    | `hyprland` (ou `mango`), `waybar`, `rofi`, `hyprpaper`, `hyprlock`, `hyprpolkitagent` |
| Captura    | `grim`, `slurp`, `swappy`, `wl-clipboard`                                 |
| Mídia      | `mpv`, `yt-dlp`, `ffmpeg`, `playerctl`, `cava`, `wiremix`, `spotatui`     |
| Apps       | `firefox`, `qutebrowser`, `dolphin`, `obsidian`, `discord`, `easyeffects` |
| Jogos      | `steam`, `gamemode`, `mangohud`, `protonup-qt`                            |
| Neovim     | `gcc`, `tree-sitter`, `unzip`, `fd`, `fzf`, `ripgrep`, `lazygit` e os LSPs/formatadores usados pela config |

### 3. Como instalar

#### NixOS (sempre no `configuration.nix`, nunca com `nix profile` ou `nix-env`)

Adicione o pacote em `environment.systemPackages` e aplique:

```nix
environment.systemPackages = with pkgs; [
  git
  stow
  kitty
  waybar
  # novo programa aqui
];

# Programas com módulo próprio devem usar `programs.<nome>.enable`:
programs.hyprland.enable = true;
programs.steam.enable = true;
programs.fish.enable = true;
```

```sh
sudo nixos-rebuild switch -I nixos-config=$HOME/dotfiles/nixos/configuration.nix
```

Particularidades deste `configuration.nix`:

- Usa o canal **nixos-unstable** para alguns pacotes (`import <nixos-unstable>`). Adicione-o antes do primeiro rebuild:
  ```sh
  sudo nix-channel --add https://nixos.org/channels/nixos-unstable nixos-unstable
  sudo nix-channel --update
  ```
- Importa o `claude-desktop-nix-flake` via `builtins.getFlake`, então precisa de internet no rebuild.
- `nixos/hardware-configuration.nix` é específico desta máquina. Em outro computador, gere o seu:
  ```sh
  sudo nixos-generate-config --show-hardware-config > nixos/hardware-configuration.nix
  ```
- Ajuste também o usuário (`guigas`), o hostname, o driver de vídeo (NVIDIA) e os `fileSystems` para o seu hardware.

#### Arch Linux (`pacman`)

```sh
sudo pacman -S --needed \
  git stow fish neovim kitty yazi btop fastfetch \
  hyprland hyprpaper hyprlock hyprpolkitagent waybar rofi \
  grim slurp swappy wl-clipboard \
  mpv yt-dlp ffmpeg playerctl cava \
  firefox qutebrowser dolphin discord easyeffects \
  steam gamemode mangohud \
  gcc tree-sitter unzip fd fzf ripgrep lazygit
```

Alguns programas ficam só no AUR (com `yay` ou `paru`). Confira os nomes, pois mudam com o tempo:

```sh
yay -S wiremix spotatui obsidian ripdrag gpu-screen-recorder-ui protonup-qt mangowc
```

> `mangowc` só é necessário se for usar o pacote `mango` em vez do Hyprland. No NixOS ele **não** está no `configuration.nix` atual.

### 4. Aplicar as configs

```sh
git clone <url-deste-repo> ~/dotfiles
cd ~/dotfiles

# Um pacote por vez...
stow hypr waybar kitty fish nvim yazi rofi

# ...ou todos (exceto nixos)
stow btop cava fastfetch fish hypr kitty mango MangoHud nvim qalculate qutebrowser rofi spotatui swappy tuxedo waybar wiremix yazi
```

Se o Stow acusar conflito com um arquivo que já existe em `~/.config`, mova o arquivo antigo para um backup e rode de novo. Para remover um pacote: `stow -D <pacote>`.

Alguns arquivos de estado local são ignorados pelo git (`.gitignore`): `fish_variables`, a config do `spotatui` e `obsidian`.

Os wallpapers do `mango` e do `hyprpaper` apontam para `~/usr/Imagens/wallpapers/`. Crie essa pasta ou ajuste os caminhos.

## Padrão de uso: onde guardar cada coisa

A máquina tem **dois níveis de armazenamento**, e a regra é simples: o disco principal fica livre e rápido, e o resto vai para o disco secundário.

### Disco principal (SSD/NVMe): prioridade para o sistema

Guarde apenas:

- o sistema operacional;
- aplicativos leves;
- os jogos **mais jogados e pequenos**.

### Disco secundário (HDD ou SSD não primário): volume

> **No notebook (esta branch)** só existe o SSD de 512 GB, então não há disco secundário configurado. `Downloads`, `Documentos` e `Videos` ficam em `~` normalmente. Se usar um HD ou SSD externo, monte-o em `/mnt/HDD` (adicione o `fileSystems` no `configuration.nix` com `nofail`) e siga os passos abaixo.

No desktop (`main`) o disco secundário é o `/mnt/HDD` (1 TB, btrfs, label `HDD`). Há também o `/mnt/Backup` para backups. Os dois estão em `fileSystems` no `configuration.nix` com `nofail`, então o boot não trava se o disco não estiver conectado.

Use o disco secundário para:

- jogos grandes;
- arquivos em geral;
- vídeos e gravações;
- logs e dados de aplicativos que crescem sem controle;
- aplicativos difíceis de organizar (que espalham arquivos e dados por todo lado) ficam fora do disco principal;
- tudo o que não precisa de velocidade.

### Pastas `Downloads`, `Documentos` e `Videos`

Sempre que possível, crie essas três pastas **no disco secundário** e aponte o `$HOME` para elas com link simbólico:

```sh
mkdir -p /mnt/HDD/{Downloads,Documentos,Videos}

ln -s /mnt/HDD/Downloads  ~/Downloads
ln -s /mnt/HDD/Documentos ~/Documentos
ln -s /mnt/HDD/Videos     ~/Videos
```

Se as pastas já existirem em `~`, mova o conteúdo e remova a pasta vazia antes de criar o link:

```sh
mv ~/Downloads/* /mnt/HDD/Downloads/ && rmdir ~/Downloads
```

Os dotfiles já assumem esses caminhos: o `qutebrowser` baixa em `~/Downloads` e o `fish` usa `~/Documentos/Todo`.

Se o disco secundário estiver desconectado, os links ficam quebrados até ele voltar.

Para jogos grandes no Steam, adicione uma biblioteca em `/mnt/HDD` em **Steam → Configurações → Armazenamento**.
