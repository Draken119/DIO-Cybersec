# Preparação do ambiente

## 1. Verificação de recursos (executado)

Host Ubuntu 24.04.5 LTS x86_64 em container, root, 4 CPUs, ~7,8 GiB RAM, disco amplo. **Sem** `/dev/kvm`, Docker, Podman, QEMU, VirtualBox ou Vagrant — VMs gráficas de Kali/Metasploitable inviáveis. Evidência: `evidencias/01-ambiente/01-ambiente-host.txt`.

## 2. Ferramentas no host (executado)

Instaladas via apt (Ubuntu noble, main+universe): `proot`, `samba`, `smbclient`, `medusa`, `scrot`, `xterm`, `openbox`. `xvfb` e `debootstrap` já estavam presentes. Versões reais no log de ambiente e no README.

## 3. Kali Linux userland via proot (executado)

`proot-distro` é ferramenta do Termux/Android; em Linux com root o equivalente direto é `proot`/`chroot` sobre um rootfs. Foi usado o mecanismo do proot-distro (proot):

```bash
# chave oficial Kali (archive.kali.org/archive-key.asc), dearmored
debootstrap --keyring=/tmp/kali-archive-keyring.gpg --variant=minbase \
  --components=main,contrib,non-free,non-free-firmware \
  kali-rolling ~/kali-rootfs http://http.kali.org/kali
cp /etc/resolv.conf ~/kali-rootfs/etc/resolv.conf
proot -R ~/kali-rootfs /bin/bash
# dentro do Kali:
apt-get update
apt-get install -y --no-install-recommends -o APT::Sandbox::User=root medusa smbclient openbox xterm scrot xvfb
```

Resultado: Kali GNU/Linux Rolling 2026.4 (userland). O kernel continua sendo o do host — não houve boot de Kali. Notas reais de execução: o `apt` dentro do proot exige `APT::Sandbox::User=root` (o sandbox `_apt` trava sob proot) e o rootfs precisou ficar fora de `/tmp` (tmpfs de 512 MiB, insuficiente). GUI: Xfce completo foi considerado pesado para rede/RAM disponíveis; usado openbox + xterm (documentado, sem fingir Xfce).

## 4. Alvo SMB isolado (executado)

Samba standalone com a configuração sanitizada em `config/smb.conf.lab` (bind só em 127.0.0.1, porta 445 — livre no host; o módulo `smbnt` do Medusa usa 445 nativamente e aceita porta customizada com `-n`, mas não foi necessário).

Configurações **propositalmente fracas** para fins didáticos: `server min protocol = NT1` (permite SMB1, necessário ao cliente SMB antigo do Medusa) e `ntlm auth = yes` (permite NTLMv1). Em produção ambas devem ser endurecidas — ver `mitigacoes.md`.

Usuários fictícios de sistema sem login (`useradd --no-create-home --shell /usr/sbin/nologin`) com senha Samba via `smbpasswd`: `aluno.lab` (senha fraca plantada, presente na wordlist), `suporte.lab` e `backup.lab` (senhas fora da wordlist). Share `labshare` somente leitura, sem guest.

## 5. Wordlists (executado)

`wordlists/usuarios-ficticios.txt` (3 usuários) e `wordlists/senhas-ficticias.txt` (12 senhas fracas comuns fictícias): 36 combinações, exatamente **uma** válida.

## 6. GUI e screenshots (executado)

Xvfb (tela virtual) + openbox/xterm do Kali exibindo as saídas reais em terminal; captura PNG real da tela virtual com `scrot`. Rótulo preciso: "Kali Linux (userland) em proot + Xvfb neste ambiente" — não é screenshot de VM. Nenhuma porta VNC externa foi exposta.
