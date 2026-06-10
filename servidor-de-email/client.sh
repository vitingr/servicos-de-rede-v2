nmcli general hostname des100.silva.corp.com.br
nmcli connection modify enp0s3 ipv4.method manual ipv4.addresses 192.168.10.100/24
nmcli connection up enp0s3

# Em seguida, instale um cliente de e-mail no host cliente. Neste documento, o Mozilla Thunderbird (https://www.thunderbird.net/pt-BR/) é utilizado como cliente de e-mail, e pode ser instalado por meio do seguinte comando:
dnf install thunderbird