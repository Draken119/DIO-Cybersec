# Introdução

Laboratório acadêmico e controlado de Ethical Hacking sobre autenticação SMB, força bruta online e a ferramenta Medusa. O objetivo é demonstrar, com evidências reais e reproduzíveis, como uma credencial fraca e previsível compromete um serviço SMB — e quais controles preventivos quebram esse ataque.

## Escopo e ética

- Alvo **exclusivamente local**: servidor Samba standalone vinculado apenas a `127.0.0.1:445` neste ambiente.
- Usuários e senhas **100% fictícios**, criados só para o laboratório.
- Nenhum sistema externo, rede pública ou dispositivo de terceiros foi testado.
- Uso permitido apenas em laboratório próprio/autorizado. Testar credenciais em sistemas sem autorização é ilícito.

## O que foi executado vs. teoria

| Item | Estado |
|---|---|
| Kali Linux (userland) via proot + debootstrap | **Executado** (ver `preparacao.md`) |
| Medusa e smbclient dentro do userland Kali | **Executado** |
| Samba standalone em 127.0.0.1 como alvo SMB isolado | **Executado** |
| Kali Linux em VM (boot próprio) | **Não executado** — sem `/dev/kvm`/hipervisor neste ambiente |
| Metasploitable 2 | **Não executado** — é imagem de VM completa; proot não virtualiza kernel nem boota VM |
| Rede isolada entre duas VMs | **Não executado** — substituída por loopback isolado |

A distinção é mantida em todo o projeto: resultado comprovado vem com log bruto e imagem; o restante é marcado como teoria ou limitação.
