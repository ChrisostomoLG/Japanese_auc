# Versão AE — Leilão Japonês (Jason + CArtAgO)

A coordenação é **mediada por um artefato**. As regras do leilão deixam
de estar espalhadas pelos agentes e passam a ser **enforçadas pelo
ambiente**.

## Componentes

| Componente | Arquivo | Papel |
|---|---|---|
| Artefato `QuadroLeilaoJapones` | `src/java/env/QuadroLeilaoJapones.java` | Marca o tempo das rodadas, sobe o preço, controla ativos/desistentes e apura o vencedor. |
| `leiloeiro` | `src/agt/leiloeiro.asl` | Apenas **cria e parametriza** o artefato e dá a partida; reage ao sinal `venceu`/`semVencedor`. |
| `licitante1..3` | `src/agt/licitante.asl` | Faz `focus` no artefato e **reage** à propriedade observável `precoAtual`. |
| `malicioso` | `src/agt/licitante_malicioso.asl` | Tenta voltar após desistir (teste de robustez). |

### Interface do artefato

- **Propriedades observáveis:** `precoAtual`, `qtdLicitantesAtivos`,
  `estado` (`aguardando`/`executando`/`encerrado`), `rodada`.
- **Operações dos licitantes:** `entrar()`, `permanecer()`, `desistir()`.
- **Operação do leiloeiro:** `iniciarLeilao()`.
- **Operação interna:** `controlaLeilao()` (motor de tempo/rodadas).
- **Sinais:** `venceu(Nome, Preco)`, `semVencedor(Preco)`.

Integridade garantida pelo ambiente: depois de `desistir()`, qualquer
`permanecer()` do mesmo agente é recusado (`failed`) — a desistência é
**irrevogável por construção**, não por boa-fé do agente.

### Parâmetros e preços de reserva

Definidos no `leilao.jcm` como crenças iniciais. O `precoReserva` é
crença **privada** de cada licitante (o leiloeiro e os demais agentes
não a conhecem): `licitante1=130`, `licitante2=160`, `licitante3=200`.

## Como rodar

Pré-requisito: JDK 11+ (testado com JDK 22). O wrapper baixa Gradle 8.13
e o JaCaMo 1.3.0 automaticamente.

```powershell
# cenário padrão (3 licitantes honestos)
.\gradlew.bat run

# cenário de robustez (2 honestos + 1 malicioso)
.\gradlew.bat runMalicioso
```

Com o CLI do JaCaMo instalado (forma do enunciado):

```bash
jacamo leilao.jcm
```

Para capturar o log e encerrar o processo automaticamente ao fim do
leilão, use o script da raiz:

```powershell
..\run-captura.ps1 -Dir versao-ae -Task run          -Log versao-ae\run-ae.log
..\run-captura.ps1 -Dir versao-ae -Task runMalicioso -Log versao-ae\run-malicioso.log
```

Logs das execuções: `run-ae.log` e `run-malicioso.log`.
