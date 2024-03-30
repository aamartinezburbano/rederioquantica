import logging

from core.utils import SvgConverter

from PyQt5 import QtCore, QtGui, QtWidgets, uic


class ui_Home(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        uic.loadUi("gui/ui/HomeWidget.ui", self)

        self.label_Logo.setPixmap( SvgConverter( "QuantumCat.svg" ).getQPixmap(600, 200, [0, 0, 0, 140]) )
        self.label_SoftwareName.setText(f"{self.app.softwareName}")
        self.label_SoftwareName.setStyleSheet("color: rgba(0, 0, 0, 140)")