workspace "Imersão Full Cycle" {
    model {
        properties {
            // Sem documentação nem ADRs neste exemplo
            "structurizr.inspection.model.softwaresystem.documentation" "ignore"
            "structurizr.inspection.model.softwaresystem.decisions" "ignore"
        }

        client = softwaresystem "Cliente" "Sistema que solicita o pagamento." "External"
        user = person "Lojista" "Acompanha as transações de pagamento." "External"
        superadmin = person "Operadora da Gateway" "Acompanha as métricas de transações de pagamento." "Admin"

        full_cycle_gateway = softwareSystem "Full Cycle Gateway" "Gateway que recebe, processa e monitora transações de pagamento." {

            backend = container "Backend" "API que recebe a solicitação de pagamento." "Nest.js" {
                client -> this "Solicita pagamento em" "HTTPS/JSON"
            }

            processor = container "Processador de pagamentos" "Processa pagamento: autorizando ou rejeitando." "Go" {
                backend -> this "Envia dados de pagamento pelo tópico transactions para" "Kafka"
                this -> backend "Envia resultado da transação pelo tópico transactions_result para" "Kafka"
            }

            mysql_backend = container "Requisições de Transações" "Armazena as requisições de transações de pagamento." "MySQL schema" "Banco de Dados" {
                backend -> this "Lê e grava requisições de transação em" "MySQL Protocol"
            }
            mysql_processor = container "Transações" "Armazena as transações de pagamento." "MySQL schema" "Banco de Dados" {
                processor -> this "Lê e grava transações em" "MySQL Protocol"
            }

            prometheus = container "Métricas de pagamento" "Armazena métricas de pagamento." "Prometheus" "Banco de Dados" {
                this -> processor "Coleta métricas de pagamento de" "HTTP (/metrics)"
            }

            grafana = container "Dashboard de métricas" "Exibe métricas de pagamentos." "Grafana" {
                this -> prometheus "Consulta métricas de pagamento em" "PromQL"
                superadmin -> this "Visualiza dashboards de métricas em" "HTTPS"
            }


            frontend = container "Painel de Controle" "Monitora as transações de pagamento e seus status." "Next.js" "Navegador Web" {
                user -> this "Solicita dados das transações em" "HTTPS"
                this -> backend "Recupera informações de pagamento de" "HTTPS/JSON"
            }
        }
        deploymentEnvironment "Live" {
            region = deploymentNode "US-East-1" "Região da AWS que hospeda o ambiente de produção." "AWS Region" {
                tags "Amazon Web Services - Region"

                deploymentNode "Autoscaling group frontend" "Escala as instâncias do Painel de Controle." "EC2 Auto Scaling" {
                    tags "Amazon Web Services - Auto Scaling"

                    deploymentNode "Amazon EC2 - Frontend" "Instância que executa o Painel de Controle." "Amazon EC2" {
                        tags "Amazon Web Services - EC2"
                        containerInstance frontend
                    }
                }

                deploymentNode "Autoscaling group backend" "Escala as instâncias do Backend." "EC2 Auto Scaling" {
                    tags "Amazon Web Services - Auto Scaling"

                    deploymentNode "Amazon EC2 - Backend" "Instância que executa o Backend." "Amazon EC2" {
                        tags "Amazon Web Services - EC2"
                        containerInstance backend
                    }
                }

                deploymentNode "Amazon EC2 - Processor" "Instância que executa o Processador de pagamentos." "Amazon EC2" {
                    tags "Amazon Web Services - EC2"
                    containerInstance processor
                }

                deploymentNode "Managed Grafana" "Serviço gerenciado que hospeda o dashboard de métricas." "Amazon Managed Grafana" {
                    tags "Amazon Web Services - Managed Grafana"
                    containerInstance grafana
                }

                deploymentNode "Managed Prometheus" "Serviço gerenciado que armazena as métricas de pagamento." "Amazon Managed Service for Prometheus" {
                    tags "Amazon Web Services - Managed Service for Prometheus"
                    containerInstance prometheus
                }

                deploymentNode "Amazon RDS backend" "Banco de dados gerenciado do Backend." "Amazon RDS" {
                    tags "Amazon Web Services - RDS"

                    deploymentNode "MySQL - Backend" "Instância MySQL com o schema de requisições de transações." "MySQL" {
                        containerInstance mysql_backend
                    }
                }

                deploymentNode "Amazon RDS processor" "Banco de dados gerenciado do Processador de pagamentos." "Amazon RDS" {
                    tags "Amazon Web Services - RDS"

                    deploymentNode "MySQL - Processor" "Instância MySQL com o schema de transações." "MySQL" {
                        containerInstance mysql_processor
                    }
                }
            }
        }
    }

    views {
        systemContext full_cycle_gateway "ContextDiagram" {
            include *
            autoLayout
        }

        container full_cycle_gateway "ContainerDiagram" {
            include *
            autoLayout lr
        }

        deployment full_cycle_gateway "Live" "LiveDeployment" {
            include *
            autoLayout lr
        }

        # Texto >= 4.5:1 sobre o fundo branco das caixas
        styles {
            element "Person" {
                background #ffffff
            }
            element "Software System" {
                background #ffffff
                stroke #1168bd
                color #1168bd
            }
            element "Container" {
                background #ffffff
                stroke #2b6cb0
                color #2b6cb0
            }
            element "External" {
                stroke #666666
                color #666666
                background #ffffff
            }
            element "Admin" {
                stroke #b45309
                color #b45309
                background #ffffff
            }
            element "Banco de Dados" {
                shape Cylinder
            }
            element "Navegador Web" {
                shape WebBrowser
            }
        }
        theme amazon-web-services-2025.07
    }

    configuration {
        scope softwaresystem
    }
}
