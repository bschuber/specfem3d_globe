#!/usr/bin/env python

"""
Author: Roman Freissler, LMU Munich
Date:   22.11.2021
"""
#----------------------------------------------------------------------------

from pathlib import Path
import tomlkit
import json
import os
import sys
import getopt

#----------------------------------------------------------------------------
"""
###
This is a helper script for reading, updating and writing .toml-catalogs 
We use this to simulate event catalogs and track simulation status
Hint input CMT in shell, example:
 1)  AA=( "\"solution\"" "\"CMTSOLUTION\"" )
 2)  echo ${AA[@]}
 3)  printf -v "AA_STR" '%s,' "${AA[@]}"
 4)  echo "${AA_STR%,}"
 5)  python this_script.py ... --cmts "[${AA_STR%,}]"
###
"""

def main(argv):
   
    #print(argv) 
    # check number of arguments
    if len(argv) < 2:
       sys.exit("Not enough input parameters for %s, exit" % sys.argv[0]) 

    # define input flags
    try:
        opts, args = getopt.gnu_getopt(argv, "hf:u:n:s:vc", [ "help", "file=", "usage=", "number=", "status=", "verbose", "cmts=" ])
    except getopt.GetoptError:
           sys.exit(2)

    for opt, arg in opts:
        if opt in ("-h", "--help"):
            sys.exit()
        elif opt in ("-f", "--file"):
            toml_file = Path(str(arg)) # path to toml_file
        elif opt in ("-u", "--usage"):
            usage = str(arg) # command to apply 
        elif opt in ("-n", "--number"):
            number = int(arg) # number of CMT files affected
        elif opt in ("-s", "--status"):
            status = str(arg) # status of the field to be changed in catalog
        elif opt in ("-c","--cmts"):
            cmts = json.loads(arg)
        elif opt in ("-v", "--verbose"):
            verbose = True

    # load toml file to dictionary
    if toml_file.is_file(): 
       toml_dic = tomlkit.loads(toml_file.read_text())
    else:
       sys.exit(".toml-catalog \"%s\" does not exist" % toml_file)      

    if usage   == "get_CMTSOLUTIONS_4_SEM_job":
       None
    elif usage == "update_catalog_submitted":
       None
    elif usage == "update_catalog_finished":
       None
    elif usage == "print_catalog_meta":
       meta = print_catalog_meta(toml_dic)      
       print(meta)
    else:
         sys.exit("Usage \"%s\" not known in %s" % (usage, sys.argv[0]))  
    
    """
    toml_dic["CMTSOLUTION_010100B"]["submitted_1D"]
    toml_dic["CMTSOLUTION_010100B"]["submitted_1D"]=True
    toml_string = tomlkit.dumps(dic)
    testfile = f.open("test_file.toml","w")
    testfile = open("test_file.toml","w")
    testfile.write(toml_string)
    testfile.close()
    """

#----------------------------------------------------------------------------
def convert_py_list_2_bash_array(returnList):
    
    returnStr = ''
    for item in returnList:
        if not ' ' in str(item):
           returnStr += str(item)+' '

    return returnStr

#----------------------------------------------------------------------------
def get_next_CMTSOLUTIONS_catalog(dic, number, field, status):

    # get the next "number" CMTSOLUTIONS from catalog
    get_CMT=0
    i=0    
    found_CMTs = []

    # get all CMT keys
    CMTS = [s for s in dic.keys() if "CMTSOLUTION" in s]

    while get_CMT < number:
 
          found = dic[CMTS[i]][field]
          if found in status:
             found_CMTs.append(CMTS[i])  
             get_CMT+=1             
          
          i+=1         

    return found_CMTs 

#-----------------------------------------------------------------------------
def print_catalog_meta(dic):
    
    tmp_dic = dict()
    
    for i in dic:
        try:
            dic[i].keys()
        except:
            tmp_dic[i] = dic[i]

    return str(tmp_dic)

#-----------------------------------------------------------------------------


#-----------------------------------------------------------------------------

if __name__ == "__main__":
    main(sys.argv[1:])

