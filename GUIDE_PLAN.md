# Goal: Value upgrades, separate from multipliers

A key has two separate stats. `value` adds to the word's base score and is raised by value upgrades, which can stack. `upgrade` is the key's single multiplier slot. A value upgrade never goes in that slot. It just adds to `key.value` when you pick it, so any letter can take one, including a key that already has a multiplier.

- [x] 1. In `keyboard/keycaps/upgrades/base_upgrade.gd`, add two virtuals to `Upgrade`:
	- `func can_apply(key: KeyData) -> bool: return key.upgrade == null`
	- `func apply(key: KeyData) -> void: key.upgrade = self`
	- Multipliers keep this default behavior, so none of the 13 existing ones change.
- [x] 1b. In `scripts/helpers/text_helper.gd`, add `value_string(amount: int)` next to `mult_string`. Same idea, but blue instead of MULT's red (`#eb4034`): `"[color=#3b82f6][b]+%d VALUE[/b][/color]" % amount`.
- [x] 2. Create `keyboard/keycaps/upgrades/value_upgrade.gd`: `extends Upgrade`, `class_name ValueUpgrade`, `@export var amount: int = 1`. Override:
	- `can_apply` → `return true` (any letter)
	- `apply` → `key.value += amount`
	- `get_description` → `return description % TextHelper.value_string(amount)` (the description is just `"%s"`, or `"%s to this key"`)
	- Leave `on_played` alone. It is never in the slot, so scoring never calls it.
- [x] 3. In `keyboard/keyboard_model.gd`, rename `free_keys()` to `letter_keys()` and drop the `k.upgrade == null` check. The offer now filters keys per upgrade through `can_apply`.
- [x] 4. In `upgrade_selection.gd` `_ready()`, replace the `free_keys` / `count` block. Shuffle `KeyboardModel.letter_keys()`. For each rolled upgrade, take the first key where `upgrade.can_apply(key)` and erase it from the list, so two cards never offer the same key. Skip the upgrade if no key fits. Keep the existing `if cards.is_empty(): _finish.call_deferred(); return` soft-lock guard, moved to after the loop.
- [x] 5. In `_on_card_picked`, replace `key.upgrade = upgrade` with `upgrade.apply(key)`.
- [x] 6. (Claude does this chore) Add the defs to `defs/` and to `UpgradeRegistry.ALL`: Polish +1 (common), Buff +2 (common), Shine +3 (uncommon). Bigger rare ones come later.
- [x] 7. Test: in `tests/test_scoring.gd`, set `keys[KEY_C].value = 3`, then check that "CAT" scores 5 with no upgrades.

## Later: trinkets (design notes only, not this feature)
Trinkets are desk sprites that change the rules for the whole run. They're a separate system from keycaps, probably a `Trinket` resource with hooks such as `on_day_start` and `on_word_scored` that `GameState` calls.
- Rotating letter: a different letter each day, with a bonus if you avoid it
- Notepad: once per day, suggests a good word based on your current upgrades
- Keycap remover: a consumable that moves an upgrade to a different key

## Multiplier ideas (pick which to add; Center Stage gets dropped)
1. Second Fiddle: this letter is the word's 2nd letter
2. Runner-Up: this letter is the 2nd-to-last letter
3. Lone Vowel: this is the only vowel in the word
4. Vowel Party: the word has 3+ vowels
5. No Repeats: no letter appears twice in the word
6. Even Steven: the word's length is even
7. High Five: the word is exactly 5 letters
8. Echo: this letter was also in your previous word
9. Neighbors: a key physically next to this one is also in the word
10. Last Call: 3 or fewer words left today
