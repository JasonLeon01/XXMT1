if(_root.nowfloor >= 0 and 20 >= _root.nowfloor)
{
   flor[_root.nowfloor] = "";
   i = 0;
   while(_root.valuey != 12)
   {
      flor[_root.nowfloor] = flor[_root.nowfloor] + eval("_root.p" + _root.valuex + "_" + _root.valuey)._currentframe + "$";
      _root.valuex++;
      if(_root.valuex == 12)
      {
         _root.valuex = 1;
         _root.valuey++;
      }
      i++;
   }
}
else if(_root.nowfloor >= 100)
{
   ofloor[_root.nowfloor - 100] = "";
   i = 0;
   while(_root.valuey != 12)
   {
      ofloor[_root.nowfloor - 100] = ofloor[_root.nowfloor - 100] + eval("_root.p" + _root.valuex + "_" + _root.valuey)._currentframe + "$";
      _root.valuex++;
      if(_root.valuex == 12)
      {
         _root.valuex = 1;
         _root.valuey++;
      }
      i++;
   }
}
else
{
   bfloor[Math.abs(_root.nowfloor)] = "";
   i = 0;
   while(_root.valuey != 12)
   {
      bfloor[Math.abs(_root.nowfloor)] = bfloor[Math.abs(_root.nowfloor)] + eval("_root.p" + _root.valuex + "_" + _root.valuey)._currentframe + "$";
      _root.valuex++;
      if(_root.valuex == 12)
      {
         _root.valuex = 1;
         _root.valuey++;
      }
      i++;
   }
}
_root.valuex = 1;
_root.valuey = 1;
if(_root.direction2 == "ups")
{
   _root.nowfloor += 1;
}
else if(_root.direction2 == "downs")
{
   _root.nowfloor -= 1;
}
else if(_root.direction2 == "gomo")
{
   if(_root.nowfloor == 10)
   {
      _root.nowfloor = 110;
   }
   if(_root.nowfloor == 17)
   {
      _root.nowfloor = 101;
   }
   if(_root.nowfloor == -9)
   {
      _root.nowfloor = 106;
   }
   if(_root.nowfloor == -17)
   {
      _root.nowfloor = 107;
   }
   if(_root.nowfloor == -22)
   {
      _root.nowfloor = 109;
   }
   if(_root.nowfloor == -25)
   {
      _root.nowfloor = 108;
   }
   _root.sound.gotoAndPlay(14);
}
else if(_root.direction2 == "backmo")
{
   if(_root.nowfloor == 101)
   {
      _root.nowfloor = 17;
   }
   if(_root.nowfloor == 106)
   {
      _root.nowfloor = -9;
   }
   if(_root.nowfloor == 107)
   {
      _root.nowfloor = -17;
   }
   if(_root.nowfloor == 109)
   {
      _root.nowfloor = -22;
   }
   if(_root.nowfloor == 110)
   {
      _root.nowfloor = 10;
   }
   _root.sound.gotoAndPlay(14);
}
if(_root.nowfloor >= 0 and 20 >= _root.nowfloor)
{
   if(_root.maxgoo < _root.nowfloor)
   {
      _root.maxgoo = _root.nowfloor;
   }
}
else if(_root.nowfloor < 0)
{
   if(_root.nowfloor < _root.maxgou)
   {
      _root.maxgou = _root.nowfloor;
   }
}
