---
description: Verifica no Gmail se os clientes responderam as propostas e atualiza o dashboard
argument-hint: "[nome do cliente] — opcional, padrão verifica todos com proposta na rua"
---

Verifique respostas às propostas enviadas e atualize o pipeline.

## Passos

1. Leia o banco `prospector.db` (ou `leads.md` como fallback): selecione os leads com status `proposta` (ou o cliente de `$ARGUMENTS`).
2. Para cada lead, busque no Gmail via conector (`search_threads`) por conversas com o e-mail do lead a partir da `dataProposta` — query típica: `from:[email do lead] after:[dataProposta]` e também a thread da proposta original (`to:[email] [primeiras palavras do assunto]`).
3. Classifique:
   - **Pediu para sair** (checar SEMPRE primeiro, antes de classificar como resposta comum): a mensagem contém "sair", "remover", "descadastrar", "não tenho interesse", "não me mande mais", "pare de enviar", "unsubscribe", ou qualquer recusa ao contato em si → siga a seção "Lista de não contatar" da skill `proposta-email`: registre em `nao-contatar.md`, marque `status='nao-contatar'` no banco e no dashboard, e NÃO trate como lead ativo. Na dúvida entre recusa da oferta e recusa do contato, trate como pedido de saída.
   - **Respondeu**: existe mensagem DO lead na thread → atualize o banco (`status='respondeu'`, resumo curto da resposta em `obs`, ex.: "Respondeu 09/07: gostou, pediu valores").
   - **Sem resposta**: mantenha `proposta` (o dashboard cuida do alerta de follow-up).
   - **E-mail voltou (bounce)**: mensagem de erro de entrega (mailer-daemon, "endereço não encontrado") → registre em `nao-contatar.md` com motivo "bounce" e marque `status='nao-contatar'`. Insistir em endereço inválido piora a reputação do remetente.
4. Atualize conforme a skill `dashboard-leads` (upsert no banco + regenerar o snapshot do `dashboard.html`) e regenere a planilha do Google se houver mudanças.
5. Resuma para o usuário: quem respondeu (com a essência de cada resposta), quem segue sem resposta e há quantos dias, e sugira as ações (responder o cliente, follow-up dos parados).

## Automação (sugerir na primeira execução)

Ofereça deixar isso automático com uma tarefa agendada do Cowork: "quer que eu verifique as respostas todo dia de manhã e deixe o dashboard atualizado?" — se aceitar, crie a tarefa agendada diária que executa este comando.

## Leads abordados por WhatsApp

Leads com `obs` contendo "Proposta via WhatsApp" não aparecem no Gmail. Liste-os à parte no resumo ("sem como verificar daqui: [nomes]") e pergunte ao usuário se algum respondeu. A mesma classificação vale para o que ele contar, inclusive pedido de saída.

## Regras

- NUNCA marque `fechado` sozinho — fechamento envolve preço/acordo; apenas o usuário confirma (aí registre `valor`).
- Não responda e-mails automaticamente: leitura e classificação apenas. Se o usuário quiser, ofereça rascunho de resposta.
- **Pedido de saída é definitivo e nunca é revertido por conta própria.** Um lead em `nao-contatar` não volta para o funil em nenhuma rodada futura, nem se aparecer de novo numa busca do Maps. Só o próprio usuário pode reverter, manualmente, e apenas se o lead retomar o contato por iniciativa dele.
- Ao resumir para o usuário, informe quem pediu para sair — sem enquadrar como perda nem sugerir uma nova tentativa por outro canal. Quem pediu para sair do e-mail não deve receber WhatsApp em seguida.

