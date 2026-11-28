/*
 * Tradução para o português do exemplo de Internet Banking do c4model.com.
 *
 * Original: Simon Brown, https://c4model.com/example
 * Licença: Creative Commons Attribution 4.0 International (CC BY 4.0)
 * Alterações: nomes, descrições, rótulos e tags traduzidos; cores ajustadas
 * para contraste nos modos claro e escuro; formas movidas para o theme.json.
 */
workspace "Sistema de Internet Banking" {

    description "Diagramas de exemplo do modelo C4 para um sistema fictício de Internet Banking."

    model {
        !identifiers hierarchical

        properties {
            structurizr.groupSeparator /
        }

        customer = person "Cliente Pessoa Física" "Cliente do banco com uma ou mais contas pessoais." {
            tag "Cliente"
        }

        group "Amazon Web Services" {
            email = softwareSystem "Amazon Simple Email Service" "Provedor de e-mail na nuvem." {
                tag "Amazon Simple Email Service"
            }
        }

        group "Big Bank" {
            supportStaff = person "Equipe de Atendimento" "Equipe de atendimento ao cliente do banco." {
                tag "Equipe do Banco"
            }
            backoffice = person "Equipe de Back Office" "Equipe de administração e suporte do banco." {
                tag "Equipe do Banco"
            }

            coreBankingSystem = softwareSystem "Sistema Bancário Central" "Executa as funções centrais do banco, como cadastro de clientes, gestão de contas e transações." {
                tag "Sistema Bancário Central"

                perspectives {
                    "Responsável" "Time A"
                }
            }

            atm = softwareSystem "Caixa Eletrônico" "Permite que os clientes saquem dinheiro e consultem o saldo das contas." {
                tag "Caixa Eletrônico"

                perspectives {
                    "Responsável" "Time B"
                }
            }

            internetBankingSystem = softwareSystem "Sistema de Internet Banking" "Permite que os clientes consultem suas contas e façam pagamentos pela web." {
                tag "Sistema de Internet Banking"

                customer -> internetBankingSystem "Consulta saldos e faz pagamentos usando"
                internetBankingSystem -> coreBankingSystem "Obtém informações de contas e faz pagamentos usando"
                internetBankingSystem -> email "Envia e-mails aos clientes usando"
                email -> customer "Envia e-mails para"

                ui = container "Interface Web" "Aplicação de página única que oferece as funções de Internet Banking aos clientes pelo navegador." "JavaScript e Angular" {
                    tag "Aplicação de Página Única"
                }

                staticContent = container "Conteúdo Estático" "HTML, CSS, JavaScript etc." "Diretório" {
                    tag "Diretório"
                }

                databaseSchema = container "Banco de Dados" "Informações das contas de usuário, logs de acesso etc." "Schema de banco de dados MySQL" {
                    tag "Schema de Banco Relacional"
                }

                statementStore = container "Repositório de Extratos" "Extratos das contas gerados como arquivos PDF." "Bucket do Amazon S3" {
                    tag "Bucket do Amazon S3"
                }

                backend = container "Backend" "Oferece as funções de Internet Banking por uma API JSON/HTTP." "Java e Spring Boot" {
                    tag "Aplicação no Servidor"
                    ui -> this "Faz requisições de API para" "JSON/HTTP"

                    signinApi = component "API de Login" "Endpoint de API para o login do cliente." "Spring MVC"
                    accountsSummaryApi = component "API de Resumo de Contas" "Endpoint de API com o resumo das contas bancárias." "Spring MVC"
                    statementApi = component "API de Extratos" "Endpoint de API para acesso aos extratos em PDF." "Spring MVC"
                    statementComponent = component "Componente de Extratos" "Dá acesso aos extratos em PDF." "Spring Bean"
                    securityComponent = component "Componente de Segurança" "Oferece as funções de login, troca de senha etc." "Spring Bean"
                    coreBankingSystemAdapter = component "Adaptador do Sistema Bancário Central" "Wrapper Java em torno da API do Sistema Bancário Central." "Spring Bean"
                    emailComponent = component "Componente de E-mail" "Envia e-mails aos usuários." "Spring Bean"

                    ui -> signinApi "Faz requisições de login para" "JSON/HTTP"
                    ui -> accountsSummaryApi "Solicita a lista de contas bancárias a" "JSON/HTTP"
                    ui -> statementApi "Solicita extratos a" "JSON/HTTP"
                    signinApi -> securityComponent "Valida as credenciais usando"
                    accountsSummaryApi -> coreBankingSystemAdapter "Solicita listas de contas bancárias a"
                    accountsSummaryApi -> securityComponent "Valida o token de autenticação usando"
                    securityComponent -> databaseSchema "Lê e grava em" "Protocolo MySQL"
                    securityComponent -> emailComponent "Envia e-mails usando"
                    coreBankingSystemAdapter -> coreBankingSystem "Faz requisições de API para" "XML/HTTPS"
                    statementApi -> securityComponent "Valida o token de autenticação usando"
                    statementApi -> statementComponent "Solicita extratos a"
                    statementComponent -> statementStore "Lê e grava em" "API do AWS S3/HTTP"
                    statementComponent -> coreBankingSystemAdapter "Solicita informações de extrato a"
                    emailComponent -> email "Envia e-mails aos clientes usando" "API do AWS SES/HTTP"
                }

                customer -> staticContent "Carrega a interface a partir de"
                customer -> ui "Consulta saldos e faz pagamentos usando"
                staticContent -> ui "Entrega" {
                    properties {
                        structurizr.inspection.model.relationship.technology ignore
                    }
                }

                perspectives {
                    "Responsável" "Time C"
                }
            }
        }

        customer -> supportStaff "Tira dúvidas com" "Telefone"
        supportStaff -> coreBankingSystem "Atende os clientes usando"
        customer -> atm "Saca dinheiro usando"
        atm -> coreBankingSystem "Faz transações usando"
        backoffice -> coreBankingSystem "Investiga e resolve problemas usando"

        dev = deploymentEnvironment "Desenvolvimento" {
            wan = deploymentNode "Rede de Longa Distância do Big Bank" {
                laptop = deploymentNode "Notebook do Desenvolvedor" {
                    technology "Microsoft Windows 11 ou Apple macOS"

                    deploymentNode "Navegador Web" {
                        technology "Chrome, Firefox, Safari ou Edge"

                        instanceOf internetBankingSystem.ui
                    }
                    deploymentNode "Contêiner do Servidor Web" {
                        technology "Contêiner Docker"
                        tag "Docker"
                        deploymentNode "Servidor Web" {
                            technology "nginx"

                            instanceOf internetBankingSystem.staticContent
                        }
                    }
                    deploymentNode "Máquina Virtual Java" {
                        technology "Eclipse Temurin - JDK 21 - LTS"

                        instanceOf internetBankingSystem.backend
                    }
                    deploymentNode "Contêiner do Servidor de Banco de Dados" {
                        technology "Contêiner Docker"
                        tag "Docker"
                        deploymentNode "Servidor de Banco de Dados" {
                            technology "MySQL 8.4 LTS"

                            developerDatabaseInstance = instanceOf internetBankingSystem.databaseSchema
                        }
                    }
                    deploymentNode "Contêiner do Servidor de Extratos" {
                        technology "Contêiner Docker"
                        tag "Docker"
                        deploymentNode "Servidor de Extratos" {
                            technology "MinIO"

                            instanceOf internetBankingSystem.statementStore
                        }
                    }
                    deploymentNode "Simple Email Service Simulado" {
                        technology "Contêiner Docker"
                        tag "Docker"
                        instanceOf email
                    }
                }
                deploymentNode "Data Center do Big Bank" {
                    deploymentNode "corebanking-dev" {
                        technology "Ubuntu 24.04 LTS"

                        instanceOf coreBankingSystem
                    }
                }

                properties {
                    structurizr.inspection.model.deploymentnode.technology ignore
                }
            }
        }

        live = deploymentEnvironment "Produção" {
            customerComputer = deploymentNode "Computador do Cliente" {
                technology "Microsoft Windows ou Apple macOS"

                webBrowser = deploymentNode "Navegador Web" {
                    technology "Chrome, Firefox, Safari ou Edge"

                    instanceOf internetBankingSystem.ui
                }
            }

            group "Big Bank" {
                deploymentNode "Data Center do Big Bank" {
                    deploymentNode "corebanking-live" {
                        technology "Ubuntu 24.04 LTS"

                        instanceOf coreBankingSystem
                    }

                    properties {
                        structurizr.inspection.model.deploymentnode.technology ignore
                    }
                }
            }

            group "Amazon Web Services" {
                aws-region = deploymentNode "eu-west-1" {
                    technology "Região da Amazon Web Services"

                    instanceOf email

                    s3 = deploymentNode "Armazenamento de Objetos na Nuvem" {
                        technology "Amazon Simple Storage Service"

                        staticContentBucket = deploymentNode "Repositório de Conteúdo Estático" {
                            technology "Bucket S3"

                            instanceOf internetBankingSystem.staticContent
                        }
                        statementStoreInstance = instanceOf internetBankingSystem.statementStore {
                            perspectives {
                                "Segurança" "Os objetos são criptografados no servidor com AES-256."
                            }
                        }
                    }

                    alb = infrastructureNode "Balanceador de Carga" {
                        technology "Application Load Balancer"
                        description "Encaminha o tráfego HTTPS de entrada para o Backend."
                    }

                    deploymentNode "Computação Serverless" {
                        technology "AWS Fargate"

                        deploymentNode "Contêiner do Backend" {
                            technology "Contêiner Docker"
                            tag "Docker"
                            instances "1..10"

                            deploymentNode "Máquina Virtual Java" {
                                technology "Eclipse Temurin - JDK 21 - LTS"
                                backendInstance = instanceOf internetBankingSystem.backend
                            }
                        }
                    }

                    deploymentNode "Banco de Dados Relacional Gerenciado" {
                        technology "Amazon Relational Database Service"

                        deploymentNode "Servidor de Banco de Dados" {
                            technology "MySQL 8.4 LTS"
                            dbInstance = instanceOf internetBankingSystem.databaseSchema
                        }
                    }

                    directConnect = infrastructureNode "Ponte de Rede" "Oferece uma conexão de rede privada e dedicada entre a AWS e a rede local do banco." "AWS Direct Connect"
                }
            }

            group "Cloudflare" {
                cloudflare = deploymentNode "Serviços de DNS" {
                    technology "Cloudflare DNS"

                    ibCname = infrastructureNode "ib.bigbank.com" {
                        description "Registro DNS CNAME com proxy, que dá acesso em cache ao conteúdo estático."
                        technology "DNS CNAME"
                        this -> live.aws-region.s3.staticContentBucket "É um alias de"
                    }
                    ibBackendCname = infrastructureNode "ib-api.bigbank.com" {
                        description "Registro DNS CNAME sem proxy, que dá acesso ao Backend do Sistema de Internet Banking."
                        technology "DNS CNAME"
                    }
                }
            }

            internetBankingSystem.ui -/> internetBankingSystem.backend {
                internetBankingSystem.ui -> cloudflare.ibBackendCname "Faz requisições de API para" "JSON/HTTPS"
                cloudflare.ibBackendCname -> aws-region.alb "É um alias de" ""
                aws-region.alb -> internetBankingSystem.backend "Encaminha requisições de API para"
            }

            internetBankingSystem.backend -/> coreBankingSystem {
                internetBankingSystem.backend -> aws-region.directConnect "Obtém informações de contas e faz pagamentos usando"
                aws-region.directConnect -> coreBankingSystem "Obtém informações de contas e faz pagamentos usando" {
                    tag "Via Rede Privada"
                }
            }

            !relationships "internetBankingSystem.backend -> internetBankingSystem.databaseSchema" {
                technology "Protocolo MySQL/TLS"
            }

            !relationships "internetBankingSystem.backend -> internetBankingSystem.statementStore" {
                technology "API do AWS S3/HTTPS"
            }

            !relationships "internetBankingSystem.backend -> email" {
                technology "API do AWS SES/HTTPS"
            }
        }
    }

    views {
        # Formas e espessuras ficam no tema local; cores ficam aqui, por modo.
        theme theme.json

        styles {
            # Texto: >= 4,5:1 sobre o fundo da caixa. Borda: >= 3:1 contra o
            # fundo da tela (#ffffff no claro, #111111 no escuro). A laranja
            # (#ed8609) e a azul-esverdeada (#1a849c) do original ficam abaixo
            # disso no claro e foram escurecidas.
            light {
                element "Element" {
                    background #ffffff
                }
                element "Cliente" {
                    color #297e06
                    stroke #297e06
                }
                element "Equipe do Banco" {
                    color #1a7a90
                    stroke #1a7a90
                }
                element "Sistema de Internet Banking" {
                    color #1168bd
                    stroke #1168bd
                }
                element "Container" {
                    color #1168bd
                    stroke #1168bd
                }
                element "Component" {
                    color #1168bd
                    stroke #1168bd
                }
                element "Amazon Simple Email Service" {
                    color #bf101d
                    stroke #bf101d
                }
                element "Sistema Bancário Central" {
                    color #b45309
                    stroke #b45309
                }
                element "Caixa Eletrônico" {
                    color #8411bd
                    stroke #8411bd
                }
                relationship "Relationship" {
                    color #555555
                }
            }

            dark {
                element "Element" {
                    background #1c1c1c
                }
                element "Cliente" {
                    color #5cc93a
                    stroke #5cc93a
                }
                element "Equipe do Banco" {
                    color #4fc3de
                    stroke #4fc3de
                }
                element "Sistema de Internet Banking" {
                    color #6cb4ff
                    stroke #6cb4ff
                }
                element "Container" {
                    color #6cb4ff
                    stroke #6cb4ff
                }
                element "Component" {
                    color #6cb4ff
                    stroke #6cb4ff
                }
                element "Amazon Simple Email Service" {
                    color #ff7a7a
                    stroke #ff7a7a
                }
                element "Sistema Bancário Central" {
                    color #ed8609
                    stroke #ed8609
                }
                element "Caixa Eletrônico" {
                    color #c58af9
                    stroke #c58af9
                }
                relationship "Relationship" {
                    color #bbbbbb
                }
            }
        }

        !const PLANTUML_STYLES_LIGHT """
            <style>
                root {
                    BackgroundColor: #ffffff;
                }
                element {
                    BackgroundColor: #ffffff;
                    FontColor: #111111;
                    LineColor: #111111;
                }
            </style>
        """

        !const PLANTUML_STYLES_DARK """
            <style>
                root {
                    BackgroundColor: #111111;
                }
                element {
                    BackgroundColor: #111111;
                    FontColor: #cccccc;
                    LineColor: #cccccc;
                }
            </style>
        """

        properties {
            "plantuml.url" "https://plantuml.com/plantuml"
            "plantuml.format" "svg"
            "plantuml.inline" "true"
            "structurizr.sort" "created"
            "structurizr.metadata" "false"
            "structurizr.boundaryPadding" "50"
            "structurizr.groupPadding" "50"
            "structurizr.deploymentNodePadding" "50"
        }

        systemLandscape "SystemLandscape" {
            description "Visão parcial do panorama de sistemas de um banco fictício | Baseado em Simon Brown, c4model.com | Licença: CC BY 4.0"

            include *

            animation {
                internetBankingSystem customer coreBankingSystem email
                atm supportStaff backoffice
            }
        }

        systemContext internetBankingSystem "SystemContext" {
            description "Diagrama de contexto de um sistema fictício de Internet Banking | Baseado em Simon Brown, c4model.com | Licença: CC BY 4.0"

            include *

            animation {
                internetBankingSystem
                customer
                coreBankingSystem
                email
            }

            properties {
                structurizr.groups false
            }

            default
        }

        container internetBankingSystem "Containers" {
            description "Diagrama de containers do Sistema de Internet Banking | Baseado em Simon Brown, c4model.com | Licença: CC BY 4.0"

            include *

            animation {
                customer coreBankingSystem email
                internetBankingSystem.ui
                internetBankingSystem.staticContent
                internetBankingSystem.backend
                internetBankingSystem.databaseSchema
                internetBankingSystem.statementStore
            }
        }

        component internetBankingSystem.backend "Components" {
            description "Diagrama de componentes do Backend do Sistema de Internet Banking | Baseado em Simon Brown, c4model.com | Licença: CC BY 4.0"

            include *

            animation {
                internetBankingSystem.ui internetBankingSystem.databaseSchema internetBankingSystem.statementStore email coreBankingSystem
                internetBankingSystem.backend.signinApi internetBankingSystem.backend.securityComponent internetBankingSystem.backend.emailComponent
                internetBankingSystem.backend.accountsSummaryApi internetBankingSystem.backend.coreBankingSystemAdapter
                internetBankingSystem.backend.statementApi internetBankingSystem.backend.statementComponent
            }
        }

        # O código fica em inglês, como no original: são nomes de classes e métodos.
        !const CORE_BANKING_SYSTEM_ADAPTER_CODE """
                set separator none
                package com.bigbank.ib.component.corebankingsystem {

                    +interface CoreBankingSystemAdapter {
                        +BankAccount[] getBankAccounts(Customer)
                    }

                    ~class CoreBankingSystemAdapterImpl {
                    }

                    ~class CoreBankingSystemConnection {
                        ~Response execute(Request)
                    }

                    ~interface Request {
                        toXml()
                    }

                    ~class BankAccountsRequest {
                        -Customer customer
                    }

                    ~class BankAccountsResponse {
                        -BankAccount[] accounts
                    }

                    ~interface Response {
                        fromXml()
                    }

                    CoreBankingSystemAdapterImpl .u.|> CoreBankingSystemAdapter

                    CoreBankingSystemAdapterImpl ..> "1..20" CoreBankingSystemConnection : inicializa e mantém em pool
                    CoreBankingSystemAdapterImpl ..> BankAccountsRequest : cria
                    CoreBankingSystemConnection ..> Request : executa
                    CoreBankingSystemConnection ..> Response : cria

                    Request <|.. BankAccountsRequest
                    Response <|.. BankAccountsResponse

                }
            """

        image internetBankingSystem.backend.coreBankingSystemAdapter "Code" {
            title "Código: Sistema de Internet Banking - Backend - Adaptador do Sistema Bancário Central"
            description "Resumo da implementação do componente Adaptador do Sistema Bancário Central | Baseado em Simon Brown, c4model.com | Licença: CC BY 4.0"

            light {
                plantuml """
                    @startuml
                    ${PLANTUML_STYLES_LIGHT}
                    ${CORE_BANKING_SYSTEM_ADAPTER_CODE}
                    @enduml
                    """
            }

            dark {
                plantuml """
                    @startuml
                    ${PLANTUML_STYLES_DARK}
                    ${CORE_BANKING_SYSTEM_ADAPTER_CODE}
                    @enduml
                    """
            }
        }

        dynamic internetBankingSystem.backend "Dynamic-Collaboration" {
            description "Resume como funciona o login na aplicação de página única | Baseado em Simon Brown, c4model.com | Licença: CC BY 4.0"

            internetBankingSystem.ui -> internetBankingSystem.backend.signinApi "Envia as credenciais para"
            internetBankingSystem.backend.signinApi -> internetBankingSystem.backend.securityComponent "Valida as credenciais usando"
            internetBankingSystem.backend.securityComponent -> internetBankingSystem.databaseSchema "select * from users where username = ?"
            internetBankingSystem.databaseSchema -> internetBankingSystem.backend.securityComponent "Devolve os dados do usuário para"
            internetBankingSystem.backend.securityComponent -> internetBankingSystem.backend.signinApi "Emite um token de sessão se a autenticação der certo"
            internetBankingSystem.backend.signinApi -> internetBankingSystem.ui "Devolve um token de sessão para"

            properties {
                plantuml.sequenceDiagram true
                plantuml.title false
                structurizr.zoomOnAnimation true
            }
        }

        image internetBankingSystem.backend "Dynamic-Sequence" {
            plantuml "Dynamic-Collaboration"
        }

        deployment internetBankingSystem dev "Deployment-Development" {
            description "Exemplo de implantação do Sistema de Internet Banking em desenvolvimento | Baseado em Simon Brown, c4model.com | Licença: CC BY 4.0"

            include *

            animation {
                internetBankingSystem.backend
                internetBankingSystem.ui
                internetBankingSystem.staticContent
                internetBankingSystem.databaseSchema
                internetBankingSystem.statementStore
                email
                coreBankingSystem
            }
        }

        deployment internetBankingSystem live "Deployment-Live" {
            description "Exemplo de implantação do Sistema de Internet Banking em produção | Baseado em Simon Brown, c4model.com | Licença: CC BY 4.0"

            include *

            animation {
                live.cloudflare.ibCname
                internetBankingSystem.staticContent
                internetBankingSystem.ui
                live.cloudflare.ibBackendCname
                live.aws-region.alb
                internetBankingSystem.backend
                internetBankingSystem.databaseSchema
                internetBankingSystem.statementStore
                email
                coreBankingSystem
                live.aws-region.directConnect
            }
        }
    }

    configuration {
        scope softwaresystem
    }

    properties {
        structurizr.inspection.model.softwaresystem.documentation ignore
        structurizr.inspection.model.softwaresystem.decisions ignore
        structurizr.inspection.model.relationship.technology ignore
        structurizr.inspection.model.deploymentnode.description ignore
    }

}
