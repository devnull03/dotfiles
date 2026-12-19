# cachyos-drm-awaiter: masked

The `cachyos-drm-awaiter` package ships a systemd generator that makes boot wait (60 s) for every
GPU driver it finds on the PCI bus. If one never loads, it drops to the emergency shell.

On this G14 that breaks the first boot after switching G-Helper to Eco. G-Helper applies the
pending mode in `ghelper-gpu-boot.service`, after the generator has already seen the NVIDIA card
and queued a wait for `nvidia_drm`. The dGPU then disappears, the driver logs
"NVRM: No NVIDIA GPU found", the wait times out and the boot lands in emergency mode.
The next boot is fine because the card is already off when the generator runs.

Fix: mask the generator and keep its module ordering with
`../nvidia/nvidia-after-amdgpu.conf`.

```sh
sudo mkdir -p /etc/systemd/system-generators
sudo ln -s /dev/null /etc/systemd/system-generators/drm-module-awaiter-generator
sudo install -m644 ../nvidia/nvidia-after-amdgpu.conf /etc/modprobe.d/
```

Undo: `sudo rm /etc/systemd/system-generators/drm-module-awaiter-generator`.
Alternative: the kernel parameter `cachyos-drm-awaiter.disable`.
