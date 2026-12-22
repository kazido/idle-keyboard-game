class_name TextHelper
## BBCode snippets and number formats. Static: no state, so no autoload needed.


## "2", "1.5". Rounded, so 1.1 + 0.1 doesn't print as 1.2000000000000002.
static func format_number(value: float) -> String:
	return str(snappedf(value, 0.01)).trim_suffix(".0")

## "850", "12,400", "3.2M".
static func format_score(value: float) -> String:
	if value >= 1_000_000.0:
		return "%.1fM" % (value / 1_000_000.0)
	var digits := str(int(value))
	return digits if digits.length() <= 3 else digits.left(-3) + "," + digits.right(3)

static func mult_string(amount: float) -> String:
	return "[color=#%s][wave freq=%d amp=%d][b]x%s[/b][/wave][/color]" \
		% [Palette.MULT.to_html(false), amount, amount, format_number(amount)]

static func value_string(amount: int) -> String:
	return "[color=#%s][b]+%d VALUE[/b][/color]" % [Palette.VALUE.to_html(false), amount]
