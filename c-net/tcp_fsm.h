#ifndef TCP_FSM_H
#define TCP_FSM_H

/* Maquina de estados de conexao TCP (RFC 793, figura 6). */

typedef enum {
    TCP_CLOSED,
    TCP_LISTEN,
    TCP_SYN_SENT,
    TCP_SYN_RCVD,
    TCP_ESTABLISHED,
    TCP_FIN_WAIT_1,
    TCP_FIN_WAIT_2,
    TCP_CLOSE_WAIT,
    TCP_CLOSING,
    TCP_LAST_ACK,
    TCP_TIME_WAIT
} TcpEstado;

typedef enum {
    TCP_EV_ABRIR_PASSIVO, /* aplicacao: listen */
    TCP_EV_ABRIR_ATIVO,   /* aplicacao: connect */
    TCP_EV_FECHAR,        /* aplicacao: close */
    TCP_EV_RX_SYN,
    TCP_EV_RX_SYN_ACK,
    TCP_EV_RX_ACK,
    TCP_EV_RX_FIN,
    TCP_EV_RX_FIN_ACK, /* FIN junto com o ACK do nosso FIN */
    TCP_EV_RX_RST,
    TCP_EV_TIMEOUT_2MSL
} TcpEvento;

typedef struct {
    TcpEstado estado;
} TcpConexao;

void tcp_iniciar(TcpConexao *c);
/* Aplica o evento. Retorna 0 se a transicao existe; -1 se o evento e
 * invalido no estado atual (o estado nao muda). */
int tcp_evento(TcpConexao *c, TcpEvento ev);
const char *tcp_nome_estado(TcpEstado e);
/* 1 se ja pode trocar dados (ESTABLISHED ou CLOSE_WAIT). */
int tcp_pode_enviar(const TcpConexao *c);

#endif
