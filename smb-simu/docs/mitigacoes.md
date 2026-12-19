# Mitigações

Mapeadas ao que o ataque explorou:

1. **Senhas fortes, longas e únicas** (passphrases/gerenciador; NIST SP 800-63B: comprimento e triagem contra senhas vazadas/comuns valem mais que regras de composição). Quebra a premissa da wordlist.
2. **Lockout e rate-limit**: bloqueio progressivo/backoff após falhas, alertando a equipe — transforma 36 tentativas triviais em ataque lento e visível. Cuidado com DoS por lockout: prefira atrasos progressivos e desbloqueio controlado.
3. **MFA onde aplicável**: SMB clássico não tem MFA nativo; compense com acesso via VPN/jump host com MFA, Kerberos em AD com políticas fortes, e MFA nos serviços adjacentes para conter reutilização.
4. **Desabilitar SMB1** (`server min protocol = SMB2` ou superior) e **NTLMv1**; preferir Kerberos, restringir NTLM.
5. **SMB signing obrigatório** e **criptografia SMB3** em shares sensíveis (anti-relay/MITM e confidencialidade).
6. **Segmentação de rede**: SMB nunca exposto à internet; 445 apenas entre segmentos que precisam, firewall por origem.
7. **Least privilege**: contas de serviço sem login interativo, shares com ACL mínima, nada de conta compartilhada genérica.
8. **Monitoramento e alertas**: logs de autenticação (falhas em sequência = T1110), SIEM/EDR, alerta em password spraying (muitos usuários, poucas senhas).
9. **Higiene de contas**: remover contas padrão/inativas, rotacionar credenciais de serviço, inventário de shares.
