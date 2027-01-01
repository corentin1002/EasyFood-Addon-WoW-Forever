-- EasyFood : russe (ruRU).
-- Textes des infobulles relevés sur les données WoW Forever de Wowhead (13/12/2026), pas encore vérifiés en jeu :
-- si quelque chose n'est pas reconnu, /easyfood dump montre le vrai texte.
--   nourriture "Восполняет 665 ед. здоровья за 24 сек. Действие прерывается, если встать с места."
--   boisson    "Восполняет 546 ед. маны за 21 сек. Действие эффекта прерывается, если персонаж встает с места."
--   potion     "Восполнение 88 в 113 ед. здоровья."     pierre de soins "Мгновенное восполнение 150 ед. здоровья."
--   bandage    "Восполнение 84 ед. здоровья в течение 6 сек."
--   bien nourri "По истечении 10 секунд персонаж насыщается, и его выносливость повышается на 5 на 15 мин.
--               Кроме того, количество опыта, получаемого за убийство противников, увеличивается на 5%."
-- Connu : les rations des champs de bataille (vie + mana) disent "Действие эффекта прерывается" comme les
-- boissons : elles vont dans la macro Boisson (Nourriture dans les autres langues).
-- ATTENTION : string.lower du jeu ne met pas les lettres cyrilliques en minuscules. Les mots cherchés sont donc
-- écrits comme dans l'infobulle (majuscule en début de phrase : on donne alors les deux formes).
local _, ns = ...

ns.RegisterLocale("ru", {
  clients = { "ruRU" },

  -- 16 octets maximum par nom : une lettre cyrillique en fait 2
  MACRO = {
    buff    = "EasyFood",
    food    = "Еда",
    drink   = "Питьё",
    foodDrink = "Ем и пью",
    mana    = "Мана",
    heal    = "Лечение",
    bandage = "Бинты",
  },

  TXT = {
    use         = "Использование:",
    atLeastFull = { "По истечении", "по истечении" },
    atLeast     = "истечении",
    wellFed     = "насыщается",
    experience  = "опыта",
    eat         = { "Действие прерывается", "действие прерывается" },
    drink       = { "Действие эффекта прерывается", "действие эффекта прерывается" },
    conjured    = { "Сотворенн", "сотворенн" },
    pet         = "питом",                       -- non vérifié
    alcohol     = { "алкогол", "опьянени" },
    recipe      = { "^Рецепт", "^рецепт", "^Формула", "^формула" },
    bandage     = { "бинт", "Бинт" },
    potion      = { "зелье", "Зелье" },
    healthstone = { "камень здоровья", "Камень здоровья" },
    level       = "ур.",
    required    = { "Требуется", "требуется" },
    sellPrice   = "Цена продажи",
    buffLine    = { "насыщается", "опыта", "овышает", "увеличивается" },

    decimal    = ",",
    replace    = {},
    range      = "{N} в {N} ед%. {W}",            -- "Восполнение 88 в 113 ед. здоровья."
    single     = "{N} ед%. {W}",
    mention    = { "ед. {W}", " и {W}" },         -- " и маны" : "1440 в 1760 ед. здоровья и маны" (vie ET mana)
    words      = { life = { "здоровья" }, mana = { "маны" }, bandage = { "здоровья" } },

    -- La caractéristique vient AVANT la valeur : tout est dans bonusAfter (1re capture : caractéristique)
    --   "и его выносливость повышается на 5 на 15 мин."   "и его выносливость и дух повышаются на 12"
    --   "и его урон от заклинаний увеличивается на 22"     "Также повышает выносливость на 10 на 10 мин."
    bonus      = {},
    bonusAfter = { "его ([^,%.]-) повышается на (%d+%%?)",
                   "его ([^,%.]-) повышаются на (%d+%%?)",
                   "его ([^,%.]-) увеличивается на (%d+%%?)",
                   "овышает ([^,%.]-) на (%d+%%?)" },
    articles   = {},
    duration   = "на (%d+ мин)",
    xp         = "опыта.-(%d+) ?%%",
    xpFormat   = "+%s%% опыта",
    intro      = { "насыщается, и ", "насыщается и " },
    cooldown   = "%s*%(%d+ Мин Восстановление%)",
  },

  L = {
    errorFmt        = "ошибка (%s): %s",
    listSep         = ": ",
    apiChanged      = "функции сумок изменились в этой версии игры (%s, интерфейс %s). Исправление в Core.lua: строки 'ns.NumSlots' и 'ns.ItemLink'.",

    missingBase     = "у тебя нет еды для выбранного баффа",
    changeBuff      = ". (/easyfood, чтобы сменить бафф)",
    reminder        = "НАПОМИНАНИЕ: ",
    bankLeft        = " В банке осталось: %d.",
    levelNeeded     = " У тебя есть %s, но нужен уровень %d.",
    noBuffChosen    = "бафф не выбран: /easyfood (или кнопка у миникарты), чтобы выбрать.",
    textChanged     = "(Если еда всё же есть в сумках: версия игры %s, интерфейс %s. Возможно, изменился текст подсказки.)",

    editFailed      = "не удалось изменить макрос \"%s\" (%s).",
    created         = "макрос \"%s\" создан на общей вкладке.",
    createFailed    = "не удалось создать макрос \"%s\" (%s). Возможно, макросов слишком много: удали один, затем /reload.",
    macroTaken      = "макрос \"%s\" уже существовал с другим содержимым: теперь его использует EasyFood. Старое содержимое (скопируй его в макрос с другим именем, если хочешь сохранить):",
    -- sans apostrophe : ces textes vont dans une macro /run print('...')
    emptyFood       = "В сумках больше нет еды.",
    emptyDrink      = "В сумках больше нет питья.",
    emptyFoodDrink  = "В сумках больше нет ни еды, ни питья.",
    emptyMana       = "В сумках больше нет зелий маны.",
    emptyHeal       = "В сумках больше нет лечебных зелий.",
    emptyBandage    = "В сумках больше нет бинтов.",

    tipNoBuff       = "Бафф не выбран: /easyfood или кнопка у миникарты",
    duration        = "Длительность: %s",
    nothingInBags   = "В сумках ничего нет",
    loading         = "Предметы ещё загружаются…",
    life            = "здоровья",
    mana            = "маны",

    uiTitle         = "EasyFood: выбери бафф",
    uiHint          = "Только одна отметка. Макрос \"%s\" будет использовать еду для этого баффа.",
    uiMissing       = "|cffff5555У тебя нет еды для выбранного баффа.|r Выбери другой (применяется сразу после отметки).",
    uiEmpty         = "Еда с баффом пока не встречалась. Положи её в сумки и открой это окно снова.",
    uiCounts        = "Сумки: %d   Банк: %d",
    uiNone          = "Нет ни в сумках, ни в банке",
    uiScroll        = "Баффы %d–%d из %d",
    uiOk            = "OK",

    mmLeft          = "Левый клик: выбрать еду",
    mmRight         = "Правый клик: настройки",
    mmDrag          = "Перетаскивание: переместить кнопку",

    setDesc         = "Поддерживает макросы %s в актуальном состоянии (общая вкладка макросов). Перетащи их на панель команд один раз.",
    setChoose       = "Выбрать еду с баффом",
    setMinimap      = "Показывать кнопку у миникарты",
    setAutoOpen     = "Открывать окно выбора, когда нет еды для баффа (иначе только сообщение в чате)",
    setRefresh      = "Обновить макросы",
    setOrder        = "Порядок использования",
    setOrderHint    = "Сначала решает выбранный приоритет, второй — при равенстве. %s: как у %s и %s.",
    orderFirst      = "Приоритет",
    orderPower      = "Сила",
    orderCount      = "Кол-во",
    orderSpecial    = "Прежде всего",
    orderWeak       = "Слабые",
    orderStrong     = "Сильные",
    orderFew        = "Мало",
    orderMany       = "Много",
    firstConjured   = "Сотворённое",
    firstHealthstone = "Камень здоровья",
    setCommands     = "Доступные команды",
    cmdToggle       = "открывает или закрывает окно выбора баффа сытости.",
    cmdUpdateLabel  = "/easyfood update  или  /easyfood maj",
    cmdUpdate       = "заново просматривает сумки, перезаписывает все макросы и показывает, что найдено (диагностика).",
    cmdDump         = "выводит полный текст подсказки еды с баффом и предметов, у которых не удалось прочитать здоровье или ману (чтобы сообщить о проблеме).",
    cmdMinimapLabel = "Кнопка у миникарты",
    cmdMinimap      = "левый клик: окно выбора; правый клик: эта страница; перетаскивание: переместить.",

    diagMacros      = "общие макросы: %s, макросы персонажа: %s",
    diagNoScan      = "сумки ещё не просмотрены (идёт бой?).",
    diagIncomplete  = "некоторые предметы ещё не загружены игрой: повтор через 1 с.",
    diagBuff        = "выбранный бафф: %s; еда в сумках: %s",
    none            = "нет",
    noBuff          = "нет",
    diagFood        = "  еда: %s",
    diagDrink       = "  питьё: %s",
    diagMana        = "  зелья маны: %s",
    diagHeal        = "  лечебные зелья: %s",
    diagBand        = "  бинты: %s",
    diagMacroOk     = "  макрос %s: на общей вкладке",
    diagMacroMissing = "  макрос %s: ОТСУТСТВУЕТ",
    diagSilent      = "  пропущенная ошибка: %s",
    diagSpellOn     = "  проверка по заклинанию предмета: включена",
    diagSpellOff    = "  проверка по заклинанию предмета: недоступна в этой версии игры",
    diagHidden      = "  еда с баффом исправлена (%s): %s",
    diagTooHigh     = "  слишком высокий уровень, пропущено: %s (уровень %d)",
    dumpItem        = "dump: %s",
    dumpNothing     = "dump: нечего показать (нет еды с баффом, все значения прочитаны).",
    notReady        = "ещё не готово, попробуй через несколько секунд.",

    gameUpdated     = "игра обновилась (%s -> %s, интерфейс %s).",
    gameUpdatedHelp = "Если макросы перестали работать: 1) в EasyFood.toc укажи '## Interface: %s'; 2) в своём файле Locales проверь таблицу TXT (текст, который ищется в подсказках). /easyfood dump помогает увидеть текст.",
  },
})
