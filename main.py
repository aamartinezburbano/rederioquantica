import os
import sys
import signal

from PyQt5 import QtCore, QtGui, QtWidgets

#from gui.mainwindow import MainWindow
from addons.splash import SplashScreen

# PyQt5
# Qt::ApplicationAttribute --> https://doc.qt.io/qt-6/qt.html
os.environ["QT_SCALE_FACTOR"] = "1"
os.environ["QT_ENABLE_HIGHDPI_SCALING"] = "1"
os.environ["QT_AUTO_SCREEN_SCALE_FACTOR"] = "1"
if hasattr(QtCore.Qt, "AA_UseStyleSheetPropagationInWidgetStyles"):
    QtWidgets.QApplication.setAttribute(QtCore.Qt.AA_UseStyleSheetPropagationInWidgetStyles, True)
if hasattr(QtCore.Qt, "AA_EnableHighDpiScaling"):
    QtWidgets.QApplication.setAttribute(QtCore.Qt.AA_EnableHighDpiScaling, True)
if hasattr(QtCore.Qt, "AA_UseHighDpiPixmaps"):
    QtWidgets.QApplication.setAttribute(QtCore.Qt.AA_UseHighDpiPixmaps, True)
if hasattr(QtCore.Qt, "AA_CompressHighFrequencyEvents"):
    QtWidgets.QApplication.setAttribute(QtCore.Qt.AA_CompressHighFrequencyEvents, True)

# Allow CTRL+C and/or SIGTERM to kill us
# by default PyQt blocks it otherwise..
signal.signal(signal.SIGINT, signal.SIG_DFL)
signal.signal(signal.SIGTERM, signal.SIG_DFL)

def main():
    app = QtWidgets.QApplication(sys.argv)
    app.setStyle('Fusion')

    from gui.images import icoPython
    app.setWindowIcon(icoPython.icon32)

    splash = SplashScreen()
    splash.show()

    #main = MainWindow()
    #main.show()

    sys.exit(app.exec_())

if __name__ == '__main__':
    main()
