#!/bin/bash

function ROOT_CHECK() #1
{
	USER1=$(id -u)
	
if [ "$USER1" == "0" ]
then
	echo "___________The following user is valid___________"
	echo 
else
	echo "___________The following user is invalid___________"
	echo
exit #If the user-1 is not root, "exit" command wiil throw the user out.
fi
}
ROOT_CHECK


function TOOL_CHECK() #2
{
sudo apt-get update
for TOOL in binwalk foremost bulk_extractor strings figlet
do
 CHECK=$(command -v $TOOL)
if [ -z "$CHECK" ] #-z acts as zero

then
	echo 'The following tool is not instualled:' $TOOL
	echo "_______________________________________"
	echo ' - Start the installation -'
	echo "_______________________________________"
	sudo apt-get install $TOOL &>/dev/null
else 
	echo 'The following tool is instualled:' $TOOL
fi
done 
}
TOOL_CHECK


function FILE_CHECK() #3
{
	echo
	echo " -- Enter the file name to analyze --"
	echo
	read VERFILE
if [ -f "$VERFILE" ]
then
	echo
	echo " -- File accepted proceeding to analys.."
	sleep 3.0 #wait to see the message
	echo
else
	echo "Erorr please try again"
	sleep 2.0 #wait after the erorr messege
	clear #clear the display 
	filecheck #call the function agian to retay
fi
}
FILE_CHECK


function VOL_CHECK() #4
{
	echo " -- Is the file amemory? (y/n)"
	read CHOISE
if [ "$CHOISE" == "y" ]
then
	#Download volatility
	wget https://github.com/volatilityfoundation/volatility/releases/download/2.6.1/volatility_2.6_lin64_standalone.zip
	unzip -j volatility_2.6_lin64_standalone.zip volatility_2.6_lin64_standalone/volatility_2.6_lin64_standalone
	rm volatility_2.6_lin64_standalone.zip
	mv volatility_2.6_lin64_standalone vol
	sudo chmod 700 vol 
	echo 
	PROFILE=$(./vol -f $VERFILE imageinfo | grep 'Profile' | awk '{print $4}' | awk -F ',' '{print $1}')
	echo 'Your profile is:' $VERFILE
	mkdir CarvedFiles/VolatilityFiles
	./vol -f $VERFILE --profile=$PROFILE pslist > CarvedFiles/VolatilityFiles/pslist.txt
	./vol -f $VERFILE --profile=$PROFILE hivelist > CarvedFiles/VolatilityFiles/hivelist.txt

else
	figlet "Nevermind"
	sleep 3.0 
fi
}
VOL_CHECK


function NETO_CARVING() #5
{
	mkdir CarvedFiles #Main folder that will colect the overall data
bulk_extractor $VERFILE -o CarvedFiles/bulk-DATA 
foremost -i $VERFILE -t all -o CarvedFiles/foremost-extract
binwalk -e $VERFILE --run-as=root -C CarvedFiles/Binwalk-info

	mkdir CarvedFiles/strings_DATA #strings ditctory  
strings $VERFILE | grep -i exe > CarvedFiles/strings_DATA/exe_data.txt
strings $VERFILE | grep -i password > CarvedFiles/strings_DATA/password_data.txt
echo
	LOCATE_PCAP=$(sudo find CarvedFiles -name *.pcap)
	# Check if the find command returned any output
if [ -z "$LOCATE_PCAP" ]; then
	echo "<<<<<<<There are no traces of pcap file>>>>>>"
	sleep 3.0
else
	echo "The following pcap files were found:($LOCATE_PCAP)"
	sleep 3.0
fi
}
NETO_CARVING


function REPORT_ZIP()#6
{
echo "The total filse carved:" > CarvedFiles/report.txt
find CarvedFiles -type f | wc -l >> CarvedFiles/report.txt
echo "Date of analyze:" >> CarvedFiles/report.txt
date >> CarvedFiles/report.txt
	
zip VER.zip -r CarvedFiles
	
rm -r CarvedFiles
echo
echo "<<<<<< A ZIP FILE WAS CREATED CHECK IT OUT! __VER.zip__ >>>>>>"
sleep 4.0
figlet "Round 2 is ready"
echo " ________If you wish to exit (ctrl + z)________"
}
REPORT_ZIP
ROOT_CHECK
TOOL_CHECK
FILE_CHECK
VOL_CHECK
NETO_CARVING
