#!/bin/bash

# ROUTERS

docker exec _redarnet-1 bash /routeur-1.sh 1.1.1.1 1.1.1.2 10.1.1.1/30
docker exec _redarnet-2 bash /routeur-2.sh 1.1.1.2 1.1.1.1 10.1.1.2/30

#docker exec _redarnet-3 bash /setup.sh 1.1.1.3 1.1.1.4 10.1.1.5/30
#docker exec _redarnet-4 bash /setup.sh 1.1.1.4 1.1.1.3 10.1.1.6/30

