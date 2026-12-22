<img width="1280" height="720" alt="fluxograma" src="https://github.com/user-attachments/assets/0699722b-7509-440d-a586-ce7cb46e2c63" />
# AWS Kubernetes Observability Platform

Plataforma de observabilidade em Kubernetes provisionada na AWS com **Amazon EKS v1.32** em `us-east-1`, rede isolada com sub-redes privadas e NAT Gateway, e stack de monitoramento baseada em `kube-prometheus-stack` (Prometheus e Grafana). O projeto também documenta o fluxo completo de publicação no GitHub, higiene de repositório e encerramento da infraestrutura (`terraform destroy`) para evitar custos contínuos.

## Arquitetura e Componentes

* **Cluster Kubernetes**: Amazon EKS `v1.32` na região `us-east-1` (com control plane e node group gerenciados via Terraform).
* **Rede (VPC)**: VPC com sub-redes públicas e privadas, Internet Gateway (IGW), Route Tables (incluindo rotas para nós privados), Elastic IP (`aws_eip.nat`) e NAT Gateway (`aws_nat_gateway.this`).
* **IAM**: Roles e políticas associadas para cluster e worker nodes do EKS.
* **Observabilidade**: `kube-prometheus-stack` (Prometheus e Grafana), validada localmente via `port-forward`.
* **Segurança e Boas Práticas**: Credenciais sensíveis fora do controle de versão, uso de templates `.example` (como `values-dev.example.yaml`) e exclusão de binários pesados via `.gitignore`.

## Estrutura do Projeto

```text
aws-k8s-observability-platform/
├── .gitignore
├── README.md
└── terraform/
    └── envs/
        └── dev/
            └── values-dev.example.yaml



1. Provisionamento e Validação da Infraestrutura

Provisionamento do ambiente dev na AWS (us-east-1) via Terraform (VPC, sub-redes públicas/privadas, NAT Gateway, EIP, roles IAM e cluster EKS v1.32 com node group).

Instalação e validação da stack de observabilidade com kube-prometheus-stack (Prometheus e Grafana).

Conferência do estado gerenciado antes de alterações:
                    terraform -chdir=terraform/envs/dev state list


2. Preparação do Repositório e Autenticação SSH no WSL

Inicialização do Git no diretório ~/aws-k8s-observability-platform, configuração de user.name e user.email, e criação do commit inicial na branch main.

Verificação de chaves existentes em ~/.ssh/ (ls -la ~/.ssh). Como não havia par de chaves no diretório, foi gerada uma chave Ed25519:
                    ssh-keygen -t ed25519 -C "yagoh....." -f ~/.ssh/id_ed25519 -N ""

                    
Exibição da chave pública (cat ~/.ssh/id_ed25519.pub) e cadastro em GitHub -> Settings -> SSH and GPG keys -> New SSH key.

Validação da autenticação com o GitHub (ssh -T git@github.com) e envio inicial:
                    git push -u origin main
                    

3. Higiene de Repositório (Remoção de Arquivo Grande)

Durante o primeiro push, o GitHub emitiu aviso GH001 por conta do arquivo terraform/envs/dev/awscliv2.zip (77,04 MB, acima do limite recomendado de 50 MB).

O arquivo foi adicionado ao .gitignore, removido do índice do Git e enviado em um novo commit:
                    echo "terraform/envs/dev/awscliv2.zip" >> .gitignore
                    git rm --cached terraform/envs/dev/awscliv2.zip
                    git commit -m "chore: remove awscliv2.zip from tracking"
                    git push.

4. Encerramento do Laboratório e Controle de Custos

Para interromper cobranças contínuas (especialmente EKS Control Plane, NAT Gateway, EIP e instâncias/volumes associados), os 22 recursos do ambiente dev foram destruídos:
                    terraform -chdir=terraform/envs/dev destroy

Confirmação de que o estado local ficou sem os recursos ativos via terraform -chdir=terraform/envs/dev state list.



                                 Como Reproduzir do Zero
                                                                      
Pré-requisitos: AWS CLI autenticado em us-east-1, Terraform, kubectl e Helm instalados.
Configuração local: 
                    cp terraform/envs/dev/values-dev.example.yaml terraform/envs/dev/values-dev.yaml

Preencha os parâmetros locais sem commitar segredos.
                    terraform -chdir=terraform/envs/dev init
                    terraform -chdir=terraform/envs/dev apply

Configurar kubectl e validar observabilidade:
                    aws eks update-kubeconfig --region us-east-1 --name <nome-do-cluster>
                    kubectl get pods -A
                    
Destruir ao terminar os testes:
                    terraform -chdir=terraform/envs/dev destroy




