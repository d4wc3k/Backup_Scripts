#!/bin/bash
##############################################################################################################################################################################
#
## Partitions for backup
#
# PARTLABEL 
declare -A PARTITIONS=(["EFI"]="vfat" ["WINMSR"]="raw" ["WINOS"]="ntfs" ["WINREC"]="ntfs" ["WINDATA"]="ntfs" )
#
# PARTLABEL + LABEL
# declare -A PARTITIONS=(["EFI"]="vfat" ["WINMSR"]="raw" ["WinOS"]="ntfs" ["WinRec"]="ntfs" ["WinData"]="ntfs" )
#
# PARTLABEL + LABEL + lvm names
# declare -A PARTITIONS=(["EFI"]="vfat" ["BootFs"]="ext2" ["vg-root"]="ext4" ["vg-home"]="ext4" )
#
##############################################################################################################################################################################
## MAIN
#
for PART in "${!PARTITIONS[@]}"; 
do
	echo "################################################################################################################"
	LABEL="${PART}"
	FILE_SYSTEM="${PARTITIONS[$LABEL]}"
	echo "Processing partition with ${LABEL} label and ${FILE_SYSTEM} filesystem."
	PARTLABEL_DEV="/dev/disk/by-partlabel/${LABEL}"
	if [[ -h "${PARTLABEL_DEV}" ]];
	then
		DEV_PATH=${PARTLABEL_DEV}
		echo "Device file for ${LABEL} label has been found."
	else
		LABEL_DEV="/dev/disk/by-label/${LABEL}"
		if [[ -h "${LABEL_DEV}" ]];
		then
			DEV_PATH=${LABEL_DEV}
			echo "Device file for ${LABEL} label has been found."
		else
			LVM_PATH="/dev/mapper/${LABEL}"
			if [[ -h "${LVM_PATH}" ]];
			then
				DEV_PATH=${LVM_PATH}
				echo "Device file for ${LABEL} label has been found."
			else
				echo "Device file for ${LABEL} label has not been found (skipping)."
				continue
			fi
		fi
	fi
	#
	## gzip compression(gzip/pigz)
	#
	# FILE_NAME="$(echo ${LABEL} | tr '[:upper:]' '[:lower:]').img.gz"
	#
	## 7zip compression
	#
	FILE_NAME="$(echo ${LABEL} | tr '[:upper:]' '[:lower:]').img.7z"
	#
	if [ -f "./$FILE_NAME" ];
	then
		echo "File ${FILE_NAME} exist, skipping creatiion of backup."
	else
		echo "File ${FILE_NAME} does not exist, creating backup."
		if [ "${FILE_SYSTEM}" = "raw" ];
		then
			## gzip compression
			#
			# echo "Creation raw image for partition with  ${LABEL} label with gz compression tool"
			# partclone.dd -z 10485760 -s "${DEV_PATH}" --output - | gzip -c -6 > "${FILE_NAME}"
			#
			## gzip with pigz compression
			#
			# echo "Creation raw image for partition with  ${LABEL} label with pigz compression tool"
			# partclone.dd -z 10485760 -s "${DEV_PATH}" --output - | pigz -c --fast -b 1024 --rsyncable > "${FILE_NAME}"
			#
			## 7zip compression
			#
			echo "Creation raw image for partition with ${LABEL} label with 7zip compression tool"
			partclone.dd -z 10485760  -s "${DEV_PATH}" --output - | 7z a -bd -t7z "${FILE_NAME}" -si -m0=lzma2 -mx=3 -mmt8 1>/dev/null
			#
		else
			## gzip compression
			#
			# echo "Creation partclone image for partition with  ${LABEL} label with gz compression tool"
			# partclone.$FILE_SYSTEM -z 10485760 -c -s "${DEV_PATH}" --output - | gzip -c -6 > "${FILE_NAME}"
			#
			## gzip with pigz compression
			#
			# echo "Creation partclone image for partition with  ${LABEL} label with "${FILE_SYSTEM}" filesystem and pigz compression tool"
			#partclone.$FILE_SYSTEM -z 10485760 -c -s "${DEV_PATH}" --output - | pigz -c --fast -b 1024 --rsyncable > "${FILE_NAME}"
			#
			## 7zip compression
			#
			echo "Creation partclone image for partition with  ${LABEL} label with "${FILE_SYSTEM}" filesystem and 7zip compression tool"
			partclone.$FILE_SYSTEM -z 10485760  -c -s "${DEV_PATH}" --output - | 7z a -bd -t7z "${FILE_NAME}" -si -m0=lzma2 -mx=3 -mmt8 1>/dev/null
			#
		fi
	fi
done
## Change ownership of backup files
#
# chown 1000:1000 *.gz
chown 1000:1000 *.7z
#
##############################################################################################################################################################################
## BACKUP of GPT Partition table
## MAIN DISK
#
echo "################################################################################################################"
echo "Backup main partition table..."
# MAIN_DISK="/dev/sda"
MAIN_DISK="/dev/disk/by-id/nvme-Samsung_SSD_970_EVO_Plus_1TB_S4EWNF0M910268J"
MAIN_BACKUP_FILE="main_table.bin"
#
if [ -b "${MAIN_DISK}" ] ;
	echo "Main disk device has been found."
then
	if [ -f "./${MAIN_BACKUP_FILE}" ] ;
	then
		echo "File ${MAIN_BACKUP_FILE} exist, skipping creation of backup."
	else
		echo "File ${MAIN_BACKUP_FILE} does not exist, creating backup."
		dd if=${MAIN_DISK} of="${MAIN_BACKUP_FILE}" bs=512 count=34 status=progress && sync
		chown 1000:1000 "./${MAIN_BACKUP_FILE}"
	fi	
else
	echo "Main disk device has not been found."
fi
#
## SECOND DISK
#
echo "################################################################################################################"
echo "Backup second partition table..."
# SECOND_DISK="/dev/sdb"
SECOND_DISK="/dev/disk/by-id/nvme-Samsung_SSD_980_1TB_S649NJ0R214022Y"
SECOND_BACKUP_FILE="second_table.bin"
#
if [ -b "${SECOND_DISK}" ] ; 
then
	echo "Second disk device has been found."
	if [ -f "./${SECOND_BACKUP_FILE}" ] ;
	then
		echo "File ${SECOND_BACKUP_FILE} exist, skipping creation of backup."
	else
		echo "File ${SECOND_BACKUP_FILE} does not exist, creating backup."
		dd if=${SECOND_DISK} of="${SECOND_BACKUP_FILE}" bs=512 count=34 status=progress && sync
		chown 1000:1000 "./${SECOND_BACKUP_FILE}"
	fi
else
	echo "Second disk device has not been found."
fi
echo "################################################################################################################"
#
##############################################################################################################################################################################
