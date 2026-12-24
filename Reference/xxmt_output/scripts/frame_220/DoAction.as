if(_root.nowplaying != "off")
{
   if((_root.nowfloor == 0 or _root.nowfloor == 20 or _root.nowfloor >= 100 or -24 >= _root.nowfloor) and _root.nowplaying != "start")
   {
      stopAllSounds();
      _root.bgmusic.gotoAndPlay(6);
      _root.nowplaying = "start";
   }
   else if(0 < _root.nowfloor and 19 >= _root.nowfloor and _root.nowplaying != "upper")
   {
      stopAllSounds();
      _root.bgmusic.gotoAndPlay(4);
      _root.nowplaying = "upper";
   }
   else if(_root.nowfloor >= -23 and _root.nowfloor < 0 and _root.nowplaying != "under")
   {
      stopAllSounds();
      _root.bgmusic.gotoAndPlay(2);
      _root.nowplaying = "under";
   }
}
stop();
