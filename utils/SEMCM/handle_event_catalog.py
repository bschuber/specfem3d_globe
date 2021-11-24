#!/usr/bin/env python

"""
Author: Roman Freissler, LMU Munich
Date:   22.11.2021
"""
#----------------------------------------------------------------------------

from pathlib import Path

try:
    import configparser
except:
    import ConfigParser as configparser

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
   
    print(argv) 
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
            catalog = Path(str(arg)) # path to toml_file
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

    # load configparser
    config = configparser.ConfigParser(inline_comment_prefixes="#")
    config.optionxform = lambda option: option  # preserve case for letters

    # load config file to dictionary
    if catalog.is_file(): 
       config.read(catalog)
    else:
       sys.exit(".ini-Catalog \"%s\" does not exist" % catalog)      

    # create a usable dictionary from config
    #config_dic = {s:dict(config.items(s)) for s in config.sections()}
    config_dic = dict(config)

    if usage == "get_CMTSOLUTIONS_2_submit":
       out_str = get_next_CMTSOLUTIONS_catalog(config_dic, number, "submitted", status)
       out_str = convert_py_list_2_bash_array(out_str)
    elif usage  == "get_CMTSOLUTIONS_finished":
       None
    elif usage == "update_catalog_submitted":
       update_catalog(config, cmts, "submitted", status)
       out_str = write_catalog(config, "test.ini")
    elif usage == "update_catalog_finished":
       None
    elif usage == "update_catalog_ACTA_run":
       None
    elif usage == "print_catalog_meta":
       out_str = print_catalog_meta(config)      
    else:
       sys.exit("Usage \"%s\" not known in %s" % (usage, sys.argv[0]))  
    
    # print to stdout   
    print(out_str)
    
 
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
def update_catalog(config, cmts, field, status):

    for CMT in cmts:

         cur_stat = config[str(CMT)][field]
         print(cur_stat)
         
         if ( (cur_stat == "1D" and status == "3D") or
            (cur_stat == "3D" and status == "1D") ): 
            
            update_stat = "3D1D"   

         else:
            update_stat = status
             

         try: 
             config.set(str(CMT), str(field), str(update_stat))
         except:
             sys.exit("Couldn't find catalog entry [%s],%s" % (CMT,field))      

    return

#-----------------------------------------------------------------------------
def print_catalog_meta(config):

    try:
        meta = dict(config['META'])
    except:
        meta = "Key value \"META\" does not exist in catalog, error"

    return str(meta)

#-----------------------------------------------------------------------------
def write_catalog(config, catalog):

    try:
        with open(catalog, 'w') as configfile:
             config.write(configfile)
        stat = "Successfully updated config files"
    except:
        stat = "Writing to \"%s\" failed" % catalog

    return stat

#-----------------------------------------------------------------------------
def print_additional_variables(dic):
    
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

