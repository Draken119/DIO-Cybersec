# Arquitetura do laboratório

## Arquitetura real executada

```mermaid
flowchart LR
    subgraph HOST["Host Ubuntu 24.04.5 LTS (container, sem /dev/kvm)"]
        subgraph KALI["Kali GNU/Linux Rolling 2026.4 — userland via proot"]
            MED[Medusa — módulo smbnt]
            SMBCLI[smbclient]
            GUI[openbox + xterm em Xvfb]
        end
        subgraph ALVO["Alvo isolado"]
            SAMBA["Samba standalone (smbd)<br/>bind somente 127.0.0.1:445"]
            SHARE[share fictício labshare]
        end
        MED -->|"autenticação SMB (loopback)"| SAMBA
        SMBCLI -->|"validação de acesso (loopback)"| SAMBA
        SAMBA --- SHARE
    end
```

proot compartilha kernel e rede do host: o userland Kali enxerga o alvo em `127.0.0.1` como qualquer processo local. Isso **não** é uma VM Kali (sem boot, sem kernel próprio) e o Samba standalone **não** é o Metasploitable 2 — são substituições tecnicamente válidas e documentadas para as restrições reais do ambiente (sem KVM/Docker/QEMU/VirtualBox).

## Isolamento

- `interfaces = 127.0.0.1` + `bind interfaces only = yes`: o smbd não escuta em nenhuma interface externa (comprovado por `ss -tlnp` nas evidências).
- NetBIOS desabilitado (`disable netbios = yes`), apenas SMB direto em TCP/445.
- Guest proibido (`map to guest = Never`, `guest ok = no`, `restrict anonymous = 2`).
- Contas fictícias sem login de sistema (`/usr/sbin/nologin`), share somente leitura com um arquivo fictício.
- smbd encerrado ao final dos testes.

## Arquitetura clássica (teoria, não executada aqui)

O desenho tradicional deste laboratório usa duas VMs em rede host-only/interna: Kali Linux como estação de ataque e Metasploitable 2 como alvo vulnerável. É o desenho recomendado para reprodução em workstation com hipervisor, mas não foi executável neste ambiente — ver limitações no README e no relatório.
