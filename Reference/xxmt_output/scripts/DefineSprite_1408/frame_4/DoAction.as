if(_root.vsmode.monsmiss >= random(100))
{
   _root.vsmode.monsmissed.gotoAndPlay(2);
   _root.vsmode.instimes--;
}
else
{
   if(_root.king / 3 >= random(100) and _root.king == 30 and _root.mapcode != 37 and _root.mapcode != 42)
   {
      _root.count = Math.round(monsdf / 1.3);
      monsdf -= _root.count;
      _root.king = 38;
      _root.vsmode.re_hit.gotoAndPlay(11);
   }
   if(_root.nearat >= _root.vsmode.monsdf - _root.vsmode.insat)
   {
      if(_root.vsmode.monsdf >= _root.vsmode.insat)
      {
         _root.vsmode.damage = 1;
      }
      else
      {
         _root.vsmode.damage = _root.vsmode.insat - _root.vsmode.monsdf;
      }
      if(_root.brave * 5 >= random(100) and _root.brave == 3)
      {
         if(insdf < monsat and _root.mapcode != 20)
         {
            _root.vsmode.damage += Math.round(insdf / 4);
            _root.vsmode.re_start.play();
         }
      }
      if(_root.heavyda >= random(100))
      {
         _root.vsmode.damage *= 2;
         _root.vsmode.monschit.gotoAndPlay(_root.attype);
      }
      else
      {
         _root.vsmode.monshit.gotoAndPlay(_root.attype);
      }
      if(_root.vsmode.damage >= _root.vsmode.monshp)
      {
         _root.vsmode.monshp = 0;
      }
      else
      {
         _root.vsmode.monshp -= _root.vsmode.damage;
         _root.vsmode.instimes--;
      }
   }
   else
   {
      _root.vsmode.monshit.gotoAndPlay(14);
      _root.vsmode.instimes--;
   }
   if(_root.king == 38)
   {
      _root.king = 30;
      monsdf += _root.count;
      _root.count = 0;
   }
}
