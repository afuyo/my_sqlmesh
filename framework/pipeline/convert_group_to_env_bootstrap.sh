#!/bin/bash

case $ENV in
dev)
  echo $BOOTSTRAP_SERVERS_DEV
  ;;
test)
  echo $BOOTSTRAP_SERVERS_TEST
  ;;
prod)
  echo $BOOTSTRAP_SERVERS_PROD
  ;;
*)
  echo "Invalid environment passed to convert_group_to_env_bootstrap"
  ;;
esac
