# Configuração do hostname
# O hostname é a identidade da máquina na rede. Logs, certificados, resolução DNS interna e autenticação Kerberos dependem disso. Fazer isso via nmcli já persiste a mudança no sistema (equivale a escrever em /etc/hostname e notificar o systemd).
nmcli general hostname servidor.silva.corp.com.br

# Configuração do IP estático
# enp0s3 é a nomenclatura Predictable Network Interface Names (systemd/udev). O en = ethernet, p0 = bus PCI 0, s3 = slot 3. Muito mais estável que o antigo eth0.
# O servidor assumirá o .1 da rede — convenção forte de que ele é o gateway/serviço principal daquele segmento.
nmcli connection modify enp0s3 ipv4.method manual ipv4.addresses 192.168.5.1/24
nmcli connection up enp0s3

# Instalar e criar arquivo de backup do squid
# Sempre faça isso antes de editar qualquer arquivo de configuração de serviço em produção. O .default funciona como seu "ponto de restauração". Se tudo quebrar, um cp squid.conf.default squid.conf te salva.
dnf install squid
cp /etc/squid/squid.conf /etc/squid/squid.conf.default

# Esse é o coração da configuração. Três diretivas importantes:
# acl localnet src 192.168.5.0/24 Define uma ACL (Access Control List) chamada localnet que representa qualquer origem dentro da subnet 192.168.5.0/24. Você está dizendo ao Squid "quem são os clientes autorizados".
``
[...]
acl localnet src 192.168.5.0/24
[...]
``

# http_access allow localnet Libera o acesso HTTP para quem bate na ACL localnet. A ordem das regras importa muito no Squid — ele lê de cima para baixo e para na primeira que casar. No final do arquivo sempre existe um http_access deny all implícito ou explícito.

# cache_dir ufs /var/spool/squid 100 16 256 Define o cache em disco:
# ufs → Sistema de armazenamento (Unix File System)
# /var/spool/squid → Diretório do cache
# 100 → Tamanho máximo em MB
# 16 → Número de subdiretórios de primeiro nível
# 256 → Número de subdiretórios de segundo nível

# Os dois últimos parâmetros controlam a estrutura de diretórios para distribuir os arquivos em cache e evitar gargalo de I/O em um único diretório com milhares de arquivos.
[...]
http_access allow localnet
[...]
cache_dir ufs /var/spool/squid 100 16 256
[...]

# start → inicia o processo agora, nessa sessão.
# enable → cria o symlink no target de boot para que o serviço suba automaticamente após reboot. Sem isso, você reinicia o servidor e o Squid não volta.
# status → valida se o processo está active (running), mostra o PID, uso de memória e as últimas linhas de log. É a verificação pós-deploy.
# start sem enable é um erro clássico de iniciante — funciona até o próximo reboot.
systemctl start squid
systemctl enable squid
systemctl status squid

# O firewalld (usado no RHEL/CentOS/Rocky) trabalha com zonas e serviços pré-definidos. O serviço squid já sabe que precisa abrir a porta 3128/TCP.

# --permanent → persiste a regra mesmo após reboot. Sem essa flag, a regra some com o próximo reload ou reinício.
# --reload → aplica as regras permanentes na configuração ativa sem derrubar conexões existentes (diferente de --complete-reload).

# Sempre usar --permanent + --reload juntos. O --permanent sozinho não tem efeito imediato.
firewall-cmd --permanent --add-service=squid
firewall-cmd --reload
