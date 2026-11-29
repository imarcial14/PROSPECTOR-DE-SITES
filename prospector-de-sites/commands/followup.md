---
description: Gera follow-up para propostas sem resposta há 3+ dias (1 por lead, nunca repete)
argument-hint: "[nome do cliente] — opcional, padrão: todos os elegíveis"
---

Gere follow-ups educados para propostas paradas, seguindo a skill `proposta-email`.

## Passos

1. **Verifique respostas ANTES**: rode a lógica do `/respostas` (busca no Gmail via conector) para não fazer follow-up de quem já respondeu — quem respondeu vira status `respondeu` e sai da lista.
2. **Filtre a lista de não contatar ANTES de qualquer outra coisa**: leia `nao-contatar.md` na pasta conectada e remova da seleção todo lead cujo e-mail, domínio ou nome de negócio apareça lá. Leads com status `nao-contatar` também saem. Follow-up em quem pediu para sair é a forma mais rápida de virar spam — e é o único erro deste fluxo que não tem conserto.
3. Selecione os elegíveis: leads com status `proposta`, data de envio há **3+ dias**, e SEM follow-up registrado (procure "follow-up" no campo `obs` do banco/`leads.md`). Se `$ARGUMENTS` indicar um cliente, restrinja a ele (mas respeite a regra de nunca repetir follow-up **e a lista de não contatar — que vale mesmo se o usuário pedir o lead pelo nome**; nesse caso, avise que o lead pediu para não ser contatado e não gere o rascunho).
4. Para cada elegível, escreva o follow-up — máximo 4 linhas, tom de quem lembra com gentileza, nunca cobra. Lead cuja proposta foi por WhatsApp (`obs` contém "Proposta via WhatsApp") recebe o follow-up pelo mesmo canal: 1-2 linhas, entregue como link `wa.me` pronto, sem rascunho no Gmail. Para esses leads, o passo 1 não enxerga respostas: pergunte ao usuário se o lead respondeu antes de gerar o follow-up.
   - Referência leve ao primeiro e-mail ("te escrevi semana passada sobre o site").
   - **Uma prova nova**, nunca "só passando para lembrar" (seção "O follow-up traz uma prova nova" da skill): o vídeo de prévia (só no WhatsApp; se ainda não existir, sugira `/video`), uma linha conferida da auditoria (se ainda não existir, sugira `/auditar`) ou quem na cidade faz certo, dito como fato e sem falar mal de ninguém.
   - Pergunta única + o mesmo link da capa (único link).
   - Sem preço, sem urgência, sem "última chance". Passar pela checklist anti-spam e pelo portão de qualidade da skill.
5. Crie os rascunhos no Gmail (mesmo modo do config). **1 follow-up por lead, para sempre** — se não responder ao follow-up, o lead é marcado como frio manualmente pelo usuário no dashboard.
6. Registre em cada lead: `obs` += "Follow-up enviado em [data]" (no banco via API do dashboard se estiver rodando, senão direto no SQLite/`leads.md`).

## Saída

Liste: follow-ups criados, leads que responderam nesse meio-tempo (celebre!), e leads sem resposta que já receberam follow-up (sugerir marcar como frio ou tentar WhatsApp). Ofereça agendar `/respostas` + `/followup` como verificação diária automática.

