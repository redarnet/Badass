#!/bin/bash

# ROUTERS

CONTAINER1=$(docker ps --filter "name=_redarnet-1" --format  "{{.ID}}")
CONTAINER2=$(docker ps --filter "name=_redarnet-2" --format  "{{.ID}}")
CONTAINER3=$(docker ps --filter "name=_redarnet-3" --format  "{{.ID}}")
CONTAINER4=$(docker ps --filter "name=_redarnet-4" --format  "{{.ID}}")

docker cp routeur-1.sh  $CONTAINER1:/routeur-1.sh
docker cp routeur-2.sh  $CONTAINER2:/routeur-2.sh
docker cp routeur-3.sh  $CONTAINER3:/routeur-3.sh
docker cp routeur-4.sh  $CONTAINER4:/routeur-4.sh

docker exec  $CONTAINER1 bash /routeur-1.sh 
docker exec  $CONTAINER2 bash /routeur-2.sh 
docker exec  $CONTAINER3 bash /routeur-3.sh 
docker exec  $CONTAINER4 bash /routeur-4.sh 


