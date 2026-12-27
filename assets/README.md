# assets/ — arte-fonte do jogo

PNGs originais versionados no git. O Roblox **não** lê estes arquivos direto:
cada imagem precisa virar um **decal** na conta do dono do jogo, e o ID do
decal é colado na `src/shared/Config.luau`. Manifest completo (o que gerar,
tamanhos, descrições): `../docs/ASSETS.md`.

```
assets/
├── sprites/       # 12 criaturas, 512x512 PNG transparente, <creatureId>.png
├── backgrounds/   # 5 fundos de bioma, 1024x576 PNG, <biomeId>.png
└── icons/         # ícones de UI, 128x128 PNG transparente, <nome>.png
```

## Fluxo decal → ID (por imagem)

1. Salve o PNG final na pasta certa com o nome da convenção
   (ex.: `assets/sprites/folhito.png`).
2. Suba para o Roblox, um dos caminhos:
   - **Studio:** View > Asset Manager > Images > Bulk Import (dá pra subir
     vários de uma vez), ou
   - **Site:** create.roblox.com > Creations > Decals > Upload.
3. Aguarde a **moderação** aprovar (pode levar minutos/horas; imagem
   reprovada não aparece no jogo — confira o status antes de caçar bug).
4. Copie o **ID numérico** do asset aprovado.
5. Cole na Config, no campo da criatura/bioma/ícone:
   ```lua
   spriteId = "rbxassetid://123456789",
   ```
6. Teste no Studio (Stop/Play). Não apareceu? Confira: moderação aprovada,
   ID certo, e se o decal pertence à mesma conta/grupo dono do jogo.
7. Commit: PNG-fonte + Config alterada juntos.

## Regras

- Só arte **original** (gerada/desenhada para este jogo). Nada de sprite de
  franquia existente — risco de moderação e de derrubarem o jogo.
- `spriteId = ""` é estado válido: placeholder colorido com a inicial.
  Nunca deixe o jogo dependendo de um decal para funcionar.
- Trocou a arte de uma criatura? Suba decal novo e troque o ID; mantenha o
  PNG-fonte atualizado aqui com o mesmo nome.
- Não commite exportação temporária/WIP (o `.gitignore` já ignora
  `*.tmp.png` e pastas `_wip/`).
