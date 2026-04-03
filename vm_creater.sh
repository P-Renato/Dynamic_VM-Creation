#!/bin/bash

VM_NAME=$1
PASSWORD=${2:-"ubuntu123"}

if [ -z "$VM_NAME" ]; then
	echo "Must enter './vm-creater.sh' then VM name and password"
	exit 1
fi

HASH=$(mkpasswd --method=SHA-512 --rounds=4096 "$PASSWORD")

mkdir -p "$VM_NAME"
cd "$VM_NAME" || exit 1

if [ -f "../jammy-server-cloudimg-amd64.img" ]; then
	cp ../jammy-server-cloudimg-amd64.img "./${VM_NAME}.img"
else
	echo "Error: Base image not found at ../jammy-server-cloudimg-amd64.img" 
	exit 1
fi

cat > user-data << EOF
#cloud-config
hostname: $VM_NAME
users:
  - name: $VM_NAME
    passwd: $HASH
    lock_passwd: false
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash
ssh_pwauth: true

package_update: true
package_upgrade: true
packages:
 - vim
 - curl
EOF

cat > meta-data << EOF
instance-id: $VM_NAME-001
local-hostname: $VM_NAME
EOF

genisoimage -output ${VM_NAME}-cloud-init.iso \
	-volid cidata \
	-joliet \
	-rock \
	user-data meta-data

sudo virt-install \
	--name "$VM_NAME" \
	--memory 2048 \
	--vcpus 2 \
	--disk path="${VM_NAME}.img",format=qcow2 \
	--disk path="${VM_NAME}-cloud-init.iso",device=cdrom \
	--os-variant ubuntu22.04 \
	--network network=default \
	--graphics vnc \
	--import \
	--noautoconsole

if [ $? -eq 0 ]; then
	echo "=================================="
	echo "VM $VM_NAME created!"
	echo "=================================="
	echo "USERNAME: $VM_NAME"
	echo "Password: $PASSWORD"
	echo "=================================="
	echo ""
	echo "Connecting to VM ${VM_NAME}"
	echo " sudo virsh console ${VM_NAME}"
else
	echo "Error: Failed to create VM"
	exit 1
fi


echo ""
virsh list --all

