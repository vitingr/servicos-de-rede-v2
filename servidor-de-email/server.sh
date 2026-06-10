# Iniciando a configuração do servidor de e-mail, defina suas configurações de hostname e de endereçamento IP. Para o cenário de referência, os seguintes comandos podem ser utilizados:
nmcli general hostname servidor.silva.corp.com.br
nmcli connection modify enp0s3 ipv4.method manual ipv4.addresses 192.168.5.1/24
nmcli connection up enp0s3

# Em seguida, para instalar o Postfix e o Dovecot, o seguinte comando pode ser utilizado:
dnf install postfix dovecot

# Depois de instalados, o Postfix e o Dovecot podem ser configurados, em especial, por meio dos arquivos “/etc/postfix/main.cf” e “/etc/dovecot/dovecot.conf”, respectivamente. Destaca-se que há arquivos de configuração complementares para ambos, como no diretório “/etc/postfix” para o Postfix e no diretório “/etc/dovecot/conf.d” para o Dovecot, alguns manipulados neste documento. Recomenda-se realizar uma cópia desses arquivos, como backup, antes de iniciar as configurações. Para tal, os seguintes comandos podem ser utilizados:
cp /etc/postfix/main.cf /etc/postfix/main.cf.default
cp /etc/postfix/master.cf /etc/postfix/master.cf.default
cp /etc/dovecot/dovecot.conf /etc/dovecot/dovecot.conf.default
cp /etc/dovecot/conf.d/10-auth.conf /etc/dovecot/conf.d/10-auth.conf.default
cp /etc/dovecot/conf.d/10-mail.conf /etc/dovecot/conf.d/10-mail.conf.default
cp /etc/dovecot/conf.d/10-master.conf /etc/dovecot/conf.d/10-master.conf.default

# Em seguida, iniciando a configuração do Postfix, edite o arquivo “/etc/postfix/main.cf”, remova o comentário (“#”) dos parâmetros “myhostname”, “mydomain” e “myorigin”, e configure- os conforme descrito na sequência. Mantenha as demais configurações conforme a definição padrão do Postfix.
[...]
myhostname = mail.exemplo.com.br
[...]
mydomain = exemplo.com.br
[...]
myorigin = $mydomain
[...]

# Na sequência, ainda no arquivo “/etc/postfix/main.cf”, para o parâmetro “inet_interfaces”, remova o comentário da definição “inet_interfaces = all” e comente a definição “inet_interfaces = localhost”. De modo similar, para o parâmetro “mydestination”, comente a definição “mydestination = $myhostname, localhost.$mydomain, localhost” e remova o comentário da definição “mydestination = $myhostname, localhost.$mydomain, localhost, $mydomain”. Por fim, para o parâmetro “mynetworks_style”, remova o comentário da definição “mynetworks_style = host”. Essas configurações são descritas a seguir. Mantenha as demais configurações conforme a definição padrão do Postfix.
[...]
inet_interfaces = all
#inet_interfaces = localhost
[...]
#mydestination = $myhostname, localhost.$mydomain, localhost
mydestination = $myhostname, localhost.$mydomain, localhost, $mydomain
[...]
mynetworks_style = host
[...]

# Em seguida, edite o arquivo “/etc/postfix/master.cf” e, abaixo da definição “smtp inet n - n - - smtpd”, adicione as linhas descritas na sequência. Mantenha as demais configurações conforme a definição padrão do Postfix.
[...]
submission inet n - n - - smtpd
-o syslog_name=postfix/submission
-o smtpd_tls_security_level=encrypt
-o smtpd_tls_auth_only=yes
-o smtpd_sasl_auth_enable=yes
-o smtpd_sasl_type=dovecot
-o smtpd_sasl_path=private/auth
-o smtpd_sasl_security_options=noanonymous
-o smtpd_relay_restrictions=permit_sasl_authenticated,reject
[...]

# Depois de configurar os arquivos “/etc/postfix/main.cf” e “/etc/postfix/master.cf”, utilize o comando descrito na sequência para verificá-los. Se alguma inconsistência for detectada, efetue as correções necessárias antes de prosseguir com as demais configurações do servidor de e-mail.
postfix check

# Na sequência, iniciando a configuração do Dovecot, edite o arquivo “/etc/dovecot/dovecot.conf”, remova o comentário do parâmetro “protocols” e configure-o conforme descrito a seguir. Mantenha as demais configurações conforme a definição padrão do Dovecot.
[...]
protocols = imap pop3
[...]

# Em seguida, edite o arquivo “/etc/dovecot/conf.d/10-auth.conf”, remova o comentário dos parâmetros “disable_plaintext_auth” e “auth_username_format”, e configure-os conforme descrito a seguir. De modo complementar, configure o parâmetro “auth_mechanisms” como também descrito a seguir. Mantenha as demais configurações conforme a definição padrão do Dovecot.
[...]
disable_plaintext_auth = yes
[...]
auth_username_format = %n
[...]
auth_mechanisms = plain login
[...]

# Na sequência, edite o arquivo “/etc/dovecot/conf.d/10-mail.conf”, remova o comentário do parâmetro “mail_location” e configure-o conforme descrito a seguir. Mantenha as demais configurações conforme a definição padrão do Dovecot.
[...]
mail_location = mbox:~/mail:INBOX=/var/mail/%u
[...]

# Em seguida, edite o arquivo “/etc/dovecot/conf.d/10-master.conf”, remova os comentários do bloco “unix_listener /var/spool/postfix/private/auth” (pertencente ao bloco “service auth”) e configure-o conforme descrito na sequência. Mantenha as demais configurações conforme a definição padrão do Dovecot.
[...]
unix_listener /var/spool/postfix/private/auth {
  mode = 0660
  user = postfix
  group = postfix
}
[...]

# Na sequência, inicie e habilite os serviços “postfix” e “dovecot” para início automático na inicialização do host Linux. Para tal, os seguintes comandos podem ser utilizados:
systemctl start postfix dovecot
systemctl enable postfix dovecot

# Para verificar se os serviços “postfix” e “dovecot” estão em execução, pode-se utilizar o seguinte comando:
systemctl status postfix dovecot

# Se necessário, pode-se substituir “status” por “stop” para parar o serviço, por “restart” para reiniciar o serviço ou por “disable” para desabilitar o serviço. Em seguida, é necessário adicionar regras de firewall para permitir o acesso ao servidor de e-mail. Para o firewalld, os seguintes comandos podem ser utilizados:
firewall-cmd --permanent --add-service={smtp,submission,imap,imaps,pop3,pop3s}
firewall-cmd --reload

# Obs.: As definições para os serviços “smtp”, “submission”, “imap”, “imaps”, “pop3” e “pop3s” no firewalld estão descritas, respectivamente, nos arquivos “/usr/lib/firewalld/services/smtp.xml”, “/usr/lib/firewalld/services/submission.xml”, “/usr/lib/firewalld/services/imap.xml”, “/usr/lib/firewalld/services/imaps.xml”, “/usr/lib/firewalld/services/pop3.xml” e “/usr/lib/firewalld/services/pop3s.xml”.

# Ao final, é necessário criar a(s) conta(s) de usuário/e-mail e definir as permissões de suas mailboxes para 0600. Como exemplo, para criar os usuários “vitor.silva” e “alfredo.patricio”, definir suas senha e definir as permissões de suas mailboxes, os seguintes comandos podem ser utilizados:
useradd -s /sbin/nologin vitor.silva
passwd vitor.silva
chmod 0600 /var/mail/vitor.silva
useradd -s /sbin/nologin alfredo.patricio
passwd alfredo.patricio
chmod 0600 /var/mail/alfredo.patricio

# Para remover a conta de um determinado usuário, pode-se utilizar o comando “userdel usuario” (mantendo seu diretório home) ou “userdel -r usuario” (excluindo seu diretório home). Para alterar a senha de um determinado usuário, pode-se utilizar o comando “passwd usuario”.

# Note que as mailboxes dos usuários são armazenadas no diretório “/var/mail” (por vezes, um link para “/var/spool/mail”), em um arquivo com o mesmo nome da conta do usuário, como em “/var/mail/rafael.diorio” para o usuário “rafael.diorio”, por exemplo. Para logs, o arquivo “/var/log/maillog” é utilizado.