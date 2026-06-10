nmcli general hostname www.servidor.silva.corp.com.br
nmcli connection modify enp0s3 ipv4.method manual ipv4.addresses 192.168.5.1/24
nmcli connection up enp0s3

dnf install httpd

systemctl start httpd
systemctl enable httpd

systemctl status httpd

firewall-cmd --permanent --add-service=http
firewall-cmd --reload
