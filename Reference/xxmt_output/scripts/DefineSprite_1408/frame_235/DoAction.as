_root.count = 3;
i = _root.vsmode.de1.photoagain._currentframe - 1;
while(0 < i and _root.count != 0)
{
   if(0 < moncount[i])
   {
      _root.vsmode["de" + _root.count].gotoAndStop(2);
      _root.vsmode["de" + _root.count].photoagain.gotoAndStop(i);
      _root.vsmode["de" + _root.count].nameagain = monstername[i];
      _root.vsmode["de" + _root.count].hpagain = monsterhp[i];
      if(i == 31)
      {
         if(monsterat[i] < _root.at)
         {
            _root.vsmode["de" + _root.count].atagain = _root.at;
         }
         else
         {
            _root.vsmode["de" + _root.count].atagain = monsterat[i];
         }
      }
      else if(i == 36)
      {
         _root.vsmode["de" + _root.count].atagain = _root.at + 250;
      }
      else if(i == 37)
      {
         _root.vsmode["de" + _root.count].atagain = _root.at + 400;
      }
      else
      {
         _root.vsmode["de" + _root.count].atagain = monsterat[i];
      }
      if(i == 20)
      {
         if(monsterdf[i] < _root.df)
         {
            _root.vsmode["de" + _root.count].dfagain = _root.df;
         }
         else
         {
            _root.vsmode["de" + _root.count].dfagain = monsterdf[i];
         }
      }
      else if(i >= 4 and 8 >= i or i == 38 or i == 39)
      {
         if(_root.betterdf == 1)
         {
            if(monsterdf[i] < Math.round(_root.df / 3))
            {
               _root.vsmode["de" + _root.count].dfagain = 0;
            }
            else
            {
               _root.vsmode["de" + _root.count].dfagain = monsterdf[i] - Math.round(_root.df / 3);
            }
         }
         else
         {
            _root.vsmode["de" + _root.count].dfagain = monsterdf[i];
         }
      }
      else
      {
         _root.vsmode["de" + _root.count].dfagain = monsterdf[i];
      }
      _root.vsmode["de" + _root.count].missagain = monstermiss[i];
      _root.vsmode["de" + _root.count].expagain = monsterexp[i];
      _root.vsmode["de" + _root.count].goldagain = monstergold[i];
      _root.vsmode["de" + _root.count].timesagain = monstertimes[i];
      showspecial();
      calesda();
      _root.vsmode["de" + _root.count].damageagain = _root.esda;
      _root.count--;
   }
   i--;
}
gotoAndStop(233);
