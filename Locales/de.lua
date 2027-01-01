-- EasyFood : Deutsch.
-- Tooltip-Texte aus den WoW-Forever-Daten von Wowhead (30.11.2026), noch NICHT im Spiel geprüft.
-- Falls etwas nicht erkannt wird: /easyfood dump zeigt den echten Text.
--   Essen     "Stellt im Verlauf von 24 Sek. 531 Punkt(e) Gesundheit wieder her. Ihr müsst beim Essen sitzen bleiben."
--   Trinken   "Stellt im Verlauf von 18 Sek. insgesamt 151 Mana wieder her. Ihr müsst beim Trinken sitzen bleiben."
--   Trank     "Stellt 70 bis 90 Punkt(e) Gesundheit wieder her."
--   Gesundheitsstein "Stellt sofort 120 Punkt(e) Leben wieder her."   Verband "Heilt 6 Sek. lang 66 Punkt(e) Schaden."
--   satt      "Wenn Ihr mindestens 10 Sek. mit Essen verbringt, werdet Ihr satt und erhaltet 15 Min. lang 5 Ausdauer.
--             Außerdem wird die durch Siege erhaltene Erfahrung um 5% erhöht."
local _, ns = ...

ns.RegisterLocale("de", {
  clients = { "deDE" },

  MACRO = {
    buff      = "EasyFood",
    food      = "Essen",
    drink     = "Trinken",
    foodDrink = "Essen & Trinken",
    mana      = "Manatrank",
    heal      = "Heiltrank",
    bandage   = "Verband",
  },

  TXT = {
    use         = "benutzen:",
    atLeastFull = "wenn ihr mindestens",
    atLeast     = "mit essen verbringt",
    wellFed     = "werdet ihr satt",
    experience  = "erfahrung",
    eat         = "beim essen",
    drink       = { "beim trinken" },
    conjured    = "herbeigezaubert",
    pet         = { "euer tier", "eures tieres" },   -- nicht geprüft
    alcohol     = { "alkohol" },
    recipe      = { "^rezept" },
    bandage     = "verband",
    potion      = "trank",
    healthstone = "gesundheitsstein",
    level       = "stufe",
    required    = "benötigt",
    sellPrice   = "verkaufspreis",
    buffLine    = { "satt", "erfahrung", "erhaltet", "mindestens" },

    decimal    = ",",
    replace    = {},
    range      = "{N} bis {N} punkt%(e%) {W}",
    single     = { "{N} punkt%(e%) {W}", "{N} {W}" },   -- Trinken: "insgesamt 151 Mana"
    mention    = { "punkt(e) {W}", "{W} wieder her" },
    words      = { life = { "gesundheit", "leben" }, mana = { "mana" }, bandage = { "schaden", "gesundheit" } },

    -- "erhaltet 15 Min. lang 5 Ausdauer." (ältere Form: "2 Punkt(e) Ausdauer und Willenskraft")
    -- auch Prozent: "erhaltet 15 Min. lang 1% kritische Trefferchance"
    bonus      = "[Ee]rhaltet %d+ [Mm]in%. lang (%d+%%?) ([^%.]+)",
    bonusAfter = { "[Ee]rhöht (.-) auch um (%d+%%?)",  -- "Erhöht Stärke auch um 10 Punkt(e) für 10 Min."
                   "[Ee]rhöht außerdem Eure (.-) %d+ [Mm]in%. lang um (%d+%%?)" }, -- "Erhöht außerdem Eure Ausdauer 10 Min. lang um 10."
    articles   = { "^[Pp]unkt%(e%) ", "^[Pp]unkte " },
    duration   = { "(%d+ min)%. lang", "für (%d+ min)" },   -- "für 10 Min." (Sonnenfrucht)
    xp         = "erfahrung.-(%d+) ?%%",
    xpFormat   = "+%s%% Erfahrung",
    intro      = "werdet ihr satt und ",
    cooldown   = "%s*%(%d+ [Mm]in [Aa]bklingzeit%)",
  },

  L = {
    errorFmt        = "Fehler (%s): %s",
    listSep         = ": ",
    apiChanged      = "die Taschen-Funktionen haben sich in dieser Spielversion geändert (%s, Interface %s). In Core.lua anpassen: die Zeilen 'ns.NumSlots' und 'ns.ItemLink'.",

    missingBase     = "dir fehlt das Essen für den gewählten Buff",
    changeBuff      = ". (/easyfood, um den Buff zu wechseln)",
    reminder        = "ERINNERUNG: ",
    bankLeft        = " Du hast noch %d in der Bank.",
    levelNeeded     = " Du hast %s, aber dafür brauchst du Stufe %d.",
    noBuffChosen    = "kein Buff gewählt: /easyfood (oder der Minimap-Knopf), um einen zu wählen.",
    textChanged     = "(Falls das Essen doch in deinen Taschen ist: Spielversion %s, Interface %s. Der Tooltip-Text hat sich vielleicht geändert.)",

    editFailed      = "Makro \"%s\" konnte nicht geändert werden (%s).",
    created         = "Makro \"%s\" im allgemeinen Reiter erstellt.",
    createFailed    = "Makro \"%s\" konnte nicht erstellt werden (%s). Vielleicht hast du zu viele Makros: lösche eins, dann /reload.",
    macroTaken      = "das Makro \"%s\" gab es schon mit anderem Inhalt: EasyFood benutzt es jetzt. Alter Inhalt (in ein Makro mit anderem Namen kopieren, wenn du ihn behalten willst):",
    emptyFood       = "Kein Essen mehr in deinen Taschen.",
    emptyDrink      = "Keine Getränke mehr in deinen Taschen.",
    emptyFoodDrink  = "Weder Essen noch Getränke in deinen Taschen.",
    emptyMana       = "Keine Manatränke mehr in deinen Taschen.",
    emptyHeal       = "Keine Heiltränke mehr in deinen Taschen.",
    emptyBandage    = "Keine Verbände mehr in deinen Taschen.",

    tipNoBuff       = "Kein Buff gewählt: /easyfood oder der Minimap-Knopf",
    duration        = "Dauer: %s",
    nothingInBags   = "Nichts in deinen Taschen",
    loading         = "Gegenstände werden noch geladen…",
    life            = "Gesundheit",
    mana            = "Mana",

    uiTitle         = "EasyFood: wähle deinen Buff",
    uiHint          = "Nur ein Häkchen. Das Makro \"%s\" benutzt das Essen dieses Buffs.",
    uiMissing       = "|cffff5555Dir fehlt das Essen für den gewählten Buff.|r Wähle einen anderen (gilt sofort beim Anhaken).",
    uiEmpty         = "Noch kein Buff-Essen gesehen. Leg welches in deine Taschen und öffne dieses Fenster erneut.",
    uiCounts        = "Taschen: %d   Bank: %d",
    uiNone          = "Keins in Taschen oder Bank",
    uiScroll        = "Buffs %d bis %d von %d",
    uiOk            = "OK",

    mmLeft          = "Linksklick: Essen wählen",
    mmRight         = "Rechtsklick: Einstellungen",
    mmDrag          = "Ziehen: Knopf verschieben",

    setDesc         = "Hält die Makros %s aktuell (allgemeiner Makro-Reiter). Zieh sie einmal auf deine Aktionsleiste.",
    setChoose       = "Buff-Essen wählen",
    setMinimap      = "Knopf an der Minimap anzeigen",
    setAutoOpen     = "Auswahlfenster öffnen, wenn das Buff-Essen fehlt (sonst nur die Chatnachricht)",
    setRefresh      = "Makros aktualisieren",
    setOrder        = "Reihenfolge der Benutzung",
    setOrderHint    = "Die gewählte Priorität entscheidet zuerst, die andere bei Gleichstand. %s folgt %s und %s.",
    orderFirst      = "Priorität",
    orderPower      = "Stärke",
    orderCount      = "Anzahl",
    orderSpecial    = "Vor allem",
    orderWeak       = "Schwach",
    orderStrong     = "Stark",
    orderFew        = "Wenig",
    orderMany       = "Viel",
    firstConjured   = "Herbeigezaubert",
    firstHealthstone = "Gesundheitsstein",
    setCommands     = "Verfügbare Befehle",
    cmdToggle       = "öffnet oder schließt das Fenster zur Wahl des \"satt\"-Buffs.",
    cmdUpdateLabel  = "/easyfood update  oder  /easyfood maj",
    cmdUpdate       = "liest deine Taschen neu, schreibt alle Makros neu und zeigt, was gefunden wurde (Diagnose).",
    cmdDump         = "zeigt den vollständigen Tooltip-Text des Buff-Essens und der Gegenstände, deren Gesundheit oder Mana nicht gelesen werden konnte (um ein Problem zu melden).",
    cmdMinimapLabel = "Minimap-Knopf",
    cmdMinimap      = "Linksklick: Auswahlfenster; Rechtsklick: diese Seite; Ziehen: verschieben.",

    diagMacros      = "Account-Makros %s, Charakter-Makros %s",
    diagNoScan      = "noch kein Scan der Taschen (im Kampf?).",
    diagIncomplete  = "einige Gegenstände sind vom Spiel noch nicht geladen: neuer Versuch in 1 s.",
    diagBuff        = "gewählter Buff: %s; Essen in den Taschen: %s",
    none            = "keins",
    noBuff          = "keiner",
    diagFood        = "  Essen: %s",
    diagDrink       = "  Getränke: %s",
    diagMana        = "  Manatränke: %s",
    diagHeal        = "  Heiltränke: %s",
    diagBand        = "  Verbände: %s",
    diagMacroOk     = "  Makro %s: im allgemeinen Reiter",
    diagMacroMissing = "  Makro %s: FEHLT",
    diagSilent      = "  ignoriertes Problem: %s",
    diagSpellOn     = "  Prüfung über den Gegenstandszauber: aktiv",
    diagSpellOff    = "  Prüfung über den Gegenstandszauber: in dieser Spielversion nicht verfügbar",
    diagHidden      = "  Buff-Essen abgefangen (%s): %s",
    diagTooHigh     = "  Stufe zu hoch für dich, ignoriert: %s (Stufe %d)",
    dumpItem        = "dump: %s",
    dumpNothing     = "dump: nichts anzuzeigen (kein Buff-Essen, alle Werte gelesen).",
    notReady        = "noch nicht bereit, versuche es in ein paar Sekunden erneut.",

    gameUpdated     = "das Spiel wurde aktualisiert (%s -> %s, Interface %s).",
    gameUpdatedHelp = "Falls die Makros nicht mehr funktionieren: 1) in EasyFood.toc '## Interface: %s' eintragen; 2) in Locales\\de.lua die Tabelle TXT prüfen (Texte, die in Tooltips gesucht werden). /easyfood dump hilft, den Text zu sehen.",
  },
})
