_root.exp += monsterexp[_root.mapcode];
_root.gold += monstergold[_root.mapcode];
_root.hp = _root.vsmode.inshp;
_root.control = 0;
if(_root.direction == "up")
{
   if(eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1))._currentframe == 22)
   {
      eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(21);
   }
   else if(eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1))._currentframe == 23)
   {
      eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(22);
   }
   else if(3 >= eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1))._currentframe)
   {
      eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(126);
      eval("_root.p" + _root.currentx + "_" + (_root.currenty - 2)).gotoAndStop(126);
      eval("_root.p" + _root.currentx + "_" + (_root.currenty - 3)).gotoAndStop(126);
      eval("_root.p" + (_root.currentx - 1) + "_" + (_root.currenty - 1)).gotoAndStop(126);
      eval("_root.p" + (_root.currentx - 1) + "_" + (_root.currenty - 2)).gotoAndStop(126);
      eval("_root.p" + (_root.currentx - 1) + "_" + (_root.currenty - 3)).gotoAndStop(126);
      eval("_root.p" + (_root.currentx + 1) + "_" + (_root.currenty - 1)).gotoAndStop(126);
      eval("_root.p" + (_root.currentx + 1) + "_" + (_root.currenty - 2)).gotoAndStop(126);
      eval("_root.p" + (_root.currentx + 1) + "_" + (_root.currenty - 3)).gotoAndStop(126);
   }
   else
   {
      eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(126);
   }
}
else if(_root.direction == "down")
{
   if(eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe == 22)
   {
      eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1)).gotoAndStop(21);
   }
   else if(eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe == 23)
   {
      eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1)).gotoAndStop(22);
   }
   else
   {
      eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1)).gotoAndStop(126);
   }
}
else if(_root.direction == "left")
{
   if(eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty)._currentframe == 22)
   {
      eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty).gotoAndStop(21);
   }
   else if(eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty)._currentframe == 23)
   {
      eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty).gotoAndStop(22);
   }
   else
   {
      eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty).gotoAndStop(126);
   }
}
else if(eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe == 22)
{
   eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty).gotoAndStop(21);
}
else if(eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe == 23)
{
   eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty).gotoAndStop(22);
}
else
{
   eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty).gotoAndStop(126);
}
if(_root.stats == "{invalid_utf8=176}I{invalid_utf8=174}z{invalid_utf8=164}{invalid_utf8=164}")
{
   _root.cheapat += _root.at - Math.round(_root.at / 2);
   _root.cheapdf += _root.df - Math.round(_root.df / 2);
   _root.cheapmiss += _root.miss - Math.round(_root.miss / 2);
   _root.at -= _root.cheapat;
   _root.df -= _root.cheapdf;
   _root.miss -= _root.cheapmiss;
   _root.stats = "{invalid_utf8=176}I{invalid_utf8=174}z";
}
if(_root.mapcode == 47)
{
   _root.goshop = 997;
   _root.shop.gotoAndPlay(2);
   _root.control = 1;
}
if(0 < healhp)
{
   _root.control = 2;
   _root.hp += healhp;
   _root.getitem.itemname = "{invalid_utf8=166}{invalid_utf8=172}{invalid_utf8=182}{invalid_utf8=176}{invalid_utf8=170}{invalid_utf8=186}{invalid_utf8=175}{invalid_utf8=224}{invalid_utf8=182}q,HP{invalid_utf8=166}^{invalid_utf8=180}_" + healhp;
   _root.getitem.play();
}
healhp = 0;
gotoAndStop(1);
