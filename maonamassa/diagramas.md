## ContainerDiagram

```mermaid
graph LR
  linkStyle default fill:#ffffff

  subgraph diagram ["Container View: Mão na Massa CMS"]
    style diagram fill:#ffffff,stroke:#ffffff

    1["<div style='font-weight: bold'>Admin</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Administrador de conteúdo.</div>"]
    style 1 fill:#ffffff,stroke:#1168bd,color:#1168bd
    2["<div style='font-weight: bold'>Usuário</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Consumidor de conteúdo.</div>"]
    style 2 fill:#ffffff,stroke:#1168bd,color:#1168bd

    subgraph 3 ["Mão na Massa CMS"]
      style 3 fill:#ffffff,stroke:#1168bd,color:#1168bd

      4["<div style='font-weight: bold'>Aplicação Web (SPA)</div><div style='font-size: 70%; margin-top: 0px'>[Container: Vue.js]</div><div style='font-size: 80%; margin-top:10px'>Oferece o conteúdo aos<br />usuários e o painel<br />administrativo pelo<br />navegador.</div>"]
      style 4 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      5["<div style='font-weight: bold'>Aplicativo Móvel</div><div style='font-size: 70%; margin-top: 0px'>[Container: Flutter]</div><div style='font-size: 80%; margin-top:10px'>Oferece o conteúdo aos<br />usuários pelo celular.</div>"]
      style 5 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      6["<div style='font-weight: bold'>Backend</div><div style='font-size: 70%; margin-top: 0px'>[Container: NestJS e TypeScript]</div><div style='font-size: 80%; margin-top:10px'>Gerencia e fornece o conteúdo<br />da plataforma e controla o<br />acesso.</div>"]
      style 6 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      7[("<div style='font-weight: bold'>Banco de Dados</div><div style='font-size: 70%; margin-top: 0px'>[Container: PostgreSQL]</div><div style='font-size: 80%; margin-top:10px'>Armazena as informações dos<br />usuários e o conteúdo.</div>")]
      style 7 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
    end

    1-. "<div>Administra o conteúdo usando</div><div style='font-size: 70%'></div>" .->4
    2-. "<div>Lê o conteúdo usando</div><div style='font-size: 70%'></div>" .->4
    2-. "<div>Lê o conteúdo usando</div><div style='font-size: 70%'></div>" .->5
    4-. "<div>Faz chamadas de API para</div><div style='font-size: 70%'>[JSON/HTTPS]</div>" .->6
    5-. "<div>Faz chamadas de API para</div><div style='font-size: 70%'>[JSON/HTTPS]</div>" .->6
    6-. "<div>Lê e grava em</div><div style='font-size: 70%'>[SQL/TCP]</div>" .->7

  end```

## ContextDiagram

```mermaid
graph LR
  linkStyle default fill:#ffffff

  subgraph diagram ["System Context View: Mão na Massa CMS"]
    style diagram fill:#ffffff,stroke:#ffffff

    1["<div style='font-weight: bold'>Admin</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Administrador de conteúdo.</div>"]
    style 1 fill:#ffffff,stroke:#1168bd,color:#1168bd
    2["<div style='font-weight: bold'>Usuário</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Consumidor de conteúdo.</div>"]
    style 2 fill:#ffffff,stroke:#1168bd,color:#1168bd
    3["<div style='font-weight: bold'>Mão na Massa CMS</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Plataforma que publica<br />conteúdo para usuários e<br />permite que administradores o<br />gerenciem.</div>"]
    style 3 fill:#ffffff,stroke:#1168bd,color:#1168bd

    1-. "<div>Administra o conteúdo do</div><div style='font-size: 70%'></div>" .->3
    2-. "<div>Lê o conteúdo publicado no</div><div style='font-size: 70%'></div>" .->3

  end```
