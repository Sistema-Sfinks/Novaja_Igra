extends Node
class_name tutorialStepClass ##튜토리얼 한 단계. 스테이지에 노드로 두고 인스펙터에서 채움

enum spots {NONE, VOJNIK, COVER, LAYERONMAP, GAUGE, ENDKEY, CAMERAKEY, COUNTS} ##밝게 남길 곳
enum goals {CLICK, SELECT, SHOOT, MOVE, ENDTURN, LOOK} ##무엇을 하면 넘어가나

@export_multiline var text:String = ""
@export var spot:spots = spots.NONE
@export var target:Node3D ##VOJNIK과 GAUGE는 병력, COVER는 엄폐물, LAYERONMAP은 레이어
@export var goal:goals = goals.CLICK
@export var next:tutorialStepClass ##이어서 나올 단계. 비우면 끝
