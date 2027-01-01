-- EasyFood : español (España y México).
-- Textos de las descripciones tomados de los datos de WoW Forever en Wowhead (30/11/2026), AÚN NO comprobados
-- en el juego. Si algo no se reconoce: /easyfood dump muestra el texto real.
--   comida  "Restaura 531 p. de salud durante 24 s. Debes permanecer sentado mientras comes."
--   bebida  "Restaura 151 p. de maná durante 18 s. Debes permanecer sentado mientras bebes."
--   poción  "Restaura 70 al 90 p. de salud."    piedra de salud "Restaura instantáneamente 120 p. de vida."
--   venda   "Cura 66 p. de daño durante 6 s." (México: "Sana ...")
--   bien alimentado (ES) "Si pasas al menos 10 s comiendo, quedarás bien alimentado y ganarás 5 p. de aguante
--                         durante 15 min. Además, la experiencia obtenida al matar enemigos aumenta un 5%."
--                   (MX) "Si lo haces durante al menos 10 s, estarás bien alimentado y obtendrás 5 p. de aguante
--                         durante 15 min. Además, la experiencia que ganas por eliminar enemigos aumenta un 5%."
local _, ns = ...

ns.RegisterLocale("es", {
  clients = { "esES", "esMX" },

  MACRO = {
    buff      = "EasyFood",
    food      = "Comida",
    drink     = "Bebida",
    foodDrink = "Comer y beber",
    mana      = "Poción maná",       -- nombres cortos: una macro admite pocos caracteres
    heal      = "Poción vida",
    bandage   = "Venda",
  },

  TXT = {
    use         = "uso:",
    atLeastFull = { "si pasas al menos", "si lo haces durante al menos", "si comes durante al menos" },
    atLeast     = { "al menos 10" },
    wellFed     = "bien alimentad",                  -- "alimentado" / "alimentada"
    experience  = "experiencia",
    eat         = { "mientras comes", "comiendo" },
    drink       = { "mientras bebes" },
    conjured    = "mágic",                           -- "Objeto mágico", "Pan mágico"
    pet         = { "mascota" },                     -- no comprobado
    alcohol     = { "alcohól" },
    recipe      = { "^receta" },
    bandage     = "venda",
    potion      = "poción",
    healthstone = { "piedra de salud", "piedra superior de salud" },
    level       = "nivel",
    required    = "necesitas",
    sellPrice   = "precio de venta",
    buffLine    = { "bien alimentad", "experiencia", "ganarás", "obtendrás", "al menos" },

    decimal    = ",",
    replace    = {},
    range      = "{N} al {N} p%. de {W}",
    single     = "{N} p%. de {W}",
    mention    = "p. de {W}",
    mentionAlt = "%d de {W}",                  -- sans "p." : "90 al 150 p. de maná y 90 al 150 de salud"
    words      = { life = { "salud", "vida" }, mana = { "maná" }, bandage = { "daño", "salud" } },

    -- las dos primeras deben quedar primero (no cambian las claves ya guardadas)
    bonus      = { "[Gg]anarás (%d+) p%. de (.-) durante", "[Oo]btendrás (%d+) p%. de (.-) durante",
                   "[Rr]ecibirás (%d+) p%. de (.-) durante",
                   "[Oo]btendrás (%d+) p%. en (.-) durante",      -- MX: "15 p. en herboristería"
                   "[Rr]ecibirás un (%d+%%) de (.-) durante",
                   "[Oo]btendrás un (%d+%%) de (.-) durante",
                   "aumenta (%d+) p%. tu (.-) durante" },         -- "También aumenta 10 p. tu aguante durante 10 min."
    bonusAfter = "aumenta tu (.-) en (%d+) p%. durante", -- "También aumenta tu fuerza en 10 p. durante 10 min."
    articles   = {},
    duration   = "durante (%d+ min)",
    xp         = "experiencia.-(%d+) ?%%",
    xpFormat   = "+%s%% de experiencia",
    intro      = { "bien alimentad[oa] y " },
    cooldown   = "%s*%(%d+ [Mm]in [Rr]eutilización%)",
  },

  L = {
    errorFmt        = "error (%s): %s",
    listSep         = ": ",
    apiChanged      = "las funciones de las bolsas han cambiado en esta versión del juego (%s, interfaz %s). Modificar en Core.lua: las líneas 'ns.NumSlots' y 'ns.ItemLink'.",

    missingBase     = "te falta la comida del bufo elegido",
    changeBuff      = ". (/easyfood para cambiar de bufo)",
    reminder        = "RECORDATORIO: ",
    bankLeft        = " Te quedan %d en el banco.",
    levelNeeded     = " Tienes %s, pero requiere nivel %d.",
    noBuffChosen    = "ningún bufo elegido: /easyfood (o el botón del minimapa) para elegir uno.",
    textChanged     = "(Si aun así tienes la comida en las bolsas: versión del juego %s, interfaz %s. Puede que el texto de la descripción haya cambiado.)",

    editFailed      = "no se pudo modificar la macro \"%s\" (%s).",
    created         = "macro \"%s\" creada en la pestaña general.",
    createFailed    = "no se pudo crear la macro \"%s\" (%s). Quizá tienes demasiadas macros: borra una y luego /reload.",
    macroTaken      = "la macro \"%s\" ya existía con otro contenido: EasyFood la usa ahora. Contenido anterior (cópialo en una macro con otro nombre si quieres conservarlo):",
    emptyFood       = "No queda comida en tus bolsas.",
    emptyDrink      = "No quedan bebidas en tus bolsas.",
    emptyFoodDrink  = "No queda comida ni bebida en tus bolsas.",
    emptyMana       = "No quedan pociones de maná en tus bolsas.",
    emptyHeal       = "No quedan pociones de curación en tus bolsas.",
    emptyBandage    = "No quedan vendas en tus bolsas.",

    tipNoBuff       = "Ningún bufo elegido: /easyfood o el botón del minimapa",
    duration        = "Duración: %s",
    nothingInBags   = "Nada en tus bolsas",
    loading         = "Cargando objetos…",
    life            = "salud",
    mana            = "maná",

    uiTitle         = "EasyFood: elige tu bufo",
    uiHint          = "Una sola casilla. La macro \"%s\" usará la comida de este bufo.",
    uiMissing       = "|cffff5555Te falta la comida del bufo elegido.|r Elige otro (se aplica en cuanto lo marcas).",
    uiEmpty         = "Todavía no se ha visto comida con bufo. Pon alguna en tus bolsas y vuelve a abrir esta ventana.",
    uiCounts        = "Bolsas: %d   Banco: %d",
    uiNone          = "Nada en tus bolsas ni en el banco",
    uiScroll        = "Bufos %d a %d de %d",
    uiOk            = "Aceptar",

    mmLeft          = "Clic izquierdo: elegir la comida",
    mmRight         = "Clic derecho: opciones",
    mmDrag          = "Arrastrar: mover el botón",

    setDesc         = "Mantiene al día las macros %s (pestaña general de macros). Arrástralas una vez a tu barra de acción.",
    setChoose       = "Elegir la comida con bufo",
    setMinimap      = "Mostrar el botón en el minimapa",
    setAutoOpen     = "Abrir la ventana de selección cuando falte la comida del bufo (si no, solo el mensaje)",
    setRefresh      = "Actualizar las macros",
    setOrder        = "Orden de uso",
    setOrderHint    = "La prioridad elegida decide primero; la otra desempata. %s sigue a %s y %s.",
    orderFirst      = "Prioridad",
    orderPower      = "Potencia",
    orderCount      = "Cantidad",
    orderSpecial    = "Antes de todo",
    orderWeak       = "Débil",
    orderStrong     = "Fuerte",
    orderFew        = "Poca",
    orderMany       = "Mucha",
    firstConjured   = "Conjurado",
    firstHealthstone = "Piedra de salud",
    setCommands     = "Comandos disponibles",
    cmdToggle       = "abre o cierra la ventana para elegir el bufo \"bien alimentado\".",
    cmdUpdateLabel  = "/easyfood update  o  /easyfood maj",
    cmdUpdate       = "vuelve a leer tus bolsas, reescribe todas las macros y muestra lo encontrado (diagnóstico).",
    cmdDump         = "muestra el texto completo de las descripciones de la comida con bufo y de los objetos cuya salud o maná no se pudo leer (para avisar de un problema).",
    cmdMinimapLabel = "Botón del minimapa",
    cmdMinimap      = "clic izquierdo: ventana de elección; clic derecho: esta página; arrastrar: moverlo.",

    diagMacros      = "macros compartidas %s, macros de personaje %s",
    diagNoScan      = "todavía no se han leído las bolsas (¿en combate?).",
    diagIncomplete  = "el juego aún no ha cargado algunos objetos: nuevo intento en 1 s.",
    diagBuff        = "bufo elegido: %s; comida en las bolsas: %s",
    none            = "ninguna",
    noBuff          = "ninguno",
    diagFood        = "  comida: %s",
    diagDrink       = "  bebidas: %s",
    diagMana        = "  pociones de maná: %s",
    diagHeal        = "  pociones de curación: %s",
    diagBand        = "  vendas: %s",
    diagMacroOk     = "  macro %s: en la pestaña general",
    diagMacroMissing = "  macro %s: FALTA",
    diagSilent      = "  problema ignorado: %s",
    diagSpellOn     = "  comprobación por el hechizo del objeto: activa",
    diagSpellOff    = "  comprobación por el hechizo del objeto: no disponible en esta versión del juego",
    diagHidden      = "  comida con bufo detectada (%s): %s",
    diagTooHigh     = "  nivel demasiado alto para ti, ignorado: %s (nivel %d)",
    dumpItem        = "dump: %s",
    dumpNothing     = "dump: nada que mostrar (ninguna comida con bufo, todos los valores leídos).",
    notReady        = "todavía no está listo, inténtalo de nuevo en unos segundos.",

    gameUpdated     = "el juego se ha actualizado (%s -> %s, interfaz %s).",
    gameUpdatedHelp = "Si las macros dejan de funcionar: 1) en EasyFood.toc, pon '## Interface: %s'; 2) en Locales\\es.lua, revisa la tabla TXT (textos buscados en las descripciones). /easyfood dump ayuda a ver el texto.",
  },
})
