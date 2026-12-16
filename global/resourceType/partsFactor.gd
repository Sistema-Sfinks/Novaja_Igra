extends Resource
class_name partsFactor
var head:float = 0:
	set(val): arr[0] = val
var thorax:float = 0:
	set(val): arr[1] = val
var stomach:float = 0:
	set(val): arr[2] = val
var larm:float = 0:
	set(val): arr[3] = val
var rarm:float = 0:
	set(val): arr[4] = val
var lleg:float = 0:
	set(val): arr[5] = val
var rleg:float = 0:
	set(val): arr[6] = val
var arr:Array[float] = [0, 0, 0, 0, 0, 0, 0]
func _init(RD:Dictionary[Global.parts, float])->void:
	if RD.has(Global.parts.HEAD):
		self.head = RD[Global.parts.HEAD]
	if RD.has(Global.parts.THORAX):
		self.thorax = RD[Global.parts.THORAX]
	if RD.has(Global.parts.STOMACH):
		self.stomach = RD[Global.parts.STOMACH]
	if RD.has(Global.parts.LARM):
		self.larm = RD[Global.parts.LARM]
	if RD.has(Global.parts.RARM):
		self.rarm = RD[Global.parts.RARM]
	if RD.has(Global.parts.LLEG):
		self.lleg = RD[Global.parts.LLEG]
	if RD.has(Global.parts.RLEG):
		self.rleg = RD[Global.parts.RLEG]
