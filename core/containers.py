import sys
import copy
import numpy as np
import logging
import datetime
import tempfile
import threading
import traceback

from pathlib import Path

from PyQt5 import QtCore, QtGui, QtWidgets, uic


class Dummy(object):
    __name__ = "Dummy"

    def __init__(self, classname=None):
        if classname is not None:
            self.__name__ = classname
    
    def __getattribute__(self, name):
        #print(f"__getattribute__: {name!r}")
        # Calling the super class to avoid recursion
        return super().__getattribute__(name)

    # Gets called when the item is not found via __getattribute__
    def __getattr__(self, name):
        #print(f"__getattr__: {name!r}")
        if name in self.__dict__:
            return self.__dict__.get(name)
        else:
            raise AttributeError

    def __setattr__(self, name, value):
        #print(f"__setattr__: {name!r} {value!r}")
        self.__dict__[name] = value

    def __dir__(self):
        attrs = [i for i in self.__dict__.keys()]
        attrs.pop(attrs.index("__name__"))
        return attrs
        #return self.__dict__

    def __repr__(self):
        return f"<{self.__name__}>: {dir(self)}"

    def __str__(self):
        return f"<{self.__name__}>: {dir(self)}"
    
