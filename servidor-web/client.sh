# Iniciando a configuração do cliente, defina suas configurações de hostname e de endereçamento IP. Para o cenário de referência, os seguintes comandos podem ser utilizados:
nmcli general hostname des100.silva.corp.com.br
nmcli connection modify enp0s3 ipv4.method manual ipv4.addresses 192.168.5.100/24
nmcli connection up enp0s3

# Em seguida, execute o navegador Web do host cliente (Mozilla Firefox) e acesse o servidor Web do cenário de referência via URL http://192.168.5.1, tal como ilustrado na sequência. Note que, na configuração padrão do servidor Web, sem a criação de um arquivo index.html ou index.htm no diretório “/var/www/html”, o Apache HTTP Server exibe uma página de teste para o cliente. Para outros arquivos armazenados no diretório “/var/www/html” (exemplo.html, exemplo.txt, etc),

# ----------- CONFIGURAÇÕES COMPLEMENTARES --------------
# Antes de modificar as configurações do Apache HTTP Server, recomenda-se realizar uma cópia de seu arquivo original, como “backup”. Para tal o seguinte comando pode ser utilizado:
cp /etc/httpd/conf/httpd.conf /etc/httpd/conf/httpd.conf.default

# ----- PROTEGENDO DIRETÓRIOS WEB COM LOGIN E SENHA -------
# Para efeitos de exemplificação, considere que apenas usuários autenticados podem acessar um diretório de nome “restrito” disponibilizado pelo servidor Web. Esse diretório deve ser referente ao diretório “/var/www/html/restrito”, acessível via URL http://192.168.5.1/restrito. A autenticação deve ser do tipo básica e utilizar o arquivo “/etc/httpd/conf/passwd” como arquivo de senhas, com manipulação via comando “htpasswd”. Para esse cenário, inicialmente crie o diretório “/var/www/html/restrito” e, opcionalmente, crie um arquivo de exemplo nesse diretório:
mkdir /var/www/html/restrito
echo "Arquivo de exemplo" > /var/www/html/restrito/arquivo.txt

# Em seguida, utilize o comando “htpasswd” para criar o arquivo de senhas e adicionar o(s) usuário(s) que será(ão) utilizado(s) para a autenticação no Apache HTTP Server. Como exemplo, para criar o arquivo “/etc/httpd/conf/passwd” para armazenar as senhas dos usuários e adicionar o usuário “vitor.silva” para a autenticação no Apache HTTP Server, o comando na sequência pode ser utilizado. Note que a senha do usuário é definida durante seu processo de adição/cadastro.
~]# htpasswd -c /etc/httpd/conf/passwd vitor.silva
New password: <SENHA>
Re-type new password: <SENHA>

# Obs.: A opção “-c” deve ser utilizada apenas uma vez, para criar o arquivo de senhas. Para adicionar outros usuários ou alterar a senha de um determinado usuário, pode-se utilizar o comando “htpasswd /etc/httpd/conf/passwd usuario” (sem a opção “-c”). Para excluir um determinado usuário, pode-se utilizar o comando “htpasswd -D /etc/httpd/conf/passwd usuario”.

# Na sequência, edite o arquivo “/etc/httpd/conf/httpd.conf” e, ao final de seu conteúdo,adicione as linhas de configuração descritas a seguir. Mantenha as demais configurações conforme a definição padrão do Apache HTTP Server.
<Directory /var/www/html/restrito/>
  AuthType Basic
  AuthName "Web Server Login"
  AuthUserFile /etc/httpd/conf/passwd
  Require valid-user
</Directory>

# Depois de configurar o arquivo “/etc/httpd/conf/httpd.conf”, utilize o comando descrito na sequência para verificá-lo. Se alguma inconsistência for detectada, efetue as correções necessárias antes de prosseguir com as demais configurações do servidor Web.
apachectl configtest

# Em seguida, aplique a configuração no servidor Web:
systemctl reload httpd

# Se necessário, pode-se substituir “reload” por “restart” para reiniciar o serviço.

# Após essa configuração, para acessar o diretório “restrito” disponibilizado pelo servidor Web (via URL http://192.168.5.1/restrito), o cliente deve fornecer seu login e senha de acesso, tal como exemplificado na sequência:

# -------- INSTALANDO PHP ---------
# Para instalar o PHP no servidor Web, o seguinte comando pode ser utilizado:
dnf install php

# Dependendo do ambiente, outros pacotes relacionados ao PHP podem ser necessários no servidor Web (ex.: php-mysqlnd, php-pgsql, etc). Para pesquisar por pacotes relacionados ao termo “php”, pode-se utilizar o comando “dnf search --all php”. Em seguida, reinicie o serviço “httpd”:
systemctl restart httpd

# Após esse processo, o PHP já é suportado pelo servidor Web. Para efeitos de teste, pode-se criar uma página index.php em “/var/www/html” para exibir um “Hello, World!” e uma página info.php para exibir informações sobre o PHP via “phpinfo”. Para tal, os seguintes comandos podem ser utilizados:
echo '<?php echo "Hello, World!"; ?>' > /var/www/html/index.php
echo '<?php phpinfo(); ?>' > /var/www/html/info.php

# No navegador Web do host cliente, a página index.php pode ser acessada por meio da URL http://192.168.5.1 (ou http://192.168.5.1/index.php) e a página info.php pode ser acessada por meio da URL http://192.168.5.1/info.php, tal como exemplificado na sequência:

# ------ Hospedando múltiplos sites no mesmo servidor Web --------
mkdir /var/www/exemplo.com.br /var/www/dominio.com.br

# Em seguida, edite o arquivo “/etc/httpd/conf/httpd.conf” e, ao final de seu conteúdo, adicione as linhas de configuração descritas na sequência. Mantenha as demais configurações conforme a definição padrão do Apache HTTP Server.
<VirtualHost *:80>
  ServerName www.exemplo.com.br
  ServerAlias exemplo.com.br
  DocumentRoot "/var/www/exemplo.com.br"
  CustomLog /var/log/httpd/exemplo.com.br_access.log combined
  ErrorLog /var/log/httpd/exemplo.com.br_error.log
</VirtualHost>

<VirtualHost *:80>
  ServerName www.dominio.com.br
  ServerAlias dominio.com.br
  DocumentRoot "/var/www/dominio.com.br"
  CustomLog /var/log/httpd/dominio.com.br_access.log combined
  ErrorLog /var/log/httpd/dominio.com.br_error.log
</VirtualHost>

# Depois de configurar o arquivo “/etc/httpd/conf/httpd.conf”, utilize o comando descrito na sequência para verificá-lo. Se alguma inconsistência for detectada, efetue as correções necessárias antes de prosseguir com as demais configurações do servidor Web.
apachectl configtest

# Em seguida, aplique a configuração no servidor Web:
systemctl reload httpd

# Para efeitos de teste, pode-se criar uma página index.html para ambos os sites, como para exibir uma mensagem informativa sobre o virtual host configurado. Para tal, os seguintes comandos podem ser utilizados:
echo 'vHost exemplo.com.br' > /var/www/exemplo.com.br/index.html
echo 'vHost dominio.com.br' > /var/www/dominio.com.br/index.html
