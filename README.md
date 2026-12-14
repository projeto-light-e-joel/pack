# Planeta Terra - borda

Resource packs da parede da borda de evento (plugin EventoBorda).

## Java

O arquivo `4d42ac9649b40aeb.zip` usa faixas diagonais translúcidas. A parede fica azul parada, vermelha diminuindo ou movendo e verde aumentando. O shader reconhece os marcadores `planetaterra:borda` (#EB0BDA), `planetaterra:borda_verde` (#0BEBDA) e `planetaterra:borda_azul` (#0B0BDA) e desenha a parede circular.

O `pack.mcmeta` seleciona os shaders por versão. Mantenha os mesmos ajustes visuais nas duas pastas e use apenas `min_format` e `max_format` nas entradas de overlay.

- Minecraft 1.21.11 (formato 75) usa `java/v1_21/` com `rendertype_item_entity_translucent_cull`.
- Minecraft 26.x (formato 76 em diante) usa `java/v26/` com `item.vsh` e `item.fsh`.

## Bedrock

O arquivo `PlanetaTerra-Borda.mcpack` para Geyser substitui a partícula `sonic_explosion` pelo trecho da borda.

## Montagem

Execute `python3 -I montar.py` para gerar os dois arquivos. A ordem e a data das entradas são fixas para manter o SHA-1 quando o conteúdo é o mesmo.

Baseado no EBBorda-Pack da BawMC.
