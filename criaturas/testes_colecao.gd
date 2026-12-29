extends SceneTree
const Main = preload("res://scripts/main.gd")
var erros := 0

func _initialize() -> void:
	_testar.call_deferred()

func _checar(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		erros += 1

func _testar() -> void:
	var cena := Main.new()
	cena.salvamento = Main.Salvamento.new()
	cena.salvamento.pode_gravar = false
	root.add_child(cena)
	for ligacao: Dictionary in cena.tree_exiting.get_connections():
		cena.tree_exiting.disconnect(ligacao.callable)
	cena._interface._abrir("criaturas")
	cena._interface._painel.size = Vector2(960,160)
	await process_frame
	await process_frame
	var c := cena._interface._colecao
	_checar(c.is_visible_in_tree() and not cena._mundo.pausado, "Viagem")
	var j := cena._j
	_checar(c.atual==j.equipe[0],"Seleção inicial pela equipe")
	c.selecionar("base2")
	_checar(c.resumo(j.pets[c.atual]).contains("HP 75"), "Ficha")
	for i in c.ABAS.size():
		c.abrir(i)
		await process_frame
		for n in c.corpo.get_children():
			_checar(Rect2(Vector2.ZERO,Vector2(960,160)).encloses(n.get_rect()),str(i)+" "+str(n.get_rect()))
	var celulas := {}
	for n in c.corpo.get_children():
		if n is Label and n.text.ends_with("×"):
			celulas[n.tooltip_text] = n.text
	for ataque: String in c.CAT.tipos:
		for alvo: String in c.CAT.tipos:
			var valor := str(j.calc.efetividade(ataque,alvo)).replace(".",",")+"×"
			var chave := "%s contra %s • %s" % [c.elemento(ataque),c.elemento(alvo),valor]
			_checar(celulas.get(chave) == valor,chave)
	c.abrir(4)
	var dex_anterior: Dictionary = j.d.dex.duplicate()
	for id: String in c.CAT.formas:
		j.d.dex[id] = "Vista"
		c.ver(id)
		await process_frame
		var textos := PackedStringArray()
		for n in c.corpo.get_children():
			if n is Label:
				textos.append(n.text)
				var fonte: Font = n.get_theme_font("font")
				var px: int = n.get_theme_font_size("font_size")
				if n.autowrap_mode == TextServer.AUTOWRAP_OFF:
					_checar(fonte.get_string_size(n.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x <= n.size.x,n.text)
				else:
					_checar(n.get_line_count()<=2,n.text)
				_checar(n.get_rect().end.y<=160,"Altura • "+n.text)
		var texto := "\n".join(textos)
		var f: Dictionary = c.CAT.formas[id]
		var p: Dictionary = c.CAT.passivas[f.passiva]
		_checar(texto.contains(p.nome) and texto.contains(p.frente) and texto.contains(p.atras),id)
		for golpe: String in f.golpes:
			var g: Dictionary = c.CAT.golpes[golpe]
			_checar(texto.contains(g.nome) and texto.contains(g.descricao),id+" "+golpe)
	j.d.dex = dex_anterior
	c.abrir(4)
	_checar(c.busca.visible and c.detalhe.is_empty(),"Voltar ao bestiário")
	c.selecionar("base3")
	c.posicao(0)
	_checar(j.equipe == ["base1","base0","base4"],"Duplicata bloqueada")
	c.posicao(1)
	_checar(j.equipe == ["base1","base3","base4"],"Segundo Musgato")
	c.posicao(0)
	_checar(j.equipe == ["base3","base1","base4"],"Inversão")
	c.selecionar("base7")
	c.posicao(2)
	c.preset("1","salvar")
	c.selecionar("base2")
	c.posicao(2)
	_checar(not j.liberar(["base7"]), "Proteção de time salvo")
	c.preset("1","usar")
	_checar(j.equipe == ["base3","base1","base7"],"Reserva")
	c.apelido("Facho")
	c.trocar("favorito")
	_checar(not j.liberar(["base2","base6"]) and j.pets.has("base6"),"Lote protegido")
	c.busca.text = "facho"
	c.atualizar()
	_checar(c.ids == ["base2"],"Busca")
	c.busca.text = ""
	for ordem in ["Nome","Potencial","Espécie","HP"]:
		c.ordem = ordem
		c.atualizar()
	cena._interface._abrir("diario")
	_checar(not c.busca.visible and c.secao == "diario","Diário independente")
	c.nota("Primeira estrada")
	cena._interface._abrir("viagem")
	_checar(c.busca.visible and c.secao == "viagem","Viagem independente")
	c.selecionar("base6")
	c.enviar()
	_checar(j.protegido("base6"),"Expedição")
	j.d.km = 49.99
	j.avancar(0.02,cena._inventario,cena._recrutamento)
	_checar(not j.protegido("base6") and j.d.encontros.back().especial,"Retorno e especial")
	j.pets.base0.treino = true
	_checar(j.consumir("base3","base0","evoluir") == "", "Evolução")
	j.pets.base5.treino = true
	_checar(j.consumir("base3","base5","hp") == "" and j.pets.base3.ev.hp == 2,"Treino")
	cena._interface._abrir("inventario")
	_checar(not c.visible and cena._interface.encontros._texto.visible, "Inventário")
	cena._interface._abrir("criaturas")
	cena._iniciar_duelo()
	var motor := cena._duelo.motor
	_checar(motor.visao(0).pets[0].atributos == j.atributos(j.pets.base3),"F5 com EVs")
	cena._duelo._controle(2)
	for i in 300:
		if motor.resultado != "":
			break
		cena._duelo._process(1.3)
	_checar(j.pets.base3.v+j.pets.base3.d == 1,"Estatísticas")
	cena._duelo.pedir_saida()
	_checar(j.equipe == ["base3","base1","base7"],"Retorno")
	c.soltar(["base4","base6"])
	_checar(j.pets.has("base4") and c.acao.is_valid(),"Confirmação")
	c.acao.call()
	var s := Main.Salvamento.new()
	s.dados = JSON.parse_string(JSON.stringify(j.d))
	var volta := Main.Jornada.new(s)
	_checar(volta.pets.size()==4 and volta.equipe==j.equipe and volta.pets.base2.favorito,"Persistência")
	_checar(volta.atributos(volta.pets.base3)==j.atributos(j.pets.base3),"Recarga")
	_checar(volta.d.diario.any(func(e): return e.texto=="Primeira estrada"),"Diário")
	var antigo := Main.Salvamento.new()
	antigo.dados.colecao = [{"id_individual":"abc","especie":"marco_lito","iv":{},"ev":{}}]
	var migrado := Main.Jornada.new(antigo)
	_checar(migrado.pets.size()==9 and migrado.pets.abc.iv.size()==6,"Migração")
	var reaberto := Main.new()
	reaberto.salvamento = Main.Salvamento.new()
	reaberto.salvamento.pode_gravar = false
	volta.pets.base2.favorito = false
	s.pode_gravar = false
	_checar(volta.liberar(["base2"]),"Libertar Farolento antes de reiniciar")
	reaberto.salvamento.dados = JSON.parse_string(JSON.stringify(volta.d))
	root.add_child(reaberto)
	var painel := reaberto._interface._colecao
	_checar(painel.atual==volta.equipe[0] and not reaberto._j.pets.has("base2"),"Reabrir sem o Farolento inicial")
	painel.atual = "base2"
	reaberto._interface._abrir("viagem")
	_checar(painel.atual==volta.equipe[0],"Viagem com seleção removida")
	print("Coleção • %d falhas" % erros)
	quit(int(erros>0))
