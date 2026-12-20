extends battleTriggerClass

func check()->bool:
	#var battle:Node = getBattle()
	var battleP:Node = get_tree().current_scene.battlePack
	var playerFaction:factionClass = battleP.factions[battleP.playerFactionKey]
	for i in range(0,battleP.factions.size(),1):
		if (i == battleP.playerFactionKey) or (playerFaction.friendly.has(battleP.factions[i])):
			continue
		if battleP.factions[i].checkEmpty() == false:
			return false
	return true

func trigger():
	##print(self, "에서 trigger() 미구현")
	event.action()
