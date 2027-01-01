-- EasyFood : lecture des sacs (et de la banque quand elle est ouverte).
local _, ns = ...
local state = ns.state

------------------------------------------------------------
-- Infobulles
------------------------------------------------------------
local scanTip -- infobulle cachée, créée seulement si C_TooltipInfo n'est pas disponible

local function AddLine(lines, t)
  if t and t ~= "" then lines[#lines + 1] = { orig = t, low = t:lower() } end
end

-- Lignes de l'infobulle d'un objet : { {orig=..., low=...}, ... }
-- Versions récentes du jeu : C_TooltipInfo donne le texte directement. Sinon (ou s'il ne renvoie rien),
-- on remplit une infobulle cachée et on lit ses lignes.
local function TooltipLines(bag, slot)
  local lines = {}
  if C_TooltipInfo and C_TooltipInfo.GetBagItem then
    local data = ns.TryGet("C_TooltipInfo.GetBagItem", C_TooltipInfo.GetBagItem, bag, slot)
    if data and data.lines then
      for _, line in ipairs(data.lines) do AddLine(lines, line.leftText) end
      if #lines > 0 then return lines end
    end
  end

  if not scanTip then scanTip = CreateFrame("GameTooltip", "EasyFoodTip", nil, "GameTooltipTemplate") end
  scanTip:SetOwner(UIParent, "ANCHOR_NONE")
  scanTip:ClearLines()
  scanTip:SetBagItem(bag, slot)
  for l = 1, scanTip:NumLines() do
    local fs = _G["EasyFoodTipTextLeft" .. l]
    AddLine(lines, fs and fs:GetText())
  end
  return lines
end
ns.TooltipLines = TooltipLines

-- Chaque objet n'est lu qu'une fois par session, sauf la nourriture et la boisson simples (relues à chaque
-- passage, voir ns.ScanBags). On ne garde l'infobulle que si le jeu connaît déjà l'objet (loaded), sinon elle
-- peut être incomplète juste après la connexion.
local function CachedLines(bag, slot, id, loaded)
  local lines = state.tipCache[id]
  if lines then return lines end
  lines = TooltipLines(bag, slot)
  if loaded and #lines > 1 then state.tipCache[id] = lines end
  return lines
end

-- L'infobulle a-t-elle sa ligne d'effet ("Utiliser : Rend 61,2 points de vie...") avec du texte après ?
-- Pas besoin d'un chiffre : "Utiliser : Une boisson alcoolisée classique." est un effet bien chargé.
local function HasUseEffect(lines)
  for _, l in ipairs(lines) do
    for _, w in ipairs(ns.AsList(ns.TXT.use)) do
      local _, e = l.low:find(w, 1, true)
      if e and #ns.Trim(l.low:sub(e + 1)) >= ns.MIN_EFFECT_LEN then return true end
    end
  end
  return false
end

------------------------------------------------------------
-- Buffs connus (sauvegarde)
------------------------------------------------------------

-- Clé du buff sous lequel cet objet a déjà été vu (sauvegarde), ou nil. La plus longue (la plus complète).
local function KnownBuffKey(id)
  local db, best = EasyFoodDB, nil
  for k, set in pairs(db.ids) do
    if set[id] and db.known[k] and (not best or #k > #best) then best = k end
  end
  return best
end

-- Un objet ne donne qu'un seul buff. Si son infobulle a été lue incomplète une fois, il s'est retrouvé sous
-- deux buffs (doublon dans la fenêtre de choix). On garde la clé la plus complète (la plus longue), on retire
-- l'objet des autres buffs, et un buff qui n'a plus aucun objet est supprimé.
-- Le buff choisi suit l'objet vers sa clé complète. Ex. : plusieurs buffs différents étaient fusionnés sous
-- "+5 % d'expérience | 15 min" (bonus mal lu) ; la macro mangeait le 1er objet dans l'ordre des sacs, et le
-- scan suit le même ordre : le buff choisi passe donc sur la clé de cette même nourriture.
local function MergeBuffKey(id, key, label)
  local db = EasyFoodDB
  local known = KnownBuffKey(id)
  local best = (known and #known > #key) and known or key
  if best ~= key then label = db.known[best] end
  for k, set in pairs(db.ids) do
    if k ~= best and set[id] then
      set[id] = nil
      if db.buff == k then db.buff = best end
      if next(set) == nil then db.ids[k], db.known[k], db.counts[k] = nil, nil, nil end
    end
  end
  return best, label
end

-- Enregistre une nourriture à buff ; renvoie la clé de son buff
local function RegisterBuffFood(id, label)
  local db = EasyFoodDB
  local key
  key, label = MergeBuffKey(id, ns.BuffKeyOf(label), label)
  db.known[key] = label
  db.ids[key] = db.ids[key] or {}
  db.ids[key][id] = true
  return key
end

-- Texte de l'effet de l'objet donné directement par son sort (2e lecture ; elle vient de la même source que
-- l'infobulle, elle peut donc être fausse au même moment), ou nil
local function SpellTextOf(id)
  local _, spellID = ns.GetItemSpell(id)
  if type(spellID) ~= "number" then return nil end
  return ns.GetSpellDescription(spellID)
end
local function UseSpellText(id)
  if not ns.HAS_SPELL_TEXT then return nil end
  local desc = ns.TryGet("UseSpellText", SpellTextOf, id)
  if type(desc) == "string" and desc ~= "" then return desc end
  return nil
end

-- Une nourriture à buff peut être lue comme une nourriture simple : sur WoW Forever, son effet est fait de
-- plusieurs morceaux ("Rend 841 points de vie..." + "Si vous passez au moins 10 s à manger...") que le jeu
-- charge parfois séparément. Si on lit l'infobulle avant l'arrivée du morceau "bien nourri", l'objet aurait
-- été mangé par la macro Nourriture (et aurait remplacé le buff choisi). Deux vérifications :
--   1. le texte du sort de l'objet parle du buff -> on le reclasse en nourriture à buff ;
--   2. l'objet a déjà été vu comme nourriture à buff (sauvegarde) -> on le range sous ce buff.
-- Renvoie l'objet (éventuellement reclassé) et, dans le cas 2, la clé du buff.
local function CheckHiddenBuff(id, lines, info, name, item)
  local desc = UseSpellText(id)
  local low = desc and desc:lower()
  if low and (ns.ContainsAny(low, ns.TXT.atLeast) or ns.ContainsAny(low, ns.TXT.wellFed)) then
    state.tipCache[id] = nil -- infobulle incomplète : relue au prochain passage
    local more = {}
    for i, l in ipairs(lines) do more[i] = l end
    more[#more + 1] = { orig = desc, low = low }
    state.hiddenBuffs[id] = { name = name, why = "spell" } -- visible dans /easyfood maj
    return ns.ClassifyItem(more, info, name), nil
  end
  local key = KnownBuffKey(id)
  if key then
    state.tipCache[id] = nil
    state.hiddenBuffs[id] = { name = name, why = "saved" }
    return nil, key
  end
  return item, nil
end

------------------------------------------------------------
-- Scan
------------------------------------------------------------

-- Ordre d'utilisation d'un type d'objet, d'après le réglage du joueur (EasyFoodDB.order, règles dans Config.lua) :
--   1. si la case est cochée : objets invoqués (nourriture, boisson) ou pierre de soins (potions de soins)
--   2. la puissance puis la quantité, ou l'inverse, chacune dans le sens choisi (par défaut : le moins puissant,
--      puis celui dont on a le moins)
--   3. puis le niveau requis le plus bas, puis le numéro d'objet (pour un ordre toujours identique)
local function SortByChoice(list, orderType)
  local choice = EasyFoodDB.order[orderType.kind]
  local power = { field = "amount", desc = choice.power == "strong" }
  local count = { field = "count", desc = choice.count == "many" }
  local rules = choice.first == "count" and { count, power } or { power, count }
  local special = choice.special and orderType.special
  table.sort(list, function(a, b)
    if special and a[special] ~= b[special] then return a[special] end
    for _, r in ipairs(rules) do
      local x, y = a[r.field], b[r.field]
      if x ~= y then
        if r.desc then return x > y end
        return x < y
      end
    end
    if a.level ~= b.level then return a.level < b.level end
    return a.id < b.id
  end)
end

local function Containers()
  local list = {}
  for b = 0, ns.BAGS_LAST do list[#list + 1] = b end
  if state.bankOpen then
    list[#list + 1] = ns.BANK_MAIN
    for b = ns.BANK_BAGS_FIRST, ns.BANK_BAGS_LAST do list[#list + 1] = b end
  end
  return list
end

-- Lit les sacs (et la banque si elle est ouverte). Met aussi à jour la liste des buffs connus.
function ns.ScanBags()
  local scan = {
    buffLists = {},     -- clé du buff -> nourritures dans les sacs, dans l'ordre des sacs (= ordre d'utilisation)
    food = {}, drink = {}, mana = {}, heal = {}, band = {},
    incomplete = false, -- des objets des sacs ne sont pas encore chargés par le jeu
    missingIds = {},    -- lesquels
    tooHigh = {},       -- numéro d'objet -> { name, level } : consommables des sacs, niveau requis trop haut
  }

  local seen = {}
  for _, bag in ipairs(Containers()) do
    local fromBank = bag == ns.BANK_MAIN or bag > ns.BAGS_LAST
    for slot = 1, (ns.NumSlots(bag) or 0) do
      local link = ns.ItemLink(bag, slot)
      local name = link and link:match("%[(.-)%]")
      local id = link and tonumber(link:match("item:(%d+)"))
      if name and id and not seen[id] then
        seen[id] = true
        local info = { ns.GetInfo(link) }
        local loaded = info[1] ~= nil
        if not loaded and not fromBank then
          scan.incomplete = true
          scan.missingIds[id] = true
        end

        local lines = CachedLines(bag, slot, id, loaded)

        -- Consommable dont l'effet n'est pas encore chargé : l'objet est connu du jeu, mais sa ligne
        -- "Utiliser : ..." manque (ou n'a pas encore de texte), car le jeu charge ce texte à part.
        -- On ne garde pas cette infobulle et on réessaie, pendant DELAY.loadTimeout au plus pour cet objet
        -- (un consommable qui n'a vraiment pas de ligne "Utiliser" ne bloque donc pas les mises à jour suivantes).
        if loaded and not fromBank and info[12] == ns.ITEM.consumable and not HasUseEffect(lines) then
          state.tipCache[id] = nil
          state.firstSeen[id] = state.firstSeen[id] or GetTime()
          if GetTime() - state.firstSeen[id] < ns.DELAY.loadTimeout then scan.incomplete = true end
        end

        local item = ns.ClassifyItem(lines, info, name)
        local key
        if item and (item.kind == "food" or item.kind == "drink") then
          item, key = CheckHiddenBuff(id, lines, info, name, item)
          -- nourriture ou boisson simple : son infobulle n'est pas gardée en mémoire, elle est relue à chaque
          -- passage. Une infobulle lue de travers (buff "bien nourri" absent) est ainsi corrigée au passage
          -- suivant, au lieu de rester fausse toute la session.
          state.tipCache[id] = nil
        end
        if item and item.kind == "buff" then
          -- les nourritures à buff de la banque sont enregistrées (pour les compter), pas utilisées
          key = RegisterBuffFood(id, item.label)
        end
        -- Niveau requis trop haut (eau d'un mage de plus haut niveau...) : l'objet n'est pas utilisable, il ne doit
        -- pas bloquer la macro. Une nourriture à buff reste quand même connue (fenêtre de choix).
        local tooHigh = (item or key) and not fromBank and ns.TooHighLevel(info[5])
        if tooHigh then
          scan.tooHigh[id] = { name = name, level = info[5] }
        elseif key then
          if not fromBank then
            local list = scan.buffLists[key] or {}
            scan.buffLists[key] = list
            list[#list + 1] = { name = name, id = id }
          end
        elseif item and not fromBank then
          item.name, item.id = name, id
          item.count = ns.GetCount(id) or 0 -- quantité dans les sacs (sert au tri)
          local list = scan[item.kind]
          list[#list + 1] = item
        end
      end
    end
  end

  for _, t in ipairs(ns.ORDER_TYPES) do SortByChoice(scan[t.kind], t) end
  return scan
end
