import logging

from PyQt5 import QtCore, QtGui, QtWidgets, uic

from core.utils import SvgConverter
from instruments import laserILX


class ui_ILX(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        uic.loadUi("gui/ui/ILX.ui", self)