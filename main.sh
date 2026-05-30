#!/bin/bash
#Can Ekizoğlu
#2420191008

sudo -v

read -sp "Dosya parolası belirleyiniz: " PAROLA

#"report.log" dosyası oluşturur, ISO formatında tarih ve saat hem ekrana hem de dosyaya yazdırılır. 
echo "$(date -Iseconds)" > report.log 

#Sistem bilgileri çekilir.
OS=$(uname)

if [[ "$OS" == *"Linux"* ]]; then
	echo "---CPU bilgileri---">> report.log
	lscpu | grep "Model name:" | awk -F ": *" '{print "Model ismi: "$2}'>>report.log
	lscpu | grep "Architecture:" | awk -F ": *" '{print "Mimari: "$2}'>>report.log
	lscpu | grep "^CPU(s):" | awk -F ": *" '{print "Thread sayısı: "$2}'>>report.log
	lscpu | grep "^CPU max MHz:" | awk -F ": *" '{print "Max MHz: "$2}'>>report.log
	echo "---Anakart bilgileri---">> report.log
	sudo dmidecode -t baseboard | grep -E "Manufacturer"| awk -F ": " '{print "Islemci üreticisi: " $2}'>> report.log
	sudo dmidecode -t baseboard | grep -E "Product"| awk -F ": " '{print "Islemci ismi: " $2}'>> report.log
	sudo dmidecode -t baseboard | grep -E "Serial"| awk -F ": " '{print "Islemci seri numarası: " $2}'>> report.log
	sudo dmidecode -t system | grep -E "UUID"| awk -F ": " '{print "UUID: " $2}'>> report.log
	echo "---RAM bilgileri---">> report.log
	sudo dmidecode -t memory | grep "Maximum Capacity:" | awk -F ": " '{print "Ram kapasitesi: " $2}'>>report.log
	sudo dmidecode -t memory | grep "Type: D" | head -n 1 |awk -F ": " '{print "Ram tipi: " $2}'>>report.log
	sudo dmidecode -t memory | grep "Number Of Devices: " | awk -F ": " '{print "Ram sayısı: " $2}'>>report.log
	echo "---Disk bilgileri---">> report.log
	sudo fdisk -l | grep "Disk model: " | awk -F ": " '{print "Disk modeli: " $2}'>>report.log	
	sudo fdisk -l | grep "^/dev/sda" | awk '{print "Disk ismi: " $1}'>>report.log
	sudo fdisk -l | grep "^/dev/sda" | awk '{print "Disk boyutu: "$6}'>>report.log
	echo "---MAC adresi---">> report.log
	ifconfig | grep "ether" | awk '{print "Mac adresi: " $2}'>>report.log
elif [[ "$OS" == *"MINGW"* ]]; then
	echo "---CPU bilgileri---">>report.log
	echo "İşlemci ismi: ">>report.log
	wmic cpu get Name | grep -v "Name"| grep . >>report.log
	echo "Mimari: ">>report.log
	wmic cpu get AddressWidth | grep -v "AddressWidth"| grep . >>report.log
	echo "Thread sayısı: ">>report.log
	wmic cpu get NumberOfLogicalProcessors | grep -v "NumberOfLogicalProcessors"| grep . >>report.log
	echo "Max MHz: ">>report.log
	wmic cpu get MaxClockSpeed | grep -v "MaxClockSpeed"| grep . >>report.log
	echo "---Anakart bilgileri---">> report.log
	echo "Uretici: ">>report.log
	wmic baseboard get Manufacturer | grep -v "Manufacturer "| grep . >>report.log
	echo "Urun ismi: ">>report.log
	wmic baseboard get Product | grep -v "Product "| grep . >>report.log
	echo "Seri numarası: ">>report.log
	wmic baseboard get SerialNumber | grep -v "SerialNumber "| grep . >>report.log
	echo "UUID: ">>report.log
	wmic csproduct get UUID | grep -v "UUID "| grep . >>report.log
	echo "---RAM bilgileri---">> report.log
	echo "RAM kapasitesi: ">>report.log
	wmic computersystem get TotalPhysicalMemory | grep -v "TotalPhysicalMemory"| grep . >>report.log
	echo "RAM tipi kodu: ">>report.log
	wmic memorychip get SMBIOSMemoryType | grep -v "SMBIOSMemoryType "| grep . >>report.log
	echo "RAM adedi: ">>report.log
	wmic memorychip get DeviceLocator | grep -v "DeviceLocator "| grep -c . >>report.log
	echo "---Disk bilgileri---">> report.log
	echo "Disk adedi: ">>report.log
	wmic diskdrive get Model | grep -v "Model"| grep -c . >>report.log
	echo "Model/Modeller: ">>report.log
	wmic diskdrive get Model | grep -v "Model"| grep . >>report.log
	echo "Isim/Isimler: ">>report.log
	wmic diskdrive get Name | grep -v "Name"| grep . >>report.log
	echo "Disk boyutu/boyutları: ">>report.log
	wmic diskdrive get Size | grep -v "Size"| grep . >>report.log
	echo "---MAC adresi---">> report.log
	getmac | grep "Tcpip" | head -n 1 | awk '{print $1}'>>report.log
else 
	echo "
------------------------------
-*Bilinmeyen Işletim Sistemi*-
------------------------------"

fi

gpg --batch --yes --passphrase "$PAROLA" --symmetric --cipher-algo AES256 report.log

rm report.log
