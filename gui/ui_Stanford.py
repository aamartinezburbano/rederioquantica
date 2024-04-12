import logging

from PyQt5 import QtCore, QtGui, QtWidgets, uic

from core.containers import Dummy
from core.utils import SvgConverter
from instruments import stanford


class ui_Stanford(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        uic.loadUi("gui/ui/Stanford.ui", self)

        self.address = ""

        # Variables
        self.mapVariables()

        # GPIB
        self._instrument = stanford.Stanford()

        # Signals, Slots and Settings
        self.setupSignalsAndSlots()
        self.setupSettings()

        # disable all controls
        self.setControlsState(False)

        # set all leds to Off (red)
        self.ledConnected.setState(False)
        #self.ledConnected.setFlashRate(500)
        #self.ledConnected.setFlashing(True)

        self.ledStatusInterfaceError.setState(False)
        self.ledStatusInterfaceRemote.setState(False)
        self.ledStatusTimebaseError.setState(False)


    def mapVariables(self):
        self.Trigger = {
            'TriggerMode': self.cbxTriggerMode, # QComboBox
            'PrescaleFactor': self.sbxPrescaleFactor, # QSpinBox
            'TriggerLevel': self.sbxTriggerLevel, # QDoubleSpinBox
            'TriggerPeriod': self.sbxTriggerPeriod # QDoubleSpinBox
        }
        self.Burst = {
            'radioBurstOn': self.radioBurstOn, # QRadioButton
            'radioBurstOff': self.radioBurstOff, # QRadioButton
            'BurstFrequency': self.lblBurstFrequency, # QLabel
            'BurstCount': self.sbxBurstCount, # QSpinBox
            'BurstPeriod': self.sbxBurstPeriod # QSpinBox
        }
        self.Status = {
            "ledStatusInterfaceError": self.ledStatusInterfaceError,
            "ledStatusInterfaceRemote": self.ledStatusInterfaceRemote,
            "ledStatusTimebaseError": self.ledStatusTimebaseError
        }
        self.ChAB = {
            "Delay": self.DelayAB, # QLineEdit
            "Width": self.WidthAB, # QLineEdit
            "Amplitude": self.AmplitudeAB, # QDoubleSpinBox
            "Offset": self.OffsetAB, # QDoubleSpinBox
            "Polarity": self.PolarityAB, # QComboBox
            "Prescaler": self.PrescalerAB # QSpinBox
        }
        self.ChCD = {
            "Delay": self.DelayCD, # QLineEdit
            "Width": self.WidthCD, # QLineEdit
            "Amplitude": self.AmplitudeCD, # QDoubleSpinBox
            "Offset": self.OffsetCD, # QDoubleSpinBox
            "Polarity": self.PolarityCD, # QComboBox
            "Prescaler": self.PrescalerCD # QSpinBox
        }
        self.ChEF = {
            "Delay": self.DelayEF, # QLineEdit
            "Width": self.WidthEF, # QLineEdit
            "Amplitude": self.AmplitudeEF, # QDoubleSpinBox
            "Offset": self.OffsetEF, # QDoubleSpinBox
            "Polarity": self.PolarityEF, # QComboBox
            "Prescaler": self.PrescalerEF # QSpinBox
        }
        self.ChGH = {
            "Delay": self.DelayGH, # QLineEdit
            "Width": self.WidthGH, # QLineEdit
            "Amplitude": self.AmplitudeGH, # QDoubleSpinBox
            "Offset": self.OffsetGH, # QDoubleSpinBox
            "Polarity": self.PolarityGH, # QComboBox
            "Prescaler": self.PrescalerGH # QSpinBox
        }

        widgetName = ["btnConnect", "btnUpdate", "cbxDevices", "ledConnected",
                      "Trigger", "Burst", "Status", "ChAB", "ChCD", "ChEF", "ChGH"]

        self._widgets = Dummy("Stanford")        
        for i in widgetName:
            widget = getattr(self, i)
            setattr(self._widgets, i, widget)

        # Extra
        #   Add QRegExp to QLineEdits
        self.regEx = QtCore.QRegExp("[0-9]{11}")
        self.intValidator = QtGui.QRegExpValidator(self.regEx)
        for i in ["ChAB", "ChCD", "ChEF", "ChGH"]:
            ch = getattr(self._widgets, i)
            ch["Delay"].setValidator(self.intValidator)
            ch["Width"].setValidator(self.intValidator)

    def setupSettings(self):
        self.path = self.name.replace(" ", "").lower() + "/"
        self._settings = QtCore.QSettings()

    def setupSignalsAndSlots(self):
        self.btnConnect.clicked.connect(self.cmdConnectInstrument)
        self.btnUpdate.clicked.connect(self.cmdUpdateStatus)
        self.btnUpdate.setShortcut("F5")
        self.btnClearStatus.clicked.connect(self.cmdClearStatus)
        # Trigger
        self.cbxTriggerMode.currentIndexChanged.connect(self.cmdSetTriggerMode)
        self.sbxTriggerPeriod.valueChanged.connect(self.cmdSetTriggerPeriod)
        self.sbxPrescaleFactor.valueChanged.connect(self.cmdSetTriggerPrescaler)
        self.sbxTriggerLevel.valueChanged.connect(self.cmdSetTriggerLevel)
        # Burst
        self.radioBurstOn.toggled.connect(self.cmdSetBurstOnOff)
        self.radioBurstOff.toggled.connect(self.cmdSetBurstOnOff)
        self.sbxBurstCount.valueChanged.connect(self.cmdSetBurstCount)
        self.sbxBurstPeriod.valueChanged.connect(self.cmdSetBurstPeriod)
        # Channel's Delay
        self.DelayAB.textChanged.connect(self.cmdSetChannelABDelay)
        self.DelayCD.textChanged.connect(self.cmdSetChannelCDDelay)
        self.DelayEF.textChanged.connect(self.cmdSetChannelEFDelay)
        self.DelayGH.textChanged.connect(self.cmdSetChannelGHDelay)
        # Channel's Width
        self.WidthAB.textChanged.connect(self.cmdSetChannelABWidth)
        self.WidthCD.textChanged.connect(self.cmdSetChannelCDWidth)
        self.WidthEF.textChanged.connect(self.cmdSetChannelEFWidth)
        self.WidthGH.textChanged.connect(self.cmdSetChannelGHWidth)
        # Channel's Amplitude
        self.AmplitudeAB.valueChanged.connect(self.cmdSetChannelABAmplitude)
        self.AmplitudeCD.valueChanged.connect(self.cmdSetChannelCDAmplitude)
        self.AmplitudeEF.valueChanged.connect(self.cmdSetChannelEFAmplitude)
        self.AmplitudeGH.valueChanged.connect(self.cmdSetChannelGHAmplitude)
        # Channel's Offset
        self.OffsetAB.valueChanged.connect(self.cmdSetChannelABOffset)
        self.OffsetCD.valueChanged.connect(self.cmdSetChannelCDOffset)
        self.OffsetEF.valueChanged.connect(self.cmdSetChannelEFOffset)
        self.OffsetGH.valueChanged.connect(self.cmdSetChannelGHOffset)
        # Channel's Polarity (QComboBox)
        self.PolarityAB.currentIndexChanged.connect(self.cmdSetChannelABPolarity)
        self.PolarityCD.currentIndexChanged.connect(self.cmdSetChannelCDPolarity)
        self.PolarityEF.currentIndexChanged.connect(self.cmdSetChannelEFPolarity)
        self.PolarityGH.currentIndexChanged.connect(self.cmdSetChannelGHPolarity)
        # Channel's Prescaler
        self.PrescalerAB.valueChanged.connect(self.cmdSetChannelABPrescaler)
        self.PrescalerCD.valueChanged.connect(self.cmdSetChannelCDPrescaler)
        self.PrescalerEF.valueChanged.connect(self.cmdSetChannelEFPrescaler)
        self.PrescalerGH.valueChanged.connect(self.cmdSetChannelGHPrescaler)


    def setControlsState(self, status:bool):
        status = bool(int(status))
        self.groupBox_Burst.setEnabled(status)
        self.groupBox_Channels.setEnabled(status)
        self.groupBox_Status.setEnabled(status)
        self.groupBox_Trigger.setEnabled(status)

    # -------------------------------------------------------------------------
    # Class Logic
    # -------------------------------------------------------------------------

    def cmdConnectInstrument(self, checked:bool):
        # widget = self.sender()
        self.ledConnected.setState(False)
        self.setControlsState(False)

        self.address = self._widgets.cbxDevices.currentText()
        if not (self.address in ["", "Not found"]):
            self._instrument.connect(self.address)
        else:
            QtWidgets.QMessageBox.critical(self, "Connect to Stanford",
                                           "<b>Device not found..</b><p>Press F5 to update the list of GPIB devices..</p>", QtWidgets.QMessageBox.StandardButton.Ok, QtWidgets.QMessageBox.StandardButton.Ok)
            return
        
        if not self._instrument.isConnected():
            QtWidgets.QMessageBox.critical(self, "Connect to Stanford",
                                           "<b>Could not connect to this device..</b><p>Maybe it is not an Stanford DG645.</p><p>Press F5 to update the list of GPIB devices..</p>", QtWidgets.QMessageBox.StandardButton.Ok, QtWidgets.QMessageBox.StandardButton.Ok)
        else:
            logging.info(f"Stanford DG645 connected to {self.address}")
            self.ledConnected.setState(True)
            self.setControlsState(True)

    def cmdUpdateStatus(self, checked:bool):
        # widget = self.sender()
        #print(f"Button Update Status clicked {checked}")

        # Last device selected...
        self.address = self._widgets.cbxDevices.currentText()

        # Update GPIB list        
        listDevices = self._instrument.getGPIBdevices()
        self._widgets.cbxDevices.clear()
        if len(listDevices) == 0:
            self._widgets.cbxDevices.addItems(["Not found"])
        else:
            self._widgets.cbxDevices.addItems(listDevices)
        # if self.address in listDevices.. selected it!
        idx = self._widgets.cbxDevices.findText(str(self.address))
        if idx != -1:
            self._widgets.cbxDevices.setCurrentIndex(idx)

        # if connected.. update values?
        if self._instrument.isConnected():
            self.ledConnected.setState(True)
            self.setControlsState(True)
            self.cmdReadAllChannels()
        else:
            self.ledConnected.setState(False)
            self.setControlsState(False)

    def cmdClearStatus(self, checked:bool):
        if self._instrument.isConnected():
            self._instrument.clearStatus()

    def cmdSetTriggerMode(self, i:int):
        #widget = self.sender()
        #print( widget.currentText() )
        #trigger = stanford.TriggerSource(i)
        if self._instrument.isConnected():
            self._instrument.setTriggerSource(i)

    def cmdSetTriggerPeriod(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setTriggerRate(f)
    
    def cmdSetTriggerPrescaler(self, i:int): # QSpinBox
        if self._instrument.isConnected():
            self._instrument.setPrescale(stanford.Outputs.T0, i)

    def cmdSetTriggerLevel(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setTriggerLevel(f)
    
    def cmdSetBurstOnOff(self, checked:bool):
        if self._instrument.isConnected():
            if self.radioBurstOn.isChecked():
                self._instrument.setBurstMode(True)
            else:
                self._instrument.setBurstMode(False)

    def cmdSetBurstCount(self, i:int):
        if self._instrument.isConnected():
            self._instrument.setBurstCount(i)

    def cmdSetBurstPeriod(self, i:int):
        if self._instrument.isConnected():
            self._instrument.setBurstPeriod(i)
        freq = 1E9 / i
        freqmult = "Hz"
        if freq > 1000000:
            freq = freq / 1000000
            freqmult = "MHz"
        elif freq > 1000:
            freq = freq / 1000
            freqmult = "kHz"
        self.lblBurstFrequency.setText(f"{freq:.3f}")
        self.lblBurstFrequencyMult.setText(freqmult)

    def cmdSetChannelABDelay(self, t:str):
        if self._instrument.isConnected():
            self._instrument.setChannelDelay(stanford.Channels.A, t)

    def cmdSetChannelCDDelay(self, t:str):
        if self._instrument.isConnected():
            self._instrument.setChannelDelay(stanford.Channels.C, t)

    def cmdSetChannelEFDelay(self, t:str):
        if self._instrument.isConnected():
            self._instrument.setChannelDelay(stanford.Channels.E, t)

    def cmdSetChannelGHDelay(self, t:str):
        if self._instrument.isConnected():
            self._instrument.setChannelDelay(stanford.Channels.G, t)

    def cmdSetChannelABWidth(self, t:str):
        if self._instrument.isConnected():
            self._instrument.setChannelDelayRelative(stanford.Channels.B, stanford.Channels.A, t)

    def cmdSetChannelCDWidth(self, t:str):
        if self._instrument.isConnected():
            self._instrument.setChannelDelayRelative(stanford.Channels.D, stanford.Channels.C, t)

    def cmdSetChannelEFWidth(self, t:str):
        if self._instrument.isConnected():
            self._instrument.setChannelDelayRelative(stanford.Channels.F, stanford.Channels.E, t)

    def cmdSetChannelGHWidth(self, t:str):
        if self._instrument.isConnected():
            self._instrument.setChannelDelayRelative(stanford.Channels.H, stanford.Channels.G, t)

    def cmdSetChannelABAmplitude(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setChannelAmplitude(stanford.Outputs.AB, f)

    def cmdSetChannelCDAmplitude(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setChannelAmplitude(stanford.Outputs.CD, f)

    def cmdSetChannelEFAmplitude(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setChannelAmplitude(stanford.Outputs.EF, f)

    def cmdSetChannelGHAmplitude(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setChannelAmplitude(stanford.Outputs.GH, f)

    def cmdSetChannelABOffset(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setChannelOffset(stanford.Outputs.AB, f)

    def cmdSetChannelCDOffset(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setChannelOffset(stanford.Outputs.CD, f)

    def cmdSetChannelEFOffset(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setChannelOffset(stanford.Outputs.EF, f)

    def cmdSetChannelGHOffset(self, f:float): # QDoubleSpinBox
        if self._instrument.isConnected():
            self._instrument.setChannelOffset(stanford.Outputs.GH, f)

    def cmdSetChannelABPolarity(self, i:int):
        text = self.sender().currentText().lower()
        if text == "positive":
            polarity = stanford.LevelPolarity(1)
        else:
            polarity = stanford.LevelPolarity(0)
        if self._instrument.isConnected():
            self._instrument.setChannelPolarity(stanford.Outputs.AB, polarity)

    def cmdSetChannelCDPolarity(self, i:int):
        text = self.sender().currentText().lower()
        if text == "positive":
            polarity = stanford.LevelPolarity(1)
        else:
            polarity = stanford.LevelPolarity(0)
        if self._instrument.isConnected():
            self._instrument.setChannelPolarity(stanford.Outputs.CD, polarity)

    def cmdSetChannelEFPolarity(self, i:int):
        text = self.sender().currentText().lower()
        if text == "positive":
            polarity = stanford.LevelPolarity(1)
        else:
            polarity = stanford.LevelPolarity(0)
        if self._instrument.isConnected():
            self._instrument.setChannelPolarity(stanford.Outputs.EF, polarity)

    def cmdSetChannelGHPolarity(self, i:int):
        text = self.sender().currentText().lower()
        if text == "positive":
            polarity = stanford.LevelPolarity(1)
        else:
            polarity = stanford.LevelPolarity(0)
        if self._instrument.isConnected():
            self._instrument.setChannelPolarity(stanford.Outputs.GH, polarity)

    def cmdSetChannelABPrescaler(self, i:int):
        if self._instrument.isConnected():
            self._instrument.setPrescale(stanford.Outputs.AB, i)

    def cmdSetChannelCDPrescaler(self, i:int):
        if self._instrument.isConnected():
            self._instrument.setPrescale(stanford.Outputs.CD, i)

    def cmdSetChannelEFPrescaler(self, i:int):
        if self._instrument.isConnected():
            self._instrument.setPrescale(stanford.Outputs.EF, i)

    def cmdSetChannelGHPrescaler(self, i:int):
        if self._instrument.isConnected():
            self._instrument.setPrescale(stanford.Outputs.GH, i)

