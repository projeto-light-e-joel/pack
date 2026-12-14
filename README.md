# Planeta Terra - borda

Resource packs da parede da borda de evento (plugin EventoBorda).

- `PlanetaTerra-Borda.zip`: Java. Itens `planetaterra:borda` e `planetaterra:borda_verde`; o shader de item troca o quadrado marcador (#EB0BDA / #0BEBDA) pela parede redonda. Tem o shader do 26.2+ (`item.vsh`/`item.fsh`) e o do 1.21.x (`rendertype_item_entity_translucent_cull`).
- `PlanetaTerra-Borda.mcpack`: Bedrock (Geyser). Troca a partícula `sonic_explosion` pelo pedaço da borda.

Os zips são montados de `java/` e `bedrock/` com `python3 montar.py` (ordem e data fixas, mesmo conteúdo = mesmo sha1).

Baseado no EBBorda-Pack da BawMC.
