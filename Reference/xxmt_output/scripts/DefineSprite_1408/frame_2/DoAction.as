if(_root.direction == "up")
{
   ifup();
}
else if(_root.direction == "down")
{
   ifdown();
}
else if(_root.direction == "left")
{
   ifleft();
}
else if(_root.direction == "right")
{
   ifright();
}
_root.vsmode.monsphoto.gotoAndStop(_root.mapcode);
_root.vsmode.nameofmons = monstername[_root.mapcode];
_root.vsmode.monshp = monsterhp[_root.mapcode];
if(_root.mapcode == 31)
{
   if(monsterat[_root.mapcode] < _root.at)
   {
      _root.vsmode.monsat = _root.at;
   }
   else
   {
      _root.vsmode.monsat = monsterat[_root.mapcode];
   }
}
else if(_root.mapcode == 36)
{
   _root.vsmode.monsat = _root.at + 250;
}
else if(_root.mapcode == 37)
{
   _root.vsmode.monsat = _root.at + 400;
}
else
{
   _root.vsmode.monsat = monsterat[_root.mapcode];
}
if(_root.mapcode == 20)
{
   if(monsterdf[_root.mapcode] < _root.at)
   {
      _root.vsmode.monsdf = _root.at;
   }
   else
   {
      _root.vsmode.monsdf = monsterdf[_root.mapcode];
   }
}
else if(_root.mapcode >= 4 and 8 >= _root.mapcode or _root.mapcode == 38 or _root.mapcode == 39)
{
   if(_root.betterdf == 1)
   {
      if(monsterdf[_root.mapcode] < Math.round(_root.df / 3))
      {
         _root.vsmode.monsdf = 0;
      }
      else
      {
         _root.vsmode.monsdf = monsterdf[_root.mapcode] - Math.round(_root.df / 3);
      }
   }
   else
   {
      _root.vsmode.monsdf = monsterdf[_root.mapcode];
   }
}
else
{
   _root.vsmode.monsdf = monsterdf[_root.mapcode];
}
_root.vsmode.monsmiss = monstermiss[_root.mapcode];
_root.vsmode.inshp = _root.hp;
_root.vsmode.insat = _root.at;
_root.vsmode.insdf = _root.df;
_root.vsmode.insmiss = _root.miss;
_root.vsmode.monstimes = monstertimes[_root.mapcode];
_root.vsmode.instimes = _root.attimes;
