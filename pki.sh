#!/bin/bash
# Usage: ./pki.sh issue NAME | ./pki.sh revoke NAME
set -e
cd ~/pki
action=$1
name=$2
[ -n "$name" ] || { echo "Usage: $0 issue|revoke NAME"; exit 1; }

case $action in
  issue)
    [ ! -e out/$name.key ] || { echo "$name already exists"; exit 1; }
    openssl req -new -newkey rsa:2048 -nodes -keyout out/$name.key -subj "/CN=$name" -out out/$name.csr
    chmod 400 out/$name.key
    openssl ca -config int/ca.cnf -extensions client -notext -in out/$name.csr -out out/$name.crt
    ;;
  revoke)
    openssl ca -config int/ca.cnf -revoke out/$name.crt
    openssl ca -config int/ca.cnf -gencrl -out int/crl/ca.crl
    cat int/crl/ca.crl root/crl/ca.crl > out/crl.pem
    sudo nginx -c $PWD/nginx.conf -s reload
    sleep 2
    ;;
  *)
    echo "Usage: $0 issue|revoke NAME"; exit 1
    ;;
esac
