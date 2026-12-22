class_name EchoKey extends Upgrade
## The key scores again, and again.

@export var fires: int = 2


func extra_fires(_key: KeyData, _ctx: RunContext) -> int:
	return fires
