import os
import datetime

class logfile():
    def __init__(self, filename):
        filename_new = ''.join( [str(filename), '_', datetime.datetime.now().strftime("%Y.%m.%d-%Hh%Mm%Ss"), '.txt'] )
        self.fname = open( filename_new, 'w+' )

    def newline(self, linetxt):
        self.fname.write( linetxt + "\n" )

    def line(self, linetxt):
        self.fname.write( linetxt )

    def close(self):
        self.fname.close()

    def flush(self):
        self.fname.flush()
