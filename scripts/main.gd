extends Node2D
## Coordena a cena única, o relógio de viagem e os atalhos.
const Interface = preload("res://scripts/interface_estrada.gd")
const Janela = preload("res://scripts/janela.gd")
const Sessao = preload("res://scripts/sessao_duelo.gd")
const Duelo := preload("res://batalha/duelo_debug.gd")
const World := preload("res://scripts/world.gd")
const Salvamento := preload("res://scripts/salvamento.gd")
const Inventario := preload("res://scripts/inventario.gd")
const Recrutamento := preload("res://scripts/recrutamento.gd")
## Segundos de viagem. Valores de teste.
const INTERVALO_AGRADO := 360.0
const INTERVALO_ENCONTRO := 600.0
const VELOCIDADES: Array[float] = [2.0, 3.0, 1.0] # média, bônus, lenta
const Jornada = preload("res://criaturas/jornada.gd")

const Racha = World.Racha
var _pausa_teste := false
var _interface := Interface.new()
var _janela: Janela
var _sessao: Sessao
var _duelo: Duelo:
	get: return _sessao.tela
var _indice_velocidade := 0
var _mundo: World
var _inventario: Inventario
var _coleta := 0.0
var _recrutamento: Recrutamento
var _espera := 0.0
var _j: Jornada
var salvamento: Salvamento

func _ready() -> void:
	if salvamento == null:
		salvamento = Salvamento.new()
		salvamento.carregar()
	_inventario = Inventario.new(salvamento)
	_coleta = float(salvamento.dados.get("coleta", 0.0))
	_recrutamento = Recrutamento.new(salvamento, _inventario)
	_espera = float(salvamento.dados.get("espera_encontro", 0.0))
	_mundo = World.new()
	_mundo.clima.carregar(salvamento.dados)
	add_child(_mundo)
	_mundo.hud.aceitar.connect(_correr)
	_mundo.chegada.connect(_chegada)
	var migrar := not salvamento.dados.has("equipe") or salvamento.dados.has("especiais")
	_j = Jornada.new(salvamento)
	_mundo.biomas.iniciar(_j.d.km)
	_recrutamento.carregar(_j)
	_espera = minf(_espera,INTERVALO_ENCONTRO)
	if migrar:
		salvamento.gravar()
	_janela = Janela.new(get_window())
	_sessao = Sessao.new(_mundo,_recrutamento)
	_sessao.voltar.connect(_retomar)
	add_child(_interface)
	_interface.configurar(_mundo,_inventario,_recrutamento,salvamento)
	_interface.encontros.batalhar.connect(_iniciar_duelo)
	_interface.redimensionar.connect(_aplicar_janela)
	_interface.acelerar.connect(_acelerar)
	_interface.debug.bioma_escolhido.connect(func(i:int): _mundo.biomas.previa = i)
	_interface.debug.executar.connect(_executar)
	_interface.debug.trafego_escolhido.connect(_prever_trafego)
	_interface.debug.clima_escolhido.connect(_prever_clima)
	_interface.fixar.connect(_alternar_topo)
	get_window().always_on_top = true
	_interface.cor_topo(true)
	_aplicar_janela()
	_interface.atualizar()
	# O progresso parcial também é salvo ao fechar.
	tree_exiting.connect(func() -> void:
		salvamento.dados["coleta"] = _coleta
		salvamento.dados["espera_encontro"] = _espera
		salvamento.gravar())

func _aplicar_janela() -> void:
	_janela.estrada(_mundo,_interface.painel_aberto())
	_interface.dimensionar(_janela.escala)

func _alternar_topo() -> void:
	_janela.alternar_topo()
	_interface.cor_topo(get_window().always_on_top)

func _acelerar() -> void:
	_indice_velocidade = (_indice_velocidade + 1) % VELOCIDADES.size()
	_mundo.multiplicador = VELOCIDADES[_indice_velocidade]
	_interface.instrumentos(_janela.escala)

func _kmh() -> int:
	return World.kmh(_mundo.multiplicador)

func _process(delta: float) -> void:
	if _mundo.racha.fase!=Racha.Fase.LIVRE:
		if _mundo.racha.fase==Racha.Fase.RESULTADO:
			_mundo.racha.desacelerar(delta,_kmh())
			if is_equal_approx(_mundo.racha.retorno,1.0):
				_voltar_racha()
		return
	# Só conta com a viagem em movimento; com o jogo fechado, nada é coletado.
	if not _mundo.pausado:
		var anterior := floori(_j.d.km)
		salvamento.dados.coleta = _coleta
		salvamento.dados.espera_encontro = _espera
		_j.avancar(delta * _kmh() / 3600.0,_inventario,_recrutamento)
		_mundo.biomas.km = _j.d.km
		if anterior != floori(_j.d.km):
			_interface.atualizar_quilometro()
		_coleta += delta
		if _coleta >= INTERVALO_AGRADO:
			_coleta -= INTERVALO_AGRADO
			salvamento.dados.coleta = _coleta
			_inventario.adicionar(Inventario.AGRADO)
		_espera += delta
		if _espera >= INTERVALO_ENCONTRO:
			_espera = 0.0
			salvamento.dados.espera_encontro = 0.0
			_encontrar()
	if _duelo == null:
		_interface.instrumentos(_janela.escala)

func _unhandled_key_input(event: InputEvent) -> void:
	var tecla := event as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	_executar(tecla.keycode)

func _prever_trafego(indice: int) -> void:
	_mundo.trafego.iniciar(indice,_mundo.largura)

func _prever_clima(indice: int) -> void:
	_mundo.clima.selecionar(indice)
	_mundo.queue_redraw()
	_interface.previa_clima(_mundo.clima.PREVIAS[indice] if indice else "")

func _unhandled_input(event:InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and _mundo.hud.convite.is_visible_in_tree():
		var t := _mundo.trafego
		var largura:float = t.LARGURAS[t.tipo]
		if Rect2(t.x-largura/2,42,largura,64).has_point(_mundo.get_local_mouse_position()):
			_correr()

func _correr(teste:=false) -> void:
	var t := _mundo.trafego
	if _duelo!=null or _mundo.pausado or t.fase!=t.Fase.LADO or t.tipo==t.Tipo.CICLISTA or _mundo.racha.fase!=Racha.Fase.LIVRE:
		return
	_interface.fechar_painel()
	_interface.hide()
	_mundo.racha.teste = teste
	_mundo.racha.iniciar(t.tipo,t.x-_mundo.largura*0.5)
	_mundo.hud.atualizar(_mundo.largura,false)

func _saida_rival() -> void:
	var t := _mundo.trafego
	t.fase = t.Fase.SAIDA
	t.tempo = 0
	t.recuar = _mundo.racha.venceu

func _chegada() -> void:
	var r := _mundo.racha
	_saida_rival()
	r.x_final = _mundo.trafego.x
	if r.teste:
		return
	_j.logar("Racha","%s • %s • %.2f s • %d trocas perfeitas" % ["Vitória" if r.venceu else "Derrota",_mundo.trafego.NOMES[r.modelo],r.tempo,r.perfeitas])
	if r.venceu:
		_inventario.adicionar(Inventario.MOEDA,Racha.PREMIO)
	else:
		salvamento.gravar()
	r.saldo = _inventario.quantidade(Inventario.MOEDA)

func _voltar_racha() -> void:
	if _mundo.racha.fase!=Racha.Fase.RESULTADO:
		_saida_rival()
	if _mundo.racha.teste:
		_mundo.pausado = _pausa_teste
	_mundo.racha.fase = Racha.Fase.LIVRE
	_mundo.hud.atualizar(_mundo.largura,false)
	_interface.show()
	_interface.atualizar()

func _executar(codigo: Key) -> void:
	if _mundo.racha.fase!=Racha.Fase.LIVRE:
		if codigo==KEY_SPACE:
			_mundo.racha.trocar()
		elif codigo==KEY_ESCAPE:
			_voltar_racha()
		return
	if codigo == KEY_F5 or (_duelo != null and codigo == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		if _duelo != null:
			_duelo.pedir_saida()
		else:
			_iniciar_duelo()
		return
	if _duelo != null:
		return
	match codigo:
		KEY_F1: _interface.alternar_info()
		KEY_F2: _alternar_topo()
		KEY_F3:
			var t := _mundo.trafego
			_pausa_teste = _mundo.pausado
			_mundo.pausado = false
			t.iniciar(1 if t.tipo==t.Tipo.CHAMELEON else 0,_mundo.largura)
			t.fase = t.Fase.LADO
			t.x = _mundo.largura*0.5
			_correr(true)
		KEY_F4: _acelerar()
		KEY_F6: _inventario.adicionar(Inventario.AGRADO) # apenas para teste
		KEY_F7:
			if _recrutamento.encontros().size() >= Recrutamento.LIMITE:
				_interface.reserva_cheia()
			else:
				_interface.encontros.mensagem("")
				_encontrar()
		KEY_SPACE: _mundo.pausado = not _mundo.pausado
		KEY_ESCAPE: _interface.fechar_painel()

func _encontrar() -> void:
	if _recrutamento.encontrar():
		_interface.atualizar()

func _iniciar_duelo(grupo := -1) -> void:
	var tela := _sessao.iniciar(grupo)
	_interface.hide()
	_interface.ocultar_painel()
	_janela.duelo()
	add_child(tela)

func _retomar(grupo: int, venceu: bool) -> void:
	if grupo >= 0:
		_interface.retorno(grupo,venceu)
	_interface.show()
	_aplicar_janela()
