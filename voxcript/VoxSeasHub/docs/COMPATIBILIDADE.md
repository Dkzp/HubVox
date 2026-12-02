# Capacidades e compatibilidade

O companion avalia capacidades disponíveis. Os nomes dos executores não determinam o comportamento.

| Capacidade | Implementação | Alternativa |
|---|---|---|
| Interface do cliente | ScreenGui em PlayerGui | Falha de inicialização com diagnóstico se o cliente ou PlayerGui estiver indisponível |
| Toque e teclado | UserInputService | Modo exclusivamente tátil inicia minimizado |
| Safe area | ScreenInsets aplicado dentro de pcall | Padrão do ScreenGui quando a propriedade estiver indisponível |
| Animação | TweenService, quando disponível, com chave de preferência | Mudança de página imediata |
| Arquivo local | readfile e writefile presentes como funções, chamadas protegidas | Memória durante a sessão |
| JSON | JSONEncode e JSONDecode de HttpService | Memória durante a sessão quando o serviço estiver indisponível |
| Estado do personagem | Leitura do Humanoid local | Campo indisponível quando não existir personagem |
| Nível, energia e atributos | Contrato opcional readProfile da experiência | Registros e planejamento manuais |
| Conteúdo do catálogo | Tabelas incluídas na distribuição | Consulta offline depois do carregamento inicial |

## Plataformas solicitadas

| Ambiente | Estado verificado |
|---|---|
| Xeno | Arquitetura preparada para capacidades opcionais. Execução real pendente. |
| Delta Executor | Arquitetura preparada para capacidades opcionais. Execução real pendente. |
| Arceus X | Arquitetura preparada para capacidades opcionais. Execução real pendente. |
| Roblox Studio | Modelo modular e pontos de entrada exercitados em simulação. Importação, renderização e Play reais pendentes. |
| Windows | CLI oficial de Luau executada. Interface do cliente não foi medida em execução real. |
| Android / iOS | Toque, menu recolhível e geometria simulados. Dispositivos físicos e teclado virtual pendentes. |
| Luarmor | Artefato independente gerado. Upload, transformação e loader publicado pendentes. |

Os testes exercitam conjuntos de capacidades com e sem armazenamento e animação. Nenhum desses conjuntos representa uma certificação de um executor específico.

## Armazenamento

Os arquivos **vox_seas_companion_a.json** e **vox_seas_companion_b.json** são gravados na área que a API de arquivos do ambiente disponibiliza. Cada gravação usa a próxima geração, alterna os slots e confere os bytes lidos de volta. A carga escolhe a geração válida mais recente. O esquema aceita apenas campos conhecidos e limita nomes, contagens e listas.

Configurações, favoritos, checklist, distribuição A/B, objetivos, nível manual, XP anotada, inventário manual, vitórias e viagens são persistidos. Um conjunto de arquivos ilegíveis ou com esquema incompatível preserva os bytes anteriores e usa a memória da sessão. Como readfile não tem contrato padronizado de erros, uma falha de leitura sem retorno de conteúdo é indistinguível de arquivo inexistente no adaptador mínimo.

A raiz da interface impede duas instâncias simultâneas no mesmo PlayerGui. Processos Roblox diferentes que compartilhem a mesma pasta de arquivos devem ser usados separadamente para esse diário. O armazenamento local não fornece bloqueio entre processos.

## Privacidade

O payload mantém apenas configurações e anotações do companion. O diário é compartilhado entre sessões desse diretório de execução, sem chave por conta Roblox. Os textos digitados em objetivos são gravados localmente quando há suporte a arquivos. O projeto não envia esses textos para um servidor.
