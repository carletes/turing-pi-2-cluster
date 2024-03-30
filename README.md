# Turing Pi 2 cluster setup

## Serial board access for the BMC

The dongle gets recognised as `/dev/ttyUSB0`, it seems, so

    $ sudo minicom -D /dev/ttyUSB0 -b 115200


## Turing RK1 modules

The smaller thermal pad on the RK806 power management chip does not make
contact --- we need a thicker one.

Initial login from factory settings: With SSH as user `root` (password: `turing`)

```
root@rk3588:~# uname -a
Linux rk3588 5.10.160 #14 SMP Tue Oct 31 21:23:46 CST 2023 aarch64 GNU/Linux
root@rk3588:~# df -h
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        14G  543M   13G   5% /
devtmpfs         16G  8.0K   16G   1% /dev
tmpfs            16G  184K   16G   1% /tmp
tmpfs            16G  456K   16G   1% /run
tmpfs            16G     0   16G   0% /dev/shm
/dev/mmcblk0p7  121M   12M  101M  11% /oem
/dev/mmcblk0p8   15G   36K   14G   1% /userdata
root@rk3588:~# fdisk -l /dev/mmcblk0
Found valid GPT with protective MBR; using GPT

Disk /dev/mmcblk0: 61071360 sectors, 1148M
Logical sector size: 512
Disk identifier (GUID): 1d0c0000-0000-4024-8000-1a60000013d7
Partition table holds up to 128 entries
First usable sector is 34, last usable sector is 61071326

Number  Start (sector)    End (sector)  Size Name
     1           16384           24575 4096K uboot
     2           24576           32767 4096K misc
     3           32768          163839 64.0M boot
     4          163840          425983  128M recovery
     5          425984          491519 32.0M backup
     6          491520        29851647 14.0G rootfs
     7        29851648        30113791  128M oem
     8        30113792        61071326 14.7G userdata
root@rk3588:~# free -wh
              total        used        free      shared     buffers       cache   available
Mem:           31Gi       146Mi        30Gi       8.0Mi       5.0Mi       108Mi        30Gi
Swap:            0B          0B          0B
root@rk3588:~# 
```

### Flashing the RK1

Connect the USB-A slopt of the Turing Pi 2 biard to the USB-C slot of the CalDigit Hub.

Make sure you run as `root` on the host:

    host# echo -1 > /sys/module/usbcore/parameters/autosuspend

(Found in https://forum.radxa.com/t/rockpi-s-rkdeveloptool-creating-comm-object-failed/6746/4)

Now follow the instructions from
https://docs.turingpi.com/docs/turing-rk1-flashing-os#flashing-using-usb-cable

First, on the BMC (in this example we're flashing node 4):

    bmc# # tpi power -n 4 off
    ok
    # tpi usb -n 4 flash
    ok
    # tpi power -n 4 on
    ok

Then on the host check that `rkdeveloptool` sees the board:

    host$ sudo rkdeveloptool ld
    DevNo=1 Vid=0x2207,Pid=0x350b,LocationID=504    Maskrom
    
Now flash:

    host$ sudo rkdeveloptool db /home/carlos/Downloads/turing-pi-2/rk1/MiniLoaderAll.bin 
    Downloading bootloader succeeded.

    host$ sudo rkdeveloptool wl 0x0 /home/carlos/Downloads/turing-pi-2/rk1/ubuntu-22.04.3-preinstalled-server-arm64-turing-rk1_v1.33.img
    Write LBA from file (100%)


## MAC addresses

Turing Pi 2 BMC: 02:00:63:1d:d0:cb

Set to 192.168.0.2 on my home router.

Turing RK1: They seem to change after first flash. Subsequent flashings do
not seem to alter the MACs.

Values after first flash:
* 9a:06:f1:b4:ff:c1
* de:41:35:63:14:48
* fa:d0:9c:52:ec:5d
* b2:ee:48:f0:af:a0


## Kubernetes setup.

Using k3s with:
* Node `turingpi-node1` running as Kubernetes controller and worker, all
  other nodes running as workers.
* Embedded SQLite hosted on the single controller node.
* Flannel CNI with VXLAN backend.all
* Cluster CIDR: 10.42.0.0/16 (the default one for k3s)
* Service CIDR: 10.43.0.0/16 (the default one for k3s)

The following k3s add-ons are enabled:
* ServiceLB load balancer
* Traeffik ingress controller.
* Default cloud controller manager
* kube-proxy
* Network policy controller
* Helm controller (needed to tweak Traeffik)
