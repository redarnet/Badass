#!/bin/bash

# ROUTERS

CONTAINER1=$(docker ps --filter "name=_redarnet-1" --format  "{{.ID}}")
CONTAINER2=$(docker ps --filter "name=_redarnet-2" --format  "{{.ID}}")
docker cp routeur-1.sh  $CONTAINER1:/routeur-1.sh
docker cp routeur-2.sh  $CONTAINER2:/routeur-2.sh
docker exec  $CONTAINER1 bash /routeur-1.sh 
docker exec  $CONTAINER2 bash /routeur-2.sh 

#docker exec _redarnet-3 bash /setup.sh 1.1.1.3 1.1.1.4 10.1.1.5/30
#docker exec _redarnet-4 bash /setup.sh 1.1.1.4 1.1.1.3 10.1.1.6/30

