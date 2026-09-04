---
description: Gera follow-up para propostas sem resposta hÃ¡ 3+ dias (1 por lead, nunca repete)
argument-hint: "[nome do cliente] â€” opcional, padrÃ£o: todos os elegÃ­veis"
---

Gere follow-ups educados para propostas paradas, seguindo a skill `proposta-email`.

## Passos

1. **Verifique respostas ANTES**: rode a lÃ³gica do `/respostas` (busca no Gmail via conector) para nÃ£o fazer follow-up de quem jÃ¡ respondeu â€” quem respondeu vira status `respondeu` e sai da lista.
2. **Filtre a lista de nÃ£o contatar ANTES de qualquer outra coisa**: leia `nao-contatar.md` na pasta conectada e remova da seleÃ§Ã£o todo lead cujo e-mail, domÃ­nio ou nome de negÃ³cio apareÃ§a lÃ¡. Leads com status `nao-contatar` tambÃ©m saem. Follow-up em quem pediu para sair Ã© a forma mais rÃ¡pida de virar spam â€” e Ã© o Ãºnico erro deste fluxo que nÃ£o tem conserto.
3. Selecione os elegÃ­veis: leads com status `proposta`, data de envio hÃ¡ **3+ dias**, e SEM follow-up registrado (procure "follow-up" no campo `obs` do banco/`leads.md`). Se `$ARGUMENTS` indicar um cliente, restrinja a ele (mas respeite a regra de nunca repetir follow-up **e a lista de nÃ£o contatar â€” que vale mesmo se o usuÃ¡rio pedir o lead pelo nome**; nesse caso, avise que o lead pediu para nÃ£o ser contatado e nÃ£o gere o rascunho).
4. Para cada elegÃ­vel, escreva o follow-up â€” mÃ¡ximo 4 linhas, tom de quem lembra com gentileza, nunca cobra:
   - ReferÃªncia leve ao primeiro e-mail ("te escrevi semana passada sobre o site").
   - Pergunta Ãºnica: "conseguiu ver a pÃ¡gina que preparei?" + o mesmo link da capa (Ãºnico link).
   - Sem preÃ§o, sem urgÃªncia, sem "Ãºltima chance". Passar pela checklist anti-spam da skill.
5. Crie os rascunhos no Gmail (mesmo modo do config). **1 follow-up por lead, para sempre** â€” se nÃ£o responder ao follow-up, o lead Ã© marcado como frio manualmente pelo usuÃ¡rio no dashboard.
6. Registre em cada lead: `obs` += "Follow-up enviado em [data]" (no banco via API do dashboard se estiver rodando, senÃ£o direto no SQLite/`leads.md`).

## SaÃ­da

Liste: follow-ups criados, leads que responderam nesse meio-tempo (celebre!), e leads sem resposta que jÃ¡ receberam follow-up (sugerir marcar como frio ou tentar WhatsApp). OfereÃ§a agendar `/respostas` + `/followup` como verificaÃ§Ã£o diÃ¡ria automÃ¡tica.

