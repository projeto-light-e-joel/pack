# Planeta Terra - borda

Resource packs da parede da borda de evento (plugin EventoBorda).

- `PlanetaTerra-Borda.zip`: Java. Itens `planetaterra:borda` e `planetaterra:borda_verde`; o shader de item troca o quadrado marcador (#EB0BDA / #0BEBDA) pela parede redonda. Cada versão só enxerga o seu shader, por overlay no `pack.mcmeta`: `java/v1_21/` (format 75, 1.21.11: `rendertype_item_entity_translucent_cull`) e `java/v26/` (format 76+, 26.x: `item.vsh`/`item.fsh`). Shader da outra versão no pack quebra o reload do cliente, que aí desliga todos os packs.
- `PlanetaTerra-Borda.mcpack`: Bedrock (Geyser). Troca a partícula `sonic_explosion` pelo pedaço da borda.

Os zips são montados de `java/` e `bedrock/` com `python3 montar.py` (ordem e data fixas, mesmo conteúdo = mesmo sha1).

Baseado no EBBorda-Pack da BawMC.
