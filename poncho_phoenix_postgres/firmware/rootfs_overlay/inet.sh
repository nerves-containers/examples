#!/bin/sh

ip route add 172.31.1.1 dev eth0
ip route add default via 172.31.1.1
