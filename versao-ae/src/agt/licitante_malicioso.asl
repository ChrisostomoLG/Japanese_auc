/*
   Versão AE — LICITANTE MALICIOSO (teste de robustez)

   Este agente tenta TRAPACEAR: desiste e, logo em seguida, tenta voltar
   chamando permanecer(). Na Versão A nada impediria isso (bastaria
   reenviar a mensagem 'permanecer'); na Versão AE o ARTEFATO recusa a
   operação (failed), porque a desistência é irrevogável por construção.

   O resultado esperado nos logs é a mensagem de BLOQUEADO e o leilão
   prosseguindo normalmente entre os licitantes honestos.
*/

perfil(malicioso).

!participar.

+!participar
   <- !focarQuadro;
      entrar;
      .my_name(Me);
      .print(Me, " inscrito (e mal-intencionado).").

+!focarQuadro
   <- lookupArtifact("quadroLeilao", QID);
      focus(QID).
-!focarQuadro
   <- .wait(200);
      !focarQuadro.

// na primeira mudança de preço: desiste e tenta trapacear
+precoAtual(_)
   : not jaTentou & estado("executando")
   <- +jaTentou;
      .my_name(Me);
      .print(Me, ": vou DESISTIR e depois tentar voltar (trapaça).");
      desistir;
      .wait(300);
      !tentarVoltar.

+precoAtual(_) <- true.   // ignora demais mudanças

+!tentarVoltar
   <- .my_name(Me);
      .print(Me, ": chamando permanecer() APOS ter desistido...");
      permanecer;
      .print(Me, ": (NAO DEVERIA ACONTECER) consegui voltar ao leilao!").
-!tentarVoltar
   <- .my_name(Me);
      .print(Me, ": BLOQUEADO pelo ambiente — desistencia e irrevogavel. [OK]").

+venceu(Nome, Preco) : .my_name(Me) & .term2string(Me, Nome)
   <- .print(">>> ", Me, " (malicioso) venci?! ", Preco).
+venceu(_, _)   <- true.
+semVencedor(_) <- true.

{ include("$jacamoJar/templates/common-cartago.asl") }
