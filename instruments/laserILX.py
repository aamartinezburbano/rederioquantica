import logging
from enum import IntEnum

try:
    import gpib_ctypes
except:
    pass

try:
    import pyvisa as visa
except:
    import visa


def isConfigured(func):
    def func_wrapper(self, *args, **kwargs):
        #print("SELF: {}\nFUNCTION: {}\nARGS: {}\nKWARGS: {}".format(self, func, args, kwargs))
        if self._configured:
            return func(self, *args, **kwargs)
        else:
            logging.warning(f"{self.__class__.__name__}: Not configured yet (trying to run {func!r})..")
            return -1
    return func_wrapper


class ILX_Lightwave:
    def __init__(self, address = None):
        self._rm = visa.ResourceManager()
        self._configured = False

        if address is not None:
            self.connect(address)

        logging.info(f"{self.__class__.__name__}: ILX started..")

    def getGPIBdevices(self):
        resources = self._rm.list_resources()
        return resources

    def isConnected(self):
        return self._configured

    def connect(self, address):
        self._configured = False
        try:
            self._instr = self._rm.open_resource(address)
            self._instr.write("*CLS")
        except:
            raise AttributeError("Could not open resource: {}".format(address))

        if ("ILX Lightwave,7900 System" in self._instr.query("*IDN?")):
            self._configured = True
            logging.info(f"{self.__class__.__name__}: Connected to ILX Lightwave at {address}.")
            self._instr.write("ENABle:EVEnt")
            self._instr.write("MESSAGE \"HELLO WORLD\"")
            self._instr.write("CH 9")
            self._instr.write(":SHUTTER 1")
            self._instr.write(":MODE 1")
            self._instr.write(":COH 0")
            self._instr.write(":MOD 0")
            self._instr.write("*CLS")
            
        else:
            logging.warning(f"{self.__class__.__name__}: Wrong instrument. Not an ILX Lightwave.")

    @isConfigured
    def UserMode(self):
        self._instr.control_ren(0)

    @isConfigured
    def UserMode(self):
        self._instr.control_ren(0)

    @isConfigured
    def clearStatus(self):
        """
        Clear Status immediately clears the ESR and INSR registers as well as the LERR
        error buffer.
        """
        self._instr.write("*CLS")

    @isConfigured
    def standardEventStatusRegister(self, debug = False):
        ESR = self._instr.query("*ESR?")
        status = {
            "OperationComplete": bool(ESR & 0x01),
            # reserved
            "QueueError": bool(ESR & 0x04),
            "DeviceDependentError": bool(ESR & 0x08),
            "ExecutionError": bool(ESR & 0x10),
            "CommandError": bool(ESR & 0x20),
            # reserved
            "PowerOn": bool(ESR & 0x80),
        }
        return status
    
    @isConfigured
    def getChannel(self):
        return self._instr.query("CH?").strip("\r\n")
    
    @isConfigured
    def setChannel(self, num):
        if 0 < num < 9:
            self._instr.write("CH {}".format(num))
        else:
            logging.error("Channel range [1..8]..")

    @isConfigured
    def getPower(self, ch = -1):
        if ch != -1:
            self.setChannel(ch)
        return self._instr.query("LEVEL?").strip("\r\n")

    @isConfigured
    def setPower(self, num, ch = -1):
        if ch != -1:
            self.setChannel(ch)
        if num >= -20.00 and num <= +10.50:
            self._instr.write("LEVEL {:4.2f}".format(num))
        else:
            logging.error(f"Power range [-20.00..+10.50] dBm..")

    @isConfigured
    def getStatus(self, ch = -1):
        if ch != -1:
            self.setChannel(ch)
        return bool(int(self._instr.query("OUT?").strip("\r\n"))) # True/False

    @isConfigured
    def setStatus(self, state, ch = -1):
        status = "ON" if int(state) == 1 else "OFF"
        if ch == -1:
            self._instr.write("OUT {}".format(status))
        else:
            self.setChannel(ch)
            self._instr.write("OUT {}".format(status))

    @isConfigured
    def getWavelength(self, ch = -1):
        if ch == -1:
            return self._instr.query("WAVE?").strip("\r\n")
        else:
            self.setChannel(ch)
            return self._instr.query("WAVE?").strip("\r\n")            

    @isConfigured
    def setWavelength(self, num, ch = -1):
        if ch != -1:
            self.setChannel(ch)
        self._instr.write("WAVE {:8.3f}".format(float(num)))

    @isConfigured
    def getOutput(self, ch = -1, outputStr = False):
        if ch != -1:
            CH = ch
            self.setChannel(CH)
        else:
            CH = self._instr.query("CH?").strip("\r\n")

        OUT = bool(int(self._instr.query("OUT?").strip("\r\n"))) # True/False
        PW  = float(self._instr.query("LEVEL?").strip("\r\n"))
        WL  = float(self._instr.query("WAVE?").strip("\r\n"))

        if outputStr:
            return "CH{} {:3} - power {:6.2f}dBm - wavelength {:8.3f}nm".format(CH, OUT, PW, WL)
        return (CH, OUT, PW, WL)

    @isConfigured
    def setOutput(self, ch, out, pw, wl):
        self.setChannel(ch)
        self.setStatus(out)
        self.setPower(pw)
        self.setWavelength(wl)

    

