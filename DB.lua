-- EasyFood : données sauvegardées (par personnage) et leurs migrations.
--   known   : clé du buff -> texte complet du buff
--   ids     : clé du buff -> { [numéro d'objet] = true }
--   counts  : clé du buff -> { bags = n, bank = n }  (la banque n'est lue que quand elle est ouverte)
--   buff    : clé du buff choisi ; buffInit : le choix a été fait (par toi ou par défaut)
--   minimap : { angle, hide } ; macroMigration : nettoyage des anciennes macros fait
--   order   : type d'objet -> { first, power, count, special } : ordre d'utilisation (voir ns.ORDER_CHOICES)
--   autoOpen : ouvrir la fenêtre de choix quand la nourriture du buff choisi manque (oui par défaut)
--   macroIcons : nom de la macro -> dernière icône posée par l'addon
local _, ns = ...

-- Format 2 -> 3 : les clés étaient la phrase complète en minuscules (~200 caractères),
-- elles deviennent le résumé court du buff. Les buffs de même effet sont fusionnés.
local function MigrateToShortKeys(db)
  local known, ids, counts, buff = {}, {}, {}, nil
  for oldKey, label in pairs(db.known) do
    local key = ns.BuffKeyOf(label)
    if not known[key] or #label > #known[key] then known[key] = label end
    ids[key] = ids[key] or {}
    for id in pairs(db.ids[oldKey] or {}) do ids[key][id] = true end
    local c = db.counts[oldKey]
    if c then
      local merged = counts[key] or { bags = 0, bank = 0 }
      merged.bags = math.max(merged.bags, c.bags or 0)
      merged.bank = math.max(merged.bank, c.bank or 0)
      counts[key] = merged
    end
    if db.buff == oldKey then buff = key end
  end
  db.known, db.ids, db.counts, db.buff = known, ids, counts, buff
end

-- Format 3 -> 4 : certains bonus n'étaient pas lus ("Augmente aussi votre Endurance de 10 pendant 10 min.") et la
-- clé du buff était la phrase entière. Ces clés (celles qui ne commencent pas par "+") sont recalculées quand le
-- bonus est maintenant lu ; le buff choisi suit.
local function MigrateUnreadKeys(db)
  local moves = {}
  for oldKey, label in pairs(db.known) do
    local key = ns.BuffKeyOf(label)
    if oldKey:sub(1, 1) ~= "+" and key:sub(1, 1) == "+" and key ~= oldKey then moves[oldKey] = key end
  end
  for oldKey, key in pairs(moves) do
    db.known[key] = db.known[key] or db.known[oldKey]
    db.ids[key] = db.ids[key] or {}
    for id in pairs(db.ids[oldKey] or {}) do db.ids[key][id] = true end
    db.counts[key] = db.counts[key] or db.counts[oldKey]
    if db.buff == oldKey then db.buff = key end
    db.known[oldKey], db.ids[oldKey], db.counts[oldKey] = nil, nil, nil
  end
end

-- Ordre d'utilisation : valeurs par défaut pour ce qui manque (ou n'existe plus)
local function FillOrder(db)
  db.order = db.order or {}
  for _, t in ipairs(ns.ORDER_TYPES) do
    local o = db.order[t.kind] or {}
    db.order[t.kind] = o
    for _, choice in ipairs(ns.ORDER_CHOICES) do
      local known = false
      for _, option in ipairs(choice) do known = known or o[choice.field] == option.value end
      if not known then o[choice.field] = choice[1].value end
    end
    if t.special and o.special == nil then o.special = true end
  end
end

function ns.InitDB()
  EasyFoodDB = EasyFoodDB or {}
  local db = EasyFoodDB
  if (db.format or 0) < 2 then
    -- format 1 (très ancien) : on repart de zéro
    db.known, db.ids, db.counts, db.buff, db.buffInit = nil, nil, nil, nil, nil
  end
  db.known   = db.known or {}
  db.ids     = db.ids or {}
  db.counts  = db.counts or {}
  -- la version 24 de l'auteur d'origine rangeait la position du bouton dans minimapAngle : on la reprend
  if db.minimapAngle and not db.minimap then
    db.minimap = { angle = db.minimapAngle % 360, hide = false }
  end
  db.minimapAngle = nil
  db.minimap = db.minimap or { angle = 200, hide = false }
  -- icône posée sur chaque macro, gardée d'une session à l'autre : à la connexion, une macro déjà à jour n'est
  -- pas réécrite (le jeu ne relit pas l'icône de façon fiable, voir SetMacro dans Macros.lua)
  db.macroIcons = db.macroIcons or {}
  ns.state.lastIcon = db.macroIcons
  FillOrder(db)
  if db.autoOpen == nil then db.autoOpen = true end
  if (db.format or 0) < 3 then MigrateToShortKeys(db) end
  if (db.format or 0) < 4 then MigrateUnreadKeys(db) end
  db.format = ns.DB_FORMAT
end
