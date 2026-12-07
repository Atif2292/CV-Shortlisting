#!/usr/bin/env bash
# One-time setup on a fresh Oracle Cloud Ubuntu VM. Run as the default user (ubuntu): bash setup.sh
set -euo pipefail
# 2 GB swap so builds and big CV batches don't run out of memory on small VMs
if ! swapon --show | grep -q /swapfile; then
  sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi
sudo apt-get update -y
sudo apt-get install -y docker.io docker-compose-v2 git iptables-persistent unattended-upgrades
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
# Oracle's Ubuntu image blocks 80/443 in iptables by default
for port in 80 443; do
  sudo iptables -C INPUT -p tcp --dport $port -j ACCEPT 2>/dev/null || sudo iptables -I INPUT 6 -p tcp --dport $port -j ACCEPT
done
sudo netfilter-persistent save
[ -d /opt/rankcv ] || sudo git clone https://github.com/Atif2292/CV-Shortlisting.git /opt/rankcv
sudo chown -R "$USER":"$USER" /opt/rankcv
cd /opt/rankcv/deploy/oracle
[ -f .env ] || { cp ../../.env.example .env; chmod 600 .env; }
# Nightly: pick up new commits on main and restart if anything changed
( crontab -l 2>/dev/null | grep -v rankcv/deploy/oracle/update.sh; echo "15 3 * * * bash /opt/rankcv/deploy/oracle/update.sh >> /opt/rankcv/deploy/oracle/update.log 2>&1" ) | crontab -
echo "Setup done. Fill /opt/rankcv/deploy/oracle/.env, then run: bash /opt/rankcv/deploy/oracle/update.sh"
