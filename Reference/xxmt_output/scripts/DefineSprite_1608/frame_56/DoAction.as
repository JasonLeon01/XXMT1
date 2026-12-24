_root.control = 0;
if(_root.direction == "up")
{
   eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(126);
}
else if(_root.direction == "down")
{
   eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1)).gotoAndStop(126);
}
else if(_root.direction == "left")
{
   eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty).gotoAndStop(126);
}
else if(_root.direction == "right")
{
   eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty).gotoAndStop(126);
}
gotoAndStop(1);
