import logging
import json
import os

from PyQt5 import QtCore, QtGui, QtWidgets, uic

from core.containers import Dummy
from core.utils import SvgConverter
from fpga.python import SetFPGA


class ui_FPGA(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        uic.loadUi("gui/ui/FPGA.ui", self)

        # Variables
        self.mapVariables()

        # GPIB
        self._fpga = SetFPGA.SetFPGA()

        # Signals, Slots and Settings
        self.setupSignalsAndSlots()
        self.setupSettings()

        # disable all controls
        self.setControlsState(False)

    def mapVariables(self):
        self.Counts = { "CountsA": self.CountsA, "CountsB": self.CountsB, "CountsC": self.CountsC, "CountsD": self.CountsD }
        vars = ["btnConnect", "ledConnected", "cbFpgaModel", "Counts", 
                "cbDacCTRL", "DacValueLow", "DacValueHigh"]
        self._widgets = Dummy("FPGA")
        for i in vars:
            widget = getattr(self, i)
            setattr(self._widgets, i, widget)

    def setupSettings(self):
        self.path = self.name.replace(" ", "").lower() + "/"
        self._settings = QtCore.QSettings()

    def setupSignalsAndSlots(self):
        self.btnConnect.clicked.connect(self.cmdConnectInstrument)

        self.cbDacCTRL.currentTextChanged.connect(self.cmdDacCtrl)
        self.DacValueLow.valueChanged.connect(self.cmdDacChanged)
        self.DacValueHigh.valueChanged.connect(self.cmdDacChanged)
        
        self._timer = QtCore.QTimer()
        self._timer.timeout.connect(self.slotGetCounts)
        self._timer.stop()

    def setControlsState(self, status:bool):
        status = bool(int(status))
        for i in range(1, 3):
            groupBox = getattr(self, f"groupBox_{i}")
            groupBox.setEnabled(status)

    # -------------------------------------------------------------------------
    # Class Logic
    # -------------------------------------------------------------------------

    def cmdConnectInstrument(self, checked:bool):
        obj = self.sender()
        if obj.text() == "&Connect":
            self.ledConnected.setState(False)
            self.setControlsState(False)
            self._timer.stop()

            self.model = self._widgets.cbFpgaModel.currentText()
            if self._fpga.Configure(self.model):
                self._fpga.ResetBoard()

            if not self._fpga.isOpen():
                QtWidgets.QMessageBox.critical(self, "Connect to FPGA",
                    f"<b>Could not connect to this FPGA {self.model}..</b>" \
                    f"<p>Check if the power source and the USB cable are connected.</p>",
                    QtWidgets.QMessageBox.StandardButton.Ok, QtWidgets.QMessageBox.StandardButton.Ok)
            else:
                logging.info(f"FPGA connected {self.model}")
                self.ledConnected.setState(True)
                self.setControlsState(True)
                self._timer.start(1000)
                obj.setText("&Disconnect")
        else:
            obj.setText("&Connect")
            self.ledConnected.setState(False)
            self.setControlsState(False)
            self._timer.stop()
            #self._fpga.close()

    def cmdDacCtrl(self, text:str):
        mode = self.cbDacCTRL.currentText()
        if mode == "Independent":
            self.DacTextLow.setText("Value")
            self.DacValueLow.setVisible(True)
            self.DacTextHigh.setVisible(False)
            self.DacValueHigh.setVisible(False)
        else:
            self.DacTextLow.setText("Low")
            self.DacValueLow.setVisible(True)
            self.DacTextHigh.setVisible(True)
            self.DacValueHigh.setVisible(True)

    def cmdDacChanged(self, value:int):
        if self._fpga.isOpen():
            mode = self.cbDacCTRL.currentIndex()  # int
            valueLow = self.DacValueLow.value()   # int
            valueHigh = self.DacValueHigh.value() # int

            logging.info(f"FPGA setting DAC value to: Low = {valueLow * 3.3/4096:.2f}V and High = {valueHigh * 3.3/4096:.2f}V" )
            dacValue = valueLow + (valueHigh << 12) + (mode << 24)
            print(f"{dacValue:10d} - {bin(dacValue)[2:]}")
            self._fpga.SetDAC(dacValue)

    @QtCore.pyqtSlot()
    def slotGetCounts(self):
        if self._fpga.isOpen():
            c = self._fpga.GetCounts()
            c = [str(i) for i in c]
            self.CountsA.setText(c[0])
            self.CountsB.setText(c[1])
            self.CountsC.setText(c[2])
            self.CountsD.setText(c[3])