#!/bin/bash
#--Run with sudo.--
set -e

echo "=-=-=-=-=-raspi router/repeater-=-=-=-=-="


echo "Installing dependencies"
apt update -y
apt install -y dnsmasq netfilter-persistent iptables-persistent


echo "Configuring eth0"
ip link set eth0 down || true
ip addr flush dev eth0
ip addr add 192.168.10.1/24 dev eth0
ip link set eth0 up


echo "Enabling IP forwarding"
sysctl -w net.ipv4.ip_forward=1
grep -q "^net.ipv4.ip_forward=1" /etc/sysctl.conf || \
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf


echo "Creating /etc/dnsmasq.conf"
cat >/etc/dnsmasq.conf <<'EOF'
interface=eth0
dhcp-range=192.168.10.50,192.168.10.150,12h
domain-needed
bogus-priv
server=1.1.1.1
EOF

systemctl restart dnsmasq


echo "Applying iptables NAT rules"
iptables -t nat -F
iptables -t nat -A POSTROUTING -o wlan0 -j MASQUERADE
iptables -F FORWARD
iptables -A FORWARD -i wlan0 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -A FORWARD -i eth0 -o wlan0 -j ACCEPT


echo "Saving firewall rules"
netfilter-persistent save
systemctl enable dnsmasq netfilter-persistent


echo "Verifying setup"
ping -c1 -W2 8.8.8.8 >/dev/null 2>&1 && echo "Internet reachable" || echo "Internet unreachable"
ip addr show eth0 | grep "inet "
systemctl is-active --quiet dnsmasq && echo "dnsmasq running" || echo "dnsmasq failed"

echo "Setup Complete :)"
echo "eth0 now serves 192.168.10.x with NAT via wlan0"
echo "Reboot once to check everything starts automatically."

#you can change the IP the eth serves as you need to change all ips that start 192.