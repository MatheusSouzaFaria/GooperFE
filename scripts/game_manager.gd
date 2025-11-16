# GameManager.gd
extends Node

# Variável para armazenar a pontuação total
var score: int = 0 :
	set(value):
		score = max(0, value) # Garante que o score não seja negativo
		score_updated.emit(score) # Emite o sinal sempre que o score muda

# Constante para o valor de cada moeda (2 scores)
const COIN_VALUE: int = 2

# Sinal emitido quando o score muda. O Label da UI vai se conectar a este sinal.
signal score_updated(new_score: int)

# Função para adicionar pontos, chamada pelos objetos coletáveis (Coin)
func add_score(amount: int):
	self.score += amount
	# O setter da variável 'score' vai automaticamente emitir o sinal!
