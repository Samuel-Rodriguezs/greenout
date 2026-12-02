#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "tcp_fsm.h"

static void seq(TcpConexao *c, const TcpEvento *evs, int n, TcpEstado fim) {
    for (int i = 0; i < n; i++) assert(tcp_evento(c, evs[i]) == 0);
    assert(c->estado == fim);
}

int main(void) {
    TcpConexao c;
    tcp_iniciar(&c);
    assert(c.estado == TCP_CLOSED && !tcp_pode_enviar(&c));

    /* cliente: handshake ativo e fechamento ativo */
    TcpEvento cliente[] = {TCP_EV_ABRIR_ATIVO, TCP_EV_RX_SYN_ACK};
    seq(&c, cliente, 2, TCP_ESTABLISHED);
    assert(tcp_pode_enviar(&c));
    TcpEvento fecha[] = {TCP_EV_FECHAR, TCP_EV_RX_ACK, TCP_EV_RX_FIN};
    seq(&c, fecha, 3, TCP_TIME_WAIT);
    assert(!tcp_pode_enviar(&c));
    TcpEvento fim[] = {TCP_EV_TIMEOUT_2MSL};
    seq(&c, fim, 1, TCP_CLOSED);

    /* servidor: listen, accept, fechamento passivo */
    TcpEvento servidor[] = {TCP_EV_ABRIR_PASSIVO, TCP_EV_RX_SYN, TCP_EV_RX_ACK,
                            TCP_EV_RX_FIN};
    seq(&c, servidor, 4, TCP_CLOSE_WAIT);
    assert(tcp_pode_enviar(&c));
    TcpEvento passivo[] = {TCP_EV_FECHAR, TCP_EV_RX_ACK};
    seq(&c, passivo, 2, TCP_CLOSED);

    /* fechamento simultaneo */
    TcpEvento sim[] = {TCP_EV_ABRIR_ATIVO, TCP_EV_RX_SYN_ACK, TCP_EV_FECHAR,
                       TCP_EV_RX_FIN, TCP_EV_RX_ACK};
    seq(&c, sim, 5, TCP_TIME_WAIT);
    tcp_evento(&c, TCP_EV_TIMEOUT_2MSL);

    /* FIN+ACK direto de FIN_WAIT_1 */
    TcpEvento fa[] = {TCP_EV_ABRIR_ATIVO, TCP_EV_RX_SYN_ACK, TCP_EV_FECHAR,
                      TCP_EV_RX_FIN_ACK};
    seq(&c, fa, 4, TCP_TIME_WAIT);
    tcp_evento(&c, TCP_EV_RX_RST);
    assert(c.estado == TCP_CLOSED);

    /* abertura simultanea */
    TcpEvento aberta[] = {TCP_EV_ABRIR_ATIVO, TCP_EV_RX_SYN, TCP_EV_RX_ACK};
    seq(&c, aberta, 3, TCP_ESTABLISHED);

    /* RST derruba a conexao */
    assert(tcp_evento(&c, TCP_EV_RX_RST) == 0 && c.estado == TCP_CLOSED);

    /* eventos invalidos nao mudam o estado */
    assert(tcp_evento(&c, TCP_EV_RX_ACK) == -1 && c.estado == TCP_CLOSED);
    tcp_evento(&c, TCP_EV_ABRIR_PASSIVO);
    assert(tcp_evento(&c, TCP_EV_RX_FIN) == -1 && c.estado == TCP_LISTEN);
    assert(tcp_evento(&c, TCP_EV_FECHAR) == 0 && c.estado == TCP_CLOSED);

    /* SYN_RCVD + RST volta a LISTEN */
    tcp_evento(&c, TCP_EV_ABRIR_PASSIVO);
    tcp_evento(&c, TCP_EV_RX_SYN);
    assert(tcp_evento(&c, TCP_EV_RX_RST) == 0 && c.estado == TCP_LISTEN);

    assert(strcmp(tcp_nome_estado(TCP_ESTABLISHED), "ESTABLISHED") == 0);
    assert(strcmp(tcp_nome_estado(TCP_TIME_WAIT), "TIME_WAIT") == 0);

    puts("ok tcp_fsm");
    return 0;
}
