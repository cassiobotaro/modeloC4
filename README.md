# Modelo C4 para documentação de arquiteturas

> ⚠️ **Aviso:** Este repositório está em manutenção. Seu conteúdo será substituído por algo mais completo, baseado nas seguintes referências da documentação oficial do Structurizr:
>
> - [Structurizr DSL Cookbook](https://docs.structurizr.com/dsl/cookbook/)
> - [Structurizr DSL Patterns](https://docs.structurizr.com/dsl/patterns/)
> - [Structurizr DSL FAQ](https://docs.structurizr.com/dsl/faq)

Este repositório contém todos os diagramas contidos na [apresentação do modelo C4](slides.pdf).

> ℹ️ **Nota:** Durante a migração, os exemplos abaixo podem estar quebrados.

## Gerando os diagramas

A imagem [`structurizr/structurizr`](https://hub.docker.com/r/structurizr/structurizr), executada via Docker, gera os diagramas. As funções abaixo encurtam os comandos. Elas usam sintaxe do zsh, então copie-as para o seu `~/.zshrc`.

```zsh
# structurizr (repassa o subcomando ao container: local, validate, ...)
function structurizr() {
    local -a opts
    case "$1" in
        local|playground) opts=(-p 8080:8080) ;;
    esac
    docker run --rm -it "${opts[@]}" \
        -u $(id -u):$(id -g) \
        -v "$PWD":/usr/local/structurizr/ \
        -e STRUCTURIZR_AUTOREFRESHINTERVAL=2000 \
        -e STRUCTURIZR_AUTOSAVEINTERVAL=5000 \
        -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes \
        "${STRUCTURIZR_IMAGE:-structurizr/structurizr}" "$@"
}
alias c4_local='structurizr local'
alias c4_validate='structurizr validate -workspace workspace.dsl'
alias c4_play='structurizr playground'

# c4_export <formato> [opções extras], ex: c4_export png -mode dark
# png e svg usam a tag local "playwright", mantida pelo c4_update
function c4_export() {
    local format=${1:?"The format must be specified."}
    local image=structurizr/structurizr
    [[ "$format" == (png|svg) ]] && image+=:playwright
    STRUCTURIZR_IMAGE=$image structurizr export \
        -workspace workspace.json -format "$format" -output diagrams "${@:2}"
}

# atualiza a latest e a variante -playwright da mesma versão,
# que recebe a tag local structurizr/structurizr:playwright
function c4_update() {
    docker pull structurizr/structurizr || return
    local version
    version=$(docker run --rm structurizr/structurizr version 2>&1 \
        | grep -oE 'structurizr: [0-9.]+' | cut -d' ' -f2)
    [[ -n "$version" ]] || { echo "não consegui descobrir a versão do structurizr" >&2; return 1; }
    docker pull "structurizr/structurizr:${version}-playwright" \
        && docker tag "structurizr/structurizr:${version}-playwright" structurizr/structurizr:playwright
}
```

Com exceção de `c4_update`, as funções trabalham no diretório atual. Entre no diretório do exemplo (ex.: `cd internetbanking`) antes de chamá-las.

### Baixar as imagens

`c4_update` baixa a versão mais recente da imagem e a variante `-playwright` da mesma versão, que é a única capaz de exportar PNG e SVG. A variante tem cerca de 2 GB. Rode antes do primeiro uso e sempre que quiser atualizar:

```zsh
c4_update
```

### Rodar localmente

`c4_local` sobe uma instância local do Structurizr em [http://localhost:8080](http://localhost:8080). A interface recarrega o `workspace.dsl` a cada 2 segundos e salva o layout ajustado à mão no `workspace.json` a cada 5 segundos.

```zsh
c4_local
```

### Validar

`c4_validate` valida o `workspace.dsl` do diretório atual, como faz o CI do repositório:

```zsh
c4_validate
```

### Exportar diagramas

`c4_export` exporta os diagramas do `workspace.json` para o diretório `diagrams`, no formato escolhido: `plantuml`, `plantuml/c4plantuml`, `mermaid`, `websequencediagrams`, `json`, `theme`, `static`, `png` ou `svg`. Os argumentos depois do formato vão direto para o comando `export`:

```zsh
c4_export mermaid
c4_export png -mode dark
```

### Playground

`c4_play` sobe um playground do Structurizr em [http://localhost:8080](http://localhost:8080), para experimentações rápidas:

```zsh
c4_play
```
