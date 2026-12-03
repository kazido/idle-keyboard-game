class_name TextHelper
## BBCode snippets for upgrade text. Static: no state, so no autoload needed.


static func format_number(value: float) -> String:
	return str(int(value)) if value == int(value) else str(value)

static func mult_string(amount: float) -> String:
	return "[color=#%s][wave freq=%d amp=%d][b]x%s MULT[/b][/wave][/color]" \
		% [Palette.MULT.to_html(false), amount, amount, format_number(amount)]

static func value_string(amount: int) -> String:
	return "[color=#%s][b]+%d VALUE[/b][/color]" % [Palette.VALUE.to_html(false), amount]
