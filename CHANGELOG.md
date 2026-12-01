# Historique des changements — EasyFood (anciennement BienNourri)

Chaque entrée dit **ce qui a été demandé ou constaté en jeu**, **pourquoi ça se produisait** et **ce qui a été
changé**. Les plus récentes en haut. Toutes les modifications du 28/11/2026 ont été faites avec Claude (Claude
Code) à partir de la version d'origine ; elles ont été testées en jeu au fur et à mesure par l'utilisateur
(`/reload`, et relance de WoW quand nécessaire).

---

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
