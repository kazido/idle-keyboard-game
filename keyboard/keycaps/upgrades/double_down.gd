class_name DoubleDown extends Upgrade
## Fires when this key appears exactly twice.

func on_played(key: KeyData, ctx: RunContext) -> void:
	if Words.count(ctx.word, key.get_key()) == 2:
		ctx.points *= multiplier
