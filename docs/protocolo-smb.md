# Protocolo SMB e autenticação

## O que é SMB

Server Message Block (SMB) é o protocolo de compartilhamento de arquivos/impressoras e comunicação entre processos originário do ecossistema Windows, também implementado no Linux pelo Samba. Versões: SMB1 (antigo, inseguro, deve ser desabilitado), SMB2/SMB3 (atuais; SMB3 traz criptografia de transporte e melhorias de assinatura). Transporte moderno: TCP/445 direto; legado: NetBIOS sobre TCP/139.

## Autenticação (alto nível)

1. **Negociação de dialeto**: cliente e servidor acordam a versão SMB e capacidades (assinatura, criptografia).
2. **Session setup**: o cliente prova a identidade, tipicamente via SPNEGO negociando Kerberos (domínio AD, tickets, preferido) ou NTLM (challenge-response: o servidor envia desafio, o cliente responde com prova derivada do hash da senha — a senha em si não trafega).
3. **Tree connect**: acesso ao share, sujeito a ACLs e `valid users`.
4. **Assinatura (signing)** garante integridade/autenticidade das mensagens; **criptografia SMB3** garante confidencialidade. Sem signing, ataques de relay/man-in-the-middle ficam mais viáveis.

Neste laboratório (standalone, sem AD): autenticação NTLM local contra o passdb do Samba. O Medusa implementa cliente SMB próprio (módulo `smbnt`, LM/NTLM/LMv2/NTLMv2) — por isso o alvo precisou aceitar dialeto antigo (`server min protocol = NT1`).

## Por que força bruta funciona aqui

Autenticação por senha é um oráculo online: cada tentativa responde "certo/errado". Sem lockout, rate-limit, MFA ou senhas fortes/únicas, o custo do ataque é só o tamanho da wordlist. É a técnica MITRE ATT&CK **T1110 — Brute Force** (subtécnica password guessing/spraying conforme o padrão).
