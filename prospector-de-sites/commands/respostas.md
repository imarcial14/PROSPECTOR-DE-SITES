---
description: Verifica no Gmail se os clientes responderam as propostas e atualiza o dashboard
argument-hint: "[nome do cliente] â€” opcional, padrÃ£o verifica todos com proposta na rua"
---

Verifique respostas Ã s propostas enviadas e atualize o pipeline.

## Passos

1. Leia o banco `prospector.db` (ou `leads.md` como fallback): selecione os leads com status `proposta` (ou o cliente de `$ARGUMENTS`).
2. Para cada lead, busque no Gmail via conector (`search_threads`) por conversas com o e-mail do lead a partir da `dataProposta` â€” query tÃ­pica: `from:[email do lead] after:[dataProposta]` e tambÃ©m a thread da proposta original (`to:[email] [primeiras palavras do assunto]`).
3. Classifique:
   - **Pediu para sair** (checar SEMPRE primeiro, antes de classificar como resposta comum): a mensagem contÃ©m "sair", "remover", "descadastrar", "nÃ£o tenho interesse", "nÃ£o me mande mais", "pare de enviar", "unsubscribe", ou qualquer recusa ao contato em si â†’ siga a seÃ§Ã£o "Lista de nÃ£o contatar" da skill `proposta-email`: registre em `nao-contatar.md`, marque `status='nao-contatar'` no banco e no dashboard, e NÃƒO trate como lead ativo. Na dÃºvida entre recusa da oferta e recusa do contato, trate como pedido de saÃ­da.
   - **Respondeu**: existe mensagem DO lead na thread â†’ atualize o banco (`status='respondeu'`, resumo curto da resposta em `obs`, ex.: "Respondeu 09/07: gostou, pediu valores").
   - **Sem resposta**: mantenha `proposta` (o dashboard cuida do alerta de follow-up).
   - **E-mail voltou (bounce)**: mensagem de erro de entrega (mailer-daemon, "endereÃ§o nÃ£o encontrado") â†’ registre em `nao-contatar.md` com motivo "bounce" e marque `status='nao-contatar'`. Insistir em endereÃ§o invÃ¡lido piora a reputaÃ§Ã£o do remetente.
4. Atualize conforme a skill `dashboard-leads` (upsert no banco + regenerar o snapshot do `dashboard.html`) e regenere a planilha do Google se houver mudanÃ§as.
5. Resuma para o usuÃ¡rio: quem respondeu (com a essÃªncia de cada resposta), quem segue sem resposta e hÃ¡ quantos dias, e sugira as aÃ§Ãµes (responder o cliente, follow-up dos parados).

## AutomaÃ§Ã£o (sugerir na primeira execuÃ§Ã£o)

OfereÃ§a deixar isso automÃ¡tico com uma tarefa agendada do Cowork: "quer que eu verifique as respostas todo dia de manhÃ£ e deixe o dashboard atualizado?" â€” se aceitar, crie a tarefa agendada diÃ¡ria que executa este comando.

## Regras

- NUNCA marque `fechado` sozinho â€” fechamento envolve preÃ§o/acordo; apenas o usuÃ¡rio confirma (aÃ­ registre `valor`).
- NÃ£o responda e-mails automaticamente: leitura e classificaÃ§Ã£o apenas. Se o usuÃ¡rio quiser, ofereÃ§a rascunho de resposta.
- **Pedido de saÃ­da Ã© definitivo e nunca Ã© revertido por conta prÃ³pria.** Um lead em `nao-contatar` nÃ£o volta para o funil em nenhuma rodada futura, nem se aparecer de novo numa busca do Maps. SÃ³ o prÃ³prio usuÃ¡rio pode reverter, manualmente, e apenas se o lead retomar o contato por iniciativa dele.
- Ao resumir para o usuÃ¡rio, informe quem pediu para sair â€” sem enquadrar como perda nem sugerir uma nova tentativa por outro canal. Quem pediu para sair do e-mail nÃ£o deve receber WhatsApp em seguida.

