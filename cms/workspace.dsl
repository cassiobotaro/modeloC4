workspace "CMS" {
  model {
    properties {
      "structurizr.inspection.model.relationship[person->container].technology" "ignore"
    }

    reader = person "Leitor" "Pessoa que consome as notícias do site."
    writer = person "Editor" "Pessoa que escreve conteúdo para o site."

    cms = softwaresystem "CMS" "Sistema de gerenciamento de conteúdo."{
      !docs docs
      properties {
        "structurizr.inspection.model.softwaresystem.decisions" "ignore"
      }

      portal = container "Portal de Notícias" "Site que fornece as notícias e conteúdos via browser ou api. Possui área administrativa para editores." "Python e Django" "browser"{
        adminNoticia = component "AdminNoticia" "Interface administrativa para criação e publicação de notícias." "Django Admin"
        noticiaAPI = component "NoticiaAPI" "Exposição de notícias em formato JSON para consumo externo." "Django REST Framework"
        noticiaWeb = component "NoticiaWeb" "Exibe notícias em uma interface amigável no navegador." "Django Templates"
        notificacaoPublicacao = component "NotificacaoPublicacao" "Envia notificações quando uma notícia é publicada." "Django Signals"
        publicadorFila = component "PublicadorFila" "Envia eventos para a fila de processamento de imagens." "Dramatiq"
        modeloNoticia = component "ModeloNoticia" "Modelo que representa a notícia no banco de dados." "Django ORM"
      }
      db = container "Banco de Dados" "Armazena notícias e informações sobre usuários." "Postgresql" "db"
      storage = container "Armazenamento de imagens" "Armazena imagens que serão utilizadas nas notícias e no conteúdo do portal." "Object Storage Magalu" "storage"
      mobile = container "Aplicativo móvel" "Aplicativo que permite o acesso ao conteúdo e às notícias do portal." "Android/iOS" "mobile"
      queue = container "Fila de processamento em segundo plano" "Recebe eventos de criação de imagem para serem consumidos pelo processador." "RabbitMQ" "queue"
      worker = container "Processador de Imagens" "Processa imagens otimizando-as e gerando thumbnails." "Python" "worker"
    }
    email = softwaresystem "Serviço de e-mail" "Serviço externo de envio de e-mails transacionais e de novidades." "external"

    reader -> portal "Consome notícias e conteúdo em" "HTTPS"
    reader -> mobile "Consome notícias e conteúdo em"
    writer -> portal "Escreve conteúdo em" "HTTPS"
    mobile -> portal "Consome notícias e conteúdo em" "HTTPS/JSON"
    portal -> db "Lê de e escreve em" "SQL/TCP"
    portal -> storage "Lê de e escreve em" "HTTPS (API S3)"
    reader -> storage "Carrega imagens de" "HTTPS"
    mobile -> storage "Carrega imagens de" "HTTPS"
    portal -> queue "Envia evento de adição de nova imagem para" "AMQP"
    worker -> queue "Consome eventos de" "AMQP"
    worker -> storage "Lê de e escreve em" "HTTPS (API S3)"
    portal -> email "Envia e-mails utilizando" "SMTP"
    email -> reader "Envia e-mails de novidades para" "E-mail"
    worker -> db "Atualiza informações em" "SQL/TCP"

    adminNoticia -> modeloNoticia "Cria e atualiza notícias utilizando" "Chamada em processo"
    adminNoticia -> notificacaoPublicacao "Dispara notificação ao publicar notícia" "Django Signals"
    adminNoticia -> publicadorFila "Envia evento para processar imagens em" "Chamada em processo"
    noticiaAPI -> modeloNoticia "Consulta notícias publicadas utilizando" "Chamada em processo"
    noticiaWeb -> modeloNoticia "Exibe notícias armazenadas utilizando" "Chamada em processo"
    notificacaoPublicacao -> email "Envia e-mails de nova publicação para" "SMTP"
    publicadorFila -> queue "Publica mensagens na fila para" "AMQP"
    modeloNoticia -> db "Lê de e escreve em" "SQL/TCP"

prod = deploymentEnvironment "Production" {

    // Escritas vão para o primário; o portal também lê notícias da réplica
    principal = deploymentGroup "Principal"
    leitura = deploymentGroup "Leitura"

    deploymentNode "Magalu Cloud" "Ambiente de produção na Magalu Cloud" "Magalu Cloud Infrastructure" {

        deploymentNode "Região se-1" "Região de hospedagem do CMS" "Magalu Cloud Region" {

            // Load Balancer com Traefik
            traefikLB = infrastructureNode "Load Balancer" {
                technology "Traefik 3.x"
                description "Gerencia e distribui o tráfego para o Portal de Notícias."
            }

            // Quatro instâncias do Portal de Notícias dentro de Gunicorn
            deploymentNode "VM - Portal" "Instâncias do Portal de Notícias" "Ubuntu 26.04 LTS" "" 4 {
                deploymentNode "Gunicorn" "Servidor WSGI que executa a aplicação Django" "Gunicorn 20.x" {
                    portalInstance = containerInstance portal "principal,leitura" {
                      traefikLB -> this "envia requisições para" "HTTPS"
                    }
                }
            }

            // Worker para processamento de imagens
            deploymentNode "VM - Worker" "Instância que processa imagens" "Ubuntu 26.04 LTS" {
                workerInstance = containerInstance worker principal
            }

            // Banco de Dados Principal
            deploymentNode "VM - Banco de Dados (Primário)" "Instância principal do banco de dados" "Ubuntu 26.04 LTS" {
                dbPrimaryInstance = containerInstance db principal
            }

            // Réplica do Banco de Dados
            deploymentNode "VM - Banco de Dados (Réplica)" "Réplica de leitura, alimentada por replicação do primário" "Ubuntu 26.04 LTS" {
                dbReplicaInstance = containerInstance db leitura
            }

            // RabbitMQ para gerenciamento da fila
            deploymentNode "VM - RabbitMQ" "Instância que gerencia a fila de mensagens" "Ubuntu 26.04 LTS" {
                deploymentNode "RabbitMQ" "Servidor RabbitMQ para filas de mensagens" "RabbitMQ 3.x" {
                    queueInstance = containerInstance queue principal
                }
            }
        }

        // Object Storage da Magalu para armazenar as imagens
        deploymentNode "Object Storage - Magalu" "Armazena as imagens do portal" "Magalu Object Storage" {
            storageInstance = containerInstance storage principal
        }
    }

    // Aplicativo Móvel Android/iOS
    deploymentNode "Dispositivos Móveis" "Acesso ao Portal via App" "Android/iOS" {
        mobileInstance = containerInstance mobile principal
    }

    !relationships "portalInstance -> dbReplicaInstance" {
        technology "SQL/TCP (somente leitura)"
    }
}

  }

  views {

    systemcontext cms "SystemContext" {
      include *
    }

    container cms "Containers" {
      include *
    }

    component portal "Components" {
      include *
    }

dynamic portal "Dynamic-001" {
    title "Publicação de notícia"
    adminNoticia -> modeloNoticia "Salva a notícia utilizando"
    modeloNoticia -> db "Grava a notícia em"
    adminNoticia -> notificacaoPublicacao "Dispara notificação de nova notícia para"
    notificacaoPublicacao -> email "Envia e-mail de nova publicação via"
    email -> reader "Entrega e-mail de nova notícia para"
}

deployment cms prod "Deployment-001" {
  include *
}

    styles {

# verde (paleta inspirada no Django)
# Texto: >= 4.5:1 sobre o fundo da caixa. Caixa ou borda: >= 3:1 contra o
# fundo da tela no tema claro (#ffffff) e no escuro (#111111).
element Person {
  shape Person
  background #0c4b33
  color #ffffff
  strokeWidth 2
}
element "Software System" {
  background #1a6b4a
  color #ffffff
  strokeWidth 2
}
# Verde médio com texto branco: o nome de um container usado como limite
# (views de componentes e dinâmica) usa a cor do texto e precisa aparecer
# nos dois temas.
element Container {
  background #1f7a55
  color #ffffff
  strokeWidth 2
}
element Component {
  background #9fe5c4
  color #062417
  stroke #0c4b33
  strokeWidth 2
}

# A borda verde também colore o nome dos limites de sistema e de container,
# que é texto sobre a tela: precisa de 4.5:1 e muda conforme o modo.
light {
  element Person {
    stroke #1f7a55
  }
  element "Software System" {
    stroke #1f7a55
  }
  element Container {
    stroke #1f7a55
  }
}
dark {
  element Person {
    stroke #2e9168
  }
  element "Software System" {
    stroke #2e9168
  }
  element Container {
    stroke #2e9168
  }
}

      # tags
      element db {
        shape Cylinder
      }
      element queue {
        shape Pipe
      }
      element mobile {
        shape MobileDevicePortrait
      }
      element storage {
        shape Folder
      }
      element browser {
        shape WebBrowser
      }
      element worker {
        shape Hexagon
      }
      element external {
        background #5b6b71
        color #ffffff
        stroke #5b6b71
      }
    }
  }

  configuration {
    scope softwaresystem
  }
}
