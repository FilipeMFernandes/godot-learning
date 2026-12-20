extends AudioStreamPlayer2D

var coin_sfx = preload("uid://blkkkkempbx3a")

func _ready() -> void:
	print("AudioManager iniciou")

	var coins = get_tree().get_nodes_in_group("Coins")
	print("Moedas encontradas: ", coins.size())

	for coin in coins:
		print("Conectando moeda: ", coin.name)
		coin.collected.connect(play_coin)

func play_coin():
	print("Sinal collected recebido!")
	stream = coin_sfx
	play()
