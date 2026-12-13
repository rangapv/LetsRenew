#!/usr/bin/env bash
#author: rangapv@yahoo.com
#TO-RUN: ./step.sh

#set -e

homedir="/home/ubuntu/node2"
domain="vetrisoft.in"
renewdir="/home/ubuntu/LetsRenew"
path2c="/home/ubuntu/node2/public"
globalk="0"

origin_file="${homedir}/neworiginal.js"
#origin_file="${homedir}/app.js.bkp2.certrenewalfile"
https_file="${homedir}/app.js.https"

#This method is to stop the running app which has https forwards and then load the plain http app version

appkill() {

argarray=("$@")

file1="${argarray[0]}"
app="${argarray[1]}"
s3=`sudo ps -ef |grep -v grep | grep $app > $file1`
s3s="$?"
#echo "the output is $s3"
count=0

echo "inside app kill"

s18=`ps -ef | grep -v grep | grep $app | wc -l`
s18s="$?"

echo "going to kill # $s18 process of $app"

#echo we are killing the current app which is https to run an http similar app for letencrypt challenge to work

if  [ ! -z "$file1" ]
then
while IFS= read -r line
do
    echo "$line"
    count=$((count+1))
    pid1=`echo "$line" | awk '{split($0,a," "); print a[2]}'`
    echo "the pid is $pid1"
    if (( "$pid1" == "1" )) 
    then
       echo "Aborting app kill since pid is 1 which is a ROOT process"
       exit
    else
      if [ "$s3s" == "0" ] && [ ! -z "$file1" ]
      then
          echo "ready to kill the process $pid1 , press any key to continue"
          read inp
          s31=`sudo kill -9 $pid1`
      else
          echo "No process RUNNING app or the file is empty"
      fi
    fi
done < $file1
else
 echo "No process RUNNING for $app or the file is empty"
fi

echo "Total time while loop-run is (count is) $count"
s18=`sudo ps -ef | grep -v grep | grep $app | wc -l`
s18s="$?"
echo "After kill check ----- $s18 process $app"


if ((  ("$s18>0" | bc -l) ))
then
   g0=`sudo ps -ef | grep -v grep | grep $app`
   g1=`sudo ps -ef | grep -v grep | grep $app | wc -l`
   echo "Total process still running is $g1"
   appkill file4.txt app
else
   echo "No-more process of app.js still running..."
fi
}

#This method is to check license validity and the days there-of....

chklis() {
filex1t=`date +%d-%m-%g`

s1=`sudo certbot certificates | grep "VALID" | grep -o "[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}" | tail -1`
s1s="$?"
s11=`date -d ${s1} +%s`
s2=`echo $filex1t | date +%s`


echo "(s1 is $s1, s11 is $s11, s2 is $s2)"
if [ "$s1s" != "0" ]
then
  echo "This box does not have certbot license already issued, this Script is only for existing license renewal on or slighly before expiry..Hence exiting.."
exit
fi

echo "s11 is $s11"
echo "s2 is $s2"

if [ "$(echo "$s11 >= $s2" | bc -l)" -eq 1 ]  && [ "$s1s" == "0" ]
then
   echo "license is still valid"
   diff=`echo "$s11-$s2" | bc -l`
   sec=86400
   days1=`echo "$diff / $sec" | bc`
   echo "days left to renew is \"$days1\" or on \"$s1\""

   echo "press \"y\" key to still renew"
   read input

   if [ "$input" == "y" ]
   then
     echo "continuing to renew license"

     if [ "$(echo "$days1 > 31" | bc -l)" -eq 1 ] && [ "$s1s" == "0" ]
     # if (( ("$days1>31" | bc-l )  ))
     then
       globalk="1"
       earlyd=`date --date="${s1} 30 day ago" +%y-%m-%d`
       echo "Letsencrypt license can be renewed at the most 30 days in advance , current license is valid for another \"$days1\" days, \\n the earliest renewal day would be on \"${earlyd}\". \\n .exiting this script"
       exit
     fi

   else
     globalk="1"
     echo "Pressed key is negative to renewing exiting..."
     exit
   fi

else
   echo "license needs renewal"
fi

}

dependsit() {

echo "Checking to see if you have \"bc\" and \"certbot\" installed in the box"

chkifinsta bc certbot 

}

chkifinsta() {

cmd1=("$@")
tcmd="$#"
insdep=0

echo "the total dep is $tcmd"

for i in "${cmd1[@]}"
do

wc=`which $i`
wcs="$?"

if [[ ( $wcs == "0" ) ]]
then
    echo "\"$i\" is installed proceeding with other checks"
else
    echo "\"$i\"  is not installed .pls install it and then re-run this script for other tasks"
    insdep=1 
fi

done

if (( $insdep == 1 ))
then
   echo "Install all the dependencies and proceed after, exiting now"
   exit
fi

}

#This method is to license renewal and prceeds from here on

renewBegin() {

if [ "$globalk" == "1" ]
then
   exit
else

sc=`crontab -l`
scs="$?"

if [ "$scs" == "0" ] && [ ! -z "$sc" ]
then
  s2=`crontab -r`
  s2s="$?"
fi


if [ "$s2s" == "0" ]
then
   echo "Crontab removed for user Ubuntu"
fi


#Preparing for current app to be stopped for license fetch with backup app with only http and NO-REDIRECTS
appkill file1.txt app

#getting todays date and making a backup of the https app to be restored after certificate success
# Copy only once

filext=`date +%d-%m-%g`

if [ -z "${homedir}/app.js.${filext}" ]
then
s5=`cp ${homedir}/app.js ${homedir}/app.js.${filext}`
s5s="$?"
else
t=1
echo "the file app.js.${filext} already backedup"
fi

#appkill file3.txt app


#if [ ! -z "${homedir}/app.js.${filext}" ]
#then
  echo "The default certificate app is copied to namesake app.js"
  s6=`cp ${origin_file} ${homedir}/app.js`
  s6s="$?" 
  if [ "$s6s" == "0" ]
  then
    s7=`sudo node ${homedir}/app.js >> nodelog  &`
    s7s="$?"
    echo "After starting http file....astatus is $s7s"
    s70=`sudo iptables -t nat -A PREROUTING -i eth0 -p tcp --dport 80 -j REDIRECT --to-port 8000 &`
    #s71=`${renewdir}/firstrunthis.sh &`
    s71s="$?"
    echo "the port redirections tatus is $s71s"
  fi

  app="app" 
  if [ "$s7s" == "0" ]
  then
      s8=`sudo ps -ef | grep -v grep | grep $app | wc -l`
      s8s="$?"
      echo "the total process that is running is $s8"
      echo "the process total status is $s8s"
  fi

  if [ "$s8" -gt "1" ] && [ "$s8s" == "0" ]
  then
      echo "The app with just http and NO-REDIRECTS is up-running so lets start the license-BOT"
      #s9=`sudo certbot certonly --webroot --webroot-path ${path2c} -d ${domain} > certrenew-output.txt`
      echo "the app is running $s8 pls chk..."
      sleep 120s 
      `:> ./certrenew-output.txt`
      s9=`sudo certbot  certonly --webroot -w ${path2c} -d ${domain} -vvv >> ./certrenew-output.txt`
      #s9=`sudo certbot certonly --webroot -w ${path2c} --dry-run -d ${domain} >> ./certrenew-output.txt`
      #sudo certbot certonly --webroot-path /home/ubuntu/node2/public -vvv -d vetrisoft.in
      #this works for dry run uncomment it to test it
      #sudo certbot certonly --webroot -w /home/ubuntu/node2/public --dry-run -vvv -d vetrisoft.in
      sleep 120s 
      s9s="$?"

      pr1=`cat ${renewdir}/certrenew-output.txt | grep "Successfully"`
      pr2="$?"
 
      if [ "$pr2" == "0" ] 
      then
        echo "Certificates Generated Successfully"
      else
        echo "Certificate renewal FAILED"
      fi
  fi

fi

#fi
}

#Now if the certiface renewal is success then lets swap back the http app.js with our already saved https namesake app

post_renew() {

pr1=`cat ./certrenew-output.txt | grep "Successfully"` 
pr2="$?"
echo "pr2 is $pr2 and pr1 is $pr1"
if [ ! -z "$pr1" ]

then
   echo "Calling appkill post renew"
   appkill file2.txt app

    s10=`cp ${https_file} ${homedir}/app.js`
    s10s="$?"
  
    if [ "$s10s" == "0" ] 
    then
    s11=`nohup sudo node ${homedir}/app.js >> nodelog1  &`
    s11s="$?"

     #setting up the crontab for making sure app is running round the clock.Also removes duplicates....
     if [ "$s11s" == "0" ]
     then
     s12=`( crontab -l | grep -v -F /home/ubuntu/secondrunthis.sh ; echo "* * * * * /home/ubuntu/secondrunthis.sh" ) | crontab -`
     s12s="$?"
     fi
    fi

    if (( ("$s11s" == 0 | bc -l) ))
    then
      echo "License Renewal is a Success check the domain \"$domain\" on a Browser to verify!"
    fi

fi

}

#main begins here

dependsit

chklis

renewBegin

post_renew

#
