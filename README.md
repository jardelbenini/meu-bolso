# Meu Bolso

Aplicativo de **controle financeiro pessoal** feito em Flutter. Permite
registrar receitas e despesas, organizá-las em categorias, acompanhar o saldo
de cada mês, visualizar gráficos e exportar um relatório em PDF.

Os dados ficam salvos **no próprio navegador**, sem servidor nem cadastro.

## Funcionalidades

**Transações (receitas e despesas)**
- Cadastro, edição, exclusão (com confirmação) e tela de detalhes.
- Validação no formulário: descrição entre 3 e 60 caracteres, valor maior
  que zero (aceita `1234,56`, `1.234,56` e `R$ 10,00`), data e categoria
  obrigatórias.
- A categoria precisa ser do mesmo tipo da transação (receita ou despesa).
  Essa regra é conferida também no serviço, não só na tela.

**Lista de transações**
- Busca por descrição, observação ou nome da categoria, sem diferenciar
  maiúsculas nem acentos ("alimentacao" encontra "Alimentação").
- Filtros por tipo, categoria e mês.
- Ordenação por data, valor ou descrição.

**Categorias**
- 11 categorias padrão criadas na primeira execução.
- Cadastro e edição com nome, tipo, ícone e cor.
- Não permite duas categorias com o mesmo nome e tipo.
- Não permite excluir uma categoria que ainda esteja em uso por alguma transação.

**Início (dashboard)**
- Saldo, total de receitas e total de despesas do mês, com navegação entre meses.
- Últimos lançamentos do mês e atalhos para lançar receita ou despesa.

**Dados de exemplo (para testar o app)**
- No Início, o menu **⋮ > Carregar dados de exemplo** insere cerca de 6 meses
  de receitas e despesas variadas: salário, freelance, aluguel, mercado,
  transporte e outras. Um dos meses tem saldo negativo, por causa de uma
  compra grande. Assim dá para ver os gráficos, os filtros e o PDF sem
  precisar digitar nada.
- **⋮ > Remover dados de exemplo** apaga só esses lançamentos. Os
  cadastrados pelo usuário continuam salvos.

**Recursos adicionais**
- **Gráficos interativos** ([fl_chart](https://pub.dev/packages/fl_chart)):
  - pizza das despesas por categoria: tocar em uma fatia mostra o valor dela;
  - barras com receitas x despesas dos últimos 6 meses.
- **Relatório em PDF** ([pdf](https://pub.dev/packages/pdf) +
  [printing](https://pub.dev/packages/printing)), gerado na tela inicial.
  Traz o resumo do mês, as despesas por categoria e a lista de lançamentos,
  e é baixado pelo navegador.

## Tecnologias

| Item | Uso |
|---|---|
| Flutter 3.44 / Dart 3.12 | Interface (Material 3), executado no **Flutter Web** |
| shared_preferences | Persistência local (localStorage do navegador) |
| intl + flutter_localizations | Datas, moeda (R$) e componentes em português |
| fl_chart | Gráficos |
| pdf + printing | Geração e download do relatório |
| flutter_test | Testes de unidade e de widgets |

## Como executar

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install)
instalado e o Google Chrome.

```bash
git clone https://github.com/jardelbenini/meu-bolso.git
cd meu-bolso
flutter pub get
flutter run -d chrome
```

Com o app aberto, use **⋮ > Carregar dados de exemplo** no Início para
preencher o app com lançamentos de teste.

Para rodar os testes:

```bash
flutter test
```

Para gerar a versão de produção (fica em `build/web`):

```bash
flutter build web
```

## Arquitetura

O código está dividido em camadas. As telas não acessam o armazenamento
direto: elas chamam os **serviços**, que aplicam as regras de negócio e
usam o `DatabaseService` para ler e gravar os dados.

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

### Estrutura de pastas

```
lib/
├── main.dart          # Tema, idioma (pt-BR) e tela inicial
├── models/            # Transacao, Categoria, TipoTransacao, ResumoMensal, FiltroTransacoes
├── services/          # Regras de negócio e acesso aos dados
├── screens/           # Telas do aplicativo
├── widgets/           # Componentes reutilizáveis (cards, gráficos, avatar, diálogos)
└── utils/             # Formatação, validação, ícones e dados dos gráficos
test/                  # Testes de unidade e de widgets
```

### Modelo de dados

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

### Armazenamento

O app roda no navegador, onde o `sqflite` não funciona. Por isso usamos o
`shared_preferences`, que na Web grava no `localStorage`. Cada coleção é
salva como uma lista JSON em uma chave própria:

| Chave | Conteúdo |
|---|---|
| `categorias` | Lista de categorias (`Categoria.toMap`) |
| `transacoes` | Lista de transações (`Transacao.toMap`), com a data em ISO 8601 |

### Tratamento de erros

- **Mensagens para o usuário:** erros de dados e de regras de negócio usam a
  `ArmazenamentoException`, que já traz uma mensagem em português (ex.: "Esta
  categoria está em uso por 2 transação(ões)"). Outros erros, que podem ter
  um texto técnico, aparecem com uma mensagem genérica (`Erros.mensagem`).
- **Ao carregar:** todas as telas mostram o erro com o botão "Tentar
  novamente" (widget `ErroCarregamento`).
- **Ao salvar ou excluir:** qualquer falha mostra um aviso vermelho e a
  tela volta ao estado normal, sem ficar travada carregando.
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

### Navegação

```mermaid
flowchart LR
    Inicio[Início] -->|Lançar / Receita / Despesa| Form[Formulário de transação]
    Inicio -->|toque em um lançamento| Det[Detalhes da transação]
    Inicio -->|ícone PDF| Pdf[[Download do relatório]]
    Inicio -->|Ver todas| Lista[Transações]
    Lista -->|toque| Det
    Lista -->|+| Form
    Det -->|Editar| Form
    Graf[Gráficos] -->|troca de mês| Graf
    Cat[Categorias] -->|+ / toque| CatForm[Formulário de categoria]
```

As quatro abas (Início, Transações, Gráficos e Categorias) ficam na barra de
navegação inferior. Ao trocar de aba, a tela é recarregada, então uma
alteração feita em uma aba já aparece nas outras. Ao excluir uma transação na
tela de detalhes, o app volta para a tela anterior com a lista atualizada.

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

## Equipe

Trabalho desenvolvido em dupla. A divisão pode ser conferida no histórico de
commits (`git log`).

| Integrante | Responsabilidades |
|---|---|
| Jardel | Estrutura do projeto e modelos, serviço de transações, formulário e detalhes de transação, dashboard e widgets, relatório em PDF |
| Alexson | Armazenamento local e serviço de categorias, telas de categorias, lista com busca e filtros, gráficos, documentação, tratamento de erros |
