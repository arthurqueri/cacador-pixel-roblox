# Manifest de assets — Caçador Pixel: Lendas Selvagens

Tudo original. Arte entra no jogo **só** via ID na `src/shared/Config.luau`
(`spriteId = "rbxassetid://..."`); vazio = placeholder colorido, jogo roda
sem nenhum asset. Fluxo de upload: `assets/README.md`.

## Guia de estilo (consistência entre gerações)

- **Pixel art**, grade base 64×64, exportado 512×512 com nearest neighbor
  (pixel crocante, sem blur/antialias).
- Fundo **transparente** (PNG), criatura centralizada ocupando ~80% do quadro,
  vista frontal 3/4, silhueta legível em tamanho pequeno (HUD/celular).
- Contorno escuro de 1px (na grade 64), paleta saturada, 8-14 cores por
  sprite, sombreamento simples (2-3 tons por cor), olhos grandes e expressivos.
- Sem texto, sem cenário, sem sombra no chão (ou sombra oval suave separada
  do corpo), sem moldura.
- Raridade se lê no visual: comum = simples; raro = detalhe extra/brilho;
  épico = aura/partículas; lendário = aura forte + pose imponente.
- Prompt-base para gerador de imagem (colar + descrição da criatura):
  > pixel art game sprite, 64x64 grid upscaled, transparent background,
  > front 3/4 view, centered, dark 1px outline, saturated colors, cute but
  > wild monster, no text, no background, no frame: [descrição]

## Criaturas — `assets/sprites/` (512×512 PNG transparente)

Convenção: `assets/sprites/<id>.png` (id igual ao da Config). Colar o ID do
decal no `spriteId` da criatura correspondente.

| Arquivo | Criatura (raridade/bioma) | Descrição visual para gerar |
|---|---|---|
| `folhito.png` | Folhito (comum/Floresta) | Brotinho verde redondo do tamanho de uma maçã, duas folhas grandes como orelhas, bracinhos de galho, olhos pretos brilhantes, bochechas rosadas, pezinhos de raiz. Cor principal #66BB6A. |
| `cogumeloide.png` | Cogumeloide (comum/Floresta) | Cogumelo atarracado, chapéu vermelho vivo com pintas creme, corpo bege, bracinhos curtos, expressão rabugenta com sobrancelha, esporos amarelos flutuando ao redor. #EF5350. |
| `raiz-ancestral.png` | Raiz Ancestral (raro/Floresta) | Ent ancião de tronco retorcido marrom-escuro, barba de musgo verde, galhos com folhas e vaga-lumes, olhos âmbar fundos e sábios, raízes como pernas, cogumelinhos no ombro. #3E2723 + musgo. |
| `escorpiolume.png` | Escorpiolume (comum/Deserto) | Escorpião amarelo-dourado translúcido como vidro, cauda erguida com ferrão que brilha como lâmpada, garras grandes, olhos simples, brilho interno quente. #FFD54F. |
| `miragex.png` | Miragex (raro/Deserto) | Raposa do deserto feita de areia e névoa de calor, corpo semi-transparente ondulando nas bordas, orelhas longas, olhos laranja brilhantes, cauda que se desfaz em grãos de areia. #FFAB40. |
| `floco-vivo.png` | Floco Vivo (comum/Gelo) | Floco de neve gigante e fofo com carinha no centro, seis pontas cristalinas como bracinhos, azul-gelo clarinho, bochechas azuis, cristalzinho na cabeça. #B3E5FC. |
| `lobo-geleira.png` | Lobo Geleira (raro/Gelo) | Lobo azul-aço de pelo espesso coberto de geada, cristais de gelo nas costas como espinhos, olhos ciano, bafo gelado visível, postura de caça. #548CBE. |
| `aurorix.png` | Aurorix (épico/Gelo) | Ave majestosa de penas verde-água iridescentes, cauda longa ondulante como aurora boreal (verde/roxo/rosa), crista luminosa, aura suave de luz polar ao redor. #00E6B4. |
| `brasinha.png` | Brasinha (comum/Vulcão) | Brasinha viva: bolinha de carvão incandescente laranja com rachaduras brilhantes, chamazinha no topo da cabeça, olhinhos determinados, faíscas ao redor. #FF7043. |
| `magmatouro.png` | Magmatouro (épico/Vulcão) | Touro colossal de rocha vulcânica negra, veios de lava laranja pelo corpo, chifres de obsidiana, olhos de brasa, fumaça saindo das narinas, aura de calor. #BF360C + lava. |
| `sombriolho.png` | Sombriolho (raro/Abismo) | Olho flutuante roxo com íris violeta enorme, tentáculos de sombra ao redor como cílios, pupila que encara o jogador, brilho fantasmagórico. #9575CD. |
| `vazio-eterno.png` | Vazio Eterno (lendário/Abismo) | Entidade cósmica: silhueta humanoide de vazio roxo-escuro salpicada de estrelas, buraco negro no peito com anel de luz, coroa de fragmentos flutuantes, aura violeta intensa. #311B92. |

## Fundos de bioma — `assets/backgrounds/` (1024×576 PNG)

Convenção: `assets/backgrounds/<biomeId>.png`. Uso futuro (P0-2): campo
`backgroundId` por bioma na Config; hoje o HUD usa a `color` do bioma.
Paisagem pixel art sem personagens, área central mais limpa (a criatura fica
no centro), contraste baixo para não brigar com o sprite.

| Arquivo | Bioma | Descrição |
|---|---|---|
| `floresta.png` | Floresta Esmeralda | Clareira verde, árvores pixel ao fundo, raios de sol entre folhas, cogumelos e flores no chão. |
| `deserto.png` | Dunas de Vidro | Dunas douradas, cristais de vidro brotando da areia brilhando, céu quente, miragem ao longe. |
| `gelo.png` | Tundra Silenciosa | Planície de neve azulada, pinheiros congelados, aurora boreal no céu noturno, lago de gelo. |
| `vulcao.png` | Coração de Cinzas | Rocha negra, rios de lava, vulcão fumegante ao fundo, céu laranja de cinzas e brasas. |
| `abismo.png` | Abismo Violeta | Vazio roxo profundo, ilhas flutuantes de cristal violeta, estrelas e nebulosa, névoa baixa. |

## Ícones de UI — `assets/icons/` (128×128 PNG transparente)

Convenção: `assets/icons/<nome>.png`. Uso futuro (P0-3): IDs num bloco de UI
da Config, fallback para o texto atual. Mesmo estilo pixel, contorno escuro,
legível em 24×24.

| Arquivo | Uso | Descrição |
|---|---|---|
| `moeda.png` | moedas | Moeda de ouro pixel com folha gravada no centro, brilho no canto. |
| `gema.png` | gemas | Gema lapidada violeta/ciano brilhante, facetas marcadas. |
| `espada.png` | dano de clique | Espadinha pixel diagonal, lâmina prateada, cabo marrom, guarda dourada. |
| `critico.png` | chance de crítico | Explosão/estrela de impacto amarela e vermelha, estilo "pow" sem texto. |
| `dps.png` | DPS da coleção | Garra pixel com rastro de movimento (opcional). |
| `rebirth.png` | rebirth | Espiral/fênix pixel roxa renascendo (opcional). |

## Checklist de asset novo

1. Gerar/desenhar seguindo o guia de estilo; salvar em `assets/<pasta>/<id>.png`.
2. Subir como decal no Roblox e esperar moderação (ver `assets/README.md`).
3. Colar `rbxassetid://<id>` no campo certo da Config.
4. Testar no Studio; conferir leitura em tamanho pequeno e no celular.
5. Commitar o PNG-fonte junto com a mudança da Config.
