# raspi-eth-repeater
this uses a rasberrypi to connect to wifi and assign's ipmasqed IP to the ethernet. this creates a private network that cant be accessed by the wifi network but still has internet connection.

connect ethernet to a switch if you want to have more connections

# INSTUCTIONS
intall the github repo 

  if you want change the ip assigned to the ethernet
- you need to change all IP starting 192. to what you want
# now run these if you installed the git repo
1. cd raspi-eth-repeater
2. chmod +x pi-router.sh
3. sudo ./pi-router.sh
4. sudo reboot

## now you should have a simple sucure network repeater with you raspi should 👍
