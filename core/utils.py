import os
from pathlib import Path

import numpy as np
from matplotlib import cm

from PyQt5 import QtCore, QtGui, QtWidgets, QtSvg

from gui.images import fluentui


class SvgConverter:
    def __init__(self, svg_name):
        svg_data = fluentui.icons.get(svg_name)
        if svg_data is None:
            filename = get_svg_path(svg_name)
            with open(filename) as f:
                svg_data = f.read().encode()

        self.data = QtCore.QByteArray(svg_data)
        self.renderer = QtSvg.QSvgRenderer(self.data)
        self._size = QtCore.QSizeF(self.renderer.defaultSize())

    def defaultSize(self) -> QtCore.QSize:
        return self.renderer.defaultSize()

    def size(self) -> QtCore.QSize:
        return self._size.toSize()
    
    def resize(self, width:int = -1, height:int = -1, keep_aspect_ratio = True):
        if width <= 0 and height <= 0:
            return self
        
        if keep_aspect_ratio:
            if width > 0 and height > 0:
                scale_factor = min(width / self._size.width(), height / self._size.height())
            elif width > 0:
                scale_factor = width / self._size.width()
            elif height > 0:
                scale_factor = height / self._size.height()
            else:
                scale_factor = 1.0  # Não redimensiona

            self._size = QtCore.QSizeF(self._size.width() * scale_factor, self._size.height() * scale_factor)
        else:
            # Não mantém "aspect ratio"
            if width > 0 and height > 0:
                self._size = QtCore.QSizeF(width, height) # Altera width e height
            elif width > 0:
                self._size = QtCore.QSizeF(width, self._size.height()) # Altera apenas width
            elif height > 0:
                self._size = QtCore.QSizeF(self._size.width(), height) # Altera apenas height
            else:
                pass

        return self
    
    def drawSvgIcon(self, painter, rect):
        """ drawSvgIcon

        painter: QPainter
        rect: QRect | QRectF
        """
        self.renderer.render(painter, QtCore.QRectF(rect))

    def getQImage(self, width:int = -1, height:int = -1, color=None) -> QtGui.QImage:
        if width <= 0 and height <= 0:
            x = self._size.toSize().width()
            y = self._size.toSize().height()
        else:
            x = width
            y = height
        
        qim = QtGui.QImage(x, y, QtGui.QImage.Format_ARGB32)
        qim.fill(0)

        painter = QtGui.QPainter()
        painter.begin(qim)

        self.renderer.render(painter)

        if color is not None:
            penColor = QtGui.QColor.fromRgb(*color)
            if penColor.isValid():
                painter.setCompositionMode(QtGui.QPainter.CompositionMode_SourceIn)
                painter.fillRect(qim.rect(), penColor)

        painter.end()

        return qim

    def getQPixmap(self, width:int = -1, height:int = -1, color=None) -> QtGui.QPixmap:
        if width <= 0 and height <= 0:
            x = self._size.toSize().width()
            y = self._size.toSize().height()
        else:
            x = width
            y = height

        qim = QtGui.QImage(x, y, QtGui.QImage.Format_ARGB32)
        qim.fill(0)

        painter = QtGui.QPainter()
        painter.begin(qim)

        self.renderer.render(painter)

        if color is not None:
            penColor = QtGui.QColor.fromRgb(*color)
            if penColor.isValid():
                painter.setCompositionMode(QtGui.QPainter.CompositionMode_SourceIn)
                painter.fillRect(qim.rect(), penColor)

        painter.end()

        return QtGui.QPixmap.fromImage(qim)

    def getQIcon(self, width:int = -1, height:int = -1, color=None) -> QtGui.QIcon:
        if width <= 0 and height <= 0:
            x = self._size.toSize().width()
            y = self._size.toSize().height()
        else:
            x = width
            y = height

        qim = QtGui.QImage(x, y, QtGui.QImage.Format_ARGB32)
        qim.fill(0)

        painter = QtGui.QPainter()
        painter.begin(qim)

        self.renderer.render(painter)

        if color is not None:
            penColor = QtGui.QColor.fromRgb(*color)
            if penColor.isValid():
                painter.setCompositionMode(QtGui.QPainter.CompositionMode_SourceIn)
                painter.fillRect(qim.rect(), penColor)

        painter.end()

        return QtGui.QIcon(QtGui.QPixmap.fromImage(qim))




def get_image_path(image_name):
    app_path = Path().cwd()
    folder = "gui/images"
    path = app_path / folder
    img = path / image_name
    if img.is_file():
        return str(img.absolute())
    raise FileNotFoundError(str(img.absolute()))

def get_svg_path(svg_name):
    app_path = Path().cwd()
    svg_file = app_path / "gui/images" / svg_name
    if svg_file.is_file():
        return str(svg_file.absolute())
    raise FileNotFoundError(str(svg_file.absolute()))
    
def strToBool(val:str):
    """Convert a string representation of truth to true (1) or false (0).
    
    True values are 'y', 'yes', 't', 'true', 'on', and '1'; false values
    are 'n', 'no', 'f', 'false', 'off', and '0'.  Raises ValueError if
    'val' is anything else.
    """
    if type(val) is bool:
        return val
    if val.lower() in ['y', 'yes', 't', 'true', 'on', '1']:
        return True
    if val.lower() in ['n', 'no', 'f', 'false', 'off', '0']:
        return False
    
    raise ValueError(f"invalid value: {val!r}")
    
def strToQColor(color_string:str):
    """Create QColor from comma sepparated RGBA string"""
    return QtGui.QColor(*[int(c.strip()) for c in color_string.split(',')])
    
def QColorToStr(color:QtGui.QColor):
    """Create comma separated RGBA string from QColor"""
    return ", ".join([str(color.red()), str(color.green()), str(color.blue()), str(color.alpha())])

def addSignalClicked(widget):
    class Filter(QtCore.QObject):
        clicked = QtCore.pyqtSignal()

        def eventFilter(self, obj, event):
            if obj == widget and event.type() == QtCore.QEvent.MouseButtonRelease and obj.rect().contains(event.pos()):
                self.clicked.emit()
                return True
            else:
                return False
    filter = Filter(widget)
    widget.installEventFilter(filter)
    widget.clicked = filter.clicked
    return filter.clicked
    
def cmap2pixmap(cmap, steps=50, sx=100, sy=100):
    """Convert a maplotlib colormap into a QPixmap
    :param cmap: The colormap to use
    :type cmap: Matplotlib colormap instance (e.g. matplotlib.cm.gray)
    :param steps: The number of color steps in the output. Default=50
    :type steps: int
    :rtype: QPixmap
    """
    sm = cm.ScalarMappable(cmap=cmap)
    sm.norm.vmin = 0.0
    sm.norm.vmax = 1.0
    inds = np.linspace(0, 1, steps)
    rgbas = sm.to_rgba(inds)
    rgbas = [QtGui.QColor(int(r * 255), int(g * 255),
                        int(b * 255), int(a * 255)).rgba() for r, g, b, a in rgbas]
    im = QtGui.QImage(steps, 1, QtGui.QImage.Format_Indexed8)
    im.setColorTable(rgbas)
    for i in range(steps):
        im.setPixel(i, 0, i)
    im = im.scaled(sx, sy)
    pm = QtGui.QPixmap.fromImage(im)
    return pm

def qcolors2pixmap(qcolors, sx=100, sy=100):
    steps = len(qcolors)
    rgbas = []
    for i in range(steps):
        rgbas.append(qcolors[i].rgba())
    im = QtGui.QImage(steps, 1, QtGui.QImage.Format_Indexed8)
    im.setColorTable(rgbas)
    for i in range(steps):
        im.setPixel(i, 0, i)
    im = im.scaled(sx, sy)
    pm = QtGui.QPixmap.fromImage(im)
    return pm

def createResourcePixmapPyFile(outputFile, iconFile):
    svg = SvgConverter(iconFile)
    sizes = [16, 24, 32, 48, 64]
    icons = {}
    for i in sizes:
        svg.resize(i, i)
        bytearray = QtCore.QByteArray()
        buffer = QtCore.QBuffer(bytearray)
        buffer.open(QtCore.QIODevice.WriteOnly)
        svgQPixmap = svg.getQPixmap()
        svgQPixmap.save(buffer, "ICO")
        icons[i] = bytearray
    output = Path(__file__).parent / outputFile
    if not output.is_file():
        with open(output, "w") as f:
            f.write("from PyQt5 import QtCore, QtGui, QtWidgets, QtSvg\n\n")
            for i in icons.keys():
                f.write(f"icon{i}BA = QtCore.QByteArray({icons[i]})\n")
                f.write(f"icon{i}P = QtGui.QPixmap()\n")
                f.write(f"icon{i}P.loadFromData(icon{i}BA.data())\n")
                f.write(f"icon{i} = QtGui.QIcon(icon{i}P)\n")

def addFont(filename):
    id = QtGui.QFontDatabase.addApplicationFont(filename)
    _fontstr = QtGui.QFontDatabase.applicationFontFamilies(id)[0]
    return _fontstr

def setAppFont(fontstr, fontsize=10):
    _font = QtGui.QFont(_fontstr, fontsize)
    app = QtWidgets.QApplication.instance()
    app.setFont(_font)

# setAppFont(addFont("fonts/UbuntuMonoNerdFont-Regular.ttf"), 10)