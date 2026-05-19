# Leilão Japonês — Sistema Multiagente (Versão A e Versão AE)

Trabalho prático de **Sistemas Multiagentes** (PósAutomação, UFSC —
Prof. Jomi F. Hübner). Implementa um Leilão Japonês em duas versões e
um relatório comparativo.

```
.
├── versao-a/                 # APENAS agentes Jason (mensagens KQML)
│   ├── leilao.mas2j          # config Jason canônica (CLI 'jason')
│   ├── leilao.jcm            # mesmo MAS, sem artefato (p/ rodar via JaCaMo)
│   ├── src/agt/leiloeiro.asl
│   ├── src/agt/licitante.asl
│   └── run-a.log             # traço da execução verificada
├── versao-ae/                # Jason + CArtAgO (artefato media o leilão)
│   ├── leilao.jcm
│   ├── leilao-malicioso.jcm  # cenário de robustez
│   ├── src/agt/{leiloeiro,licitante,licitante_malicioso}.asl
│   ├── src/java/env/QuadroLeilaoJapones.java
│   ├── run-ae.log
│   └── run-malicioso.log
├── relatorio/
│   ├── relatorio.md          # relatório comparativo completo
│   └── relatorio.html        # idem; abrir no navegador → Ctrl+P → PDF
├── run-captura.ps1           # roda uma versão e captura o log
└── CLAUDE.md
```

## Status dos entregáveis (todos verificados nesta máquina)

- [x] **Versão A** roda de ponta a ponta com 3 licitantes e produz
      vencedor — `licitante3` paga R$ 180 (5 rodadas). Ver `versao-a/run-a.log`.
- [x] **Versão AE** roda o mesmo cenário com resultado **idêntico**.
      Ver `versao-ae/run-ae.log`.
- [x] **Teste do licitante malicioso** — o ambiente bloqueia o retorno
      após desistir; leilão termina normalmente. Ver `versao-ae/run-malicioso.log`.
- [x] **Relatório** comparativo em `relatorio/relatorio.md` (+ `.html`
      pronto para gerar o PDF).
- [x] **README por versão** em `versao-a/README.md` e `versao-ae/README.md`.

## Como rodar (resumo)

Pré-requisito: JDK 11+ (testado com JDK 22). O Gradle wrapper baixa
Gradle 8.13 e o JaCaMo 1.3.0 automaticamente; é preciso acesso à internet
na primeira execução.

```powershell
# Versão A
.\run-captura.ps1 -Dir versao-a  -Task run          -Log versao-a\run-a.log
# Versão AE — cenário padrão
.\run-captura.ps1 -Dir versao-ae -Task run          -Log versao-ae\run-ae.log
# Versão AE — robustez (licitante malicioso)
.\run-captura.ps1 -Dir versao-ae -Task runMalicioso -Log versao-ae\run-malicioso.log
```

Ou diretamente: `cd versao-a; .\gradlew.bat run` (idem `versao-ae`).
Com os CLIs oficiais: `jason versao-a/leilao.mas2j` /
`jacamo versao-ae/leilao.jcm`.

> O `run-captura.ps1` existe porque, sob o lançador do JaCaMo, o
> `.stop_mas` não está disponível; o script encerra o processo assim que
> o log indica o fim do leilão. É detalhe de tooling, não do MAS.

## Para o documento final

Veja o **Apêndice B do `relatorio/relatorio.md`** (Guia de capturas de
tela): lista as 10 telas a fotografar (logs das 3 corridas, código
lado a lado, a guarda `failed()` do artefato, Mind Inspector,
CArtAgO Http Server, `BUILD SUCCESSFUL`, tabelas comparativas).
