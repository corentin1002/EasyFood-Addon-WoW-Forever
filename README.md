<p align="center">
  <img src="Media/curseforge-avatar.png" alt="EasyFood logo" width="160">
</p>

# EasyFood

**WoW Forever** addon (client 1.60, Interface 16001) by **Levie & Matsu**.

EasyFood keeps 7 consumable macros up to date for you, by reading the tooltips of the items in your bags —
no item names to type, nothing to configure.

| Macro | Uses |
|---|---|
| **EasyFood** | the "well fed" buff food you chose (`/easyfood`) |
| **Food** | food that restores health — mage food first, then the weakest, then the one you have fewest of |
| **Drink** | drink that restores mana — same order |
| **Eat & Drink** | the first food **and** the first drink in one click |
| **Mana Potion** | mana potions, weakest first |
| **Healing Potion** | the warlock **healthstone** first, then healing potions, weakest first |
| **Bandage** | bandages, on your friendly target or on yourself |

That is the default order: for each type, the settings let you choose what decides first (power or quantity), weakest or
strongest, fewest or most, and whether conjured items and the healthstone come before all. Items above your level are ignored.

While you are already eating or drinking, clicking the macro again does not use a second item.

Drag the macros onto your action bar once; they update themselves whenever your bags change.
Hover a macro to see the items it will use, in order, with how many you have and what they restore.
The number on the button is the total of all those items.
If you already have a general macro with one of these names, EasyFood takes it over; its previous content is
printed in chat once so you can recreate it under another name.

- Choice window for the "well fed" buff: `/easyfood`, or left-click the minimap button.
- Settings: Options > AddOns > EasyFood, or right-click the minimap button.
- Diagnostic: `/easyfood update` (or `/easyfood maj`), `/easyfood dump`.

**Languages:** English, French, German, Spanish (Spain and Latin America), Brazilian Portuguese, Russian, Korean,
Traditional Chinese.
French is tested in game; the other languages are based on WoW Forever tooltip data and still need testing —
`/easyfood dump` shows the real tooltip text if something is not recognized.

See [CHANGELOG-EN.md](CHANGELOG-EN.md) for the release notes ([CHANGELOG.md](CHANGELOG.md): detailed history, in French).

**License:** [MIT](LICENSE) — © 2026 Levie & Matsu. Free to use, modify and share, as long as the copyright
notice is kept.

---

**En français :** addon WoW Forever de Levie & Matsu qui tient à jour 7 macros de consommables (nourriture à
buff « bien nourri », nourriture, boisson, mange et boit, potions de mana et de soins avec la pierre de soins
du démoniste en priorité, bandages) en lisant les infobulles des objets de tes sacs. Commande : `/easyfood`.
