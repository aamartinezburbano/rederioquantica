import logging
from pathlib import Path

from PyQt5 import QtCore, QtGui, QtWidgets, uic

from addons.console import ReplDock
from addons.messageLogger import QLogger

import core.appinfo as appinfo
from core.containers import Dummy
from core.utils import SvgConverter, addFont, setAppFont

# from gui.stylesheet import build

from gui.ui_SideBar import ui_SideBar
from gui.ui_Home import ui_Home
from gui.ui_ILX import ui_ILX
from gui.ui_FPGA import ui_FPGA
from gui.ui_Stanford import ui_Stanford
from gui.ui_OSA import ui_OSA
from gui.ui_Learning import ui_Learning

class MainWindow(QtWidgets.QMainWindow):
    companyName = appinfo.__companyName__
    softwareName = appinfo.__softwareName__
    version = appinfo.__version__
    uiName = appinfo.__uiName__

    def __init__(self):
        super().__init__()

        setAppFont(addFont("fonts/UbuntuMonoNerdFont-Regular.ttf"), 10)

        # QCoreApplication pointer to this window
        QtCore.QCoreApplication.instance().app = self
        self.QApplication = QtCore.QCoreApplication.instance()
        self.QApplication.setOrganizationName(self.companyName)
        self.QApplication.setOrganizationDomain(f"{self.companyName}.{self.softwareName}")
        self.QApplication.setApplicationName(self.softwareName)
        self.QApplication.setApplicationVersion(self.version)

        # Create variables
        self.myApp = Dummy("App")
        self.myApp.folder = Path().cwd()

        # Load UI
        uic.loadUi("gui/ui/main.ui", self)
        self.setCentralWidget(self.centralwidget)

        # Set Title, Icon, etc
        self.setWindowTitle(self.softwareName)
        self.setWindowIcon(SvgConverter("python.svg").getQIcon())

        # Setup
        self.setupGUI()
        self.setupSignalsSlots()
        self.setupQSettings()
        self.setupTheme()

        # Message Log
        logging.info("GUI initialized..")

        # Show Window
        self.show()


    def setupGUI(self):
        # ------------------------------------------------------------
        # BEGIN of CENTRAL WIDGET
        # ------------------------------------------------------------

        # contents -> stackedWidget
        self.contentsLayout = self.contents.layout()
        self.stackedWidget = QtWidgets.QStackedWidget(self.contents)
        self.contentsLayout.addWidget(self.stackedWidget, 0, 0, 1, 1)

        # ------------------------------------------------------------
        # END of CENTRAL WIDGET
        # ------------------------------------------------------------

        # ------------------------------------------------------------
        # BEGIN of SIDEBAR
        # ------------------------------------------------------------

        # Create SideBar
        self.myApp.sideBar = ui_SideBar(self.sideBar)

        self.myApp.sideBar.iconColor = [255, 255, 255, 255]

        # Home Widget
        self.myApp.HomePanel = ui_Home(self, "Home")
        self.stackedWidget.addWidget(self.myApp.HomePanel)
        sideBarButton = self.myApp.sideBar.addButton("Home", "Home", "ic_fluent_home_48_regular.svg", self.myApp.sideBar.iconColor, True, True, True)
        sideBarButton.toggled.connect( lambda : self.showCenterWidget(self.myApp.HomePanel) )

        # ILX
        self.myApp.ILXPanel = ui_ILX(self, "ILX")
        self.stackedWidget.addWidget(self.myApp.ILXPanel)
        sideBarButton = self.myApp.sideBar.addButton("ILX", "ILX", "ic_fluent_laser_tool_20_regular.svg", self.myApp.sideBar.iconColor, True, True, False)
        sideBarButton.toggled.connect( lambda : self.showCenterWidget(self.myApp.ILXPanel) )

        # Stanford 1
        self.myApp.Stanford1Panel = ui_Stanford(self, "Stanford 1")
        self.stackedWidget.addWidget(self.myApp.Stanford1Panel)
        sideBarButton = self.myApp.sideBar.addButton("Stanford 1", "Stanford 1", "ic_fluent_clock_toolbox_24_regular.svg", self.myApp.sideBar.iconColor, True, True, False)
        sideBarButton.toggled.connect( lambda : self.showCenterWidget(self.myApp.Stanford1Panel) )

        # Stanford 2
        self.myApp.Stanford2Panel = ui_Stanford(self, "Stanford 2")
        self.stackedWidget.addWidget(self.myApp.Stanford2Panel)
        sideBarButton = self.myApp.sideBar.addButton("Stanford 2", "Stanford 2", "ic_fluent_clock_toolbox_24_regular.svg", self.myApp.sideBar.iconColor, True, True, False)
        sideBarButton.toggled.connect( lambda : self.showCenterWidget(self.myApp.Stanford2Panel) )

        # FPGA
        self.myApp.FPGA = ui_FPGA(self, "FPGA")
        self.stackedWidget.addWidget(self.myApp.FPGA)
        sideBarButton = self.myApp.sideBar.addButton("FPGA", "FPGA", "ic_fluent_box_toolbox_24_regular.svg", self.myApp.sideBar.iconColor, True, True, False)
        sideBarButton.toggled.connect( lambda : self.showCenterWidget(self.myApp.FPGA) )

        # OSA
        self.myApp.OSA = ui_OSA(self, "OSA")
        self.stackedWidget.addWidget(self.myApp.OSA)
        sideBarButton = self.myApp.sideBar.addButton("OSA", "OSA", "ic_fluent_bezier_curve_square_20_regular.svg", self.myApp.sideBar.iconColor, True, True, False)
        sideBarButton.toggled.connect( lambda : self.showCenterWidget(self.myApp.OSA) )

        # Learning
        self.myApp.Learning = ui_Learning(self, "Learning")
        self.stackedWidget.addWidget(self.myApp.Learning)
        sideBarButton = self.myApp.sideBar.addButton("Learning", "Learning", "ic_fluent_info_48_regular.svg", self.myApp.sideBar.iconColor, True, True, False)
        sideBarButton.toggled.connect( lambda : self.showCenterWidget(self.myApp.Learning) )

        # add more buttons
        # add more buttons
        # add more buttons
        # add more buttons
        # add more buttons

        # Spacer
        self.myApp.sideBar.addSpacer(-1) # Expanding

        # StyleSheet
        styleSheetButton = self.myApp.sideBar.addButton("DarkMode", "Switch between light and dark mode", "ic_fluent_dark_theme_24_regular.svg", self.myApp.sideBar.iconColor, False, True, False)
        styleSheetButton.clicked.connect( self.setupDarkMode )
        self.darkModeButton = styleSheetButton
        
        # Spacer
        self.myApp.sideBar.addSpacer(20)

        # Message Log (Dock)
        self.myApp.logPanel = QLogger("Message Log", self)
        self.myApp.logPanel.setVisible(False)
        self.myApp.logPanel.setFloating(False)
        self.myApp.logPanel.setFeatures(QtWidgets.QDockWidget.NoDockWidgetFeatures) # DockWidgetClosable)
        self.addDockWidget(QtCore.Qt.BottomDockWidgetArea, self.myApp.logPanel)
        messageLogButton = self.myApp.sideBar.addButton("MessageLog", "Message Log", "ic_fluent_tasks_app_28_regular.svg", self.myApp.sideBar.iconColor, False, True, False)
        messageLogButton.toggled.connect( lambda status : [self.myApp.logPanel.setVisible( status ), self.myApp.logPanel.raise_() if status else None] )

        # IPython Console (Dock)
        self.myApp.consolePanel = ReplDock("Python Console", self, gui=self, myApp=self.myApp, QtCore=QtCore, QtGui=QtGui, QtWidgets=QtWidgets)
        self.myApp.consolePanel.push_vars({'self': self})
        self.myApp.consolePanel.setVisible(False)
        self.myApp.consolePanel.setFloating(False)
        # This makes the consolePanel to cannot be moved or floated!
        # Since this may hang the main event loop..
        self.myApp.consolePanel.setFeatures(QtWidgets.QDockWidget.NoDockWidgetFeatures) # DockWidgetClosable)
        self.addDockWidget(QtCore.Qt.BottomDockWidgetArea, self.myApp.consolePanel)
        pythonConsoleButton = self.myApp.sideBar.addButton("IPython", "IPython", "ic_fluent_code_24_regular.svg", self.myApp.sideBar.iconColor, False, True, False)
        pythonConsoleButton.toggled.connect( lambda status : [self.myApp.consolePanel.setVisible( status ), self.myApp.consolePanel.raise_() if status else None] )
        
        # Message Log + IPython Console
        self.tabifyDockWidget(self.myApp.logPanel, self.myApp.consolePanel)

        # About Button
        aboutButton = self.myApp.sideBar.addButton("About", "About", "ic_fluent_info_48_regular.svg", self.myApp.sideBar.iconColor, False, False, False)
        aboutButton.clicked.connect(self.showAbout)
        aboutButton.setShortcut("F12")

        # ------------------------------------------------------------
        # END of SIDEBAR
        # ------------------------------------------------------------


    def setupSignalsSlots(self):
        pass


    def setupQSettings(self):
        self._settings = QtCore.QSettings()
        self._settings.setValue("version", str(self.version))
        if self._settings.value("theme", "light") == "light":
            self._settings.setValue("theme", "light")
            self.darkModeButton.setChecked(False)
        else:
            self._settings.setValue("theme", "dark")
            self.darkModeButton.setChecked(True)


    def setupTheme(self):
        self.setupDarkMode()


    def setupDarkMode(self, state = None):
        app = QtCore.QCoreApplication.instance()
        appPalette = QtGui.QPalette()

        if state is None:
            if self._settings.value("theme", "light") == "light":
                state = False
            else:
                state = True

        if state:
            # base
            appPalette.setColor(QtGui.QPalette.WindowText, QtGui.QColor(180, 180, 180))
            appPalette.setColor(QtGui.QPalette.Button, QtGui.QColor(53, 53, 53))
            appPalette.setColor(QtGui.QPalette.Light, QtGui.QColor(180, 180, 180))
            appPalette.setColor(QtGui.QPalette.Midlight, QtGui.QColor(90, 90, 90))
            appPalette.setColor(QtGui.QPalette.Dark, QtGui.QColor(35, 35, 35))
            appPalette.setColor(QtGui.QPalette.Text, QtGui.QColor(180, 180, 180))
            appPalette.setColor(QtGui.QPalette.BrightText, QtGui.QColor(180, 180, 180))
            appPalette.setColor(QtGui.QPalette.ButtonText, QtGui.QColor(180, 180, 180))
            appPalette.setColor(QtGui.QPalette.Base, QtGui.QColor(42, 42, 42))
            appPalette.setColor(QtGui.QPalette.Window, QtGui.QColor(53, 53, 53))
            appPalette.setColor(QtGui.QPalette.Shadow, QtGui.QColor(20, 20, 20))
            appPalette.setColor(QtGui.QPalette.Highlight, QtGui.QColor(42, 130, 218))
            appPalette.setColor(QtGui.QPalette.HighlightedText, QtGui.QColor(180, 180, 180))
            appPalette.setColor(QtGui.QPalette.Link, QtGui.QColor(56, 252, 196))
            appPalette.setColor(QtGui.QPalette.AlternateBase, QtGui.QColor(66, 66, 66))
            appPalette.setColor(QtGui.QPalette.ToolTipBase, QtGui.QColor(53, 53, 53))
            appPalette.setColor(QtGui.QPalette.ToolTipText, QtGui.QColor(180, 180, 180))
            appPalette.setColor(QtGui.QPalette.LinkVisited, QtGui.QColor(80, 80, 80))
            # disabled
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.WindowText, QtGui.QColor(127, 127, 127))
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.Text, QtGui.QColor(127, 127, 127))
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.ButtonText, QtGui.QColor(127, 127, 127))
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.Highlight, QtGui.QColor(80, 80, 80))
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.HighlightedText, QtGui.QColor(127, 127, 127))
            # set theme
            self._settings.setValue("theme", "dark")
        else:
            # base
            appPalette.setColor(QtGui.QPalette.WindowText, QtGui.QColor(0, 0, 0))
            appPalette.setColor(QtGui.QPalette.Button, QtGui.QColor(240, 240, 240))
            appPalette.setColor(QtGui.QPalette.Light, QtGui.QColor(180, 180, 180))
            appPalette.setColor(QtGui.QPalette.Midlight, QtGui.QColor(200, 200, 200))
            appPalette.setColor(QtGui.QPalette.Dark, QtGui.QColor(225, 225, 225))
            appPalette.setColor(QtGui.QPalette.Text, QtGui.QColor(0, 0, 0))
            appPalette.setColor(QtGui.QPalette.BrightText, QtGui.QColor(0, 0, 0))
            appPalette.setColor(QtGui.QPalette.ButtonText, QtGui.QColor(0, 0, 0))
            appPalette.setColor(QtGui.QPalette.Base, QtGui.QColor(237, 237, 237))
            appPalette.setColor(QtGui.QPalette.Window, QtGui.QColor(240, 240, 240))
            appPalette.setColor(QtGui.QPalette.Shadow, QtGui.QColor(20, 20, 20))
            appPalette.setColor(QtGui.QPalette.Highlight, QtGui.QColor(76, 163, 224))
            appPalette.setColor(QtGui.QPalette.HighlightedText, QtGui.QColor(0, 0, 0))
            appPalette.setColor(QtGui.QPalette.Link, QtGui.QColor(0, 162, 232))
            appPalette.setColor(QtGui.QPalette.AlternateBase, QtGui.QColor(225, 225, 225))
            appPalette.setColor(QtGui.QPalette.ToolTipBase, QtGui.QColor(240, 240, 240))
            appPalette.setColor(QtGui.QPalette.ToolTipText, QtGui.QColor(0, 0, 0))
            appPalette.setColor(QtGui.QPalette.LinkVisited, QtGui.QColor(222, 222, 222))
            # disabled
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.WindowText, QtGui.QColor(115, 115, 115))
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.Text, QtGui.QColor(115, 115, 115))
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.ButtonText, QtGui.QColor(115, 115, 115))
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.Highlight, QtGui.QColor(190, 190, 190))
            appPalette.setColor(QtGui.QPalette.Disabled, QtGui.QPalette.HighlightedText, QtGui.QColor(115, 115, 115))
            # set theme
            self._settings.setValue("theme", "light")

        app.setPalette(appPalette)
        with open("gui/theme/style.qss", "r") as f:
            app.setStyleSheet(f.read())


    def closeEvent(self, event):
        reply = QtWidgets.QMessageBox.question(self, 'Message',
                    "Are you sure to quit?", QtWidgets.QMessageBox.StandardButton.Yes |
                    QtWidgets.QMessageBox.StandardButton.No, QtWidgets.QMessageBox.StandardButton.No)

        if reply == QtWidgets.QMessageBox.StandardButton.Yes:
            # deinit logger
            self.myApp.logPanel._detach()
            event.accept()
        else:
            event.ignore()

    def showCenterWidget(self, widget):
        self.topFrameRight.setText(f"| {widget.name.upper()}")
        self.stackedWidget.setCurrentWidget(widget)

    def showAbout(self):
        QtWidgets.QMessageBox.about(self, f"About {self.softwareName}",
                f"<p><b>{self.softwareName} version {self.version}</b></p>"
                "<p>This software uses PyQt5, PyQtGraph, PyVisa, NumPy and SciPy.</p>"
                "<p><small>Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the \"Software\"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:</small></p>"
                "<p><small>The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.</small></p>"
                "<p><small>THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.</small></p>"
                "<p><small><b>Copyright&copy; 2024 Felipe Calliari, Alan Franco</b></small></p>")
