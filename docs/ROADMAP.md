# Roadmap — Ilha Zero

## Fase 0: Pré-produção
- [x] Definir conceito inicial do jogo.
- [x] Esboçar regiões do mapa.
- [x] Definir personagem de referência.
- [x] Delimitar MVP.
- [x] Definir direção visual mobile-first.
- [x] Escolher Stride 4.4+ como motor atual do protótipo.

## Fase 1: Preparação e protótipo local em Stride
- [x] Criar projeto Godot separado em Godot/.
- [ ] Criar cena principal com chão, luz e câmera.
- [ ] Adicionar personagem provisório Soldado Zero.
- [ ] Configurar câmera em terceira pessoa.
- [ ] Implementar movimentação, corrida e salto.
- [ ] Abrir o projeto no computador e validar execução.
- [ ] Corrigir eventuais erros e medir FPS.
- [ ] Construir o blockout das primeiras áreas da ilha.

## Fase 2: Núcleo de sobrevivência
- [ ] Implementar vida, dano e morte.
- [ ] Adicionar uma arma provisória e alvos de teste.
- [ ] Criar loot e inventário mínimo.
- [ ] Implementar zona segura e HUD.
- [ ] Adicionar controles de toque somente após validar o protótipo no PC.

## Fase 3: Vertical slice
- [ ] Melhorar cenário, iluminação, áudio e feedback de combate.
- [ ] Medir FPS, memória e estabilidade em diferentes configurações.
- [ ] Testar uma partida curta offline do início ao fim.

## Fase 4: Multiplayer experimental
- [ ] Definir arquitetura de rede e servidor autoritativo.
- [ ] Replicar movimento, disparos, dano, loot e estado da partida.
- [ ] Testar latência e estabilidade com poucos jogadores.

## Fase 5: Alpha
- [ ] Expandir mapa e variedade de itens.
- [ ] Avaliar modos solo, duplas e esquadrões.
- [ ] Testar balanceamento, desempenho e segurança.
- [ ] Coletar feedback e corrigir problemas prioritários.

## Critérios para avançar
Cada fase só avança quando o ciclo principal estiver funcional e testado. Não começar por loja, passe, dezenas de armas ou mapa enorme antes de ter uma partida pequena divertida e estável.

## Riscos principais
- Escopo excessivo para uma equipe pequena.
- Multiplayer e infraestrutura podem elevar muito o custo.
- Otimização tardia pode comprometer computadores modestos.
- Assets genéricos podem gerar problemas de licença; usar apenas conteúdo próprio ou com licença verificada.


## Nota de migração
A pasta `Godot/` permanece no repositório apenas como protótipo legado. A etapa ativa é Stride. O script `scripts/Setup-IlhaZero.ps1` apenas cria o projeto-base via CLI; ele não gera ainda o mapa nem os sistemas de jogo.