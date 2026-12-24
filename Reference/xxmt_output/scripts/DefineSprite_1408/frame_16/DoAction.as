if(_root.mapcode == 36 or _root.mapcode == 37)
{
   mehit.gotoAndPlay(97);
   stop();
}
else if(_root.vsmode.insmiss >= random(100))
{
   if(1 < _root.intter and _root.intter >= random(100))
   {
      if(_root.neardf >= _root.vsmode.insdf - _root.vsmode.monsat)
      {
         if(_root.vsmode.insdf >= _root.vsmode.monsat)
         {
            _root.vsmode.damage = 1;
         }
         else
         {
            _root.vsmode.damage = _root.vsmode.monsat - _root.vsmode.insdf;
         }
      }
      else
      {
         _root.vsmode.damage = 0;
      }
      _root.vsmode.heal.play();
      if(_root.intter == 60)
      {
         if(inshp < 300)
         {
            _root.vsmode.inshp = _root.vsmode.inshp + Math.round(_root.vsmode.monsat / 5) + 100;
         }
         else
         {
            _root.vsmode.inshp += Math.round(_root.vsmode.monsat / 5);
         }
      }
      else if(_root.intter == 80)
      {
         if(inshp < 300)
         {
            _root.vsmode.inshp = _root.vsmode.inshp + Math.round(_root.vsmode.monsat / 5) + 200;
         }
         else
         {
            _root.vsmode.inshp += Math.round(_root.vsmode.monsat / 5);
         }
      }
      else if(_root.intter == 100)
      {
         if(inshp < 300)
         {
            _root.vsmode.inshp = _root.vsmode.inshp + Math.round(_root.vsmode.monsat / 5) + 300;
         }
         else
         {
            _root.vsmode.inshp += Math.round(_root.vsmode.monsat / 5);
         }
      }
      _root.vsmode.monstimes--;
   }
   else
   {
      _root.vsmode.memissed.gotoAndPlay(2);
      _root.vsmode.monstimes--;
   }
}
else if(_root.mapcode >= 4 and 8 >= _root.mapcode or _root.mapcode == 24 or _root.mapcode == 38 or _root.mapcode == 39)
{
   _root.vsmode.damage = _root.vsmode.monsat;
   if(_root.intter - 80 >= random(100))
   {
      if(_root.intter == 100)
      {
         healhp = healhp + damage + random(20);
         damage -= 100;
         re_start.gotoAndPlay(2);
      }
   }
   if(monsterheavy[_root.mapcode] >= random(100))
   {
      _root.vsmode.damage *= 2;
      _root.vsmode.mechit.gotoAndPlay(monsterattype[_root.mapcode]);
   }
   else
   {
      _root.vsmode.mehit.gotoAndPlay(monsterattype[_root.mapcode]);
   }
   if(_root.vsmode.damage >= _root.vsmode.inshp)
   {
      _root.vsmode.inshp = 0;
   }
   else
   {
      _root.vsmode.inshp -= _root.vsmode.damage;
      _root.vsmode.monstimes--;
   }
}
else
{
   if(1 < _root.king and _root.king / 2 >= random(100))
   {
      _root.vsmode.re_start.gotoAndPlay(2);
      if(_root.neardf >= _root.vsmode.insdf - _root.vsmode.monsat)
      {
         if(_root.vsmode.insdf >= _root.vsmode.monsat)
         {
            _root.vsmode.damage = 1;
         }
         else
         {
            _root.vsmode.damage = _root.vsmode.monsat - _root.vsmode.insdf;
         }
      }
      else
      {
         _root.vsmode.damage = 0;
      }
      _root.vsmode.re_hit.gotoAndPlay(2);
      if(_root.king == 10)
      {
         if(Math.round(_root.vsmode.damage / 2) >= _root.vsmode.monshp)
         {
            _root.vsmode.monshp = 0;
         }
         else
         {
            _root.vsmode.inshp -= _root.vsmode.damage;
            _root.vsmode.monshp -= Math.round(_root.vsmode.damage / 2);
         }
      }
      else if(_root.king == 20)
      {
         if(_root.vsmode.damage >= _root.vsmode.monshp)
         {
            _root.vsmode.monshp = 0;
         }
         else
         {
            _root.vsmode.inshp -= Math.round(_root.vsmode.damage / 2);
            _root.vsmode.monshp -= _root.vsmode.damage;
         }
      }
      else if(_root.king == 30)
      {
         if(_root.mapcode != 41 and _root.mapcode != 42 and _root.mapcode != 2)
         {
            if(Math.round(_root.vsmode.monsat / 2) >= _root.vsmode.monshp)
            {
               _root.vsmode.monshp = 0;
            }
            else
            {
               _root.vsmode.inshp -= Math.round(_root.vsmode.damage / 3);
               _root.vsmode.monshp -= Math.round(_root.vsmode.monsat / 3);
            }
         }
      }
      _root.vsmode.monstimes--;
   }
   else
   {
      if(_root.king / 2 >= random(100) and (_root.king == 30 or _root.king == 20))
      {
         insdf *= 2;
         _root.king += 9;
         _root.vsmode.re_start.play();
      }
      if(_root.neardf >= _root.vsmode.insdf - _root.vsmode.monsat)
      {
         if(_root.vsmode.insdf >= _root.vsmode.monsat)
         {
            _root.vsmode.damage = 1;
         }
         else
         {
            _root.vsmode.damage = _root.vsmode.monsat - _root.vsmode.insdf;
         }
         if(_root.intter - 70 >= random(100))
         {
            if(_root.intter == 100 or _root.intter == 80)
            {
               healhp += random(30);
               damage -= 50;
               re_start.gotoAndPlay(2);
            }
         }
         if(monsterheavy[_root.mapcode] >= random(100))
         {
            _root.vsmode.damage *= 2;
            _root.vsmode.mechit.gotoAndPlay(monsterattype[_root.mapcode]);
         }
         else
         {
            _root.vsmode.mehit.gotoAndPlay(monsterattype[_root.mapcode]);
         }
         if(_root.vsmode.damage >= _root.vsmode.inshp)
         {
            _root.vsmode.inshp = 0;
         }
         else
         {
            _root.vsmode.inshp -= _root.vsmode.damage;
            _root.vsmode.monstimes--;
         }
      }
      else if(15 >= random(100))
      {
         if(monsdf < insat and _root.king != 39)
         {
            re_start.gotoAndPlay(10);
            stop();
         }
      }
      else
      {
         if(_root.brave >= 1)
         {
            _root.vsmode.mehit.gotoAndPlay(91);
         }
         else if(_root.intter >= 1)
         {
            _root.vsmode.mehit.gotoAndPlay(78);
         }
         else if(_root.king >= 1)
         {
            _root.vsmode.mehit.gotoAndPlay(84);
         }
         else
         {
            _root.vsmode.mehit.gotoAndPlay(14);
         }
         _root.vsmode.monstimes--;
      }
   }
   if(monsterpri[_root.mapcode] >= random(99) + 1 and _root.stats == "{invalid_utf8=165}{invalid_utf8=191}{invalid_utf8=177}`")
   {
      _root.stats = "{invalid_utf8=164}{invalid_utf8=164}{invalid_utf8=172}r";
   }
   if(monstercheap[_root.mapcode] >= random(99) + 1 and _root.stats == "{invalid_utf8=165}{invalid_utf8=191}{invalid_utf8=177}`")
   {
      _root.stats = "{invalid_utf8=176}I{invalid_utf8=174}z{invalid_utf8=164}{invalid_utf8=164}";
   }
   if(_root.king == 39 or _root.king == 29)
   {
      _root.king -= 9;
      insdf /= 2;
   }
}
