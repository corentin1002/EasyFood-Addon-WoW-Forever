-- EasyFood : English (default language, also used for clients with no translation).
-- Tooltip texts checked against WoW Forever data (Wowhead "forever" database, 30/11/2026), not yet in game:
-- if something is not detected, /easyfood dump shows the real tooltip text.
--   food    "Restores 531 health over 24 sec.  Must remain seated while eating."
--   drink   "Restores 151 mana over 18 sec.  Must remain seated while drinking."
--   potion  "Restores 70 to 90 health."        healthstone "Instantly restores 120 life."
--   bandage "Heals 66 damage over 6 sec."
--   well fed "If you spend at least 10 sec eating, you will become well fed and gain 5 Stamina for 15 min.
--            Additionally, experience gained from kills is increased by 5%."
-- Template to add a language: copy this file, see Locale.lua.
local _, ns = ...

ns.RegisterLocale("en", {
  clients = { "enUS", "enGB" },

  MACRO = {
    buff    = "EasyFood",
    food    = "Food",
    drink   = "Drink",
    foodDrink = "Eat & Drink",
    mana    = "Mana Potion",
    heal    = "Healing Potion",
    bandage = "Bandage",
  },

  TXT = {
    use         = "use:",                     -- start of the effect line "Use: ..."
    atLeastFull = "if you spend at least",
    atLeast     = "spend at least",
    wellFed     = "well fed",
    experience  = "experience",
    -- never "eat" alone: it is also in "greater" (Greater Healing Potion) and "seated"
    eat         = "while eating",
    drink       = { "while drinking" },
    conjured    = "conjured",
    pet         = "your pet",
    alcohol     = { "alcohol", "drunk", "tipsy" },
    recipe      = { "^recipe", "^formula" },  -- start of the item name
    bandage     = "bandage",
    potion      = "potion",
    healthstone = "healthstone",              -- warlock healthstone (item name)
    level       = "level",
    required    = "requires",
    sellPrice   = "sell price",
    buffLine    = { "enem", "well fed", "increase", "gain", "experience" }, -- lines describing the buff

    -- Values. {N} = a number (dot or comma accepted, see Locale.lua), {W} = a word from "words".
    -- Each entry can be one text or a list of texts (several wordings).
    decimal    = ".",                         -- how numbers are displayed in our tooltips
    replace    = {},                          -- abbreviations replaced before reading values
    range      = "{N} to {N} {W}",
    single     = "{N} {W}",
    mention    = "{W}",                       -- plain search: the item talks about health / mana
    -- healthstones say "life", bandages say "damage"
    words      = { life = { "health", "life" }, mana = { "mana" }, bandage = { "damage", "health" } },

    -- Buff summary: "... become well fed and gain 12 Stamina and Spirit for 15 min."
    -- also "gain 1% Critical Strike chance for 15 min"
    bonus      = "[Gg]ain (%d+%%?) (.-) for", -- 1st capture: value, 2nd: stat
    bonusAfter = "[Ii]ncreases your (.-) by (%d+%%?) for", -- stat first: "Also increases your Strength by 10 for 10 min."
    articles   = {},
    duration   = "for (%d+ min)",
    xp         = "experience.-(%d+) ?%%",
    xpFormat   = "+%s%% experience",
    intro      = "well fed and ",             -- unknown text: keep what follows
    cooldown   = "%s*%(%d+ sec cooldown%)",
  },

  L = {
    errorFmt        = "error (%s): %s",
    listSep         = ": ",                   -- between a title and its list
    apiChanged      = "the bag functions changed in this game version (%s, interface %s). Fix in Core.lua: the 'ns.NumSlots' and 'ns.ItemLink' lines.",

    missingBase     = "you are missing the food for the chosen buff",
    changeBuff      = ". (/easyfood to change buff)",
    reminder        = "REMINDER: ",
    bankLeft        = " You have %d left in the bank.",
    levelNeeded     = " You have %s, but it requires level %d.",
    noBuffChosen    = "no buff chosen: /easyfood (or the minimap button) to choose one.",
    textChanged     = "(If the food is in your bags anyway: game version %s, interface %s. The tooltip text may have changed.)",

    editFailed      = "could not edit macro \"%s\" (%s).",
    created         = "macro \"%s\" created in the general tab.",
    createFailed    = "could not create macro \"%s\" (%s). You may have too many macros: delete one, then /reload.",
    macroTaken      = "macro \"%s\" already existed with different content: EasyFood now uses it. Old content (copy it into a macro with another name if you want to keep it):",
    -- no apostrophe: these texts go into a /run print('...') macro
    emptyFood       = "No more food in your bags.",
    emptyDrink      = "No more drinks in your bags.",
    emptyFoodDrink  = "No more food or drinks in your bags.",
    emptyMana       = "No more mana potions in your bags.",
    emptyHeal       = "No more healing potions in your bags.",
    emptyBandage    = "No more bandages in your bags.",

    tipNoBuff       = "No buff chosen: /easyfood or the minimap button",
    duration        = "Duration: %s",
    nothingInBags   = "Nothing in your bags",
    loading         = "Items still loading…",
    life            = "health",
    mana            = "mana",

    uiTitle         = "EasyFood: choose your buff",
    uiHint          = "One check only. The \"%s\" macro will use the food for this buff.",
    uiMissing       = "|cffff5555You are missing the food for the chosen buff.|r Pick another one (applied as soon as you check it).",
    uiEmpty         = "No buff food seen yet. Put some in your bags and reopen this window.",
    uiCounts        = "Bags: %d   Bank: %d",
    uiNone          = "None in your bags or bank",
    uiScroll        = "Buffs %d to %d of %d",
    uiOk            = "OK",

    mmLeft          = "Left-click: choose the food",
    mmRight         = "Right-click: settings",
    mmDrag          = "Drag: move the button",

    setDesc         = "Keeps the %s macros up to date (general macro tab). Drag them onto your action bar once.",
    setChoose       = "Choose the buff food",
    setMinimap      = "Show the minimap button",
    setAutoOpen     = "Open the choice window when the buff food is missing (otherwise, chat message only)",
    setRefresh      = "Update the macros",
    setOrder        = "Order of use",
    setOrderHint    = "The chosen priority decides first; the other one breaks ties. %s follows %s and %s.",
    orderFirst      = "Priority",
    orderPower      = "Power",
    orderCount      = "Quantity",
    orderSpecial    = "Before all",
    orderWeak       = "Weak",
    orderStrong     = "Strong",
    orderFew        = "Few",
    orderMany       = "Many",
    firstConjured   = "Conjured",
    firstHealthstone = "Healthstone",
    setCommands     = "Available commands",
    cmdToggle       = "opens or closes the \"well fed\" buff window.",
    cmdUpdateLabel  = "/easyfood update  or  /easyfood maj",
    cmdUpdate       = "rescans your bags, rewrites all the macros and shows what was found (diagnostic).",
    cmdDump         = "prints the full tooltip text of buff food, and of items whose health or mana could not be read (to report a problem).",
    cmdMinimapLabel = "Minimap button",
    cmdMinimap      = "left-click: choice window; right-click: this page; drag: move it.",

    diagMacros      = "shared macros %s, character macros %s",
    diagNoScan      = "no bag scan yet (in combat?).",
    diagIncomplete  = "some items are not loaded by the game yet: retrying in 1 s.",
    diagBuff        = "chosen buff: %s; food in bags: %s",
    none            = "none",
    noBuff          = "none",
    diagFood        = "  food: %s",
    diagDrink       = "  drinks: %s",
    diagMana        = "  mana potions: %s",
    diagHeal        = "  healing potions: %s",
    diagBand        = "  bandages: %s",
    diagMacroOk     = "  macro %s: in the general tab",
    diagMacroMissing = "  macro %s: MISSING",
    diagSilent      = "  ignored issue: %s",
    diagSpellOn     = "  item spell check: active",
    diagSpellOff    = "  item spell check: not available in this game version",
    diagHidden      = "  buff food caught (%s): %s",
    diagTooHigh     = "  level too high for you, ignored: %s (level %d)",
    dumpItem        = "dump: %s",
    dumpNothing     = "dump: nothing to show (no buff food, all values read).",
    notReady        = "not ready yet, try again in a few seconds.",

    gameUpdated     = "the game was updated (%s -> %s, interface %s).",
    gameUpdatedHelp = "If the macros stop working: 1) in EasyFood.toc, set '## Interface: %s'; 2) in your Locales file, check the TXT table (text searched in tooltips). /easyfood dump helps to see the text.",
  },
})
