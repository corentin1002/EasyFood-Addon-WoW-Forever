-- EasyFood : données sauvegardées (par personnage) et leurs migrations.
--   known   : clé du buff -> texte complet du buff
--   ids     : clé du buff -> { [numéro d'objet] = true }
--   counts  : clé du buff -> { bags = n, bank = n }  (la banque n'est lue que quand elle est ouverte)
--   buff    : clé du buff choisi ; buffInit : le choix a été fait (par toi ou par défaut)
--   minimap : { angle, hide } ; macroMigration : nettoyage des anciennes macros fait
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
  if (db.format or 0) < 3 then MigrateToShortKeys(db) end
  db.format = ns.DB_FORMAT
end
