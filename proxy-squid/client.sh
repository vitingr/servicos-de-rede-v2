nmcli general hostname des100.silva.corp.com.br
nmcli connection modify enp0s3 ipv4.method manual ipv4.addresses 192.168.5.100/24
nmcli connection up enp0s3

# Em seguida, execute o navegador Web do host cliente (Mozilla Firefox), acesse suas configurações de conexão e defina a configuração de proxy conforme ilustrado na sequência:

# Depois de definir as configurações de proxy no navegador Web do host cliente, acesse uma página Web utilizando esse navegador. A página Web deve ser carregada/exibida no host cliente, tal como exemplificado na sequência para o Google.

# No servidor proxy, os logs de acesso podem ser consultados via "/var/log/squid/access.log"

# ---------- AUTENTICAÇÃO DE USUÁRIOS ----------------
# Diversas abordagens podem ser utilizadas para a autenticação de usuários no Squid. Neste documento, um arquivo de senhas no estilo NCSA httpd (NCSA httpd-style password file) é utilizado, com manipulação realizada por meio do comando “htpasswd”, obtido por meio do pacote “httpd-tools”. Dessa forma, utilize o seguinte comando para instalar o pacote “httpd-tools”:

dnf install httpd-tools

# Em seguida, utilize o comando “htpasswd” para criar o arquivo de senhas e adicionar o(s) usuário(s) que será(ão) utilizado(s) para a autenticação no Squid. Como exemplo, para criar o arquivo “/etc/squid/passwd” para armazenar as senhas dos usuários e adicionar o usuário “vitor.silva” para a autenticação no Squid, o comando na sequência pode ser utilizado. Note que a senha do usuário é definida durante seu processo de adição/cadastro.

htpasswd -c /etc/squid/passwd vitor.silva
New password: <SENHA>
Re-type new password: <SENHA>

# Obs.: A opção “-c” deve ser utilizada apenas uma vez, para criar o arquivo de senhas. Para adicionar outros usuários ou alterar a senha de um determinado usuário, pode-se utilizar o comando “htpasswd /etc/squid/passwd usuario” (sem a opção “-c”). Para excluir um determinado usuário, pode-se utilizar o comando “htpasswd -D /etc/squid/passwd usuario”.

# Na sequência, edite o arquivo “/etc/squid/squid.conf” e, no início/topo do mesmo, adicione a a linha de configuração descrita a seguir. Mantenha as demais configurações conforme a definição padrão do Squid.
auth_param basic program /usr/lib64/squid/basic_ncsa_auth /etc/squid/passwd

# Em seguida, ainda no arquivo “/etc/squid/squid.conf”, localize e comente (ou remova) a ACL para “localnet”, e adicione uma ACL para a autenticação de usuários, tal como descrito em destaque (negrito) na sequência. Mantenha as demais configurações conforme a definição padrão do Squid.
[...]
# acl localnet src 192.168.5.0/24
acl auth proxy_auth REQUIRED
[...]

# Na sequência, ainda no arquivo “/etc/squid/squid.conf”, localize e comente (ou remova) a definição “http_access allow localnet” e adicione uma definição “http_access” para a autenticação de usuários, tal como descrito em destaque (negrito) a seguir. Mantenha as demais configurações conforme a definição padrão do Squid.
[...]
# http_access allow localnet
http_access allow auth
[...]

# Ao final, aplique a configuração no Squid:
systemctl reload squid

# Obs.: Se necessário, pode-se substituir “reload” por “restart” para reiniciar o serviço. No host cliente, no navegador Web configurado para utilizar o servidor Proxy, o usuário deve autenticar-se para o acesso à Internet, tal como exemplificado na sequência:

# ------------ BLOQUEIO DE DOMÍNIOS -------------------
# Diversas abordagens podem ser utilizadas para o bloqueio de domínios no Squid. Neste documento, um arquivo contendo uma relação de domínios é utilizado. Dessa forma, crie o arquivo “/etc/squid/domain_deny_list.txt” e, como conteúdo, adicione os domínios que serão bloqueados:
# Conteúdo do arquivo /etc/squid/domain_deny_list.txt:
.example.com
.example.net
.exemplo.com.br
[...]

# Na sequência, edite o arquivo “/etc/squid/squid.conf” e, antes da ACL para a autenticação de usuários, adicione uma ACL para o bloqueio de domínios, tal como descrito em destaque (negrito) a seguir. Mantenha as demais configurações conforme a definição padrão do Squid.
[...]
acl domain_deny_list dstdomain "/etc/squid/domain_deny_list.txt"
acl auth proxy_auth REQUIRED
[...]

# Em seguida, ainda no arquivo “/etc/squid/squid.conf”, antes da definição “http_access allow auth”, adicione a definição “http_access deny all domain_deny_list”, tal como descrito em destaque (negrito) na sequência. Mantenha as demais configurações conforme a definição padrão do Squid.
[...]
http_access deny all domain_deny_list
http_access allow auth
[...]

# Ao final, aplique a configuração no Squid:
systemctl reload squid

# Obs.: Se necessário, pode-se substituir “reload” por “restart” para reiniciar o serviço. No host cliente, no navegador Web configurado para utilizar o servidor Proxy, o acesso ao(s) domínio(s) bloqueado(s) é negado para o usuário, tal como exemplificado na sequência:
