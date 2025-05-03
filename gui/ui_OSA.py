import os
import json
import time
import logging
import datetime

import pyqtgraph as pg

from functools import wraps
from pathlib import Path

from PyQt5 import QtCore, QtGui, QtWidgets, uic

from core.containers import Dummy
from core.utils import SvgConverter
from instruments import OSA


class ui_OSA(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        uic.loadUi("gui/ui/OSA.ui", self)

        self.address = ""

        # Variables
        self.mapVariables()

        # QSettings - ~/.config/RRQ/Rede Rio Quântica.conf
        self.settings = QtCore.QSettings()
        
        # GPIB
        self._instrument = OSA.OSA()

        # Signals, Slots and Settings
        self.setupSignalsAndSlots()

        # disable all controls
        self.setControlsState(False)

        # set all leds to Off (red)
        self.ledConnected.setState(False)


    def mapVariables(self):
        widgetName = [
            "btnConnect", "cbxDevices", "ledConnected", "btnSave", "btnLoad", "btnUpdate",
            # Parameters
            "doubleSpinBox_StartWL", "doubleSpinBox_StopWL", 
            "doubleSpinBox_LogLevel", "doubleSpinBox_RefLevel", 
            "radioButton_AtnOn", "radioButton_AtnOff",
            "comboBox_Resolution", "comboBox_VBW", "comboBox_SamplingPoints", 
            "comboBox_PeakSearch", "pushButton_PeakSearch",
            "comboBox_DipSearch", "pushButton_DipSearch",
            # Measurement
            "radioButton_MemoryA", "radioButton_MemoryB",
            "comboBox_TraceSelect",
            "pushButton_Single", "pushButton_Repeat",
            "comboBox_AVT", "comboBox_AVS", "comboBox_SMT",
            # Save
            "pushButton_SaveA", "pushButton_SaveB", "pushButton_SaveAB"
        ]
        self._widgets = Dummy("OSA")
        for i in widgetName:
            widget = getattr(self, i)
            setattr(self._widgets, i, widget)


    def save_settings(self):
        # Allow the user to choose the settings file to load
        fileName, _ = QtWidgets.QFileDialog.getSaveFileName(self, "Salvar Configurações", "", "Config Files (*.conf)")
        if not fileName:
            return 
        
        # Add .conf extension if not present
        if not fileName.endswith(".conf"):
            fileName += ".conf"

        # Configure QSettings to load from the chosen file
        settings = QtCore.QSettings(fileName, QtCore.QSettings.IniFormat)

        # Map widgets
        self.mapVariables()

        # Iterate over widget groups
        for group_name, group_widgets in self._widgets.__dict__.items():
            if isinstance(group_widgets, dict):  # Check if the item is a dictionary
                for widget_name, widget in group_widgets.items():
                    # Save different types of widgets appropriately
                    if isinstance(widget, QtWidgets.QComboBox):
                        settings.setValue(f'{group_name}/{widget_name}', widget.currentIndex())
                    elif isinstance(widget, (QtWidgets.QSpinBox, QtWidgets.QDoubleSpinBox)):
                        settings.setValue(f'{group_name}/{widget_name}', widget.value())
                    elif isinstance(widget, QtWidgets.QLineEdit):
                        settings.setValue(f'{group_name}/{widget_name}', widget.text())
                    elif isinstance(widget, QtWidgets.QRadioButton):
                        settings.setValue(f'{group_name}/{widget_name}', widget.isChecked())

        QMessageBox.information(self, "Settings", "Settings saved successfully!")


    def load_settings(self):
        # Allow the user to choose the settings file to load
        fileName, _ = QtWidgets.QFileDialog.getOpenFileName(self, "Load Settings", "", "Config Files (*.conf)")
        if not fileName:
            return 

        # Check if the file actually exists
        if not os.path.exists(fileName):
            QMessageBox.warning(self, "Settings", "Configuration file not found.")
            return

        # Configure QSettings to load from the chosen file
        settings = QtCore.QSettings(fileName, QtCore.QSettings.IniFormat)

        # Map widgets
        self.mapVariables()

        # Load config for each channel
        for group_name, group_widgets in self._widgets.__dict__.items():
            if isinstance(group_widgets, dict):
                for widget_name, widget in group_widgets.items():
                    # Load values for each widget type
                    if isinstance(widget, QtWidgets.QComboBox):
                        index = settings.value(f'{group_name}/{widget_name}', 0, type=int)
                        widget.setCurrentIndex(index)
                    elif isinstance(widget, (QtWidgets.QSpinBox, QtWidgets.QDoubleSpinBox)):
                        value = settings.value(f'{group_name}/{widget_name}', 0, type=int)
                        widget.setValue(value)
                    elif isinstance(widget, QtWidgets.QLineEdit):
                        text = settings.value(f'{group_name}/{widget_name}', "")
                        widget.setText(text)
                    elif isinstance(widget, QtWidgets.QRadioButton):
                        checked = settings.value(f'{group_name}/{widget_name}', False, type=bool)
                        widget.setChecked(checked)

        QMessageBox.information(self, "Settings", "Settings loaded successfully!")


    def setupSignalsAndSlots(self):
        # QSettings
        self.path = self.name.replace(" ", "").lower() + "/"
        self._settings = QtCore.QSettings()
        # Verifica alteracoes
        self._changes = {}
        self._configured = False
        # Cria o temporizador para atraso no envio dos comandos
        self.timer = QtCore.QTimer(self)
        self.timer.setSingleShot(True)
        self.timer.timeout.connect(self.cmdUpdateEverything)

        # PyQtGraph
        self.plot_x = []
        self.plot_y1 = []
        self.plot_y2 = []
        color = self.palette().color(QtGui.QPalette.Window)
        self.plot_graph.setBackground(color)
        self.plot_graph.showAxes(True)
        self.plot_graph.setDefaultPadding(0)
        self.plot_graph.setContentsMargins(10, 10, 10, 10)
        self.plot_graph.showGrid(True, True, 0.1)
        self.plot_graph.addLegend()
        self.plot_graph.setBackground(QtGui.QColor(0, 0, 0, 128))
        self.plot1 = self.plot_graph.plot(x=self.plot_x, y=self.plot_y1, pen='y', name='A')
        self.plot2 = self.plot_graph.plot(x=self.plot_x, y=self.plot_y2, pen='g', name='B')

        # Connect/save/load
        self.btnConnect.clicked.connect(self.cmdConnectInstrument)
        self.btnUpdate.clicked.connect(self.cmdUpdateStatus)
        self.btnUpdate.setShortcut("F5")
        self.btnSave.clicked.connect(self.save_settings)
        self.btnLoad.clicked.connect(self.load_settings)
        # Parameters
        self.pushButton_DipSearch.setIcon(SvgConverter("ic_fluent_arrow_exit_20_regular.svg").getQIcon(color=[0, 0, 0, 160]))
        self.pushButton_PeakSearch.setIcon(SvgConverter("ic_fluent_arrow_exit_20_regular.svg").getQIcon(color=[0, 0, 0, 160]))

            # "doubleSpinBox_StartWL", "doubleSpinBox_StopWL", 
            # "doubleSpinBox_LogLevel", "doubleSpinBox_RefLevel", 
            # "radioButton_AtnOn", "radioButton_AtnOff",
            # "comboBox_Resolution", "comboBox_VBW", "comboBox_SamplingPoints", 
            # "comboBox_PeakSearch", "pushButton_PeakSearch",
            # "comboBox_DipSearch", "pushButton_DipSearch",
            # # Measurement
            # "radioButton_MemoryA", "radioButton_MemoryB",
            # "comboBox_TraceSelect",
            # "pushButton_Single", "pushButton_Repeat",
            # "comboBox_AVT", "comboBox_AVS", "comboBox_SMT"
            # "pushButton_SaveA", "pushButton_SaveB", "pushButton_SaveAB"

        self.doubleSpinBox_StartWL.valueChanged.connect(self.cmdProcessChanges)
        self.doubleSpinBox_StopWL.valueChanged.connect(self.cmdProcessChanges)
        self.doubleSpinBox_LogLevel.valueChanged.connect(self.cmdProcessChanges)
        self.doubleSpinBox_RefLevel.valueChanged.connect(self.cmdProcessChanges)

        self.radioButton_AtnOn.toggled.connect(self.cmdProcessChanges)
        #self.radioButton_AtnOff.toggled.connect(self.cmdProcessChanges)
        self.radioButton_MemoryA.toggled.connect(self.cmdProcessChanges)
        #self.radioButton_MemoryB.toggled.connect(self.cmdProcessChanges)

        self.comboBox_Resolution.currentIndexChanged.connect(self.cmdProcessChanges)
        self.comboBox_VBW.currentIndexChanged.connect(self.cmdProcessChanges)
        self.comboBox_SamplingPoints.currentIndexChanged.connect(self.cmdProcessChanges)
        self.comboBox_TraceSelect.currentIndexChanged.connect(self.cmdProcessChanges)
        self.comboBox_AVT.currentIndexChanged.connect(self.cmdProcessChanges)
        self.comboBox_AVS.currentIndexChanged.connect(self.cmdProcessChanges)
        self.comboBox_SMT.currentIndexChanged.connect(self.cmdProcessChanges)

        #self.comboBox_PeakSearch.currentIndexChanged
        #self.comboBox_DipSearch.currentIndexChanged
        self.pushButton_PeakSearch.clicked.connect(self.cmdProcessChanges)
        self.pushButton_DipSearch.clicked.connect(self.cmdProcessChanges)

        self.pushButton_Single.clicked.connect(self.cmdSingle)
        self.pushButton_Repeat.clicked.connect(self.cmdSweep)
        self.pushButton_SaveA.clicked.connect(self.cmdProcessChanges)
        self.pushButton_SaveB.clicked.connect(self.cmdProcessChanges)
        self.pushButton_SaveAB.clicked.connect(self.cmdProcessChanges)


    def setControlsState(self, status:bool):
        status = bool(int(status))
        self.groupBox_Parameters.setEnabled(status)
        self.groupBox_Measurement.setEnabled(status)


    def getSaveFileName(self):
        # getSaveFileName(
        #     QWidget *parent = nullptr,
        #     const QString &caption = QString(),
        #     const QString &dir = QString(),
        #     const QString &filter = QString(),
        #     QString *selectedFilter = nullptr,
        #     QFileDialog::Options options = Options())
        save_folder = Path().cwd() / "medidas"
        if not save_folder.is_dir():
            save_folder.mkdir()
        # get filename
        fileName, ext = QtWidgets.QFileDialog.getSaveFileName(self, "Salvar Arquivo", str(save_folder), "Text files (*.txt);;CSV files (*.csv)")
        if not fileName:
            return None
        # append extension
        if ext == "Text files (*.txt)":
            if not (".txt" in fileName):
                fileName = fileName + ".txt"
        else: #elif ext == "CSV files (*.csv)":
            if not (".csv" in fileName):
                fileName = fileName + ".csv"
        return fileName


    # -------------------------------------------------------------------------
    # Class Logic
    # -------------------------------------------------------------------------


    def cmdConnectInstrument(self, checked:bool):
        self._configured = False
        # widget = self.sender()
        self.ledConnected.setState(False)
        self.setControlsState(False)

        self.address = self._widgets.cbxDevices.currentText()
        self.address = self.address[self.address.find("[")+1:-1]
        if not (self.address in ["", "Not found"]):
            self._instrument.connect(self.address)
        else:
            QtWidgets.QMessageBox.critical(self, "Connect to MS9710B",
                                           "<b>Device not found..</b><p>Press F5 to update the list of GPIB devices..</p>",
                                           QtWidgets.QMessageBox.StandardButton.Ok, QtWidgets.QMessageBox.StandardButton.Ok)
            return
        
        if not self._instrument.isConnected:
            QtWidgets.QMessageBox.critical(self, "Connect to MS9710B",
                                           "<b>Could not connect to this device..</b><p>Maybe it is not an Anritsu MS9710B.</p><p>Press F5 to update the list of GPIB devices..</p>",
                                           QtWidgets.QMessageBox.StandardButton.Ok, QtWidgets.QMessageBox.StandardButton.Ok)
        else:
            logging.info(f"Anritsu MS9710B connected at {self.address}")
            self.ledConnected.setState(True)
            self.setControlsState(True)
            self.cmdUpdateEverything()


    def cmdUpdateStatus(self, checked:bool):
        # widget = self.sender()
        #print(f"Button Update Status clicked {checked}")

        # Last device selected...
        self.address = self._widgets.cbxDevices.currentText()

        # Update GPIB list        
        listDevices = []

        listDevicesEx = self._instrument.list_devices_ex
        for key, value in listDevicesEx.items():
            listDevices.append(f"{value} [{key}]")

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
        if self._instrument.isConnected:
            self.ledConnected.setState(True)
            self.setControlsState(True)
            self.cmdUpdateEverything()
        else:
            self.ledConnected.setState(False)
            self.setControlsState(False)


    def cmdSingle(self):
        if not self._configured:
            if self.radioButton_MemoryA.isChecked():
                self._instrument.Memory_Select = "A"
            else:
                self._instrument.Memory_Select = "B"
            if self.radioButton_AtnOn.isChecked():
                self._instrument.Level_Opt_Att = "ON"
            else:
                self._instrument.Level_Opt_Att = "OFF"
            self._instrument.Wavelength_Start = self.doubleSpinBox_StartWL.value()
            self._instrument.Wavelength_Stop = self.doubleSpinBox_StopWL.value()
            self._instrument.Level_Log_Scale = self.doubleSpinBox_LogLevel.value()
            self._instrument.Level_Ref_Level = self.doubleSpinBox_RefLevel.value()
            self._instrument.Resolution_Res = self.comboBox_Resolution.currentText()
            self._instrument.VBW = self.comboBox_VBW.currentText()
            self._instrument.Sampling_Points = self.comboBox_SamplingPoints.currentText()
            self._instrument.Trace_Select = self.comboBox_TraceSelect.currentText()
            self._instrument.Average_Point_Average = self.comboBox_AVT.currentText()
            self._instrument.Average_Sweep_Average = self.comboBox_AVS.currentText()
            self._instrument.Average_Smooth = self.comboBox_SMT.currentText()
            self._configured = True

        self._widgets.pushButton_Single.setEnabled(False)
        self._widgets.pushButton_Repeat.setEnabled(False)
        memory = "A" if self.radioButton_MemoryA.isChecked() else "B"
        trace = self.comboBox_TraceSelect.currentText()
        self._instrument.Sweep_Single
        self.createThread(True, memory, trace, False)


    def cmdSweep(self):
        if not self._configured:
            if self.radioButton_MemoryA.isChecked():
                self._instrument.Memory_Select = "A"
            else:
                self._instrument.Memory_Select = "B"
            if self.radioButton_AtnOn.isChecked():
                self._instrument.Level_Opt_Att = "ON"
            else:
                self._instrument.Level_Opt_Att = "OFF"
            self._instrument.Wavelength_Start = self.doubleSpinBox_StartWL.value()
            self._instrument.Wavelength_Stop = self.doubleSpinBox_StopWL.value()
            self._instrument.Level_Log_Scale = self.doubleSpinBox_LogLevel.value()
            self._instrument.Level_Ref_Level = self.doubleSpinBox_RefLevel.value()
            self._instrument.Resolution_Res = self.comboBox_Resolution.currentText()
            self._instrument.VBW = self.comboBox_VBW.currentText()
            self._instrument.Sampling_Points = self.comboBox_SamplingPoints.currentText()
            self._instrument.Trace_Select = self.comboBox_TraceSelect.currentText()
            self._instrument.Average_Point_Average = self.comboBox_AVT.currentText()
            self._instrument.Average_Sweep_Average = self.comboBox_AVS.currentText()
            self._instrument.Average_Smooth = self.comboBox_SMT.currentText()
            self._configured = True

        obj = self._widgets.pushButton_Repeat
        memory = "A" if self.radioButton_MemoryA.isChecked() else "B"
        trace = self.comboBox_TraceSelect.currentText()
        if obj.text() == "Repeat":
            self._widgets.pushButton_Single.setEnabled(False)
            obj.setText("Stop")
            self._instrument.Sweep_Repeat
            # create thread    v
            self.createThread(True, memory, trace, True)
        else:
            self._widgets.pushButton_Single.setEnabled(True)
            obj.setText("Repeat")
            self._instrument.Sweep_Stop
            # kill thread      v
            self.createThread(False, memory, trace, True)


    def cmdUpdateEverything(self):
        print("Processando mudancas!!!")
        if self._instrument.isConnected == False:
            print("Aborting..")
            return

        # Envia comandos para o instrumento com base nas mudanças registradas
        for element, value in self._changes.items():
            if   element == "radioButton_MemoryA":
                self._instrument.Memory_Select = "A"
            elif element == "radioButton_MemoryA":
                self._instrument.Memory_Select = "B"
            elif element == "radioButton_AtnOn":
                if value == True:
                    self._instrument.Level_Opt_Att = "ON"
                else:
                    self._instrument.Level_Opt_Att = "OFF"
            elif element == "doubleSpinBox_StartWL":
                self._instrument.Wavelength_Start = value
            elif element == "doubleSpinBox_StopWL":
                self._instrument.Wavelength_Stop = value
            elif element == "doubleSpinBox_LogLevel":
                self._instrument.Level_Log_Scale = value
            elif element == "doubleSpinBox_RefLevel":
                self._instrument.Level_Ref_Level = value
            elif element == "comboBox_Resolution":
                self._instrument.Resolution_Res = value
            elif element == "comboBox_VBW":
                self._instrument.VBW = value
            elif element == "comboBox_SamplingPoints":
                self._instrument.Sampling_Points = value
            elif element == "comboBox_TraceSelect":
                self._instrument.Trace_Select = value
            elif element == "comboBox_AVT":
                self._instrument.Average_Point_Average = value
            elif element == "comboBox_AVS":
                self._instrument.Average_Sweep_Average = value
            elif element == "comboBox_SMT":
                self._instrument.Average_Smooth = value

            # Buttons
            elif element == "pushButton_PeakSearch":
                self._instrument.Peak_Search = self.comboBox_PeakSearch.currentText()
            elif element == "pushButton_DipSearch":
                self._instrument.Dip_Search = self.comboBox_DipSearch.currentText()
            elif element == "pushButton_SaveA":
                fileName = self.getSaveFileName()
                if not (fileName is None):
                    self._instrument.save_Data_Channel(fileName, "A")
            elif element == "pushButton_SaveB":
                fileName = self.getSaveFileName()
                if not (fileName is None):
                    self._instrument.save_Data_Channel(fileName, "B")
            elif element == "pushButton_SaveAB":
                fileName = self.getSaveFileName()
                if not (fileName is None):
                    self._instrument.save_Data_Channel(fileName, "AB")

        # Limpa o dicionário de mudanças após enviar os comandos
        self._changes.clear()


    def cmdPlotData(self, data):
        #if self.comboBox_TraceSelect.currentText() == "A":
        if self.radioButton_MemoryA.isChecked():
            self.plot1.setData(x=data['x1'], y=data['y1'])
        else:
            self.plot2.setData(x=data['x2'], y=data['y2'])
        self.plot_graph.autoRange()


    def eventFinish(self):
        obj = self._widgets.pushButton_Single
        obj.setEnabled(True)
        obj = self._widgets.pushButton_Repeat
        obj.setEnabled(True)
        obj.setText("Repeat")


    def createThread(self, status, memory, trace, repeat):
        if bool(status) == True:
            # se existe uma thread worker.. queremos matar ela..
            try:
                self.worker.exit.emit()
            except:
                pass

            # Worker
            self.worker = Worker(self._instrument, memory, trace, repeat)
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
            self.worker.plotdata.connect(self.cmdPlotData)
            self.thread.finished.connect(self.eventFinish)
        else:
            # se existe uma thread worker.. queremos matar ela..
            try:
                self.worker.exit.emit()
            except:
                pass


    def cmdProcessChanges(self):
        sender = self.sender()
        widget_name = sender.objectName()
        # Verifica o tipo do widget e registra a mudança no dicionário
        if isinstance(sender, QtWidgets.QComboBox):
            self._changes[widget_name] = sender.currentText()
        elif isinstance(sender, QtWidgets.QSpinBox):
            self._changes[widget_name] = sender.value()
        elif isinstance(sender, QtWidgets.QDoubleSpinBox):
            self._changes[widget_name] = sender.value()
        elif isinstance(sender, QtWidgets.QRadioButton):
            self._changes[widget_name] = sender.isChecked()
        elif isinstance(sender, QtWidgets.QPushButton):
            self._changes[widget_name] = 'button_pressed'
        elif isinstance(sender, QtWidgets.QLineEdit):
            self._changes[widget_name] = sender.text()
        # Reinicia o temporizador toda vez que há uma interação do usuário
        if "pushButton" in widget_name:
            #self.timer.start(1) # 1 msec
            print("No Timer!!!")
            self.cmdUpdateEverything()
        else:
            print("Ativando Timer!!!")
            self.timer.start(500) # 1000 msec















class Worker(QtCore.QObject):
    finished = QtCore.pyqtSignal() # signal <---
    exit = QtCore.pyqtSignal() # slot --->
    status = QtCore.pyqtSignal(int) # signal <---
    plotdata = QtCore.pyqtSignal(object) # signal <---

    def __init__(self, inst, memory, trace, repeat=False):
        super().__init__()
        self.inst = inst
        self.memory = memory
        self.trace = trace
        self.repeat = repeat
        self._exit = False
        self.exit.connect(self.exitFlag)

    def exitFlag(self):
        self._exit = True

    def run(self):
        self.data = {'x1':[], 'x2':[], 'y1':[], 'y2':[]}

        logging.info("<Thread> Start")
        print(f"{self.inst.isConnected=}")
        if self.inst.isConnected == False:
            self.finished.emit()
            return

        if self.memory == "A":
            self.inst.Memory_Select = "A"
        else:
            self.inst.Memory_Select = "B"

        print(f"{self.repeat=}")
        if self.repeat == True:
            logging.info("<Thread> Repeat")
            #while True:
            #    if self._exit:
            #        break
            #    self.fazMedida()
        else:
            logging.info("<Thread> Single")
            self.inst.Sweep_Single
            self.fazMedida()

        logging.info("<Thread> End")
        self.finished.emit()

    def fazMedida(self):
        # [x, y, type="LIN"|"LOG"]
        measuring = self.inst.Measuring
        while (measuring != 0):
            if self._exit:
                return
            time.sleep(0.5)
            measuring = self.inst.Measuring

        if self._exit:
            return

        if self.memory == "A":
            measurement = self.inst.Memory_Data_DBA
            self.data['x1'] = measurement[0]
            self.data['y1'] = measurement[1]
        else:
            measurement = self.inst.Memory_Data_DBB
            self.data['x2'] = measurement[0]
            self.data['y2'] = measurement[1]

        self.plotdata.emit(self.data)
