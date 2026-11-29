---
description: Faz uma checagem técnica rápida do site atual de leads de redesign e escreve a lista curta de problemas, com evidência — para reforçar a proposta e o follow-up
argument-hint: "[nome do cliente ou todos]"
---

Audite o site atual seguindo a skill `auditoria-site`. Leia a skill ANTES de começar.

## Passos

1. **Leia** `leads.md` e `nao-contatar.md`. Pule quem estiver na lista de não contatar.
2. **Determine os leads**: `$ARGUMENTS` (um cliente ou "todos"), ou os leads de **redesign** qualificados (com `siteAntigo` preenchido) que ainda não têm `sites/[slug]/auditoria.md`. Lead de site do zero não tem site para auditar: pule e diga isso.
3. **Para cada lead**: rode o script em modo rápido, confira um exemplo de cada item à mão, ordene pela prioridade de clínica da skill e escreva `sites/[slug]/auditoria.md` (3 a 5 itens, linha "Na prévia que preparei" só com o que for verdade).
4. **Atualize** o lead: se surgiu um problema mais forte e mais perto do paciente, troque Motivo e Evidência; `obs` += "Auditoria em [data]: [item principal]". Atualize `leads.md`, o banco e o dashboard (skill `dashboard-leads`).

## Saída

Uma linha por lead: o item que vem primeiro e se a prévia já resolve. Lembre que a auditoria **não vai anexada** no primeiro e-mail: ela serve de prova nova no `/followup` ou de resposta quando o cliente perguntar o que mais está errado.
