# Relatório de resultados

Data da execução: 2026-12-19 (horário do ambiente). Alvo único: `127.0.0.1:445`. Credenciais 100% fictícias.

## O que foi testado

Força bruta online de autenticação SMB com Medusa (módulo `smbnt`) a partir de userland Kali via proot, contra Samba standalone isolado em loopback, seguida de validação independente com `smbclient` e controles negativos.

## Preparação do ambiente

- Host Ubuntu 24.04.5 LTS, 4 CPUs, ~7,8 GiB RAM, **sem** `/dev/kvm`/Docker/QEMU/VirtualBox (log: `evidencias/01-ambiente/01-ambiente-host.txt`).
- Host: `proot`, `samba`, `smbclient`, `medusa`, `scrot`, `xterm`, `openbox` via apt; `xvfb`/`debootstrap` já presentes.
- Kali: rootfs `kali-rolling` via `debootstrap` (chave oficial Kali), entrada via `proot -R`; dentro dele `medusa`, `smbclient`, `openbox`, `xterm`, `scrot`, `xvfb` via apt (`APT::Sandbox::User=root`, necessário sob proot; rootfs fora de `/tmp`, tmpfs de 512 MiB insuficiente).
- Alvo: Samba standalone, `interfaces = 127.0.0.1`, `bind interfaces only = yes`, porta 445, NetBIOS off, guest proibido, share `labshare` somente leitura. Contas fictícias sem login: `aluno.lab` (senha fraca plantada na wordlist), `suporte.lab`/`backup.lab` (senhas fora da wordlist).
- Wordlists: 3 usuários × 12 senhas = 36 combinações, 1 válida.

## Ferramentas e versões (reais)

Kali GNU/Linux Rolling 2026.4 (userland); Medusa v2.3 (2.3-4); smbclient 4.25.3 (2:4.25.3+dfsg-1); smbd alvo 4.19.5-Ubuntu; proot 5.1.0-1.3; openbox 3.6.1-12+b4; xterm 414-1; scrot 2.0.0-1; Xvfb 2:21.1.26-1 (Kali) — pacotes gráficos `iU` por falha de configuração do `x11-common` sob proot, binários funcionais.

## Resultados efetivamente observados (comprovados)

1. **Medusa** (`-M smbnt -t 2 -v 4`, dentro do Kali): `ACCOUNT FOUND: [smbnt] Host: 127.0.0.1 User: aluno.lab Password: lab123 [SUCCESS (ADMIN$ - Share Unavailable)]`, exit code 0, tempo total < 1 s. Nenhuma outra credencial encontrada. Log: `evidencias/03-testes/04-medusa-kali.txt`; screenshot: `evidencias/03-testes/03-medusa-smbnt.png`.
2. **Validação positiva**: `smbclient -L` e `smbclient //127.0.0.1/labshare -c ls` com `aluno.lab/lab123` — exit 0, share e `LEIA-ME-LAB.txt` listados.
3. **Controles negativos**: senha errada → `NT_STATUS_LOGON_FAILURE` (exit 1); usuário inexistente → `NT_STATUS_LOGON_FAILURE` (exit 1); guest/anônimo → sessão anônima aceita, `tree connect failed: NT_STATUS_ACCESS_DENIED` (exit 1). Sem falso positivo de acesso.
4. **Isolamento**: `ss` mostrou escuta somente em `127.0.0.1:445`; ao final, smbd encerrado e nenhum processo em 445 (`evidencias/04-resultados/06-encerramento.txt`).

## Etapas concluídas

Verificação de recursos; Kali userland via proot; instalação de ferramentas; alvo Samba isolado; wordlists; execução Medusa; validação smbclient; controles negativos; screenshots reais Xvfb/openbox/xterm; logs brutos; documentação; encerramento do alvo.

## Etapas não realizadas (e motivo)

- **Kali Linux em VM / Metasploitable 2 / rede entre VMs**: sem hipervisor/KVM no ambiente; proot compartilha o kernel do host e não boota imagem de VM. Substituídos por Kali userland + Samba standalone em loopback.
- **Xfce**: considerado pesado para rede/RAM disponíveis; usado openbox+xterm do Kali.
- **VNC/noVNC**: desnecessário; Xvfb + `scrot` bastaram, sem expor porta.

## Configurações inseguras identificadas (no lab, propositais)

Senha fraca/previsível (`lab123`); ausência de lockout/rate-limit; `server min protocol = NT1` (SMB1 permitido); `ntlm auth = yes` (NTLMv1 permitido); sem MFA (limite do SMB standalone); signing/criptografia não exigidos; sessão anônima aceita na etapa de session setup (embora sem acesso a share).

## Recomendações

Senhas longas/únicas + triagem contra listas de senhas comuns (NIST SP 800-63B); lockout/backoff progressivo com alerta; desabilitar SMB1 e NTLMv1, preferir Kerberos; SMB signing obrigatório e criptografia SMB3 em shares sensíveis; segmentação de rede e 445 fora da internet; least privilege e contas sem login interativo; MFA em VPN/jump hosts e serviços adjacentes; monitoramento de falhas de autenticação em sequência (MITRE ATT&CK T1110).

## Comprovado vs. teoria

Comprovado: tudo na seção de resultados, com log e/ou screenshot. Teoria/contexto: funcionamento interno de Kerberos/AD, desenho clássico com duas VMs e impacto em rede real — descritos nos `docs/`, não executados aqui.
