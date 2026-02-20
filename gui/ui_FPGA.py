import os
import json
import time
import logging
import datetime

import pyqtgraph as pg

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
        self._applyVisualTheme()

        # Variables
        self.mapVariables()

        # GPIB
        self._fpga = SetFPGA.SetFPGA()

        # Signals, Slots and Settings
        self.setupSignalsAndSlots()
        self.setupSettings()

        # disable all controls
        self.setControlsState(False)

        # 
        self.criaPyqtgraph()

    def mapVariables(self):
        self.Counts = { "CountsA": self.CountsA, "CountsB": self.CountsB, "CountsC": self.CountsC, "CountsD": self.CountsD }
        vars = ["btnConnect", "ledConnected", "cbFpgaModel", "Counts", 
                "cbDacCTRL", "DacValueLow", "DacValueHigh",
                "btnStart", "spinBoxPasso", "spinBoxDelay"]
        self._widgets = Dummy("FPGA")
        for i in vars:
            widget = getattr(self, i)
            setattr(self._widgets, i, widget)

    def _applyVisualTheme(self):
        self.setObjectName("FPGAView")
        self.setAttribute(QtCore.Qt.WA_StyledBackground, True)
        self.setStyleSheet(
            "QWidget#FPGAView {"
            "background: qlineargradient(x1:0, y1:0, x2:1, y2:1,"
            "stop:0 rgba(2,12,24,255), stop:0.45 rgba(4,22,42,255), stop:1 rgba(2,10,20,255));"
            "}"
            "QGroupBox {"
            "border: 1px solid rgba(34, 116, 158, 170);"
            "border-radius: 10px;"
            "margin-top: 10px;"
            "padding-top: 10px;"
            "background: rgba(5, 18, 31, 170);"
            "color: rgba(200, 241, 255, 220);"
            "font-weight: 600;"
            "}"
            "QGroupBox::title {"
            "subcontrol-origin: margin;"
            "left: 10px;"
            "padding: 0 6px;"
            "color: rgba(118, 205, 255, 235);"
            "}"
            "QPushButton {"
            "background: rgba(9, 31, 49, 220);"
            "border: 1px solid rgba(47, 150, 205, 190);"
            "border-radius: 8px;"
            "padding: 5px 10px;"
            "color: rgba(214, 248, 255, 240);"
            "}"
            "QPushButton:hover {"
            "background: rgba(14, 43, 66, 235);"
            "border: 1px solid rgba(88, 210, 255, 235);"
            "}"
            "QPushButton:pressed {"
            "background: rgba(8, 24, 36, 245);"
            "}"
            "QLabel {"
            "color: rgba(205, 240, 255, 225);"
            "background: transparent;"
            "}"
            "QLineEdit, QSpinBox, QDoubleSpinBox, QComboBox {"
            "background: rgba(7, 23, 36, 225);"
            "border: 1px solid rgba(39, 123, 167, 190);"
            "border-radius: 6px;"
            "padding: 4px 6px;"
            "color: rgba(216, 248, 255, 240);"
            "selection-background-color: rgba(44, 154, 211, 220);"
            "}"
            "QLineEdit:focus, QSpinBox:focus, QDoubleSpinBox:focus, QComboBox:focus {"
            "border: 1px solid rgba(74, 222, 255, 245);"
            "}"
            "QComboBox QAbstractItemView {"
            "background: rgba(8, 24, 38, 245);"
            "border: 1px solid rgba(43, 133, 180, 220);"
            "selection-background-color: rgba(17, 54, 80, 240);"
            "}"
        )

    def setupSettings(self):
        self.path = self.name.replace(" ", "").lower() + "/"
        self._settings = QtCore.QSettings()

    def setupSignalsAndSlots(self):
        self.btnConnect.clicked.connect(self.cmdConnectInstrument)

        self.cbDacCTRL.currentTextChanged.connect(self.cmdDacCtrl)
        self.DacValueLow.valueChanged.connect(self.cmdDacChanged)
        self.DacValueHigh.valueChanged.connect(self.cmdDacChanged)

        self.btnStart.clicked.connect(self.cmdStartMeasurement)
        
        self._timer = QtCore.QTimer()
        self._timer.timeout.connect(self.slotGetCounts)
        self._timer.stop()

    def setControlsState(self, status:bool):
        status = bool(int(status))
        for i in range(1, 4):
            groupBox = getattr(self, f"groupBox_{i}")
            groupBox.setEnabled(status)

    def criaPyqtgraph(self):
        self.plot_x = []
        self.plot_y1 = []
        self.plot_y2 = []
        self.plot_y3 = []
        self.plot_y4 = []
        # pyqtgraph
        self.plot_graph = pg.PlotWidget()
        self.plot_graph.setBackground(QtGui.QColor(2, 12, 24))
        self.plot_graph.showAxes(True)
        self.plot_graph.setDefaultPadding(0)
        self.plot_graph.setContentsMargins(0, 0, 0, 0)
        self.plot_graph.showGrid(True, True, 0.22)
        self.plot_graph.addLegend()
        self.plot1 = self.plot_graph.plot(x=self.plot_x, y=self.plot_y1, pen=pg.mkPen("#35f2ff", width=2), name='A')
        self.plot2 = self.plot_graph.plot(x=self.plot_x, y=self.plot_y2, pen=pg.mkPen("#59ff9f", width=2), name='B')
        self.plot3 = self.plot_graph.plot(x=self.plot_x, y=self.plot_y3, pen=pg.mkPen("#6ea8ff", width=2), name='C')
        self.plot4 = self.plot_graph.plot(x=self.plot_x, y=self.plot_y4, pen=pg.mkPen("#ff4bd8", width=2), name='D')
        # add to layout
        self.layout().addWidget(self.plot_graph, 0, 1, 4, 1)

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

    def cmdStartMeasurement(self):
        obj = self.sender()
        if obj.text() == "&Start":
            obj.setText("&Stop")
            self.setControlsState(False)
            self.spinBoxPasso.setEnabled(False)
            self.spinBoxDelay.setEnabled(False)
            self.groupBox_3.setEnabled(True)
            # FPGA é trigada por qual CONTADOR?
            mode = self.cbDacCTRL.currentIndex()  # int
            valueLow = self.DacValueLow.value()   # int
            valueHigh = self.DacValueHigh.value() # int
            dacStep = self.spinBoxPasso.value() # dac --> Volts
            timeStep = self.spinBoxDelay.value() # segundos
            # Worker
            self.worker = Worker(self._fpga, dacStep, timeStep, mode, valueLow, valueHigh)
            # QThread
            self.thread = QtCore.QThread()
            # Move worker to the thread
            self.worker.moveToThread(self.thread)
            # Connect signals and slots
            self.thread.started.connect(self.worker.run)
            self.worker.finished.connect(self.thread.quit)
            self.worker.finished.connect(self.worker.deleteLater)
            self.thread.finished.connect(self.thread.deleteLater)
            # Start the thread
            self.thread.start()
            # Worker connect signals and slots
            self.worker.status.connect(self.cmdMedidaAtualizaValorMod)
            self.worker.plotdata.connect(self.cmdPlotData)
            self.thread.finished.connect(self.eventFinish)
        else:
            obj.setText("&Start")
            self.setControlsState(True)
            self.spinBoxPasso.setEnabled(True)
            self.spinBoxDelay.setEnabled(True)
            self.groupBox_3.setEnabled(True)
            # se existe uma thread worker.. queremos matar ela..
            try:
                self.worker.exit.emit()
            except:
                pass


    def eventFinish(self):
        self.btnStart.setText("&Start")
        self.setControlsState(True)
        self.spinBoxPasso.setEnabled(True)
        self.spinBoxDelay.setEnabled(True)
        self.groupBox_3.setEnabled(True)


    def cmdMedidaAtualizaValorMod(self, v:int):
        if self.cbDacCTRL.currentIndex() == 0:
            self.DacValueLow.setValue(v)
        else:
            self.DacValueHigh.setValue(v)

    def cmdPlotData(self, data):
        self.plot1.setData(x=data['x'], y=data['y1'])
        self.plot2.setData(x=data['x'], y=data['y2'])
        self.plot3.setData(x=data['x'], y=data['y3'])
        self.plot4.setData(x=data['x'], y=data['y4'])


class Worker(QtCore.QObject):
    finished = QtCore.pyqtSignal() # signal <---
    exit = QtCore.pyqtSignal() # slot --->
    status = QtCore.pyqtSignal(int) # signal <---
    plotdata = QtCore.pyqtSignal(object) # signal <---

    def __init__(self, fpga, dacStep, timeStep, mode, valueLow, valueHigh):
        super().__init__()

        self.fpga = fpga
        self.dacStep = dacStep
        self.timeStep = timeStep
        self.mode = mode
        self.valueLow = valueLow
        self.valueHigh = valueHigh
        self.filename = datetime.datetime.now().strftime("%Y.%m.%d-%Hh%Mm%Ss") + ".txt"

        self.i = 0
        self._exit = False
        self.exit.connect(self.exitFlag)

    def exitFlag(self):
        self._exit = True

    def run(self):
        if self.fpga.isOpen():
            self.fpga.ResetBoard()
        else:
            self.finished.emit()

        self.actualValue = 0

        self.data = {'x':[], 'y1':[], 'y2':[], 'y3':[], 'y4':[]}

        with open(self.filename, "w") as self.file:
            self.file.write("#Tensão de Repouso;Tensão de Modulação;Contagens A;Contagens B;Contagens C;Contagens D\n")
            while True:
                if self._exit:
                    break
                if self.actualValue > 4095:
                    break
                self.fazMedida()

        self.finished.emit()

    def fazMedida(self):
        self.status.emit( int(self.actualValue) )
        if self.mode == 0:
            dacValue = self.actualValue + (self.actualValue << 12) + (self.mode << 24)
        else:
            dacValue = self.valueLow + (self.actualValue << 12) + (self.mode << 24)
        self.fpga.SetDAC(dacValue)
        time.sleep(0.1)
        total = [0, 0, 0, 0]

        self.data['x'].append(self.actualValue)

        for i in range(self.timeStep):
            if self._exit:
                break
            time.sleep(1.0)
            c = self.fpga.GetCounts()
            for j in range(4):
                total[j] += int( c[j] )
                varDict = self.data.get(f"y{j+1}")
                varDict.append(c[j])

        self.file.write(f"{self.valueLow:4d};{self.actualValue:4d};{total[0]/self.timeStep:.2f};{total[1]/self.timeStep:.2f};{total[2]/self.timeStep:.2f};{total[3]/self.timeStep:.2f}\n")
        self.file.flush()
        self.actualValue += self.dacStep

        self.plotdata.emit(self.data)

