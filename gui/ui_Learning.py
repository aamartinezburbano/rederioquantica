from PyQt5 import QtCore, QtWidgets


class ui_Learning(QtWidgets.QWidget):
    def __init__(self, parent, name, *args, **kwargs):
        super().__init__(parent, *args, **kwargs)

        self.app = QtCore.QCoreApplication.instance().app
        self.parent = parent
        self.name = name

        layout = QtWidgets.QVBoxLayout(self)
        layout.setContentsMargins(20, 20, 20, 20)
        layout.setSpacing(12)

        title = QtWidgets.QLabel("Learning Panel")
        title.setStyleSheet("font-size: 20px; font-weight: 600;")

        description = QtWidgets.QLabel(
            "This panel was added as a learning example.\n"
            "Use it to test new widgets, signals/slots and integration flows."
        )
        description.setWordWrap(True)

        notes = QtWidgets.QTextEdit()
        notes.setPlaceholderText("Write your notes and experiments here...")

        layout.addWidget(title)
        layout.addWidget(description)
        layout.addWidget(notes, 1)

