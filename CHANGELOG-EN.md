# EasyFood — Changelog

## 1.3.0 — no more wasted food or drinks

### Added
- **Clicking again while you are already eating or drinking no longer uses a second item.** A short message appears on
  screen instead, and the macro is ready again as soon as you stop. It works in every supported language.
  - **Food** waits while you are eating, **Drink** waits while you are drinking.
  - **Eat & Drink** only uses what is not already in progress.
  - **EasyFood** waits while you are eating a buff food, but can still be used while you are eating plain food.
- `/easyfood update` now also shows whether you are eating or drinking.

## 1.2.0 — new buff window, and your own order of use

### Added
- **Choose the order of use, for each type of item.** In Options > AddOns > EasyFood, a new table lets you set, for
  food, drink, mana potions, healing potions and bandages: what decides first (**power** or **quantity**), weakest or
  strongest first, fewest or most first, and whether conjured items or the Healthstone come before everything else.
  The default order is the same as before.
- **New option** to stop the buff window from opening by itself when the food for your chosen buff is missing. The
  chat reminder stays.

### Changed
- **The buff window has been redesigned.** It now lists only the buff foods you have in your bags, one line per buff:
  icon and quantity, bonus, experience, duration and food names. Click a line to choose it, hover it to see the full
  item tooltip. A "No buff" line replaces unchecking. The window adapts its width to the text.
- The buff window only opens by itself when your bags hold another buff food to choose from.
- The bank is no longer read: only the items in your bags matter.

### Fixed
- Items that require a higher level than yours (e.g. water or a Healthstone from a higher level player) no longer block
  a macro: they are ignored until you reach the level. `/easyfood update` lists them.

## 1.1.0 — Russian, Korean and Traditional Chinese

### Added
- **Three new languages: Russian, Korean and Traditional Chinese.** EasyFood now supports every official
  language of WoW Forever. Macro names and messages follow your game language. These translations are based on
  WoW Forever tooltip data and have not been checked in game yet: if something is not recognized, please report
  it with the output of `/easyfood dump`.

### Changed
- When the food for your chosen buff is missing, clicking the EasyFood macro no longer repeats the hint "the
  tooltip text may have changed" every time: it is shown once per session.
- Your macros are no longer rewritten at every login when they are already up to date.
- `EasyFoodAPI.Update()` now updates the macros right away, even if an update was already planned.

### Fixed
- **Spanish (Spain)**: *Minor Rejuvenation Potion* (health and mana) was used as a mana potion. It is now
  ignored, like in the other languages.

## 1.0.2 — bug fix

### Fixed
- In the choice window, buff foods worded "Also increases your Stamina by 10 for 10 min." (*Windblossom Berries*,
  *Blessed Sunfruit*) were shown as a full sentence instead of a short bonus. They now read "+10 Stamina",
  duration 10 min, in every supported language. Your chosen buff is kept (saved data is converted automatically).

## 1.0.1 — bug fixes

### Fixed
- **Food** and **Eat & Drink** could sometimes eat a "well fed" buff food instead of plain food (replacing the
  buff you chose). These macros now only use food **without** a "well fed" buff, even when the game loads an
  item's tooltip in several steps at login.
- **English**: *Greater Healing Potion* was treated as food (and *Greater Mana Potion* was ignored).
- **French**: the default "well fed" buff (+5% experience) was never selected automatically on a new character.
- Different buffs (spell damage, critical strike, percentage bonuses, Spanish "recibirás") were merged into a
  single "+5% experience" line in the choice window. They are now listed separately; your chosen buff follows
  its food automatically.
- With an alcoholic drink in your bags, macros were only updated 20 seconds after login.
- Buff foods with an unusual wording (*Blessed Sunfruit*, *Egg Nog*) are now treated as buff foods, never used
  by the Food macro.

### Changed
- If you already had a general macro with one of EasyFood's names (e.g. "Bandage"), EasyFood still takes it
  over, but now prints its previous content once in chat so you can recreate it under another name.
- Old "Mange" / "Boit" macros are only cleaned up when upgrading from BienNourri (the old addon).
- `/easyfood update` shows more diagnostic information.

## 1.0.0 — first public release

EasyFood is the new name of **BienNourri**, an addon originally written by Levie and reworked by Matsu, now published by Levie & Matsu.
This first public version is a full rewrite of the original.

### Macros
- **7 self-updating macros**, created in your general macro tab: **EasyFood** (your chosen "well fed" buff food),
  **Food**, **Drink**, **Eat & Drink**, **Mana Potion**, **Healing Potion**, **Bandage**. Drag them onto your
  action bar once; they update themselves whenever your bags change (outside of combat).
- **Smart order**: conjured (mage) food and drink first, then the weakest item, and when two items restore the
  same amount, the one you have fewest of (to free up bag space).
- **Healing Potion** uses the warlock **Healthstone** first, then healing potions.
- **Bandage** is used on your friendly target, otherwise on yourself.
- **Eat & Drink** eats your first food and drinks your first drink in a single click.
- Alcohol, recipes and pet food are ignored.

### Tooltips and counters
- Hovering a macro lists the items it will use, **in order**, with how many you have and how much health or
  mana each one restores. For the EasyFood macro: a short summary of the buff (e.g. "+5 Stamina",
  "+5% experience", duration) and the foods that give it.
- The number on the action button is the **total** of all those items, not just the next one.

### "Well fed" buff
- Choice window (`/easyfood` or left-click the minimap button) listing every buff food you have seen, with how
  many you have in your bags and in your bank. Buffs you have no food for are listed last.
- Reminder in chat when the food for your chosen buff runs out.

### Settings
- Options > AddOns > EasyFood: choose the buff food, show/hide the minimap button, update the macros, list of
  commands.
- Movable minimap button (left-click: choice window, right-click: settings).

### Languages
- English, French, German, Spanish (Spain and Latin America), Brazilian Portuguese. Tooltip texts are based on
  WoW Forever data; French is tested in game.

### Reliability
- Waits for item data to load at login, so the macros are right as soon as you log in.
- Handles the different ways numbers are written in each language (decimals, thousands separators).

### Upgrading from BienNourri
- Delete the old `Interface\AddOns\BienNourri` folder before installing EasyFood.
- The old "BienNourri" macro is renamed "EasyFood" automatically and keeps its place on your action bar.
- Settings are stored under the new name: choose your buff once again with `/easyfood`. The old `/biennourri`
  command still works.
