package env;

import java.util.LinkedHashSet;
import java.util.Set;

import cartago.Artifact;
import cartago.INTERNAL_OPERATION;
import cartago.OPERATION;

/**
 * Versão AE — Artefato CArtAgO que MEDIA o Leilão Japonês.
 *
 * Aqui as regras do leilão deixam de estar espalhadas pelos agentes e
 * passam a ser ENFORÇADAS pelo ambiente:
 *
 *  - propriedades observáveis: precoAtual, qtdLicitantesAtivos, estado,
 *    rodada;
 *  - operações usadas pelos licitantes: entrar, permanecer, desistir;
 *  - operação usada pelo leiloeiro: iniciarLeilao;
 *  - operação interna controlaLeilao: marca o tempo das rodadas e sobe
 *    o preço;
 *  - sinais: venceu(Nome, Preco) / semVencedor(Preco).
 *
 * Garantia de integridade: um licitante que já desistiu NÃO consegue
 * voltar (permanecer() falha), mesmo que o código do agente tente.
 */
public class QuadroLeilaoJapones extends Artifact {

    private int precoInicial;
    private int incremento;
    private long duracaoRodada;          // ms por rodada
    private String produto;

    private final Set<String> ativos       = new LinkedHashSet<>();
    private final Set<String> desistentes  = new LinkedHashSet<>();
    private final Set<String> confirmados  = new LinkedHashSet<>(); // permaneceram na rodada corrente

    /** Chamado por makeArtifact(...). */
    void init(int precoInicial, int incremento, int duracaoRodada, String produto) {
        this.precoInicial  = precoInicial;
        this.incremento    = incremento;
        this.duracaoRodada = duracaoRodada;
        this.produto       = produto;

        defineObsProperty("estado", "aguardando");
        defineObsProperty("qtdLicitantesAtivos", 0);
        defineObsProperty("rodada", 0);
        // precoAtual só é publicado quando o leilão começa, para que a
        // sua 1a definição já seja um evento perceptível pelos licitantes.

        log("Quadro do leilao criado. Produto: " + produto
            + " | preco inicial R$ " + precoInicial
            + " | incremento R$ " + incremento
            + " | rodada de " + duracaoRodada + " ms");
    }

    // ------------------------------------------------------------------
    // Operações dos LICITANTES
    // ------------------------------------------------------------------

    /** Inscreve o licitante chamador no leilão. */
    @OPERATION
    public void entrar() {
        String ag = getCurrentOpAgentId().getAgentName();
        if (!"aguardando".equals(getObsProperty("estado").stringValue())) {
            failed("Inscricoes encerradas: o leilao ja comecou.");
            return;
        }
        ativos.add(ag);
        getObsProperty("qtdLicitantesAtivos").updateValue(ativos.size());
        log("Licitante inscrito: " + ag + " (ativos=" + ativos.size() + ")");
    }

    /** O licitante chamador declara que CONTINUA na rodada corrente. */
    @OPERATION
    public void permanecer() {
        String ag = getCurrentOpAgentId().getAgentName();
        if ("encerrado".equals(getObsProperty("estado").stringValue())) {
            failed("Leilao encerrado: nao e possivel permanecer.");
            return;
        }
        // INTEGRIDADE: desistencia e irrevogavel — o ambiente impede o retorno.
        if (desistentes.contains(ag)) {
            failed("Voce ja desistiu; a desistencia e irrevogavel.");
            return;
        }
        if (!ativos.contains(ag)) {
            failed("Voce nao esta inscrito como licitante ativo.");
            return;
        }
        confirmados.add(ag);
        log("permanecer() de " + ag + " na rodada "
            + getObsProperty("rodada").intValue());
    }

    /** O licitante chamador DESISTE — saída definitiva. */
    @OPERATION
    public void desistir() {
        String ag = getCurrentOpAgentId().getAgentName();
        if (desistentes.contains(ag)) {
            return; // idempotente
        }
        desistentes.add(ag);
        ativos.remove(ag);
        confirmados.remove(ag);
        log("desistir() de " + ag + " na rodada "
            + getObsProperty("rodada").intValue());
    }

    // ------------------------------------------------------------------
    // Operação do LEILOEIRO
    // ------------------------------------------------------------------

    /** O leiloeiro dispara o leilão após a janela de inscrições. */
    @OPERATION
    public void iniciarLeilao() {
        if (!"aguardando".equals(getObsProperty("estado").stringValue())) {
            failed("O leilao ja foi iniciado.");
            return;
        }
        getObsProperty("estado").updateValue("executando");
        getObsProperty("rodada").updateValue(1);
        defineObsProperty("precoAtual", precoInicial);   // 1o anuncio (evento)
        log("LEILAO INICIADO com " + ativos.size()
            + " licitantes. Preco inicial R$ " + precoInicial);
        execInternalOp("controlaLeilao");
    }

    // ------------------------------------------------------------------
    // Motor do leilão (tempo + apuração) — roda dentro do artefato
    // ------------------------------------------------------------------
    @INTERNAL_OPERATION
    void controlaLeilao() {
        boolean fim = false;
        while (!fim) {
            // janela da rodada corrente: licitantes reagem ao precoAtual
            // e chamam permanecer()/desistir() neste intervalo.
            await_time(duracaoRodada);

            int    r = getObsProperty("rodada").intValue();
            int    p = getObsProperty("precoAtual").intValue();

            // silêncio == desistência: só seguem os que confirmaram.
            ativos.retainAll(confirmados);
            getObsProperty("qtdLicitantesAtivos").updateValue(ativos.size());
            log("Fim da rodada " + r + " | preco R$ " + p
                + " | permaneceram " + ativos);

            if (ativos.size() == 1) {
                String vencedor = ativos.iterator().next();
                getObsProperty("estado").updateValue("encerrado");
                log("====================================================");
                log("LEILAO ENCERRADO. Vencedor: " + vencedor
                    + " paga R$ " + p + " (rodada " + r + ")");
                log("====================================================");
                signal("venceu", vencedor, p);
                fim = true;

            } else if (ativos.isEmpty()) {
                getObsProperty("estado").updateValue("encerrado");
                log("====================================================");
                log("LEILAO ENCERRADO SEM VENCEDOR — todos desistiram "
                    + "em R$ " + p + " (rodada " + r + ")");
                log("====================================================");
                signal("semVencedor", p);
                fim = true;

            } else {
                // 2+ continuam: zera confirmações, sobe o preço e
                // anuncia a nova rodada (dispara reação dos licitantes).
                confirmados.clear();
                int novoPreco = p + incremento;
                getObsProperty("precoAtual").updateValue(novoPreco);
                getObsProperty("rodada").updateValue(r + 1);
                log("Sobe para R$ " + novoPreco + " — abre rodada "
                    + (r + 1) + " com " + ativos);
            }
        }
    }
}
