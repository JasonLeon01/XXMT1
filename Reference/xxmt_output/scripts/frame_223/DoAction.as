if(_root.nowfloor == 0)
{
   _root.nameofstage = "{invalid_utf8=165}D{invalid_utf8=182}{invalid_utf8=240}";
   _root.currentfloor = "{invalid_utf8=164}J{invalid_utf8=164}f";
}
else if(_root.nowfloor < 0)
{
   _root.nameofstage = "{invalid_utf8=166}a{invalid_utf8=164}U";
   _root.currentfloor = Math.abs(_root.nowfloor) + "F";
}
else if(100 < _root.nowfloor)
{
   _root.nameofstage = "{invalid_utf8=197}]{invalid_utf8=182}{invalid_utf8=240}";
   _root.currentfloor = _root.nowfloor - 100 + "F";
}
else
{
   _root.nameofstage = "{invalid_utf8=165}D{invalid_utf8=182}{invalid_utf8=240}";
   _root.currentfloor = _root.nowfloor + "F";
}
