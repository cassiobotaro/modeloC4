# AGENTS.md

Este repositório guarda os exemplos de diagramas C4 da [apresentação](slides.pdf), escritos em Structurizr DSL. Cada pasta na raiz é um exemplo independente. Este arquivo diz a agentes de código como editar, validar e exportar esses exemplos sem perder o layout feito à mão.

## Estrutura de cada exemplo

As pastas `cms/`, `imersaofc/`, `internetbanking/` e `maonamassa/` seguem o mesmo formato:

| Arquivo | Papel | Quem altera |
|---|---|---|
| `workspace.dsl` | Fonte do modelo e das views | Você |
| `workspace.json` | Gerado pela interface do Structurizr a partir do DSL. Guarda o layout manual das views sem `autoLayout` | Só a interface do Structurizr |
| `<View>.png`, `<View>-key.png` | Diagrama e legenda exportados no modo claro, um par por view | O export, rodado localmente |
| `<View>-dark.png`, `<View>-key-dark.png` | O mesmo par exportado no modo escuro. O export ignora a versão escura das views de imagem do PlantUML (`Code` e `Dynamic-Sequence`, no `internetbanking`): converta o SVG do campo `contentDark` do `workspace.json` para PNG, por exemplo com o Inkscape | O export, rodado localmente |
| `README.md` | Mostra os diagramas no GitHub, com `<picture>` escolhendo o PNG claro ou escuro conforme o tema de quem lê | Você, ao criar ou remover uma view |
| `docs/` (só em `cms/`) | Documentação importada pelo `!docs` | Você |
| `theme.json` (só em `internetbanking/`) | Tema local referenciado pelo DSL | Você |

A pasta `experimento/` não é um exemplo: ela guarda as fotos dos desenhos feitos à mão no experimento da apresentação, com um `README.md` que as mostra, e não tem DSL.

## Regras

- Edite só o `workspace.dsl`. Nunca edite o `workspace.json` à mão: ele guarda posições de elementos e vértices de relações ligados aos identificadores do modelo.
- Não renomeie identificadores de elementos nem chaves de views (`"ContainerDiagram"`, `"SystemContext"` etc.). O layout salvo no `workspace.json` se perde quando a chave muda.
- Use temas embutidos na imagem Docker (`theme amazon-web-services-2025.07`) ou arquivos locais. O serviço `static.structurizr.com` foi desativado em 30/09/2026, e o `validate` falha quando não consegue baixar um tema.
- Escreva nomes, descrições e rótulos em português. As palavras-chave do DSL ficam em inglês.
- Use a sintaxe atual do DSL. Não escreva `enterprise`, `!extend`, `!ref`, `branding`, `dashed true|false` nem `location`.
- Garanta o contraste nos dois modos, claro e escuro: o texto precisa de no mínimo 4,5:1 sobre o fundo da caixa, e bordas e setas de 3:1 contra o fundo da tela (`#ffffff` no claro, `#111111` no escuro). Elementos sem cor definida também contam, porque o Structurizr calcula a borda a partir do fundo e ela pode sumir. Separar as cores em blocos `light { }` e `dark { }`, como em `cms/`, `imersaofc/` e `maonamassa/`, não é obrigatório, mas é a boa prática: uma cor de texto ou borda raramente passa nos dois fundos ao mesmo tempo. A exceção é o `internetbanking/`, que reproduz o exemplo do c4model.com e deve ficar fiel às cores do original, mesmo abaixo desses contrastes.

## Comandos

Rode todos os comandos de dentro da pasta do exemplo. Eles usam a imagem `structurizr/structurizr`, na mesma versão fixada no CI (`2026.10.26`).

Validar o DSL, como faz o CI:

```bash
docker run --rm -u $(id -u):$(id -g) -v "$PWD":/usr/local/structurizr \
    -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes \
    structurizr/structurizr:2026.10.26 validate -workspace workspace.dsl
```

Troque `validate` por `inspect` para ver avisos de boas práticas, como elementos sem descrição.

Abrir a interface em `http://localhost:8080`, que recarrega o DSL e grava o `workspace.json` com o layout:

```bash
docker run --rm -it -p 8080:8080 -u $(id -u):$(id -g) -v "$PWD":/usr/local/structurizr \
    -e STRUCTURIZR_AUTOREFRESHINTERVAL=2000 -e STRUCTURIZR_AUTOSAVEINTERVAL=5000 \
    -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes \
    structurizr/structurizr:2026.10.26 local
```

Exportar PNGs a partir do `workspace.json`. Só a variante `-playwright` da imagem exporta PNG e SVG:

```bash
docker run --rm -u $(id -u):$(id -g) -v "$PWD":/usr/local/structurizr \
    -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes \
    structurizr/structurizr:2026.10.26-playwright export \
    -workspace workspace.json -format png -output diagrams
```

Exporte a partir do `workspace.json`, nunca do `workspace.dsl`: o export do DSL ignora o layout manual. Por isso, depois de mudar o DSL, abra o exemplo na interface para atualizar o `workspace.json` antes de exportar. Os PNGs versionados ficam na raiz da pasta, então copie-os de `diagrams/` para lá. Depois rode o export de novo com `-mode dark` e copie os PNGs para a raiz com o sufixo `-dark` antes da extensão (`Containers-dark.png`, `Containers-key-dark.png`). O README traz atalhos zsh para estes comandos.

## CI

O workflow `.github/workflows/validate.yml` valida todos os `.dsl` versionados a cada push ou pull request que altere um deles. Quando atualizar a versão da imagem, atualize o workflow, este arquivo e o README juntos.

O CI não gera imagens. A branch `main` exige pull request, e o `GITHUB_TOKEN` não pode ser liberado dessa regra, então um commit automático feito pelo Actions é recusado.

## Commits

As mensagens seguem o formato `tipo: descrição` em português, com o verbo no presente: `docs: atualiza as funções do Structurizr no README`. Os tipos já usados no histórico são `docs`, `style`, `refactor`, `chore` e `ci`.
