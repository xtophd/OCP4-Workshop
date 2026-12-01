#!/bin/bash

##
## NOTE: you must point to the correct inventory and extravars yml
##
##   Take a sample configs from ./sample-configs and 
##   copy it to ./config/
##

myInventory="./config/master-config.yml"

if [[ ! -e "${myInventory}" || ! -e "./xtoph-deploy.yml" ]] ; then
    echo "ERROR: Are you in the right directory? Can not find ${myInventory} | xtoph-deploy.yml" ; exit
    exit
fi

##
## Preserve the output log in ./log/ansible-YYMMDD-HHMMSS.log
##

if [[ ! -d ./log ]]; then 
  mkdir ./log
fi

TIMESTAMP=`date '+%y%m%d-%H%M%S'`

export ANSIBLE_LOG_PATH="./log/ansible-${TIMESTAMP}.log"

##
##
##

if [[ $2 != "" ]]; then

    echo "Ansible limit set to: $2"

    myLimits="-l $2"

else

    myLimits=""

fi


case "$1" in

    "finish"     | \
    "deploy"     | \
    "undeploy"   | \
    "redeploy"   | \
    "setup+"     | \
    "setup")

        time  ansible-playbook --ask-vault-pass -i ${myInventory} -f 10 -e xtoph_deploy_cmd=${1} ${myLimits} xtoph-deploy.yml
        ;;

    "git-updates")

        git pull
        ( cd ./roles/xtoph_deploy; pwd ; git pull )
        ( cd ./roles/xtoph_ocp4; pwd ; git pull )
        ( cd ./xtoph-setup; git pull )
        ;;

    *)
        echo "USAGE: xtoph-deploy.sh [ setup | setup+ | deploy | undeploy | redeploy ] [ansible-limits]"
        echo ""
        echo "  setup     ... runs only 'setup' plays"
        echo "  setup+    ... runs both 'setup' and 'deploy' plays"
        echo "  deploy    ... runs only 'deploy' plays"
        echo "  undeploy  ... runs only 'undeploy' plays"
        echo "  redeploy  ... runs both 'undeploy' and 'deploy' plays"
        echo "  finish    ... runs only 'finish' plays"
        echo ""
        echo "  ansible-limits  ... specific hosts, comma separated list"
        echo "                      of hosts or host groups (ie: node1,node2)"
        ;;

esac         
