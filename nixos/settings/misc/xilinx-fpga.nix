{
  services.udev.extraRules = ''
    # Digilent USB-JTAG
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="1443", MODE:="0666"

    # Digilent FTDI USB-JTAG
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0403", ATTR{manufacturer}=="Digilent", MODE:="0666"

    # Xilinx FTDI USB-JTAG
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0403", ATTR{manufacturer}=="Xilinx", MODE:="0666"

    # Xilinx Platform Cable USB
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="03fd", MODE:="0666"

    # Silicon Labs CP210x USB-UART
    SUBSYSTEM=="tty", ATTRS{idVendor}=="10c4", ATTRS{idProduct}=="ea60", MODE:="0666"

    # FTDI FT232 USB-UART
    SUBSYSTEM=="tty", ATTRS{idVendor}=="0403", ATTRS{idProduct}=="6001", MODE:="0666"

    # FTDI FT2232 USB-UART
    SUBSYSTEM=="tty", ATTRS{idVendor}=="0403", ATTRS{idProduct}=="6010", MODE:="0666"
  '';
}
