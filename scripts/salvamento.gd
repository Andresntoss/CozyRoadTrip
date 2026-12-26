extends RefCounted
## Salvamento único e versionado. Cada módulo usa a própria seção; as demais são preservadas.

const VERSAO := 3
const CAMINHO := "user://salvamento.json"

var dados: Dictionary = {"versao": VERSAO}
## Falso se o arquivo veio de uma versão mais nova: nesse caso nada é sobrescrito.
var pode_gravar := true


func carregar() -> void:
	if not FileAccess.file_exists(CAMINHO):
		return
	var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
	if not (lido is Dictionary and lido.has("versao")):
		# Arquivo corrompido: guarda uma cópia antes de começar do zero.
		pode_gravar = DirAccess.copy_absolute(CAMINHO, CAMINHO + ".corrompido") == OK
		return
	pode_gravar = int(lido["versao"]) <= VERSAO
	if int(lido.versao) < VERSAO:
		var backup := CAMINHO + ".v%d.bak" % int(lido.versao)
		if not FileAccess.file_exists(backup) and DirAccess.copy_absolute(CAMINHO,backup) != OK:
			pode_gravar = false
			push_error("Falha no backup. O salvamento original foi preservado.")
			return
		lido.versao = VERSAO
	dados = lido


## Grava em arquivo temporário e renomeia, para não perder o anterior numa falha.
func gravar() -> void:
	if not pode_gravar:
		return
	var arquivo := FileAccess.open(CAMINHO + ".tmp", FileAccess.WRITE)
	if arquivo == null:
		push_error("Não foi possível salvar: %s" % error_string(FileAccess.get_open_error()))
		return
	arquivo.store_string(JSON.stringify(dados, "\t"))
	arquivo.close()
	DirAccess.rename_absolute(CAMINHO + ".tmp", CAMINHO)

