-- EasyFood : français (langue de référence, vérifiée en jeu sur WoW Forever, et sur les données Forever de
-- Wowhead le 30/11/2026). Exemples de textes du jeu :
--   nourriture "Rend 531 points de vie en 24 sec. Vous devez rester assis pendant que vous mangez."
--   boisson    "Rend 151 points de mana en 18 sec. Vous devez rester en position assise pendant que vous buvez."
--   potion     "Rend 70 à 90 points de vie."   pierre de soins "Rend instantanément 120 points de vie."
--   bandage    "Rend 66 points de vie en 6 sec."
--   bien nourri "Si vous passez au moins 10 s à manger, vous obtiendrez l’effet Bien nourri et bénéficierez d’un
--               bonus de 5 à l’Endurance pendant 15 min. L’expérience que vous gagnez en éliminant des
--               adversaires est également augmentée de 5 %."
local _, ns = ...

ns.RegisterLocale("fr", {
  clients = { "frFR" },

  MACRO = {
    buff    = "EasyFood",
    food    = "Nourriture",
    drink   = "Boisson",
    foodDrink = "Mange et boit",
    mana    = "Potion de mana",
    heal    = "Potion de soins",
    bandage = "Bandage",
  },

  TXT = {
    use         = "utiliser",                 -- début de la ligne d'effet "Utiliser : ..."
    atLeastFull = "si vous passez au moins",
    atLeast     = "passez au moins",
    wellFed     = "bien nourri",
    experience  = "expérience",
    eat         = "mang",                     -- manger, "pendant que vous mangez"
    drink       = { "boire", "buv" },         -- boire, "pendant que vous buvez"
    conjured    = "invoqu",
    pet         = "familier",
    alcohol     = { "alcool", "ivresse", " ivre", "soûl", "saoul", "éméché" },
    recipe      = { "^recette", "^formule" }, -- début du nom de l'objet
    bandage     = "bandage",
    potion      = "potion",
    healthstone = "pierre de soins",          -- pierre de soins du démoniste (nom de l'objet)
    level       = "niveau",
    required    = "requis",
    sellPrice   = "prix de vente",
    buffLine    = { "adversaires", "bien nourri", "augment", "gagn" }, -- lignes qui décrivent le buff

    -- Valeurs. {N} = un nombre (point ou virgule acceptés, voir Locale.lua), {W} = un mot de "words".
    -- Chaque réglage peut être un texte ou une liste de textes (plusieurs formulations).
    decimal    = ",",                         -- affichage des nombres dans nos infobulles
    replace    = { { "pts%.?", "points" } },  -- abréviations remplacées avant la lecture
    range      = "{N} à {N} points de {W}",
    single     = "{N} points de {W}",
    mention    = "points de {W}",             -- recherche simple : l'objet parle de vie / de mana
    mentionAlt = "pts%.? de {W}",             -- motif (facultatif)
    words      = { life = { "vie" }, mana = { "mana" }, bandage = { "vie" } },

    -- Résumé du buff : "bonus de 5 à l'Endurance pendant 15 min. L'expérience ... augmentée de 5 %."
    -- 1re capture : valeur, 2e : caractéristique. La 1re formulation doit rester en premier (clés sauvegardées).
    bonus      = { "[Bb]onus de (%d+) à (.-) pendant",
                   "[Bb]onus de (%d+) aux (.-) pendant",      -- "bonus de 22 aux dégâts des sorts"
                   "[Bb]onus de (%d+ %%) aux (.-) pendant",   -- "bonus de 1 % aux chances de coup critique"
                   "[Bb]onus de (%d+ %%) à (.-) pendant" },   -- "bonus de 15 % à la vitesse de déplacement"
    -- caractéristique AVANT la valeur (1re capture : caractéristique, 2e : valeur), essayé si "bonus" ne trouve rien
    bonusAfter = "[Aa]ugmente %S+ votre (.-) de (%d+) pendant", -- "Augmente aussi votre Endurance de 10 pendant 10 min."
    articles   = { "^l'", "^la ", "^le ", "^les " },
    duration   = "pendant (%d+ min)",
    xp         = "expérience.-(%d+) ?%%",
    xpFormat   = "+%s %% d'expérience",
    intro      = "bénéficierez d'une? ",       -- texte inconnu : on garde ce qui suit
    cooldown   = "%s*%(%d+ s de recharge%.?%)",
  },

  L = {
    errorFmt        = "erreur (%s) : %s",
    listSep         = " : ",                  -- entre un titre et sa liste ("... : Bisque")
    apiChanged      = "les commandes des sacs ont changé dans cette version du jeu (%s, interface %s). À modifier dans Core.lua : les lignes 'ns.NumSlots' et 'ns.ItemLink'.",

    missingBase     = "il te manque la nourriture du buff choisi",
    changeBuff      = ". (/easyfood pour changer de buff)",
    reminder        = "RAPPEL : ",
    bankLeft        = " Il t'en reste %d en banque.",
    levelNeeded     = " Tu as « %s », mais il faut être niveau %d.",
    noBuffChosen    = "aucun buff choisi : /easyfood (ou bouton de la minimap) pour le choisir.",
    textChanged     = "(Si tu as pourtant la nourriture dans tes sacs : version du jeu %s, interface %s. Le texte de l'infobulle a peut-être changé.)",

    editFailed      = "impossible de modifier la macro « %s » (%s).",
    created         = "macro « %s » créée dans l'onglet général.",
    createFailed    = "impossible de créer la macro « %s » (%s). Tu as peut-être trop de macros : supprime-en une, puis /reload.",
    macroTaken      = "la macro « %s » existait déjà avec un autre contenu : EasyFood l'utilise maintenant. Ancien contenu (à recopier dans une macro d'un autre nom si tu veux le garder) :",
    -- sans apostrophe : ces textes vont dans une macro /run print('...')
    emptyFood       = "Plus de nourriture dans tes sacs.",
    emptyDrink      = "Plus de boisson dans tes sacs.",
    emptyFoodDrink  = "Plus de nourriture ni de boisson dans tes sacs.",
    emptyMana       = "Plus de potion de mana dans tes sacs.",
    emptyHeal       = "Plus de potion de soins dans tes sacs.",
    emptyBandage    = "Plus de bandage dans tes sacs.",

    tipNoBuff       = "Aucun buff choisi : /easyfood ou bouton de la minimap",
    duration        = "Durée : %s",
    nothingInBags   = "Rien dans tes sacs",
    loading         = "Chargement des objets en cours…",
    life            = "vie",
    mana            = "mana",

    uiTitle         = "EasyFood : choisis ton buff",
    uiHint          = "Une seule coche. La macro \"%s\" utilisera la nourriture de ce buff.",
    uiMissing       = "|cffff5555Il te manque la nourriture du buff choisi.|r Choisis-en un autre (appliqué dès que tu coches).",
    uiEmpty         = "Aucune nourriture à buff vue pour l'instant. Mets-en dans tes sacs et rouvre cette fenêtre.",
    uiCounts        = "Sacs : %d   Banque : %d",
    uiNone          = "Aucun dans tes sacs ni en banque",
    uiScroll        = "Buffs %d à %d sur %d",
    uiOk            = "Valider",

    mmLeft          = "Clic gauche : choisir la nourriture",
    mmRight         = "Clic droit : paramètres",
    mmDrag          = "Glisser : déplacer le bouton",

    setDesc         = "Garde à jour les macros %s (onglet général des macros). Glisse-les une fois sur ta barre d'action.",
    setChoose       = "Choisir la nourriture à buff",
    setMinimap      = "Afficher le bouton sur la minimap",
    setAutoOpen     = "Ouvrir la fenêtre de choix quand il manque la nourriture du buff (sinon, seulement le message)",
    setRefresh      = "Mettre à jour les macros",
    setOrder        = "Ordre d'utilisation",
    setOrderHint    = "La priorité choisie décide en premier ; l'autre sert à départager en cas d'égalité. %s suit %s et %s.",
    orderFirst      = "Priorité",
    orderPower      = "Puissance",
    orderCount      = "Quantité",
    orderSpecial    = "Avant tout",
    orderWeak       = "Faible",
    orderStrong     = "Forte",
    orderFew        = "Petite",
    orderMany       = "Grande",
    firstConjured   = "Invoqué",
    firstHealthstone = "Pierre de soins",
    setCommands     = "Commandes disponibles",
    cmdToggle       = "ouvre ou ferme la fenêtre de choix du buff \"bien nourri\".",
    cmdUpdateLabel  = "/easyfood maj  ou  /easyfood update",
    cmdUpdate       = "relit tes sacs, réécrit toutes les macros et affiche ce qui a été trouvé (diagnostic).",
    cmdDump         = "affiche le texte complet des infobulles de la nourriture à buff, et des objets dont la vie ou le mana ne sont pas lus (pour signaler un problème).",
    cmdMinimapLabel = "Bouton de la minimap",
    cmdMinimap      = "clic gauche : fenêtre de choix ; clic droit : cette page ; glisser : le déplacer.",

    diagMacros      = "macros partagées %s, macros de personnage %s",
    diagNoScan      = "pas encore de scan des sacs (en combat ?).",
    diagIncomplete  = "des objets ne sont pas encore chargés par le jeu : nouvel essai dans 1 s.",
    diagBuff        = "buff choisi : %s ; nourriture dans les sacs : %s",
    none            = "aucune",
    noBuff          = "aucun",
    diagFood        = "  nourritures : %s",
    diagDrink       = "  boissons : %s",
    diagMana        = "  potions de mana : %s",
    diagHeal        = "  potions de soins : %s",
    diagBand        = "  bandages : %s",
    diagMacroOk     = "  macro %s : dans l'onglet général",
    diagMacroMissing = "  macro %s : ABSENTE",
    diagSilent      = "  souci ignoré : %s",
    diagSpellOn     = "  vérification par le sort de l'objet : active",
    diagSpellOff    = "  vérification par le sort de l'objet : indisponible dans cette version du jeu",
    diagHidden      = "  nourriture à buff rattrapée (%s) : %s",
    diagTooHigh     = "  niveau trop haut pour toi, ignoré : %s (niveau %d)",
    dumpItem        = "dump : %s",
    dumpNothing     = "dump : rien à afficher (aucune nourriture à buff, toutes les valeurs sont lues).",
    notReady        = "pas encore prêt, réessaie dans quelques secondes.",

    gameUpdated     = "le jeu a été mis à jour (%s -> %s, interface %s).",
    gameUpdatedHelp = "Si les macros ne marchent plus : 1) dans EasyFood.toc, mets '## Interface: %s' ; 2) dans Locales\\fr.lua, vérifie la table TXT (textes cherchés dans les infobulles). /easyfood dump aide à voir le texte.",
  },
})
