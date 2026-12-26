# Documento de Design — Lendas da Respiração

## Conceito
Action RPG 3D original em terceira pessoa, com combate de espada baseado em leitura de movimentos, precisão, esquiva, parry e técnicas de respiração. O mundo é uma fantasia sombria inspirada em folclore e arquitetura japonesa, mas possui mitologia, personagens e criaturas próprios.

## Fantasia do jogador
Ser um espadachim iniciado da Ordem do Véu, capaz de canalizar padrões respiratórios em técnicas elementais para enfrentar criaturas chamadas Ocos.

## Pilares
1. Combate responsivo: comandos claros, recuperação controlada, hitstop e janelas de contra-ataque.
2. Precisão: ataques comuns enfraquecem; a finalização exige expor e atingir o ponto vital do inimigo.
3. Exploração vertical: rotas alternativas, trilhas, telhados, cavernas e atalhos.
4. Espetáculo legível: VFX intensos sem esconder animações ou telegráficos.
5. Escalabilidade: começar leve no PC e preparar qualidade escalável para Android.

## Sistemas
- HP, fôlego e concentração.
- Concentração Total temporária.
- Ataques leves/pesados, combos, bloqueio, parry, esquiva e ataques aéreos.
- Técnicas: Chamas Azuis, Tempestade, Sombra, Trovão Vermelho e Lua Crescente.
- Inimigos rápidos, resistentes, de alcance e regenerativos.
- Chefes com fases e padrões aprendíveis.
- Ocos só são eliminados por golpe preciso no ponto vital exposto, luz solar ou finalização especial.

## Mundo
Hub: Refúgio do Véu.
Regiões previstas: Vila do Cedro, Floresta da Névoa, Serra dos Sinos, Cidade das Lanternas e Fortaleza Suspensa.
Ciclo de dia/noite com alterações de perigo e rotas.

## Direção de arte
3D estilizado semi-realista, silhuetas claras, materiais PBR moderados, iluminação dramática e efeitos de respiração com cores próprias. Cabelo e roupas usarão spring bones inicialmente; simulação de tecido completa só após medir performance.

## Alvo técnico
Godot 4.x. Primeiro protótipo offline para Windows. Android será considerado depois de validar controles, desempenho, interface e orçamento de memória no PC.
