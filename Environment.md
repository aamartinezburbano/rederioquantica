# Conda environment

# Table of contents
- [Exporting a conda environment](#export)
- [Create a conda environment from yml](#create)

## Export
```
conda env export > environment.yml
```

## Create
```
conda env create -f environment.yml
```

## Minimal environment

`PyQtChart` ou `pyqtgraph`?

<details> 
<summary>👉 Mamba environment</summary>

```bash
$ mamba create -c conda-forge -n p312 python=3.12 cython numba numpy scipy sympy requests pillow pyqt pyqtgraph qtpy qtconsole jupyterlab pyserial psutil pyopengl pywavelets colorama dill multiprocess cffi imageio matplotlib seaborn mkl pyvisa pyvisa-py pyusb psutil zeroconf -y
$ pip install gpib-ctypes # --dry-run
$ pyvisa-info
```

 > <strong>pyvisa-info output:</strong>

```text
PyVISA Version: 1.14.1

Backends:
   ivi:
      Version: 1.14.1 (bundled with PyVISA)
      #1: /usr/lib/x86_64-linux-gnu/libvisa.so.22.5.0:
         found by: auto
         architecture:
            ('x86', 64)
         Vendor: National Instruments
         Impl. Version: 23069952
         Spec. Version: 5244928
   py:
      Version: 0.7.2
      ASRL INSTR: Available via PySerial (3.5)
      USB INSTR: Available via PyUSB (1.2.1). Backend: libusb1
      USB RAW: Available via PyUSB (1.2.1). Backend: libusb1
      TCPIP INSTR: Available 
         Resource discovery:
         - VXI-11: ok
         - hislip: ok
      TCPIP SOCKET: Available 
      VICP INSTR:
         Please install PyVICP to use this resource type.
      GPIB INSTR:
         gpib_ctypes is installed but could not locate the gpib library.
         Please manually load it using:
           gpib_ctypes.gpib.gpib._load_lib(filename)
         before importing pyvisa.
      GPIB INTFC:
         gpib_ctypes is installed but could not locate the gpib library.
         Please manually load it using:
           gpib_ctypes.gpib.gpib._load_lib(filename)
         before importing pyvisa.
```
</details>


<details> 
<summary>👉 Conda environment</summary>

```bash
$ conda create -n p312 python=3.12 cython numba numpy scipy sympy requests pillow pyqt pyqtgraph qtpy qtconsole jupyterlab pyserial psutil pyopengl pywavelets colorama dill multiprocess cffi imageio matplotlib seaborn mkl -y
$ pip install PyVISA-py==0.7.2
$ pip install pyvisa pyvisa-py pyusb gpib-ctypes psutil zeroconf # --dry-run
$ pyvisa-info
```

 > <strong>pyvisa-info output:</strong>

```text
PyVISA Version: 1.14.1

Backends:
   ivi:
      Version: 1.14.1 (bundled with PyVISA)
      #1: /usr/lib/x86_64-linux-gnu/libvisa.so.22.5.0:
         found by: auto
         architecture:
            ('x86', 64)
         Vendor: National Instruments
         Impl. Version: 23069952
         Spec. Version: 5244928
   py:
      Version: 0.7.2
      ASRL INSTR: Available via PySerial (3.5)
      USB INSTR: Available via PyUSB (1.2.1). Backend: libusb1
      USB RAW: Available via PyUSB (1.2.1). Backend: libusb1
      TCPIP INSTR: Available 
         Resource discovery:
         - VXI-11: ok
         - hislip: ok
      TCPIP SOCKET: Available 
      VICP INSTR:
         Please install PyVICP to use this resource type.
      GPIB INSTR:
         gpib_ctypes is installed but could not locate the gpib library.
         Please manually load it using:
           gpib_ctypes.gpib.gpib._load_lib(filename)
         before importing pyvisa.
      GPIB INTFC:
         gpib_ctypes is installed but could not locate the gpib library.
         Please manually load it using:
           gpib_ctypes.gpib.gpib._load_lib(filename)
         before importing pyvisa.
```
</details>

