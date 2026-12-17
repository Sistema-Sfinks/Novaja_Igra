extends triggerClass

@export var playerFaction:factionClass
@export var battle:battleClass

func check()->bool:
	for i in battle.factions:
		if (i == battle.playerFactionKey) || (playerFaction.friendly.has(battle.factions[i])):
			continue
		if battle.factions[i].checkEmpty() == false:
			return false
	return true

func trigger():
	##print(self, "에서 trigger() 미구현")
	event.action()
