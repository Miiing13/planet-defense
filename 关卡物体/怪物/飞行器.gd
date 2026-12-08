extends Node2D

var WalkPath
var CurrentSignIndex
var MovingSpeed = 50
var HP = 20
var MaxHP = 20
var DropEXP = 30
var TargetPosition: Vector2
var HasTarget = false
var MoveTime: float = 0.0
var WaveAmplitude = 8.0
var WaveFrequency = 2.0

@export var BaseDamage: int = 1

@onready var HealthBarNode = $HealthBarContainer/HealthBar/Progress  # 直接引用 TextureHealthBarNode 节点
@export var 消灭特效: PackedScene
var IsDead = false

func _ready():
	# 初始化血条
	if HealthBarNode:
		HealthBarNode.min_value = 0
		HealthBarNode.max_value = MaxHP
		HealthBarNode.value = HP
		HealthBarNode.visible = true

func SetTarget(target: Vector2):
	TargetPosition = target
	HasTarget = true

func PathSetting(CoordGroup):
	WalkPath = CoordGroup
	CurrentSignIndex = 0
	position = WalkPath[CurrentSignIndex]
	UpdateHealthBar()

func _physics_process(delta):
	if IsDead or not HasTarget:
		return

	MoveTime += delta

	var Direction = (TargetPosition - global_position).normalized()

	# 计算轻微的横向偏移
	var WaveOffset = Vector2(
		0,
		sin(MoveTime * WaveFrequency) * WaveAmplitude
	)

	# 移动
	global_position += Direction * MovingSpeed * delta
	global_position += WaveOffset * delta

	# 判断是否到达据点
	if global_position.distance_to(TargetPosition) < 15:
		GodOfGame.AlterHP(-BaseDamage)
		GodOfGame.BaseTakeDamage()
		Die(true)


func Getdamage(value):
	# 防止怪物死亡后重复受到伤害、重复生成特效
	if IsDead:
		return

	print("Monster received damage: ", value)
	HP -= value
	UpdateHealthBar()

	if HP <= 0:
		Die()


func Die(escaped := false):
	IsDead = true
	GodOfGame.MonsterRemoved()
	print("Monster is dead")


	# 生成死亡特效
	if 消灭特效:
		var 特效 = 消灭特效.instantiate()
		get_parent().add_child(特效)
		特效.global_position = global_position

	# 发放经验（漏怪不发放）
	if not escaped:
		GodOfGame.AlterEXP(DropEXP)

	# 删除怪物
	queue_free()

func UpdateHealthBar():
	print("UpdateHealthBar called")
	if HealthBarNode:
		print("HealthBarNode value before update: ", HealthBarNode.value)
		HealthBarNode.value = HP
		HealthBarNode.max_value = MaxHP
		print("HealthBarNode value after update: ", HealthBarNode.value)

func UpdateHealthBarPosition():
	if HealthBarNode:
		# 将血条固定在角色头顶
		HealthBarNode.position = Vector2(-HealthBarNode.size.x / 10,10)
