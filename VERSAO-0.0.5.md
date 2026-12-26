# Cozy Roadtrip 0.0.5 • Coleção e jornada

Abra **Criaturas** durante a viagem. As setas percorrem cinco indivíduos por vez. Clique no nome para consultar a ficha. A primeira coluna marca indivíduos para ações em lote. As marcas permanecem ao filtrar.

- **Ficha** mostra os atributos usados no F5. Passe o mouse nos golpes e na passiva para ver os efeitos. Use Comparar e escolha outra criatura. Salvar um apelido vazio restaura o nome da espécie. A estrela protege contra consumo e libertação. O brilho dourado identifica shiny.
- **Organizar** filtra por espécie, elemento, favoritos, treino ou shiny. A libertação exige confirmação. Se qualquer integrante estiver protegido, nenhum será removido.
- **Equipe** troca posições e salva três formações. Integrantes da equipe ativa e das salvas ficam protegidos. Apagar uma formação conserva as criaturas. O F5 registra vitórias, derrotas e nocautes diretos. Empates contam como derrota. Fugir ou sortear equipes não gera estatísticas da coleção.
- **Treino** usa uma doadora. Na ficha dela, ative Marcar treino e marque a primeira coluna. Selecione o nome da receptora. Em Treino, escolha um atributo ou Evoluir e confirme o consumo permanente. A mesma linhagem rende 5 EVs, o mesmo elemento rende 3 e os demais rendem 2. O excedente é descartado. Evoluir exige a mesma espécie. IV percentual é a soma dos IVs dividida pelo máximo possível.
- **Viagem** permite enviar uma criatura fora das equipes por 10 km. Ela volta com dois agrados. A equipe ganha afinidade. A cada 25 km a vanguarda traz um agrado ou dois com pelo menos 50 de afinidade. A cada 50 km, se houver vaga, aparece um encontro com chance shiny de 1/32 em vez de 1/512. Os números são provisórios. A velocidade padrão equivale a 1 km por minuto. A viagem pausada ou fechada não avança.
- **Bestiário** mantém as formas vistas e obtidas após libertação. **Diário** guarda marcos, recordes, evoluções, conquistas e notas filtráveis. A rota inicial usa o nome Floresta dos Fungos. Ainda não há troca de cenário por bioma.

Na primeira abertura, a versão 1 do salvamento é copiada para user://salvamento.json.v1.bak antes da atualização. As oito criaturas iniciais mantêm os atributos básicos com IV zero. Capturas antigas sem IV recebem valores de 0 a 20 uma única vez. Datas e distâncias anteriores desconhecidas não são reconstruídas.

Atalhos preservados incluem F5 para duelo, F6 para agrado e F7 para encontro. Para testar depois da importação, use godot --headless --script seguido de criaturas/testes_colecao.gd, scripts/testes_encontros.gd ou um dos quatro scripts testes*.gd de batalha.
