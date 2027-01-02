# Texts for the CurseForge project page

(Fichier de travail : à copier dans les champs de la page CurseForge. Il ne va ni dans le jeu ni dans les
paquets publiés.)

## Name

EasyFood

## Avatar

`Media/curseforge-avatar.png` (400 × 400 PNG, a cheese wedge drawn from scratch with vector shapes by
`Media/make-avatar.ps1` — no game artwork, no AI image generator).

## Summary (one sentence)

One click to eat, drink, heal or bandage: seven self-updating macros always pick the right item from your bags.

## Description

---

**EasyFood** keeps your consumable macros up to date for you. It reads the tooltips of the items in your bags
and rewrites seven macros so that each one always uses the right item — no item names to type, nothing to
configure. Drag the macros onto your action bar once, and forget about them.

**For WoW Forever.**

### The macros

| Macro | What it uses |
|---|---|
| **EasyFood** | the "well fed" buff food you chose |
| **Food** | food that restores health |
| **Drink** | drink that restores mana |
| **Eat & Drink** | your first food **and** your first drink, in one click |
| **Mana Potion** | mana potions |
| **Healing Potion** | the warlock **Healthstone** first, then healing potions |
| **Bandage** | bandages, on your friendly target, otherwise on yourself |

Macros are created in the general macro tab and updated automatically whenever your bags change (outside of
combat, as the game requires).

### Which item is used first?

By default:

- **Conjured** food and drink (from a mage) first.
- Then the **weakest** item, so your best food and potions are kept for when you really need them.
- When two items restore the same amount, the one you have **fewest** of, to free up bag space.
- The Healthstone comes before healing potions.

Prefer another order? In the settings, choose it **for each type** (food, drink, mana potions, healing potions,
bandages): what decides first, **power** or **quantity**, then weakest or strongest, fewest or most. You can also turn off
the priority given to conjured items and to the Healthstone.

Alcohol, recipes, pet food and items above your level are never used.

### Know what you are about to use

- **No wasted food**: while you are already eating or drinking, clicking again does not use a second item.
- **Hover a macro** to see the list of items it will use, in order, with how many you have and how much
  health or mana each one restores.
- The **number on the button** is the total of all those items, so you know at a glance how much food or how
  many potions you have left.

### Your "well fed" buff, your choice

Type `/easyfood` (or left-click the minimap button) to open the buff window. It lists the buff food in your bags, one
line per buff, with the bonus (e.g. "+5 Stamina"), the duration and how many you have. Click the buff you want: the
**EasyFood** macro will eat the matching food. If you run out, a reminder appears in chat, and the window opens if your
bags hold another buff food (you can turn that off in the settings).

### Settings and commands

- **Options > AddOns > EasyFood** (or right-click the minimap button): choose the buff food, the order of use
  for each type, show or hide the minimap button, update the macros, list of commands.
- `/easyfood` — open or close the buff window.
- `/easyfood update` — rescan your bags, rewrite all the macros and print what was found.
- `/easyfood dump` — print the full tooltip text of buff foods and of items whose health or mana could not be
  read (useful to report a problem).

### Languages

English, French, German, Spanish (Spain and Latin America), Brazilian Portuguese, Russian, Korean, Traditional
Chinese. The macro names follow your
game language. French is tested in game; the other languages are based on WoW Forever tooltip data — if
something is not recognized in your language, please report it in the comments with the output of
`/easyfood dump`.

### Notes

- Only items in your bags are used, never those in your bank.
- The counter on the action button works with the default action bars (not with Bartender or ElvUI).
- If you already have a general macro with one of these names, EasyFood takes it over; its previous content is
  printed in chat once so you can recreate it under another name.

### Feedback

Found a bug or have an idea? Leave a comment on this page.

### Credits

Created by **Levie** as *BienNourri*, reworked by **Matsu**, and published as **EasyFood** by **Levie & Matsu**.
License: MIT.

---

<!-- Pas de lien vers le GitHub (choix de l'utilisateur) : le retour des joueurs passe par les commentaires. -->

## Other fields of the CurseForge form

- Class: Addons — Main category: Bags & Inventory — Additional: Action Bars, Buffs & Debuffs
- Allow Comments: yes — Unlisted: yes until EasyFood is tested in game, then public
- Social Links: none
- Project License: MIT License
