import random

from core.utils import SvgConverter

from PyQt5 import QtCore, QtGui, QtWidgets, uic


class ui_Home(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        uic.loadUi("gui/ui/HomeWidget.ui", self)

        self._gridSpacing = 28
        self._stars = []
        self._buildHud()
        self._startBootAnimation()

    def _buildHud(self):
        self.setAutoFillBackground(False)

        self.label_Logo.setPixmap(SvgConverter("QuantumCat.svg").getQPixmap(520, 180, [55, 165, 255, 210]))
        self.label_SoftwareName.setText("REDE <span style='color:#35a5ff;'>RIO</span> QUANTICA")
        self.label_SoftwareName.setTextFormat(QtCore.Qt.RichText)
        self.label_SoftwareName.setStyleSheet(
            "QLabel {"
            "color: #ecf7ff;"
            "font-size: 42px;"
            "font-weight: 800;"
            "letter-spacing: 4px;"
            "background: transparent;"
            "}"
        )

        self.gridLayout.setContentsMargins(36, 24, 36, 26)
        self.gridLayout.setHorizontalSpacing(8)
        self.gridLayout.setVerticalSpacing(8)

        self.subtitle = QtWidgets.QLabel("LABORATORIO DE TECNOLOGIAS QUANTICAS")
        self.subtitle.setAlignment(QtCore.Qt.AlignHCenter | QtCore.Qt.AlignTop)
        self.subtitle.setStyleSheet(
            "QLabel {"
            "color: rgba(124, 194, 255, 210);"
            "font-size: 13px;"
            "letter-spacing: 5px;"
            "background: transparent;"
            "}"
        )
        self.gridLayout.addWidget(self.subtitle, 6, 0)

        self.tagline = QtWidgets.QLabel("QUANTUM KEY DISTRIBUTION   |   QKD CONTROL CENTER   |   V0.3.1")
        self.tagline.setAlignment(QtCore.Qt.AlignHCenter | QtCore.Qt.AlignTop)
        self.tagline.setStyleSheet(
            "QLabel {"
            "color: rgba(92, 162, 220, 195);"
            "font-size: 11px;"
            "letter-spacing: 4px;"
            "background: transparent;"
            "}"
        )
        self.gridLayout.addWidget(self.tagline, 7, 0)

        self.statusLabel = QtWidgets.QLabel("SISTEMA PRONTO")
        self.statusLabel.setAlignment(QtCore.Qt.AlignHCenter | QtCore.Qt.AlignBottom)
        self.statusLabel.setStyleSheet(
            "QLabel {"
            "color: #12e7b5;"
            "font-size: 12px;"
            "font-weight: 700;"
            "letter-spacing: 3px;"
            "background: transparent;"
            "}"
        )
        self.gridLayout.addWidget(self.statusLabel, 8, 0)

        self.statusBar = QtWidgets.QProgressBar()
        self.statusBar.setRange(0, 100)
        self.statusBar.setValue(0)
        self.statusBar.setTextVisible(False)
        self.statusBar.setFixedHeight(8)
        self.statusBar.setStyleSheet(
            "QProgressBar {"
            "background: rgba(7, 28, 44, 180);"
            "border: 1px solid rgba(39, 121, 163, 180);"
            "border-radius: 3px;"
            "}"
            "QProgressBar::chunk {"
            "background: qlineargradient(x1:0, y1:0, x2:1, y2:0,"
            "stop:0 rgba(0, 228, 255, 255), stop:1 rgba(140, 96, 255, 255));"
            "}"
        )
        self.gridLayout.addWidget(self.statusBar, 9, 0)

        self.percentLabel = QtWidgets.QLabel("0%")
        self.percentLabel.setAlignment(QtCore.Qt.AlignHCenter | QtCore.Qt.AlignTop)
        self.percentLabel.setStyleSheet(
            "QLabel {"
            "color: #5fffd5;"
            "font-size: 11px;"
            "font-weight: 700;"
            "letter-spacing: 2px;"
            "background: transparent;"
            "}"
        )
        self.gridLayout.addWidget(self.percentLabel, 10, 0)

    def _startBootAnimation(self):
        self._bootValue = 0
        self._bootTimer = QtCore.QTimer(self)
        self._bootTimer.timeout.connect(self._tickBoot)
        self._bootTimer.start(28)

    def _tickBoot(self):
        self._bootValue = min(100, self._bootValue + 2)
        self.statusBar.setValue(self._bootValue)
        self.percentLabel.setText(f"{self._bootValue}%")
        if self._bootValue >= 100:
            self.statusLabel.setText("SISTEMA PRONTO")
            self._bootTimer.stop()
        else:
            self.statusLabel.setText("INICIALIZANDO MALHA QUANTICA")

    def _refreshStars(self):
        self._stars = []
        if self.width() <= 0 or self.height() <= 0:
            return
        for _ in range(80):
            x = random.randint(0, self.width())
            y = random.randint(0, self.height())
            alpha = random.randint(25, 110)
            size = random.randint(1, 2)
            self._stars.append((x, y, alpha, size))

    def resizeEvent(self, event):
        super().resizeEvent(event)
        self._refreshStars()

    def paintEvent(self, event):
        painter = QtGui.QPainter(self)
        painter.setRenderHint(QtGui.QPainter.Antialiasing, True)

        gradient = QtGui.QLinearGradient(0, 0, self.width(), self.height())
        gradient.setColorAt(0.00, QtGui.QColor(2, 12, 24))
        gradient.setColorAt(0.40, QtGui.QColor(4, 22, 42))
        gradient.setColorAt(0.75, QtGui.QColor(2, 15, 31))
        gradient.setColorAt(1.00, QtGui.QColor(2, 10, 20))
        painter.fillRect(self.rect(), gradient)

        glow = QtGui.QRadialGradient(self.width() * 0.52, self.height() * 0.48, self.width() * 0.40)
        glow.setColorAt(0.00, QtGui.QColor(18, 93, 173, 75))
        glow.setColorAt(0.60, QtGui.QColor(18, 93, 173, 22))
        glow.setColorAt(1.00, QtCore.Qt.transparent)
        painter.fillRect(self.rect(), glow)

        minorPen = QtGui.QPen(QtGui.QColor(20, 68, 102, 28), 1)
        majorPen = QtGui.QPen(QtGui.QColor(25, 124, 168, 48), 1)

        spacing = self._gridSpacing
        if spacing <= 0:
            spacing = 28

        for x in range(0, self.width(), spacing):
            painter.setPen(majorPen if (x // spacing) % 4 == 0 else minorPen)
            painter.drawLine(x, 0, x, self.height())
        for y in range(0, self.height(), spacing):
            painter.setPen(majorPen if (y // spacing) % 4 == 0 else minorPen)
            painter.drawLine(0, y, self.width(), y)

        for x, y, alpha, size in self._stars:
            painter.setPen(QtCore.Qt.NoPen)
            painter.setBrush(QtGui.QColor(110, 205, 255, alpha))
            painter.drawEllipse(QtCore.QPointF(x, y), size, size)

        # Side rails with subtle technical marks.
        left_x = 18
        right_x = self.width() - 19
        rail_pen = QtGui.QPen(QtGui.QColor(40, 132, 176, 90), 1)
        tick_pen = QtGui.QPen(QtGui.QColor(62, 176, 220, 120), 1)

        painter.setPen(rail_pen)
        painter.drawLine(left_x, 12, left_x, self.height() - 12)
        painter.drawLine(right_x, 12, right_x, self.height() - 12)

        painter.setPen(tick_pen)
        for y in range(24, self.height() - 24, 32):
            painter.drawLine(left_x, y, left_x + 8, y)
            painter.drawLine(right_x - 8, y, right_x, y)

        super().paintEvent(event)
