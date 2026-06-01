#!/bin/bash
#Can EKİZOĞLU
#2420191008
#1. Docker Temelleri (https://www.btkakademi.gov.tr/portal/certificate/validate?certificateId=xr4tN64NZL)
#2. Siber Güvenlikte Linux İşletim Sistemleri (https://www.btkakademi.gov.tr/portal/certificate/validate?certificateId=xr4tN6KGgV)
#3. Linux Bash Script Eğitimi (https://credsverse.com/credentials/0b0a67b3-56fc-402a-bf73-0a84f5d9488a)

#"report.log" dosyası oluşturur, ISO formatında tarih ve saat hem ekrana hem de dosyaya yazdırılır. 
echo "$(date -Iseconds | awk -F "T" '{print $1 , "-" , $2}' )" > report.log 

#İşletim sistemi kontrolü sağlamak için.
OS=$(uname)

#Linux sistemini kontrol eder ve belirlenen bilgileri 'report.log' dosyasına yazar.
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
	sudo dmidecode -t memory | grep "Size:" | head -n 1 |awk -F ": " '{print "Ram boyutu: " $2}'>>report.log
	sudo dmidecode -t memory | grep "Manufacturer:" | head -n 1 |awk -F ": " '{print "Ram üreticisi: " $2}'>>report.log
	sudo dmidecode -t memory | grep "Part Number:" | head -n 1 |awk -F ": " '{print "Ram part numarası: " $2}'>>report.log
	sudo dmidecode -t memory | grep "Serial Number:" | head -n 1 |awk -F ": " '{print "Ram seri numarası: " $2}'>>report.log
	sudo dmidecode -t memory | grep "Maximum Capacity:" | awk -F ": " '{print "Ram kapasitesi: " $2}'>>report.log
	sudo dmidecode -t memory | grep "Type: D" | head -n 1 |awk -F ": " '{print "Ram tipi: " $2}'>>report.log
	sudo dmidecode -t memory | grep "Number Of Devices: " | awk -F ": " '{print "Ram sayısı: " $2}'>>report.log
	echo "---Disk bilgileri---">> report.log
	lsblk -do MODEL,SERIAL,SIZE,NAME>>report.log
	echo "---MAC adresi---">> report.log
	ifconfig | grep "ether" | awk '{print "Mac adresi: " $2}'>>report.log
#Windows sistemini kontrol eder ve belirlenen bilgileri 'report.log' dosyasına yazar.
elif [[ "$OS" == *"MINGW"* ]]; then
	echo "---CPU bilgileri---">>report.log
	echo -n "İşlemci ismi: ">>report.log
	wmic cpu get Name | grep -v "Name"| grep . >>report.log
	echo -n "Mimari: ">>report.log
	wmic cpu get AddressWidth | grep -v "AddressWidth"| grep . >>report.log
	echo -n "Thread sayısı: ">>report.log
	wmic cpu get NumberOfLogicalProcessors | grep -v "NumberOfLogicalProcessors"| grep . >>report.log
	echo -n "Max MHz: ">>report.log
	wmic cpu get MaxClockSpeed | grep -v "MaxClockSpeed"| grep . >>report.log
	echo "---Anakart bilgileri---">> report.log
	wmic baseboard get Manufacturer, Product, SerialNumber>>report.log
	echo "---UUID--- ">>report.log
	wmic csproduct get UUID | grep -v "UUID "| grep . >>report.log
	echo "---RAM bilgileri---">> report.log
	wmic memorychip get Manufacturer, Name, PartNumber, Serialnumber, Capacity>>report.log
	echo "---Disk bilgileri---">> report.log
	wmic diskdrive get Model, SerialNumber, Size>>report.log
	echo "---MAC adresi---">> report.log
	getmac | grep "Tcpip" | head -n 1 | awk '{print $1}'>>report.log
#Linux ve Windows dışındaki işletim sistemlerinin kontrolünü sağlamak için.
else 
	echo "-------------------------------*Bilinmeyen Işletim Sistemi*-------------------------------">>report.log 

fi

#Kullanıcıdan 'report.log' dosyasını şifrelemesi için parola istenir ve 'PAROLA' değişkenine atanır.
read -sp "Dosya parolası belirleyiniz: " PAROLA
echo

#'PAROLA' değişkeni GPG ile şifrelemek için kullanılır.
gpg --batch --yes --passphrase "$PAROLA" --symmetric --cipher-algo AES256 report.log

#'report.log' dosyası kaldırılır. 'shred -u' komutu daha iyi bir alternatiftir ama her sistemde çalışmaz.
rm report.log 

#Sistem belleğinde 'PAROLA' değişkeni tamamen silinir.
unset PAROLA
