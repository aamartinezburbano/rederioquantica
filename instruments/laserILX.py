import logging
from enum import IntEnum

import gpib_ctypes
try:
    import pyvisa as visa
except:
    import visa

def isConfigured(func):
    def func_wrapper(self, *args, **kwargs):
        #print("SELF: {}\nFUNCTION: {}\nARGS: {}\nKWARGS: {}".format(self, func, args, kwargs))
        if self.__configured:
            return func(self, *args, **kwargs)
        else:
            print(f"{self.__class__}: Not configured..")
    return func_wrapper


class ILX_Lightwave:
    def __init__(self, address = None):
        self._rm = visa.ResourceManager('@py')
        self.__configured = False

        if address is not None:
            self._address = address
            self.configure(address)

        logging.info(f"{self.__class__.__name__}: started..")

    @property
    def getGPIBdevices(self):
        resources = self._rm.list_resources()
        if resources == ():
            return None
        return resources

    @property
    def configure(self):
        return self.__configured

    @configure.setter
    def configure(self, address):
        self.__configured = False
        try:
            self._instr = self._rm.open_resource(address)
            self._instr.write("*CLS")
        except:
            raise AttributeError("Could not open resource: {}".format(address))

        if not ("ILX Lightwave,7900 System" in self._inst.query("*IDN?")):
            self.__configured = True
        else:
            print("ERROR. Wrong instrument. Not an ILX Lightwave.")

    @property
    def configured(self):
        return self.__configured

    @property
    @isConfigured
    def clearStatus(self):
        self._instr.write("*CLS")

    @isConfigured
    def UserMode(self):
        self._instr.control_ren(0)

