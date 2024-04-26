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
            logging.warning(f"{self.__class__.__name__}: Not configured..")
            return -1
    return func_wrapper


class LevelPolarity(IntEnum):
    """Polarities for output levels."""
    positive = 1
    negative = 0

class Outputs(IntEnum):
    """Enumeration of valid outputs from the DDG."""
    T0 = 0
    AB = 1
    CD = 2
    EF = 3
    GH = 4

class Channels(IntEnum):
    """Enumeration of valid delay channels for the DDG."""
    T0 = 0
    T1 = 1
    A = 2
    B = 3
    C = 4
    D = 5
    E = 6
    F = 7
    G = 8
    H = 9

class DisplayMode(IntEnum):
    """Enumeration of possible modes for the physical front-panel display."""
    trigger_rate = 0
    trigger_threshold = 1
    trigger_single_shot = 2
    trigger_line = 3
    adv_triggering_enable = 4
    trigger_holdoff = 5
    prescale_config = 6
    burst_mode = 7
    burst_delay = 8
    burst_count = 9
    burst_period = 10
    channel_delay = 11
    channel_levels = 12
    channel_polarity = 13
    burst_T0_config = 14

class TriggerSource(IntEnum):
    """Enumeration of the different allowed trigger sources and modes."""
    internal = 0
    external_rising = 1
    external_falling = 2
    ss_external_rising = 3
    ss_external_falling = 4
    single_shot = 5
    line = 6

class Stanford(object):
    """
    Communicates with a Stanford Research Systems DG645 digital delay generator,
    using the SCPI commands documented in the `user's guide`_.

    .. _user's guide: http://www.thinksrs.com/downloads/PDFs/Manuals/DG645m.pdf
    """

    def __init__(self, address = None):
        self._rm = visa.ResourceManager()
        self._configured = False

        if address is not None:
            self.connect(address)

        logging.info("Stanford started..")

    def getGPIBdevices(self):
        resources = self._rm.list_resources("?*")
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

        if ("Stanford Research Systems,DG645" in self._instr.query("*IDN?")):
            logging.info("Connected to Stanford DG645.")
            self._configured = True
        else:
            logging.warning("Wrong instrument. Not an Stanford DG645.")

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
    def setLocal(self):
        self._instr.write("LCAL")

    @isConfigured
    def setRemote(self):
        self._instr.write("REMT")

    @isConfigured
    def setDefaultSettings(self):
        self._instr.write("ADVT 1") # Enable AdvancedTriggeringMode
        self._instr.write("IFCF 1,115200") # Set RS-232 baud rate to 115200

    @isConfigured
    def triggerSingleShot(self):
        status = int( self._instr.query(f"TSRC?") )
        if status == TriggerSource.single_shot:
            self._instr.write("*TRG")

    @isConfigured
    def setBurstMode(self, mode:int):
        mode = int(bool(mode))
        self._instr.write("BURM {}".format(mode))

    @isConfigured
    def getBurstMode(self):
        """
        Set (query) the burst mode {to i}. If i is 0, burst mode is disabled. If i is 1, burst
        mode is enabled.
        """
        return bool(int(self._instr.query("BURM?")))

    @isConfigured
    def setBurstCount(self, count):
        if count >= 1:
            self._instr.write("BURC {}".format(count))

    @isConfigured
    def getBurstCount(self):
        """
        Set (query) the burst count {to i}. When burst mode is enabled, the DG645
        outputs burst count delay cycles per trigger.
        """
        return int(self._instr.query("BURC?"))

    @isConfigured
    def setBurstDelay(self, delay):
        self._instr.write("BURD {}".format(delay))

    @isConfigured
    def getBurstDelay(self):
        """
        Set or query the burst delay {to t}.
        
        When burst mode is enabled the DG645 delays the first burst pulse relative to the trigger by the burst delay
        """
        return float(self._instr.query("BURD?"))

    @isConfigured
    def setBurstPeriod(self, period):
        t0_period = float(self._instr.query("DLAY? 1")[2:].strip("\r\n"))
        if period < t0_period:
            raise AttributeError("Period must be greater than T0: {}".format(t0_period))
        if period >= 100e-9:
            self._instr.write("BURP {}".format(period))

    @isConfigured
    def getBurstPeriod(self):
        """
        Set or query the burst period {to t}.
        
        The burst period sets the time between delay cycles during a burst.
        The burst period may range mininum is 100 ns and can be varied in 10 ns steps.
        """
        return float(self._instr.query("BURP?"))

    @isConfigured
    def setPrescale(self, channel:Outputs, prescale):
        """
        Set (query) the prescale factor for channel i {to j}. The parameter i selects the
        prescaler according to the following table:
            0   Trigger input
            1   Output AB
            2   Output CD
            3   Output EF
            4   Output GH
        """
        if int(channel) in [0, 1, 2, 3, 4]:
            if prescale <= 0:
                self._instr.write(f"PRES {channel},1")
            else:
                self._instr.write("PRES {channel},{prescale}")
        else:
            raise AttributeError("Channel must be 0, 1, 2, 3 or 4..")

    @isConfigured
    def getPrescale(self, channel:Outputs):
        """
        Query the prescale factor for channel i {to j}. The parameter i selects the
        prescaler according to the following table:
            0   Trigger input
            1   Output AB
            2   Output CD
            3   Output EF
            4   Output GH
        """
        if int(channel) in [0, 1, 2, 3, 4]:
            return self._instr.query(f"PRES?{channel}")
        else:
            raise AttributeError("Channel must be 0, 1, 2, 3 or 4..")

    @isConfigured
    def setTriggerSource(self, source:TriggerSource):
        """
        Set (query) the trigger source {to i}. The parameter i determines the trigger
        source according to the following table:
            0   Internal
            1   External rising edges
            2   External falling edges
            3   Single shot external rising edges
            4   Single shot external falling edges
            5   Single shot
            6   Line
        """
        source = int(TriggerSource(int(source)))
        self._instr.write(f"TSRC {source}")

    @isConfigured
    def getTriggerSource(self):
        return TriggerSource(int(self._instr.query("TSRC?")))
    
    @isConfigured
    def setTriggerRate(self, rate):
        """
        Set (query) the internal trigger rate {to f Hz}.
        """
        self._instr.write(f"TRAT {rate:f}")

    @isConfigured
    def getTriggerRate(self):
        """
        Set (query) the internal trigger rate {to f Hz}.
        """
        return self._instr.query(f"TRAT?")

    @isConfigured
    def setTriggerLevel(self, level):
        """
        Set (query) the trigger level for external triggers {to v}.
        """
        self._instr.write(f"TLVL {level:f}")

    @isConfigured
    def getTriggerLevel(self):
        """
        Set (query) the trigger level for external triggers {to v}.
        """
        return self._instr.query(f"TLVL?")

    @isConfigured
    def setAdvanedTriggerindMode(self, status):
        """
        Set (query) the advanced triggering enable register {to i}. If i is 0, advanced
        triggering is disabled. If i is 1 advanced triggering is enabled.
        """
        status = int(bool(status))
        self._instr.write(f"ADVT {status}")

    @isConfigured
    def getAdvanedTriggerindMode(self):
        """
        Set (query) the advanced triggering enable register {to i}. If i is 0, advanced
        triggering is disabled. If i is 1 advanced triggering is enabled.
        """
        return bool(int(self._instr.query(f"ADVT?")))

    @isConfigured
    def setChannelDelayRelative(self, channel:Channels, relaviteTo:Channels, delay_ns):
        """
        Set (query) the delay for channel c {to t relative to channel d}.
        Obs.: d is set to T0
        """
        channel = int(Channels(channel))
        relaviteTo = int(Channels(relaviteTo))
        self._instr.write(f"DLAY {channel},{relaviteTo},{delay_ns}e-9")

    @isConfigured
    def setChannelDelay(self, channel:Channels, delay_ns):
        """
        Set (query) the delay for channel c {to t relative to channel d}.
        Obs.: d is set to T0
        """
        channel = int(Channels(channel))
        self._instr.write(f"DLAY {channel},0,{delay_ns}e-9")

    @isConfigured
    def getChannelDelay(self, channel:Channels):
        """
        Set (query) the delay for channel c {to t relative to channel d}.
        Obs.: d is set to T0
        """
        channel = int(Channels(channel))
        return self._instr.query(f"DLAY?{channel},0")

    @isConfigured
    def setChannelAmplitude(self, channel:Outputs, amplitude):
        """
        Set (query) the amplitude for output b {to v}.
        """
        channel = int(Outputs(channel))
        self._instr.write(f"LAMP {channel},{amplitude:f}")

    @isConfigured
    def getChannelAmplitude(self, channel:Outputs):
        """
        Set (query) the amplitude for output b {to v}.
        """
        channel = int(Channels(channel))
        self._instr.write(f"LAMP?{channel}")

    @isConfigured
    def setChannelOffset(self, channel:Outputs, offset):
        """
        Set (query) the offset for output b {to v}.
        """
        channel = int(Outputs(channel))
        self._instr.write(f"LOFF {channel},{offset:f}")

    @isConfigured
    def getChannelOffset(self, channel:Outputs):
        """
        Set (query) the offset for output b {to v}.
        """
        channel = int(Channels(channel))
        self._instr.write(f"LOFF?{channel}")

    @isConfigured
    def setChannelPolarity(self, channel:Outputs, pol:LevelPolarity):
        """
        Set (query) the polarity for output b {to i}. If i is 1, the polarity is positive. If i is
        0, the polarity is negative.
        """
        channel = int(Outputs(channel))
        pol = int(LevelPolarity(pol))
        self._instr.write(f"LPOL {channel},{pol}")

    @isConfigured
    def getChannelPolarity(self, channel:Outputs):
        """
        Set (query) the polarity for output b {to i}. If i is 1, the polarity is positive. If i is
        0, the polarity is negative.
        """
        channel = int(Channels(channel))
        self._instr.write(f"LPOL?{channel}")


    @isConfigured
    def setPulseAB(self, delay, width = None, amplitude = None, offset = None, polarity = None, prescale = None):
        """The arguments are: delay, width, amplitude, offset, polarity, prescale
        delay's unit is nanoseconds
        width's unit is nanoseconds
        amplitude's unit is Volts
        offset's unit is Volts
        polarity can be 0 (negative polarity) or 1 (positive polarity)
        prescale must be 1 or greater
        """
        self._instr.write(f"DLAY 2,0,{delay}e-9")
        if not (width is None):
            self._instr.write(f"DLAY 3,2,{width}e-9")
        if not (amplitude is None):
            if (float(amplitude) < 0.5):
                amplitude = 0.5
            self._instr.write(f"LAMP 1,{amplitude}")
        if not (offset is None):
            self._instr.write(f"LOFF 1,{offset}")
        if not (polarity is None):
            self._instr.write(f"LPOL 1,{polarity}")
        if prescale is not None:
            self._instr.write(f"PRES 1,{prescale}")

    @isConfigured
    def setPulseCD(self, delay, width = None, amplitude = None, offset = None, polarity = None, prescale = None):
        """The arguments are: delay, width, amplitude, offset, polarity, prescale
        delay's unit is nanoseconds
        width's unit is nanoseconds
        amplitude's unit is Volts
        offset's unit is Volts
        polarity can be 0 (negative polarity) or 1 (positive polarity)
        prescale must be 1 or greater
        """
        self._instr.write(f"DLAY 4,0,{delay}e-9")
        if not (width is None):
            self._instr.write(f"DLAY 5,4,{width}e-9")
        if not (amplitude is None):
            if (float(amplitude) < 0.5):
                amplitude = 0.5
            self._instr.write(f"LAMP 2,{amplitude}")
        if not (offset is None):
            self._instr.write(f"LOFF 2,{offset}")
        if not (polarity is None):
            self._instr.write(f"LPOL 2,{polarity}")
        if prescale is not None:
            self._instr.write(f"PRES 2,{prescale}")

    @isConfigured
    def setPulseEF(self, delay, width = None, amplitude = None, offset = None, polarity = None, prescale = None):
        """The arguments are: delay, width, amplitude, offset, polarity, prescale
        delay's unit is nanoseconds
        width's unit is nanoseconds
        amplitude's unit is Volts
        offset's unit is Volts
        polarity can be 0 (negative polarity) or 1 (positive polarity)
        prescale must be 1 or greater
        """
        self._instr.write(f"DLAY 6,0,{delay}e-9")
        if not (width is None):
            self._instr.write(f"DLAY 7,6,{width}e-9")
        if not (amplitude is None):
            if (float(amplitude) < 0.5):
                amplitude = 0.5
            self._instr.write(f"LAMP 3,{amplitude}")
        if not (offset is None):
            self._instr.write(f"LOFF 3,{offset}")
        if not (polarity is None):
            self._instr.write(f"LPOL 3,{polarity}")
        if prescale is not None:
            self._instr.write(f"PRES 3,{prescale}")

    @isConfigured
    def setPulseGH(self, delay, width = None, amplitude = None, offset = None, polarity = None, prescale = None):
        """The arguments are: delay, width, amplitude, offset, polarity, prescale
        delay's unit is nanoseconds
        width's unit is nanoseconds
        amplitude's unit is Volts
        offset's unit is Volts
        polarity can be 0 (negative polarity) or 1 (positive polarity)
        prescale must be 1 or greater
        """
        self._instr.write(f"DLAY 8,0,{delay}e-9")
        if not (width is None):
            self._instr.write(f"DLAY 9,8,{width}e-9")
        if not (amplitude is None):
            if (float(amplitude) < 0.5):
                amplitude = 0.5
            self._instr.write(f"LAMP 4,{amplitude}")
        if not (offset is None):
            self._instr.write(f"LOFF 4,{offset}")
        if not (polarity is None):
            self._instr.write(f"LPOL 4,{polarity}")
        if prescale is not None:
            self._instr.write(f"PRES 4,{prescale}")

