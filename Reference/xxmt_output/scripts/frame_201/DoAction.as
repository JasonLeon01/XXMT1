if(_root.nowfloor >= 100)
{
   i = 0;
   while(i < ofloor[_root.nowfloor - 100].length)
   {
      if(ofloor[_root.nowfloor - 100].substr(i,1) != " ")
      {
         if(ofloor[_root.nowfloor - 100].substr(i,1) != "$")
         {
            _root.plzgo += ofloor[_root.nowfloor - 100].substr(i,1);
         }
         else
         {
            _root["p" + _root.valuex + "_" + _root.valuey].gotoAndStop(_root.plzgo);
            _root.valuex++;
            if(_root.valuex == 12)
            {
               _root.valuex = 1;
               _root.valuey++;
            }
            _root.plzgo = "";
         }
      }
      i++;
   }
}
else if(_root.nowfloor >= 0 and 20 >= _root.nowfloor)
{
   i = 0;
   while(i < flor[_root.nowfloor].length)
   {
      if(flor[_root.nowfloor].substr(i,1) != " ")
      {
         if(flor[_root.nowfloor].substr(i,1) != "$")
         {
            _root.plzgo += flor[_root.nowfloor].substr(i,1);
         }
         else
         {
            _root["p" + _root.valuex + "_" + _root.valuey].gotoAndStop(_root.plzgo);
            _root.valuex++;
            if(_root.valuex == 12)
            {
               _root.valuex = 1;
               _root.valuey++;
            }
            _root.plzgo = "";
         }
      }
      i++;
   }
}
else if(_root.nowfloor < 0)
{
   i = 0;
   while(i < bfloor[Math.abs(_root.nowfloor)].length)
   {
      if(bfloor[Math.abs(_root.nowfloor)].substr(i,1) != " ")
      {
         if(bfloor[Math.abs(_root.nowfloor)].substr(i,1) != "$")
         {
            _root.plzgo += bfloor[Math.abs(_root.nowfloor)].substr(i,1);
         }
         else
         {
            _root["p" + _root.valuex + "_" + _root.valuey].gotoAndStop(_root.plzgo);
            _root.valuex++;
            if(_root.valuex == 12)
            {
               _root.valuex = 1;
               _root.valuey++;
            }
            _root.plzgo = "";
         }
      }
      i++;
   }
}
_root.valuex = 1;
_root.valuey = 1;
_root.mememe._x = (5 + _root.currentx) * 32;
_root.mememe._y = _root.currenty * 32;
_root.control = 0;
