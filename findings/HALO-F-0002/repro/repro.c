/*
 * HALO-F-0002: rtrlib after its RTR cache restarts with a new Session ID.
 * One RTR socket to HOST PORT with a short retry interval; every state change is printed with the time and the socket's
 * Session ID. Build with -DOLD_API for rtrlib 0.8.0's interface.
 *
 *   repro HOST PORT RETRY_SECONDS RUN_SECONDS
 */
#include <rtrlib/rtrlib.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>

static void status(const struct rtr_mgr_group *group, enum rtr_mgr_status mgr_status, const struct rtr_socket *rs,
		   void *data)
{
	(void)group;
	(void)mgr_status;
	(void)data;
	printf("%ld state %s session_id %u\n", (long)time(NULL), rtr_state_to_str(rs->state), rs->session_id);
	fflush(stdout);
}

int main(int argc, char **argv)
{
	if (argc != 5) {
		fprintf(stderr, "usage: %s HOST PORT RETRY_SECONDS RUN_SECONDS\n", argv[0]);
		return 2;
	}
	unsigned int retry = (unsigned int)atoi(argv[3]);
#ifdef OLD_API
	struct tr_socket tr;
	struct tr_tcp_config cfg = {argv[1], argv[2], NULL};
	tr_tcp_init(&cfg, &tr);
#else
	struct rtr_tr_socket tr;
	struct rtr_tr_tcp_config cfg = {0};
	cfg.host = argv[1];
	cfg.port = argv[2];
	rtr_tr_tcp_init(&cfg, &tr);
#endif
	struct rtr_socket rs = {0};
	rs.tr_socket = &tr;
	struct rtr_socket *socks[] = {&rs};
	struct rtr_mgr_group groups[1];
	groups[0].sockets = socks;
	groups[0].sockets_len = 1;
	groups[0].preference = 1;
	struct rtr_mgr_config *conf = NULL;
#ifdef OLD_API
	if (rtr_mgr_init(&conf, groups, 1, 30, 7200, retry, NULL, NULL, status, NULL) != RTR_SUCCESS)
		return 1;
#else
	if (rtr_mgr_init(&conf, groups, 1, status, NULL, NULL, NULL) != RTR_SUCCESS)
		return 1;
	rtr_mgr_add_roa_support(conf, NULL);
	if (rtr_mgr_setup_sockets(conf, groups, 1, 30, 7200, retry) != RTR_SUCCESS)
		return 1;
#endif
	rtr_mgr_start(conf);
	sleep((unsigned int)atoi(argv[4]));
	rtr_mgr_stop(conf);
	rtr_mgr_free(conf);
	return 0;
}
