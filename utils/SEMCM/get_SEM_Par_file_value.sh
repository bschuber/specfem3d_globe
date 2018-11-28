#!/bin/bash

PARAM=$1

awk '/^'$PARAM'[ =]/ {print $3}' DATA/Par_file 
	
