extends IBattleProperty
class_name IVojnikHPProperty

var hp:Global.HP

func setup(RHP:Global.HP = Global.HP.Standard)->void:
	hp = RHP

signal S_demandProtection(rtrn:float, part:Global.parts) ##cover에 연결해서 반환 인자로 받기
signal S_noticeDamage(Rhit:Global.hitState)
signal S_die
func takeDamage(Rhit:Global.hitState)->void:
	#########amt -= cover.protectionFactor.ratio[part]
	var amt:float = Rhit.amt
	if Rhit.propagated == false:
		var loss:Array[float]
		S_demandProtection.emit(loss, Rhit.part)
		amt -= loss[0]
		Rhit.amt = amt
	
	hp.addHPAsDict({
		Rhit.part:amt*-1
	})
	S_noticeDamage.emit(Rhit)
	if hp.isDead() == true:
		S_die.emit()
		return
	
	if Rhit.propagated == false:
		var temp:Global.hitState = Global.hitState.new()
		temp.propagated = true
		for i in range(0, Global.distribution[Rhit.part].arr.size(), 1):
			var multiflier:float = Global.distribution[Rhit.part].arr[i]
			temp.part = Global.parts.keys()[i]
			temp.amt = amt * multiflier * Rhit.distributionFactor
			takeDamage(temp)
