# Usando o Antigravity (Gemini) neste projeto

## Setup (uma vez)

1. Abra a **pasta raiz do projeto** (`roblox-monster-hunter/`) no
   Antigravity — não abra só um arquivo. O agente precisa enxergar
   `AGENTS.md`, `docs/` e `src/` juntos.
2. Primeiro prompt de toda sessão nova:
   > Leia o AGENTS.md e o docs/BACKLOG.md. Resuma em 5 linhas o que entendeu
   > do projeto e qual é o próximo item P0. Não altere nada ainda.
   Isso força o modelo a carregar o contexto antes de codar.
3. Deixe o Roblox Studio aberto ao lado com `rojo serve` rodando na pasta e
   o plugin conectado. Ciclo: agente edita → Rojo sincroniza → Stop/Play no
   Studio → você testa → cola o erro/resultado de volta.
4. Commit pequeno por tarefa concluída e testada. Se o agente quebrou algo,
   `git diff` mostra exatamente o quê; `git checkout -- arquivo` desfaz.

## Dicas de workflow agêntico

- **Uma tarefa por vez, pequena e verificável.** Pegue itens do
  `docs/BACKLOG.md` (já estão fatiados com critério de aceite). "Faz o jogo
  ficar bom" gera bagunça; "implementa o item P0-2 do backlog" gera código.
- **Sempre peça o plano antes em tarefa grande:** "Antes de codar, liste os
  arquivos que vai tocar e o que muda em cada um. Espere meu OK."
- **Exija o checklist:** termine prompts com "Ao final, rode o checklist do
  AGENTS.md e me diga como testar no Studio em passos numerados."
- **Erro do Studio:** copie o texto do Output inteiro (com stack trace e
  número da linha), não resuma. Modelo corrige muito melhor com o log cru.
- **Não deixe inventar asset/IP:** se pedir arte, aponte para
  `docs/ASSETS.md`; criatura nova segue o padrão de nomes originais.
- **Confira o diff antes de aceitar**, principalmente: número de
  balanceamento fora da Config, confiança em valor vindo do cliente,
  renomeação de campo de save/snapshot.
- **Modelo rápido para tarefa mecânica** (adicionar criatura, ajustar
  número, texto), **modelo forte para sistema novo** (ranking, gacha,
  gamepass) e para depurar erro que o rápido não resolveu em 2 tentativas.
- Se o agente travar em loop corrigindo o mesmo erro: pare, cole o log
  completo + o trecho do arquivo, e peça hipótese antes da correção.

## Prompts prontos (copiar e adaptar)

### Adicionar criatura nova
```
Leia o AGENTS.md. Adicione uma criatura nova ao bioma [deserto] em
src/shared/Config.luau seguindo o padrão das existentes: nome original em
PT, raridade [raro], hpBase/recompensas/dpsBase coerentes com as outras do
bioma (veja docs/BALANCE.md), captureChance compatível com a raridade,
color própria, spriteId = "". Não toque em outro arquivo. Depois, descreva
o sprite dela em docs/ASSETS.md seguindo o formato das outras.
```

### Novo bioma
```
Leia o AGENTS.md. Crie um bioma novo "[nome]" depois do Abismo Violeta:
entrada em Config.Biomes (unlockLevel, hpMult, rewardMult, color) e 2-3
criaturas originais dele em Config.Creatures, com números extrapolando a
curva de docs/BALANCE.md. Verifique se cliente/servidor precisam de alguma
mudança (não deveriam: a lista é orientada a dados) e me diga o que testou.
```

### Quest diária
```
Leia o AGENTS.md e implemente o item P1-1 (quests diárias) do
docs/BACKLOG.md, respeitando o critério de aceite. Servidor autoritativo:
progresso contado no servidor, recompensa validada no servidor, reset por
data UTC. Campo novo no save entra em defaultData(). HUD por código reusando
os helpers existentes. Ao final: checklist do AGENTS.md + passos de teste.
```

### Ranking global (OrderedDataStore)
```
Leia o AGENTS.md e implemente o item P1-2 (ranking) do docs/BACKLOG.md.
OrderedDataStore separado do save principal, atualização com pcall e
throttle (não a cada clique), top 10 + posição do jogador via RemoteFunction
ou snapshot estendido — justifique a escolha. Nada de confiar em valor do
cliente. Checklist + passos de teste no final.
```

### Sons
```
Leia o AGENTS.md e implemente o item P1-4 (sons) do docs/BACKLOG.md.
Sons só no cliente (SoundService), IDs configuráveis num bloco novo da
Config com "" = sem som (nunca quebrar sem asset). Clique, crítico, captura,
level up e boss. Volume baixo e botão de mudo no HUD persistido no save.
```

### Gamepass
```
Leia o AGENTS.md e implemente o item P2-2 (gamepass 2x moedas) do
docs/BACKLOG.md. ID do gamepass configurável na Config (0 = desativado).
Verificação de posse SOMENTE no servidor (MarketplaceService:
UserOwnsGamePassAsync com pcall + cache por sessão), multiplicador aplicado
no servidor, prompt de compra no cliente. Nunca aplicar benefício com base
em algo que o cliente afirma.
```

### Balancear
```
Leia docs/BALANCE.md e a Config. Problema observado jogando: [ex.: chego no
nível 15 em 20 minutos, rápido demais / boss da fase 10 é impossível sem
farmar 1 hora]. Proponha ajustes SÓ em números da Config, mostre a tabela
antes/depois e o efeito esperado na curva. Não altere lógica. Espere meu OK
antes de aplicar.
```

### Corrigir erro do Studio
```
Erro no Studio ao [dar Play / clicar em X]. Log completo do Output:
[cole o log inteiro aqui]
Leia o AGENTS.md, encontre a causa raiz (não só o sintoma), corrija com a
menor mudança possível e me diga: o que causou, o que mudou, como testar.
Se a correção exigir mudar snapshot/save/Remote, avise antes.
```

### Revisar antes de publicar
```
Leia o AGENTS.md e revise o projeto inteiro como revisor: (1) algum caminho
em que o cliente consegue forjar moeda/dano/captura? (2) algum número de
balanceamento fora da Config? (3) save antigo quebra com o código atual?
(4) texto/IP de terceiros? Liste achados por severidade, sem alterar nada.
```
