/*
  EXKAPLAN.AXS
  This example:
    (1) Loads an ASCII file (EXKAPLAN.ASC) containing 4 columns of data
    (2) Performs Kaplan-Meier computations and creates a graph using
        the loaded kaplan_meier_graph function.

  Requires the files:
     _kaplan.axs
     _kaplang.axs
     exkaplan.asc

  The data in exkaplan.asc is from:
     Prentice, R.L. (1973).  Exponential survivals with censoring
     and explanatory variables.  Biometrika, 60, pp. 279-288.
  
  The variables are:
        Days:      survival time
        State:     1 = dead, 0 = censored
        Treatment: 1 = standard, 0 = test
        Celltype:  1 = squamous, 2 = adeno
*/

// Load the Kaplan-Meier graphing function 
// This could be done in the menus by File/Open/_kaplang.axs, 
//  and then running the script.

#include "_kaplang.axs"    


// Import the data file
// This could be done in the menus by File/Import Data

Import FileName = exkaplan.asc, 
         FileType = ASCII, 
         DataSheet = exkaplan, 
         NameRow = 1;

// Call the Kaplan_Meier_Graph function
// This could be done in the menus by clicking on X in the toolbar,
// and writing the expression in the transform window.

kaplan_meier_graph("exkaplan", Days, State );

