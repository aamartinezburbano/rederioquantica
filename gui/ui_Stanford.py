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
        #self.setControlsState(False)

        # self.cbxGPIB # QComboBox
        # self.btnConnect
        # self.btnClearStatus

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
        self.btnUpdate.clicked.connect(self.cmdUpdateStatus)
        self.btnUpdate.setShortcut("F5")


    def setControlsState(self, status:bool):
        status = bool(int(status))
        self.groupBox_Burst.setEnabled(status)
        self.groupBox_Channels.setEnabled(status)
        self.groupBox_Status.setEnabled(status)
        self.groupBox_Trigger.setEnabled(status)

    # -------------------------------------------------------------------------
    # Class Logic
    # -------------------------------------------------------------------------

    def cmdUpdateStatus(self, checked:bool):
        clicked = self.sender()
        print(clicked)
        print(f"Button Update Status clicked {checked}")



