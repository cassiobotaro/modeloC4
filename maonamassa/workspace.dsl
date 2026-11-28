workspace "Mão na Massa CMS" {
    model {
        # Pessoas não usam protocolo, então as setas que saem delas não têm tecnologia
        properties {
            "structurizr.inspection.model.relationship[person->container].technology" "ignore"
            "structurizr.inspection.model.relationship[person->softwaresystem].technology" "ignore"
        }

        admin = person "Admin" "Administrador de conteúdo."
        client = person "Usuário" "Consumidor de conteúdo."

        cms = softwareSystem "Mão na Massa CMS" "Plataforma que publica conteúdo para usuários e permite que administradores o gerenciem." {
            properties {
                "structurizr.inspection.model.softwaresystem.documentation" "ignore"
                "structurizr.inspection.model.softwaresystem.decisions" "ignore"
            }

            frontweb = container "Aplicação Web (SPA)" "Oferece o conteúdo aos usuários e o painel administrativo pelo navegador." "Vue.js" {
                tag "Navegador Web"
            }
            frontmobile = container "Aplicativo Móvel" "Oferece o conteúdo aos usuários pelo celular." "Flutter" {
                tag "Aplicativo Móvel"
            }
            backapi = container "Backend" "Gerencia e fornece o conteúdo da plataforma e controla o acesso." "NestJS e TypeScript"
            bd = container "Banco de Dados" "Armazena as informações dos usuários e o conteúdo." "PostgreSQL" {
                tag "Banco de Dados"
            }
        }

        # Relações com o sistema, para o diagrama de contexto não herdar os rótulos dos containers
        admin -> cms "Administra o conteúdo do"
        client -> cms "Lê o conteúdo publicado no"

        admin -> frontweb "Administra o conteúdo usando"
        client -> frontweb "Lê o conteúdo usando"
        client -> frontmobile "Lê o conteúdo usando"
        frontweb -> backapi "Faz chamadas de API para" "JSON/HTTPS"
        frontmobile -> backapi "Faz chamadas de API para" "JSON/HTTPS"
        backapi -> bd "Lê e grava em" "SQL/TCP"
    }

    views {
        systemContext cms "ContextDiagram" {
            include *
            autoLayout
        }

        container cms "ContainerDiagram" {
            include *
            autoLayout lr 400 300
        }

        styles {
            element "Person" {
                shape Person
            }
            element "Navegador Web" {
                shape WebBrowser
            }
            element "Aplicativo Móvel" {
                shape MobileDevicePortrait
            }
            element "Banco de Dados" {
                shape Cylinder
            }

            light {
                element "Element" {
                    background #ffffff
                }
                element "Person" {
                    stroke #1168bd
                    color #1168bd
                }
                element "Software System" {
                    stroke #1168bd
                    color #1168bd
                }
                element "Container" {
                    stroke #2b6cb0
                    color #2b6cb0
                }
                relationship "Relationship" {
                    color #555555
                }
            }

            dark {
                element "Element" {
                    background #1c1c1c
                }
                element "Person" {
                    stroke #6cb4ff
                    color #6cb4ff
                }
                element "Software System" {
                    stroke #6cb4ff
                    color #6cb4ff
                }
                element "Container" {
                    stroke #8ec5ff
                    color #8ec5ff
                }
                relationship "Relationship" {
                    color #bbbbbb
                }
            }
        }
    }

    configuration {
        scope softwaresystem
    }
}
