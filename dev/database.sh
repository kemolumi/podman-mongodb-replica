#!/bin/bash
set -e
IDENTIFIER="# podman-mongodb-replica managed hosts"
HOSTS_ENTRY="127.0.0.1 mongo1 mongo2 mongo3"
MONGO_NODES=(mongo1 mongo2 mongo3)
NETWORK="devMongoCluster"
COMPOSE_FILE="$(dirname "$0")/compose.yaml"

remove_hosts_entry() {
  echo Removing mongo hosts from /etc/hosts:
  sudo sed -i "\#^${HOSTS_ENTRY}\$#d" /etc/hosts
  sudo -k
}

add_hosts_entry() {
  echo Adding mongo hosts to /etc/hosts:
  if grep -qF "$HOSTS_ENTRY" /etc/hosts; then
    echo "Skipping hosts write."
  elif grep -qF "$IDENTIFIER" /etc/hosts; then
    sudo sed -i "/^${IDENTIFIER}$/a ${HOSTS_ENTRY}" /etc/hosts
    sudo -k
  else
    printf '%s\n%s\n' "$IDENTIFIER" "$HOSTS_ENTRY" | sudo tee -a /etc/hosts > /dev/null
    sudo -k
  fi
}

case "$1" in
  remove)
    remove_hosts_entry
    podman-compose -f "$COMPOSE_FILE" down -t 60
    exit 0
    ;;
  down)
    remove_hosts_entry
    podman-compose -f "$COMPOSE_FILE" stop -t 60
    exit 0
    ;;
  up)
    remove_hosts_entry
    podman-compose -f "$COMPOSE_FILE" start
    sleep 2
    podman exec -it mongo2 mongosh --eval "rs.status()"
    add_hosts_entry
    exit 0
    ;;
  init)
    remove_hosts_entry
    podman network ls | grep -q "$NETWORK" || podman network create "$NETWORK"
    podman-compose -f "$COMPOSE_FILE" up -d
    sleep 1
    podman exec -it mongo1 mongosh --eval "rs.initiate({
      _id: 'koiiReplicaSet',
      members: [
        {_id: 0, host: 'mongo1'},
        {_id: 1, host: 'mongo2'},
        {_id: 2, host: 'mongo3'}
      ]
    })"
    sleep 1
    podman exec -it mongo2 mongosh --eval "rs.status()"
    add_hosts_entry
    exit 0
    ;;
esac

echo Options:
echo "   init: Create containers."
echo "   remove: Remove containers."
echo "   up: Start containers."
echo "   down: Stop containers."
echo
echo Example: "$0" init