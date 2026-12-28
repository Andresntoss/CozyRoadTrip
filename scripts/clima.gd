extends RefCounted
## Relógio visual em segundos de viagem. Cada trecho tem sorteio reproduzível.
const DIA := 3600.0
const HORA := DIA / 24.0
const TRECHO := 180
const TRANSICAO := 15.0
const PREVIAS := ["Natural","Amanhecer","Chuva","Neblina","Entardecer","Noite","Meteoros","Chuva noturna"]
const HORAS := [0.0,6.0,12.0,8.0,18.0,22.0,23.0,21.0]
var dados := {}
var previa := 0
var tempo := 0.0
var hora := 0.0
var noite := 0.0
var horizonte := 0.0
var chuva := 0.0
var neblina := 0.0
var tempestade := false
var _bloco := -1
var _anterior := 0
var _atual := 0
var _meteoros := false

func carregar(save: Dictionary) -> void:
	if not save.has("clima"):
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		save.clima = {"segundos":8.0*HORA,"semente":rng.randi()}
	dados = save.clima
	_bloco = -1
	avancar(0.0)

func _sortear(bloco: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([int(dados.semente),bloco])
	var valor := rng.randf()
	return 1 if valor < 0.20 else (2 if valor < 0.35 else 0)

func selecionar(indice: int) -> void:
	if indice < 0 or indice >= PREVIAS.size():
		return
	previa = indice
	avancar(0.0)

func avancar(delta: float) -> void:
	dados.segundos += delta
	tempo = dados.segundos
	hora = fposmod(tempo,DIA)/HORA if previa==0 else HORAS[previa]
	var bloco := floori(tempo/TRECHO)
	if bloco != _bloco:
		_bloco = bloco
		_anterior = _sortear(bloco-1)
		_atual = _sortear(bloco)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([int(dados.semente),bloco,"meteoros"])
		_meteoros = rng.randf() < 0.05
	var trecho := fposmod(tempo,TRECHO)
	var peso := smoothstep(0.0,TRANSICAO,trecho)
	chuva = lerpf(float(_anterior==1),float(_atual==1),peso)
	neblina = lerpf(float(_anterior==2),float(_atual==2),peso)
	if previa:
		chuva = 1.0 if previa in [2,7] else 0.0
		neblina = 1.0 if previa==3 else 0.0
	var sol := minf(hora-5.0,19.0-hora)
	noite = 1.0-smoothstep(0.0,2.0,sol)
	horizonte = 4.0*noite*(1.0-noite)
	tempestade = previa==6 or (previa==0 and _meteoros and trecho>=60 and trecho<90 and noite==1.0 and chuva+neblina==0.0)
