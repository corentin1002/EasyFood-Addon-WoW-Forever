-- EasyFood : réglages. Les noms des macros et les textes (selon la langue du jeu) sont dans Locales\*.lua.
local _, ns = ...

-- Toutes les langues sont chargées (voir EasyFood.toc) : on choisit celle du client
ns.SelectLocale()

-- Ordre des macros (diagnostic, paramètres, nettoyage)
ns.MACRO_ORDER = { ns.MACRO.buff, ns.MACRO.food, ns.MACRO.drink, ns.MACRO.foodDrink, ns.MACRO.mana,
  ns.MACRO.heal, ns.MACRO.bandage }

-- Icônes des macros. Les potions prennent l'icône de la potion utilisée ; celles-ci servent quand il n'y en a plus.
ns.ICON = {
  buff     = 133943, -- inv_misc_food_01
  food     = 133979, -- inv_misc_food_23
  drink    = 132789, -- inv_drink_02
  foodDrink = "INV_Misc_Food_15", -- macro "Mange et boit" (choix de l'auteur d'origine)
  bandage  = 135966, -- spell_holy_sealofsacrifice (Premiers soins)
  mana     = "INV_Potion_76",
  heal     = "INV_Potion_54",
  question = 134400, -- si le jeu refuse une icône
  noBuff   = "Interface\\Buttons\\UI-GroupLoot-Pass-Up", -- ligne "Aucun buff" de la fenêtre de choix
}

-- Délais (secondes)
ns.DELAY = {
  login            = 3,   -- première mise à jour après la connexion
  update           = 0.2, -- regroupe les "sacs changés" qui arrivent en rafale
  retry            = 1,   -- nouvel essai quand des objets ne sont pas encore chargés
  loadTimeout      = 20,  -- au-delà, on met à jour avec ce qu'on a
  reminderInterval = 60,  -- rappel "il te manque la nourriture" : toutes les minutes...
  reminderRepeats  = 5,   -- ...pendant 5 minutes
  recheck          = { 10, 30 }, -- relectures de contrôle après la 1re mise à jour de la session
}

-- Ligne "Utiliser :" suivie d'au moins ce nombre d'octets de texte = effet de l'objet chargé
ns.MIN_EFFECT_LEN = 6

-- "Déjà en train de manger / boire" (voir ns.ReadMeal dans Buffs.lua). Le jeu donne le nom de ces deux sorts dans la
-- langue du client : c'est aussi le nom du buff affiché pendant qu'on mange ou qu'on boit.
ns.MEAL = {
  eatSpell   = 433, -- "Nourriture"
  drinkSpell = 430, -- "Boisson"
  maxLength  = 60,  -- secondes : un buff plus long n'est pas un repas en cours (ex. "bien nourri", 15 min)
  maxBuffs   = 40,
}

-- Buff choisi tout seul au premier lancement : celui qui donne ce pourcentage d'expérience
ns.DEFAULT_XP_PERCENT = 5

-- Corps provisoire d'une macro pendant un renommage (une macro ne peut pas être vide)
ns.MACRO_PLACEHOLDER = "/run print('EasyFood')"

-- Versions des données : format de la sauvegarde, et nettoyage des anciennes macros (fait une seule fois)
ns.DB_FORMAT = 4 -- 4 : clés des buffs "Augmente aussi votre ... de N" recalculées (voir DB.lua)
ns.MACRO_MIGRATION = 2 -- 2 : renommage de la macro "BienNourri" (ancien nom de l'addon)

-- Sacs
ns.MAX_ACCOUNT     = MAX_ACCOUNT_MACROS or 120
ns.BAGS_LAST       = NUM_BAG_SLOTS or 4

-- Catégories d'objets du jeu (GetItemInfo : 12e et 13e valeurs)
ns.ITEM = { consumable = 0, recipe = 9, potion = 1, foodDrink = 5, bandage = 7 }

-- Ordre d'utilisation, réglable pour chaque type d'objet (page d'options ; sauvegardé dans EasyFoodDB.order).
-- Trois choix par type ; le premier nom de chaque liste est le réglage par défaut. text : son nom dans ns.L.
--   first : le critère qui décide en premier (l'autre départage en cas d'égalité)
--   power : vie ou mana rendus, du plus faible au plus fort ou l'inverse
--   count : quantité dans les sacs, de la plus petite à la plus grande ou l'inverse
ns.ORDER_CHOICES = {
  { field = "first", text = "orderFirst", width = 72,
    { value = "power", text = "orderPower" }, { value = "count", text = "orderCount" } },
  { field = "power", text = "orderPower", width = 58,
    { value = "weak", text = "orderWeak" }, { value = "strong", text = "orderStrong" } },
  { field = "count", text = "orderCount", width = 58,
    { value = "few", text = "orderFew" }, { value = "many", text = "orderMany" } },
}
-- Types réglables (kind : voir ns.ClassifyItem). special : objets qui peuvent passer avant tous les autres
-- (case à cocher, cochée par défaut) ; specialText : son texte dans ns.L
ns.ORDER_TYPES = {
  { kind = "food",  macro = ns.MACRO.food,    special = "conjured",    specialText = "firstConjured" },
  { kind = "drink", macro = ns.MACRO.drink,   special = "conjured",    specialText = "firstConjured" },
  { kind = "mana",  macro = ns.MACRO.mana },
  { kind = "heal",  macro = ns.MACRO.heal,    special = "healthstone", specialText = "firstHealthstone" },
  { kind = "band",  macro = ns.MACRO.bandage },
}

-- Fenêtre de choix
ns.UI = {
  minWidth  = 400, -- la fenêtre s'élargit selon le texte le plus long, à partir de cette largeur...
  maxWidth  = 720, -- ...jusqu'à celle-ci ; au-delà, le texte est coupé
  maxScreen = 0.9, -- et jamais plus que cette part de la largeur de l'écran
  textGap   = 16,  -- entre le bonus et l'expérience
  padding   = 20,
  top       = 76,  -- place du titre et de l'explication
  rows      = 8,   -- lignes visibles au maximum (au-delà : défilement)
  rowHeight = 42,
  iconSize  = 32,
  checkWidth = 34, -- place de la coche, à droite de la ligne
  textY     = 6,   -- marge au-dessus du bonus et sous les détails
  barWidth  = 20,
}
