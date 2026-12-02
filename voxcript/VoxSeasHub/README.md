# Vox Seas Ultimate Companion Hub

Companion informativo em Luau, versão **2.0.0**, com interface em português brasileiro e inglês. O programa combina pesquisa, fichas de referência e ferramentas manuais de planejamento. O banco local contém **195 entradas** com fontes e data de consulta.

## Arquivos para usar

- **dist/VoxSeasHub.lua** contém o payload único preparado para upload no Luarmor. A inicialização desse arquivo independe de `script` e de caminhos locais.
- **dist/VoxSeasHub.rbxmx** contém o projeto modular importável no Studio.
- **dist/VoxSeasHub.client.luau** contém a edição consolidada para instalação como LocalScript.
- **dist/manifest.json** registra a versão e os hashes SHA-256 dos três produtos.
- **src** contém os módulos editáveis. **tests** e **tools** contêm a suíte e os construtores reproduzíveis.

A publicação no Luarmor depende de um projeto na conta do responsável. O ID real será gerado pelo serviço. [Passos de publicação e atualização](docs/LUARMOR.md)

## Interface e uso

A janela tem tema azul-marinho, acentos ciano, azul ou violeta, cartões com bordas discretas, pictogramas desenhados com elementos nativos e transições curtas. As abas anteriores permanecem disponíveis. A biblioteca reúne o conteúdo ampliado.

A pesquisa fixa no cabeçalho procura nomes, movimentos, descrições e regiões. Atualiza após 120 ms sem digitação, ignora caixa e normaliza acentos portugueses. Palavras múltiplas precisam aparecer na ficha. Ao começar uma pesquisa em outra ferramenta, o Hub abre a biblioteca com todas as categorias. Dentro de **Favoritos**, a busca permanece restrita aos favoritos.

Os filtros de categoria e raridade combinam com a pesquisa. A ordenação oferece nome crescente, decrescente e faixa publicada. Favoritos também podem aparecer em ordem de marcação. As listas apresentam até seis fichas por página.

Abra uma ficha para consultar habilidades, obtenção, requisitos, localização, estatísticas e fontes. **Não verificado** indica um campo sem informação sustentada. As fichas com divergências mostram um aviso e as fontes envolvidas. Os pictogramas identificam a categoria do conteúdo.

**Favorito** adiciona ou remove a ficha da página de favoritos. **Obtido / concluído** alimenta o checklist manual. O painel mostra os três favoritos mais recentes. Na ficha de uma ilha, os botões de conteúdo relacionado abrem missões, chefes e NPCs documentados naquela região.

## Ferramentas implementadas

| Área | Funções |
|---|---|
| Painel | Nome, versão, estado de inicialização, revisão dos dados, atalhos, favoritos recentes, vida local, sessão e módulos carregados |
| Biblioteca | Pesquisa global, filtros combinados, ordenação, paginação, fichas e links de origem |
| Frutas | 17 nomes publicados, comparação A/B, técnicas conhecidas e acesso às fichas |
| Armas e espadas | 23 entradas, raridades documentadas e movimentos conhecidos |
| Raças e estilos | Cinco raças com passivas documentadas e quatro estilos com técnicas conhecidas |
| NPCs | 14 entradas, serviços e localizações quando documentados |
| Missões | 21 missões nomeadas, faixas publicadas e regiões |
| Ilhas | 19 regiões, conteúdo relacionado, favoritos e indicação de faixas conflitantes |
| Chefes | 19 entradas de catálogo, fontes, informações conhecidas e registro manual dos três encontros da ferramenta anterior |
| Itens e acessórios | 63 entradas, incluindo materiais, acessórios e chaves |
| Sistemas e mar | Dez registros sobre embarcações, comércio, moedas e mecânicas, além do diário de atividades |
| Progressão | Nível manual, recomendações por faixa, XP anotada, objetivos, histórico e checklist do catálogo |
| Atributos | Planos A/B, orçamento manual, comparação por atributo e validação de saldo |
| Inventário | Contagens e metas manuais para a seleção de itens da ferramenta original |
| Ajustes | Idioma, cinco paletas, escala, transparência, animações, texto ampliado, contraste, notificações, modo econômico e diagnóstico |

O treino local da primeira versão permanece na aba **Combate**, identificado como simulado. Os valores desse alvo pertencem ao exercício do Hub. As ferramentas de checklist, favoritos, consulta e planejamento alteram apenas o estado local do companion.

## Controles

Arraste pelo título. **−** minimiza, e o botão flutuante restaura a janela. **×** solicita confirmação e passa a **?**, que encerra o Hub ao ser pressionado. Em telas estreitas, **☰** expande o menu. As áreas de menu e conteúdo têm rolagem própria.

Shift direito minimiza ou restaura. As teclas físicas de colchetes percorrem as abas. F6 percorre os controles visíveis, Shift esquerdo + F6 volta, e Enter ativa o selecionado. Os sliders também têm botões de cinco pontos percentuais. Em dispositivos exclusivamente táteis, o Hub começa recolhido.

**Ajustes** mostra se há persistência disponível. Quando as funções de arquivo existem, o companion grava preferências após as alterações e ao encerrar. Sem elas, os registros duram a sessão. Salve os formulários antes de sair de uma aba. [Capacidades, armazenamento e limites](docs/COMPATIBILIDADE.md)

## Instalação no Studio

Importe **dist/VoxSeasHub.rbxmx** pelo comando de importação de arquivo do Explorer e coloque a pasta **VoxSeasHub** em **StarterPlayer → StarterPlayerScripts**. Mantenha **Start**, **Main** e as subpastas juntos. Inicie **Play**.

Para instalar a edição única de Studio, crie um LocalScript em **StarterPlayerScripts** e cole **dist/VoxSeasHub.client.luau**. Use uma forma de instalação por experiência. A detecção de raiz existente evita a montagem duplicada.

## Dados autorizados da experiência

O Humanoid fornece vida e vida máxima. A experiência hospedeira pode passar a função síncrona `readProfile` em `Main.start(options)`, retornando números finitos e não negativos para `level`, `energy`, `maxEnergy`, `xp`, `nextXp`, `Strength`, `Sword`, `Gun`, `Vox Fruit` e `Endurance`. Cada nome pertence ao contrato do Hub. Campos ausentes aparecem indisponíveis.

A função deve consultar um snapshot local já autorizado, sem esperar uma resposta de rede. O programa continua oferecendo planejamento manual quando esse adaptador não é fornecido.

## Desenvolvimento

**Core** contém estado, escopos, busca, validação, persistência e compatibilidade. **UI** contém janela, controles, foco, ícones, navegação e layout. **Modules** contém as páginas e o renderizador compartilhado de fichas. **Data/Catalog.luau** preserva o catálogo anterior, **Expanded.luau** reúne as adições e **Database.luau** compõe as fichas, fontes e relações.

A interface mantém apenas a página ativa. Dropdowns criam suas opções quando abertos. A pesquisa usa texto normalizado em cache. Ao minimizar, o conteúdo ativo é desmontado e as atualizações do painel param. O modo econômico desliga FPS e animações e reduz a atualização do painel a um intervalo de cinco segundos.

Execute os comandos a partir desta pasta, com Python 3.9 ou posterior e as ferramentas oficiais de Luau.

```powershell
python tools/build.py
python tests/run.py --bin "C:\caminho\para\luau"
python tools/build.py --check --zip
```

O construtor usa a biblioteca padrão do Python. A última operação verifica cada entrada do ZIP. Para atualizar o conteúdo, edite as tabelas, registre a fonte e revise os conflitos antes de gerar a distribuição.

## Evidências e limites da entrega

Foram executadas compilação oficial de Luau e verificações em um ambiente de serviços simulados. A renderização no motor Roblox, o upload no Luarmor e a execução real em Xeno, Delta e Arceus X permanecem pendentes. O catálogo representa o conteúdo documentado nas fontes acessíveis em 2 de dezembro de 2026. Parte das fichas permanece com campos desconhecidos, e o conjunto de acessórios, recursos e missões é parcial.

- [Pesquisa e fontes](docs/PESQUISA.md)
- [Ampliação do banco e lacunas](docs/BANCO.md)
- [Relatório de testes](docs/TESTES.md)
- [Publicação no Luarmor](docs/LUARMOR.md)
- [Matriz de compatibilidade](docs/COMPATIBILIDADE.md)
- [Histórico](CHANGELOG.md)
