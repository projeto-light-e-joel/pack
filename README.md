# Planeta Terra - borda

Resource packs da parede da borda de evento (plugin EventoBorda).

## Java

O arquivo `4d42ac9649b40aeb.zip` usa faixas diagonais translúcidas. A parede fica azul parada, vermelha diminuindo ou movendo e verde aumentando. O shader reconhece os marcadores `planetaterra:borda` (#EB0BDA), `planetaterra:borda_verde` (#0BEBDA) e `planetaterra:borda_azul` (#0B0BDA) e desenha a parede circular.

O `pack.mcmeta` mantém `pack_format`, `supported_formats` e `formats` para os clientes antigos e `min_format` e `max_format` para os novos. Conforme as [regras de formato da 1.21.9](https://www.minecraft.net/en-us/article/minecraft-java-edition-1-21-9), todos os overlays precisam dos dois modos de declarar o intervalo enquanto houver suporte a formatos anteriores ao 65. O limite superior 104 cobre a 26.4 e a 26.4.1.

| Clientes Java | Formatos das versões testadas em compilação | Overlays |
| --- | --- | --- |
| 1.21 e 1.21.1 | 34 | `papel_legado`, `legado` e `v1_21_0` |
| 1.21.2 e 1.21.3 | 42 | `papel_legado` e `legado` |
| 1.21.4 e 1.21.5 | 46, 55 | `legado` |
| 1.21.6 a 1.21.8 | 63, 64 | `v1_21_6` |
| 1.21.9 e 1.21.10 | 69 | `v1_21` e `v69` |
| 1.21.11 | 75 | `v1_21` |
| 26.1 a 26.1.2 | 84 | `v26_1` |
| 26.2 | 88 | `v26` |
| 26.3 | 97.1 | `v26_3` |
| 26.4 e 26.4.1 | 104 | `v26_3` e `v26_4` para o texto |

Os arquivos compartilhados em `java/assets/minecraft/shaders/include/` calculam a projeção, as faixas e a posição do HUD. Até a 1.21.10, a altura das faixas é relativa à câmera. Em clientes sem o uniforme `GameTime`, as faixas ficam paradas. Na 26.1 o HUD usa `rendertype_text.vsh`. Na 26.2 e na 26.3 usa `text.vsh`. A 26.3 tem uma interface própria de shaders e usa a profundidade da parede nas etapas de transparência.

Para clientes que perdem o modelo do item na tradução de protocolo, o EventoBorda precisa enviar também `CustomModelData` no papel. O overlay legado reserva 1412101 para a borda vermelha, 1412102 para a verde e 1412103 para a azul. De 1412104 a 1412112 e a partir de 1412114 volta a valer o papel comum. O paraquedas aberto usa 1412113. Verifique se o proxy preserva esses valores antes de distribuir o pack para a 1.21 e a 1.21.1.

## Validação do Java

Depois da montagem, execute `python3 -I validar.py /caminho/clientes /caminho/glslangValidator`. A pasta de clientes deve conter um subdiretório por versão, como `1.21/client.jar` e `26.3/client.jar`. O script lê os recursos de cada JAR oficial sem executá-lo, confere os modelos e compila os programas do ZIP com os arquivos de inclusão da versão correspondente.

O teste em jogo ainda precisa conferir a tradução de protocolo, a seleção de modelos, a parede vista de dentro e de fora, a transparência sobre a água e o HUD do squad. Confira no log do cliente se houve falha ao carregar os packs ou compilar os shaders.

## Bedrock

O arquivo `PlanetaTerra-Borda.mcpack` para Geyser substitui a partícula `sonic_explosion` pelo trecho da borda.

## Montagem

Execute `python3 -I montar.py` para gerar os dois arquivos. A ordem e a data das entradas são fixas para manter o SHA-1 quando o conteúdo é o mesmo.

Baseado no EBBorda-Pack da BawMC.

## Itens do Battle Royale

Os modelos do SweetEventServer usam o namespace `planetaterra`. O paraquedas aberto é um modelo 3D de onze células com oito cabos. O plugin usa um `ItemDisplay` de papel em modo `FIXED`, com escala uniforme 2 e origem a 1,4 bloco acima dos pés. A cúpula mede aproximadamente 3,45 blocos de largura por 1,88 de profundidade. A translação vertical do modelo alinha as fitas com os ombros. O modelo antigo de élitros continua disponível para versões anteriores do plugin.

| Modelo | Material | CustomModelData legado |
| --- | --- | --- |
| `paraquedas_aberto` | Papel | 1412113 |
| `paraquedas` | Élitros | 1412110 |
| `perola_superficie` | Pérola do End | 1412111 |
| `picareta_quente` | Picareta de ferro | 1412112 |

Para recriar os arquivos de textura e os modelos, use `python3 -I paraquedas.py` e `python3 -I itens_royale.py` com Pillow instalado antes de montar o ZIP. A textura Forja anima o bico e a face do martelo em quatro quadros de cinco ticks. A faísca sobe uma vez por segundo, mesmo fora da mineração. O plugin continua responsável pelo efeito de fundição.
