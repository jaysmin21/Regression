/* cap input rows for the captured run */
options obs=100;

/* The author's script writes analysis datasets to the "project" library
   (originally a SAS Studio path). Point it at WORK so the run is
   self-contained; the author's logic is unchanged. */
libname project (work);
