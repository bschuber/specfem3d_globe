#!/usr/bin/env python

"""
Author: Roman Freissler, LMU Munich
Date:   22.11.2021
"""
#----------------------------------------------------------------------------

#from pathlib import Path # nice but not in standard python

try:
    import configparser
except:
    import ConfigParser as configparser

#import json
from datetime import datetime, timezone
import os
import sys
import getopt

#----------------------------------------------------------------------------
"""
###
This is a helper script for reading, updating and writing CMTSOLUTION .ini-catalogs 
We use this to simulate event catalogs and track simulation status

For usage see comments on the flags in main()

Hint input CMT in shell, example:
 1)  AA=( "\"solution\"" "\"CMTSOLUTION\"" )
 2)  echo ${AA[@]}
 3)  printf -v "AA_STR" '%s,' "${AA[@]}"
 4)  echo "${AA_STR%,}"
 5)  python this_script.py ... --cmts "[${AA_STR%,}]"

### Current Catalog format:
[META]
JOB=...
NR_EVENTS=...
MODEL=...
CMT_SRC=...

[CMTSOLUTION_${ev_id}]
status = idle
time_status = ${date}
submitted = None
time_submitted = ${date}
finished = None
time_finished = ${date}
ACTA_run = false

[CMTSOLUTION_${next_ev_id}]
...
"""

def main(argv):
   
    #print(argv) 
    # check number of arguments
    if len(argv) < 2:
       sys.exit("Not enough input parameters for %s, exit" % sys.argv[0]) 
   
    # defaults
    manual=False
    list_usage=["update_catalog_status","update_catalog_submitted","update_catalog_finished",
                "update_catalog_ACTA_run", "print_catalog_meta",
                "get_CMTSOLUTIONS_2_submit", "get_CMTSOLUTIONS_finished"]

    # define input flags
    try:
        opts, args = getopt.gnu_getopt(argv, "hf:u:n:s:vmc:", [ "help", "file=", "usage=", "number=", "status=", "verbose","manual", "cmts=" ])
    except getopt.GetoptError:
           sys.exit(2)

    for opt, arg in opts:
        if opt in ("-h", "--help"):
            sys.exit()
        elif opt in ("-f", "--file"):
            #catalog = Path(str(arg)) # path to .ini-catalog_file
            catalog = os.path.abspath(str(arg)) 
        elif opt in ("-u", "--usage"):
            usage = str(arg) # command to apply 
        elif opt in ("-n", "--number"):
            number = int(arg) # number of CMT files affected
        elif opt in ("-s", "--status"):
            status = str(arg) # status of the field to be changed in catalog
        elif opt in ("-c","--cmts"):
            #cmts = json.loads(arg)
            cmts = [x.strip() for x in arg.split(",")]
        elif opt in ("-v", "--verbose"):
            verbose = True
        elif opt in ("-m", "--manual"): # change ONLY A SINGLE catalog entry
            manual = True

    # load configparser
    config = configparser.ConfigParser(inline_comment_prefixes="#")
    config.optionxform = lambda option: option  # preserve case for letters

    # get current utc time and format to string
    now_utc = datetime.utcnow().replace(tzinfo=timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')

    # load config file to dictionary
    #if catalog.is_file(): ### pathlib
    if os.path.isfile(catalog):  
       config.read(catalog)
    else:
       sys.exit(".ini-Catalog \"%s\" does not exist" % catalog)      

    # create a usable dictionary from config
    #config_dic = {s:dict(config.items(s)) for s in config.sections()}
    config_dic = dict(config)


    # here define specific task of this script 
    if usage == "get_CMTSOLUTIONS_2_submit": # get CMTSOLUTIONS relevant according to status 
      
        if status == "None": 
            search_stat = ["3D1D"]
        elif status == "1D":
            search_stat = ["3D","None"]
        elif status == "3D":
            search_stat = ["1D","None"]
        elif status == "3D1D":
            search_stat = ["None"]

        cmt_list = get_next_CMTSOLUTIONS_catalog(config_dic, number, "submitted", search_stat)
        out_str  = convert_py_list_2_bash_array(cmt_list)

    elif usage  == "get_CMTSOLUTIONS_finished": # get all CMTSOLUTIONS that are finished
        cmt_list = get_next_CMTSOLUTIONS_catalog(config_dic, number, "finished", status)
        out_str  = convert_py_list_2_bash_array(cmt_list)
   
    elif usage == "update_catalog_status": # update catalog with correct job status
         field = "status"

    elif usage == "update_catalog_submitted": # update catalog with correct submission status
        field = "submitted"
  
    elif usage == "update_catalog_finished": # update catalog with correct finished status
        field = "finished"
    
    elif usage == "update_catalog_ACTA_run": # update catalog with correct ACTA-Py status
        field = "ACTA_run"
 
    elif usage == "print_catalog_meta": # print information on simulation in section "[META]"
        out_str = print_catalog_meta(config)      
    
    else:
        sys.exit("Usage \"%s\" not known in %s \n \
                 List of possible -u,--usage:\n %s"  % (usage, sys.argv[0], list_usage))  
   
   
    if "update_catalog" in usage:
        
        if manual == True:
            ex_stat = update_catalog_manually(config, cmts, field, status)
        else:
            ex_stat = update_catalog(config, cmts, field, status)
        
        # check if we also update time
        #if ( ex_stat and (status not in ["idle","failed"]) and 
        #   (field not in ["ACTA_run"]) ):    
        #    ex_stat = update_catalog(config, cmts, "time_%s" % field, now_utc)
        
        # write catalog 
        out_str = write_catalog(config, catalog, cmts, field, status)
     
 
    # print to stdout   
    print(out_str)
    

#----------------------------------------------------------------------------
def convert_py_list_2_bash_array(returnList):
    
    returnStr = ''
    for item in returnList:
        if not ' ' in str(item):
           returnStr += str(item)+' '

    return returnStr

#----------------------------------------------------------------------------
def get_catalog_value(dic, cmts, field):

    for CMT in cmts:
        returnStr = dic[CMT[i]][field]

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
          check_stat = dic[CMTS[i]]["status"]
          if (found in status) and (check_stat=="idle"):
              found_CMTs.append(CMTS[i])  
              get_CMT+=1  
           
          if i == len(CMTS)-1:
              break         
            
          i+=1
     
    if not found_CMTs:
           sys.exit("No files found that are \"%s\", \"%s\"" % (field,status)) 

    return found_CMTs 

#-----------------------------------------------------------------------------
def update_catalog(config, cmts, field, status):

    for CMT in cmts:

        # current status for comparison
        cur_stat = config[str(CMT)][field]
         
        if ( (cur_stat == "1D" and status == "3D") or
           (cur_stat == "3D" and status == "1D") ): 
            
            update_stat = "3D1D"   

        elif ( field == "status" ) and ( cur_stat != "idle" ):
            update_stat = cur_stat.split(' ')[0] + ' ' + status

        else:
            update_stat = status

        try: 
            config.set(str(CMT), str(field), str(update_stat))
        except:
            sys.exit("Couldn't find catalog entry [%s],%s" % (CMT,field))      


        # add timestamps
        if field in ["finished","submitted","status"]:
           time_field="time_%s" % field
           time = datetime.utcnow().strftime('%Y-%m-%dT%H:%M:%SZ')
           try:
               config.set(str(CMT), str(time_field), str(time))
           except:
               sys.exit("Couldn't find catalog entry [%s],%s" % (CMT,time_field))



    if field == "ACTA_run":
        update_catalog(config,cmts,"status","completed")

    if field == "submitted" and status in ["1D","3D","3D1D"]:
        update_catalog(config,cmts,"status","queuing")

    if field == "finished" and status in ["1D","3D","3D1D"]: 
        update_catalog(config,cmts,"status","") 

    if cur_stat != status:
        return True
    else: 
        return False

#-----------------------------------------------------------------------------
def update_catalog_manually(config, cmts, field, status):

    for CMT in cmts:

        # current status for comparison
        cur_stat = config[str(CMT)][field]
         
        if ( (cur_stat == "1D" and status == "3D") or
           (cur_stat == "3D" and status == "1D") ): 
            
            update_stat = "3D1D"   

        else:
            update_stat = status

        try: 
            config.set(str(CMT), str(field), str(update_stat))
        except:
            sys.exit("Couldn't find catalog entry [%s],%s" % (CMT,field))      


    if cur_stat != status:
        return True
    else: 
        return False

#-----------------------------------------------------------------------------
def print_catalog_meta(config):

    try:
        meta = dict(config['META'])
    except:
        meta = "Key value \"META\" does not exist in catalog, error"

    return str(meta)

#-----------------------------------------------------------------------------
def write_catalog(config, catalog, cmts ,field, status):

    try:
        with open(catalog, 'w') as configfile:
             config.write(configfile)
        stat = "Successfully updated catalog \"%s\", \
                CMT files, \"%s\",\n \
                \"%s\" \"%s\"" % (catalog, cmts, field, status)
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

if __name__ == "__main__":
    main(sys.argv[1:])

