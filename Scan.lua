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
    local ok, data = pcall(C_TooltipInfo.GetBagItem, bag, slot)
    if ok and data and data.lines then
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

-- Chaque objet n'est lu qu'une fois par session. On ne garde l'infobulle que si le jeu connaît déjà
-- l'objet (loaded), sinon elle peut être incomplète juste après la connexion.
local function CachedLines(bag, slot, id, loaded)
  local lines = state.tipCache[id]
  if lines then return lines end
  lines = TooltipLines(bag, slot)
  if loaded and #lines > 1 then state.tipCache[id] = lines end
  return lines
end

-- L'infobulle a-t-elle sa ligne d'effet ("Utiliser : Rend 61,2 points de vie...") avec un nombre ?
local function HasUseEffect(lines)
  for _, l in ipairs(lines) do
    if ns.ContainsAny(l.low, ns.TXT.use) and l.low:find("%d") then return true end
  end
  return false
end

------------------------------------------------------------
-- Buffs connus (sauvegarde)
------------------------------------------------------------

-- Un objet ne donne qu'un seul buff. Si son infobulle a été lue incomplète une fois, il s'est retrouvé sous
-- deux buffs (doublon dans la fenêtre de choix). On garde la clé la plus complète (la plus longue), on retire
-- l'objet des autres buffs, et un buff qui n'a plus aucun objet est supprimé.
local function MergeBuffKey(id, key, label)
  local db = EasyFoodDB
  local best = key
  for k, set in pairs(db.ids) do
    if set[id] and db.known[k] and #k > #best then best = k end
  end
  if best ~= key then label = db.known[best] end
  for k, set in pairs(db.ids) do
    if k ~= best and set[id] then
      set[id] = nil
      if next(set) == nil then
        db.ids[k], db.known[k], db.counts[k] = nil, nil, nil
        if db.buff == k then db.buff = best end -- le buff choisi passe sur la bonne version
      end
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

------------------------------------------------------------
-- Scan
------------------------------------------------------------

-- Ordre d'utilisation, à puissance égale : la plus petite quantité d'abord (pour libérer de la place dans les sacs)
--   1. le moins puissant (vie ou mana rendus)
--   2. à puissance égale, celui dont on a le moins
--   3. puis le niveau requis le plus bas, puis le numéro d'objet (pour un ordre toujours identique)
local function ByPower(a, b)
  if a.amount ~= b.amount then return a.amount < b.amount end
  if a.count ~= b.count then return a.count < b.count end
  if a.level ~= b.level then return a.level < b.level end
  return a.id < b.id
end

-- Potions de soins : la pierre de soins du démoniste d'abord, puis même ordre que ByPower
local function ByHealthstoneThenPower(a, b)
  if a.healthstone ~= b.healthstone then return a.healthstone end
  return ByPower(a, b)
end

-- Nourriture et boisson : objets invoqués (mage) d'abord, puis même ordre que ByPower
local function ByConjuredThenPower(a, b)
  if a.conjured ~= b.conjured then return a.conjured end
  return ByPower(a, b)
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
        -- "Utiliser : ..." manque (ou n'a pas encore de nombre), car le jeu charge ce texte à part.
        -- On ne garde pas cette infobulle et on réessaie, pendant DELAY.loadTimeout au plus pour cet objet
        -- (un consommable qui n'a vraiment pas d'effet chiffré ne bloque donc pas les mises à jour suivantes).
        if loaded and not fromBank and info[12] == ns.ITEM.consumable and not HasUseEffect(lines) then
          state.tipCache[id] = nil
          state.firstSeen[id] = state.firstSeen[id] or GetTime()
          if GetTime() - state.firstSeen[id] < ns.DELAY.loadTimeout then scan.incomplete = true end
        end

        local item = ns.ClassifyItem(lines, info, name)
        if item and item.kind == "buff" then
          -- les nourritures à buff de la banque sont enregistrées (pour les compter), pas utilisées
          local key = RegisterBuffFood(id, item.label)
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

  table.sort(scan.food, ByConjuredThenPower)
  table.sort(scan.drink, ByConjuredThenPower)
  table.sort(scan.mana, ByPower)
  table.sort(scan.heal, ByHealthstoneThenPower)
  table.sort(scan.band, ByPower)
  return scan
end
