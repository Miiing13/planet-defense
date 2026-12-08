extends Node2D


@export var Incubator:Node
@export var NextWaveDelay: float = 1.0
@export var WaveData: Array[WaveConfig] = []
@export var WaveLabel:Label
var BattleNotice: CanvasLayer


var CurrentWave = -1

var IsWaveActive = false

var IsSpawningFinished = false

var NextWaveTimer: Timer
var CheckWaveTimer: Timer

func _ready():
	if Incubator == null:
		push_error("WaveManager 没有设置 Incubator！")
		return
	UpdateWaveUI()

# 监听孵化器的生成完成信号
	Incubator.SpawnQueueFinished.connect(_on_spawn_queue_finished)

	# 下一波计时器
	NextWaveTimer = Timer.new()
	NextWaveTimer.one_shot = true
	NextWaveTimer.wait_time = NextWaveDelay
	add_child(NextWaveTimer)

	NextWaveTimer.timeout.connect(_on_next_wave_timeout)

	# 波数结束检测计时器
	CheckWaveTimer = Timer.new()
	CheckWaveTimer.wait_time = 0.5
	add_child(CheckWaveTimer)

	CheckWaveTimer.timeout.connect(CheckWaveFinished)
	
		# 开局倒计时
	if BattleNotice == null:
		BattleNotice = get_node_or_null("战斗提示/CanvasLayer") as CanvasLayer
	if BattleNotice:
		await BattleNotice.PlayCountdown()

	# 倒计时结束，启动第一波
	StartWave(0)

func UpdateWaveUI():
	if WaveLabel == null:
		return
	var Current = CurrentWave + 1
	var Total = WaveData.size()
	WaveLabel.text = str(Current)+"/"+str(Total)

func StartWave(WaveIndex: int):

	if IsWaveActive:
		return

	if WaveIndex >= WaveData.size():
		print("所有波数已经完成！")
		GodOfGame.FinishSpawning()
		return

	CurrentWave = WaveIndex
	IsWaveActive = true
	IsSpawningFinished = false
	UpdateWaveUI()
	
		# 判断是否为最后一波
	if WaveIndex == WaveData.size() - 1:
		if BattleNotice:
			await BattleNotice.ShowMessage("The Final Wave!", 1.5)
	

	var Wave = WaveData[CurrentWave]

	print("开始：", Wave.WaveName)

	var MonsterQueue = CreateMonsterQueue(Wave)
	
	if MonsterQueue.is_empty():
			_on_spawn_queue_finished()
			return

	for MonsterName in MonsterQueue:
		Incubator.HatchMonster(MonsterName)



func CreateMonsterQueue(Wave: WaveConfig) -> Array:

	var MonsterQueue = []

	for Monster in Wave.Monsters:

		for i in range(Monster.Number):
			MonsterQueue.append(Monster.MonsterName)

	MonsterQueue.shuffle()

	return MonsterQueue
	
# 孵化器通知：本波敌人已经全部生成
func _on_spawn_queue_finished():

	if not IsWaveActive:
		return

	print("第", CurrentWave + 1, "波敌人已经全部生成")

	IsSpawningFinished = true

	CheckWaveTimer.start()
	
func CheckWaveFinished():

	if not IsWaveActive:
		return

	if not IsSpawningFinished:
		return
		
	if GodOfGame.AliveMonster > 0:
		return
	print("第", CurrentWave + 1, "波结束")
	CheckWaveTimer.stop()
	IsWaveActive = false
	
	if CurrentWave + 1 >= WaveData.size():

		print("所有波数完成！")
		GodOfGame.FinishSpawning()
	else:
		print("将在", NextWaveDelay, "秒后开始下一波")
		NextWaveTimer.start()
		
func _on_next_wave_timeout():
	StartWave(CurrentWave + 1)

func GetTotalMonsterCount() -> int:

	var Total = 0

	for Wave in WaveData:

		for Monster in Wave.Monsters:

			Total += Monster.Number

	return Total
