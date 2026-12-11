# Meu Bolso

Aplicativo de **controle financeiro pessoal** feito em Flutter e Dart. Com ele,
a pessoa registra receitas e despesas, organiza tudo em categorias, acompanha o
saldo de cada mês, analisa os gastos em gráficos e exporta um relatório em PDF.

**Vídeo de apresentação:** <https://youtu.be/7BlUMiIpmAM>

## Problema, público-alvo e objetivo

**Problema:** muita gente não sabe para onde vai o próprio dinheiro. Os gastos
pequenos do dia a dia (mercado, delivery, transporte) se acumulam sem ser
percebidos, e no fim do mês fica difícil saber se sobrou ou faltou, e por quê.
Planilhas resolvem, mas são trabalhosas de manter pelo celular.

**Público-alvo:** pessoas que querem organizar as finanças pessoais de forma
simples, como estudantes, jovens no primeiro emprego e quem está começando a
controlar o orçamento. Não exige conhecimento de finanças, cadastro nem
conexão com servidor.

**Objetivo:** permitir registrar cada entrada e saída em poucos toques e
mostrar com clareza:
- o **saldo do mês**;
- **em quais categorias** o dinheiro está sendo gasto;
- **como o mês atual se compara** aos anteriores.

Assim, a pessoa consegue tomar decisões e cortar gastos.

## Integrantes

| Integrante | GitHub | Responsabilidades |
|---|---|---|
| Jardel Benini | [@jardelbenini](https://github.com/jardelbenini) | Estrutura do projeto e modelos, serviço de transações, formulário e detalhes de transação, dashboard e widgets, relatório em PDF, dados de exemplo |
| Alexson da Silveira Reinke | [@alexsonifrs](https://github.com/alexsonifrs) | Armazenamento local e serviço de categorias, telas de categorias, lista com busca e filtros, gráficos, documentação, tratamento de erros |

A divisão do trabalho pode ser conferida no histórico de commits (`git log`).

## Telas

| Início (dashboard) | Transações | Busca e filtros |
|:---:|:---:|:---:|
| ![Tela inicial](docs/imagens/tela-inicial.png) | ![Transações](docs/imagens/transacoes.png) | ![Busca](docs/imagens/busca-filtros.png) |

| Detalhes | Formulário (edição) | Validação do formulário |
|:---:|:---:|:---:|
| ![Detalhes](docs/imagens/detalhes.png) | ![Formulário](docs/imagens/formulario.png) | ![Validação](docs/imagens/formulario-validacao.png) |

| Gráfico de pizza | Gráfico de barras | Mês com saldo negativo |
|:---:|:---:|:---:|
| ![Gráficos](docs/imagens/graficos.png) | ![Barras](docs/imagens/graficos-barras.png) | ![Saldo negativo](docs/imagens/saldo-negativo.png) |

| Categorias | Nova categoria | Erro: categoria em uso |
|:---:|:---:|:---:|
| ![Categorias](docs/imagens/categorias.png) | ![Formulário de categoria](docs/imagens/categoria-formulario.png) | ![Erro](docs/imagens/erro-categoria-em-uso.png) |

Os prints foram tirados no Chrome, em largura de celular (390 × 844).

## Funcionalidades

**Transações (receitas e despesas)**
- Cadastro, consulta (tela de detalhes), edição e exclusão com confirmação:
  é o CRUD completo da Alternativa A.
- Validação no formulário:
  - descrição entre 3 e 60 caracteres;
  - valor maior que zero (aceita `1234,56`, `1.234,56` e `R$ 10,00`);
  - data e categoria obrigatórias.
- A categoria precisa ser do mesmo tipo da transação (receita ou despesa).
  Essa regra é conferida também no serviço, não só na tela.

**Lista de transações**
- Busca por descrição, observação ou nome da categoria, sem diferenciar
  maiúsculas nem acentos ("alimentacao" encontra "Alimentação").
- Filtros por tipo, categoria e mês.
- Ordenação por data, valor ou descrição.
- Contagem de resultados e saldo da lista filtrada.

**Categorias**
- 11 categorias padrão criadas na primeira execução.
- CRUD de categorias com nome, tipo, ícone e cor.
- Não permite duas categorias com o mesmo nome e tipo.
- Não permite excluir uma categoria que ainda esteja em uso por alguma transação.

**Início (dashboard)**
- Saldo, total de receitas e total de despesas do mês, com navegação entre
  meses. O cartão do saldo fica vermelho quando o saldo do mês é negativo.
- Últimos lançamentos do mês e atalhos para lançar receita ou despesa.

**Dados de exemplo (para testar o app)**
- No Início, o menu **⋮ > Carregar dados de exemplo** insere cerca de 6 meses
  de receitas e despesas variadas: salário, freelance, aluguel, mercado,
  transporte e outras.
- Outubro fica com saldo negativo, por causa de uma compra grande. Assim dá
  para ver os gráficos, os filtros e o PDF sem precisar digitar nada.
- **⋮ > Remover dados de exemplo** apaga só esses lançamentos. Os
  cadastrados pelo usuário continuam salvos.

**Mensagens ao usuário**
- Indicador de carregamento em todas as telas.
- Confirmação antes de excluir.
- Aviso de sucesso ao salvar ou excluir.
- Avisos de erro em vermelho, com a explicação do problema.

## Recursos adicionais

O projeto tem dois recursos que não foram trabalhados em aula.

### 1. Gráficos interativos

**Finalidade:** responder rápido às perguntas "onde estou gastando mais?" e
"este mês está melhor ou pior que os anteriores?", que são difíceis de
enxergar numa lista de lançamentos.

**Funcionamento** (aba **Gráficos**, widgets `GraficoPizzaCategorias` e
`GraficoBarrasMensal`):
- **Pizza (rosca) das despesas por categoria do mês escolhido.** Tocar em
  uma fatia, ou no item da legenda, destaca a categoria e mostra o valor dela
  no centro. A legenda traz valor e percentual. Quando há mais de 6
  categorias, as menores são somadas em "Demais", para o gráfico continuar
  legível.
- **Barras de receitas x despesas dos últimos 6 meses.** Tocar, ou passar o
  mouse, em uma barra mostra o valor exato.
- Os dados de cada gráfico são calculados em `lib/utils/dados_graficos.dart`,
  separados dos widgets, e testados em `test/dados_graficos_test.dart`.

**Referências:**
- Pacote fl_chart: <https://pub.dev/packages/fl_chart>
- Documentação do PieChart: <https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/pie_chart.md>
- Documentação do BarChart: <https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/bar_chart.md>

### 2. Exportação de relatório em PDF

**Finalidade:** guardar ou compartilhar o fechamento do mês, por exemplo
para conferir com o extrato do banco ou mostrar a alguém da família.

**Funcionamento:** no **Início**, o ícone de PDF gera o relatório do mês
exibido (`RelatorioPdfService`). O relatório traz:
- cabeçalho com o mês;
- quadros com receitas, despesas e saldo;
- tabela de despesas por categoria com o percentual de cada uma;
- tabela de todos os lançamentos, com despesas em vermelho;
- rodapé com a data em que foi gerado e o número da página. Quando há muitos
  lançamentos, o relatório quebra em várias páginas.

O documento é montado com o pacote `pdf` e entregue pelo `printing`. No
navegador, o arquivo é baixado como `meu-bolso-AAAA-MM.pdf`.

![Relatório em PDF](docs/imagens/relatorio-pdf.png)

**Referências:**
- Pacote pdf: <https://pub.dev/packages/pdf>
- Pacote printing: <https://pub.dev/packages/printing>
- Exemplos e uso de fontes: <https://github.com/DavBfr/dart_pdf/wiki>

## Tecnologias e pacotes

| Item | Versão | Uso |
|---|---|---|
| Flutter | 3.44.9 (stable) | Interface com Material 3 |
| Dart | 3.12.2 | Linguagem, com null safety |
| shared_preferences | 2.5.6 | Persistência local (localStorage do navegador) |
| intl + flutter_localizations | 0.20.2 | Datas, moeda (R$) e componentes em português |
| fl_chart | 1.3.2 | Gráficos interativos |
| pdf | 3.13.1 | Montagem do relatório em PDF |
| printing | 5.15.1 | Download/compartilhamento do PDF |
| flutter_test + flutter_lints | (SDK) | Testes automatizados e análise de código |

## Plataforma e execução

- **Plataforma:** Flutter Web, testado no Google Chrome.
- **Largura de celular:** o app foi pensado e testado em largura de celular
  (360 a 390 px). Para ver assim no Chrome, aperte **F12** e depois
  **Ctrl+Shift+M** (modo dispositivo) e escolha um aparelho, por exemplo
  "Pixel 7".
- **Versão do Flutter:** 3.44.9 (canal stable), com Dart 3.12.2.

**Pré-requisitos:** [Flutter SDK](https://docs.flutter.dev/get-started/install)
3.44 ou mais recente, e o Google Chrome.

```bash
git clone https://github.com/jardelbenini/meu-bolso.git
cd meu-bolso
flutter pub get
flutter run -d chrome
```

Com o app aberto, use **⋮ > Carregar dados de exemplo** no Início para
preencher o app com lançamentos de teste.

**Credenciais:** não são necessárias. O app não usa login nem serviços
externos.

Outros comandos:

```bash
flutter test        # roda os 52 testes automatizados
flutter build web   # gera a versão de produção em build/web
```

> Se depois de atualizar as dependências o PDF mostrar "Não foi possível
> gerar o relatório", rode `flutter clean` e depois `flutter pub get`. Um cache
> de build antigo pode deixar de registrar o plugin `printing` na Web.

## Acesso a dados: Alternativa A (persistência local)

O projeto segue a **Alternativa A**, com CRUD completo de **transações** e de
**categorias**.

O app roda no navegador, onde o `sqflite` não funciona. Por isso usamos o
`shared_preferences`, que na Web grava no `localStorage`. Os dados
**continuam salvos depois de fechar e reabrir o app**: basta recarregar a
página ou fechar e abrir a aba.

Cada coleção é salva como uma lista JSON em uma chave própria:

| Chave | Conteúdo |
|---|---|
| `categorias` | Lista de categorias (`Categoria.toMap`) |
| `transacoes` | Lista de transações (`Transacao.toMap`), com a data em ISO 8601 |

O acesso aos dados fica separado dos widgets:
- o `DatabaseService` é o único que conhece o `shared_preferences`;
- o `CategoriaService` e o `TransacaoService` aplicam as regras de negócio;
- as telas só chamam os serviços.

## Estrutura do projeto

```
lib/
├── main.dart          # Tema, idioma (pt-BR), tratador global de erros e tela inicial
├── models/            # Transacao, Categoria, TipoTransacao, ResumoMensal, FiltroTransacoes
├── services/          # Acesso aos dados, regras de negócio, PDF, recuperação e dados de exemplo
├── screens/           # Telas do aplicativo
├── widgets/           # Componentes reutilizáveis (cards, gráficos, avatar, diálogos, erros)
└── utils/             # Formatação, validação, ícones, erros e dados dos gráficos
test/                  # Testes de unidade e de widgets
docs/                  # Diagrama de fluxo e prints das telas
```

O código está dividido em camadas:

```mermaid
flowchart TD
    subgraph UI["Telas e widgets (lib/screens, lib/widgets)"]
        P[PrincipalScreen<br/>abas] --> I[InicioScreen]
        P --> T[TransacoesScreen]
        P --> G[GraficosScreen]
        P --> C[CategoriasScreen]
    end

    subgraph Servicos["Serviços (lib/services)"]
        TS[TransacaoService]
        CS[CategoriaService]
        RS[RelatorioPdfService]
        DB[DatabaseService]
    end

    I --> TS & CS & RS
    T --> TS & CS
    G --> TS & CS
    C --> CS
    TS --> CS
    TS --> DB
    CS --> DB
    DB --> SP[(shared_preferences<br/>localStorage)]
    RS --> PDF[[Arquivo PDF]]
```

## Fluxo de telas

![Fluxo de telas](docs/fluxo-telas.png)

- As quatro abas (Início, Transações, Gráficos e Categorias) ficam na barra
  de navegação inferior.
- A tela de detalhes recebe só o **id** da transação e busca os dados
  atualizados no serviço.
- Ao salvar ou excluir, a tela devolve `true` para a anterior, que recarrega
  a lista.
- Ao trocar de aba, a tela é recriada. Assim, uma alteração feita em uma aba
  já aparece nas outras.

## Modelo de dados

```mermaid
classDiagram
    direction LR

    class TipoTransacao {
        <<enumeration>>
        receita
        despesa
    }

    class Categoria {
        String id
        String nome
        TipoTransacao tipo
        String icone
        int cor
    }

    class Transacao {
        String id
        String descricao
        double valor
        DateTime data
        TipoTransacao tipo
        String categoriaId
        String? observacao
        valorComSinal() double
        pertenceAoMes(ano, mes) bool
    }

    class ResumoMensal {
        int ano
        int mes
        double totalReceitas
        double totalDespesas
        Map despesasPorCategoria
        saldo() double
        calcular(transacoes, ano, mes)$ ResumoMensal
    }

    Transacao "*" --> "1" Categoria : categoriaId
    Transacao --> TipoTransacao
    Categoria --> TipoTransacao
    ResumoMensal ..> Transacao : calculado a partir de
```

## Tratamento de erros

- **Mensagens para o usuário:** erros de dados e de regras de negócio usam a
  `ArmazenamentoException`, que já traz uma mensagem em português (ex.: "Esta
  categoria está em uso por 2 transação(ões)"). Outros erros, que podem ter
  um texto técnico, aparecem com uma mensagem genérica (`Erros.mensagem`). O
  detalhe técnico vai para o console.
- **Ao carregar:** todas as telas mostram um indicador de carregamento e, se
  der erro, a mensagem com o botão "Tentar novamente" (widget
  `ErroCarregamento`).
- **Ao salvar ou excluir:** o botão fica desativado enquanto a operação
  acontece, o que impede envios duplicados. Qualquer falha mostra um aviso
  vermelho e a tela volta ao estado normal.
- **Dados corrompidos:** se o conteúdo salvo no navegador não puder ser
  lido (JSON inválido, item fora do formato ou registro sem campos
  obrigatórios), tentar de novo não resolve. Por isso a tela de erro
  oferece **"Apagar dados corrompidos"**, com confirmação. O
  `RecuperacaoService` apaga só a coleção com problema e guarda uma cópia
  em `<chave>_backup`. Se as categorias forem apagadas, as padrão são
  recriadas.
- **Erros inesperados:** `Erros.instalarTratadoresGlobais()` (chamado no
  `main`) registra no console qualquer erro não tratado e mostra o aviso
  "Ocorreu um erro inesperado". Em produção, um componente que falhar ao
  ser desenhado mostra uma mensagem no lugar da tela cinza.

## Testes

São 52 testes em `test/`:

| Arquivo | O que verifica |
|---|---|
| `categoria_service_test.dart` | CRUD de categorias, nome duplicado, exclusão de categoria em uso |
| `transacao_service_test.dart` | CRUD de transações, validações e resumo mensal |
| `filtro_transacoes_test.dart` | Busca sem acentos, filtros e ordenação |
| `dados_graficos_test.dart` | Meses do gráfico de barras e fatias da pizza |
| `relatorio_pdf_test.dart` | Geração do PDF (com e sem dados, várias páginas) |
| `dados_exemplo_test.dart` | Dados de exemplo válidos, carregar sem duplicar, remover sem apagar os do usuário, abas sem overflow |
| `tratamento_erros_test.dart` | Dados corrompidos, recuperação com backup e telas de erro |
| `categoria_form_test.dart`, `transacao_form_test.dart` | Mensagens de validação dos formulários |
| `navegacao_test.dart`, `widget_test.dart` | Abas, telas com e sem dados e ausência de overflow em largura de celular |

## Limitações conhecidas

- **Os dados ficam só no navegador usado.** Outro navegador, outro
  computador ou uma janela anônima começam vazios. Não há sincronização
  entre aparelhos.
- **Limpar os dados de navegação apaga os lançamentos.** O app não tem
  backup em nuvem nem exportação/importação dos dados; o PDF é só um
  relatório, não um backup.
- **Espaço limitado:** o `localStorage` costuma permitir cerca de 5 MB por
  site. É suficiente para milhares de lançamentos, mas não é ilimitado.
- **Uma única moeda (R$)** e um único usuário, sem login.
- **PDF na Web:** o arquivo é baixado pelo navegador. Num celular Android,
  o pacote `printing` abriria a tela de compartilhar, mas o app foi testado
  apenas na Web.
- **Fonte do PDF:** o relatório usa as fontes padrão do formato PDF
  (Helvetica). Elas aceitam acentos e "ç", mas emojis e alguns símbolos
  (como "—", "€" e aspas curvas) saem em branco no PDF. O relatório é gerado
  normalmente; só esses caracteres não aparecem.
- **Sem lançamentos recorrentes:** contas fixas, como o aluguel, precisam
  ser lançadas todo mês.
