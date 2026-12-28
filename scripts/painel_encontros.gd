extends VBoxContainer
## A seleção pertence ao painel. Recrutamento valida e grava as tentativas.
signal batalhar(indice: int)
signal atualizar
signal captura_realizada(id: String)
const Recrutamento := preload("res://scripts/recrutamento.gd")
var _recrutamento: Recrutamento
var _grupo := -1
var _descartar := false
var _resultado := ""
var _ofertas := HBoxContainer.new()
var _texto := Label.new()

func _ready() -> void:
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto.add_theme_font_size_override("font_size", 10)
	_ofertas.alignment = BoxContainer.ALIGNMENT_CENTER
	rolagem.add_child(_texto)
	add_child(rolagem)
	add_child(_ofertas)

func limpar() -> void:
	_grupo = -1
	_descartar = false
	_resultado = ""

func limpar_ofertas() -> void:
	for antigo: Node in _ofertas.get_children():
		_ofertas.remove_child(antigo)
		antigo.queue_free()

func _opcao(txt: String,acao: Callable,ativo := true) -> void:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not ativo
	b.add_theme_font_size_override("font_size",10)
	b.pressed.connect(acao)
	_ofertas.add_child(b)

func _selecionar_grupo(i: int, msg := "") -> void:
	_grupo = i
	_resultado = msg
	_descartar = false
	atualizar.emit()

func exibir(grupos: Array,total: int) -> void:
	_texto.text = _resultado + "\nAgrados • %d\n" % total
	if _grupo < 0 or _grupo >= grupos.size():
		_grupo = -1
		for i in grupos.size():
			var g: Dictionary = grupos[i]
			_texto.text += "\n%d   %s   %s" % [i+1,"Especial" if g.especial else "Comum",", ".join(g.membros.map(_recrutamento.nome))]
			_opcao(("Recrutar" if g.venceu else "Batalhar")+" • %d" % (i+1),_escolher_grupo.bind(i))
		return
	var grupo: Dictionary = grupos[_grupo]
	if _descartar:
		_texto.text = "Dispensar o grupo? As tentativas restantes serão perdidas."
		_opcao("Cancelar",_selecionar_grupo.bind(_grupo))
		_opcao("Dispensar",_dispensar)
		return
	_texto.text += "Uma tentativa por criatura • 1 agrado • 20% de chance\nVolte depois para usar as tentativas restantes."
	for k in 3:
		var m: Dictionary = grupo.membros[k]
		_opcao(_recrutamento.nome(m)+(" • usada" if m.tentou else ""),_oferecer.bind(k),not m.tentou and total>0)
	_opcao("Guardar",_selecionar_grupo.bind(-1))
	_opcao("Dispensar…",func(): _descartar = true; atualizar.emit())

func _dispensar() -> void:
	_recrutamento.concluir(_grupo,false)
	_selecionar_grupo(-1,"Grupo dispensado.")

func _escolher_grupo(i: int) -> void:
	if _recrutamento.encontros()[i].venceu:
		_selecionar_grupo(i)
	else:
		batalhar.emit(i)

func _oferecer(k: int) -> void:
	if not _recrutamento.pode_oferecer(_grupo,k):
		return
	var nome := _recrutamento.nome(_recrutamento.encontros()[_grupo].membros[k])
	var antes := _recrutamento.encontros().size()
	var capturou := _recrutamento.oferecer(_grupo,k)
	if capturou:
		captura_realizada.emit(_recrutamento.colecao().back().id_individual)
	if antes > _recrutamento.encontros().size():
		_grupo = -1
	_resultado = nome + (" entrou para a coleção." if capturou else " fugiu.")
	atualizar.emit()

func configurar(recruta: Recrutamento) -> void:
	_recrutamento = recruta

func mensagem(txt: String) -> void:
	_resultado = txt

func inventario(txt: String) -> void:
	_texto.text = txt

func retorno(grupo: int, venceu: bool) -> void:
	_grupo = grupo if venceu else -1
	_resultado = "Vitória! Escolha quem recrutar." if venceu else "Encontro encerrado sem captura."
