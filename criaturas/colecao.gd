extends Control
const Jornada = preload("res://criaturas/jornada.gd")
const CAT = Jornada.CAT
const ABAS := ["Ficha","Organizar","Equipe","Treino","Bestiário","Tipos"]
const TIPOS := {"agua":"Água","espirito":"Espírito"}
var j: Jornada
var atual := ""
var fixo := ""
var secao := "criaturas"
var aba := 0
var inicio := 0
var pagina := 0
var filtro := "Todos"
var ordem := "Captura"
var categoria := "Tudo"
var busca := LineEdit.new()
var corpo := Control.new()
var marcados := {}
var ids := []
var aviso := ""
var confirmar := ""
var acao := Callable()
var detalhe := ""
var _base := Control.new()

func _ready() -> void:
	add_child(_base)
	_base.size = Vector2(960,160)
	_base.add_child(corpo)
	corpo.size = _base.size
	_base.mouse_filter = Control.MOUSE_FILTER_PASS
	corpo.mouse_filter = Control.MOUSE_FILTER_PASS
	busca.placeholder_text = "Buscar nome…"
	campo(busca,5,3,173)
	_base.add_child(busca)
	busca.text_changed.connect(func(_t): inicio = 0; atualizar())
	resized.connect(ajustar)
	ajustar()
	atualizar()

func ajustar() -> void:
	_base.scale = Vector2.ONE * minf(1.0,size.x/960.0)

func campo(n: Control,x: int,y: int,w: int) -> void:
	n.add_theme_font_size_override("font_size",10)
	n.position = Vector2(x,y)
	n.size = Vector2(w,21)

func bot(txt: String,x: int,y: int,w: int,fn: Callable,ativo := false) -> Button:
	var b := Button.new()
	b.text = txt
	b.clip_text = true
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(fn)
	corpo.add_child(b)
	campo(b,x,y,w)
	if ativo:
		b.add_theme_color_override("font_color",Color("77eddb"))
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("154650")
		estilo.border_color = Color("52cfe5")
		estilo.set_border_width_all(1)
		b.add_theme_stylebox_override("normal",estilo)
	return b

func rot(txt: String,y: int,x := 236,w := 682) -> Label:
	var l := Label.new()
	l.text = txt
	l.clip_text = true
	l.tooltip_text = txt
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	corpo.add_child(l)
	campo(l,x,y,w)
	return l

func opc(itens: Array,valor: String,x: int,y: int,w: int,fn: Callable) -> void:
	var o := OptionButton.new()
	o.fit_to_longest_item = false
	for item: String in itens:
		o.add_item(item)
	o.select(itens.find(valor))
	o.item_selected.connect(func(i): fn.call(itens[i]))
	corpo.add_child(o)
	campo(o,x,y,w)

func entrada(txt: String,x: int,y: int,w: int,limite: int,fn: Callable) -> void:
	var e := LineEdit.new()
	e.max_length = limite
	e.placeholder_text = txt
	corpo.add_child(e)
	campo(e,x,y,w)
	e.text_submitted.connect(fn)
	bot("Salvar",x+w+3,y,65,func(): fn.call(e.text))

func tick() -> void:
	if secao == "viagem":
		atualizar()

func captura(id: String) -> void:
	busca.text = ""
	filtro = "Todos"
	ordem = "Captura"
	inicio = maxi(0,j.pets.size()-5)
	selecionar(id)

func selecionar(id: String) -> void:
	atual = id
	abrir(aba if aba < 4 else 0)

func abrir(i: int) -> void:
	aba = i
	pagina = 0
	detalhe = ""
	mostrar("")

func mostrar(msg: String) -> void:
	aviso = msg
	confirmar = ""
	acao = Callable()
	atualizar()

func pedir(txt: String,fn: Callable) -> void:
	confirmar = txt
	acao = fn
	atualizar()

func rolar(n: int) -> void:
	inicio = clampi(inicio+n,0,maxi(0,ids.size()-5))
	atualizar()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.position.x < 229:
		if ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			rolar(1 if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)

func marcar(id: String) -> void:
	if not marcados.erase(id):
		marcados[id] = true
	mostrar("")

func valor(p: Dictionary) -> Variant:
	match ordem:
		"Nome": return j.nome(p).to_lower()
		"Espécie": return CAT.formas[p.especie].nome
		"Potencial": return -j.potencial(p)
		_: return -j.atributos(p)[ordem.to_lower()]

func listar() -> void:
	ids.clear()
	var valores := {}
	for p: Dictionary in j.d.colecao:
		var f: Dictionary = CAT.formas[p.especie]
		if not busca.text.strip_edges().is_empty() and (f.nome+" "+p.apelido).findn(busca.text.strip_edges()) < 0:
			continue
		if secao == "criaturas" and filtro not in ["Todos",f.nome,TIPOS.get(f.tipo,f.tipo.capitalize())]:
			if not ((filtro == "Favoritos" and p.favorito) or (filtro == "Treino" and p.treino) or (filtro == "Shiny" and p.shiny)):
				continue
		ids.append(p.id_individual)
		if secao == "criaturas" and ordem != "Captura":
			valores[p.id_individual] = valor(p)
	if secao == "criaturas" and ordem != "Captura":
		ids.sort_custom(func(a,b): return valores[a] < valores[b])
	inicio = mini(inicio,maxi(0,ids.size()-5))
	bot("▲",181,3,22,rolar.bind(-5))
	bot("▼",205,3,22,rolar.bind(5))
	for i in mini(5,ids.size()-inicio):
		var id: String = ids[inicio+i]
		var p: Dictionary = j.pets[id]
		var pos := j.equipe.find(id)
		var prefixo := "%d ♛  " % (pos+1) if pos >= 0 else ""
		var y := 26+i*22
		if secao == "criaturas":
			bot("✓" if marcados.has(id) else "·",5,y,23,marcar.bind(id),marcados.has(id))
		elif p.volta > 0:
			rot("→",y,7,20)
		var b := bot(prefixo+("★ " if p.favorito else "")+j.nome(p)+("  ↑" if p.treino else ""),30,y,197,selecionar.bind(id),atual == id)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text = id
		if p.shiny:
			b.add_theme_color_override("font_color",Color("ffda74"))
	if secao == "viagem":
		rot("Escolha uma criatura",137,6,220)
		return
	rot("%d de %d  •  %d marcadas" % [ids.size(),j.pets.size(),marcados.size()],137,6,220)

func atualizar() -> void:
	for n in corpo.get_children():
		corpo.remove_child(n)
		n.queue_free()
	busca.visible = secao != "diario"
	if secao == "diario":
		diario()
		return
	# A seleção é temporária. Uma criatura libertada ou usada no treino pode já não existir.
	if not j.pets.has(atual):
		atual = ""
		for id: String in j.equipe:
			if j.pets.has(id):
				atual = id
				break
		if atual.is_empty():
			if j.d.colecao.is_empty():
				rot("Nenhuma criatura na coleção.",45)
				return
			atual = j.d.colecao[0].id_individual
	if not j.pets.has(fixo):
		fixo = ""
	var guia := secao == "criaturas" and (aba == 5 or (aba == 4 and detalhe != ""))
	busca.visible = not guia
	if not guia:
		listar()
	if secao == "viagem":
		rot("VIAGEM    /    Expedições e afinidade",3).modulate = Color("77eddb")
		viagem(j.pets[atual])
		if aviso:
			rot(aviso,136).modulate = Color("ffcf83")
		return
	for i in ABAS.size():
		bot(ABAS[i],236+i*114,3,110,abrir.bind(i),aba == i)
	var p: Dictionary = j.pets[atual]
	if confirmar:
		rot(confirmar,45)
		bot("Confirmar",236,81,114,acao)
		bot("Cancelar",356,81,114,mostrar.bind(""))
		return
	match aba:
		0: ficha(p)
		1: organizar(p)
		2: times(p)
		3: treino(p)
		4:
			if detalhe:
				detalhes()
			else:
				dex()
		5: tabela_tipos()
	if aviso:
		rot(aviso,136).modulate = Color("ffcf83")

func resumo(p: Dictionary) -> String:
	var a := j.atributos(p)
	return "%s   HP %d   ATK %.1f   DEF %.1f   SP.ATK %.1f   SP.DEF %.1f   SPD %.1f   •   IV %d%%" % [j.nome(p),a.hp,a.atk,a.def,a.sp_atk,a.sp_def,a.spd,j.potencial(p)]

func ficha(p: Dictionary) -> void:
	var f: Dictionary = CAT.formas[p.especie]
	var passiva: Dictionary = CAT.passivas[f.passiva]
	rot("%s  |  %s  |  %s  |  %s" % [f.nome,TIPOS.get(f.tipo,f.tipo.capitalize()),f.arquetipo,passiva.nome],27).tooltip_text = passiva.frente+" / "+passiva.atras
	rot(resumo(p),48)
	if j.pets.has(fixo):
		rot(resumo(j.pets[fixo]),69).modulate = Color("77eddb")
	else:
		rot("   •   ".join(f.golpes.map(func(id): return CAT.golpes[id].nome)),69).tooltip_text = "\n".join(f.golpes.map(func(id): return CAT.golpes[id].descricao))
	var origem: String = "%s  %s  •  km %d" % [p.origem,p.data,p.km] if p.data else p.origem
	rot("%s     |    %d vitórias    %d derrotas    %d nocautes" % [origem,p.v,p.d,p.ko],90)
	bot("★ Favorita" if p.favorito else "Favoritar",236,112,98,trocar.bind("favorito"),p.favorito)
	bot("Desfixar" if fixo else "Comparar",338,112,99,comparar)
	entrada("Apelido",445,112,150,20,apelido)
	bot("Treino ✓" if p.treino else "Marcar treino",670,112,120,trocar.bind("treino"),p.treino)
	bot("Libertar",797,112,114,soltar.bind([atual]))

func comparar() -> void:
	fixo = atual if not fixo else ""
	mostrar("Selecione outra criatura para comparar." if fixo else "")

func apelido(txt: String) -> void:
	j.pets[atual].apelido = txt.strip_edges().left(20)
	j.save.gravar()
	mostrar("Apelido atualizado.")

func trocar(chave: String) -> void:
	var p: Dictionary = j.pets[atual]
	p[chave] = not p[chave]
	j.save.gravar()
	mostrar("")

func soltar(alvos: Array) -> void:
	if alvos.is_empty() or alvos.any(j.protegido):
		mostrar("Selecione criaturas disponíveis. Favoritas, equipes salvas e expedições são protegidas.")
		return
	var nomes := ", ".join(alvos.slice(0,3).map(func(id): return j.nome(j.pets[id])))
	pedir("Libertar %d permanentemente? %s%s" % [alvos.size(),nomes,"…" if alvos.size()>3 else ""],remover.bind(alvos))

func remover(alvos: Array) -> void:
	if not j.liberar(alvos):
		mostrar("A seleção contém criaturas protegidas.")
		return
	limpar()

func limpar() -> void:
	marcados.clear()
	mostrar("Alterações salvas.")

func organizar(p: Dictionary) -> void:
	var filtros := ["Todos","Favoritos","Treino","Shiny"]
	for f: Dictionary in CAT.formas.values():
		var tipo: String = TIPOS.get(f.tipo,f.tipo.capitalize())
		if not filtros.has(tipo):
			filtros.append(tipo)
	for f: Dictionary in CAT.formas.values():
		filtros.append(f.nome)
	rot("Filtrar por espécie, elemento ou marca                         Ordenar por",27)
	opc(filtros,filtro,236,49,188,func(v): filtro=v; inicio=0; mostrar(""))
	opc(["Captura","Nome","Espécie","Potencial","HP","ATK","DEF","SP_ATK","SP_DEF","SPD"],ordem,433,49,165,func(v): ordem=v; inicio=0; mostrar(""))
	bot("Limpar marcas",236,76,130,func(): marcados.clear(); mostrar(""))
	bot("Libertar marcadas (%d)" % marcados.size(),374,76,180,soltar.bind(marcados.keys()))
	rot("Marque na coluna esquerda. A seleção é mantida ao filtrar. Atual • "+j.nome(p),104)

func times(p: Dictionary) -> void:
	rot("Escolha a posição de "+j.nome(p)+"   •   Equipe atual do F5",27)
	for i in 3:
		bot(["Frente","Atrás","Reserva"][i]+" • "+j.nome(j.pets[j.equipe[i]]),236+224*i,50,218,posicao.bind(i),j.equipe[i]==atual)
		var k := str(i+1)
		bot("Salvar "+k,236+224*i,79,75,preset.bind(k,"salvar"))
		if j.d.times.has(k):
			bot("Usar "+k,314+224*i,79,69,preset.bind(k,"usar"))
			bot("Apagar",386+224*i,79,68,preset.bind(k,"apagar"))
			rot(", ".join(j.d.times[k].map(func(id): return j.nome(j.pets[id]))),103,236+224*i,218)

func posicao(i: int) -> void:
	mostrar(j.posicao(atual,i))

func preset(k: String,modo: String) -> void:
	match modo:
		"salvar": j.d.times[k] = j.equipe.duplicate()
		"usar": j.equipe.assign(j.d.times[k])
		"apagar": j.d.times.erase(k)
	j.save.gravar()
	mostrar("Equipe atualizada.")

func treino(p: Dictionary) -> void:
	rot("Receptor • "+j.nome(p)+"    |    Marque o doador para treino na Ficha e selecione só ele na coluna esquerda.",27)
	for i in 6:
		var a: String = Jornada.ATR[i]
		rot("%s   IV %d   EV %d" % [a.to_upper(),p.iv[a],p.ev[a]],51,236+113*i,112)
		bot("Treinar",236+113*i,74,105,preparar.bind(a))
	bot("Evoluir",236,103,108,preparar.bind("evoluir"))
	rot("Mesmo grupo +5 • Mesmo tipo +3 • Outros +2   |   Limite 20 por atributo, 40 totais",103,352,560)

func preparar(a: String) -> void:
	if marcados.size() != 1:
		mostrar("Marque apenas um doador na coluna esquerda.")
		return
	var outro: String = marcados.keys()[0]
	if outro == atual or j.protegido(outro) or not j.pets[outro].treino:
		mostrar("Selecione um doador diferente, marcado para treino e sem proteção.")
		return
	var p: Dictionary = j.pets[outro]
	pedir("Consumir %s (IV %d%%) para %s • %s? A ação é permanente." % [j.nome(p),j.potencial(p),j.nome(j.pets[atual]),a.to_upper()],consumir.bind(atual,outro,a))

func consumir(id: String,outro: String,a: String) -> void:
	var erro := j.consumir(id,outro,a)
	if erro:
		mostrar(erro)
	else:
		limpar()

func viagem(p: Dictionary) -> void:
	rot("%s    •    %.1f km    |    %s    •    Afinidade %d/100" % [j.rota(),j.d.km,j.nome(p),p.afeto],27)
	rot("A equipe ganha afinidade a cada 5 km. A vanguarda traz agrados a cada 25 km e dobra o presente com 50 de afinidade.",51)
	rot("A cada 50 km pode surgir um encontro especial se houver vaga. Chance shiny ampliada de 1/512 para 1/32.",76)
	if p.volta > 0:
		rot("Em expedição • faltam %.1f km" % (p.volta-j.d.km),104)
	else:
		bot("Expedição • 10 km",236,104,159,enviar)
		rot("Retorna com dois agrados. Use criaturas fora das equipes.",104,401,511)

func enviar() -> void:
	if atual in j.equipe or j.d.times.values().any(func(t): return atual in t):
		mostrar("Remova das equipes antes de enviar.")
		return
	j.pets[atual].volta = j.d.km + Jornada.EXPEDICAO
	j.save.gravar()
	mostrar("Expedição iniciada.")

func elemento(id: String) -> String:
	return TIPOS.get(id,"Sem tipo" if id=="sem_tipo" else id.capitalize())

func linha(txt: String,x: int,y: int,w: int,cor := Color.WHITE) -> Label:
	var l := rot(txt,y,x,w)
	l.size.y = 16
	l.modulate = cor
	return l

func detalhes() -> void:
	var f: Dictionary = CAT.formas[detalhe]
	var passiva: Dictionary = CAT.passivas[f.passiva]
	var destaque := Color("77eddb")
	bot("‹ Voltar",6,3,75,abrir.bind(4))
	linha(f.nome+" • "+elemento(f.tipo),89,5,143,destaque)
	linha(f.arquetipo+" • "+j.d.dex[detalhe],9,28,319)
	linha("   ".join(Jornada.ATR.map(func(a): return a.to_upper()+" "+str(f.base[a]))),9,44,319)
	linha("Passiva • "+passiva.nome,9,62,319,Color("ffda85"))
	for k in 2:
		var texto: String = "Vanguarda • "+passiva.frente if k==0 else "Retaguarda • "+passiva.atras
		var l := linha(texto,9,80+38*k,319)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size.y = 36
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	for k in f.golpes.size():
		var g: Dictionary = CAT.golpes[f.golpes[k]]
		var categoria: String = "Físico" if g.categoria=="fisico" else g.categoria.capitalize()
		var poder := "   •   Poder %d" % g.poder if g.poder else ""
		var alvo: String = "Usuário" if g.alvo=="usuario" else g.alvo.capitalize()
		linha("%s   •   %s   •   %s%s   •   Alvo: %s" % [g.nome,elemento(g.tipo),categoria,poder,alvo],342,26+k*33,602,destaque)
		linha(g.descricao,342,41+k*33,602)

func tabela_tipos() -> void:
	var forte := Color("77edbb")
	var fraco := Color("ffab90")
	var neutro := Color("bccbd6")
	linha("Efetividade dos golpes",11,5,210,Color("ffda85"))
	linha("Linha • tipo do golpe",11,30,210)
	linha("Coluna • tipo do alvo",11,47,210)
	linha("Vantagem • "+str(j.calc.cfg.fraqueza).replace(".",",")+"×",11,71,210,forte)
	linha("Desvantagem • "+str(j.calc.cfg.resistencia).replace(".",",")+"×",11,88,210,fraco)
	linha("Neutro • 1×",11,105,210,neutro)
	linha("Golpes sem tipo são neutros.",11,132,220)
	var tipos := CAT.tipos.keys()
	linha("Golpe  /  Alvo",236,27,95)
	for i in tipos.size():
		var ataque: String = tipos[i]
		var y := 43+i*16
		linha(elemento(ataque),236,y,93)
		var titulo := linha(elemento(ataque),330+i*87,27,85)
		titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		for k in tipos.size():
			var alvo: String = tipos[k]
			var fator := j.calc.efetividade(ataque,alvo)
			var valor := str(fator).replace(".",",")+"×"
			var cor := forte if fator>1 else (fraco if fator<1 else neutro)
			var celula := linha(valor,330+k*87,y,85,cor)
			celula.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			celula.tooltip_text = "%s contra %s • %s" % [elemento(ataque),elemento(alvo),valor]

func dex() -> void:
	rot("Formas conhecidas • %d / %d" % [j.d.dex.size(),CAT.formas.size()],26)
	var i := 0
	for id: String in CAT.formas:
		var b := bot(CAT.formas[id].nome if j.d.dex.has(id) else "???",236+(i%5)*136,49+floori(i/5.0)*29,130,ver.bind(id),j.d.dex.get(id,"Vista")!="Vista")
		b.disabled = not j.d.dex.has(id)
		i += 1

func ver(id: String) -> void:
	detalhe = id
	atualizar()

func diario() -> void:
	rot("DIÁRIO DE VIAGEM",5,12,210).modulate = Color("77eddb")
	rot("%d registros  •  %.1f km" % [j.d.diario.size(),j.d.km],28,12,213)
	rot("Filtrar por categoria",60,12,205)
	opc(["Tudo","Viagem","Equipe","Captura","Evolução","Recorde","Conquista","Nota"],categoria,12,84,190,func(v): categoria=v; pagina=0; mostrar(""))
	entrada("Escreva uma lembrança…",236,10,597,85,nota)
	var itens: Array = j.d.diario.filter(func(e): return categoria=="Tudo" or e.tipo==categoria)
	itens.reverse()
	pagina = clampi(pagina,0,maxi(0,ceili(itens.size()/4.0)-1))
	rot("Página %d" % (pagina+1),118,12,200)
	bot("▲",901,55,23,mudar_pagina.bind(-1))
	bot("▼",901,125,23,mudar_pagina.bind(1))
	for i in mini(4,itens.size()-4*pagina):
		var e: Dictionary = itens[4*pagina+i]
		rot("%s   •   km %d   •   %s   |   %s" % [e.data,e.km,e.tipo,e.texto],54+i*24,236,661)
	if itens.is_empty():
		rot("Nenhum registro nesta categoria.",60)

func mudar_pagina(delta: int) -> void:
	pagina += delta
	atualizar()

func nota(txt: String) -> void:
	if txt.strip_edges():
		j.logar("Nota",txt.strip_edges().left(85))
		j.save.gravar()
		categoria = "Tudo"
		pagina = 0
		mostrar("")
