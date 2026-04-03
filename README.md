# VM Creator Script

A bash script that quickly creates Ubuntu 22.04 virtual machines using `virt-install` and cloud-init configuration.

## What This Script Does

This script automates the creation of KVM/QEMU virtual machines by:

1. **Creates a VM directory** named after your VM
2. **Copies a base cloud image** (`jammy-server-cloudimg-amd64.img`) as the VM disk
3. **Generates cloud-init configuration** (`user-data` and `meta-data`) with:
   - Custom hostname and username matching your VM name
   - Configurable password (defaults to `ubuntu123` if not specified)
   - SHA-512 password hashing for security
   - Automatic installation of `vim` and `curl`
   - Password authentication enabled
   - Sudo access without password prompt
4. **Creates a cloud-init ISO** using `genisoimage`
5. **Launches the VM** with:
   - 2GB RAM, 2 vCPUs
   - VNC graphics for remote access
   - Default virtual network
6. **Displays connection information** including username and password

## Prerequisites

Before using this script, ensure you have:

```bash
# Install required packages
sudo apt update
sudo apt install -y qemu-kvm libvirt-daemon-system virtinst genisoimage whois

# Download the Ubuntu 22.04 cloud image
wget https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img

# Place it in the parent directory of where you'll run the script
# Or adjust the path in the script the path on the script
