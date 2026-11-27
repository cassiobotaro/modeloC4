## ContainerDiagram

```mermaid
graph TB
  linkStyle default fill:#ffffff

  subgraph diagram ["Container View: Full Cycle Gateway"]
    style diagram fill:#ffffff,stroke:#ffffff

    1["<div style='font-weight: bold'>Cliente</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Sistema que solicita o<br />pagamento.</div>"]
    style 1 fill:#ffffff,stroke:#666666,color:#666666
    2["<div style='font-weight: bold'>Lojista</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Acompanha as transações de<br />pagamento.</div>"]
    style 2 fill:#ffffff,stroke:#666666,color:#666666
    3["<div style='font-weight: bold'>Operadora da Gateway</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Acompanha as métricas de<br />transações de pagamento.</div>"]
    style 3 fill:#ffffff,stroke:#b45309,color:#b45309

    subgraph 4 ["Full Cycle Gateway"]
      style 4 fill:#ffffff,stroke:#1168bd,color:#1168bd

      11[("<div style='font-weight: bold'>Requisições de Transações</div><div style='font-size: 70%; margin-top: 0px'>[Container: MySQL schema]</div><div style='font-size: 80%; margin-top:10px'>Armazena as requisições de<br />transações de pagamento.</div>")]
      style 11 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      13[("<div style='font-weight: bold'>Transações</div><div style='font-size: 70%; margin-top: 0px'>[Container: MySQL schema]</div><div style='font-size: 80%; margin-top:10px'>Armazena as transações de<br />pagamento.</div>")]
      style 13 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      15[("<div style='font-weight: bold'>Métricas de pagamento</div><div style='font-size: 70%; margin-top: 0px'>[Container: Prometheus]</div><div style='font-size: 80%; margin-top:10px'>Armazena métricas de<br />pagamento.</div>")]
      style 15 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      17["<div style='font-weight: bold'>Dashboard de métricas</div><div style='font-size: 70%; margin-top: 0px'>[Container: Grafana]</div><div style='font-size: 80%; margin-top:10px'>Exibe métricas de pagamentos.</div>"]
      style 17 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      21["<div style='font-weight: bold'>Painel de Controle</div><div style='font-size: 70%; margin-top: 0px'>[Container: Next.js]</div><div style='font-size: 80%; margin-top:10px'>Monitora as transações de<br />pagamento e seus status.</div>"]
      style 21 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      5["<div style='font-weight: bold'>Backend</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nest.js]</div><div style='font-size: 80%; margin-top:10px'>API que recebe a solicitação<br />de pagamento.</div>"]
      style 5 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      8["<div style='font-weight: bold'>Processador de pagamentos</div><div style='font-size: 70%; margin-top: 0px'>[Container: Go]</div><div style='font-size: 80%; margin-top:10px'>Processa pagamento:<br />autorizando ou rejeitando.</div>"]
      style 8 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
    end

    8-. "<div>Envia resultado da transação<br />pelo tópico<br />transactions_result para</div><div style='font-size: 70%'>[Kafka]</div>" .->5
    5-. "<div>Lê e grava requisições de<br />transação em</div><div style='font-size: 70%'>[MySQL Protocol]</div>" .->11
    8-. "<div>Lê e grava transações em</div><div style='font-size: 70%'>[MySQL Protocol]</div>" .->13
    15-. "<div>Coleta métricas de pagamento<br />de</div><div style='font-size: 70%'>[HTTP (/metrics)]</div>" .->8
    17-. "<div>Consulta métricas de<br />pagamento em</div><div style='font-size: 70%'>[PromQL]</div>" .->15
    3-. "<div>Visualiza dashboards de<br />métricas em</div><div style='font-size: 70%'>[HTTPS]</div>" .->17
    2-. "<div>Solicita dados das transações<br />em</div><div style='font-size: 70%'>[HTTPS]</div>" .->21
    21-. "<div>Recupera informações de<br />pagamento de</div><div style='font-size: 70%'>[HTTPS/JSON]</div>" .->5
    1-. "<div>Solicita pagamento em</div><div style='font-size: 70%'>[HTTPS/JSON]</div>" .->5
    5-. "<div>Envia dados de pagamento pelo<br />tópico transactions para</div><div style='font-size: 70%'>[Kafka]</div>" .->8

  end```

## ContextDiagram

```mermaid
graph TB
  linkStyle default fill:#ffffff

  subgraph diagram ["System Context View: Full Cycle Gateway"]
    style diagram fill:#ffffff,stroke:#ffffff

    1["<div style='font-weight: bold'>Cliente</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Sistema que solicita o<br />pagamento.</div>"]
    style 1 fill:#ffffff,stroke:#666666,color:#666666
    2["<div style='font-weight: bold'>Lojista</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Acompanha as transações de<br />pagamento.</div>"]
    style 2 fill:#ffffff,stroke:#666666,color:#666666
    3["<div style='font-weight: bold'>Operadora da Gateway</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Acompanha as métricas de<br />transações de pagamento.</div>"]
    style 3 fill:#ffffff,stroke:#b45309,color:#b45309
    4["<div style='font-weight: bold'>Full Cycle Gateway</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Gateway que recebe, processa<br />e monitora transações de<br />pagamento.</div>"]
    style 4 fill:#ffffff,stroke:#1168bd,color:#1168bd

    3-. "<div>Visualiza dashboards de<br />métricas em</div><div style='font-size: 70%'>[HTTPS]</div>" .->4
    2-. "<div>Solicita dados das transações<br />em</div><div style='font-size: 70%'>[HTTPS]</div>" .->4
    1-. "<div>Solicita pagamento em</div><div style='font-size: 70%'>[HTTPS/JSON]</div>" .->4

  end```

## LiveDeployment

```mermaid
graph TB
  linkStyle default fill:#ffffff

  subgraph diagram ["Deployment View: Full Cycle Gateway - Live"]
    style diagram fill:#ffffff,stroke:#ffffff

    subgraph 25 ["US-East-1"]
      style 25 fill:#ffffff,stroke:#888888,color:#222222

      subgraph 26 ["Autoscaling group frontend"]
        style 26 fill:#ffffff,stroke:#888888,color:#222222

        subgraph 27 ["Amazon EC2 - Frontend"]
          style 27 fill:#ffffff,stroke:#888888,color:#222222

          28["<div style='font-weight: bold'>Painel de Controle</div><div style='font-size: 70%; margin-top: 0px'>[Container: Next.js]</div><div style='font-size: 80%; margin-top:10px'>Monitora as transações de<br />pagamento e seus status.</div>"]
          style 28 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
        end

      end

      subgraph 29 ["Autoscaling group backend"]
        style 29 fill:#ffffff,stroke:#888888,color:#222222

        subgraph 30 ["Amazon EC2 - Backend"]
          style 30 fill:#ffffff,stroke:#888888,color:#222222

          31["<div style='font-weight: bold'>Backend</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nest.js]</div><div style='font-size: 80%; margin-top:10px'>API que recebe a solicitação<br />de pagamento.</div>"]
          style 31 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
        end

      end

      subgraph 33 ["Amazon EC2 - Processor"]
        style 33 fill:#ffffff,stroke:#888888,color:#222222

        34["<div style='font-weight: bold'>Processador de pagamentos</div><div style='font-size: 70%; margin-top: 0px'>[Container: Go]</div><div style='font-size: 80%; margin-top:10px'>Processa pagamento:<br />autorizando ou rejeitando.</div>"]
        style 34 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      end

      subgraph 37 ["Managed Grafana"]
        style 37 fill:#ffffff,stroke:#888888,color:#222222

        38["<div style='font-weight: bold'>Dashboard de métricas</div><div style='font-size: 70%; margin-top: 0px'>[Container: Grafana]</div><div style='font-size: 80%; margin-top:10px'>Exibe métricas de pagamentos.</div>"]
        style 38 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      end

      subgraph 39 ["Managed Prometheus"]
        style 39 fill:#ffffff,stroke:#888888,color:#222222

        40[("<div style='font-weight: bold'>Métricas de pagamento</div><div style='font-size: 70%; margin-top: 0px'>[Container: Prometheus]</div><div style='font-size: 80%; margin-top:10px'>Armazena métricas de<br />pagamento.</div>")]
        style 40 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
      end

      subgraph 43 ["Amazon RDS backend"]
        style 43 fill:#ffffff,stroke:#888888,color:#222222

        subgraph 44 ["MySQL - Backend"]
          style 44 fill:#ffffff,stroke:#888888,color:#222222

          45[("<div style='font-weight: bold'>Requisições de Transações</div><div style='font-size: 70%; margin-top: 0px'>[Container: MySQL schema]</div><div style='font-size: 80%; margin-top:10px'>Armazena as requisições de<br />transações de pagamento.</div>")]
          style 45 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
        end

      end

      subgraph 47 ["Amazon RDS processor"]
        style 47 fill:#ffffff,stroke:#888888,color:#222222

        subgraph 48 ["MySQL - Processor"]
          style 48 fill:#ffffff,stroke:#888888,color:#222222

          49[("<div style='font-weight: bold'>Transações</div><div style='font-size: 70%; margin-top: 0px'>[Container: MySQL schema]</div><div style='font-size: 80%; margin-top:10px'>Armazena as transações de<br />pagamento.</div>")]
          style 49 fill:#ffffff,stroke:#2b6cb0,color:#2b6cb0
        end

      end

    end

    28-. "<div>Recupera informações de<br />pagamento de</div><div style='font-size: 70%'>[HTTPS/JSON]</div>" .->31
    34-. "<div>Envia resultado da transação<br />pelo tópico<br />transactions_result para</div><div style='font-size: 70%'>[Kafka]</div>" .->31
    31-. "<div>Envia dados de pagamento pelo<br />tópico transactions para</div><div style='font-size: 70%'>[Kafka]</div>" .->34
    40-. "<div>Coleta métricas de pagamento<br />de</div><div style='font-size: 70%'>[HTTP (/metrics)]</div>" .->34
    38-. "<div>Consulta métricas de<br />pagamento em</div><div style='font-size: 70%'>[PromQL]</div>" .->40
    31-. "<div>Lê e grava requisições de<br />transação em</div><div style='font-size: 70%'>[MySQL Protocol]</div>" .->45
    34-. "<div>Lê e grava transações em</div><div style='font-size: 70%'>[MySQL Protocol]</div>" .->49

  end```
