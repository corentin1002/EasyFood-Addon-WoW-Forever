-- EasyFood : buff choisi, rappels.
local _, ns = ...
local state, L = ns.state, ns.L

------------------------------------------------------------
-- Repas en cours
------------------------------------------------------------

-- Lit les buffs du personnage. Un buff illisible (verrouillé par le jeu) est compté dans hidden et ignoré : dans le
-- doute, les macros marchent comme d'habitude.
local function CurrentMeal()
  local MEAL = ns.MEAL
  local eatName, drinkName = ns.SpellName(MEAL.eatSpell), ns.SpellName(MEAL.drinkSpell)
  local meal = { eating = false, buffFood = false, drinking = false, hidden = 0 }
  for i = 1, MEAL.maxBuffs do
    local buff = ns.PlayerBuff(i)
    if not buff then break end
    local name, id, duration = buff.name, buff.spellId, buff.duration
    if ns.IsSecret(name) or ns.IsSecret(id) or ns.IsSecret(duration) then
      meal.hidden = meal.hidden + 1
    elseif name and duration and duration > 0 and duration <= MEAL.maxLength then
      local kind = id and state.mealSpells[id]
      if name == drinkName or kind == "drink" then meal.drinking = true end
      if name == eatName or kind == "food" or kind == "buff" then
        meal.eating = true
        -- nourriture inconnue (ex. la dernière, mangée juste avant un /reload) : traitée comme une nourriture à buff,
        -- pour ne pas en gâcher une deuxième
        if kind ~= "food" then meal.buffFood = true end
      end
    end
  end
  return meal
end

-- Met à jour state.meal ; renvoie vrai si quelque chose a changé
function ns.ReadMeal()
  local old = state.meal
  local meal = ns.TryGet("ReadMeal", CurrentMeal) or {}
  state.meal = meal
  return (old.eating or false) ~= (meal.eating or false) or (old.buffFood or false) ~= (meal.buffFood or false)
    or (old.drinking or false) ~= (meal.drinking or false)
end

-- Appelée par nos macros pendant un repas : message au milieu de l'écran, comme ceux du jeu (pas dans le chat, pour
-- ne pas le remplir)
function ns.Busy()
  if UIErrorsFrame and UIErrorsFrame.AddMessage then
    UIErrorsFrame:AddMessage(L.busy, 1, 0.82, 0)
  else
    ns.Print(L.busy)
  end
end

------------------------------------------------------------
-- Buff choisi
------------------------------------------------------------

-- Pourcentage d'expérience donné par un buff (nombre), ou nil. Le texte est normalisé : en français,
-- "5 %" a une espace insécable que le motif ne reconnaîtrait pas.
local function XpPercent(label)
  local low = ns.TXT.normalize(label):lower()
  if not ns.ContainsAny(low, ns.TXT.experience) then return nil end
  local pct
  for _, p in ipairs(ns.AsList(ns.TXT.xp)) do pct = pct or low:match(p) end
  return tonumber(pct)
end

-- Premier lancement : choisit le buff +5 % d'expérience dont tu as le plus de nourriture
function ns.ChooseDefaultBuff(scan)
  local db = EasyFoodDB
  if db.buffInit then return end
  local bestKey, bestCount
  for key, label in pairs(db.known) do
    local list = scan.buffLists[key]
    if list and XpPercent(label) == ns.DEFAULT_XP_PERCENT then
      local n = 0
      for _, it in ipairs(list) do n = n + (ns.GetCount(it.id) or 0) end
      if not bestKey or n > bestCount or (n == bestCount and key < bestKey) then
        bestKey, bestCount = key, n
      end
    end
  end
  if bestKey then
    db.buff = bestKey
    db.buffInit = true
  end
end

-- Le buff choisi et les nourritures qui le donnent : "+5 Endurance, +5 % d'expérience", "Bisque de tortue..."
local function ChosenDescription()
  local db = EasyFoodDB
  local bonus = table.concat(ns.ShortBonus(db.known[db.buff]), ", ")
  local names = {}
  for id in pairs(db.ids[db.buff] or {}) do
    local n = ns.GetInfo(id)
    if n then names[#names + 1] = n end
  end
  table.sort(names)
  return bonus, table.concat(names, ", ")
end

-- "il te manque la nourriture du buff choisi (+5 Endurance, ...) : Bisque de tortue apaisante"
local function MissingText()
  local bonus, foods = ChosenDescription()
  local text = L.missingBase
  if bonus ~= "" then text = text .. " (" .. bonus .. ")" end
  if foods ~= "" then text = text .. L.listSep .. foods end
  return text .. L.changeBuff
end

-- Nourriture du buff choisi présente dans les sacs, mais de niveau requis trop haut : { name, level }, ou nil
local function TooHighFood()
  local db, scan = EasyFoodDB, state.scan
  for id in pairs(scan and db.ids[db.buff] or {}) do
    if scan.tooHigh[id] then return scan.tooHigh[id] end
  end
  return nil
end

local function ReminderText()
  local text = L.reminder .. MissingText()
  local high = TooHighFood()
  if high then text = text .. string.format(L.levelNeeded, high.name, high.level) end
  return text
end

function ns.StopReminder()
  if state.reminderTicker then
    state.reminderTicker:Cancel()
    state.reminderTicker = nil
  end
end

-- Rappel tout de suite, puis toutes les minutes pendant quelques minutes
function ns.StartReminder()
  ns.StopReminder()
  ns.Print(ReminderText())
  state.reminderTicker = C_Timer.NewTicker(ns.DELAY.reminderInterval,
    function() ns.Print(ReminderText()) end, ns.DELAY.reminderRepeats)
end

-- Appelée par la macro "EasyFood" quand la nourriture du buff choisi n'est pas dans les sacs
function ns.Message()
  if not EasyFoodDB or not EasyFoodDB.buff then
    ns.Print(L.noBuffChosen)
    return
  end
  local high = TooHighFood()
  if high then
    ns.Print(MissingText() .. string.format(L.levelNeeded, high.name, high.level))
    return
  end
  local version, _, interface = ns.InfoVersion()
  ns.Print(MissingText())
  -- le plus souvent il n'y a simplement plus de nourriture : la piste "texte du jeu changé" n'est donnée
  -- qu'une fois par session
  ns.WarnOnce("textChanged", string.format(L.textChanged, version, interface))
end
