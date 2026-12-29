extends SceneTree
const Biomas = preload("res://scripts/biomas.gd")
var itens := {}
func draw_texture(tex:Texture2D,p:Vector2,_c:Color) -> void:
	itens[tex] = p.x
func draw_texture_rect(tex:Texture2D,r:Rect2,_tile:bool,_c:Color) -> void:
	itens[tex] = r.position.x
func draw_rect(_r:Rect2,_c:Color) -> void:
	pass
func _initialize() -> void:
	var b := Biomas.new()
	b.carregar()
	b.objetos(self,0,3000,Color.WHITE)
	var mata:Dictionary = b.texturas[0]
	var vale:Dictionary = b.texturas[1]
	var ok := itens.has(mata.arvores) and itens.has(mata.ruinas) and not itens.has(vale.arbusto_a)
	b.iniciar(50)
	itens.clear()
	b.objetos(self,0,3000,Color.WHITE)
	var antes := itens.duplicate()
	itens.clear()
	b.objetos(self,0.1,3000,Color.WHITE)
	ok = ok and not itens.has(mata.arvores)
	for id in ["arvore_02","arbusto_a"]:
		var tex:Texture2D = vale[id]
		ok = ok and antes.has(tex) and itens.has(tex) and antes[tex]-itens[tex]==(6 if id=="arvore_02" else 9)
	print("Vegetação ",ok)
	quit(0 if ok else 1)
