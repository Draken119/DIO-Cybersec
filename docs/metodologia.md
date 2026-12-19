# Metodologia

1. **Reconhecimento do ambiente**: recursos, hipervisor ausente, ferramentas e versões registrados antes de qualquer teste.
2. **Construção do alvo isolado**: Samba standalone só em loopback, contas fictícias, uma credencial fraca plantada, guest proibido.
3. **Linha de base**: validação prévia de conectividade (`ss`, `smbclient -L`) e de que a credencial plantada funciona e uma errada falha.
4. **Ataque controlado**: Medusa `smbnt`, `-t 2`, wordlists pequenas e fictícias, alvo fixo `127.0.0.1`, stdout/stderr e exit code capturados integralmente.
5. **Validação independente**: `smbclient` com a credencial encontrada (lista o share), com senha errada (deve falhar) e controles negativos (guest/anônimo e usuário inexistente) para descartar falso positivo.
6. **Evidências**: logs brutos `.txt` + PNGs reais da tela virtual (Xvfb) exibindo as saídas, com `MANIFEST.sha256`.
7. **Encerramento**: smbd parado e confirmado; nenhum resíduo escutando em 445.
8. **Análise**: resultados comprovados separados de teoria; mitigações mapeadas ao que o ataque explorou.

Critérios de sucesso: encontrar exatamente a credencial plantada, nenhuma outra; validação positiva só com ela; controles negativos falhando.
