# Ethical Hacking SMB + Medusa — Laboratório Acadêmico

Laboratório controlado de autenticação SMB e força bruta online com **Medusa**, executado de verdade neste ambiente: **Kali Linux (userland) via proot** atacando um **Samba standalone isolado em `127.0.0.1:445`**, com validação independente via `smbclient`, logs brutos e screenshots reais da tela virtual (Xvfb + openbox/xterm do Kali).

> ⚠️ **Uso apenas em laboratório próprio/autorizado.** Alvo exclusivamente local, usuários e senhas 100% fictícios. Nunca teste credenciais em sistemas de terceiros sem autorização.

## Objetivos

- Compreender o protocolo SMB e sua autenticação (NTLM/Kerberos, signing, criptografia).
- Demonstrar força bruta online (MITRE ATT&CK T1110) com Medusa/módulo `smbnt`, paralelismo e wordlists.
- Validar achados com `smbclient` e controles negativos (falsos positivos).
- Mapear mitigações: senhas fortes/únicas, lockout/rate-limit, MFA adjacente, SMB signing, fim do SMB1/NTLMv1, segmentação e monitoramento.

## Tecnologias (versões reais executadas)

| Componente | Versão real | Papel |
|---|---|---|
| Host Ubuntu | 24.04.5 LTS x86_64 (container, sem `/dev/kvm`) | ambiente de execução |
| Kali GNU/Linux Rolling | 2026.4 (userland via `debootstrap` + `proot` 5.1.0-1.3) | estação de teste |
| Medusa (Kali) | v2.3 (pacote 2.3-4), módulo `smbnt` | força bruta SMB |
| smbclient (Kali) | 4.25.3 (pacote 2:4.25.3+dfsg-1) | validação de acesso |
| Samba `smbd` (host, alvo) | 4.19.5-Ubuntu (pacote 2:4.19.5+dfsg-4ubuntu9.12) | servidor SMB isolado |
| openbox / xterm / scrot / Xvfb (Kali) | 3.6.1-12+b4 / 414-1 / 2.0.0-1 / 2:21.1.26-1 | GUI mínima e screenshots reais |

## Arquitetura do laboratório

```mermaid
flowchart LR
    subgraph HOST["Host Ubuntu 24.04.5 (sem hipervisor/KVM)"]
        subgraph KALI["Kali 2026.4 userland via proot"]
            MED[Medusa smbnt] ; CLI[smbclient] ; GUI[openbox+xterm em Xvfb]
        end
        SAMBA["Samba standalone<br/>bind somente 127.0.0.1:445"]
        SHARE[labshare fictício, somente leitura]
        MED -->|loopback| SAMBA
        CLI -->|loopback| SAMBA
        SAMBA --- SHARE
    end
```

**Substituições honestas:** Kali em VM e Metasploitable 2 **não** foram executados — não há `/dev/kvm`/hipervisor neste ambiente e proot não boota VM (kernel é o do host). O desenho clássico de duas VMs está em [docs/arquitetura-laboratorio.md](docs/arquitetura-laboratorio.md).

## Metodologia

Preparação e versões registradas → alvo isolado com 1 credencial fraca plantada → Medusa `-t 2` com wordlists fictícias (3 usuários × 12 senhas = 36 combinações) → validação `smbclient` + controles negativos → evidências (logs + PNGs) com `MANIFEST.sha256` → smbd encerrado e confirmado. Detalhes: [docs/metodologia.md](docs/metodologia.md).

## Evidências

| Etapa | Screenshot real (Xvfb) | Log bruto |
|---|---|---|
| Ambiente Kali/proot | [01-kali-proot-xvfb.png](evidencias/01-ambiente/01-kali-proot-xvfb.png) | [02-kali-proot.txt](evidencias/01-ambiente/02-kali-proot.txt) · [01-ambiente-host.txt](evidencias/01-ambiente/01-ambiente-host.txt) |
| Configuração + wordlists | [02-config-wordlists.png](evidencias/02-configuracao/02-config-wordlists.png) | [02-samba-loopback.txt](evidencias/02-configuracao/02-samba-loopback.txt) · [03-wordlists.txt](evidencias/02-configuracao/03-wordlists.txt) |
| Execução Medusa | [03-medusa-smbnt.png](evidencias/03-testes/03-medusa-smbnt.png) | [04-medusa-kali.txt](evidencias/03-testes/04-medusa-kali.txt) |
| Validação smbclient | [04-smbclient-validacao.png](evidencias/04-resultados/04-smbclient-validacao.png) | [05-smbclient-validacao.txt](evidencias/04-resultados/05-smbclient-validacao.txt) |
| Controles negativos | [05-controles-negativos.png](evidencias/04-resultados/05-controles-negativos.png) | [05-smbclient-validacao.txt](evidencias/04-resultados/05-smbclient-validacao.txt) · [06-encerramento.txt](evidencias/04-resultados/06-encerramento.txt) |

Integridade: [MANIFEST.sha256](MANIFEST.sha256). Configuração sanitizada do alvo: [config/smb.conf.lab](config/smb.conf.lab). Reprodução local: [scripts/reproduzir-lab-local.sh](scripts/reproduzir-lab-local.sh).

## Resultados (comprovados)

- Medusa encontrou **exatamente 1 credencial**: `aluno.lab / lab123` — `ACCOUNT FOUND: [smbnt] Host: 127.0.0.1 User: aluno.lab Password: lab123 [SUCCESS (ADMIN$ - Share Unavailable)]`, exit code 0, em menos de 1 segundo (36 combinações, `-t 2`).
- `smbclient` com essa credencial listou o share `labshare` e o arquivo fictício `LEIA-ME-LAB.txt` (exit 0).
- Senha errada e usuário inexistente: `NT_STATUS_LOGON_FAILURE` (exit 1). Guest/anônimo: login anônimo aceito na sessão, mas `tree connect failed: NT_STATUS_ACCESS_DENIED` (exit 1) — sem acesso ao share, sem falso positivo.
- Contas com senha fora da wordlist (`suporte.lab`, `backup.lab`) não foram comprometidas.
- Relatório completo: [resultados/relatorio.md](resultados/relatorio.md).

## Limitações

- Sem VM: Kali é userland via proot (sem boot/kernel próprio); alvo é Samba standalone, não Metasploitable 2; rede entre VMs substituída por loopback isolado.
- GUI mínima openbox+xterm (Xfce considerado pesado para rede/RAM do ambiente); pacotes gráficos do Kali ficaram `iU` (não configurados por falha do `x11-common` sob proot), mas os binários executaram e geraram os screenshots.
- Wordlist mínima e alvo local: tempos não representam rede real nem defesas (lockout etc.).

## Mitigações

Senhas longas/únicas com triagem (NIST SP 800-63B), lockout/backoff, MFA nos acessos adjacentes, desabilitar SMB1/NTLMv1, SMB signing + criptografia SMB3, segmentação (445 nunca na internet), least privilege e monitoramento de T1110. Detalhes: [docs/mitigacoes.md](docs/mitigacoes.md).

## Documentação

[Introdução](docs/introducao.md) · [Arquitetura](docs/arquitetura-laboratorio.md) · [Preparação](docs/preparacao.md) · [Protocolo SMB](docs/protocolo-smb.md) · [Medusa](docs/funcionamento-medusa.md) · [Metodologia](docs/metodologia.md) · [Análise](docs/analise-resultados.md) · [Falsos positivos](docs/falsos-positivos.md) · [Mitigações](docs/mitigacoes.md) · [Conclusão](conclusao.md)

## Referências

- Samba — documentação oficial: https://www.samba.org/samba/docs/
- Medusa (Foofus Networks): https://github.com/jmk-foofus/medusa
- Microsoft — visão geral do SMB: https://learn.microsoft.com/en-us/windows-server/storage/file-server/file-server-smb-overview
- NIST SP 800-63B (autenticação e senhas): https://pages.nist.gov/800-63-3/sp800-63b.html
- OWASP — Authentication Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html
- MITRE ATT&CK T1110 Brute Force: https://attack.mitre.org/techniques/T1110/
- Kali Linux: https://www.kali.org/
