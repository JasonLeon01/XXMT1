_root.control = 2;
_root.getitem.itemname = "{invalid_utf8=164}{invalid_utf8=223}{invalid_utf8=195}{invalid_utf8=232},{invalid_utf8=171}{invalid_utf8=246}\'D\'{invalid_utf8=193}{invalid_utf8=228}{invalid_utf8=165}i{invalid_utf8=170}{invalid_utf8=190}{invalid_utf8=185}D{invalid_utf8=169}Ǫ{invalid_utf8=171}{invalid_utf8=170}{invalid_utf8=186}{invalid_utf8=175}{invalid_utf8=224}{invalid_utf8=164}O";
_root.getitem.play();
_root.ddd = 1;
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
