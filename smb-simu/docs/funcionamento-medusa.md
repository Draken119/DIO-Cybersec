# Funcionamento do Medusa

Medusa (Foofus Networks) é uma ferramenta de força bruta online modular, paralela e orientada a serviços de login (SMB, SSH, FTP, HTTP etc.). Cada módulo implementa o protocolo de autenticação do serviço-alvo.

## Módulo smbnt

- Implementa sessão SMB (LM/NTLM/LMv2/NTLMv2) própria; padrão TCP/445 (modo nativo), com fallback NetBIOS/139 (`-m NETBIOS` força 139; `-n` muda a porta).
- Opções relevantes: `-m GROUP:LOCAL|DOMAIN|BOTH`, `-m AUTH:LM|NTLM|LMv2|NTLMv2` (padrão LMv2).
- Sucesso é reportado como `ACCOUNT FOUND: [smbnt] Host: ... User: ... Password: ... [SUCCESS (...)]`. O detalhe entre parênteses indica o nível de acesso confirmado (ex.: acesso a share administrativo ou sua indisponibilidade) — por isso a validação independente com `smbclient` é obrigatória (ver `falsos-positivos.md`).

## Paralelismo

- `-t N`: logins testados concorrentemente (threads). Neste lab, `-t 2` (modesto, alvo local).
- `-T N`: hosts em paralelo. `-L`: paraleliza por usuário.
- Paralelismo reduz tempo total, mas aumenta ruído/detecção e carga no alvo; contra serviços reais pode disparar lockout — em laboratório autorizado, dimensione com critério.

## Wordlists

O Medusa testa o produto cartesiano usuários × senhas (`-U`/`-P`), um usuário/senha fixos (`-u`/`-p`) ou combos (`-C`). A qualidade da wordlist decide o ataque: senhas fracas/comuns/reutilizadas caem rápido; senha longa, única e aleatória torna o espaço inviável. Neste lab: 3 × 12 = 36 tentativas, 1 válida plantada.

## Comando executado (dentro do Kali userland)

```bash
medusa -h 127.0.0.1 -U usuarios-ficticios.txt -P senhas-ficticias.txt -M smbnt -t 2 -v 4
```

Saída completa e exit code nos logs brutos de `evidencias/03-testes/`.
