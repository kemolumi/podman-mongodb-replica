# podman-mongodb-replica
A simple bash script to spin up a 3 replica mongodb containers for podman!

The bash script will edit `/etc/hosts` to **remove** the hosts before and **add** the hosts in after launching containers, requiring `sudo` on those 2 operations.

## Options
```
   init: Create & run containers.
   remove: Stop & remove containers.
   up: Start containers.
   down: Stop containers.

Example: ./dev/database.sh init
```
