function calesda()
{
   _root.turn = monsterhp[i] / ((_root.at - monsterdf[i]) * _root.attimes);
   if(Math.round(_root.turn) < _root.turn)
   {
      _root.turn = Math.round(_root.turn);
   }
   else
   {
      _root.turn = Math.round(_root.turn) - 1;
   }
   if(_root.vsmode["de" + _root.count].dfagain < _root.at)
   {
      if(_root.vsmode["de" + _root.count].photoagain._currentframe >= 4 and 8 >= _root.vsmode["de" + _root.count].photoagain._currentframe or _root.vsmode["de" + _root.count].photoagain._currentframe == 24 or _root.vsmode["de" + _root.count].photoagain._currentframe == 38 or _root.vsmode["de" + _root.count].photoagain._currentframe == 39)
      {
         _root.esda = _root.vsmode["de" + _root.count].atagain * monstertimes[i] * _root.turn;
      }
      else if(_root.df < _root.vsmode["de" + _root.count].atagain)
      {
         _root.esda = (_root.vsmode["de" + _root.count].atagain - _root.df) * monstertimes[i] * _root.turn;
      }
      else if(_root.df - _root.vsmode["de" + _root.count].atagain >= 0 and 20 >= _root.df - _root.vsmode["de" + _root.count].atagain)
      {
         _root.esda = 1 * monstertimes[i] * _root.turn;
      }
      else if(_root.neardf < _root.df - _root.vsmode["de" + _root.count].atagain)
      {
         _root.esda = 0;
      }
   }
   else if(_root.vsmode["de" + _root.count].dfagain - _root.at >= 0 and _root.nearat >= monsterdf[i] - _root.at)
   {
      if(_root.vsmode["de" + _root.count].photoagain._currentframe >= 4 and 8 >= _root.vsmode["de" + _root.count].photoagain._currentframe or _root.vsmode["de" + _root.count].photoagain._currentframe == 24 or _root.vsmode["de" + _root.count].photoagain._currentframe == 38 or _root.vsmode["de" + _root.count].photoagain._currentframe == 39)
      {
         _root.esda = _root.vsmode["de" + _root.count].atagain * monstertimes[i] * monsterhp[i];
      }
      else if(_root.df < _root.vsmode["de" + _root.count].atagain)
      {
         _root.esda = (_root.vsmode["de" + _root.count].atagain - _root.df) * monstertimes[i] * monsterhp[i];
      }
      else if(_root.df - _root.vsmode["de" + _root.count].atagain >= 0 and _root.neardf >= _root.df - _root.vsmode["de" + _root.count].atagain)
      {
         _root.esda = 1 * monstertimes[i] * monsterhp[i];
      }
      else if(_root.neardf < _root.df - _root.vsmode["de" + _root.count].atagain)
      {
         _root.esda = 0;
      }
   }
   else if(_root.nearat < _root.vsmode["de" + _root.count].dfagain - _root.at)
   {
      _root.esda = 9999999;
   }
}
function showspecial()
{
   if(0 < monsterpri[i])
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=172}r{invalid_utf8=167}{invalid_utf8=240}��";
   }
   if(0 < monstercheap[i])
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=176}I{invalid_utf8=174}z{invalid_utf8=167}{invalid_utf8=240}��";
   }
   if(monsterpri[i] < 0 and monstercheap[i] < 0)
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=168}S{invalid_utf8=166}{invalid_utf8=179}";
   }
   if(i >= 4 and 8 >= i or (i == 24 or i == 38 or i == 39))
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=167}{invalid_utf8=240}{invalid_utf8=192}{invalid_utf8=187}{invalid_utf8=181}L{invalid_utf8=181}{invalid_utf8=248}{invalid_utf8=168}{invalid_utf8=190}{invalid_utf8=191}m{invalid_utf8=164}O";
   }
   if(i == 9 or i == 10 or i == 44 or i == 45)
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=166}h{invalid_utf8=172}q{invalid_utf8=167}{invalid_utf8=240}��";
   }
   if(i >= 29 and 31 >= i)
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=165}{invalid_utf8=178}{invalid_utf8=177}{invalid_utf8=254}{invalid_utf8=188}C";
   }
   if(i == 22 or i == 23)
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=166}A{invalid_utf8=165}ͯ{invalid_utf8=224}{invalid_utf8=164}O";
   }
   if(i == 20)
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=197}{invalid_utf8=220}{invalid_utf8=181}w";
   }
   if(i == 36 or i == 37)
   {
      _root.vsmode["de" + _root.count].special = "{invalid_utf8=175}S{invalid_utf8=174}{invalid_utf8=237}{invalid_utf8=190}{invalid_utf8=212}{invalid_utf8=176}{invalid_utf8=171}";
   }
}
_root.control = 3;
_root.ddd = 0;
_root.vsmode.de1.damageagain = 0;
_root.vsmode.de2.damageagain = 0;
_root.vsmode.de3.damageagain = 0;
i = 0;
while(46 >= i)
{
   moncount[i] = 0;
   i++;
}
i = 0;
while(_root.valuex != 11 or _root.valuey != 12)
{
   _root.countt = _root["p" + _root.valuex + "_" + _root.valuey]._currentframe;
   _root.valuex++;
   if(_root.valuex == 12)
   {
      _root.valuex = 1;
      _root.valuey++;
   }
   if(46 >= _root.countt)
   {
      moncount[_root.countt]++;
   }
   i++;
}
_root.valuex = 0;
_root.valuey = 0;
i = 0;
while(46 >= i)
{
   if(0 < moncount[i])
   {
      _root.valuex++;
      if(_root.valuex == 4)
      {
         _root.valuex = 1;
         _root.valuey++;
      }
   }
   i++;
}
_root.canup = _root.valuey;
_root.valuex = 0;
_root.valuey = 0;
_root.countt = 0;
