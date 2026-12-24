_root.mapcode = "";
_root.valuex = 1;
_root.valuey = 1;
i = 0;
while(_root.valuey != 12)
{
   _root.mapcode = _root.mapcode + eval("_root.p" + _root.valuex + "_" + _root.valuey)._currentFrame + "$";
   _root.valuex++;
   if(_root.valuex == 12)
   {
      _root.valuex = 1;
      _root.valuey++;
   }
   i++;
}
_root.valuex = _root.nowfloor;
_root.nowfloor = _root.wantgoo;
_root.valuey = 1;
_root.gotoAndPlay(242);
gotoAndStop(1);
