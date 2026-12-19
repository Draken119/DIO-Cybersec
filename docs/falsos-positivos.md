# Falsos positivos e validação

Um "ACCOUNT FOUND" não encerra a análise. Fontes clássicas de falso positivo em força bruta SMB:

- **Guest/anônimo mapeado**: servidor com `map to guest = Bad User` pode aceitar qualquer usuário/senha como guest — a ferramenta reporta sucesso para tudo. Controle: testar usuário inexistente e acesso anônimo; aqui ambos falharam (`map to guest = Never`, `restrict anonymous = 2`).
- **Autenticação sem autorização**: credencial válida mas sem acesso a nenhum share relevante (ex.: `ADMIN$ - Share Unavailable`). Controle: `smbclient` listando/acessando o share alvo.
- **Conta desabilitada/bloqueada ou senha expirada** com respostas ambíguas do protocolo.
- **Lockout durante o teste**: tentativas posteriores falham por bloqueio, não por senha errada — pode gerar falso *negativo* e mascarar a credencial certa se ela vier depois do bloqueio.
- **Respostas de erro genéricas** mal interpretadas pelo módulo.

Protocolo de validação aplicado: (a) credencial encontrada acessa o share; (b) mesma conta com senha errada falha; (c) guest/anônimo falha; (d) usuário inexistente falha. Só (a) positivo = achado confirmado.
