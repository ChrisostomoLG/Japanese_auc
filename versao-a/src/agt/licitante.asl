/*
   Versão A — Agente LICITANTE (Jason puro)

   Cada licitante decide SOZINHO se permanece ou desiste. O preço de
   reserva é PRIVADO: é calculado a partir do próprio nome e nunca é
   colocado em mensagem nem impresso em log.

   Regra de decisão (perfil 'normal'): permanece enquanto o preço
   anunciado for <= preço de reserva; caso contrário desiste.
   Desistência é IRREVOGÁVEL (crença 'fora' trava novas respostas).

   Perfil 'cauteloso' (variante para o relatório): desiste assim que o
   preço alcança a reserva — não topa pagar exatamente o seu teto.
*/

perfil(normal).          // troque para perfil(cauteloso) p/ a variante

!viver.

+!viver
   <- !definir_reserva;
      .my_name(Me);
      .print(Me, " entrou no leilao (reserva privada definida).");
      .send(leiloeiro, tell, sou_licitante).

// preço de reserva PRIVADO, derivado do nome — cada agente só conhece o seu
+!definir_reserva : .my_name(licitante1) <- +precoReserva(130).
+!definir_reserva : .my_name(licitante2) <- +precoReserva(160).
+!definir_reserva : .my_name(licitante3) <- +precoReserva(200).
+!definir_reserva                        <- +precoReserva(150).

// ----------------- decisão a cada anúncio de preço -------------------

// perfil normal: permanece se o preço cabe na reserva
+preco(R, P)[source(leiloeiro)]
   : not fora & perfil(normal) & precoReserva(Res) & P <= Res
   <- .my_name(Me);
      .print(Me, ": PERMANECO na rodada ", R, " (preco R$ ", P, ")");
      .send(leiloeiro, tell, permanecer(R)).

+preco(R, P)[source(leiloeiro)]
   : not fora & perfil(normal) & precoReserva(Res) & P > Res
   <- .my_name(Me);
      .print(Me, ": DESISTO na rodada ", R, " (preco R$ ", P, " acima da minha reserva)");
      .send(leiloeiro, tell, desistir(R));
      +fora.

// perfil cauteloso: sai já quando o preço alcança a reserva
+preco(R, P)[source(leiloeiro)]
   : not fora & perfil(cauteloso) & precoReserva(Res) & P < Res
   <- .my_name(Me);
      .print(Me, " (cauteloso): PERMANECO na rodada ", R, " (preco R$ ", P, ")");
      .send(leiloeiro, tell, permanecer(R)).

+preco(R, P)[source(leiloeiro)]
   : not fora & perfil(cauteloso) & precoReserva(Res) & P >= Res
   <- .my_name(Me);
      .print(Me, " (cauteloso): DESISTO na rodada ", R, " (preco R$ ", P, ")");
      .send(leiloeiro, tell, desistir(R));
      +fora.

// já desistiu antes: ignora qualquer anúncio (desistência irrevogável)
+preco(_, _)[source(leiloeiro)] : fora <- true.

// ---------------------------- resultado ------------------------------
+venceu(P)[source(leiloeiro)]
   <- .my_name(Me);
      .print(">>> ", Me, " VENCI o leilao pagando R$ ", P, " <<<").
