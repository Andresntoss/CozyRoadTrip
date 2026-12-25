extends RefCounted
## Núcleo numérico sem cena. Os IDs de forma e golpe vêm do catálogo.
const Perfil = preload("res://batalha/balanceamento.gd")
const Catalogo = preload("res://criaturas/catalogo.gd")
var cfg: Perfil
var dados: Catalogo
var rng := RandomNumberGenerator.new()

func _init(semente: int, perfil: Perfil = preload("res://batalha/balanceamento.tres"),
		catalogo: Catalogo = preload("res://criaturas/catalogo.tres")) -> void:
	cfg = perfil
	dados = catalogo
	rng.seed = semente

func pontos(receptor: String, doador: String) -> int:
	var a: Dictionary = dados.formas[receptor]
	var b: Dictionary = dados.formas[doador]
	if a.linhagem == b.linhagem:
		return cfg.ev_linhagem
	return cfg.ev_tipo if a.tipo == b.tipo else cfg.ev_outro

func _valido(valores: Dictionary, base: Dictionary, limite: int, total: int) -> bool:
	var soma := 0
	for chave: String in valores:
		var v: Variant = valores[chave]
		if not base.has(chave) or not v is int or v < 0 or v > limite:
			return false
		soma += int(v)
	return soma <= total

## Retorna uma ficha nova. Um treino inválido produz dicionário vazio.
func ficha(id: String, iv: Dictionary = {}, ev: Dictionary = {}) -> Dictionary:
	if not dados.formas.has(id):
		return {}
	var forma: Dictionary = dados.formas[id]
	var base: Dictionary = forma.base
	if not _valido(iv, base, cfg.iv_max, base.size() * cfg.iv_max):
		return {}
	if not _valido(ev, base, cfg.ev_max, cfg.ev_total):
		return {}
	var atributos := {}
	for chave: String in base:
		var bonus := cfg.bonus_iv * int(iv.get(chave, 0)) + cfg.bonus_ev * int(ev.get(chave, 0))
		atributos[chave] = float(base[chave]) * (1.0 + bonus)
	atributos.hp = roundi(atributos.hp)
	return {"id": id, "tipo": forma.tipo, "passiva": forma.passiva, "atributos": atributos,
		"hp": atributos.hp, "frente": true, "status": "", "estagios": {}, "critico": 0}

## parceiro é o outro indivíduo ativo, nunca a reserva.
func atributo(f: Dictionary, chave: String, parceiro: Dictionary = {}) -> float:
	var base: float = f.atributos[chave]
	if chave == "hp":
		return base
	var bruto: int = f.estagios.get(chave, 0)
	if chave == "def" and f.status == "sonolencia":
		bruto -= int(f.get("sono", 0))
	var grau := clampi(bruto, -cfg.limite, cfg.limite)
	if chave == "spd":
		var imune: bool = f.frente and f.passiva == "corrente_favoravel"
		if imune:
			grau = maxi(0, grau)
		elif f.status == "paralisia":
			base *= 1.0 - cfg.paralisia_spd
		if _apoio(parceiro, "corrente_favoravel"):
			base *= 1.0 + cfg.vento_spd
		return base * (1.0 + grau * cfg.passo_spd)
	if chave == "atk" and f.status == "queimadura":
		base *= 1.0 - cfg.queimadura_atk
	return base * (1.0 + grau * cfg.passo)

func _apoio(f: Dictionary, id: String) -> bool:
	return not f.is_empty() and f.hp > 0 and not f.frente and f.passiva == id

func efetividade(tipo: String, alvo: String) -> float:
	if tipo == "sem_tipo":
		return 1.0
	match dados.tipos[tipo][alvo]:
		1: return cfg.fraqueza
		-1: return cfg.resistencia
	return 1.0

func chance(f: Dictionary) -> float:
	var grau: int = f.critico
	if _apoio(f, "brasa_viva"):
		grau += cfg.crit_brasa
	return cfg.chances[clampi(grau, 0, cfg.chances.size() - 1)]

func fadiga(rodada: int) -> float:
	if rodada < cfg.inicio:
		return 0.0
	return minf(1.0, cfg.inicial + (rodada - cfg.inicio) * cfg.incremento)

func metodo_d(poder: float, ataque: float, defesa: float) -> float:
	if ataque <= 0 or poder <= 0:
		return 0.0
	var a := pow(ataque, cfg.expoente)
	return poder * cfg.k * a / (a + pow(maxf(0, defesa), cfg.expoente))

## Prévia sem crítico ou variação não avança o gerador. Nunca altera o HP.
func golpe(id: String, usuario: Dictionary, alvo: Dictionary, apoio_alvo: Dictionary = {},
		previa: bool = false) -> Dictionary:
	var g: Dictionary = dados.golpes[id]
	var resultado := {"dano": 0, "real": 0, "critico": false, "recuo": 0, "cura": 0}
	if g.poder <= 0 or usuario.hp <= 0 or alvo.hp <= 0:
		return resultado
	var fisico: bool = g.categoria == "fisico"
	var a := atributo(usuario, "atk" if fisico else "sp_atk")
	var d := atributo(alvo, "def" if fisico else "sp_def")
	var valor := metodo_d(g.poder, a, d) * efetividade(g.tipo, alvo.tipo)
	if g.tipo == usuario.tipo:
		valor *= cfg.stab
	if usuario.passiva == "brasa_viva" and usuario.frente and usuario.hp <= usuario.atributos.hp * cfg.limiar_brasa:
		valor *= 1.0 + cfg.bonus_brasa
	if usuario.passiva == "chama_errante" and usuario.frente == fisico:
		valor *= 1.0 + cfg.chama_errante
	var protecao := "guardiao_da_estrada" if fisico else "blindagem_isolante"
	if alvo.frente and alvo.passiva == protecao:
		valor *= 1.0 - cfg.protecao_propria
	if _apoio(apoio_alvo, protecao):
		valor *= 1.0 - cfg.protecao_aliado
	if not previa:
		var prob := chance(usuario)
		resultado.critico = prob >= 1.0 or rng.randf() < prob
		if resultado.critico:
			valor *= cfg.multiplicador_critico
		if cfg.variar:
			valor *= rng.randf_range(cfg.piso, cfg.teto)
	resultado.dano = maxi(cfg.minimo, roundi(valor))
	resultado.real = mini(alvo.hp, resultado.dano)
	resultado.recuo = roundi(resultado.real * float(g.get("recuo", 0)))
	if usuario.passiva == "reservatorio_vivo":
		resultado.cura = roundi(resultado.real * (cfg.absorcao if usuario.frente else cfg.cura_parceiro))
	return resultado
