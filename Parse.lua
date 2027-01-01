-- EasyFood : lecture du texte des infobulles. Fonctions pures : elles ne lisent que leurs paramètres
-- et ne modifient rien (ni sauvegarde, ni état), ce qui permet de les tester hors du jeu.
-- Les mots et motifs dépendent de la langue du jeu : voir ns.TXT dans Locale.lua.
local _, ns = ...
local TXT, ITEM = ns.TXT, ns.ITEM
local ContainsAny, Joined = ns.ContainsAny, ns.Joined

-- Remplit un modèle de TXT : {N} = un nombre, {W} = le mot cherché ("vie", "health"...)
local function Fill(template, word)
  return (template:gsub("{N}", function() return TXT.number end):gsub("{W}", function() return word end))
end

-- Un réglage de TXT peut être un texte ou une liste de textes (une langue peut avoir plusieurs formulations)
local List = ns.AsList

-- Position du premier de ces mots trouvé dans le texte (recherche simple), ou nil
local function FindAny(txt, words)
  for _, w in ipairs(List(words)) do
    local pos = txt:find(w, 1, true)
    if pos then return pos end
  end
  return nil
end

-- Valeurs rendues par un objet. what = "life", "mana" ou "bandage" (voir TXT.words).
-- Renvoie lo, hi (nombres) ou nil. Ex. (fr) "de 140 à 180 points de mana" -> 140, 180 ;
-- "61,2 points de vie" -> 61.2, 61.2 ; (en) "Restores 1,344 mana" -> 1344, 1344.
function ns.Gains(txt, what)
  txt = TXT.normalize(txt)
  for _, word in ipairs(TXT.words[what]) do
    for _, t in ipairs(List(TXT.range)) do
      local lo, hi = txt:match(Fill(t, word))
      if lo and hi then return TXT.toNumber(lo), TXT.toNumber(hi) end
    end
    for _, t in ipairs(List(TXT.single)) do
      local v = txt:match(Fill(t, word))
      if v then return TXT.toNumber(v), TXT.toNumber(v) end
    end
  end
  return nil
end
local Gains = ns.Gains

-- L'infobulle parle-t-elle de vie / de mana ? (what = "life" ou "mana")
-- TXT.mention : recherche simple ; TXT.mentionAlt : motifs Lua (facultatif)
function ns.Mentions(txt, what)
  for _, word in ipairs(TXT.words[what]) do
    for _, t in ipairs(List(TXT.mention)) do
      if txt:find(Fill(t, word), 1, true) then return true end
    end
    for _, t in ipairs(List(TXT.mentionAlt or {})) do
      if txt:find(Fill(t, word)) then return true end
    end
  end
  return false
end
local Mentions = ns.Mentions

-- Puissance d'un objet, pour le tri : "de 140 à 180" -> 160 ; "61" -> 61 ; rien -> 0
local function Amount(txt, what)
  local lo, hi = Gains(txt, what)
  if lo and hi then return (lo + hi) / 2 end
  return 0
end

-- En texte pour l'infobulle : "140-180", "61,2", "294", ou nil si l'objet n'en rend pas
function ns.AmountText(txt, what)
  local lo, hi = Gains(txt, what)
  if not lo then return nil end
  if lo == hi then return TXT.formatNumber(lo) end
  return TXT.formatNumber(lo) .. "-" .. TXT.formatNumber(hi)
end
local AmountText = ns.AmountText

-- Résumé court d'un buff :
--   (fr) "... bonus de 5 à l’Endurance pendant 15 min. L’expérience ... augmentée de 5 %."
--   (en) "... become well fed and gain 12 Stamina and Spirit for 15 min."
--   -> { "+5 Endurance", "+5 % d'expérience", duration = "15 min" }
function ns.ShortBonus(label)
  if not label then return {} end
  local t = TXT.normalize(label:gsub("’", "'"))
  local low = t:lower()
  local out = {}
  -- plusieurs formulations possibles : on garde la première qui trouve quelque chose
  for _, pattern in ipairs(List(TXT.bonus)) do
    for n, what in t:gmatch(pattern) do
      for _, a in ipairs(TXT.articles) do what = what:gsub(a, "") end
      out[#out + 1] = "+" .. n .. " " .. what
    end
    if #out > 0 then break end
  end
  -- formulations où la caractéristique vient avant la valeur ("Augmente aussi votre Endurance de 10 pendant")
  if #out == 0 then
    for _, pattern in ipairs(List(TXT.bonusAfter or {})) do
      for what, n in t:gmatch(pattern) do
        for _, a in ipairs(TXT.articles) do what = what:gsub(a, "") end
        out[#out + 1] = "+" .. n .. " " .. what
      end
      if #out > 0 then break end
    end
  end
  -- la durée vaut pour tout le buff : affichée à part
  for _, pattern in ipairs(List(TXT.duration)) do
    out.duration = out.duration or low:match(pattern)
  end
  local pct
  if ContainsAny(low, TXT.experience) then
    for _, pattern in ipairs(List(TXT.xp)) do pct = pct or low:match(pattern) end
  end
  if pct then
    out.experience = string.format(TXT.xpFormat, pct) -- aussi à part : toujours le dernier bonus de la liste
    out[#out + 1] = out.experience
  end
  if #out == 0 then
    -- texte inconnu : la phrase après l'introduction, sans le temps de recharge
    local rest = t
    for _, pattern in ipairs(List(TXT.intro)) do
      local _, e = low:find(pattern)
      if e then
        rest = t:sub(e + 1)
        break
      end
    end
    for _, pattern in ipairs(List(TXT.cooldown)) do rest = rest:gsub(pattern, "") end
    out[#out + 1] = rest
  end
  return out
end

-- Clé courte d'un buff, tirée de son résumé : "+5 endurance | +5 % d'expérience | 15 min".
-- Deux textes qui donnent le même effet ont la même clé.
function ns.BuffKeyOf(label)
  local bonus = ns.ShortBonus(label)
  local parts = {}
  for _, l in ipairs(bonus) do parts[#parts + 1] = l:lower() end
  if bonus.duration then parts[#parts + 1] = bonus.duration end
  return table.concat(parts, " | ")
end

-- Texte complet du buff "bien nourri" : la phrase "Si vous passez au moins ..." (à partir de ces mots),
-- plus les autres lignes qui décrivent un effet. Les lignes "Niveau requis" et "Prix de vente" sont ignorées.
local function BuffLabel(lines)
  local parts = {}
  for _, l in ipairs(lines) do
    local low = l.low
    local pos = FindAny(low, TXT.atLeastFull) or FindAny(low, TXT.atLeast)
    if pos then
      parts[#parts + 1] = { orig = l.orig:sub(pos) }
    elseif not (ContainsAny(low, TXT.level) and ContainsAny(low, TXT.required))
        and not ContainsAny(low, TXT.sellPrice) and ContainsAny(low, TXT.buffLine) then
      parts[#parts + 1] = l
    end
  end
  if #parts == 0 then return nil end
  return Joined(parts, "orig")
end

-- Nourriture qui donne un bonus sans la phrase habituelle (ex. Fruit solaire béni : "Augmente également votre
-- force de 10 pendant 10 min.", Lait de poule : "Si vous passez 10 secondes à manger...") : renvoie la phrase
-- qui contient une durée en minutes (elle seule : sur les Baies de fleur-de-vent, "Vous devez rester en
-- position assise..." vient après), ou nil. Une nourriture simple ne parle qu'en secondes.
local function DurationBuffLabel(lines)
  for _, l in ipairs(lines) do
    local t = TXT.normalize(l.orig)
    local low = t:lower() -- même longueur que t : les positions correspondent
    for _, pattern in ipairs(List(TXT.duration)) do
      local s, e = low:find(pattern)
      if s then
        -- début de la phrase : après le dernier ". " suivi d'une majuscule (pas "10 p. durante" en espagnol)
        local start = 1
        for pos in t:sub(1, s):gmatch("()%. %u") do start = pos + 2 end
        -- fin de la phrase : le premier point après la durée
        local stop = t:find(".", e + 1, true)
        return t:sub(start, stop or -1)
      end
    end
  end
  return nil
end

-- Classe un objet d'après son infobulle (lines), ses infos du jeu (info = { GetItemInfo(...) }) et son nom.
-- Renvoie nil (objet ignoré), ou :
--   { kind = "buff", label = texte du buff }
--   { kind = "food"|"drink"|"mana"|"heal"|"band", conjured, healthstone, amount, level, life, mana }
function ns.ClassifyItem(lines, info, name)
  local txt = Joined(lines, "low")
  local lname = name:lower()
  local cls, sub = info[12], info[13]

  -- recette : son infobulle contient celle du plat, mais on ne la mange pas
  if cls == ITEM.recipe then return nil end
  for _, p in ipairs(TXT.recipe) do
    if lname:find(p) then return nil end
  end

  -- nourriture à buff ("bien nourri" et pas "nourri", qui est aussi dans "nourriture")
  if ContainsAny(txt, TXT.atLeast) or ContainsAny(txt, TXT.wellFed) then
    local label = BuffLabel(lines)
    return label and { kind = "buff", label = label } or nil
  end

  if ContainsAny(txt, TXT.pet) then return nil end

  local hasLife, hasMana = Mentions(txt, "life"), Mentions(txt, "mana")
  local eats = ContainsAny(txt, TXT.eat)
  local drinks = ContainsAny(txt, TXT.drink)
  local eatDrink = eats or drinks
  local isFoodDrink = cls == ITEM.consumable and sub == ITEM.foodDrink
  local isBandage = (cls == ITEM.consumable and sub == ITEM.bandage) or ContainsAny(lname, TXT.bandage)
  local isPotion = (cls == ITEM.consumable and sub == ITEM.potion) or ContainsAny(lname, TXT.potion)
  -- pierre de soins du démoniste : rangée avec les potions de soins (et utilisée avant elles, voir Scan.lua)
  local isHealthstone = ContainsAny(lname, List(TXT.healthstone))

  local kind
  if isHealthstone and hasLife then
    kind = "heal"
  elseif isBandage and not eatDrink then
    kind = "band"
  elseif isPotion and not eatDrink then
    if hasMana and not hasLife then kind = "mana"
    elseif hasLife and not hasMana then kind = "heal" end
  elseif ContainsAny(txt, TXT.alcohol) then
    kind = nil -- alcool : rend ivre et ne régénère rien
  elseif hasLife and (eats or (isFoodDrink and not hasMana)) then
    kind = "food" -- nourriture : doit rendre des points de vie
  elseif hasMana and (drinks or isFoodDrink) then
    kind = "drink" -- boisson : doit rendre du mana
  end
  if not kind then return nil end

  -- nourriture avec un bonus qui dure des minutes : c'est une nourriture à buff (pas les boissons, exprès :
  -- l'eau de source d'Alterac et le jus de Fruit solaire restent des boissons)
  if kind == "food" then
    local label = DurationBuffLabel(lines)
    if label then return { kind = "buff", label = label } end
  end

  -- un bandage "rend X points de vie" (fr) mais "heals X damage" (en) : il a ses propres mots
  local lifeWord = kind == "band" and "bandage" or "life"
  local amount
  if kind == "mana" then amount = Amount(txt, "mana")
  elseif kind == "heal" or kind == "band" then amount = Amount(txt, lifeWord)
  else amount = (Gains(txt, "life")) or (Gains(txt, "mana")) or 0 end

  return {
    kind = kind,
    conjured = ContainsAny(txt, TXT.conjured),
    healthstone = isHealthstone,
    amount = amount,
    level = info[5] or 0, -- niveau requis
    life = AmountText(txt, lifeWord),
    mana = AmountText(txt, "mana"),
  }
end
