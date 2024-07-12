include sdp_sqlmesh/config/dev.env
-include sdp_sqlmesh/config/secret.env

.EXPORT_ALL_VARIABLES:

format:
	sqlmesh -p sdp_sqlmesh format --append-newline
