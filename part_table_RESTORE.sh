#!/bin/bash
##############################################################################################################################################################################
#!/bin/bash
##
# MAIN_DISK="/dev/sda"
MAIN_DISK="/dev/disk/by-id/nvme-Samsung_SSD_970_EVO_Plus_1TB_S4EWNF0M910268J"
MAIN_BACKUP_FILE="main_table.bin"
# SECOND_DISK="/dev/sdb"
SECOND_DISK="/dev/disk/by-id/nvme-Samsung_SSD_980_1TB_S649NJ0R214022Y"
SECOND_BACKUP_FILE="second_table.bin"
##
#
echo "################################################################################################################"
echo "Attempt of restoring partition table for main disk"
if [ -f "${MAIN_BACKUP_FILE}" ] && [ -h "${MAIN_DISK}" ] ; 
then
    echo "Device and backup file found."
    echo "Clearing existing data for main device."
    wipefs -a "${MAIN_DISK}"
    sgdisk -Z "${MAIN_DISK}"
    echo "Restoring partition table for main device"
    dd if="${MAIN_BACKUP_FILE}" of="${MAIN_DISK}" bs=512 status=progress && sync
    sgdisk -e "${MAIN_DISK}"
else
    echo "Device or backup file does not exist"
fi
##
echo "################################################################################################################"
echo "Attempt of restoring partition table for second disk"
if [ -f "${SECOND_BACKUP_FILE}" ] && [ -h "${SECOND_DISK}" ] ; 
then
    echo "Device and backup file found."
    echo "Clearing existing data for main device."
    wipefs -a "${SECOND_DISK}"
    sgdisk -Z "${SECOND_DISK}"
    echo "Restoring partition table for main device"
    dd if="${SECOND_BACKUP_FILE}" of="${SECOND_DISK}" bs=512 status=progress && sync
    sgdisk -e "${SECOND_DISK}"
else
    echo "Device or backup file does not exist"
fi
echo "################################################################################################################"
##
