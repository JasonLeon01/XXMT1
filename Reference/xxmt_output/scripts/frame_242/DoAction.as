if(_root.nowfloor == 0)
{
   _root.currentfloor = "{invalid_utf8=166}a{invalid_utf8=164}U";
}
else if(_root.nowfloor < 0)
{
   _root.currentfloor = Math.abs(_root.nowfloor) + "F";
}
else
{
   _root.currentfloor = _root.nowfloor + "F";
}
if(_root.valuex < 0)
{
   bfloor[Math.abs(_root.valuex)] = _root.mapcode;
}
else
{
   flor[_root.valuex] = _root.mapcode;
}
_root.valuex = 1;
_root.mapcode = "";
_root.control = 0;
_root.fly = 1;
gotoAndPlay(201);
