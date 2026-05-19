/*
   Versão AE — Agente LEILOEIRO (Jason + CArtAgO)

   Aqui o leiloeiro quase não tem regra de negócio: ele só CRIA e
   PARAMETRIZA o artefato QuadroLeilaoJapones e dá a partida. Quem marca
   o tempo, sobe o preço e apura o vencedor é o ARTEFATO. O leiloeiro
   apenas reage ao sinal venceu/semVencedor para anunciar e encerrar.

   Compare com a Versão A: lá este agente continha todo o motor do leilão.
*/

!iniciar.

+!iniciar
   :  precoInicial(PI) & incremento(I) & duracaoRodada(D)
    & produto(Prod) & qtdLicitantes(_)
   <- .print("Criando o quadro do leilao para '", Prod, "'.");
      makeArtifact("quadroLeilao", "env.QuadroLeilaoJapones",
                   [PI, I, D, Prod], QID);
      focus(QID);
      .print("Quadro criado. Janela de inscricoes (2s)...");
      .wait(2000);
      .print("Inscricoes encerradas. Dando a partida no leilao.");
      iniciarLeilao.

// sinal emitido pelo artefato quando sobra um único licitante
+venceu(Nome, Preco)
   <- .print("════════════════════════════════════════════");
      .print("LEILAO ENCERRADO. Vencedor: ", Nome, " paga R$ ", Preco);
      .print("════════════════════════════════════════════").

// sinal emitido pelo artefato quando todos desistem
+semVencedor(Preco)
   <- .print("════════════════════════════════════════════");
      .print("LEILAO ENCERRADO SEM VENCEDOR (todos desistiram em R$ ",
              Preco, ").");
      .print("════════════════════════════════════════════").

{ include("$jacamoJar/templates/common-cartago.asl") }
