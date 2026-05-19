/*
   Versão AE — Agente LICITANTE (Jason + CArtAgO)

   O licitante NÃO troca mensagens com o leiloeiro. Ele faz focus no
   artefato e simplesmente REAGE à propriedade observável precoAtual,
   chamando as operações permanecer()/desistir(). As regras (irrevoga-
   bilidade da desistência, fim do leilão) são garantidas pelo artefato.

   Preço de reserva PRIVADO: vem como crença inicial só deste agente.
   Decisão (perfil 'normal'): permanece enquanto precoAtual <= reserva.
*/

perfil(normal).        // troque para perfil(cauteloso) p/ a variante

!participar.

+!participar
   <- !focarQuadro;
      entrar;
      .my_name(Me);
      .print(Me, " inscrito no leilao (reserva privada).").

// procura o artefato; se ainda não existe, espera e tenta de novo
+!focarQuadro
   <- lookupArtifact("quadroLeilao", QID);
      focus(QID).
-!focarQuadro
   <- .wait(200);
      !focarQuadro.

// ----------- reação ao preço (perfil normal) ------------------------
+precoAtual(P)
   : not fora & perfil(normal) & precoReserva(R) & estado("executando") & P <= R
   <- .my_name(Me);
      .print(Me, ": PERMANECO (preco R$ ", P, ")");
      permanecer.

+precoAtual(P)
   : not fora & perfil(normal) & precoReserva(R) & estado("executando") & P > R
   <- .my_name(Me);
      .print(Me, ": DESISTO (preco R$ ", P, " acima da reserva)");
      desistir;
      +fora.

// ----------- reação ao preço (perfil cauteloso) ---------------------
+precoAtual(P)
   : not fora & perfil(cauteloso) & precoReserva(R) & estado("executando") & P < R
   <- .my_name(Me);
      .print(Me, " (cauteloso): PERMANECO (preco R$ ", P, ")");
      permanecer.

+precoAtual(P)
   : not fora & perfil(cauteloso) & precoReserva(R) & estado("executando") & P >= R
   <- .my_name(Me);
      .print(Me, " (cauteloso): DESISTO (preco R$ ", P, ")");
      desistir;
      +fora.

// já saiu: ignora novas mudanças de preço (desistência irrevogável)
+precoAtual(_) : fora <- true.

// ----------------------------- resultado ----------------------------
+venceu(Nome, Preco) : .my_name(Me) & .term2string(Me, Nome)
   <- .print(">>> ", Me, " VENCI o leilao pagando R$ ", Preco, " <<<").
+venceu(_, _)   <- true.
+semVencedor(_) <- true.

{ include("$jacamoJar/templates/common-cartago.asl") }
