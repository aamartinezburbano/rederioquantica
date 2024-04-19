try:
    import ok
except:
    import fpga.python.ok as ok

import os
import shutil
import logging

from pathlib import Path


class TriggerOut:
    def __repr__(self):
        attrs="\n".join("   + {:20.20} = {!r}".format(k, v) for k, v in self.__dict__.items())
        return "{}\n{}\n".format("<TriggerOut>", attrs)


class SetFPGA:
    def __init__(self):
        self.xem = ok.okCFrontPanel()
        self.okErrorCode = {
              0: 'NoError',
             -1: 'Failed',
             -2: 'Timeout',
             -3: 'DoneNotHigh',
             -4: 'TransferError',
             -5: 'CommunicationError',
             -6: 'InvalidBitstream',
             -7: 'FileError',
             -8: 'DeviceNotOpen',
             -9: 'InvalidEndpoint',
            -10: 'InvalidBlockSize',
            -11: 'I2CRestrictedAddress',
            -12: 'I2CBitError',
            -13: 'I2CNack',
            -14: 'I2CUnknownStatus',
            -15: 'UnsupportedFeature',
            -16: 'FIFOUnderflow',
            -17: 'FIFOOverflow',
            -18: 'DataAlignmentError'
        }
        self.devInfo = None
        self.bitFile = None
        # estamos na pasta "fpga/python"
        self._dirname = Path(__file__).parent

    def _updateBitFile(self):
        self._projectFolder = self._dirname / ".." / self._model
        # existe uma pasta desse projeto em "fpga"? ex: "fpga/XEM6010"
        if self._projectFolder.is_dir():
            newBitFile = self._projectFolder / "main.bit"
            # existe um arquivo "main.bit"?
            if newBitFile.is_file():
                # se existe é uma versão mais nova, vamos copiar ela..
                if self.bitFile.is_file():
                    # vamos remover a versão antiga
                    os.remove(self.bitFile)
                # copiar a versão atualizada de "main.bit"
                shutil.move(newBitFile, self.bitFile)
                logging.info(f"FPGA Configuration Bit File update ({self.bitFile})..")
        else:
            # não existe.. warning?
            logging.warning(f"Project folder {self._projectFolder.absolute()} does not exists..")
            raise FileNotFoundError(f"Project folder {self._projectFolder.absolute()} does not exists..")

    def close(self):
        if self.xem.IsOpen():
            self.xem.close()

    def isOpen(self):
        return self.xem.IsOpen()

    def Configure(self, model):
        if model in ["XEM6010", "XEM6310"]:
            self._model = model
            self.bitFile = self._dirname / f"main_{model}.bit"
            # temos que verificar se esse arquivo existe antes de configurar..
            # mas, vamos verificar se existe uma versão atualizada do "main.bit"
            # e substituir a versão atual..
            self._updateBitFile()
            return self.InitializeDevice()
        else:
            logging.error(f"FPGA {model} does not exists..")
        
        return False

    def InitializeDevice(self):
        # Open the first device we find.
        if self.xem.NoError != self.xem.OpenBySerial(self.xem.GetSerialNumber()):
            logging.warning("A device could not be opened. Make sure the FPGA is connected to the computer and that it has no previous host (such as Front Panel).")
            return False

        # Get some general information about the device.
        self.devInfo = ok.okTDeviceInfo()
        if (self.xem.NoError != self.xem.GetDeviceInfo(self.devInfo)):
            logging.warning("Unable to retrieve device information.")
            return False
        
        logging.info(f"Connected to FPGA: {self.GetDeviceInfo()}")

        # Load Default PLL Configuration.
        self.xem.LoadDefaultPLLConfiguration()

        # Upload the configuration file.
        if self.bitFile is None:
            raise IOError("You must 'Configure' this class before running InitializeDevice..")
        else:
            if self.bitFile.is_file():
                if self.xem.NoError != self.xem.ConfigureFPGA(str(self.bitFile)):
                    logging.warning("FPGA configuration failed. Configuration file (.bit) not found. Make sure the file is in the specified directory.")
                    return False
        
        # Check for FrontPanel support in the FPGA configuration.
        if self.xem.IsFrontPanelEnabled() == False:
            logging.warning("FrontPanel support is not available. You are going to have to re-sinthesize your project and enable front panel by adding the OK library to the project. Good luck.")
            return False
        
        return self.xem.IsOpen()

    def GetDeviceInfo(self):
        if self.xem.IsOpen():
            return  f"\n" \
                    f"            Product: {self.devInfo.productName}\n" \
                    f"   Firmware version: {self.devInfo.deviceMajorVersion:d}.{self.devInfo.deviceMinorVersion:d}\n" \
                    f"      Serial Number: {self.devInfo.serialNumber}\n" \
                    f"          Device ID: {self.devInfo.deviceID}\n" \
                    f"          USB Speed: {self.devInfo.usbSpeed}\n" \
                    f"Front Panel Enabled: {self.devInfo.isFrontPanelEnabled}\n"

    # 0x00 WireIn
    def SetDAC(self, value):
        self.xem.SetWireInValue(0x00, int(value))
        self.xem.UpdateWireIns()

    # 0x20 WireOut
    def GetCounts(self):
        if self._model == "XEM6310":
            self.xem.UpdateWireOuts()
            counts = []
            for i in range(4):
                val = self.xem.GetWireOutValue(0x20 + i)
                counts.append(val)
            return counts
        
        elif self._model == "XEM6010":
            self.xem.UpdateWireOuts()
            counts = []
            for i in range(4):
                val = (self.xem.GetWireOutValue((0x20 + 2*i + 1)) << 16) + self.xem.GetWireOutValue((0x20 + 2*i))
                counts.append(val)
            return counts
        
        else:
            return []

    # 0x40 TriggerIn
    def ResetBoard(self):
        self.xem.ActivateTriggerIn(0x40,0)

    # 0x60 TriggerOut    
#    def TriggerOut(self):
#        self.xem.UpdateTriggerOuts()
#        t = TriggerOut()
#        t.Running        = self.xem.IsTriggered(0x60,0b0000000000000001)
#        t.Finished       = self.xem.IsTriggered(0x60,0b0000000000000010)
#        t.FifoOutHasData = self.xem.IsTriggered(0x60,0b0000000000000100)
#        t.FifoOutEmpty   = self.xem.IsTriggered(0x60,0b0000000000001000)
#        t.IterationCheck = self.xem.IsTriggered(0x60,0b0000010000000000)
#        return t

    # 0x80 PipeIn

    # 0xA0 PipeOut