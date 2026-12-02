CC     = gcc
CFLAGS = -Wall -Wextra -Werror -std=c11 -fsanitize=address,undefined -g

# Cada test_<nome>.c e compilado junto com <nome>.c (lista por wildcard).
TESTS := $(patsubst %.c,%,$(wildcard test_*.c))

.PHONY: test clean

test: $(TESTS)
	@for t in $(TESTS); do \
		echo "== $$t"; ./$$t || exit 1; \
	done
	@echo "Todos os testes de c-net passaram."

# Dependencias extras: DEPS_<nome> = outros.c
DEPS_cidr = ip_parse.c
DEPS_ipv6_parse = ip_parse.c
DEPS_cabecalho_ipv4 = checksum_inet.c
DEPS_cabecalho_udp = checksum_inet.c

test_%: test_%.c %.c %.h
	$(CC) $(CFLAGS) -o $@ test_$*.c $*.c $(DEPS_$*)

clean:
	rm -f $(TESTS)
