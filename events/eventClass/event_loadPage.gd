extends eventClass
@export var page:pageResource

func action()->void:
	Global.loadPage(page)
