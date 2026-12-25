# Roadmap — Ilha Zero

## Fase 0: Pré-produção (agora)
- [x] Definir conceito inicial do jogo.
- [x] Esboçar regiões do mapa.
- [x] Definir personagem de referência.
- [x] Delimitar MVP.
- [x] Definir direção visual mobile-first.
- [ ] Definir faixa mínima de celulares e meta de FPS.

## Fase 1: Protótipo mobile local
- Criar projeto Unreal Engine 5 com configuração mobile.
- Definir dispositivos Android de referência, resolução-alvo e meta de FPS.
- Configurar controles por toque e interface adaptável.
- Configurar controle de personagem e câmera.
- Construir blockout das três primeiras áreas.
- Implementar uma arma, dano e alvos de teste.
- Criar loot e inventário mínimo.
- Implementar zona segura e HUD.

## Fase 2: Vertical slice
- Substituir parte do blockout por assets provisórios.
- Ajustar iluminação, áudio e feedback de combate.
- Medir FPS, memória, temperatura e consumo de bateria em celulares de entrada e intermediários.
- Testar uma partida completa local em dispositivos móveis.

## Fase 3: Multiplayer experimental
- Definir arquitetura autoritativa de servidor.
- Replicar movimento, disparos, dano, loot e estado da partida.
- Testar latência, reconexão e estabilidade com poucos jogadores.
- Só então aumentar o número de participantes.

## Fase 4: Alpha
- Expandir mapa e variedade de itens.
- Adicionar duplas e esquadrões.
- Testar balanceamento, desempenho e segurança.
- Coletar feedback e corrigir problemas prioritários.

## Critérios para avançar
Cada fase só avança quando o ciclo principal estiver funcional e testado. Não começar por loja, passe, dezenas de armas ou mapa enorme antes de ter uma partida pequena divertida e estável.

## Riscos principais
- Escopo excessivo para uma equipe pequena.
- Multiplayer e infraestrutura podem elevar muito o custo.
- Otimização tardia pode comprometer PCs modestos.
- Assets genéricos podem gerar problemas de licença; usar apenas conteúdo próprio ou com licença verificada.
