# Pontuação: quem está perdendo mais pacientes

Carregue antes de ranquear os leads qualificados. Os filtros da skill dizem **quem entra** na lista; esta pontuação diz **em que ordem atacar** e **qual é o problema principal** de cada um.

Adaptado do método `find-local-clients` do pacote boring-marketing-skills (MIT, © 2026 Boring Marketing, LLC), reescrito para clínicas e consultórios no Brasil.

A ideia central: o melhor lead não é o pior site. É o negócio que **já tem demanda** (nota alta, muitas avaliações, equipe) e **perde paciente num ponto que você conserta e consegue provar**. Por isso a pontuação pesa mais o que acontece perto do WhatsApp do que o que acontece no Google.

## Pontuação de perda (0 a 100)

Pontue cada linha só com evidência que você viu. Linha que não deu para checar vale 0 e vai para a nota de fontes como "não checado" — nunca deixa o lead pior do que é. Os códigos (A1, E3) são anotação de trabalho: na planilha só aparecem a pontuação, a faixa e o problema escrito como o dono diria.

### Alcançado — o paciente quis marcar e não conseguiu (até 55)

| Linha | Evidência | Pontos |
| --- | --- | --- |
| A1 Site | Fora do ar, página de erro, certificado inválido ou domínio "à venda"/estacionado | 25 |
| | Sem site próprio (só Instagram, Linktree, link de WhatsApp ou diretório) | 20 |
| | Abre, mas não é feito para celular (precisa dar zoom, menu de computador) | 12 |
| A2 Contato na primeira tela | No celular (390 px de largura), nenhum botão de WhatsApp, telefone tocável ou "Agendar" antes de rolar — inclusive quando só aparece dentro do menu | 20 |
| | O número aparece na primeira tela, mas não é tocável (imagem ou texto sem link `wa.me`/`tel:`) | 10 |
| A3 Promessa do anúncio (só se houver anúncio ativo) | O anúncio promete algo ("agende hoje", "primeira consulta", "atendimento aos sábados") que a primeira tela da página do anúncio não diz | 10 |
| | O anúncio leva para a página inicial em vez de uma página do serviço anunciado | 5 |

A2 e A3 não se aplicam quando A1 achou "sem site". A página do anúncio é a que o anúncio abre (Biblioteca de Anúncios da Meta ou Central de Transparência de Anúncios do Google), não a página inicial.

### Escolhido — o paciente viu e marcou com outro (até 40)

Os **líderes** são os 3 negócios da busca com mais avaliações, tirando redes nacionais e franquias. Anote a mediana deles (nota, nº de avaliações, avaliações nos últimos 90 dias): é a régua da cidade. Ela é relativa de propósito — 60 avaliações é muito em Petrópolis e pouco em São Paulo.

| Linha | Evidência | Pontos |
| --- | --- | --- |
| E1 Nota | 0,3 estrela ou mais abaixo da mediana dos líderes | 10 |
| | 0,1 a 0,29 abaixo | 5 |
| E2 Nº de avaliações | Menos de 1/4 da mediana dos líderes | 10 |
| | De 1/4 a 1/2 | 5 |
| E3 Ritmo | Nenhuma avaliação nova nos últimos 60 dias | 10 |
| | Nos últimos 90 dias, menos de 1/3 do que os líderes receberam | 5 |
| E4 Respostas do dono | 6 ou mais das últimas 10 avaliações sem resposta, ou qualquer avaliação de 1-2 estrelas recente sem resposta | 10 |
| | 3 a 5 das últimas 10 sem resposta | 5 |

Como o Filtro 1 já exige nota ≥ 4,7 e ≥ 40 avaliações, E1 e E2 costumam pontuar pouco. O que diferencia os leads aqui são E3 e E4.

### Encontrado — o paciente nunca viu (até 5)

| Linha | Evidência | Pontos |
| --- | --- | --- |
| E5 Respostas de IA | Perguntando a 2 ou 3 assistentes (ChatGPT, Perplexity, Gemini) "melhor [nicho] em [cidade]", "[nicho] em [cidade] que atende sábado" e "onde marcar [serviço principal] em [cidade]", dois ou mais líderes aparecem e este negócio não aparece em nenhuma | 5 |

Faça essas perguntas **uma vez para a busca inteira**, não por lead, e anote a data (as respostas mudam toda semana). Se nenhum negócio local aparece (as IAs só citam diretórios), E5 vale 0 para todos e a nota de fontes diz isso.

O peso é baixo de propósito: é difícil provar em 30 dias que consertar isso trouxe paciente.

## Faixa "pode pagar" (A, B ou C)

Conte os sinais que um estranho conseguiria conferir:

1. **Volume de avaliações** igual ou acima da metade da mediana dos líderes.
2. **Anúncio ativo agora**: Biblioteca de Anúncios da Meta (pelo nome da página, ativos, Brasil) ou Central de Transparência de Anúncios do Google (pelo domínio, últimos 30 dias).
3. **Mais de uma unidade**, ou mais de um profissional atendendo (3+ nomes na equipe).
4. **Estrutura de clínica**: recepção, várias especialidades ou procedimentos listados.
5. **Contratando agora**: vaga aberta (recepção, profissional) nos últimos 60 dias.
6. **5+ anos de casa**: "desde 20XX" no site ou no perfil, ou CNPJ aberto há 5+ anos.
7. **Ticket alto visível**: procedimentos de valor alto listados (implante, harmonização, cirurgia, pacotes de acompanhamento) ou atendimento particular.

**A** = 4 ou mais. **B** = 2 ou 3. **C** = 0 ou 1.

Dois sinais que mudam a abordagem, não a faixa:

- **Nunca investiu em marketing** (sem anúncio, sem "site por fulano", sem página de agendamento): a primeira venda é mais difícil, e a conversa é sobre paciente perdido, não sobre dinheiro desperdiçado.
- **Já tem fornecedor** ("desenvolvido por [agência]" no rodapé, anúncios rodando): a proposta nunca critica o fornecedor. Ela aponta uma coisa que está escapando e oferece consertar só isso.

## Estacionar (listar, não ranquear)

Vão para a lista de descartados com o motivo, sem proposta:

- **Avaliações recentes reclamando do atendimento em si** (atraso grande, grosseria, cobrança indevida, erro de procedimento). Motivo: "o problema é o atendimento, não o site". Levar mais pacientes para lá queima o seu nome.
- **Unidade de rede nacional ou franquia**: o site é da matriz, a unidade não decide.
- **Fechado de vez**, ou telefone que não existe.

## O problema principal

Entre as linhas que pontuaram, escolha a mais perto do WhatsApp: **Alcançado antes de Escolhido antes de Encontrado**. Dentro do mesmo grupo, a de mais pontos. Empate: a que dá para mostrar funcionando mais rápido (mensagens no WhatsApp em duas semanas ganham de posição no Google em dois meses).

Escreva como o dono diria, nunca como pontuação ou jargão, e guarde a evidência ao lado (URL, data e o que olhar):

| Linha | Como o dono diria |
| --- | --- |
| A1 fora do ar | "O site está fora do ar desde pelo menos {data}. Quem clica no seu perfil do Google cai numa página de erro." |
| A1 sem site | "Quem acha seu perfil no Google com {N} avaliações não encontra um site para conhecer seu trabalho ou agendar." |
| A1 não é para celular | "No celular, o site abre como no computador: o paciente precisa dar zoom para ler." |
| A2 | "No celular, o botão de WhatsApp não aparece na primeira tela. O paciente precisa procurar no menu para marcar." |
| A2 não tocável | "O número aparece no topo, mas como imagem: no celular, não dá para tocar e chamar." |
| A3 promessa | "Seu anúncio diz '{as palavras dele}'. A página que ele abre não fala disso até a metade." |
| E3 ritmo | "Nenhuma avaliação nova desde {mês}. Os três mais avaliados da cidade receberam {n} nesse tempo." |
| E4 sem resposta | "{n} das suas últimas 10 avaliações estão sem resposta, inclusive uma de 2 estrelas de {data}." |
| E5 IA | "Perguntei ao ChatGPT e ao Perplexity pelo melhor {nicho} em {cidade}: citaram {líderes} e não você." |

Este texto vira o campo **Motivo** do lead (para site do zero, depois do marcador `[SITE DO ZERO]`) e é a "uma coisa só" da proposta. A evidência vai no campo **Evidência**.

## Três linhas de exemplo (calibração)

Os três são **negócios inventados**, com números ilustrativos. Régua da busca de exemplo: líderes com nota 4,9, mediana de 210 avaliações e cerca de 18 avaliações nos últimos 90 dias.

**Clínica Vale Verde, odontologia (exemplo inventado). Faixa A, pontuação 50.**
Nota 4,8, 160 avaliações, 4 nos últimos 90 dias. Anúncio ativo na Meta dizendo "Implante com avaliação gratuita", que cai na página inicial. No celular, a primeira tela é um carrossel de fotos; o WhatsApp está só no menu. 7 das últimas 10 avaliações sem resposta.
Pontos: A2 20 + A3 10 (promessa ausente; cair na página inicial faz parte do mesmo problema, então vale o maior) + E3 5 + E4 10 + E5 5 = 50.
Sinais de pagamento: anúncio, 4 dentistas na equipe, implante listado, "desde 2011" = 4 → faixa A.
Problema principal: "Seu anúncio fala em avaliação para implante, mas a página que ele abre mostra um carrossel de fotos e nenhum botão de WhatsApp no celular." Evidência: Biblioteca de Anúncios da Meta, página da clínica, ativos, texto do anúncio copiado; captura do celular a 390 px com data.

**Nutricionista autônoma na mesma busca (exemplo inventado). Faixa C, pontuação 35, não abordar agora.**
Sem site, nota 5,0 com 42 avaliações, última avaliação há 4 meses, sem anúncio, responde todas as avaliações pessoalmente.
Pontos: A1 20 + E3 10 + E5 5 = 35. Sinais de pagamento: só "desde 2019" = 1 → faixa C. O problema é real, mas falta fôlego para pagar a solução agora. É por isso que a lista ranqueia dentro de cada faixa.

**Clínica de estética (exemplo inventado). Estacionada.**
Nota 4,7, mas 3 das últimas 10 avaliações falam de atraso de mais de uma hora e de cobrança diferente do combinado. O site é razoável. Estacionada: "o problema é o atendimento, não o site".

## Quando a pontuação e a intuição discordam

A pontuação ranqueia vazamentos visíveis. Ela não vê um dono que acabou de contratar outra agência ou uma clínica à venda. Se a linha e o que você viu no perfil discordarem, mantenha a pontuação e escreva uma linha de observação. A resposta à proposta resolve o resto. Mexer na pontuação por feeling impede comparar uma busca com a próxima.
