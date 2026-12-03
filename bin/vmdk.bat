"C:\Program Files\QEMU\qemu-img.exe" convert -f raw -O vmdk mbr.img .\VM\MBR.vmdk
"C:\Program Files (x86)\VMware\VMware Workstation\vmplayer.exe" ".\VM\MBR.vmx"