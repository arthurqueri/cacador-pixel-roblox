# Caçador Pixel: Lendas Selvagens

Jogo de Roblox **100% HUD, sem mapa**: você clica nas criaturas pixel para caçar,
captura as que derrotar (elas passam a causar DPS automático), evolui a coleção,
viaja por 5 biomas, enfrenta boss a cada 10 fases e faz rebirth para multiplicar
o dano permanente. Tema, nomes e criaturas são originais.

## Como jogar

1. **Clique/toque na criatura** no centro da tela para atacar (crítico = x5 de dano).
2. Ao derrotar, você ganha **moedas e XP** e tem uma **chance de capturar** a
   criatura. Capturada, ela entra na aba **Criaturas** e causa DPS sozinha.
   Captura repetida vira gemas.
3. Gaste moedas nos **upgrades** (dano de clique e chance de crítico) e em
   **Evoluir** cada criatura (+35% de DPS por nível).
4. A cada **10 fases** vem um **boss** com 30 segundos para derrotar; se ele
   fugir, você volta uma fase.
5. Suba de nível para desbloquear **biomas** (Floresta → Deserto → Gelo →
   Vulcão → Abismo), com criaturas mais fortes e recompensas maiores.
6. No nível 15, o **Rebirth** reseta moedas/nível/fase/upgrades (mantém as
   criaturas) e dá **+50% de dano permanente** por rebirth.
7. **Botões laterais**: **Loja** (gamepasses e pacotes — "Em breve" até criar
   os IDs no Creator Dashboard), **Diária** (recompensa de 7 dias com
   sequência), **Códigos** (ex.: `BEMVINDO`), **Quests** diárias valendo
   gemas, **Dex** (coleção com silhuetas), **Ranking** global (fase máxima e
   rebirths) e **Config** (música, efeitos, reduzir movimento, qualidade).
8. Ao voltar depois de um tempo fora, suas criaturas geram **moedas offline**
   (50% do DPS, teto de 8h) e o jogo mostra o modal de boas-vindas.
   Só as **8 criaturas de maior DPS** contam para o DPS passivo (slots;
   gamepass libera +4).

## Estrutura do projeto

```
cacador-pixel-roblox/
├── default.project.json      # projeto Rojo 7
├── src/
│   ├── shared/               # -> ReplicatedStorage.Shared
│   │   ├── Config.luau       # criaturas, biomas, balanceamento, sprites, sons
│   │   ├── Format.luau       # formatação K/M/B/T e duração
│   │   └── Remotes.luau      # definição dos RemoteEvents
│   ├── server/               # -> ServerScriptService
│   │   ├── Main.server.luau  # combate, captura, upgrades, boss, rebirth, loja, ranking
│   │   └── PlayerData.luau   # DataStore + autosave + proteção contra falha + fallback
│   └── client/               # -> StarterPlayer.StarterPlayerScripts
│       └── Main.client.luau  # HUD inteiro criado por código
├── assets/                   # PNGs originais (sprites/, backgrounds/, icons/)
└── docs/                     # BACKLOG, BALANCE, ASSETS, MODAIS-E-LOJA
```

## Opção A — Abrir com Rojo (recomendado)

1. Instale a CLI do [Rojo](https://rojo.space/) (v7) e o plugin do Rojo no
   Roblox Studio.
2. Na raiz deste repositório (`cacador-pixel-roblox`), rode:
   ```bash
   rojo serve
   ```
   (Alternativa sem servidor ao vivo: `rojo build -o cacador-pixel.rbxl` e abra
   o arquivo gerado direto no Studio.)
3. Abra um lugar vazio (**Baseplate**) no Roblox Studio.
4. No plugin do Rojo, clique em **Connect** (porta padrão `34872`). Os scripts
   aparecem automaticamente em:
   - `ReplicatedStorage > Shared` (`Config`, `Format`, `Remotes`)
   - `ServerScriptService` (`Main`, `PlayerData`)
   - `StarterPlayer > StarterPlayerScripts` (`Main`)
5. Aperte **Play** para testar. O mapa/baseplate não importa: o jogo é só HUD.
   Sempre que editar um `.luau`, o Rojo sincroniza sozinho — aperte Stop/Play
   para recarregar scripts de servidor.

### Checklist do primeiro teste no Studio

1. Abra **View > Output** e confira que não há erros vermelhos.
2. Clique na criatura central: HP cai, dano flutuante aparece e moedas/XP sobem
   ao derrotar.
3. Faça uma captura e confira se a criatura aparece em **Criaturas** e **Dex**
   (e se o DPS automático começa a agir).
4. Compre upgrades (**Dano de clique** / **Crítico**) e evolua uma criatura.
5. Abra **Biomas** e confira que clicar no bioma **ATUAL** não reseta a fase.
6. Abra **Loja**, **Diária**, **Códigos** (`BEMVINDO`), **Quests**, **Ranking**
   (troque entre *Fase máxima* e *Rebirths*) e **Config**.
7. Teste no emulador mobile (**Test > Device**) e confira se os botões têm
   toque confortável (mínimo 44px) e não sobrepõem o card central.
8. Chegue à fase 10 para validar o **boss** com timer de 30s.
9. (Com API ativa) Stop → Play e confirme que o progresso persistiu.

## Opção B — Copiar os scripts manualmente no Studio

Crie cada item exatamente neste lugar e cole o conteúdo do arquivo:

| Arquivo | Onde criar no Studio | Tipo |
|---|---|---|
| `src/shared/Config.luau` | `ReplicatedStorage > Shared` (crie a pasta `Shared`) | ModuleScript chamado `Config` |
| `src/shared/Remotes.luau` | `ReplicatedStorage > Shared` | ModuleScript chamado `Remotes` |
| `src/shared/Format.luau` | `ReplicatedStorage > Shared` | ModuleScript chamado `Format` |
| `src/server/PlayerData.luau` | `ServerScriptService` | ModuleScript chamado `PlayerData` |
| `src/server/Main.server.luau` | `ServerScriptService` | Script chamado `Main` |
| `src/client/Main.client.luau` | `StarterPlayer > StarterPlayerScripts` | LocalScript chamado `Main` |

Os RemoteEvents são criados pelo servidor em tempo de execução
(`ReplicatedStorage > MonsterHunterRemotes`), não precisa criar na mão.

## Ativar o save (DataStore) no Studio

Por padrão, o Studio não acessa DataStores. Para testar o save:

1. Publique o jogo uma vez (**File > Publish to Roblox**).
2. **Home > Game Settings > Security** e ative
   **Enable Studio Access to API Services**.
3. Sem isso, o jogo roda normalmente com dados em memória (só não persiste
   entre sessões de teste) — o fallback já está no `PlayerData.luau`.

O progresso salva a cada 60 segundos, ao sair do jogo e ao fechar o servidor.

## Trocar os sprites (decals)

Enquanto `spriteId` estiver vazio na `Config.luau`, cada criatura aparece como
um bloco colorido com a inicial do nome — o jogo funciona assim. Para colocar
arte de verdade:

1. Crie/baixe a pixel art da criatura (PNG com fundo transparente).
2. No Studio: **View > Asset Manager > Images > Bulk Import** (ou pelo site
   create.roblox.com > Creations > Decals). Aguarde a moderação aprovar.
3. Copie o ID do asset e cole na criatura em `src/shared/Config.luau`, ex.:
   `spriteId = "rbxassetid://123456789"`.
4. Repita para as 12 criaturas. Nada mais precisa mudar.

### Sprites necessários (sugestão)

| Sprite | Qtd. | Tamanho sugerido | Observações |
|---|---|---|---|
| Criaturas (Folhito, Cogumeloide, Raiz Ancestral, Escorpiolume, Miragex, Floco Vivo, Lobo Geleira, Aurorix, Brasinha, Magmatouro, Sombriolho, Vazio Eterno) | 12 | 512×512 px | PNG transparente, pixel art, vista frontal/lateral, silhueta legível |
| Fundos de bioma (opcional, futuro) | 5 | 1024×576 px | Floresta, deserto, gelo, vulcão, abismo |
| Ícones moedas/gemas (opcional) | 2 | 128×128 px | Hoje são só texto no HUD |

Dica: desenhe em grade pequena (ex.: 64×64) e exporte ampliado com
"nearest neighbor" para manter o pixel crocante.

## Publicar

1. No Studio: **File > Publish to Roblox As...**, nomeie o jogo e publique.
2. Em **Game Settings**, deixe o jogo **Public** quando quiser jogadores.
3. Ative o acesso a API (acima) para o save funcionar em produção — em jogo
   publicado o DataStore já funciona sem essa opção; ela é só para o Studio.

## Arquitetura e anti-exploit

- **Servidor autoritativo**: o cliente só manda "cliquei" (`Attack`) e intenções
  (`Action`: upgrade, evoluir, trocar bioma, rebirth). Dano, crítico, recompensa,
  captura e custos são calculados e validados no servidor, que devolve um
  snapshot completo do estado (`StateUpdate`) após cada ação e a cada tick de DPS.
- **Cooldown de clique** no servidor (0,12s) ignora auto-clickers/exploits.
- Saldos nunca vêm do cliente; não há como forjar moedas pelo HUD.

## Ativar a loja (gamepasses e produtos)

A loja já funciona na UI, mas os itens mostram **"Em breve"** enquanto os IDs
estiverem `0` na `Config.luau`. Para ativar:

1. Publique o jogo e abra o **Creator Dashboard > seu jogo > Monetization**.
2. Crie os 6 **Passes** (Auto-Clique 99, 2x Moedas 199, 2x Dano 199, Sorte de
   Captura 249, +4 Slots 299, VIP 399 Robux) e cole cada ID em
   `Config.Gamepasses[].gamePassId`.
3. Crie os **Developer Products** (50/250/750 gemas e boost 2x dano) e cole
   os IDs em `Config.Products[].productId`.
4. Efeitos são aplicados só com posse/recibo confirmados no servidor;
   `ProcessReceipt` é idempotente (não credita duas vezes).

## Limitações honestas

- Sprites são placeholders coloridos até você subir os decals.
- Sons são placeholder: toggles funcionam e persistem, mas `Config.Sounds`
  está com IDs vazios (silencioso) até colar IDs de áudio.
- Sem gacha/ovos nem eventos temporários ainda (ver `docs/BACKLOG.md`).
- Tag VIP aparece no HUD e na lista de jogadores (leaderstats); tag no chat
  não foi implementada.
- Balanceamento é um ponto de partida: ajuste HP/recompensas/custos na
  `Config.luau` jogando e sentindo a curva.
- O DPS tick é de 1 segundo e o snapshot inteiro é reenviado a cada ação —
  simples e suficiente para este escopo, mas não é o desenho para milhares de
  atualizações por segundo.
- Não foi testado dentro do Roblox Studio neste ambiente (sem Studio aqui);
  a sintaxe foi revisada e os nomes de RemoteEvents conferidos entre
  cliente/servidor, mas o primeiro Play pode revelar um detalhe ou outro.
