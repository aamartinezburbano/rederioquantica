import logging
import json

from PyQt5.QtWidgets import QMessageBox
from PyQt5 import QtCore, QtGui, QtWidgets, uic

from core.containers import Dummy
from core.utils import SvgConverter
from instruments import laserILX


class ui_ILX(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        uic.loadUi("gui/ui/ILX_2.ui", self)

        self.address = ""

        # Connect Save and Load buttons
        self.ILX_ButtonSave.clicked.connect(self.save_settings)
        self.ILX_ButtonLoad.clicked.connect(self.load_settings)

        # Variables
        self.mapVariables()

        # GPIB
        self._instrument = laserILX.ILX_Lightwave()

        # Signals, Slots and Settings
        self.setupSignalsAndSlots()
        self.setupSettings()

        # disable all controls
        self.setControlsState(False)

    def mapVariables(self):
        self.Ch1 = { "btnChOn": self.btn_Ch1On, "btnChOff": self.btn_Ch1Off, "led": self.led_Ch1, "power": self.powerCh1, "wl": self.wlCh1 }
        self.Ch2 = { "btnChOn": self.btn_Ch2On, "btnChOff": self.btn_Ch2Off, "led": self.led_Ch2, "power": self.powerCh2, "wl": self.wlCh2 }
        self.Ch3 = { "btnChOn": self.btn_Ch3On, "btnChOff": self.btn_Ch3Off, "led": self.led_Ch3, "power": self.powerCh3, "wl": self.wlCh3 }
        self.Ch4 = { "btnChOn": self.btn_Ch4On, "btnChOff": self.btn_Ch4Off, "led": self.led_Ch4, "power": self.powerCh4, "wl": self.wlCh4 }
        self.Ch5 = { "btnChOn": self.btn_Ch5On, "btnChOff": self.btn_Ch5Off, "led": self.led_Ch5, "power": self.powerCh5, "wl": self.wlCh5 }
        self.Ch6 = { "btnChOn": self.btn_Ch6On, "btnChOff": self.btn_Ch6Off, "led": self.led_Ch6, "power": self.powerCh6, "wl": self.wlCh6 }
        self.Ch7 = { "btnChOn": self.btn_Ch7On, "btnChOff": self.btn_Ch7Off, "led": self.led_Ch7, "power": self.powerCh7, "wl": self.wlCh7 }
        self.Ch8 = { "btnChOn": self.btn_Ch8On, "btnChOff": self.btn_Ch8Off, "led": self.led_Ch8, "power": self.powerCh8, "wl": self.wlCh8 }

        vars = ["btnConnect", "btnUpdate", "cbxDevices", "ledConnected",
                "Ch1", "Ch2", "Ch3", "Ch4", "Ch5", "Ch6", "Ch7", "Ch8"]
        
        self._widgets = Dummy("Laser")
        for i in vars:
            widget = getattr(self, i)
            setattr(self._widgets, i, widget)

    def setupSettings(self):
        self.path = self.name.replace(" ", "").lower() + "/"
        self._settings = QtCore.QSettings()

    def setupSignalsAndSlots(self):
        self.btnConnect.clicked.connect(self.cmdConnectInstrument)
        self.btnUpdate.clicked.connect(self.cmdUpdateStatus)
        self.btnUpdate.setShortcut("F5")
        # btn On/Off
        for idx in range(1, 9):
            channel = getattr(self._widgets, f"Ch{idx}")
            channel["btnChOn"].setObjectName(f"Ch_{idx}_On")
            channel["btnChOn"].clicked.connect(self.cmdTurnOnOffChannel)
            channel["btnChOff"].setObjectName(f"Ch_{idx}_Off")
            channel["btnChOff"].clicked.connect(self.cmdTurnOnOffChannel)
            channel["power"].setObjectName(f"Power_{idx}")
            channel["power"].valueChanged.connect(self.cmdPowerChanged)
            channel["wl"].setObjectName(f"Wavelength_{idx}")
            channel["wl"].valueChanged.connect(self.cmdWavelengthChanged)

    def setControlsState(self, status:bool):
        status = bool(int(status))
        for i in range(1, 9):
            groupBox = getattr(self, f"groupBox_{i}")
            groupBox.setEnabled(status)

    # -------------------------------------------------------------------------
    # Class Logic
    # -------------------------------------------------------------------------

    def cmdConnectInstrument(self, checked:bool):
        # obj = self.sender()
        self.ledConnected.setState(False)
        self.setControlsState(False)

        self.address = self._widgets.cbxDevices.currentText()
        if not (self.address in ["", "Not found"]):
            self._instrument.connect(self.address)
        else:
            QtWidgets.QMessageBox.critical(self, "Connect to ILX Laser device",
                                           "<b>Device not found..</b><p>Press F5 to update the list of GPIB devices..</p>", QtWidgets.QMessageBox.StandardButton.Ok, QtWidgets.QMessageBox.StandardButton.Ok)
            return
        
        if not self._instrument.isConnected():
            QtWidgets.QMessageBox.critical(self, "Connect to ILX Laser device",
                                           "<b>Could not connect to this device..</b><p>Maybe it is not an ILX Lightwave 7900.</p><p>Press F5 to update the list of GPIB devices..</p>", QtWidgets.QMessageBox.StandardButton.Ok, QtWidgets.QMessageBox.StandardButton.Ok)
        else:
            logging.info(f"ILX connected to {self.address}")
            self.ledConnected.setState(True)
            self.setControlsState(True)
            self.cmdReadAllChannels()

    def cmdUpdateStatus(self, checked:bool):
        # clicked = self.sender()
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

    def cmdReadAllChannels(self):
        for idx in range(1, 9):
            ret = self._instrument.getOutput(idx) # (CH, OUT, PW, WL)
            channel = getattr(self._widgets, f"Ch{idx}")
            if ret[1] == "ON":
                channel["led"].setState(True)
            else:
                channel["led"].setState(False)
            channel["power"].setValue(ret[2])
            channel["wl"].setValue(ret[3])

    def cmdTurnOnOffChannel(self, checked:bool):
        clicked = self.sender()
        name = clicked.objectName().split("_")
        state = True if name[2].lower() == "on" else False
        chan = int(name[1])
        obj = getattr(self._widgets, f"Ch{chan}")
        power = obj["power"].value()
        wavelength = obj["wl"].value()
        # Select channel
        self._instrument.setChannel(chan)
        # Set then read -> power
        self._instrument.setPower(power)
        obj["power"].setValue( float(self._instrument.getPower()) )
        # Set then read -> wavelength
        self._instrument.setWavelength(wavelength)
        obj["wl"].setValue( float(self._instrument.getWavelength()) )

        if state:
            logging.info(f"ILX: Channel {chan} turned On  with {power:5.2f} dBm at {wavelength:7.2f} nm")
            self._instrument.setStatus(True)
        else:
            logging.info(f"ILX: Channel {chan} turned Off with {power:5.2f} dBm at {wavelength:7.2f} nm")
            self._instrument.setStatus(False)

        # led
        if self._instrument.getStatus() > 0:
            obj["led"].setState(True)
        else:
            obj["led"].setState(False)

    def cmdPowerChanged(self, value:float):
        obj = self.sender()
        name = obj.objectName().split("_")
        chan = int(name[1])
        # Select channel
        self._instrument.setChannel(chan)
        # Set then read -> power
        self._instrument.setPower(value)
        power = float(self._instrument.getPower())
        obj.setValue(power)
        logging.info(f"ILX: Channel {chan} set power to {power:5.2f} dBm")

    def cmdWavelengthChanged(self, value:float):
        obj = self.sender()
        name = obj.objectName().split("_")
        chan = int(name[1])
        # Select channel
        self._instrument.setChannel(chan)
        # Set then read -> wavelength
        self._instrument.setWavelength(value)
        wavelength = float(self._instrument.getWavelength())
        obj.setValue(wavelength)
        logging.info(f"ILX: Channel {chan} set wavelength to {wavelength:7.2f} nm")

    def save_settings(self):
        settings = {
            'channel1': {
                'power': self.powerCh1.text(),
                'wavelength': self.wlCh1.text(),
            },
            'channel2': {
                'power': self.powerCh2.text(),
                'wavelength': self.wlCh2.text(),
            },
            'channel3': {
                'power': self.powerCh3.text(),
                'wavelength': self.wlCh3.text(),
            },
            'channel4': {
                'power': self.powerCh4.text(),
                'wavelength': self.wlCh4.text(),
            },
            'channel5': {
                'power': self.powerCh5.text(),
                'wavelength': self.wlCh5.text(),
            },
            'channel6': {
                'power': self.powerCh6.text(),
                'wavelength': self.wlCh6.text(),
            },
            'channel7': {
                'power': self.powerCh7.text(),
                'wavelength': self.wlCh7.text(),
            },
            'channel8': {
                'power': self.powerCh8.text(),
                'wavelength': self.wlCh8.text(),
            },
        }
        with open('settings_ILX1.json', 'w') as f:
            json.dump(settings, f)
        QMessageBox.information(self, 'Settings', 'Settings saved successfully!')

    def load_settings(self):
        try:
            with open('settings_ILX1.json', 'r') as f:
                settings = json.load(f)
            self.powerCh1.setValue(float(settings['channel1']['power'].replace(',', '.')))
            self.wlCh1.setValue(float(settings['channel1']['wavelength'].replace(',', '.')))
            self.powerCh2.setValue(float(settings['channel2']['power'].replace(',', '.')))
            self.wlCh2.setValue(float(settings['channel2']['wavelength'].replace(',', '.')))
            self.powerCh3.setValue(float(settings['channel3']['power'].replace(',', '.')))
            self.wlCh3.setValue(float(settings['channel3']['wavelength'].replace(',', '.')))
            self.powerCh4.setValue(float(settings['channel4']['power'].replace(',', '.')))
            self.wlCh4.setValue(float(settings['channel4']['wavelength'].replace(',', '.')))
            self.powerCh5.setValue(float(settings['channel5']['power'].replace(',', '.')))
            self.wlCh5.setValue(float(settings['channel5']['wavelength'].replace(',', '.')))
            self.powerCh6.setValue(float(settings['channel6']['power'].replace(',', '.')))
            self.wlCh6.setValue(float(settings['channel6']['wavelength'].replace(',', '.')))
            self.powerCh7.setValue(float(settings['channel7']['power'].replace(',', '.')))
            self.wlCh7.setValue(float(settings['channel7']['wavelength'].replace(',', '.')))
            self.powerCh8.setValue(float(settings['channel8']['power'].replace(',', '.')))
            self.wlCh8.setValue(float(settings['channel8']['wavelength'].replace(',', '.')))

            QMessageBox.information(self, 'Settings', 'Settings loaded successfully!')
        except Exception as e:
            QMessageBox.critical(self, 'Error', f'Failed to load settings: {str(e)}')
