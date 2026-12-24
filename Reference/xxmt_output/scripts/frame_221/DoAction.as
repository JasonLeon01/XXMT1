if(_root.mapcode == "11111")
{
   _root.mapcode = flor[0];
   flor[0] = "";
   _root.valuex = 1;
   _root.valuey = 1;
   i = 0;
   while(i < _root.mapcode.length)
   {
      if(_root.mapcode.substr(i,1) == "$")
      {
         _root.valuex++;
         if(_root.valuex == 12)
         {
            _root.valuex = 1;
            _root.valuey++;
         }
         flor[0] += _root.mapcode.substr(i,1);
         if(_root.valuex == 2 and _root.valuey == 2)
         {
            flor[0] += "125";
         }
         if(_root.valuex == 3 and _root.valuey == 2)
         {
            flor[0] += "132";
         }
      }
      else if(!(_root.valuex == 2 and _root.valuey == 2) and !(_root.valuex == 3 and _root.valuey == 2))
      {
         flor[0] += _root.mapcode.substr(i,1);
      }
      i++;
   }
   _root.valuex = 1;
   _root.valuey = 1;
   _root.mapcode = "";
   gotoAndStop(220);
}
else if(_root.mapcode == "22222")
{
   bfloor[24] = "91$91$91$91$91$125$126$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$91$";
   _root.mapcode = "";
   gotoAndStop(220);
}
else if(_root.mapcode == "save")
{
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
         bfloor[Math.abs(_root.nowfloor)] = bfloor[Math.abs(_root.nowfloor)] + eval("_root.p" + _root.valuex + "_" + _root.valuey)._currentFrame + "$";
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
   _root.count = 0;
   i = 0;
   while(save.length >= i)
   {
      _root.createTextField("save" + _root.which + save[i],1,-500,-500,50,10);
      _root["save" + _root.which + save[i]] = _root[save[i]];
      i++;
   }
   i = 0;
   while(20 >= i)
   {
      _root["savefloor" + _root.which][i] = flor[i];
      i++;
   }
   i = 1;
   while(10 >= i)
   {
      _root["saveofloor" + _root.which][i] = ofloor[i];
      i++;
   }
   i = 1;
   while(25 >= i)
   {
      _root["savebfloor" + _root.which][i] = bfloor[i];
      i++;
   }
   _root.mapcode = "";
   _root.control = 2;
   _root.getitem.itemname = "{invalid_utf8=188}ƾ{invalid_utf8=218}" + _root.which + ",{invalid_utf8=184}{invalid_utf8=234}{invalid_utf8=174}{invalid_utf8=198}{invalid_utf8=166}{invalid_utf8=168}{invalid_utf8=165}\\{invalid_utf8=171}O{invalid_utf8=166}s";
   _root.getitem.play();
   gotoAndStop(220);
}
else if(_root.mapcode == "load")
{
   i = 0;
   while(save.length >= i)
   {
      _root[save[i]] = _root["save" + _root.which + save[i]];
      i++;
   }
   i = 0;
   while(20 >= i)
   {
      flor[i] = _root["savefloor" + _root.which][i];
      i++;
   }
   i = 1;
   while(10 >= i)
   {
      ofloor[i] = _root["saveofloor" + _root.which][i];
      i++;
   }
   i = 1;
   while(25 >= i)
   {
      bfloor[i] = _root["savebfloor" + _root.which][i];
      i++;
   }
   _root.mapcode = "";
   gotoAndPlay(201);
}
else
{
   gotoAndStop(220);
}
