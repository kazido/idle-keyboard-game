class_name TimesTwo extends Upgrade
## Always fires: multiplies every word that uses this key.

func on_played(_key: KeyData, ctx: RunContext) -> void:
	ctx.points *= multiplier
