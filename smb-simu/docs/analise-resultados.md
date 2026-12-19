# Análise dos resultados

Ver números e saídas exatas em `resultados/relatorio.md` e nos logs brutos. Síntese:

- O Medusa encontrou **exatamente a credencial fraca plantada** (`aluno.lab` / `lab123`) dentre 36 combinações; nenhuma credencial dos outros dois usuários (senhas fora da wordlist) foi encontrada — o ataque é tão bom quanto a wordlist e tão fraco quanto a senha.
- A validação com `smbclient` confirmou acesso real ao share `labshare` (listagem do arquivo fictício), enquanto senha errada, guest/anônimo e usuário inexistente foram recusados.
- O Medusa reportou sucesso de autenticação com a observação de share administrativo indisponível (`ADMIN$ - Share Unavailable`): autenticação válida ≠ privilégio administrativo. Sem a validação independente, superestimar o impacto seria um erro de análise.
- Configurações inseguras exploradas/observadas no lab: senha fraca e previsível, ausência de lockout/rate-limit, SMB1 permitido (`NT1`), NTLMv1 permitido, sem MFA (limitação típica de SMB standalone) e sem exigência de signing/criptografia.
- Impacto demonstrado: acesso de leitura a share interno com credencial adivinhável em segundos/minutos e com wordlist mínima. Em ambiente real, o mesmo padrão viabiliza movimentação lateral, coleta de dados e reutilização de credencial em outros serviços.
