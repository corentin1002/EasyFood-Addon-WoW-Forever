# Historique des changements — EasyFood (anciennement BienNourri)

Chaque entrée dit **ce qui a été demandé ou constaté en jeu**, **pourquoi ça se produisait** et **ce qui a été
changé**. Les plus récentes en haut. Toutes les modifications du 28/11/2026 ont été faites avec Claude (Claude
Code) à partir de la version d'origine ; elles ont été testées en jeu au fur et à mesure par l'utilisateur
(`/reload`, et relance de WoW quand nécessaire).

---

## 02/01/2027 — « Ça marche en jeu, on peut faire la release 1.3.0 » : version 1.3.0 publiée

- **Version 1.3.0** (étiquette git `v1.3.0`), envoyée sur GitHub et CurseForge par l'Action de publication.
- Contenu : l'entrée du 02/01/2027 ci-dessous (un 2e clic pendant un repas ne gâche plus rien).

## 02/01/2027 — « Pas mal ça de vérifier qu'on est déjà en train de manger / boire, on peut l'intégrer ? »

- Idée venue de l'addon ConjureMage, envoyé par Levie.
- **Changement** : un 2e clic pendant un repas ne gâche plus rien. Un message s'affiche au milieu de l'écran (« Tu es déjà
  en train de manger ou de boire. »), et la macro redevient normale dès que le repas s'arrête.
  - Nourriture attend si tu manges, Boisson attend si tu bois ;
  - Mange et boit ne lance que ce qui n'est pas déjà en cours ;
  - EasyFood attend pendant une nourriture à buff, mais reste utilisable pendant une nourriture simple.
- En combat, rien ne change : on ne peut ni manger ni boire, et les macros sont rétablies à la fin du combat.
- Si le jeu verrouille ces buffs pour les addons, les macros marchent comme avant ; `/easyfood maj` le dit.
- Limite : deux clics presque en même temps (avant que le jeu affiche le buff) peuvent encore utiliser deux objets.
- Côté code : `ns.ReadMeal` et `ns.Busy` (`Buffs.lua`), `ns.RefreshMeal` (`Update.lua`), événement `UNIT_AURA`, réglages
  `ns.MEAL`. Le nom des buffs est demandé au jeu (sorts 433 et 430) : rien à traduire. Sauvegarde : pas de changement.
- Testé hors du jeu (9 tests ajoutés, dans les 9 langues), confirmé en jeu le 02/01/2027 (« ça marche en jeu »).

## 01/01/2027 — « Ça a l'air bien, on peut faire une release » : version 1.2.0 publiée

- **Version 1.2.0** (étiquette git `v1.2.0`), envoyée sur GitHub et CurseForge par l'Action de publication.
- Contenu : les entrées du 01/01/2027 ci-dessous (fenêtre de choix refaite, ordre d'utilisation réglable par type,
  objets de trop haut niveau ignorés, option d'ouverture automatique, banque plus lue).
- Fenêtre de choix vue en jeu par Matsu. Le niveau requis n'a été testé que hors du jeu.

## 01/01/2027 — « Adapter la largeur de la fenêtre si jamais ça tient pas ? »

- **Changement** : la fenêtre de choix mesure ses textes et prend la largeur de la ligne la plus longue (400 au minimum,
  720 au maximum ; au-delà, le texte est encore coupé). Marche aussi avec plusieurs plats pour le même buff.
- « Si ça dépasse de l'écran, c'est pas bien » : la largeur ne dépasse jamais 90 % de celle de l'écran. La taille des
  lettres ne change pas, pour rester lisible.
- Côté code : `FitWidth` dans `ChoiceUI.lua`, limites dans `ns.UI`.
- Testé hors du jeu (dans les 9 langues), vu en jeu le 01/01/2027 (« ça a l'air bien »).

## 01/01/2027 — « La ligne dorée est parfois trop longue » (fenêtre de choix)

- **Cause** : le bonus et l'expérience étaient sur la même ligne. Avec un bonus long (« +15 % Vitesse de déplacement à
  Hyjal, +5 % d'expérience »), le texte doré ne tenait pas et la fin était coupée.
- **Premier essai** : l'expérience en petit sous le bonus. Refusé : « moins visible, il faut trouver une autre présentation ».
- **Changement** : le bonus est à gauche en doré, l'expérience à droite en vert, **de la même taille**, dans sa propre
  colonne. On voit tout de suite quels plats donnent de l'expérience. En petit dessous : la durée et le nom du plat.
  La fenêtre est plus large (500 au lieu de 400).
- Côté code : `ns.ShortBonus` donne aussi l'expérience à part (`experience`) ; les clés des buffs ne changent pas.
- Testé hors du jeu (2 tests ajoutés), vu en jeu le 01/01/2027 (« ça a l'air bien »).

## 01/01/2027 — « La bouffe en banque, on s'en fiche un peu » : la banque n'est plus lue

- **Changement** : l'addon ne regarde plus que les sacs. Le rappel ne dit plus « Il t'en reste 7 en banque ».
- Côté code : événements de la banque, `ns.CountsFor` et constantes de la banque retirés (moins de code à entretenir).
- Sauvegarde : le champ `counts` (quantités) est effacé tout seul ; rien d'autre ne change.
- Testé hors du jeu, **pas encore testé en jeu**.

## 01/01/2027 — « Faudrait refondre la fenêtre pour choisir les buffs, c'est pas ergonomique du tout »

- **Cause** : trois lignes visibles seulement, des cases à cocher avec plusieurs lignes de texte, et surtout une liste
  pleine de buffs dont tu n'as plus la nourriture (« celle qu'on a plus, on s'en fiche un peu »).
- **Changement** : la fenêtre `/easyfood` est refaite :
  - elle montre **seulement les buffs dont la nourriture est dans tes sacs** et utilisable à ton niveau ;
  - une ligne par buff : icône avec la quantité, bonus, durée et noms des plats ; l'infobulle du plat au survol ;
  - **un clic n'importe où sur la ligne** choisit le buff, tout de suite ; le choix est en doré avec une coche ;
  - dernière ligne « Aucun buff » pour ne rien manger (avant : décocher) ; plus de bouton « Valider » ;
  - 8 lignes visibles, la barre de défilement n'apparaît qu'au-delà ; les lignes ne changent pas de place au clic.
- Buff choisi dont tu n'as plus la nourriture : il est annoncé en rouge en haut de la fenêtre.
- La fenêtre ne s'ouvre plus toute seule quand il n'y a aucun autre buff à choisir dans tes sacs (le rappel reste).
- Côté code : `ChoiceUI.lua` réécrit, `ns.UI` simplifié, `ns.OpenChoiceUI()` sans paramètre. Textes refaits dans les 8 langues.
- Sauvegarde : pas de changement, le buff choisi est gardé. Testé hors du jeu, vu en jeu le 01/01/2027 (« ça a l'air bien »).

## 01/01/2027 — « T'as couvert tous les tests ? »

- **Rien ne change dans l'addon**, seulement les tests hors du jeu (611 → 623).
- Ajoutés : banque, infobulle et compteur des macros, fenêtre de choix (clic, défilement, décocher), choix allumés dans le
  tableau des options, chaque type avec son propre ordre, niveau gagné en combat, `/easyfood dump`, sauvegardes au format 2.
- Aucun bug trouvé. Dix pannes mises exprès dans une copie du code ont toutes été détectées par les tests.
- Toujours pas testés : l'apparence, le bouton de la minimap et les vraies réactions du jeu.

## 01/01/2027 — « La priorité qui boucle en cliquant dessus, pas hyper ergonomique et pas très clair »

- **Cause** : un seul bouton par type faisait défiler trois ordres tout faits. On ne voyait pas les autres choix, et la
  puissance et la quantité étaient mélangées.
- **Changement** : dans les options, « Ordre d'utilisation » est maintenant un tableau, une ligne par type. Tous les choix
  sont visibles et le choix actif est allumé :
  - **Priorité** : Puissance ou Quantité (ce qui décide en premier ; l'autre départage en cas d'égalité) ;
  - **Puissance** : Faible ou Forte d'abord ;
  - **Quantité** : Petite ou Grande d'abord (« Grande » est nouveau) ;
  - **Avant tout** : case « Invoqué » (nourriture, boisson) ou « Pierre de soins » (potions de soins).
- Réglages par défaut : les mêmes qu'avant (puissance faible, puis petite quantité ; invoqué et pierre de soins avant tout).
- Côté code : `ns.ORDER_CHOICES` remplace `ns.ORDER_RULES` / `ns.ORDER_NAMES` (`Config.lua`) ; tableau dans `Options.lua`.
- Sauvegarde : `order` contient maintenant `first`, `power`, `count`, `special`. L'ancien réglage (jamais publié) n'est pas
  repris : à refaire si tu l'avais changé.
- Testé hors du jeu, **pas encore testé en jeu** (apparence du tableau à vérifier).

## 01/01/2027 — Pouvoir couper l'ouverture automatique de la fenêtre de choix

- **Changement** : nouvelle case dans Options > AddOns > EasyFood : « Ouvrir la fenêtre de choix quand il manque la
  nourriture du buff ». Décochée, il n'y a plus que le rappel dans le chat. Cochée par défaut, comme avant.
- Côté code : `EasyFoodDB.autoOpen`, lu dans `ns.Update`. Textes ajoutés dans les 8 fichiers de langue.
- Sauvegarde : nouveau champ `autoOpen`, rempli tout seul.
- Testé hors du jeu (1 test ajouté), **pas encore testé en jeu**.

## 01/01/2027 — « Il faudrait un ordre de priorité par type, qu'on puisse configurer dans les réglages »

- **Changement** : dans Options > AddOns > EasyFood, nouvelle partie « Ordre d'utilisation ». Pour chaque type
  (nourriture, boisson, potion de mana, potion de soins, bandage), un bouton change l'ordre :
  - du moins puissant au plus puissant (comme avant, réglage par défaut) ;
  - du plus puissant au moins puissant ;
  - ce dont tu as le moins d'abord.
- Une case par type garde ou retire la priorité : « Invoqué (mage) d'abord » (nourriture, boisson) et « Pierre de soins
  d'abord » (potions de soins). Cochées par défaut, comme avant.
- « Mange et boit » suit l'ordre de Nourriture et de Boisson. La macro EasyFood ne change pas (ordre des sacs).
- Page d'options : « Choisir la nourriture » et « Mettre à jour les macros » sont maintenant côte à côte.
- Côté code : règles dans `Config.lua` (`ns.ORDER_RULES`, `ns.ORDER_TYPES`), un seul tri dans `Scan.lua`
  (`SortByChoice`). Textes ajoutés dans les 8 fichiers de langue (traductions sans relecture d'un natif).
- Sauvegarde : nouveau champ `order`, rempli tout seul ; rien d'autre ne change.
- Testé hors du jeu (6 tests ajoutés, clics sur la page d'options compris), **pas encore testé en jeu**.

## 01/01/2027 — Les objets de trop haut niveau sont ignorés

- **Constaté en relisant le code** (pas en jeu) : l'addon ne regardait pas le niveau requis. Une eau ou une pierre de
  soins donnée par un joueur de plus haut niveau passait en premier, et la macro restait bloquée dessus alors qu'une
  autre boisson ou potion était utilisable.
- **Changement** : un objet dont le niveau requis dépasse le tien n'est plus utilisé par les macros. Il revient tout
  seul quand tu as le niveau (les macros sont refaites quand tu montes de niveau).
- Nourriture à buff trop haut niveau : elle reste dans la fenêtre de choix, et le message dit quel niveau il faut.
- `/easyfood maj` affiche les objets ignorés pour cette raison.
- Côté code : `ns.TooHighLevel` (`Core.lua`), `scan.tooHigh` (`Scan.lua`), événement `PLAYER_LEVEL_UP`. Si le jeu ne
  donne pas le niveau du personnage, rien n'est écarté.
- Sauvegarde : pas de changement. Testé hors du jeu (4 tests ajoutés), **pas encore testé en jeu**.

## 30/12/2026 — « Si on a plus de 80 % de vie ou de mana, le clic pour boire et manger ne doit pas faire l'action en trop » : impossible, essai retiré

**Rien ne change dans l'addon** : « Mange et boit » mange et boit à chaque clic, comme dans la 1.1.0.

- **Cause** : WoW Forever verrouille la vie et le mana pour les addons. Un addon peut les afficher, mais pas les
  comparer à 80 %. Vérifié en jeu le 30/12/2026 avec `issecretvalue` : « vie true, mana true » (`true` = verrouillé).
  Aucune condition de macro ne teste la vie ou le mana non plus.
- **Et les addons qui affichent la vie, comme Grid2 ?** Lu dans son code : il passe la valeur verrouillée au jeu, qui
  dessine la barre et choisit la couleur. Grid2 ne sait pas lui-même combien il reste de vie.
- **Un bouton de l'addon à la place des macros** : même blocage, il recevrait la même valeur verrouillée.
- **Relire ce qui est affiché pour faire le calcul** : verrouillé aussi. Vérifié en jeu avec la longueur d'une barre de
  vie (« barre true »).
- **Essayé le 29/12/2026, puis retiré** : ne pas boire au-dessus d'un seuil de mana réglable dans les options, et deviner
  « vie pleine » quand elle ne remonte plus (« c'est du bricolage »). Jamais publié.
- Sauvegarde : le format ne change pas. Un réglage `fullPercent` peut rester dans celle de la machine d'essai : l'addon
  ne le lit plus.

## 13/12/2026 — « go » : version 1.1.0 publiée par l'Action

- **Version 1.1.0** publiée (commit « EasyFood 1.1.0 », étiquette git `v1.1.0`) : première version envoyée par
  l'Action de publication, qui a fonctionné du premier coup (tests verts, version de jeu 1.60.1 trouvée).
- Release GitHub « EasyFood 1.1.0 » avec `EasyFood-v1.1.0.zip` (25 fichiers dans `EasyFood/`, dont les 3 nouvelles
  langues) ; fichier CurseForge « EasyFood 1.1.0 », type Release, n° 10271603.
- Contenu : les entrées du 13/12/2026 ci-dessous (nouvelles langues, message de la macro EasyFood, macros non
  réécrites à la connexion, potion espagnole). **Pas encore testé en jeu.**

## 13/12/2026 — « Mets en place la publication automatique d'EasyFood sur GitHub et CurseForge, comme pour TankTrail »

Rien ne change dans l'addon lui-même (ni le jeu, ni la sauvegarde). Pas encore essayé : la première version
publiée par ce moyen le dira.

- **Publier une version = pousser une étiquette git `v<version>`.** Une GitHub Action
  (`.github/workflows/release.yml`, reprise de celle de TankTrail) fait le reste :
  - elle refuse de publier si l'étiquette ne correspond pas au `## Version:` du `.toc`, s'il manque l'entrée de la
    version dans `CHANGELOG-EN.md`, ou si les tests hors du jeu échouent (en plus de TankTrail, comme le faisait
    `tools\package.ps1`) ;
  - elle fabrique `EasyFood-v<version>.zip`, avec exactement les mêmes fichiers que `tools\package.ps1` (vérifié
    sur la 1.0.2 : 22 fichiers identiques) ;
  - elle crée la release GitHub « EasyFood <version> » et envoie le fichier sur CurseForge (projet 1844780) :
    nom « EasyFood <version> », version de jeu 1.60.1, type Release (bêta ou alpha pour une étiquette
    `-beta…` / `-alpha…`), journal = l'entrée anglaise de `CHANGELOG-EN.md`. Elle échoue si CurseForge ne
    renvoie pas de numéro de fichier.
- Pas le BigWigs Packager : il nommerait le fichier « v1.1.0 » sur CurseForge. `.pkgmeta` n'est donc plus utilisé
  (gardé pour mémoire) ; `tools\package.ps1` reste la solution de secours.
- `CLAUDE.md` : procédure « Publier une version » réécrite.
- **Version 1.1.0 préparée** (publiée ensuite, voir l'entrée au-dessus) : `## Version: 1.1.0` dans le `.toc` et entrée `## 1.1.0` de
  `CHANGELOG-EN.md` (nouvelles langues, message de la macro EasyFood, macros non réécrites à la connexion,
  potion espagnole). L'étiquette `v1.1.0` sera poussée sur demande, après le test en jeu.

## 13/12/2026 — « Tu vois quelque chose à améliorer ? » (revue, puis « fais tout sauf la publication »)

Pas encore testé en jeu. Banque : rien de changé (« répertorier la nourriture dans la banque n'a aucun intérêt »).

- **Message de la macro EasyFood moins alarmant** : quand la nourriture du buff choisi manque, chaque clic
  affichait aussi « Si tu as pourtant la nourriture dans tes sacs : … le texte de l'infobulle a peut-être
  changé ». Le plus souvent, il n'y a simplement plus de nourriture : cette phrase ne s'affiche plus qu'**une fois
  par session**. Le message « il te manque la nourriture du buff choisi » revient toujours à chaque clic.
- **Les macros ne sont plus réécrites à chaque connexion.**
  - *Cause* : le jeu ne relit pas l'icône d'une macro de façon fiable ; l'addon se souvenait de la dernière icône
    posée, mais seulement pendant la session. À la connexion, il ne savait rien et réécrivait les 7 macros.
  - *Changement* : cette icône est gardée dans la sauvegarde (nouveau champ `macroIcons`, ajouté tout seul, rien à
    faire). `/easyfood maj` réécrit toujours tout, exprès.
- **`EasyFoodAPI.Update()` agit tout de suite** : si une mise à jour était déjà prévue plus tard (ex. 3 s après la
  connexion), une demande immédiate était ignorée. Maintenant la demande la plus pressée passe devant (l'autre est
  abandonnée).
- **Trois nouvelles langues : russe, coréen, chinois traditionnel** (`Locales\ru.lua`, `ko.lua`, `tw.lua`), les
  dernières langues officielles de WoW Forever. Textes des infobulles relevés sur Wowhead (données WoW Forever),
  noms des macros et messages traduits, **pas vérifiés en jeu ni relus par un joueur de ces langues**. Noms des
  macros : russe « Еда, Питьё, Ем и пью, Мана, Лечение, Бинты » ; coréen « 음식, 음료, 음식과 음료, 마나 물약,
  치유 물약, 붕대 » ; chinois « 食物, 飲料, 食物和飲料, 法力藥水, 治療藥水, 繃帶 ».
  Particularités : en russe, le jeu ne met pas le cyrillique en minuscules (mots écrits sous les deux formes) ;
  dans ces trois langues la caractéristique est avant la valeur (« 체력이 5만큼 »).
- **Espagnol (ES) : potion de rajeunissement mineure** rangée par erreur en potion de mana.
  - *Cause* : le texte dit « 90 al 150 p. de maná y 90 al 150 **de salud** », sans le « p. » attendu : la vie
    n'était pas vue.
  - *Changement* : « de salud » après un nombre est reconnu ; la potion (vie + mana) est ignorée comme ailleurs.
- `.toc` modifié et nouveaux fichiers : **relancer WoW**.
- Côté tests : 600 tests (9 langues). Nouveaux tests : piste « texte changé » une fois, pas de réécriture à la
  reconnexion, `EasyFoodAPI.Update` prioritaire, potions vie + mana jamais rangées en potion de soins ou de mana.

## 09/12/2026 — « On fait une release mineure »

- **Version 1.0.2** publiée (`## Version:` du `.toc`, étiquette git `v1.0.2`) : un seul correctif, celui de
  l'entrée du 09/12/2026 ci-dessous (Baies de fleur-de-vent). Journal anglais pour les joueurs : `CHANGELOG-EN.md`.
- Zip fabriqué par `tools\package.ps1` ; release GitHub créée. CurseForge : à mettre en ligne à la main.
- `.toc` modifié : **relancer WoW**.

## 09/12/2026 — « C'est mal parsé » (Baies de fleur-de-vent dans la fenêtre de choix)

Constaté en jeu : dans la fenêtre de choix, le buff des Baies de fleur-de-vent s'affichait comme la phrase
entière « Augmente aussi votre Endurance de 10 pendant 10 min. Vous devez rester en position assise pendant que
vous mangez. » au lieu de « +10 Endurance ».

- **Cause** : deux choses.
  1. Le bonus n'était lu que dans la tournure « bonus de 10 à l'Endurance ». Ici le jeu écrit « Augmente aussi
     votre Endurance de 10 » (la caractéristique avant le chiffre) : rien n'était reconnu, donc la phrase était
     affichée telle quelle. (Le Fruit solaire béni avait le même défaut.)
  2. Sur cet objet, la phrase « Vous devez rester en position assise… » vient **après** celle du bonus, et on
     gardait tout jusqu'à la fin de la ligne.
- **Changement** : la fenêtre affiche maintenant « +10 Endurance », durée 10 min (et « +10 force » pour le Fruit
  solaire béni). Côté code : nouveau réglage `bonusAfter` dans les fichiers de langue (caractéristique avant la
  valeur), essayé seulement si `bonus` ne trouve rien ; `DurationBuffLabel` (`Parse.lua`) s'arrête à la fin de la
  phrase du bonus. Fait aussi pour l'anglais, l'allemand, l'espagnol (ES et MX) et le portugais, d'après les
  textes Wowhead de ces deux objets.
- **Sauvegarde : format 4.** La clé de ces buffs change (la phrase entière devient « +10 endurance | 10 min »).
  La migration est automatique au premier lancement, et le buff choisi est conservé.
- Tests : Baies de fleur-de-vent (11950) ajoutées aux infobulles de test, 2 nouveaux tests (lecture du bonus,
  migration). 402 tests verts. **Testé en jeu** par Matsu le 09/12/2026 (français).

## 01/12/2026 — « On fait une release, c'est que du fixe, donc je dirais 1.0.1 »

- **Version 1.0.1** publiée (`## Version:` du `.toc`, étiquette git `v1.0.1`) : correctifs seulement, ceux des
  entrées du 01/12/2026 ci-dessous. Journal anglais pour les joueurs : `CHANGELOG-EN.md`.
- Zip fabriqué par `tools\package.ps1` ; release GitHub créée. CurseForge : à mettre en ligne à la main.
- `.toc` modifié : **relancer WoW**.

## 01/12/2026 — « Ajoute aussi dans les docs la procédure pour packager l'addon »

- `CLAUDE.md` : nouvelle section **« Publier une version »**, étape par étape : tests, numéro de version,
  journaux (`CHANGELOG-EN.md` pour les joueurs), commit et étiquette, zip, vérification, push, mise en ligne
  sur GitHub et CurseForge.
- Nouveau script `tools\package.ps1` : fabrique `EasyFood-v<version>.zip` depuis l'étiquette git (copie propre,
  sans les modifications en cours). Il vérifie l'étiquette, la version du `.toc` et le journal anglais, lance
  les tests et refuse de continuer s'ils échouent, puis affiche le contenu du zip. Essayé sur la 1.0.0 : 22
  fichiers, dossier `EasyFood/` à la racine.
- `tools` exclu du paquet publié (`.pkgmeta`). Aucun changement de l'addon lui-même.

## 01/12/2026 — « Rédige des tests pour simuler »

- Nouveau dossier `tests\` : une simulation du jeu (sacs, infobulles, macros, horloge, combat) qui fait tourner
  le vrai code de l'addon, avec les vraies infobulles WoW Forever de ~60 objets dans les 6 langues.
- Une centaine de vérifications : classement de chaque objet dans chaque langue, clés des buffs déjà
  sauvegardées (ne doivent pas changer), contenu des 7 macros, retour de Levie (nourriture à buff lue de
  travers), chargement au lancement, alcool, combat, macros déjà existantes, mise à niveau depuis BienNourri,
  sauvegarde, diagnostic.
- À lancer avec LuaJIT (`luajit tests/run.lua`). Aucun changement de l'addon lui-même : le dossier `tests` n'est
  ni copié dans le jeu, ni dans le zip, ni dans le paquet publié (`.pkgmeta`).
- Lancés le 01/12/2026 : **394 tests réussis**. Les 7 échecs du premier lancement venaient des tests eux-mêmes
  (le Calmar grillé et la Perche fumée donnent le même buff sur WoW Forever ; quantités égales dans un
  scénario), pas de l'addon. Contrôle : en remettant exprès deux anciens bugs (« eat » en anglais, « 5 % » en
  français), 8 tests échouent ; ils repassent une fois le code remis.

## 01/12/2026 — Revue complète du code (Claude Fable), corrections faites par Claude Opus

Revue de tout le code par une 2e IA, plan de correction validé par Matsu. Pas de changement du format de la
sauvegarde ni du nettoyage des macros. **Pas encore testé en jeu.** `.toc` modifié : **relancer WoW**.

**Bugs corrigés**
- **Le buff par défaut n'était jamais choisi tout seul en français** (nouveau personnage). Cause : le jeu écrit
  « 5 % » avec une espace insécable, que la recherche ne reconnaissait pas. Le texte est maintenant normalisé, et
  le pourcentage lu comme un nombre (« 15 % » n'est plus pris pour « 5 % »).
- **Anglais : « Greater Healing Potion » était prise pour de la nourriture** (et « Greater Mana Potion » ignorée).
  Cause : l'addon cherchait « eat », qui est aussi dans « gr**eat**er ». Il cherche maintenant « while eating » /
  « while drinking ».
- **Des buffs différents s'affichaient sur une seule ligne** « +5 % d'expérience » dans la fenêtre de choix.
  Cause : certains bonus n'étaient pas lus (fr « bonus de 22 **aux** dégâts des sorts », « bonus de 1 % aux
  chances de coup critique » ; es « recibirás… » ; bonus en % dans toutes les langues). Ils sont lus maintenant.
  Le buff choisi suit tout seul la nourriture vers sa ligne complète : la macro EasyFood mange la même chose
  qu'avant. L'ancienne ligne fusionnée peut rester un moment dans la fenêtre (« aucun dans tes sacs »).
- **20 s d'attente à chaque connexion avec de l'alcool dans les sacs** (macros pas mises à jour pendant ce
  temps). Cause : l'addon croyait l'objet « pas encore chargé » parce que son effet n'a pas de chiffre. Un effet
  « Utiliser : … » avec du texte suffit maintenant.

**Sécurités ajoutées**
- Nourriture à buff (retour de Levie, voir l'entrée suivante) : 2 relectures des sacs, 10 s et 30 s après la
  connexion ; `/easyfood maj` dit si la vérification par le sort de l'objet est active, et liste les nourritures
  à buff « rattrapées » (preuve que le bug s'est produit).
- **Nourritures à buff écrites autrement** (Fruit solaire béni, Lait de poule) : une nourriture dont l'effet
  dure des minutes est rangée avec les nourritures à buff, plus jamais dans Nourriture. Pas les boissons, exprès
  (l'eau de source d'Alterac reste une boisson).
- **Macro du joueur qui porte déjà un de nos noms** (ex. « Bandage ») : EasyFood la reprend toujours, mais
  affiche une fois son ancien contenu dans le chat pour qu'on puisse le recréer sous un autre nom.
- Les macros « Mange », « Boit » ne sont supprimées / renommées que si la macro « BienNourri » de l'ancien addon
  existe encore : un nouveau joueur garde les siennes.
- Erreurs sans gravité : plus d'erreur perdue en silence, chacune notée une fois pour `/easyfood maj` ; la
  fenêtre de choix ne peut plus bloquer la mise à jour des macros.

**Nettoyage** : textes et réglages sortis du code vers `Config.lua` et les fichiers de langue (séparateur « : »,
5 % par défaut, corps provisoire des macros), code inutile retiré (`ns.LOCALE`, `mentionAlt = nil`), note
portugais du Portugal dans le `.toc`, « Punkte » retiré des bonus allemands.

**Pas changé, exprès** : consommables des champs de bataille (choix des auteurs) ; potion de régénération
majeure rangée en potion de mana en français et en espagnol (elle rend bien du mana).

## 01/12/2026 — Retour de Levie : « la macro Nourriture (ou Mange et boit) mange parfois une nourriture à buff »

Constaté : avec une nourriture à buff choisie (puissance d'attaque + 5 % d'expérience), la macro Nourriture ou
Mange et boit mangeait parfois une **autre nourriture à buff** des sacs (ex. +10 Endurance, 841 points de vie),
ce qui remplaçait le buff « Bien nourri » voulu.

- **Cause (hypothèse, le bug n'a pas été reproduit)** : au lancement du jeu, l'infobulle d'une nourriture à buff
  peut être lue une fois **sans** sa phrase « Si vous passez au moins 10 s à manger… Bien nourri » (sur WoW
  Forever, l'effet de ces objets est fait de plusieurs sorts, chargés à part). L'addon voyait alors une
  nourriture simple, **gardait cette lecture en mémoire pour toute la session** et la mettait dans la macro
  Nourriture. Le bug n'arrive que s'il n'y a pas de nourriture simple moins puissante dans les sacs (la macro
  prend la moins puissante d'abord), d'où le « parfois ».
- **Changement** : les macros Nourriture et Mange et boit n'utilisent plus que de la nourriture **sans** buff
  « Bien nourri » :
  1. l'infobulle d'une nourriture ou boisson simple **n'est plus gardée en mémoire** : elle est relue à chaque
     passage, donc une mauvaise lecture est corrigée au passage suivant (changement dans les sacs) ;
  2. un objet déjà vu une fois comme nourriture à buff (il est dans la sauvegarde) n'est plus jamais pris pour
     une nourriture simple ;
  3. l'addon relit aussi le texte de l'effet dans le sort de l'objet ; s'il parle du buff, l'objet est rangé avec
     les nourritures à buff (vérification d'appoint : `GetItemSpell` ou `GetSpellDescription` manque sur WoW
     Forever, l'addon passe alors par `C_Item` / `C_Spell` s'ils existent, sinon il saute cette vérification).
- Côté code : `Scan.lua` (`CheckHiddenBuff`, `KnownBuffKey`, `UseSpellText`, plus de cache pour `food`/`drink`),
  `Core.lua` (`ns.GetItemSpell`, `ns.GetSpellDescription`, avec repli si la commande manque). Pas de changement
  de la sauvegarde.
- Revue du problème et de la solution faite par une 2e IA (Claude Fable) : elle a conseillé le point 1.
- **Testé en jeu par Matsu (01/12/2026)** : les macros marchent toujours. La disparition du bug reste à
  confirmer par Levie (Matsu ne l'a jamais eu). Si Levie a encore l'ancien addon BienNourri activé, le désactiver : les deux
  écriraient les mêmes macros.

## 30/11/2026 — « Ajoute la licence MIT au nom de Levie & Matsu »

- L'addon est sous **licence MIT** (fichier `LICENSE`, © 2026 Levie & Matsu) : chacun peut l'utiliser, le
  modifier et le partager, à condition de garder cette mention. Elle est citée dans le `README.md` et dans les
  textes de la page CurseForge, et incluse dans le zip et dans le paquet publié.
- Aucun changement de fonctionnement de l'addon.

## 30/11/2026 — « On est à la V1.0.0, car c'est la première version bien fonctionnelle et publique »

- Numéro de version **1.0.0** (au lieu de 2.0.0) dans le `.toc` et dans le journal anglais `CHANGELOG-EN.md`.
  C'est la première version publiée d'EasyFood. Visible dans la liste des addons du jeu.

## 30/11/2026 — « On va l'appeler EasyFood et la commande sera /easyfood »

- L'addon s'appelle maintenant **EasyFood** (nom plus international pour la publication) : dossier
  `Interface\AddOns\EasyFood`, fichier `EasyFood.toc`, commande **`/easyfood`** (et `/easyfood maj`,
  `/easyfood update`, `/easyfood dump`). L'ancienne commande `/biennourri` marche toujours.
- La macro de la nourriture à buff s'appelle **EasyFood** : l'ancienne macro « BienNourri » est renommée
  automatiquement, elle **reste à sa place sur la barre d'action**.
- **Installation** : supprimer l'ancien dossier `Interface\AddOns\BienNourri` avant d'installer EasyFood (sinon
  les deux addons se disputent les mêmes macros), puis relancer WoW.
- **Réglages** : le jeu range les réglages sous le nom de l'addon. Ceux de BienNourri ne sont donc pas repris
  automatiquement : il faut re-choisir son buff une fois (`/easyfood`), et le bouton de la minimap revient à sa
  place par défaut.
- Testé en jeu le 01/12/2026 : fonctionne.

## 30/11/2026 — « Prépare le terrain pour GitHub, en auteurs Levie et Matsu »

- Le `.toc` indique maintenant les auteurs (**Levie & Matsu**) et un numéro de version (**2.0.0**), visibles dans
  la liste des addons du jeu.
- Le dossier de l'addon devient un dépôt git local (rien n'est encore envoyé sur GitHub). Ajout de :
  `README.md` (présentation en anglais, avec un résumé en français), `.pkgmeta` (pour publier automatiquement
  vers CurseForge, WoWInterface et Wago avec le BigWigs Packager), `.gitignore` et `.gitattributes`.
- Ces fichiers ne vont pas dans le dossier du jeu. Le zip contient l'addon plus `README.md`, `CHANGELOG.md` et
  `CLAUDE.md`.
- Aucun changement de fonctionnement de l'addon.

## 30/11/2026 — « Vire l'italien »

- La langue italienne est retirée (fichier `Locales\it.lua` et sa description dans le `.toc`) : WoW Forever
  n'existe pas en italien. Langues officielles de WoW Forever (boutique Battle.net) : anglais, français, allemand,
  espagnol (Espagne et Amérique latine), portugais du Brésil, russe, coréen, chinois traditionnel.
- Un client dans une langue non gérée utilise l'anglais.

## 30/11/2026 — « Ajouter l'allemand, l'italien, l'espagnol et le portugais (pour CurseForge), vérifier le français et l'anglais »

- **Nouvelles langues** : allemand, espagnol (Espagne et Mexique), portugais (Brésil, et Portugal en secours),
  italien. Tout est traduit : noms des macros, messages, infobulles, fenêtre de choix, paramètres, et la
  description de l'addon dans la liste des addons (`## Notes-xxXX` du `.toc`).
- **D'où viennent les textes reconnus dans les infobulles** : des données **WoW Forever** de Wowhead, relevées
  pour une quinzaine d'objets de référence (nourriture, boisson, pain et eau de mage, potions, bandage, pierres
  de soins, nourriture « bien nourri », alcool, recette). Vérification faite sur la Bisque de tortue : le texte
  français de Wowhead Forever est identique à celui du jeu. (Les textes de WoW Classic, différents, ont été
  écartés.)
- **Français** : vérifié, aucun changement nécessaire.
- **Anglais — bug corrigé** : la pierre de soins dit « restores 120 **life** » (et pas « health ») : elle
  n'était pas reconnue.
- **Italien** : Wowhead n'a aucun texte d'objet italien pour WoW Forever (il affiche l'anglais). Le fichier italien
  accepte donc à la fois des textes italiens (tirés du WoW récent) et les textes anglais. **Non vérifié.**
- Lecture des valeurs plus souple : point ou virgule décimale, plusieurs formulations par langue (ex. en portugais
  « 531 de vida » pour la nourriture, « 70 para 90 pontos de vida » pour les potions ; en allemand la pierre de
  soins rend « Leben » et non « Gesundheit »).
- Le mot « Utiliser : » et « Prix de vente » sont pris directement dans le jeu (toujours dans sa langue).
- **Testé en jeu le 01/12/2026 en français** : fonctionne. Les autres langues
  ne peuvent l'être qu'avec un client dans cette langue.

## 29/11/2026 — « Intégrer la pierre de soins du démoniste aux potions de soins, en priorité »

- La macro **Potion de soins** utilise aussi la **pierre de soins du démoniste**, et **toujours en premier** quand
  il y en a une dans les sacs. Ensuite, les potions dans l'ordre habituel (la moins puissante, puis à égalité la
  moins nombreuse). Elle apparaît dans l'infobulle de la macro et dans le compteur.
- Reconnue par son nom, en français (« Pierre de soins… ») et en anglais (« …Healthstone »), toutes tailles
  (mineure, inférieure, majeure…), à condition que son infobulle indique des points de vie rendus.
- Testé en jeu le 01/12/2026 : fonctionne.

## 29/11/2026 — « Quand on fait un update, j'ai : souci ignoré : event PLAYERBANKBAGSLOTS_CHANGED »

- Cause : l'addon s'abonnait à l'événement `PLAYERBANKBAGSLOTS_CHANGED` (achat d'un emplacement de sac en banque),
  qui n'existe pas dans WoW Forever. Sans conséquence (c'est pour ça qu'il était rangé dans les « soucis
  ignorés »), mais le message s'affichait à chaque `/biennourri update`.
- Correction : l'événement est retiré. Les changements dans les sacs de la banque sont déjà suivis par
  `BAG_UPDATE_DELAYED`.
- Testé en jeu le 01/12/2026 : fonctionne.

## 29/11/2026 — « Régression sur l'infobulle : ça me mettait l'infobulle de l'objet à consommer, puis c'est revenu comme avant »

- Cause : depuis la correction du lancement, l'addon attend que les effets des objets soient chargés avant
  d'écrire les macros (jusqu'à 20 s). Pendant cette attente, il n'avait pas encore préparé la liste de chaque
  macro : notre infobulle ne s'affichait pas, et le jeu montrait la sienne (celle de l'objet, à cause de
  `#showtooltip`). Elle revenait dès la fin de l'attente.
- Correction : pendant l'attente, l'infobulle garde notre format avec ce qui est déjà lu, plus une ligne grise
  « Chargement des objets en cours… ». Même chose avant le tout premier scan des sacs (quelques secondes après la
  connexion). Le compteur sur la case est aussi mis à jour pendant l'attente.
- Testé en jeu le 01/12/2026 : fonctionne.

## 29/11/2026 — « À puissance égale, consommer celui qui est en plus petite quantité »

- Ordre d'utilisation des macros Nourriture, Boisson, Mange et boit, Potion de mana, Potion de soins et Bandage :
  1. l'objet le moins puissant (vie ou mana rendus) ;
  2. **à puissance égale, celui dont tu as le moins** (nouveau : avant, c'était le niveau requis puis le numéro
     d'objet) ;
  3. puis le niveau requis, puis le numéro d'objet.
- Inchangé : pour la nourriture et la boisson, les objets invoqués (mage) passent toujours en premier.
- Testé en jeu le 01/12/2026 : fonctionne.

## 29/11/2026 — « Au lancement du jeu, je dois quand même faire /biennourri update pour que la nourriture et les potions soient prises en compte »

- Cause : au lancement, le jeu connaît déjà les objets (leur nom, leur catégorie), mais charge **à part** le
  texte de leur effet (« Utiliser : Rend 61,2 points de vie… »). L'addon lisait donc une infobulle sans cette
  ligne, ne reconnaissait ni nourriture ni potion, et **gardait cette infobulle incomplète en mémoire** pour toute
  la session. Seul `/biennourri update` (qui vide cette mémoire) corrigeait.
- Correction : une infobulle de consommable sans ligne d'effet chiffrée n'est plus gardée en mémoire ; l'addon
  réessaie chaque seconde jusqu'à ce que l'effet soit chargé (20 s au plus par objet, pour ne pas bloquer à cause
  d'un consommable qui n'a vraiment pas d'effet chiffré).
- Testé en jeu le 01/12/2026 : fonctionne.

## 28/11/2026 — Fusion avec la version 24 de l'auteur d'origine

L'auteur a fait évoluer l'addon de son côté à partir de la version d'origine (version 24, un seul fichier).
Comparée à notre version, voici ce qui en a été repris :

- **Nouvelle macro « Mange et boit »** (en anglais « Eat & Drink ») : mange la première nourriture ET boit la
  première boisson en un seul clic, dans le même ordre que les macros Nourriture et Boisson. Adaptée à notre
  fonctionnement : objets par numéro, infobulle avec la liste des nourritures puis des boissons (quantité,
  vie/mana), compteur = total nourriture + boissons, présente dans le diagnostic et la page des paramètres.
  Même nom et même icône que chez l'auteur : sa macro existante est reprise et mise à jour.
- **Espace fine** (U+2009) retirée du texte des infobulles, comme les espaces insécables.
- **Bouton de la minimap** : repli si `math.atan2` n'existe pas dans la version de Lua du jeu.
- **Données de l'auteur reprises** : sa position du bouton de la minimap (`minimapAngle`) est récupérée ;
  ses buffs enregistrés sont convertis par la migration existante (format 2 → 3).

Non repris, car déjà présent chez nous sous une forme plus complète : fusion des buffs en double, exclusion de
l'alcool, bouton de la minimap, résumé du buff dans la fenêtre. Les choix d'affichage de sa fenêtre (plus large,
« Sacs : 0 Banque : 0 » en rouge) n'ont pas été repris.

Testé en jeu le 01/12/2026 : fonctionne.

## 28/11/2026 — « Ajoute l'anglais » (et pouvoir ajouter des langues facilement)

- L'addon suit la langue du client du jeu : **français** pour un client français, **anglais** pour tous les
  autres. Avant, il ne fonctionnait qu'en français (sur un client anglais, la plupart des macros restaient vides).
- Tout ce qui dépend de la langue est dans un fichier par langue, `Locales\fr.lua` et `Locales\en.lua` :
  noms des macros, mots et motifs cherchés dans les infobulles, façon d'écrire les nombres (virgule ou point),
  et tous les textes affichés (messages, infobulles, fenêtre, paramètres).
- **Ajouter une langue** : copier `Locales\en.lua`, le traduire, l'ajouter au `.toc` (mode d'emploi en tête de
  `Locale.lua`). Un texte oublié s'affiche en anglais au lieu de provoquer une erreur.
- En anglais, les macros s'appellent Food, Drink, Mana Potion, Healing Potion, Bandage (BienNourri ne change pas).
- Rien ne change pour un client français : mêmes textes, mêmes macros, même sauvegarde.
- Les textes anglais des infobulles viennent de WoW Classic : **pas encore vérifiés sur un client anglais de
  WoW Forever** (`/biennourri dump` montrera le texte réel en cas de souci). Version française pas encore
  re-testée en jeu après ce changement.

## 28/11/2026 — « Ajoute également update qui fait comme maj »

- Nouvelle commande `/biennourri update`, identique à `/biennourri maj` (diagnostic + réécriture des macros).
  Elle est listée dans la page des paramètres.
- Testé en jeu le 01/12/2026 : fonctionne.

## 28/11/2026 — « Dans les paramètres, ajoute les commandes disponibles »

- La page Options > AddOns > BienNourri a une section **Commandes disponibles** : `/biennourri`,
  `/biennourri maj`, `/biennourri dump` et le bouton de la minimap, chacun avec une phrase d'explication
  (avant : une seule ligne grise résumant les commandes).
- Testé en jeu le 01/12/2026 : fonctionne.

## 28/11/2026 — Documentation

- Ajout de `CLAUDE.md` : carte du code, déploiement, format des données, conventions, pièges connus.
  Il est inclus dans le zip (partagé avec l'auteur d'origine) mais pas copié dans le dossier du jeu.
- Ajout de ce `CHANGELOG.md`.

## 28/11/2026 — Refonte : découpage en fichiers (« niveau 3 »)

Demande : appliquer les bonnes pratiques d'architecture. Testé en jeu (relance de WoW) : fonctionne.

- Le fichier unique `BienNourri.lua` (~1 400 lignes) est découpé en 13 fichiers qui partagent l'espace de noms
  de l'addon (`local _, ns = ...`), dans l'ordre fixé par le `.toc` : `Config`, `Core`, `Parse`, `DB`, `Scan`,
  `Buffs`, `Macros`, `Update`, `ActionBar`, `ChoiceUI`, `Options`, `Commands`, `Events`.
- Le classement d'un objet devient une fonction pure `ns.ClassifyItem(lignes, infos, nom)` : elle dit ce qu'est
  l'objet sans rien modifier ; c'est la lecture des sacs qui enregistre les buffs.
- **Clés de buff courtes** : une clé était la phrase complète en minuscules (~200 caractères, répétée 3 fois
  dans la sauvegarde) ; elle devient le résumé du buff, ex. `+5 endurance | +5 % d'expérience | 15 min`.
  Format de sauvegarde 2 → 3, **migration automatique** au premier chargement (le buff choisi est conservé).
- Lecture des infobulles par `C_TooltipInfo` quand le jeu le propose, avec repli sur l'infobulle cachée.

## 28/11/2026 — Bonnes pratiques (« niveaux 1 et 2 »)

Demande : revue « comme un développeur senior », puis application. Testé (`/reload`) : fonctionne.

- Code mort retiré ; une seule variable globale publique, `BienNourriAPI` (la macro BienNourri appelle
  `BienNourriAPI.Message()`).
- Outils communs pour les messages (`Print` avec préfixe vert, `WarnOnce`, `SafeCall`) au lieu de `print`/`pcall`
  répétés ; les erreurs sans gravité (hook ou événement qui ne s'installe pas) ne sont plus avalées : elles
  s'affichent avec `/biennourri maj`.
- Nombres magiques et mots cherchés dans les infobulles regroupés en constantes (table `TXT`).
- Données sauvegardées initialisées en un seul endroit ; le nettoyage des anciennes macros (« Mange », « Boit »,
  macros de personnage) ne tourne plus qu'**une fois** au lieu de chaque changement dans les sacs.
- Macros par numéro d'objet : `/use item:12345` au lieu du nom (ne dépend plus du nom, de ses caractères ni de
  la langue du client).
- Une macro modifiée à la main est remise d'aplomb (comparaison avec son vrai contenu, plus avec un cache).
- **Un seul déclencheur de mise à jour**, regroupé : les rafales d'événements donnent un seul scan des sacs.
- Événements gérés par une table « événement → fonction ».

## 28/11/2026 — Corrections de la 2e revue

Demande : revue complète du code, puis « fais le nécessaire ».

- **Valeurs à virgule** : « Rend 61,2 points de vie » était lu « 2 » (le chiffre après la virgule) → valeur et
  tri faux. Les décimales sont maintenant lues et affichées « 61,2 ».
- **Infobulle sur la mauvaise macro** : quand `GetActionText` ne reconnaissait pas la macro, l'addon essayait le
  numéro renvoyé par `GetActionInfo`, qui peut être celui d'un sort/objet et tomber sur une de nos macros. Nos
  macros sont désormais reconnues uniquement par leur nom.
- **Fenêtre de choix** : cocher un buff sans nourriture faisait sauter la liste ; la mise à jour lancée par le clic
  n'était pas protégée (fenêtre d'erreur Lua). Corrigé. Les quantités se mettent aussi à jour quand la fenêtre
  est ouverte.
- **Attente du chargement des objets** : ne relance plus la mise à jour pour n'importe quel objet chargé par le
  jeu (survol, hôtel des ventes), seulement pour les objets des sacs qui manquaient.
- Fenêtre de choix : même résumé court du buff que l'infobulle (plus la phrase complète avec « (1 s de recharge.) »).
- Textes : « Aucun buff choisi : /biennourri ou bouton de la minimap » ; plus de parenthèses vides dans le rappel.

## 28/11/2026 — « Quand je relance WoW, la macro Nourriture ne trouve jamais la nourriture »

- Cause : au lancement de WoW, les objets ne sont pas encore chargés (infobulle vide). L'addon devait réessayer
  15 fois, mais comptait un essai à **chaque** événement « sacs changés » — or le jeu en envoie des dizaines à la
  connexion. Les 15 essais étaient épuisés en ~1 seconde, puis la macro devenait « Plus de nourriture » et le
  restait tant que les sacs ne changeaient pas. Un `/reload` ne le montrait pas (objets déjà chargés).
- Correction : l'attente se compte en **temps** (jusqu'à 20 s, un essai par seconde), et l'événement
  `GET_ITEM_INFO_RECEIVED` relance la mise à jour quand un objet manquant arrive.

## 28/11/2026 — Corrections de la 1re revue

Demande : revue complète pour trouver incohérences et bugs, puis correction.

- **Recettes** : l'infobulle d'une recette contient celle du plat (« bien nourri ») → une recette pouvait être
  prise pour la nourriture à buff et la macro tentait de « manger » la recette. Les recettes sont ignorées.
- **Faux buffs** : la détection cherchait « nourri », aussi présent dans « nourriture » (et dans le nom d'objets).
  On cherche maintenant « bien nourri ».
- Message « impossible de créer la macro » (macros pleines) répété à chaque changement dans les sacs → une fois
  par session. Second essai de modification de macro protégé.
- Rappel et message de la macro BienNourri : ils nomment le buff et la nourriture qui manque (avant : un conseil
  de pêche écrit en dur pour tout buff +5 % d'expérience).
- Choix par défaut au premier lancement : le buff +5 % d'expérience dont on a le plus de nourriture (avant : au
  hasard s'il y en avait plusieurs).
- Mots de détection harmonisés (« mang », « buv »), messages et commentaires mis à jour.

## 28/11/2026 — « Ça me dit que je n'ai pas de nourriture alors que c'est faux »

- Cause : 3 s après la connexion, des objets n'étaient pas encore chargés → nourriture du buff « absente » →
  rappel, ouverture de la fenêtre de choix, macro remplacée par le message d'erreur.
- Correction : si des objets des sacs ne sont pas chargés, ne rien modifier et réessayer. (Améliorée ensuite,
  voir « Quand je relance WoW… ».)

## 28/11/2026 — Fenêtre de choix

- **Doublon de buff** (capture d'écran : « +5 Endurance » apparaissait seul en plus de « +5 Endurance +5 %
  d'expérience », avec les mêmes 83 objets). Cause : l'infobulle avait été lue une fois sans la ligne
  « expérience » → le même objet enregistré sous deux buffs. Correction : un objet n'appartient qu'à un buff,
  on garde le texte le plus complet, un buff sans objet est supprimé (le doublon disparaît tout seul).
- Les buffs dont on n'a aucune nourriture (ni sacs ni banque) sont rangés en bas.
- Barre de défilement visible (flèches + curseur) quand il y a plus de 3 buffs ; la molette marche toujours.

## 28/11/2026 — Infobulles et compteur des macros

- L'infobulle d'une macro affiche son nom puis les objets **dans l'ordre où ils seront consommés**, avec la
  quantité et ce qu'ils rendent (vie en vert, mana en bleu). Avant : l'infobulle de l'objet utilisé (et le
  premier essai ne marchait pas : `GetActionInfo` ne renvoyait pas le numéro de la macro dans cette version du
  jeu → reconnaissance par `GetActionText` + `#showtooltip` dans les macros).
- Infobulle de BienNourri : le **bonus** du buff en résumé (« +5 Endurance », « +5 % d'expérience »), la durée
  sur sa propre ligne (« Durée : 15 min »), puis les nourritures qui donnent ce buff — pas les points de vie.
- Le chiffre sur la case est le **total** de tous les objets de la macro (toute la nourriture…), pas seulement
  celui qui sera utilisé (barres d'action du jeu uniquement, pas Bartender/ElvUI).
- Valeurs de mana manquantes sur certaines boissons : lecture des espaces insécables et des milliers (« 1 344 »).
- Macro « Boit » renommée « Boisson » (la macro existante est renommée, elle reste sur la barre d'action).

## 28/11/2026 — « La macro Nourriture me fait boire une bouteille d'alcool »

- Cause : l'addon cherchait « manger », mais l'infobulle dit « pendant que vous **mangez** ». La nourriture
  n'était reconnue que par sa catégorie « Nourriture & boissons »… comme l'alcool, qui ne rend aucun point de
  vie et passait donc en premier (« le plus petit »).
- Correction : Nourriture = rend des points de vie ; Boisson = rend du mana ; alcool exclu (« alcool »,
  « ivresse », « soûl »…) ; « mang »/« buv » reconnus.

## 28/11/2026 — Paramètres et bouton de la minimap

- Page dans Options > AddOns > BienNourri : choisir la nourriture à buff, afficher/masquer le bouton de la
  minimap, mettre à jour les macros, rappel des commandes.
- Bouton sur le contour de la minimap : clic gauche = fenêtre de choix, clic droit = paramètres, glisser =
  déplacer (position enregistrée).

## 28/11/2026 — Premiers correctifs

- Commentaires obsolètes corrigés (macro « Mange » remplacée par « Nourriture », nombre de lignes de la fenêtre).
- Variable globale `BienNourriPending` rendue locale.
- Potions : la macro prend l'icône de la potion qu'elle va utiliser.
- Infobulles des sacs mises en cache (lues une fois par objet et par session).

---

## Version d'origine (27/11/2026)

Un seul fichier `BienNourri.lua`, interface 16001. Garde à jour 6 macros à la connexion et à chaque changement
dans les sacs, en lisant l'infobulle des objets : BienNourri (nourriture à buff choisie avec `/biennourri`),
Nourriture, Boit, Potion de mana, Potion de soins, Bandage. Fenêtre de choix du buff avec quantités sacs/banque,
rappel quand la nourriture du buff choisi manque, commandes `/biennourri maj` et `/biennourri dump`.
