import ok

import os
import shutil

from pathlib import Path

class SetFPGA:
    def __init__(self):
        folder = Path(__file__).parent
        filename = folder / ".." / "XEM6010" / "main.bit"
        if filename.is_file():
            print(f"New main.bit!")
            currentBit = Path(Path(__file__).parent / "main.bit")
            if currentBit.is_file():
                os.remove(currentBit)
            shutil.move(filename, currentBit)

    def InitializeDevice(self):
        self.xem = ok.okCFrontPanel()
        if self.xem.NoError != self.xem.OpenBySerial(self.xem.GetSerialNumber()):
            print(1)
            return False
        self.xem.LoadDefaultPLLConfiguration()
        if self.xem.NoError != self.xem.ConfigureFPGA("main.bit"):
            print(2)
            return False
        if self.xem.IsFrontPanelEnabled() == False:
            print(3)
            return False
        return True

    def ResetBoard(self):
        self.xem.ActivateTriggerIn(0x40,0)

    def GetCounts(self):
        self.xem.UpdateWireOuts()
        counts = []
        for i in range(4):
            val = (self.xem.GetWireOutValue((0x20 + 2*i + 1)) << 16) + self.xem.GetWireOutValue((0x20 + 2*i))
            counts.append(val)
        return counts

    def SetDAC(self, value):
        self.xem.SetWireInValue(0, int(value))
        self.xem.UpdateWireIns()

    def SetConfiguration(self, config):
        ## Configures all PC-OTDR parameters:
            ## - Tau A                     (0x00)
            ## - Delta T A                 (0x01)
            ## - Tau B                     (0x02)
            ## - Delta T B                 (0x03)
            ## - Tau C                     (0x04)
            ## - Delta T C                 (0x05)
            ## - Tau D                     (0x06)
            ## - Delta T D                 (0x07)
        for i in range(len(config)):
            self.xem.SetWireInValue(i, int(hex(config[i]),16))
        self.xem.UpdateWireIns()

    # ## FIFO
    # def ResetBoardFifo(self):
    #     self.xem.ActivateTriggerIn(0x40,1)

    # def UnloadFifo(self):
    #     self.xem.ActivateTriggerIn(0x40,2)

    # def PositiveReadAck(self):
    #     self.xem.ActivateTriggerIn(0x40,3)

    # def UnloadConfirmation(self):
    #     self.xem.ActivateTriggerIn(0x40,4)

    # def GetPipeLength(self):
    #     self.xem.UpdateWireOuts()
    #     return self.xem.GetWireOutValue(0x2F)

    # def BoardWriteReady(self):
    #     self.xem.UpdateTriggerOuts()
    #     return self.xem.IsTriggered(0x60,0x01)

    # def ReadFromBoard(self, pipe_length):
    #     data_out = bytearray(pipe_length)
    #     self.xem.ReadFromPipeOut(0xA0, data_out)
    #     return data_out
