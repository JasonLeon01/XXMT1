_root.control = 2;
_root.fly = 1;
_root.getitem.itemname = "{invalid_utf8=182}��{invalid_utf8=247}{invalid_utf8=166}{invalid_utf8=226}{invalid_utf8=166}Ю{invalid_utf8=218},{invalid_utf8=171}{invalid_utf8=246}\'F\'{invalid_utf8=193}{invalid_utf8=228}{invalid_utf8=165}i{invalid_utf8=177}Ұʭ{invalid_utf8=184}{invalid_utf8=166}{invalid_utf8=230}{invalid_utf8=165}\\{invalid_utf8=175}{invalid_utf8=224}";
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
