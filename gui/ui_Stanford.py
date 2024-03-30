import logging

from PyQt5 import QtCore, QtGui, QtWidgets, uic

from core.utils import SvgConverter
from instruments import stanford


class ui_Stanford(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        uic.loadUi("gui/ui/Stanford.ui", self)

        self.ledConnected.setState(False)
        #self.ledConnected.setFlashRate(500)
        #self.ledConnected.setFlashing(True)

        self.regEx = QtCore.QRegExp("[0-9]{11}")
        self.intValidator = QtGui.QRegExpValidator(self.regEx)

        self.DelayAB.setValidator(self.intValidator)
        self.WidthAB.setValidator(self.intValidator)
        self.DelayCD.setValidator(self.intValidator)
        self.WidthCD.setValidator(self.intValidator)
        self.DelayEF.setValidator(self.intValidator)
        self.WidthEF.setValidator(self.intValidator)
        self.DelayGH.setValidator(self.intValidator)
        self.WidthGH.setValidator(self.intValidator)
        