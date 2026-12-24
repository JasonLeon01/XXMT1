if(_root.vsmode.monshp == 0)
{
   gotoAndPlay(29);
}
else if(_root.vsmode.inshp == 0)
{
   if(0 < _root.life)
   {
      _root.life--;
      inshp = 2000;
      _root.sound.gotoAndPlay(18);
      meme.me_eff.gotoAndPlay(2);
      if(_root.vsmode.monstimes == 0)
      {
         _root.vsmode.monstimes = monstertimes[_root.mapcode];
         gotoAndPlay(3);
      }
      else
      {
         gotoAndPlay(16);
      }
   }
   else
   {
      _root.hp = 0;
      gotoAndPlay(38);
   }
}
else if(_root.vsmode.monstimes == 0)
{
   _root.vsmode.monstimes = monstertimes[_root.mapcode];
   gotoAndPlay(3);
}
else
{
   gotoAndPlay(16);
}
