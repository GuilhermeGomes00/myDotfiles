# Neovim IDE

Configuração modular para Neovim 0.12+, NixOS ou Arch Linux, Wayland e Kitty. O ponto de
entrada é `init.lua`; opções, autocmds e utilitários ficam em `lua/config/`, e
cada área de plugins possui um arquivo pequeno em `lua/plugins/`.

## Manutenção

- `:Lazy` gerencia plugins; as revisões ficam fixadas em `lazy-lock.json`.
- `:Mason` gerencia ferramentas externas; no NixOS, a maioria vem do Nixpkgs.
- `:MasonToolsInstall` reinstala ferramentas ausentes; o
  [mason-tool-installer](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim)
  também verifica a lista de `lua/plugins/tools.lua` ao iniciar, sem atualizar
  automaticamente ferramentas já instaladas.
- `:ConformInfo`, `:LspInfo` e `:checkhealth` ajudam no diagnóstico.
- Markdown usa o ftplugin nativo do Neovim, Treesitter (`markdown` e
  `markdown_inline`), LSP e completion geral. A continuação de listas usa um
  mapeamento local de Enter para manter os marcadores e incrementar números.
- `:FormatToggle` desativa ou reativa format on save no buffer atual.
- As sessões são salvas pelo Persistence ao sair, mas só são restauradas por
  comando. Abrir `nvim .` nunca restaura uma sessão automaticamente.
- Snippets pessoais seguem o formato VS Code em `snippets/`; os snippets C#
  iniciais estão em `snippets/csharp.json`.

## Dependências externas no NixOS 26.05

A configuração usa pacotes Nix para servidores, formatadores, linters e
adaptadores que frequentemente distribuem binários incompatíveis com NixOS.
Lazy continua gerenciando os plugins. No NixOS, Mason mantém Roslyn e os bundles
Java; o PATH do sistema tem prioridade. Se já instalou outras ferramentas no
Mason, remova as duplicatas por `:Mason` depois de verificar os pacotes Nix.

Adicione os itens abaixo à lista existente `environment.systemPackages` em
`/etc/nixos/configuration.nix` (os SDKs .NET 9 e 10, Go, Node e JDK 21 já
estão declarados no sistema auditado):

```nix
# Dentro de environment.systemPackages = with pkgs; [ ... ];
gcc tree-sitter unzip
(python3.withPackages (ps: [ ps.debugpy ps.pytest ]))
gopls jdt-language-server vtsls basedpyright lua-language-server clang-tools
bash-language-server vscode-langservers-extracted marksman taplo yaml-language-server
csharpier gofumpt prettier ruff google-java-format stylua shfmt shellcheck cspell eslint_d
netcoredbg delve vscode-js-debug
fd fzf bat ripgrep wl-clipboard lazygit
(writeShellScriptBin "codelldb" ''
  exec ${vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb "$@"
'')
```

Após aplicar o sistema, use GNU Stow a partir da raiz dos dotfiles para vincular
`nvim/.config/nvim` a `~/.config/nvim`, caso ainda não esteja vinculado.
No primeiro uso, Lazy instala os plugins e Mason instala Roslyn, java-test e
java-debug-adapter. Reinicie o Neovim após a instalação dos bundles Java. Use
`:Mason`, `:MasonLog`, `:ConformInfo`, `:LspInfo` e `:checkhealth`
para diagnóstico. `:NeotestJava setup` instala o JUnit Platform Console;
projetos também precisam de seus próprios runners e dependências de testes.

O JDTLS usa Java 21+ de `JAVA_HOME` ou do PATH. O Python fornecido acima
inclui debugpy e pytest; ambientes virtuais de projetos podem exigir pytest
próprio. A instalação dos parsers requer `tree-sitter`, compilador C, curl e
tar. O JDK, Node, npm, Go e os SDKs .NET devem permanecer disponíveis no PATH.
Para ESLint e ferramentas de teste JS/TS, configure as dependências no projeto.

Não é necessário habilitar `nix-ld` para os pacotes Nix listados. O executável ELF do Roslyn distribuído pelo Mason não inicia neste NixOS;
a configuração executa sua DLL diretamente com o .NET do sistema, sem modo
daemon. Atualizações do pacote podem mudar esse caminho. Outros executáveis
pré-compilados podem exigir ajustes no NixOS. Em outras
distribuições, a lista original de ferramentas do Mason continua ativa.

## Transparência

O Ashen usa fundo transparente, permitindo que o fundo do Kitty apareça.
Alpha real é responsabilidade do terminal. Para 90%, a opção correspondente
do Kitty é `background_opacity 0.90`; esta configuração não altera o Kitty.

## Keymaps

`<leader>` é espaço. Os movimentos e comandos nativos abaixo são os do Vim e
Neovim; os demais aparecem porque esta configuração os define explicitamente.

### Movimentação básica

| Keymap | Ação |
|---|---|
| `h` / `j` / `k` / `l` | esquerda / baixo / cima / direita |
| `w` / `b` / `e` | próxima palavra / palavra anterior / fim da palavra |
| `0` / `^` / `$` | início da linha / primeiro caractere não branco / fim da linha |
| `gg` / `G` | início / fim do buffer |
| `<C-d>` / `<C-u>` | descer / subir meia tela |
| `/` / `?`, `n` / `N` | buscar para frente / trás; próximo / anterior resultado |
| `%` | ir ao delimitador correspondente |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | navegar para a janela à esquerda / abaixo / acima / direita |
| `<Esc>` | limpar destaque da busca |

### Vim motions / text objects

| Keymap | Ação |
|---|---|
| `iw` / `aw` | palavra interna / palavra com espaços adjacentes |
| `i"` / `a"`, `i'` / `a'`, `` i` `` / `` a` `` | texto interno / incluindo aspas |
| `i(`/`a(`, `i[`/`a[`, `i{`/`a{` | texto interno / incluindo delimitadores |
| `af` / `if` | função ao redor / interior (Treesitter) |
| `ac` / `ic` | classe ao redor / interior (Treesitter) |
| `aa` / `ia` | argumento ao redor / interior (Treesitter) |
| `<leader>mf` / `<leader>mF` | próxima função / função anterior (Treesitter) |
| `<leader>mc` / `<leader>mC` | próxima classe / classe anterior (Treesitter) |
| `f` / `F` / `t` / `T` | buscar / mover até caractere na linha; Flash realça destinos e permite repetir |
| `<leader>j` | busca com rótulos Flash |
| `<leader>J` | busca de nós Treesitter com Flash |

### Keymaps pessoais

| Keymap | Ação |
|---|---|
| `H` / `L` | buffer anterior / próximo |
| `<leader><S-Tab>` / `<S-Tab>` (Normal) | buffer anterior / próximo na ordem visual da barra |
| `<leader>w` | salvar arquivo |
| `<leader>bd` / `<leader>q` | fechar buffer; pergunta se salva alterações |
| `<leader>Q` | fechar o Neovim |
| `<leader>nf` | criar arquivo genérico no diretório do buffer/projeto |
| `<leader>nc` / `<leader>nj` / `<leader>nh` | criar tipo C# / arquivo Java / arquivo C |
| `<` / `>` (visual) | diminuir / aumentar recuo mantendo seleção |

### bufferline.nvim

Os buffers abertos aparecem como abas na parte superior, inclusive com um único
buffer. Em Normal mode, `Space` seguido de `Shift+Tab` volta e `Shift+Tab` avança
na ordem visual da barra, mesmo após reorganizar com `:BufferLineMovePrev` ou
`:BufferLineMoveNext`. Em Insert/Select, Blink e snippets continuam usando Tab.

### nvim-tree.lua

| Keymap | Ação |
|---|---|
| `<leader>e` | abrir, focar ou fechar o explorer |
| `a` / `r` / `d` | criar / renomear / apagar arquivo ou diretório |
| `x` / `c` / `p` | recortar / copiar / colar |
| `H` | alternar arquivos ocultos |

### fzf-lua

| Keymap | Ação |
|---|---|
| `<leader>ff` / `<leader>fg` | procurar arquivo / texto no projeto |
| `<leader>fb` / `<leader>fw` | buffers / palavra sob o cursor |
| `<leader>fs` / `<leader>fS` | símbolos do arquivo / projeto |
| `<leader>fr` | referências LSP |
| `<leader>fc` / `<leader>fh` / `<leader>fo` | comandos / ajuda / arquivos recentes |

### blink.cmp

| Keymap | Ação |
|---|---|
| `<C-Space>` | abrir completion ou alternar documentação |
| `<C-n>` / `<C-p>` / `<Down>` / `<Up>` | próxima / anterior sugestão |
| `<Tab>` / `<S-Tab>` | próxima/anterior sugestão, avançar/voltar snippet; `<Tab>` também sai de pares com tabout se as ações anteriores não se aplicarem |
| `<CR>` | aceitar sugestão selecionada ou inserir nova linha |
| `<C-e>` | cancelar completion |
| `<C-k>` | alternar documentação da sugestão |
| `<C-b>` / `<C-f>` | rolar documentação da sugestão |

### tabout.nvim

| Keymap | Ação |
|---|---|
| `<Tab>` | sair de `()`, `[]`, `{}`, aspas e crases após Blink e snippets recusarem a tecla; nos demais casos mantém inserção/recuo padrão |

### flash.nvim

| Keymap | Ação |
|---|---|
| `<leader>j` | buscar texto com rótulos e saltar para uma posição |
| `<leader>J` | buscar e selecionar nós Treesitter |
| `f` / `F` / `t` / `T` | motions nativos realçados pelo Flash; `;` e `,` repetem o movimento |

### mini.surround

| Keymap | Ação |
|---|---|
| `sa` | adicionar delimitador em um movimento ou seleção visual |
| `sd` | apagar delimitador ao redor |
| `sr` | substituir delimitador |
| `sf` / `sF` | encontrar delimitador à direita / esquerda |
| `sh` | realçar delimitador |

### LSP e diagnósticos

| Keymap | Ação |
|---|---|
| `gd` / `gD` | definição / declaração |
| `grr` / `gri` | referências / implementação |
| `K` | hover/documentação |
| `<leader>rn` / `<leader>ca` | renomear símbolo / ação de código |
| `[d` / `]d` | diagnóstico anterior / próximo |
| `<leader>cd` / `<leader>ch` | diagnóstico da linha / alternar inlay hints |

### Conform

| Keymap | Ação |
|---|---|
| `<leader>cf` | formatar buffer ou seleção |

### Trouble

| Keymap | Ação |
|---|---|
| `<leader>xx` / `<leader>xb` | diagnósticos do projeto / buffer |
| `<leader>xs` / `<leader>xr` / `<leader>xq` | símbolos / referências / quickfix |
| `<leader>xt` | TODOs no Trouble |

### gitsigns.nvim

| Keymap | Ação |
|---|---|
| `]h` / `[h` | próximo / anterior hunk |
| `<leader>gs` / `<leader>gr` | stage / reset hunk |
| `<leader>gp` / `<leader>gb` / `<leader>gd` | preview / alternar blame / diff do arquivo |

### Snacks.terminal

| Keymap | Ação |
|---|---|
| `<leader>tt`, `<C-'>`, `<C-/>` ou `<C-_>` | alternar o mesmo terminal flutuante do projeto |
| `<leader>gg` | abrir/alternar LazyGit (requer `lazygit`) |
| `<Esc><Esc>` | sair do modo terminal |
| `q` (padrão Snacks) | esconder a janela do terminal |
| `gf` (padrão Snacks) | abrir o arquivo sob o cursor |

### nvim-dap

| Keymap | Ação |
|---|---|
| `<F5>` / `<F9>` | iniciar/continuar debug / alternar breakpoint |
| `<F10>` / `<F11>` / `<S-F11>` | step over / into / out |
| `<leader>du` / `<leader>dr` | interface / REPL do debugger |
| `<leader>dx` / `<leader>dl` | encerrar / repetir debug |

### neotest

| Keymap | Ação |
|---|---|
| `<leader>tn` / `<leader>tf` / `<leader>ta` | testar função / arquivo / suíte |
| `<leader>td` / `<leader>ts` | debugar teste / alternar resumo |
| `<leader>to` / `<leader>tp` | abrir output / alternar painel |

### persistence.nvim

| Keymap | Ação |
|---|---|
| `<leader>ss` / `<leader>sS` | restaurar sessão do projeto / selecionar sessão |
| `<leader>sl` / `<leader>sd` | restaurar última sessão / não salvar sessão atual |

### todo-comments.nvim

| Keymap | Ação |
|---|---|
| `]t` / `[t` | próximo / anterior TODO |
| `<leader>ft` | procurar TODOs |

### Markdown local

| Keymap | Ação |
|---|---|
| `<CR>` em item de lista | continuar lista com o mesmo marcador ou próximo número |

`nvim-colorizer.lua` não define keymaps; oferece os comandos `:ColorizerToggle`,
`:ColorizerAttachToBuffer`, `:ColorizerDetachFromBuffer` e
`:ColorizerReloadAllBuffers`.

O Markdown mantém `formatoptions`, `comments` e `formatlistpat` do ftplugin
nativo; um mapeamento local de Enter continua marcadores `-`, `*`, `+` e listas
numeradas. O mapeamento primeiro aceita completion do Blink e mantém o
comportamento de pares do nvim-autopairs fora de itens de lista. LSP,
completion, formatação e spellcheck são gerais e continuam disponíveis em
Markdown.

Os comandos de criação geram uma classe Java executável com
`public static void main`, um arquivo C com `int main(void)`, ou, no caso do
C#, mantêm a seleção existente entre Class, Interface, Record, Enum e
Controller.
