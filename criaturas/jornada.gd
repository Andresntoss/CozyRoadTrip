extends RefCounted
const Calc = preload("res://batalha/calculo.gd")
const CAT = preload("res://criaturas/catalogo.tres")
const INICIAIS := ["musgato","soprino","farolento","musgato","marecula","cinzeiro","ferruxo","marco_lito"]
const ATR := ["hp","atk","def","sp_atk","sp_def","spd"]
const ROTA := "Floresta dos Fungos"
const ESPECIAL := 50
const EXPEDICAO := 10
var calc := Calc.new(0)
var save: RefCounted
var d: Dictionary
var pets := {}
var equipe: Array
var rng := RandomNumberGenerator.new()

func _init(s: RefCounted) -> void:
	save = s
	d = s.dados
	d.merge({"colecao":[],"km":0.0,"diario":[],"dex":{},"times":{},"recordes":{},"especiais":[],"vitorias":0})
	if not d.has("equipe"):
		var iniciais := []
		for i in INICIAIS.size():
			iniciais.append({"id_individual":"base%d" % i,"especie":INICIAIS[i],"origem":"Inicial"})
		d.colecao = iniciais + d.colecao
		d.equipe = ["base1","base0","base4"]
		logar("Viagem","Início da jornada • " + ROTA)
		logar("Equipe","Primeira equipe • Soprino, Musgato e Marécula")
	equipe = d.equipe
	d.especiais = d.especiais.map(func(i): return int(i))
	for p: Dictionary in d.colecao:
		preparar(p)
		if not d.dex.has(p.especie) or d.dex[p.especie] == "Vista":
			d.dex[p.especie] = "Obtida"
	for id: String in d.get("encontros",[]):
		visto(id)

func preparar(p: Dictionary) -> void:
	p.merge({"apelido":"","favorito":false,"treino":false,"iv":{},"ev":{},"shiny":false,"origem":"Anterior","data":"","km":0,"afeto":0,"v":0,"d":0,"ko":0,"volta":0})
	for a: String in ATR:
		if not p.iv.has(a):
			p.iv[a] = 0 if p.origem == "Inicial" else rng.randi_range(0,calc.cfg.iv_max)
		p.iv[a] = int(p.iv[a])
		p.ev[a] = int(p.ev.get(a,0))
	pets[p.id_individual] = p

func nome(p: Dictionary) -> String:
	return ("✦ " if p.shiny else "") + (p.apelido if p.apelido else CAT.formas[p.especie].nome)

func logar(tipo: String, txt: String) -> void:
	d.diario.append({"tipo":tipo,"texto":txt,"km":int(d.km),"data":Time.get_datetime_string_from_system(false,true)})

func visto(id: String) -> void:
	if not d.dex.has(id):
		d.dex[id] = "Vista"

func potencial(p: Dictionary) -> int:
	return roundi(100.0 * int(p.iv.values().reduce(func(a,b): return a+b,0)) / (6*calc.cfg.iv_max))

func atributos(p: Dictionary) -> Dictionary:
	return calc.ficha(p.especie,p.iv,p.ev).atributos

func capturar(p: Dictionary, especial: bool) -> void:
	p.origem = ROTA
	p.data = Time.get_date_string_from_system()
	p.km = int(d.km)
	p.shiny = rng.randi_range(1,32 if especial else 512) == 1
	preparar(p)
	if p.shiny or especial or d.dex.get(p.especie) != "Capturada":
		logar("Captura", ("Shiny • " if p.shiny else "") + ("Encontro especial • " if especial else "") + nome(p))
	d.dex[p.especie] = "Capturada"
	recordes(p)

func recordes(p: Dictionary) -> void:
	var valores := atributos(p)
	var novos := PackedStringArray()
	for a: String in ATR:
		if valores[a] > d.recordes.get(a,0):
			d.recordes[a] = valores[a]
			novos.append(a.to_upper())
	if not novos.is_empty():
		logar("Recorde",nome(p) + " • " + ", ".join(novos))

func posicao(id: String, pos: int) -> String:
	if pets[id].volta > 0:
		return "Aguarde o retorno da expedição."
	var anterior := equipe.find(id)
	for i in 3:
		if i != pos and anterior < 0 and CAT.formas[pets[equipe[i]].especie].linhagem == CAT.formas[pets[id].especie].linhagem:
			return "Essa linhagem já ocupa a posição %d." % (i+1)
	if anterior >= 0:
		equipe[anterior] = equipe[pos]
	equipe[pos] = id
	save.gravar()
	return ""

func protegido(id: String) -> bool:
	if not pets.has(id) or id in equipe or pets[id].favorito or pets[id].volta > 0:
		return true
	for time: Array in d.times.values():
		if id in time:
			return true
	return false

func liberar(ids: Array) -> bool:
	if ids.is_empty() or ids.any(protegido):
		return false
	for id: String in ids:
		pets.erase(id)
	d.colecao = d.colecao.filter(func(p): return pets.has(p.id_individual))
	save.gravar()
	return true

func consumir(id: String, outro: String, atributo: String) -> String:
	if id == outro or protegido(outro) or not pets[outro].treino or pets[id].volta > 0:
		return "Marque um doador disponível para treino."
	var p: Dictionary = pets[id]
	var f: Dictionary = CAT.formas[p.especie]
	if atributo == "evoluir":
		if not f.evolucao or pets[outro].especie != p.especie:
			return "Evolução exige uma duplicata da mesma espécie e uma próxima forma."
		p.especie = f.evolucao
		if not d.dex.has(p.especie) or d.dex[p.especie] == "Vista":
			d.dex[p.especie] = "Obtida"
		logar("Evolução",f.nome + " → " + CAT.formas[p.especie].nome)
	else:
		var total := int(p.ev.values().reduce(func(a,b): return a+b,0))
		var pontos := mini(calc.pontos(p.especie,pets[outro].especie),mini(calc.cfg.ev_max-p.ev[atributo],calc.cfg.ev_total-total))
		if pontos <= 0:
			return "Limite de EVs atingido."
		p.ev[atributo] += pontos
	recordes(p)
	liberar([outro])
	return ""

func avancar(km: float, inv: RefCounted, recruta: RefCounted) -> void:
	var antes := floori(d.km)
	d.km += km
	var fim := floori(d.km)
	if antes == fim:
		return
	for id: String in equipe:
		var p: Dictionary = pets[id]
		p.afeto = mini(100,p.afeto + floori(fim/5.0)-floori(antes/5.0))
	for p: Dictionary in pets.values():
		if p.volta > 0 and d.km >= p.volta:
			p.volta = 0
			logar("Viagem",nome(p) + " voltou com 2 agrados.")
			inv.adicionar(inv.AGRADO,2)
	if fim % 25 == 0:
		var amigo: Dictionary = pets[equipe[0]]
		logar("Viagem",nome(amigo) + " trouxe um presente.")
		inv.adicionar(inv.AGRADO,2 if amigo.afeto >= 50 else 1)
	if fim % ESPECIAL == 0 and recruta.encontrar():
		var especie: String = d.encontros.back()
		d.especiais.append(d.encontros.size()-1)
		visto(especie)
		logar("Viagem","Encontro especial • " + CAT.formas[especie].nome)
	if fim in [1,10,50] or fim % 100 == 0:
		logar("Conquista","Percorreu %d km" % fim)
	save.gravar()

func resultado(motor: RefCounted) -> void:
	var venceu: bool = motor.resultado == "a"
	for id: String in equipe:
		var p: Dictionary = pets[id]
		p["v" if venceu else "d"] += 1
	for ev: Dictionary in motor.eventos:
		if ev.has("nocaute") and ev.nocaute < 3:
			pets[equipe[ev.nocaute]].ko += 1
	if venceu:
		d.vitorias += 1
		if d.vitorias == 1 or int(d.vitorias)%10 == 0:
			logar("Conquista","Vitórias • %d" % d.vitorias)
	save.gravar()
