import os
import sys
import time
from pathlib import Path

from datetime import datetime

from PyQt5 import QtCore, QtGui, QtWidgets, uic

from SetFPGA import SetFPGA
from log import logfile


class Worker(QtCore.QObject):
    finished = QtCore.pyqtSignal()
    exit = QtCore.pyqtSignal()
    dacValue = QtCore.pyqtSignal(int)
    progress = QtCore.pyqtSignal(list)
    status = QtCore.pyqtSignal(list)

    def __init__(self, fpga, tempoDeMedida, tempoEntreMedida, quantidadeDeMedidas):
        super().__init__()

        self.fpga = fpga
        self.tempoDeMedida = tempoDeMedida
        self.tempoEntreMedida = tempoEntreMedida
        self.quantidadeDeMedidas = quantidadeDeMedidas

        self.i = 0
        self._exit = False
        self.exit.connect(self.exitFlag)
        self.dacValue.connect(self.setDacValue)

        self.log = logfile("medidas")

    def setDacValue(self, value):
        self.fpga.SetDAC(value)

    def exitFlag(self):
        self._exit = True

    def run(self):
        if self.fpga.InitializeDevice():
            self.fpga.ResetBoard()
            self.fpga.SetConfiguration([1,1,1,1,1,1,1,1])
        else:
            print("Could not configure the FPGA")

        self.fpga.ResetBoard()
        self.fpga.GetCounts()
        if self.quantidadeDeMedidas <= 0:
            self.quantidadeDeMedidas = 1
            while True:
                self.fazMedida()
                if self._exit:
                    break
        else:
            for self.i in range(self.quantidadeDeMedidas):
                self.fazMedida()
                if self._exit:
                    break

        self.log.close()
        self.finished.emit()

    def fazMedida(self):
        self.fpga.ResetBoard()
        counts = self.fpga.GetCounts()
        for j in range(int(2*self.tempoDeMedida)):
            time.sleep(0.5)
            if self._exit:
                break

        counts = self.fpga.GetCounts()
        print(f"{datetime.now()}\t{counts[0]}\t{counts[1]}")
        self.log.newline(f"{datetime.now()},{counts[0]},{counts[1]}")
        self.log.flush()
        self.progress.emit(counts)
        self.status.emit([f"Medida {self.i+1:d} de {self.quantidadeDeMedidas:d}", 100*(self.i+1)/self.quantidadeDeMedidas])

        for j in range(int(2*self.tempoEntreMedida)):
            time.sleep(0.5)
            if self._exit:
                break


class MainWindow(QtWidgets.QMainWindow):
    def __init__(self):
        super().__init__()
        uic.loadUi("window.ui", self)

        # Variables
        self.counts = [self.lineEdit_A, self.lineEdit_B, self.lineEdit_C, self.lineEdit_D]

        # Etc
        self.fpga = SetFPGA()
        self.worker = None

        self.progressBar = QtWidgets.QProgressBar()
        self.progressBar.setGeometry(0, 0, 200, -1)
        self.progressBar.setValue(0)

        self.statusBar().showMessage("Esperando Start!")
        self.statusBar().addPermanentWidget(self.progressBar)

        self.pushButton_StartStop.clicked.connect(self.eventStartMeasurement)
        self.dac_spinBox.valueChanged.connect(self.eventDacChanged)

        self.show()

    def eventDacChanged(self, value):
        if self.worker is not None:
            print(f"Sending {self.dac_spinBox.value()}")
            self.worker.dacValue.emit(self.dac_spinBox.value())
        else:
            print("FPGA not programmed..")

    def eventStartMeasurement(self):
        if self.pushButton_StartStop.text() == "&Start":
            self.pushButton_StartStop.setText("&Stop")
            self.progressBar.setRange(0, 100)

            tempoDeMedida = float(self.spinBox_Tempo.value())
            tempoEntreMedida = float(self.spinBox_TempoEntreMedidas.value())
            quantidadeDeMedidas = int(self.spinBox_Quantidade.value())

            self.quantidadeDeMedidas = quantidadeDeMedidas

            print(f"tempoDeMedida = {tempoDeMedida}")
            print(f"quantidadeDeMedidas = {quantidadeDeMedidas}")

            self.thread = QtCore.QThread()
            # Step 3: Create a worker object
            self.worker = Worker(self.fpga, tempoDeMedida, tempoEntreMedida, quantidadeDeMedidas)
            # Step 4: Move worker to the thread
            self.worker.moveToThread(self.thread)
            # Step 5: Connect signals and slots
            self.thread.started.connect(self.worker.run)
            self.worker.finished.connect(self.thread.quit)
            self.worker.finished.connect(self.worker.deleteLater)
            self.thread.finished.connect(self.thread.deleteLater)
            
            # # Step 6: Start the thread
            self.thread.start()

            # Final resets
            self.worker.progress.connect(self.reportProgress)
            self.worker.status.connect(self.updateStatusBar)

            self.thread.finished.connect(
                lambda: self.eventFinish
            )
        else:
            try:
                self.worker.exit.emit()
            except:
                pass

            self.eventFinish()

            self.worker = None

    def eventFinish(self):
        self.progressBar.setRange(0, 100)
        self.progressBar.setValue(0)
        self.statusBar().showMessage("Esperando Start!")
        self.pushButton_StartStop.setText("&Start")


    def updateStatusBar(self, v):
        if self.quantidadeDeMedidas:
            self.statusBar().showMessage(v[0])
            self.progressBar.setRange(0, 100)
            self.progressBar.setValue(int(v[1]))
        else:
            self.statusBar().showMessage("Esperando Stop!")
            self.progressBar.setRange(0,0)


    def reportProgress(self, counts):
        for i in range(len(counts)):
            self.counts[i].setText(str(counts[i]))









if __name__ == '__main__':
    app = QtWidgets.QApplication(sys.argv)
    window = MainWindow()
    app.exec_()