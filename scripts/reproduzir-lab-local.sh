#!/usr/bin/env bash
# Reproducao LOCAL e autorizada do laboratorio.
# Alvo fixo: 127.0.0.1 (loopback). Nao altere para sistemas de terceiros.
# Pre-requisitos: samba, smbclient e medusa instalados; usuarios ficticios
# aluno.lab/suporte.lab/backup.lab criados (nologin) e senhas definidas via
# smbpasswd conforme docs/preparacao.md. A senha fraca plantada e "lab123"
# (ficticia, presente na wordlist de proposito).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p /tmp/samba-lab/{share,private,cache,lock,log,pid,ncalrpc}
echo "Arquivo ficticio do laboratorio SMB - nenhum dado real." > /tmp/samba-lab/share/LEIA-ME-LAB.txt
chmod 755 /tmp/samba-lab /tmp/samba-lab/share
smbd -D -s config/smb.conf.lab
trap 'pkill -f "smbd -D -s config/smb.conf.lab" || true' EXIT
sleep 2
ss -tlnp | grep '127.0.0.1:445'
medusa -h 127.0.0.1 -U wordlists/usuarios-ficticios.txt \
       -P wordlists/senhas-ficticias.txt -M smbnt -t 2 -v 4
smbclient //127.0.0.1/labshare -U 'aluno.lab%lab123' -c 'ls'
