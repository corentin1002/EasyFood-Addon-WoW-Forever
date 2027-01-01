-- EasyFood : português (Brasil).
-- Textos das dicas retirados dos dados de WoW Forever no Wowhead (30/11/2026), AINDA NÃO verificados no jogo.
-- Se algo não for reconhecido: /easyfood dump mostra o texto real.
--   comida  "Restaura 531 de vida ao longo de 24 s. É preciso ficar sentado enquanto come."
--   bebida  "Recupera 151 pontos de mana ao longo de 18 s. É preciso ficar sentado enquanto bebe."
--   poção   "Restaura 70 para 90 pontos de vida."   pedra de vida "Restaura instantaneamente 120 pontos de vida."
--   bandagem "Cura 66 pontos de vida ao longo de 6 s."
--   bem alimentado "Se você passar pelo menos 10 s comendo, ficará bem alimentado e obterá 5 de Vigor por 15 min.
--                   Além disso, a experiência obtida com os abates é aumentada em 5%."
local _, ns = ...

ns.RegisterLocale("pt", {
  clients = { "ptBR", "ptPT" },

  MACRO = {
    buff      = "EasyFood",
    food      = "Comida",
    drink     = "Bebida",
    foodDrink = "Comer e beber",
    mana      = "Poção de mana",
    heal      = "Poção de cura",
    bandage   = "Bandagem",
  },

  TXT = {
    use         = "uso:",
    atLeastFull = { "se você passar pelo menos", "se você gastar pelo menos" },
    atLeast     = { "pelo menos 10" },
    wellFed     = "bem alimentad",                   -- "alimentado" / "alimentada"
    experience  = "experiência",
    eat         = { "enquanto come", "comendo" },
    drink       = { "enquanto bebe" },
    conjured    = "conjurad",
    pet         = { "mascote" },                     -- não verificado
    alcohol     = { "alcoólic" },
    recipe      = { "^receita" },
    bandage     = "bandagem",
    potion      = "poção",
    healthstone = "pedra de vida",
    level       = "nível",
    required    = "requer",
    sellPrice   = "preço de venda",
    buffLine    = { "bem alimentad", "experiência", "obterá", "ganhará", "pelo menos" },

    -- comida: "531 de vida" ; poções e bebidas: "151 pontos de mana"
    decimal    = ",",
    replace    = {},
    range      = "{N} para {N} pontos de {W}",
    single     = { "{N} pontos de {W}", "{N} de {W}" },
    mention    = "de {W}",
    words      = { life = { "vida" }, mana = { "mana" }, bandage = { "vida" } },

    bonus      = { "[Oo]bterá (%d+%%?) de (.-) por", "[Gg]anhará (%d+%%?) de (.-) por",
                   "aumenta em (%d+%%?) (.-) por" },   -- "Também aumenta em 10 sua Força por 10 min.", "em 10 o Vigor por"
    articles   = { "^sua ", "^seu ", "^o ", "^a " },
    duration   = "por (%d+ min)",
    xp         = "experiência.-(%d+) ?%%",
    xpFormat   = "+%s%% de experiência",
    intro      = { "bem alimentad[oa] e " },
    cooldown   = "%s*%(%d+ [Mm]in [Rr]ecarga%)",
  },

  L = {
    errorFmt        = "erro (%s): %s",
    listSep         = ": ",
    apiChanged      = "as funções das bolsas mudaram nesta versão do jogo (%s, interface %s). Alterar em Core.lua: as linhas 'ns.NumSlots' e 'ns.ItemLink'.",

    missingBase     = "está faltando a comida do bônus escolhido",
    changeBuff      = ". (/easyfood para trocar de bônus)",
    reminder        = "LEMBRETE: ",
    bankLeft        = " Você ainda tem %d no banco.",
    levelNeeded     = " Você tem %s, mas requer o nível %d.",
    noBuffChosen    = "nenhum bônus escolhido: /easyfood (ou o botão do minimapa) para escolher um.",
    textChanged     = "(Se mesmo assim a comida está nas suas bolsas: versão do jogo %s, interface %s. O texto da dica pode ter mudado.)",

    editFailed      = "não foi possível alterar a macro \"%s\" (%s).",
    created         = "macro \"%s\" criada na aba geral.",
    createFailed    = "não foi possível criar a macro \"%s\" (%s). Talvez você tenha macros demais: apague uma e depois /reload.",
    macroTaken      = "a macro \"%s\" já existia com outro conteúdo: o EasyFood passa a usá-la. Conteúdo anterior (copie para uma macro com outro nome se quiser guardá-lo):",
    emptyFood       = "Sem comida nas suas bolsas.",
    emptyDrink      = "Sem bebida nas suas bolsas.",
    emptyFoodDrink  = "Sem comida nem bebida nas suas bolsas.",
    emptyMana       = "Sem poções de mana nas suas bolsas.",
    emptyHeal       = "Sem poções de cura nas suas bolsas.",
    emptyBandage    = "Sem bandagens nas suas bolsas.",

    tipNoBuff       = "Nenhum bônus escolhido: /easyfood ou o botão do minimapa",
    duration        = "Duração: %s",
    nothingInBags   = "Nada nas suas bolsas",
    loading         = "Carregando itens…",
    life            = "vida",
    mana            = "mana",

    uiTitle         = "EasyFood: escolha seu bônus",
    uiHint          = "Só uma marcação. A macro \"%s\" vai usar a comida deste bônus.",
    uiMissing       = "|cffff5555Está faltando a comida do bônus escolhido.|r Escolha outro (aplicado assim que você marcar).",
    uiEmpty         = "Nenhuma comida com bônus vista até agora. Coloque alguma nas suas bolsas e abra esta janela de novo.",
    uiCounts        = "Bolsas: %d   Banco: %d",
    uiNone          = "Nenhuma nas bolsas nem no banco",
    uiScroll        = "Bônus %d a %d de %d",
    uiOk            = "OK",

    mmLeft          = "Clique esquerdo: escolher a comida",
    mmRight         = "Clique direito: opções",
    mmDrag          = "Arrastar: mover o botão",

    setDesc         = "Mantém atualizadas as macros %s (aba geral de macros). Arraste-as uma vez para a sua barra de ações.",
    setChoose       = "Escolher a comida com bônus",
    setMinimap      = "Mostrar o botão no minimapa",
    setAutoOpen     = "Abrir a janela de escolha quando faltar a comida do bônus (senão, só a mensagem)",
    setRefresh      = "Atualizar as macros",
    setOrder        = "Ordem de uso",
    setOrderHint    = "A prioridade escolhida decide primeiro; a outra desempata. %s segue %s e %s.",
    orderFirst      = "Prioridade",
    orderPower      = "Potência",
    orderCount      = "Quantidade",
    orderSpecial    = "Antes de tudo",
    orderWeak       = "Fraca",
    orderStrong     = "Forte",
    orderFew        = "Pouca",
    orderMany       = "Muita",
    firstConjured   = "Conjurado",
    firstHealthstone = "Pedra de vida",
    setCommands     = "Comandos disponíveis",
    cmdToggle       = "abre ou fecha a janela para escolher o bônus \"bem alimentado\".",
    cmdUpdateLabel  = "/easyfood update  ou  /easyfood maj",
    cmdUpdate       = "relê suas bolsas, reescreve todas as macros e mostra o que foi encontrado (diagnóstico).",
    cmdDump         = "mostra o texto completo das dicas da comida com bônus e dos itens cuja vida ou mana não pôde ser lida (para relatar um problema).",
    cmdMinimapLabel = "Botão do minimapa",
    cmdMinimap      = "clique esquerdo: janela de escolha; clique direito: esta página; arrastar: movê-lo.",

    diagMacros      = "macros compartilhadas %s, macros do personagem %s",
    diagNoScan      = "as bolsas ainda não foram lidas (em combate?).",
    diagIncomplete  = "o jogo ainda não carregou alguns itens: nova tentativa em 1 s.",
    diagBuff        = "bônus escolhido: %s; comida nas bolsas: %s",
    none            = "nenhuma",
    noBuff          = "nenhum",
    diagFood        = "  comida: %s",
    diagDrink       = "  bebidas: %s",
    diagMana        = "  poções de mana: %s",
    diagHeal        = "  poções de cura: %s",
    diagBand        = "  bandagens: %s",
    diagMacroOk     = "  macro %s: na aba geral",
    diagMacroMissing = "  macro %s: AUSENTE",
    diagSilent      = "  problema ignorado: %s",
    diagSpellOn     = "  verificação pelo feitiço do item: ativa",
    diagSpellOff    = "  verificação pelo feitiço do item: indisponível nesta versão do jogo",
    diagHidden      = "  comida com bônus detectada (%s): %s",
    diagTooHigh     = "  nível alto demais para você, ignorado: %s (nível %d)",
    dumpItem        = "dump: %s",
    dumpNothing     = "dump: nada para mostrar (nenhuma comida com bônus, todos os valores lidos).",
    notReady        = "ainda não está pronto, tente de novo em alguns segundos.",

    gameUpdated     = "o jogo foi atualizado (%s -> %s, interface %s).",
    gameUpdatedHelp = "Se as macros pararem de funcionar: 1) em EasyFood.toc, coloque '## Interface: %s'; 2) em Locales\\pt.lua, verifique a tabela TXT (textos buscados nas dicas). /easyfood dump ajuda a ver o texto.",
  },
})
