/*
   Versão A — Agente LEILOEIRO (Jason puro)

   O leiloeiro é o ÚNICO guardião das regras do Leilão Japonês:
   marca o tempo das rodadas (.wait), guarda quem está dentro, sobe o
   preço e arbitra o vencedor. Toda coordenação é por mensagem KQML.

   Protocolo escolhido:
     - silêncio na rodada == desistência (além disso o licitante pode
       enviar 'desistir' explícito, usado só para deixar o traço legível);
     - quem envia 'permanecer(R)' dentro da janela continua na próxima.
*/

// ---------- parâmetros do leilão (configuração do leiloeiro) ----------
precoInicial(100).
incremento(20).
duracaoRodada(2000).     // ms de janela por rodada
janelaInscricao(1500).   // ms de espera por inscrições
produto("bicicleta de corrida usada").

!iniciar.

+!iniciar
   <- ?produto(Prod); ?janelaInscricao(W);
      .print("Leiloeiro iniciando. Produto em leilão: ", Prod);
      .print("Aguardando inscrições dos licitantes (", W, " ms)...");
      .wait(W);
      .findall(Ag, sou_licitante[source(Ag)], L);
      .length(L, N);
      !comecar(L, N).

+!comecar(_, 0)
   <- .print("Nenhum licitante inscrito. Leilão cancelado.").
+!comecar(L, N)
   <- ?precoInicial(PI);
      .print(N, " licitantes inscritos: ", L);
      +ativos(L);
      +precoAtual(PI);
      !rodada(1).

// ---------------------------- uma rodada -----------------------------
+!rodada(R)
   :  ativos(L) & .length(L, N) & N >= 1
    & precoAtual(P) & duracaoRodada(D)
   <- .print("──── Rodada ", R, " | preço: R$ ", P, " | em jogo (", N, "): ", L);
      .abolish(permanecer(_)[source(_)]);
      .abolish(desistir(_)[source(_)]);
      !anunciar(L, R, P);
      .wait(D);                                  // janela da rodada
      .findall(Ag,  (permanecer(R)[source(Ag)]  & .member(Ag, L)), Continuam);
      .findall(Dg,  (desistir(R)[source(Dg)]    & .member(Dg, L)), Desistentes);
      .print("Rodada ", R, ": permaneceram ", Continuam,
             " | desistiram (ou em silêncio) ", Desistentes);
      !apurar(R, P, Continuam).

+!anunciar([], _, _).
+!anunciar([Ag|Resto], R, P)
   <- .send(Ag, tell, preco(R, P));
      !anunciar(Resto, R, P).

// ----------------------- apuração do resultado -----------------------

// exatamente um licitante restante => vencedor paga o preço corrente
+!apurar(R, P, [Vencedor])
   <- .print("════════════════════════════════════════════");
      .print("LEILAO ENCERRADO na rodada ", R, ".");
      .print("Vencedor: ", Vencedor, " — paga R$ ", P);
      .print("════════════════════════════════════════════");
      .send(Vencedor, tell, venceu(P));
      +encerrado.

// ninguém permaneceu => não há venda
+!apurar(R, P, [])
   <- .print("════════════════════════════════════════════");
      .print("LEILAO ENCERRADO na rodada ", R, " SEM VENCEDOR.");
      .print("(todos desistiram no preço R$ ", P, ")");
      .print("════════════════════════════════════════════");
      +encerrado.

// dois ou mais continuam => sobe o preço e abre nova rodada
+!apurar(R, P, Continuam)
   :  .length(Continuam, N) & N >= 2 & incremento(I)
   <- NovoP = P + I;
      -+precoAtual(NovoP);
      -+ativos(Continuam);
      RProx = R + 1;
      !rodada(RProx).
