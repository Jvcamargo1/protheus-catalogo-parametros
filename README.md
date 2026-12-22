# Catálogo de Parâmetros Customizados

Rotina AdvPL (MVC) para documentar os parâmetros customizados do TOTVS Protheus.

A descrição padrão do `SX6` costuma ser curta. O catálogo guarda, em uma tabela própria (`SZP`), a área, as rotinas que usam o parâmetro e uma descrição detalhada. Na tela, essas informações aparecem ao lado da descrição e do **conteúdo atual** do `SX6`.

O catálogo **não altera parâmetros**: o conteúdo é somente leitura e continua sendo mantido pelo Configurador.

## Fontes

| Fonte | O que faz |
|---|---|
| `SACFGA01.PRW` | A rotina do catálogo |
| `SACFGSZP.PRW` | Opcional, de uso único: força a criação física da tabela `SZP` |

## Instalação

Faça primeiro em ambiente de testes. A alteração de dicionário pelo Configurador pode exigir acesso exclusivo.

### 1. Tabela

`SZP`, "Catálogo de Parâmetros", compartilhada, chave única `ZP_FILIAL+ZP_PARAM`.

Se o alias `SZP` já estiver em uso no seu ambiente, escolha outro e substitua `SZP` e `ZP_` no fonte.

### 2. Campos

| Campo | Tipo | Tam. | Título | Obrigatório | Browse | Observação |
|---|---|---|---|---|---|---|
| `ZP_FILIAL` | C | tamanho da filial | Filial | Não | Não | |
| `ZP_PARAM` | C | 10 | Parâmetro | Sim | Sim | Picture `@!` |
| `ZP_TIPO` | C | 1 | Tipo | Sim | Sim | Opções `1=Lista de usuários;2=Lógico;3=Texto`, inicializador `"1"` |
| `ZP_DELIM` | C | 1 | Delimitador | Não | Sim | `/`, `;` ou em branco |
| `ZP_AREA` | C | 20 | Área | Não | Sim | |
| `ZP_ROTINA` | C | 100 | Rotinas | Não | Não | |
| `ZP_DESCDT` | M | 10 | Descr. Detalhada | Não | Não | |
| `ZP_USRALT` | C | 30 | Alterado por | Não | Não | Somente visualização |

### 3. Índice

Ordem 1: `ZP_FILIAL+ZP_PARAM`.

### 4. Compilação e menu

Compile os fontes e inclua `U_SACFGA01` no menu, liberando apenas para quem administra o sistema.

## Uso

Ao incluir, digite o nome de um parâmetro que já exista no `SX6`. A descrição padrão e o conteúdo atual são carregados automaticamente.

## Limitações

- Não há exclusão de registros.
- `ZP_USRALT` guarda apenas o último usuário que alterou. Não é trilha de auditoria.
- A rotina lê o `SX6` diretamente, na função `LeSX6`. Se o seu ambiente ou a sua análise de código não permitirem acesso direto ao dicionário, ajuste só essa função.
- O conteúdo exibido é o da filial corrente ou, se não houver, o compartilhado.

## Ambiente

Release testada: [PREENCHER]

## Encoding

Os fontes estão em CP-1252. Baixe o arquivo em vez de copiar o texto da tela, para não quebrar os acentos.

## Licença

MIT. Veja o arquivo `LICENSE`.
