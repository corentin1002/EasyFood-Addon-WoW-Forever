-- EasyFood : tests hors du jeu. Simulent le jeu (sacs, infobulles réelles, macros, horloge) et vérifient
-- le comportement du VRAI code de l'addon.
--
-- Lancer depuis le dossier de l'addon :   luajit tests/run.lua          (ou : luajit tests/run.lua -v)
-- Il faut un Lua 5.1 comme le jeu : LuaJIT (winget install DEVCOM.LuaJIT).
--
-- Chaque test affiche OK ou ÉCHEC avec la raison ; le code de sortie vaut 1 s'il y a un échec.
local W = dofile("tests/wow.lua")
local VERBOSE = arg and arg[1] == "-v"

------------------------------------------------------------ mini outil de test
local passed, failed, current = 0, 0, nil
local failures = {}

local function fail(msg, level)
  error({ msg = msg }, (level or 1) + 1)
end
local function show(v)
  if type(v) == "string" then return string.format("%q", v) end
  return tostring(v)
end
local function eq(got, want, what)
  if got ~= want then fail((what and (what .. " : ") or "") .. "obtenu " .. show(got) .. ", attendu " .. show(want), 2) end
end
local function ok(cond, what)
  if not cond then fail(what or "condition fausse", 2) end
end
local function has(text, part, what)
  if type(text) ~= "string" or not text:find(part, 1, true) then
    fail((what and (what .. " : ") or "") .. show(text) .. " ne contient pas " .. show(part), 2)
  end
end
local function hasnt(text, part, what)
  if type(text) == "string" and text:find(part, 1, true) then
    fail((what and (what .. " : ") or "") .. show(text) .. " contient " .. show(part), 2)
  end
end

local function test(name, fn)
  current = name
  local okRun, err = xpcall(fn, function(e)
    if type(e) == "table" and e.msg then return e.msg end
    return tostring(e) .. "\n" .. debug.traceback("", 2)
  end)
  if okRun then
    passed = passed + 1
    if VERBOSE then print("  OK     " .. name) end
  else
    failed = failed + 1
    failures[#failures + 1] = name
    print("  ÉCHEC  " .. name .. "\n         " .. tostring(err):gsub("\n", "\n         "))
  end
end

local function section(title) print("\n== " .. title) end

-- Nouvelle partie simulée
local function Game(lang, opts)
  opts = opts or {}
  opts.lang = lang
  opts.verbose = VERBOSE and opts.verbose
  return W.new(opts)
end

-- Ce qu'il y a dans les fixtures pour une langue
local function Has(lang, id) return W.FIXTURES[lang] and W.FIXTURES[lang].items[id] ~= nil end

------------------------------------------------------------ données attendues

-- Classement attendu, le même dans toutes les langues (objets sans ambiguïté)
local KIND = {
  -- nourriture à buff "bien nourri" (dont l'objet du retour de Levie : 6038)
  [5527] = "buff", [6038] = "buff", [3728] = "buff", [1082] = "buff", [16971] = "buff", [13931] = "buff",
  [13928] = "buff", [13929] = "buff", [18254] = "buff", [21217] = "buff", [20452] = "buff", [12215] = "buff",
  [21023] = "buff", [17197] = "buff", [17198] = "buff",
  -- nourriture à buff sans la phrase habituelle (règle "durée en minutes")
  [13810] = "buff", [11950] = "buff",
  -- nourriture simple (dont invoquée)
  [117] = "food", [4599] = "food", [8952] = "food", [4540] = "food", [2287] = "food", [7228] = "food",
  [1113] = "food", [8075] = "food",
  -- boissons (les boissons à buff restent des boissons, exprès)
  [1179] = "drink", [1205] = "drink", [1645] = "drink", [8079] = "drink", [19300] = "drink",
  [13813] = "drink", [19318] = "drink",
  -- potions, pierres de soins, bandages
  [118] = "heal", [858] = "heal", [929] = "heal", [1710] = "heal", [13446] = "heal", [18839] = "heal",
  [2455] = "mana", [3385] = "mana", [6149] = "mana", [13444] = "mana",
  [5512] = "heal", [5509] = "heal", [9421] = "heal",
  [1251] = "band", [6450] = "band", [14530] = "band",
  -- ignorés : alcool, potions sans vie ni mana, objet qui ne rend rien
  [2593] = "none", [2894] = "none", [17402] = "none", [21114] = "none", [3823] = "none", [5633] = "none",
  [2633] = "none", [12217] = "none",
}

-- Quantités attendues. Wowhead donne d'autres valeurs en russe, coréen et chinois (données plus anciennes ?) :
-- seul le texte compte pour l'addon, les valeurs sont relues dans l'infobulle du jeu.
local AMOUNTS = {
  default = { [117] = "59", [118] = "70-90", [2455] = "140-180", [1179] = "437", [1251] = "66", [5512] = "120" },
  ru = { [117] = "73", [118] = "88-113", [2455] = "140-180", [1179] = "546", [1251] = "84", [5512] = "150" },
}
AMOUNTS.ko, AMOUNTS.tw = AMOUNTS.ru, AMOUNTS.ru

-- Buffs dont le bonus n'est pas chiffré dans certaines langues (fêtes) : pas de contrôle du bonus
local BONUS_UNREAD_OK = { [17197] = true, [17198] = true }

------------------------------------------------------------ 1. classement, toutes langues
section("Classement des objets (vraies infobulles WoW Forever, 9 langues)")

for _, lang in ipairs(W.LANGS) do
  local game = Game(lang)
  for id, want in pairs(KIND) do
    if Has(lang, id) then
      test(lang .. " : " .. game.items[id].name .. " (" .. id .. ") -> " .. want, function()
        local item = game:classify(id)
        eq(item and item.kind or "none", want, "classement")
      end)
    end
  end

  -- règles de sécurité sur TOUS les objets des fixtures
  test(lang .. " : aucune nourriture à buff ni potion dans Nourriture/Boisson", function()
    for id, it in pairs(game.items) do
      local item = game:classify(id)
      local kind = item and item.kind
      if kind == "food" or kind == "drink" then
        ok(it.sub ~= 1, it.name .. " (" .. id .. ") est une potion classée " .. kind)
        ok(it.sub ~= 7, it.name .. " (" .. id .. ") est un bandage classé " .. kind)
        local txt = table.concat(it.lines, " "):lower()
        local TXT = game.ns.TXT
        ok(not (game.ns.ContainsAny(txt, TXT.atLeast) or game.ns.ContainsAny(txt, TXT.wellFed)),
          it.name .. " (" .. id .. ") parle du buff mais est classé " .. kind)
      end
    end
  end)

  test(lang .. " : chaque nourriture à buff a un bonus lu (pas seulement l'expérience)", function()
    for id, it in pairs(game.items) do
      local item = game:classify(id)
      if item and item.kind == "buff" and not BONUS_UNREAD_OK[id] then
        local bonus = game.ns.ShortBonus(item.label)
        ok(#bonus >= 1, it.name .. " : aucun bonus")
        local first = bonus[1]:lower()
        ok(not first:find(game.ns.TXT.experience, 1, true),
          it.name .. " (" .. id .. ") : seul le bonus d'expérience est lu -> clé " .. game.ns.BuffKeyOf(item.label))
        ok(bonus.duration ~= nil, it.name .. " (" .. id .. ") : durée non lue")
      end
    end
  end)

  test(lang .. " : buffs différents = clés différentes", function()
    local seen = {}
    -- (pas 13929 : la Perche fumée donne le même buff que le Calmar grillé 13928 sur WoW Forever)
    for _, id in ipairs({ 5527, 6038, 3728, 1082, 13928, 13931, 18254, 21217, 20452 }) do
      if Has(lang, id) then
        local key = game.ns.BuffKeyOf(game:classify(id).label)
        for other, k in pairs(seen) do
          -- 5527 (+5 endurance) et 6038 (+10 endurance) diffèrent par la valeur : clés différentes aussi
          ok(k ~= key, game.items[id].name .. " et " .. game.items[other].name .. " ont la même clé : " .. key)
        end
        seen[id] = key
      end
    end
  end)

  test(lang .. " : objets invoqués reconnus (mage)", function()
    for _, id in ipairs({ 1113, 8075, 8079 }) do
      if Has(lang, id) then ok(game:classify(id).conjured, game.items[id].name .. " non reconnu comme invoqué") end
    end
    ok(not game:classify(117).conjured, "Viande séchée prise pour un objet invoqué")
  end)

  test(lang .. " : quantités lues (vie, mana, bandage)", function()
    local want = AMOUNTS[lang] or AMOUNTS.default
    eq(game:classify(117).life, want[117], "nourriture 117")
    eq(game:classify(118).life, want[118], "potion 118")
    eq(game:classify(2455).mana, want[2455], "potion de mana 2455")
    eq(game:classify(1179).mana, want[1179], "boisson 1179")
    eq(game:classify(1251).life, want[1251], "bandage 1251")
    eq(game:classify(5512).life, want[5512], "pierre de soins 5512")
  end)

  test(lang .. " : potions vie + mana ignorées (pas de potion de soins qui rend aussi du mana)", function()
    -- limite connue (CLAUDE.md) : la potion de régénération majeure (18253) est une potion de mana en fr, es, mx
    local known = { fr = 18253, es = 18253, mx = 18253 }
    for _, id in ipairs({ 18253, 2456, 20002, 12190 }) do
      if Has(lang, id) and known[lang] ~= id then
        local item = game:classify(id)
        ok(not (item and (item.kind == "heal" or item.kind == "mana")),
          game.items[id].name .. " (" .. id .. ") classée " .. tostring(item and item.kind))
      end
    end
  end)

  test(lang .. " : noms de macros de 16 octets au plus", function()
    for k, n in pairs(game.ns.MACRO) do ok(#n <= 16, k .. " : « " .. n .. " » fait " .. #n .. " octets") end
  end)
end

------------------------------------------------------------ 2. français : clés déjà sauvegardées (ne doivent pas bouger)
section("Clés des buffs (français) : identiques aux sauvegardes existantes")

test("fr : clé de la Bisque / Palourdes gobelines inchangée", function()
  local g = Game("fr")
  eq(g.ns.BuffKeyOf(g:classify(5527).label), "+5 endurance | +5 % d'expérience | 15 min")
end)
test("fr : clé du Goulash inchangée", function()
  local g = Game("fr")
  eq(g.ns.BuffKeyOf(g:classify(1082).label), "+3 intelligence | +5 % d'expérience | 15 min")
end)
test("fr : clé de la Surprise de palourdes (ancien texte) inchangée", function()
  local g = Game("fr")
  eq(g.ns.BuffKeyOf(g:classify(16971).label), "+12 endurance et à l'esprit | 15 min")
end)
test("fr : bonus « aux » et en % lus", function()
  local g = Game("fr")
  for _, id in ipairs({ 13928, 13929, 13931, 18254, 21217, 20452 }) do
    if Has("fr", id) then
      local key = g.ns.BuffKeyOf(g:classify(id).label)
      ok(key ~= "+5 % d'expérience | 15 min", g.items[id].name .. " : bonus non lu")
      ok(key:sub(1, 1) == "+" and not key:find("^%+5 %% d'exp"), g.items[id].name .. " : clé " .. key)
    end
  end
end)

------------------------------------------------------------ 3. scénarios complets (macros)
section("Scénarios en jeu simulés (français)")

local function Standard()
  local g = Game("fr")
  g:addToBags(117, 3)    -- viande séchée (59 PV)
  g:addToBags(4599, 1)   -- jambonneau (1338 PV)
  g:addToBags(1113, 2)   -- pain invoqué
  g:addToBags(1179, 4)   -- lait glacé
  g:addToBags(118, 2)    -- potion de soins mineure
  g:addToBags(5512, 1)   -- pierre de soins mineure
  g:addToBags(1251, 5)   -- bandage en lin
  g:addToBags(5527, 4)   -- nourriture à buff +5 endurance
  return g
end

test("connexion : les 7 macros sont créées et correctes", function()
  local g = Standard()
  g:login()
  eq(g:macro("EasyFood"), "#showtooltip\n/use item:5527", "EasyFood")
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:1113", "Nourriture (invoquée d'abord)")
  eq(g:macro("Boisson"), "#showtooltip\n/use item:1179", "Boisson")
  eq(g:macro("Mange et boit"), "#showtooltip\n/use item:1113\n/use item:1179", "Mange et boit")
  eq(g:macro("Potion de soins"), "#showtooltip\n/use item:5512", "Potion de soins (pierre d'abord)")
  has(g:macro("Potion de mana"), "/run print(", "Potion de mana vide")
  eq(g:macro("Bandage"), "#showtooltip\n/use [@target,help,nodead][@player] item:1251", "Bandage")
  eq(g:chatWith("erreur"), 0, "erreurs dans le chat")
end)

test("buff par défaut choisi tout seul en français (+5 % d'expérience)", function()
  local g = Standard()
  g:login()
  eq(g.env.EasyFoodDB.buff, "+5 endurance | +5 % d'expérience | 15 min")
  ok(g.env.EasyFoodDB.buffInit, "buffInit")
end)

test("tri : la moins puissante d'abord, puis la moins nombreuse", function()
  local g = Game("fr")
  g:addToBags(4599, 1)
  g:addToBags(117, 3)
  g:login()
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:117")
end)

test("nourriture à buff jamais dans Nourriture / Mange et boit", function()
  local g = Game("fr")
  g:addToBags(5527, 5)
  g:addToBags(6038, 5)
  g:login()
  has(g:macro("Nourriture"), "/run print(", "Nourriture doit être vide")
  hasnt(g:macro("Mange et boit"), "item:6038", "Mange et boit")
end)

------------------------------------------------------------ 3 bis. niveau requis
section("Niveau requis trop haut")

test("eau invoquée trop haut niveau : ignorée, l'autre boisson est utilisée ; reprise au bon niveau", function()
  local g = Game("fr")
  g.level = 20
  g.items[1113].minLevel = 25      -- pain invoqué
  g:addToBags(1113, 2)
  g:addToBags(117, 3)
  g:login()
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:117", "niveau 20")
  eq(g:macro("Mange et boit"), "#showtooltip\n/use item:117", "Mange et boit")
  g:fire("PLAYER_LEVEL_UP", 25)    -- UnitLevel encore en retard (20)
  g:advance(1)
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:1113", "niveau 25")
end)

test("pierre de soins trop haut niveau : la potion est utilisée ; niveau égal accepté", function()
  local g = Game("fr")
  g.level = 20
  g.items[5512].minLevel = 21
  g.items[118].minLevel = 20
  g:addToBags(5512, 1)
  g:addToBags(118, 2)
  g:login()
  eq(g:macro("Potion de soins"), "#showtooltip\n/use item:118")
  g.env.SlashCmdList.EASYFOOD("maj")
  eq(g:chatWith("niveau trop haut pour toi"), 1, "diagnostic")
end)

test("nourriture à buff trop haut niveau : connue, pas utilisée, message qui dit le niveau", function()
  local g = Game("fr")
  g.level = 20
  g:addToBags(5527, 4)
  g:login()
  g.items[5527].minLevel = 30
  g:bagsChanged()
  eq(g:macro("EasyFood"), "/run EasyFoodAPI.Message()")
  ok(next(g.env.EasyFoodDB.known), "buff toujours connu")
  g.env.EasyFoodAPI.Message()
  ok(g:chatWith("il faut être niveau 30") >= 1, "niveau dans le message")
  eq(g:chatWith("Le texte de l'infobulle a peut-être changé"), 0, "pas de fausse piste")
end)

test("niveau du personnage illisible : rien n'est écarté", function()
  for _, unitLevel in ipairs({ function() return 0 end, function() return {} end, false }) do
    local g = Game("fr")
    g.env.UnitLevel = unitLevel or nil
    g.items[117].minLevel = 55
    g:addToBags(117, 3)
    g:login()
    eq(g:macro("Nourriture"), "#showtooltip\n/use item:117")
  end
end)

------------------------------------------------------------ 3 ter. ordre d'utilisation réglable
section("Ordre d'utilisation réglable par type")

-- Change des réglages comme la page d'options : SetOrder(g, "food", { power = "strong", special = false })
local function SetOrder(g, kind, changes)
  for field, value in pairs(changes) do g.env.EasyFoodDB.order[kind][field] = value end
  g.ns.RequestUpdate(0)
  g:advance(0.1)
end

-- Ordre complet d'une macro (numéros d'objets), d'après la liste de son infobulle
local function OrderOf(g, name)
  local ids = {}
  for _, it in ipairs(g.ns.state.current[name]) do ids[#ids + 1] = it.id end
  return table.concat(ids, " ")
end

test("puissance et quantité : toutes les combinaisons", function()
  local g = Game("fr")
  g:addToBags(118, 5)      -- potion mineure (80)
  g:addToBags(929, 2)      -- potion de soins (moyenne)
  g:addToBags(13446, 9)    -- potion majeure (1400)
  g:login()
  local function order(first, power, count)
    SetOrder(g, "heal", { first = first, power = power, count = count })
    return OrderOf(g, "Potion de soins")
  end
  eq(OrderOf(g, "Potion de soins"), "118 929 13446", "par défaut")
  eq(order("power", "weak", "many"), "118 929 13446", "puissance, faible")
  eq(order("power", "strong", "few"), "13446 929 118", "puissance, forte")
  eq(order("count", "weak", "few"), "929 118 13446", "quantité, petite")
  eq(order("count", "weak", "many"), "13446 118 929", "quantité, grande")
end)

test("le 2e critère départage les égalités", function()
  local g = Game("fr")
  g:addToBags(118, 3)
  g:addToBags(13446, 3)    -- même quantité, plus puissante
  g:defineItem(99118, { name = "Autre potion de soins", sub = 1, lines = g.items[118].lines })
  g:addToBags(99118, 7)    -- même puissance que 118, plus nombreuse
  g:login()
  eq(OrderOf(g, "Potion de soins"), "118 99118 13446", "à puissance égale : la plus petite quantité")
  SetOrder(g, "heal", { count = "many" })
  eq(OrderOf(g, "Potion de soins"), "99118 118 13446", "à puissance égale : la plus grande quantité")
  SetOrder(g, "heal", { first = "count", count = "few", power = "strong" })
  eq(OrderOf(g, "Potion de soins"), "13446 118 99118", "à quantité égale : la plus puissante")
end)

test("invoqué et pierre de soins avant tout, ou non ; les autres types ne changent pas", function()
  local g = Standard()
  g:login()
  SetOrder(g, "food", { power = "strong" })
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:1113", "invoqué toujours d'abord")
  SetOrder(g, "food", { special = false })
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:4599", "le plus puissant")
  eq(g:macro("Mange et boit"), "#showtooltip\n/use item:4599\n/use item:1179", "Mange et boit suit")
  eq(g:macro("Potion de soins"), "#showtooltip\n/use item:5512", "pierre d'abord")
  SetOrder(g, "heal", { special = false })
  eq(g:macro("Potion de soins"), "#showtooltip\n/use item:118", "sans priorité à la pierre")
end)

test("réglage gardé à la reconnexion ; valeur inconnue ou ancienne remplacée par défaut", function()
  local g = Game("fr", { db = { order = { food = { power = "strong", special = false },
    heal = { by = "strong", first = "xxx" } } } })
  g:addToBags(117, 3)
  g:addToBags(4599, 1)
  g:login()
  local order = g.env.EasyFoodDB.order
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:4599")
  eq(order.food.special, false, "case décochée gardée")
  eq(order.heal.first .. " " .. order.heal.power .. " " .. order.heal.count, "power weak few")
  eq(order.heal.special, true, "case cochée par défaut")
  eq(order.band.first, "power")
end)

test("page d'options : chaque bouton règle son type, dans toutes les langues", function()
  for _, lang in ipairs(W.LANGS) do
    local g = Game(lang)
    g:addToBags(117, 3)
    g:addToBags(4599, 5)
    g:addToBags(1113, 4)
    g:login()
    g.createSettings()
    local L, food, order = g.ns.L, g.ns.MACRO.food, g.env.EasyFoodDB.order
    g:click(L.firstConjured)       -- 1re ligne : nourriture
    eq(g:macro(food), "#showtooltip\n/use item:117", lang .. " : invoqué décoché")
    g:click(L.orderStrong)
    eq(g:macro(food), "#showtooltip\n/use item:4599", lang .. " : puissance forte")
    g:click(L.orderStrong)
    eq(order.food.power, "strong", lang .. " : un 2e clic ne change rien")
    g:click(L.orderCount)
    eq(g:macro(food), "#showtooltip\n/use item:117", lang .. " : priorité à la quantité")
    g:click(L.orderMany)
    eq(g:macro(food), "#showtooltip\n/use item:4599", lang .. " : grande quantité")
    g:click(L.orderStrong, 4)      -- 4e ligne : potions de soins
    eq(order.heal.power, "strong", lang .. " : ligne des potions de soins")
    eq(order.mana.power, "weak", lang .. " : ligne des potions de mana inchangée")
  end
end)

test("page d'options en combat : les macros changent à la fin du combat", function()
  local g = Game("fr")
  g:addToBags(117, 3)
  g:addToBags(4599, 3)
  g:login()
  g.createSettings()
  g.combat = true
  g:click(g.ns.L.orderStrong)
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:117", "en combat")
  g.combat = false
  g:fire("PLAYER_REGEN_ENABLED")
  g:advance(1)
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:4599", "après le combat")
end)

test("chaque type suit sa propre ligne (boisson, potion de mana, bandage)", function()
  local g = Game("fr")
  for _, id in ipairs({ 1179, 1251, 2455, 13444 }) do g:addToBags(id, 2) end -- 2455, 13444 : potions de mana
  -- le même objet en deux fois plus puissant, fabriqué à la main
  local function stronger(id, newId, name, sub)
    local lines = {}
    for i, l in ipairs(g.items[id].lines) do
      lines[i] = l:gsub("^(Utilise.-)(%d+)", function(before, n) return before .. (tonumber(n) * 2) end)
    end
    g:defineItem(newId, { name = name, sub = sub, lines = lines })
    g:addToBags(newId, 2)
  end
  stronger(1179, 91179, "Grand lait glacé", g.items[1179].sub)
  stronger(1251, 91251, "Grand bandage", g.items[1251].sub)
  g:login()
  eq(OrderOf(g, "Boisson"), "1179 91179", "boisson, par défaut")
  eq(OrderOf(g, "Bandage"), "1251 91251", "bandage, par défaut")
  SetOrder(g, "drink", { power = "strong" })
  eq(OrderOf(g, "Boisson"), "91179 1179", "boisson")
  eq(OrderOf(g, "Bandage"), "1251 91251", "bandage inchangé")
  SetOrder(g, "band", { power = "strong" })
  eq(OrderOf(g, "Bandage"), "91251 1251", "bandage")
  eq(OrderOf(g, "Potion de mana"), "2455 13444", "potion de mana inchangée")
  SetOrder(g, "mana", { power = "strong" })
  eq(OrderOf(g, "Potion de mana"), "13444 2455", "potion de mana")
end)

-- Textes des boutons allumés de la page d'options, dans l'ordre
local function LitButtons(g)
  local lit = {}
  for _, f in ipairs(g.frames) do
    if f.font == "GameFontHighlightSmall" then lit[#lit + 1] = f.text end
  end
  return table.concat(lit, " ")
end

test("page d'options : un seul choix allumé par réglage, et il suit les clics", function()
  local g = Game("fr")
  g:login()
  g.createSettings()
  local default = "Puissance Faible Petite"
  eq(LitButtons(g), table.concat({ default, default, default, default, default }, " "), "par défaut")
  g:click("Quantité")
  g:click("Forte")
  g:click("Grande")
  eq(LitButtons(g), table.concat({ "Quantité Forte Grande", default, default, default, default }, " "), "1re ligne changée")
end)

test("page d'options : case du bouton de la minimap", function()
  local g = Game("fr")
  g:login()
  g.createSettings()
  g:click(g.ns.L.setMinimap)
  eq(g.env.EasyFoodDB.minimap.hide, true, "décochée")
  g:click(g.ns.L.setMinimap)
  eq(g.env.EasyFoodDB.minimap.hide, false, "recochée")
end)

test("niveau gagné en combat : les macros changent à la fin du combat", function()
  local g = Game("fr")
  g.level = 20
  g.items[4599].minLevel = 21
  g:addToBags(4599, 2)
  g:login()
  has(g:macro("Nourriture"), "/run print(", "niveau 20")
  g.combat, g.level = true, 21
  g:fire("PLAYER_LEVEL_UP", 21)
  g:advance(1)
  has(g:macro("Nourriture"), "/run print(", "en combat")
  g.combat = false
  g:fire("PLAYER_REGEN_ENABLED")
  g:advance(1)
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:4599", "après le combat")
end)

------------------------------------------------------------ 3 quater. banque
section("Banque")

test("banque : jamais lue, même ouverte", function()
  local g = Game("fr", { db = { counts = { ancien = { bags = 1, bank = 2 } } } })
  g:addToBags(117, 2)
  g:addToBags(5527, 7, true)
  g:addToBags(13446, 3, true)
  g:login()
  g:fire("BANKFRAME_OPENED")
  g:bagsChanged()
  eq(next(g.env.EasyFoodDB.known), nil, "nourriture à buff de la banque")
  has(g:macro("Potion de soins"), "/run print(", "potion de la banque")
  eq(g.env.EasyFoodDB.counts, nil, "anciennes quantités effacées de la sauvegarde")
end)

------------------------------------------------------------ 3 quinquies. infobulle des macros
section("Infobulle des macros")

test("infobulle : objets dans l'ordre d'utilisation réglé, avec quantité et vie", function()
  local g = Game("fr")
  g:addToBags(117, 3)
  g:addToBags(4599, 1)
  g:login()
  local function before(a, b, what)
    local tip = g:tooltip("Nourriture")
    local i, j = tip:find(g.items[a].name, 1, true), tip:find(g.items[b].name, 1, true)
    ok(i and j and i < j, what .. " : " .. tip)
  end
  before(117, 4599, "par défaut")
  has(g:tooltip("Nourriture"), g.items[117].name .. " x3 / ", "quantité")
  has(g:tooltip("Nourriture"), " vie", "vie rendue")
  SetOrder(g, "food", { power = "strong" })
  before(4599, 117, "puissance forte")
end)

test("infobulle : EasyFood (bonus), macro vide, pas encore chargé, macro du joueur", function()
  local g = Standard()
  has(g:tooltip("Nourriture"), "Chargement", "avant le premier scan")
  g:login()
  has(g:tooltip("EasyFood"), g.items[5527].name .. " x4", "nourriture à buff")
  has(g:tooltip("EasyFood"), "Durée : 15 min", "durée")
  has(g:tooltip("Potion de mana"), "Rien dans tes sacs", "macro vide")
  eq(g:tooltip("Ma macro"), "", "macro du joueur pas touchée")
end)

test("compteur sur la case : total de tous les objets de la macro, les autres cases ne bougent pas", function()
  local g = Game("fr")
  g:addToBags(117, 3)
  g:addToBags(4599, 1)
  local function button(slot, name)
    local b = g.env.CreateFrame("CheckButton", "ActionButton" .. slot)
    b.action, b.UpdateCount, b.Count = slot, false, g.env.CreateFrame("Frame")
    g.actions[slot] = name
    return b
  end
  local food, other = button(1, "Nourriture"), button(2, "Ma macro")
  g:login()
  eq(food.Count.text, 4, "total")
  eq(other.Count.text, false, "macro du joueur")
  g:addToBags(117, 2)
  g:bagsChanged()
  eq(food.Count.text, 6, "après un changement dans les sacs")
end)

------------------------------------------------------------ 3 sexies. fenêtre de choix
section("Fenêtre de choix du buff")

-- Lignes visibles de la vraie fenêtre : clé du buff (ou "aucun") -> ligne, et leur nombre
local function WindowRows(g)
  local rows, n = {}, 0
  for _, f in ipairs(g.env.EasyFoodFrame.rows) do
    if f.shown then rows[f.entry.key or "aucun"] = f; n = n + 1 end
  end
  return rows, n
end
-- Les seules lignes marquées comme choisies
local function Chosen(g)
  local out = {}
  for key, row in pairs(WindowRows(g)) do
    eq(row.chosen.shown, row.check.shown, "fond et coche ensemble")
    if row.chosen.shown then out[#out + 1] = key end
  end
  return table.concat(out, " ; ")
end
local function KeyOf(g, id) return g.ns.BuffKeyOf(g:classify(id).label) end

test("fenêtre : une ligne par buff présent dans les sacs ; un clic choisit le buff et change la macro", function()
  local g = Game("fr")
  g:addToBags(5527, 4)
  g:addToBags(6038, 2)
  g:login()
  eq(g:macro("EasyFood"), "#showtooltip\n/use item:5527", "choix par défaut")
  g.openChoice()
  local rows, n = WindowRows(g)
  local other = KeyOf(g, 6038)
  eq(n, 3, "deux buffs et la ligne « Aucun buff »")
  eq(Chosen(g), KeyOf(g, 5527), "choix par défaut marqué")
  eq(rows[other].count.text, 2, "quantité")
  eq(rows[other].title.text, "+10 Endurance", "bonus")
  eq(rows[other].experience.text, "+5 % d'expérience", "expérience")
  eq(rows[other].details.text, "15 min  -  " .. g.items[6038].name, "durée et plat")
  eq(rows.aucun.experience.text, "", "pas d'expérience sur « Aucun buff »")
  rows[other].scripts.OnClick(rows[other])
  g:advance(0.1)
  eq(Chosen(g), other, "nouveau choix marqué")
  eq(g.env.EasyFoodDB.buff, other, "buff choisi")
  eq(g:macro("EasyFood"), "#showtooltip\n/use item:6038", "macro")
end)

test("fenêtre : bonus long (vitesse à Hyjal) : l'expérience garde sa colonne", function()
  local g = Game("fr")
  local lines = {}
  for i, l in ipairs(g.items[5527].lines) do lines[i] = l:gsub("bonus de 5 à l.-Endurance", "bonus de 15 %% à la vitesse de déplacement à Hyjal") end
  g:defineItem(267341, { name = "Plat de Hyjal", sub = g.items[5527].sub, lines = lines })
  g:addToBags(267341, 4)
  g:login()
  g.openChoice()
  local row = WindowRows(g)[g.env.EasyFoodDB.buff]
  eq(row.title.text:lower(), "+15 % vitesse de déplacement à hyjal")
  eq(row.experience.text, "+5 % d'expérience")
  eq(row.details.text, "15 min  -  Plat de Hyjal")
end)

test("fenêtre : la largeur suit le texte le plus long, tout tient, pour tous les plats et toutes les langues", function()
  for _, lang in ipairs(W.LANGS) do
    local g = Game(lang)
    local UI = g.ns.UI
    for id in pairs(g.items) do
      local item = g:classify(id)
      if item and item.kind == "buff" then g:addToBags(id, 1) end
    end
    g:login()
    g.openChoice()
    local window = g.env.EasyFoodFrame
    ok(window.width >= UI.minWidth and window.width < UI.maxWidth, lang .. " : largeur " .. window.width)
    if lang == "fr" then ok(window.width > UI.minWidth, "élargie en français") end
    for key, row in pairs(WindowRows(g)) do
      local room = row.width - UI.iconSize - 12 - UI.checkWidth
      local top = row.title:GetStringWidth()
      if row.experience.text ~= "" then top = top + UI.textGap + row.experience:GetStringWidth() end
      ok(row.title.text ~= "" and top <= room, lang .. " : bonus coupé : " .. key)
      ok(row.details:GetStringWidth() <= room, lang .. " : détails coupés : " .. key)
    end
  end
end)

test("fenêtre : largeur minimum quand tout est court, maximum quand c'est vraiment trop long", function()
  local g = Game("fr")
  g:login()
  g.openChoice()
  eq(g.env.EasyFoodFrame.width, math.max(g.ns.UI.minWidth, 7 * 40 + 122), "« Aucun buff » seul")
  g = Game("fr")
  g:defineItem(95527, { name = ("Plat au nom interminable "):rep(10), sub = g.items[5527].sub, lines = g.items[5527].lines })
  g:addToBags(95527, 1)
  g:login()
  g.openChoice()
  eq(g.env.EasyFoodFrame.width, g.ns.UI.maxWidth, "grand écran")
  g.env.UIParent.GetWidth = function() return 700 end
  g.openChoice()
  local window = g.env.EasyFoodFrame
  eq(window.width, 630, "petit écran : 90 % de sa largeur")
  eq(window.rows[1].width, 630 - 2 * g.ns.UI.padding, "les lignes suivent la fenêtre")
end)

test("fenêtre : deux plats du même buff sur une seule ligne, quantités ajoutées", function()
  local g = Game("fr")
  g:addToBags(5527, 4)
  g:defineItem(95527, { name = "Autre plat", sub = g.items[5527].sub, lines = g.items[5527].lines })
  g:addToBags(95527, 3)
  g:login()
  g.openChoice()
  local rows, n = WindowRows(g)
  eq(n, 2)
  eq(rows[KeyOf(g, 5527)].count.text, 7)
  has(rows[KeyOf(g, 5527)].details.text, g.items[5527].name .. "  -  Autre plat")
end)

test("fenêtre : ligne « Aucun buff » : plus de macro ni de rappel", function()
  local g = Standard()
  g:login()
  g.openChoice()
  local none = WindowRows(g).aucun
  none.scripts.OnClick(none)
  g:advance(0.1)
  eq(g.env.EasyFoodDB.buff, nil, "aucun buff choisi")
  eq(Chosen(g), "aucun", "ligne marquée")
  g.env.EasyFoodAPI.Message()
  eq(g:chatWith("aucun buff choisi"), 1, "message de la macro")
  g:removeFromBags(5527)
  g:bagsChanged()
  eq(g:chatWith("RAPPEL"), 0, "pas de rappel")
  local g2 = Game("fr", { db = g.env.EasyFoodDB })
  g2:addToBags(5527, 2)
  g2:login()
  eq(g2.env.EasyFoodDB.buff, nil, "choix gardé à la reconnexion")
end)

test("fenêtre : nourriture épuisée ou trop haut niveau : pas de ligne ; le buff choisi manquant est annoncé", function()
  local g = Game("fr")
  g.level = 20
  g.items[1082].minLevel = 30
  g:addToBags(5527, 4)
  g:addToBags(6038, 2)
  g:addToBags(1082, 2)
  g:login()
  g.ns.RefreshOpenUI = g.refreshChoice   -- la vraie fenêtre suit les sacs
  g.openChoice()
  local _, n = WindowRows(g)
  eq(n, 3, "1082 trop haut niveau")
  local chosen = g.env.EasyFoodDB.buff
  g:removeFromBags(next(g.env.EasyFoodDB.ids[chosen]))
  g:bagsChanged()
  local rows
  rows, n = WindowRows(g)
  eq(n, 2, "ligne retirée")
  eq(rows[chosen], nil)
  has(g.env.EasyFoodFrame.hint.text, "Plus rien dans tes sacs pour : +5 Endurance", "annonce")
  eq(g.openedChoice, 1, "ouverte toute seule : il reste un autre buff à choisir")
end)

test("fenêtre : plus de buffs que de lignes, la molette va jusqu'au bout", function()
  local g = Game("fr")
  g.ns.UI.rows = 3
  for _, id in ipairs({ 5527, 6038, 1082, 16971, 13928 }) do g:addToBags(id, 2) end
  g:login()
  g.openChoice()
  local seen, total = {}, 0
  local wheel = g.env.EasyFoodFrame.scripts.OnMouseWheel
  for _ = 1, 10 do
    local rows, n = WindowRows(g)
    eq(n, 3, "lignes affichées")
    for k in pairs(rows) do if not seen[k] then seen[k] = true; total = total + 1 end end
    wheel(nil, -1)
  end
  eq(total, 6, "5 buffs et « Aucun buff »")
end)

------------------------------------------------------------ 4. retour de Levie : infobulle lue sans la phrase du buff
section("Retour de Levie : nourriture à buff lue comme nourriture simple")

-- Infobulle tronquée de l'Ardeur de palourde géante : seulement "Rend 841 points de vie ... mangez."
local function Truncate(g, id)
  local it = g.items[id]
  it.fullLines = it.lines
  local cut = {}
  for i, l in ipairs(it.lines) do
    local pos = l:find(" Si vous passez", 1, true)
    cut[i] = pos and l:sub(1, pos - 1) or l
  end
  it.lines = cut
end
local function Restore(g, id) g.items[id].lines = g.items[id].fullLines end

test("objet déjà connu comme nourriture à buff (sauvegarde) : rattrapé", function()
  local g = Game("fr", { spellApi = "none" })
  g:addToBags(5527, 10)          -- la plus nombreuse : choisie comme buff par défaut
  g:addToBags(6038, 5)
  g:login()                      -- 1re connexion : bien lu, enregistré
  local g2 = Game("fr", { spellApi = "none", db = g.env.EasyFoodDB })
  g2:addToBags(5527, 5)
  g2:addToBags(6038, 5)
  Truncate(g2, 6038)
  g2:login()
  has(g2:macro("Nourriture"), "/run print(", "Nourriture ne doit pas prendre 6038")
  eq(g2:macro("EasyFood"), "#showtooltip\n/use item:5527", "EasyFood")
  eq(g2.ns.state.hiddenBuffs[6038] and g2.ns.state.hiddenBuffs[6038].why, "saved", "trace pour /easyfood maj")
end)

test("objet jamais vu, texte du sort disponible : rattrapé", function()
  local g = Game("fr", { spellApi = "forever" })
  g:addToBags(5527, 5)
  g:addToBags(6038, 5)
  Truncate(g, 6038)
  g:login()
  has(g:macro("Nourriture"), "/run print(", "Nourriture ne doit pas prendre 6038")
  eq(g.ns.state.hiddenBuffs[6038] and g.ns.state.hiddenBuffs[6038].why, "spell", "trace")
  ok(g.env.EasyFoodDB.ids["+10 endurance | +5 % d'expérience | 15 min"], "6038 enregistré sous son buff")
end)

test("même chose avec les anciens noms globaux (GetItemSpell)", function()
  local g = Game("fr", { spellApi = "classic" })
  g:addToBags(6038, 5)
  Truncate(g, 6038)
  g:login()
  has(g:macro("Nourriture"), "/run print(")
end)

test("objet jamais vu, sans texte du sort : corrigé par la relecture de 10 s", function()
  local g = Game("fr", { spellApi = "none" })
  g:addToBags(6038, 5)
  Truncate(g, 6038)
  g:login()
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:6038", "1re lecture fausse (attendu, rien pour la corriger)")
  Restore(g, 6038)               -- le jeu finit de charger le texte
  g:advance(10)                  -- relecture de contrôle, sans changement dans les sacs
  has(g:macro("Nourriture"), "/run print(", "Nourriture après la relecture")
end)

------------------------------------------------------------ 5. chargement au lancement
section("Chargement des objets au lancement")

test("alcool dans les sacs : pas d'attente de 20 s", function()
  local g = Game("fr")
  g:addToBags(117, 2)
  g:addToBags(2593, 1)            -- Flacon de Tawny : effet sans chiffre
  g:login()
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:117", "macros écrites dès la 1re mise à jour")
end)

test("objet pas encore chargé : on attend, puis on écrit les macros", function()
  local g = Game("fr")
  g:addToBags(117, 2)
  g.items[117].loaded = false
  g:login()
  eq(g:macro("Nourriture"), nil, "pas de macro tant que l'objet manque")
  g.items[117].loaded = true
  g:fire("GET_ITEM_INFO_RECEIVED", 117)
  g:advance(2)
  eq(g:macro("Nourriture"), "#showtooltip\n/use item:117")
end)

test("objet jamais chargé : au bout de 20 s, on fait avec", function()
  local g = Game("fr")
  g:addToBags(117, 2)
  g:addToBags(1179, 2)
  g.items[117].loaded = false
  g:login()
  g:advance(25)
  eq(g:macro("Boisson"), "#showtooltip\n/use item:1179")
end)

------------------------------------------------------------ 6. combat
section("Combat")

test("en combat : rien n'est modifié, mise à jour à la fin du combat", function()
  local g = Game("fr")
  g:addToBags(117, 2)
  g:login()
  g.combat = true
  g:addToBags(1179, 2)
  g:bagsChanged()
  has(g:macro("Boisson"), "/run print(", "pas de modification en combat")
  g.combat = false
  g:fire("PLAYER_REGEN_ENABLED")
  g:advance(1)
  eq(g:macro("Boisson"), "#showtooltip\n/use item:1179")
end)

------------------------------------------------------------ 6 bis. repas en cours
section("Déjà en train de manger ou de boire")

local EAT, DRINK = W.EAT.fr, W.DRINK.fr
local function Waits(g, name, id) eq(g:macro(name), "#showtooltip item:" .. id .. "\n/run EasyFoodAPI.Busy()", name .. " attend") end
local function Uses(g, name, id) eq(g:macro(name), "#showtooltip\n/use item:" .. id, name .. " utilisable") end

test("repas : manger bloque Nourriture, boire bloque Boisson, Mange et boit lance ce qui manque", function()
  local g = Standard()
  g:login()
  g:meal(EAT, 1113) -- sans avancer l'horloge : la macro change tout de suite
  Waits(g, "Nourriture", 1113)
  Uses(g, "Boisson", 1179)
  Uses(g, "Mange et boit", 1179)
  Uses(g, "EasyFood", 5527) -- nourriture simple : on peut passer à la nourriture à buff
  g:meal(DRINK, 1179)
  Waits(g, "Boisson", 1179)
  Waits(g, "Mange et boit", 1113)
  eq(g:macro("Potion de soins"), "#showtooltip\n/use item:5512", "les potions ne changent pas")
  eq(g:macro("Bandage"), "#showtooltip\n/use [@target,help,nodead][@player] item:1251", "ni les bandages")
  g:bagsChanged() -- l'objet mangé quitte le sac pendant le repas
  Waits(g, "Nourriture", 1113)
  g:meal()
  Uses(g, "Nourriture", 1113)
  Uses(g, "Boisson", 1179)
  eq(g:macro("Mange et boit"), "#showtooltip\n/use item:1113\n/use item:1179")
  eq(g:chatWith("erreur"), 0, "erreurs")
end)

test("repas : une nourriture à buff bloque EasyFood et Nourriture", function()
  local g = Standard()
  g:login()
  g:meal(EAT, 5527)
  Waits(g, "EasyFood", 5527)
  Waits(g, "Nourriture", 1113)
  g:meal()
  g:meal("Autre nom", 5527) -- reconnue par le numéro du sort, même si le buff a un autre nom
  Waits(g, "EasyFood", 5527)
  g:meal()
  g:meal(EAT) -- nourriture jamais vue dans les sacs : dans le doute, EasyFood attend aussi
  Waits(g, "EasyFood", 5527)
end)

test("repas : message à l'écran, pas dans le chat", function()
  local g = Standard()
  g:login()
  local before = #g.chat
  g.env.EasyFoodAPI.Busy()
  eq(g.alerts[1], g.ns.L.busy)
  eq(#g.chat, before, "rien dans le chat")
end)

test("repas : buff long (bien nourri), sans fin ou sans rapport : rien ne change", function()
  local g = Standard()
  g:login()
  local edits = g.edits
  g:meal(EAT, 5527, 900)
  g:meal(EAT, 5527, 0)
  g:meal("Intelligence des arcanes")
  Uses(g, "Nourriture", 1113)
  Uses(g, "EasyFood", 5527)
  eq(g.edits, edits, "aucune macro réécrite")
end)

test("repas : buff verrouillé par le jeu : pas d'erreur, macros normales, les autres buffs sont lus", function()
  local g = Standard()
  g:login()
  g.buffs = { { name = { secret = true }, spellId = { secret = true }, duration = { secret = true } } }
  g:fire("UNIT_AURA", "player")
  Uses(g, "Nourriture", 1113)
  g:meal(DRINK, 1179)
  Waits(g, "Boisson", 1179)
  g.env.SlashCmdList.EASYFOOD("maj")
  eq(g:chatWith("nourriture ou boisson en cours : Boisson"), 1, "diagnostic")
  eq(g:chatWith("buffs illisibles (verrouillés par le jeu) : 1"), 1, "diagnostic, buff verrouillé")
  eq(g:chatWith("erreur"), 0, "erreurs")
end)

test("repas interrompu par un combat : macros rétablies à la fin du combat", function()
  local g = Standard()
  g:login()
  g:meal(EAT, 1113)
  g.combat = true
  local edits = g.edits
  g:meal()
  eq(g.edits, edits, "rien de modifié en combat")
  g.combat = false
  g:fire("PLAYER_REGEN_ENABLED")
  Uses(g, "Nourriture", 1113)
end)

test("repas : fin jamais annoncée par le jeu : débloqué tout seul", function()
  local g = Standard()
  g:login()
  g:advance(40) -- après les relectures de contrôle du lancement, qui corrigeraient aussi
  g:meal(EAT, 1113)
  g.buffs = {}
  g:advance(g.ns.MEAL.maxLength + 2)
  Uses(g, "Nourriture", 1113)
end)

test("repas déjà en cours à la connexion (/reload) ; dernière nourriture mangée : message habituel", function()
  local g = Standard()
  g.buffs = { { name = EAT, spellId = 901113, duration = 30 } }
  g:login()
  Waits(g, "Nourriture", 1113)
  for _, id in ipairs({ 117, 4599, 1113 }) do g:removeFromBags(id) end
  g:bagsChanged()
  has(g:macro("Nourriture"), g.ns.L.emptyFood)
end)

test("repas reconnu dans toutes les langues et avec les anciennes commandes du jeu", function()
  for _, lang in ipairs(W.LANGS) do
    for _, api in ipairs({ "forever", "classic" }) do
      local g = Game(lang, { spellApi = api })
      local M = g.ns.MACRO
      g:addToBags(117, 2)
      g:addToBags(1179, 2)
      g:login()
      g:meal(W.EAT[lang])
      Waits(g, M.food, 117)
      Uses(g, M.drink, 1179)
      g:meal()
      g:meal(W.DRINK[lang])
      Uses(g, M.food, 117)
      Waits(g, M.drink, 1179)
    end
  end
end)

------------------------------------------------------------ 7. macros existantes et nettoyage
section("Macros déjà existantes")

test("macro du joueur « Bandage » : reprise, ancien contenu affiché une fois", function()
  local g = Game("fr")
  g:addMacro("Bandage", "/say test")
  g:addToBags(1251, 2)
  g:login()
  eq(g:macro("Bandage"), "#showtooltip\n/use [@target,help,nodead][@player] item:1251")
  eq(g:chatWith("existait déjà"), 1, "message")
  eq(g:chatWith("/say test"), 1, "ancien contenu affiché")
  g:bagsChanged()
  eq(g:chatWith("existait déjà"), 1, "pas de 2e message")
end)

test("écriture refusée par le jeu : pas de message « existait déjà »", function()
  local g = Game("fr")
  g:addMacro("Bandage", "/say test")
  g:addToBags(1251, 2)
  g.failEdit = true
  g:login()
  eq(g:chatWith("existait déjà"), 0)
end)

test("nouveau joueur : ses macros « Mange » et « Boit » sont gardées", function()
  local g = Game("fr")
  g:addMacro("Mange", "/say miam")
  g:addMacro("Boit", "/say glou")
  g:login()
  eq(g:macro("Mange"), "/say miam")
  eq(g:macro("Boit"), "/say glou")
end)

test("mise à niveau depuis BienNourri : BienNourri renommée, Mange supprimée, Boit renommée", function()
  local g = Game("fr")
  g:addMacro("BienNourri", "/use Bisque de tortue apaisante")
  g:addMacro("Mange", "/use Viande séchée coriace")
  g:addMacro("Boit", "/use Lait glacé")
  g:addToBags(5527, 2)
  g:login()
  eq(g:macro("BienNourri"), nil, "BienNourri")
  eq(g:macro("Mange"), nil, "Mange")
  eq(g:macro("Boit"), nil, "Boit")
  eq(g:macro("EasyFood"), "#showtooltip\n/use item:5527", "EasyFood (ancienne BienNourri)")
  ok(g:macro("Boisson"), "Boisson (ancienne Boit)")
end)

test("macro de personnage portant un de nos noms : supprimée (une fois)", function()
  local g = Game("fr")
  g:addMacro("Nourriture", "/say perso", true)
  g:login()
  eq(#g.char, 0)
end)

------------------------------------------------------------ 8. sauvegarde
section("Sauvegarde")

test("buff choisi qui suit sa nourriture vers la clé complète", function()
  local old = "+5 % d'expérience | 15 min"
  local db = { format = 3, known = { [old] = "texte" }, ids = { [old] = { [13929] = true } },
    counts = {}, buff = old, buffInit = true, macroMigration = 2 }
  local g = Game("fr", { db = db })
  g:addToBags(13929, 3)
  g:login()
  local key = g.ns.BuffKeyOf(g:classify(13929).label)
  eq(db.buff, key, "buff choisi")
  eq(db.known[old], nil, "ancienne clé fusionnée supprimée")
  eq(g:macro("EasyFood"), "#showtooltip\n/use item:13929")
end)

test("Baies de fleur-de-vent : bonus lu (« Augmente aussi votre Endurance de 10 pendant 10 min. »)", function()
  local g = Game("fr")
  local item = g:classify(11950)
  eq(item.label, "Augmente aussi votre Endurance de 10 pendant 10 min.", "texte du buff")
  eq(g.ns.BuffKeyOf(item.label), "+10 endurance | 10 min", "clé")
  eq(g.ns.BuffKeyOf(g:classify(13810).label), "+10 force | 10 min", "clé du Fruit solaire béni")
end)

test("format 3 -> 4 : l'ancienne clé (phrase entière) des baies est recalculée, le buff choisi suit", function()
  local label = "Augmente aussi votre Endurance de 10 pendant 10 min. Vous devez rester en position assise pendant que vous mangez."
  local old = label:lower() .. " | 10 min"
  local db = { format = 3, known = { [old] = label }, ids = { [old] = { [11950] = true } },
    counts = { [old] = { bags = 12, bank = 0 } }, buff = old, buffInit = true, macroMigration = 2 }
  local g = Game("fr", { db = db })
  g:addToBags(11950, 12)
  g:login()
  local key = "+10 endurance | 10 min"
  eq(db.buff, key, "buff choisi")
  ok(db.known[old] == nil, "l'ancienne clé est restée")
  eq(db.known[key], "Augmente aussi votre Endurance de 10 pendant 10 min.", "texte du buff")
  eq(g:macro("EasyFood"), "#showtooltip\n/use item:11950")
end)

test("format 2 -> 4 : clés longues raccourcies, buffs de même effet fusionnés, position de la minimap reprise", function()
  local label = Game("fr"):classify(5527).label
  local a, b = label:lower(), label:lower() .. " (ancien)"
  local db = { format = 2, known = { [a] = label, [b] = label }, ids = { [a] = { [5527] = true }, [b] = { [3729] = true } },
    counts = { [a] = { bags = 1, bank = 8 }, [b] = { bags = 2, bank = 3 } }, buff = b, buffInit = true, minimapAngle = 400 }
  local g = Game("fr", { db = db })
  g:addToBags(5527, 10)
  g:login()
  local key = "+5 endurance | +5 % d'expérience | 15 min"
  eq(db.buff, key, "buff choisi gardé")
  ok(db.ids[key][5527] and db.ids[key][3729], "objets des deux anciennes clés")
  eq(next(db.known, next(db.known)), nil, "un seul buff")
  eq(db.minimap.angle, 40, "position de la minimap")
  eq(g:macro("EasyFood"), "#showtooltip\n/use item:5527")
end)

test("sauvegarde du personnage principal (format 3) relue sans perte", function()
  local key = "+5 endurance | +5 % d'expérience | 15 min"
  local db = { format = 3, known = { [key] = "Si vous passez au moins 10 s à manger..." },
    ids = { [key] = { [5527] = true, [3729] = true } }, counts = {}, buff = key, buffInit = true,
    minimap = { angle = 349, hide = false }, macroMigration = 2 }
  local g = Game("fr", { db = db })
  g:addToBags(5527, 10)
  g:login()
  eq(db.buff, key)
  eq(g:macro("EasyFood"), "#showtooltip\n/use item:5527")
end)

------------------------------------------------------------ 9. divers
section("Divers")

test("recette : jamais utilisée", function()
  local g = Game("fr")
  local bisque = g.items[5527]
  g:defineItem(99001, { name = "Recette : Palourdes gobelines", class = 9, sub = 0,
    lines = { "Recette : Palourdes gobelines", bisque.lines[#bisque.lines - 1] } })
  eq(g:classify(99001), nil)
end)

test("langue anglaise : un texte manquant donne nil, pas d'erreur", function()
  local g = Game("en")
  eq(g.ns.L.thisKeyDoesNotExist, nil)
end)

test("toutes les langues ont les mêmes textes que l'anglais", function()
  local en = Game("en").ns.L
  for _, lang in ipairs(W.LANGS) do
    local L = Game(lang).ns.L
    for k in pairs(en) do ok(rawget(L, k) ~= nil, lang .. " : texte manquant " .. k) end
  end
end)

test("/easyfood maj : diagnostic sans erreur", function()
  local g = Standard()
  g:login()
  g.env.SlashCmdList.EASYFOOD("maj")
  ok(g:chatWith("vérification par le sort de l'objet : active") == 1, "ligne de vérification par le sort")
  eq(g:chatWith("erreur"), 0, "erreurs")
end)

test("/easyfood dump : affiche la nourriture à buff, pas le reste ; message si rien", function()
  local g = Standard()
  g:login()
  g.env.SlashCmdList.EASYFOOD("dump")
  eq(g:chatWith("dump : "), 1, "un seul objet")
  ok(g:chatWith("Si vous passez au moins") >= 1, "texte de l'infobulle")
  g:removeFromBags(5527)
  g.env.SlashCmdList.EASYFOOD("dump")
  eq(g:chatWith("dump : rien à afficher"), 1)
end)

test("macro EasyFood sans nourriture : message clair", function()
  local g = Standard()
  g:login()
  g:removeFromBags(5527)
  g:bagsChanged()
  eq(g:macro("EasyFood"), "/run EasyFoodAPI.Message()")
  eq(g.openedChoice, 0, "aucun autre buff à choisir : la fenêtre ne s'ouvre pas")
  g.env.EasyFoodAPI.Message()
  ok(g:chatWith("il te manque la nourriture du buff choisi") >= 1, "message")
end)

test("option « ouvrir la fenêtre » décochée : message dans le chat, pas de fenêtre", function()
  local g = Standard()
  g:addToBags(6038, 2)            -- un autre buff à choisir : sans l'option, la fenêtre s'ouvrirait
  g:login()
  g.createSettings()
  g:click(g.ns.L.setAutoOpen)
  eq(g.env.EasyFoodDB.autoOpen, false, "réglage")
  g:removeFromBags(5527)
  g:bagsChanged()
  eq(g.openedChoice, 0, "fenêtre")
  eq(g:chatWith("RAPPEL"), 1, "message dans le chat")
  -- réglage gardé à la reconnexion
  local g2 = Game("fr", { db = g.env.EasyFoodDB })
  g2:addToBags(6038, 2)
  g2:login()
  eq(g2.openedChoice, 0, "fenêtre après reconnexion")
end)

test("macro EasyFood sans nourriture : piste « texte changé » une seule fois par session", function()
  local g = Standard()
  g:login()
  g:removeFromBags(5527)
  g:bagsChanged()
  g.env.EasyFoodAPI.Message()
  g.env.EasyFoodAPI.Message()
  eq(g:chatWith("il te manque la nourriture du buff choisi") >= 2, true, "message à chaque clic")
  eq(g:chatWith("Le texte de l'infobulle a peut-être changé"), 1, "piste donnée une fois")
end)

test("reconnexion : les macros déjà à jour ne sont pas réécrites", function()
  local g = Standard()
  g:login()
  ok(g.edits > 0, "macros créées à la 1re connexion")
  local g2 = Game("fr", { db = g.env.EasyFoodDB })
  g2.acc, g2.bags = g.acc, g.bags
  g2:login()
  g2:advance(40) -- relectures de contrôle comprises
  eq(g2.edits, 0, "aucune réécriture")
  -- /easyfood maj réécrit tout, exprès
  g2.env.SlashCmdList.EASYFOOD("maj")
  ok(g2.edits > 0, "/easyfood maj réécrit les macros")
end)

test("EasyFoodAPI.Update : passe devant la mise à jour prévue 3 s après la connexion", function()
  local g = Standard()
  g:fire("PLAYER_LOGIN")
  g.env.EasyFoodAPI.Update()
  g:advance(0.1)
  ok(g:macro("Nourriture") ~= nil, "macros écrites tout de suite")
  local edits = g.edits
  g:advance(5)
  eq(g.edits, edits, "l'ancienne minuterie ne refait rien de plus")
end)

------------------------------------------------------------ résultat
print(string.format("\n%d tests réussis, %d échoués", passed, failed))
if failed > 0 then
  print("Échecs :")
  for _, n in ipairs(failures) do print("  - " .. n) end
  os.exit(1)
end
