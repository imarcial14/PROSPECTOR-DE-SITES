#!/usr/bin/env python3
"""Busca os negócios de um nicho numa cidade pela API do Google Places (New). Só biblioteca padrão.

Adaptado de find-local-clients/scripts/places_search.py, do pacote boring-marketing-skills
(MIT, (c) 2026 Boring Marketing, LLC), com idioma e região do Brasil.

Opcional. É o caminho que respeita os termos do Google: os termos proíbem raspar conteúdo
do Maps com robô, e a API é a forma autorizada de ler nota, nº de avaliações, site e
telefone de uma busca inteira de uma vez. Precisa de um projeto no Google Cloud com
faturamento ativo e a "Places API (New)" ligada. Pela tabela de preços do Google
(conferida em 13/11/2026 pelo autor original), os campos usados aqui são cobrados como
"Text Search Enterprise", com 1.000 chamadas grátis por mês — uma busca de 3 páginas gasta
3 chamadas. Confira a tabela atual antes de um lote grande.

Uso:
    GOOGLE_PLACES_API_KEY=... python3 buscar_places.py "dentista em Petrópolis, RJ" \\
        "clínica odontológica Petrópolis" [--paginas 3] > places.csv

Termos: guarde o place_id (pode ser guardado sem prazo); trate os demais campos como uma
foto desta busca e cite "Fonte: Google Maps" onde os dados aparecerem.

Saída: 0 ok, 1 argumentos inválidos ou sem chave, 2 todas as chamadas falharam.
"""

import argparse
import csv
import json
import os
import sys
import time
import urllib.error
import urllib.request

ENDPOINT = "https://places.googleapis.com/v1/places:searchText"
CAMPOS = [
    "places.id",
    "places.displayName",
    "places.formattedAddress",
    "places.nationalPhoneNumber",
    "places.internationalPhoneNumber",
    "places.websiteUri",
    "places.rating",
    "places.userRatingCount",
    "places.businessStatus",
    "places.googleMapsUri",
    "places.primaryType",
    "nextPageToken",
]
COLUNAS = [
    "place_id", "nome", "endereco", "telefone", "telefone_intl", "site", "nota",
    "avaliacoes", "situacao", "maps_url", "tipo", "buscas",
]


def buscar_pagina(chave, busca, token=None):
    corpo = {"textQuery": busca, "pageSize": 20, "languageCode": "pt-BR", "regionCode": "BR"}
    if token:
        corpo["pageToken"] = token
    req = urllib.request.Request(
        ENDPOINT,
        data=json.dumps(corpo).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "X-Goog-Api-Key": chave,
            "X-Goog-FieldMask": ",".join(CAMPOS),
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode("utf-8"))


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("buscas", nargs="+", help='frases de busca, ex.: "dentista em Petrópolis, RJ"')
    p.add_argument("--paginas", type=int, default=3, help="páginas por busca (1 a 3, padrão 3)")
    args = p.parse_args(argv)

    chave = os.environ.get("GOOGLE_PLACES_API_KEY", "").strip()
    if not chave:
        print("GOOGLE_PLACES_API_KEY não definida. Este caminho é opcional: sem a chave, a prospecção "
              "segue pelo navegador, como antes.", file=sys.stderr)
        return 1
    paginas = max(1, min(3, args.paginas))

    lugares = {}
    chamadas = 0
    falhas = 0
    for busca in args.buscas:
        token = None
        for pagina in range(paginas):
            try:
                dados = buscar_pagina(chave, busca, token)
                chamadas += 1
            except urllib.error.HTTPError as e:
                falhas += 1
                detalhe = e.read().decode("utf-8", "replace")[:300]
                print(f"[{busca}] página {pagina + 1}: HTTP {e.code} {detalhe}", file=sys.stderr)
                break
            except (urllib.error.URLError, TimeoutError) as e:
                falhas += 1
                print(f"[{busca}] página {pagina + 1}: {e}", file=sys.stderr)
                break
            for pl in dados.get("places", []):
                pid = pl.get("id")
                if not pid:
                    continue
                linha = lugares.setdefault(pid, {
                    "place_id": pid,
                    "nome": (pl.get("displayName") or {}).get("text", ""),
                    "endereco": pl.get("formattedAddress", ""),
                    "telefone": pl.get("nationalPhoneNumber", ""),
                    "telefone_intl": pl.get("internationalPhoneNumber", ""),
                    "site": pl.get("websiteUri", ""),
                    "nota": pl.get("rating", ""),
                    "avaliacoes": pl.get("userRatingCount", ""),
                    "situacao": pl.get("businessStatus", ""),
                    "maps_url": pl.get("googleMapsUri", ""),
                    "tipo": pl.get("primaryType", ""),
                    "buscas": [],
                })
                if busca not in linha["buscas"]:
                    linha["buscas"].append(busca)
            token = dados.get("nextPageToken")
            if not token:
                break
            time.sleep(2)  # o token da próxima página leva um instante para valer

    if chamadas == 0 and falhas:
        return 2

    w = csv.DictWriter(sys.stdout, fieldnames=COLUNAS)
    w.writeheader()
    for linha in sorted(lugares.values(), key=lambda r: -(r["avaliacoes"] or 0)):
        saida = dict(linha)
        saida["buscas"] = " | ".join(linha["buscas"])
        w.writerow(saida)
    print(f"{len(lugares)} lugares em {chamadas} chamadas (Text Search Enterprise). Fonte: Google Maps.",
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
