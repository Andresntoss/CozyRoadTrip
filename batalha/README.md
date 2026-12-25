# Monster Taming 0.0.1

Módulo isolado em GDScript. Na raiz que contém project.godot, execute com o binário da Godot disponível no PATH.

```sh
godot --headless --path . --script res://batalha/testes.gd
```

O teste imprime a contagem de verificações e retorna 1 se houver falhas. A cena da viagem permanece intacta.

## Uso

```gdscript
const Calculo = preload("res://batalha/calculo.gd")

func exemplo() -> Dictionary:
    var motor := Calculo.new(123)
    var atacante := motor.ficha("marecula")
    var alvo := motor.ficha("cinzeiro", {"spd": 20}, {"atk": 10})
    return motor.golpe("01", atacante, alvo, {}, true)
```

O exemplo prevê 55 de dano. Passe false no último argumento para sortear crítico e variação pela semente. A prévia não consome sorteios. O retorno distingue dano calculado, dano real limitado pelo HP, recuo e cura bruta. Quem aplica a cura escolhe o receptor pela posição e limita o HP. As fichas são cópias de combate. Os atributos conservam as casas decimais, exceto HP arredondado.

## Balanceamento

- Abra batalha/balanceamento.tres no Inspector. K regula o dano global e o expoente regula o peso relativo de ataque e defesa. A variação vem desligada. Duplique o perfil para ensaios independentes.
- criaturas/catalogo.tres centraliza IDs, atributos, poder, categoria, alvo, descrições, matriz elemental e passivas. Para mudar números, mantenha as descrições correspondentes sincronizadas.
- Treino segue a revisão posterior ao bestiário. Mesma linhagem rende 5 EVs, mesmo tipo em outra linhagem rende 3 e outro tipo rende 2. pontos calcula a oferta sem consumir criaturas. ficha valida os limites e retorna um dicionário vazio para distribuição inválida.
- A imunidade de Soprino na frente suspende a perda de velocidade da paralisia sem remover o status. O teste de 3 EVs usa uma cópia sintética do catálogo.

Esta versão calcula valores e inclui os dados das habilidades. A resolução de turnos, o consumo de duplicatas, os gatilhos de status e cura ao fim da rodada, IA e interface pertencem às próximas etapas. Nenhuma simulação de vitória foi realizada.
