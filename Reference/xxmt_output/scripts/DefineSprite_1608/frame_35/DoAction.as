_root.control = 2;
_root.getitem.itemname = "{invalid_utf8=168}{invalid_utf8=226}{invalid_utf8=193}{invalid_utf8=251}{invalid_utf8=172}{invalid_utf8=245}{invalid_utf8=196}{invalid_utf8=95}{invalid_utf8=165}{invalid_utf8=219},{invalid_utf8=167}{invalid_utf8=240}{invalid_utf8=192}{invalid_utf8=187}{invalid_utf8=164}O+4";
_root.getitem.play();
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
