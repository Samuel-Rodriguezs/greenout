#include "tcp_fsm.h"

void tcp_iniciar(TcpConexao *c) { c->estado = TCP_CLOSED; }

int tcp_evento(TcpConexao *c, TcpEvento ev) {
    TcpEstado novo = c->estado;
    switch (c->estado) {
    case TCP_CLOSED:
        if (ev == TCP_EV_ABRIR_PASSIVO) novo = TCP_LISTEN;
        else if (ev == TCP_EV_ABRIR_ATIVO) novo = TCP_SYN_SENT;
        else return -1;
        break;
    case TCP_LISTEN:
        if (ev == TCP_EV_RX_SYN) novo = TCP_SYN_RCVD;
        else if (ev == TCP_EV_ABRIR_ATIVO) novo = TCP_SYN_SENT;
        else if (ev == TCP_EV_FECHAR) novo = TCP_CLOSED;
        else return -1;
        break;
    case TCP_SYN_SENT:
        if (ev == TCP_EV_RX_SYN_ACK) novo = TCP_ESTABLISHED;
        else if (ev == TCP_EV_RX_SYN) novo = TCP_SYN_RCVD; /* abertura simultanea */
        else if (ev == TCP_EV_FECHAR || ev == TCP_EV_RX_RST) novo = TCP_CLOSED;
        else return -1;
        break;
    case TCP_SYN_RCVD:
        if (ev == TCP_EV_RX_ACK) novo = TCP_ESTABLISHED;
        else if (ev == TCP_EV_FECHAR) novo = TCP_FIN_WAIT_1;
        else if (ev == TCP_EV_RX_RST) novo = TCP_LISTEN;
        else return -1;
        break;
    case TCP_ESTABLISHED:
        if (ev == TCP_EV_FECHAR) novo = TCP_FIN_WAIT_1;
        else if (ev == TCP_EV_RX_FIN) novo = TCP_CLOSE_WAIT;
        else if (ev == TCP_EV_RX_RST) novo = TCP_CLOSED;
        else return -1;
        break;
    case TCP_FIN_WAIT_1:
        if (ev == TCP_EV_RX_ACK) novo = TCP_FIN_WAIT_2;
        else if (ev == TCP_EV_RX_FIN) novo = TCP_CLOSING;
        else if (ev == TCP_EV_RX_FIN_ACK) novo = TCP_TIME_WAIT;
        else if (ev == TCP_EV_RX_RST) novo = TCP_CLOSED;
        else return -1;
        break;
    case TCP_FIN_WAIT_2:
        if (ev == TCP_EV_RX_FIN) novo = TCP_TIME_WAIT;
        else if (ev == TCP_EV_RX_RST) novo = TCP_CLOSED;
        else return -1;
        break;
    case TCP_CLOSE_WAIT:
        if (ev == TCP_EV_FECHAR) novo = TCP_LAST_ACK;
        else if (ev == TCP_EV_RX_RST) novo = TCP_CLOSED;
        else return -1;
        break;
    case TCP_CLOSING:
        if (ev == TCP_EV_RX_ACK) novo = TCP_TIME_WAIT;
        else if (ev == TCP_EV_RX_RST) novo = TCP_CLOSED;
        else return -1;
        break;
    case TCP_LAST_ACK:
        if (ev == TCP_EV_RX_ACK || ev == TCP_EV_RX_RST) novo = TCP_CLOSED;
        else return -1;
        break;
    case TCP_TIME_WAIT:
        if (ev == TCP_EV_TIMEOUT_2MSL || ev == TCP_EV_RX_RST) novo = TCP_CLOSED;
        else return -1;
        break;
    }
    c->estado = novo;
    return 0;
}

const char *tcp_nome_estado(TcpEstado e) {
    static const char *nomes[] = {"CLOSED",     "LISTEN",      "SYN_SENT",  "SYN_RCVD",
                                  "ESTABLISHED", "FIN_WAIT_1", "FIN_WAIT_2", "CLOSE_WAIT",
                                  "CLOSING",     "LAST_ACK",   "TIME_WAIT"};
    return nomes[e];
}

int tcp_pode_enviar(const TcpConexao *c) {
    return c->estado == TCP_ESTABLISHED || c->estado == TCP_CLOSE_WAIT;
}
