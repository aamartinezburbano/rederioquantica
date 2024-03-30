#!/usr/bin/python3

#from PyQt5.QtCore import (pyqtProperty, pyqtSignal, pyqtSlot, QPoint, QSize,
#        Qt, QTime, QTimer)
#from PyQt5.QtGui import QBrush, QColor, QPainter, QPen, QPolygon, QIcon
#from PyQt5.QtWidgets import QApplication, QWidget
#from PyQt5.QtDesigner import QPyDesignerCustomWidgetPlugin


from PyQt5 import QtCore, QtGui, QtWidgets, QtDesigner


class LedPlugin(QtDesigner.QPyDesignerCustomWidgetPlugin):
    def __init__(self, parent=None):
        super(LedPlugin, self).__init__(parent)
        self.initialized = False

    def initialize(self, core):
        if self.initialized:
            return
        self.initialized = True

    def isInitialized(self):
        return self.initialized

    def createWidget(self, parent):
        return LedWidget(parent)

    def name(self):
        return "LedWidget"

    def group(self):
        return "ICS Custom Widgets"

    def icon(self):
        return QtGui.QIcon()

    def toolTip(self):
        return ""

    def whatsThis(self):
        return ""

    def isContainer(self):
        return False

    # Returns an XML description of a custom widget instance that describes
    # default values for its properties. Each custom widget created by this
    # plugin will be configured using this description.
    # def domXml(self):
    #     return '<widget class="PyAnalogClock" name="analogClock">\n' \
    #            ' <property name="toolTip">\n' \
    #            '  <string>The current time</string>\n' \
    #            ' </property>\n' \
    #            ' <property name="whatsThis">\n' \
    #            '  <string>The analog clock widget displays the current ' \
    #            'time.</string>\n' \
    #            ' </property>\n' \
    #            '</widget>\n'

    def includeFile(self):
        return "ledwidget"
    

class LedWidget(QtWidgets.QWidget):
    def __init__(self, parent=None, colorOn=QtCore.Qt.green, colorOff=QtCore.Qt.red):
        super(LedWidget, self).__init__(parent)

        self._diamX = 0
        self._diamY = 0
        self._diameter = 20
        self._colorOn = colorOn
        self._colorOff = colorOff
        self._color = QtGui.QColor("red")
        self._alignment = QtCore.Qt.AlignCenter
        self._state = False
        self._flashing = False
        self._flashRate = 200

        self._timer = QtCore.QTimer()
        self._timer.timeout.connect(self.toggleState)

        self.setDiameter(self._diameter)

    def paintEvent(self, event):
        painter = QtGui.QPainter()
        x = 0
        y = 0
        if self._alignment & QtCore.Qt.AlignLeft:
            x = 0
        elif self._alignment & QtCore.Qt.AlignRight:
            x = self.width() - self._diameter
        elif self._alignment & QtCore.Qt.AlignHCenter:
            x = (self.width() - self._diameter) / 2
        elif self._alignment & QtCore.Qt.AlignJustify:
            x = 0

        if self._alignment & QtCore.Qt.AlignTop:
            y = 0
        elif self._alignment & QtCore.Qt.AlignBottom:
            y = self.height() - self._diameter
        elif self._alignment & QtCore.Qt.AlignVCenter:
            y = (self.height() - self._diameter) / 2

        gradient = QtGui.QRadialGradient(x + self._diameter / 2, y + self._diameter / 2,
                                         self._diameter * 0.4, self._diameter * 0.4, self._diameter * 0.4)
        gradient.setColorAt(0, QtCore.Qt.white)

        if self._state:
            color = self._colorOn
        else:
            color = self._colorOff

        gradient.setColorAt(1, color)

        painter.begin(self)
        brush = QtGui.QBrush(gradient)
        painter.setPen(color)
        painter.setRenderHint(QtGui.QPainter.Antialiasing, True)
        painter.setBrush(brush)
        painter.drawEllipse(int(x + 1), int(y + 1), self._diameter - 2, self._diameter - 2)

        if self._flashRate > 0 and self._flashing:
            self._timer.start(self._flashRate)
        else:
            self._timer.stop()

        painter.end()

    def minimumSizeHint(self):
        return QtCore.QSize(self._diameter, self._diameter)

    def sizeHint(self):
        return QtCore.QSize(self._diameter, self._diameter)

    def getDiameter(self):
        return self._diameter

    @QtCore.pyqtSlot(int)
    def setDiameter(self, value):
        self._diameter = value
        self.update()

    def getColorOn(self):
        return self._colorOn

    @QtCore.pyqtSlot(QtGui.QColor)
    def setColorOn(self, value):
        self._colorOn = value
        self.update()

    def getColorOff(self):
        return self._colorOff

    @QtCore.pyqtSlot(QtGui.QColor)
    def setColorOff(self, value):
        self._colorOff = value
        self.update()

    def getAlignment(self):
        return self._alignment

    @QtCore.pyqtSlot(QtCore.Qt.Alignment)
    def setAlignment(self, value):
        self._alignment = value
        self.update()

    def getState(self):
        return self._alignment

    @QtCore.pyqtSlot(bool)
    def setState(self, value):
        self._state = value
        self.update()

    @QtCore.pyqtSlot()
    def toggleState(self):
        self._state = not self._state
        self.update()

    def isFlashing(self):
        return self._flashing

    @QtCore.pyqtSlot(bool)
    def setFlashing(self, value):
        self._flashing = value
        self.update()

    def getFlashRate(self):
        return self._flashRate

    @QtCore.pyqtSlot(int)
    def setFlashRate(self, value):
        self._flashRate = value
        self.update()

    @QtCore.pyqtSlot()
    def startFlashing(self):
        self.setFlashing(True)

    @QtCore.pyqtSlot()
    def stopFlashing(self):
        self.setFlashing(False)

    diameter = QtCore.pyqtProperty(int, getDiameter, setDiameter)
    colorOn = QtCore.pyqtProperty(QtGui.QColor, getColorOn, setColorOn)
    colorOff = QtCore.pyqtProperty(QtGui.QColor, getColorOff, setColorOff)
    alignment = QtCore.pyqtProperty(QtCore.Qt.Alignment, getAlignment, setAlignment)
    state = QtCore.pyqtProperty(bool, getState, setState)
    flashing = QtCore.pyqtProperty(bool, isFlashing, setFlashing)
    flashRate = QtCore.pyqtProperty(int, getFlashRate, setFlashRate)


if __name__ == "__main__":
    import sys

    app = QtWidgets.QApplication(sys.argv)
    led = LedWidget()
    led.show()
    sys.exit(app.exec_())