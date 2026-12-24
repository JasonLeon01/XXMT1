on(keyPress "s"){
   if(_root.control == 0)
   {
      if(_root.nowplaying == "off")
      {
         if(_root.nowfloor == 0 or _root.nowfloor == 20 or -24 >= _root.nowfloor or _root.nowfloor >= 101 and _root.nowplaying != "start")
         {
            _root.bgmusic.gotoAndPlay(6);
            _root.nowplaying = "start";
         }
         else if(0 < _root.nowfloor and 19 >= _root.nowfloor and _root.nowplaying != "upper")
         {
            _root.bgmusic.gotoAndPlay(4);
            _root.nowplaying = "upper";
         }
         else if(_root.nowfloor < 0 and _root.nowplaying != "under")
         {
            _root.bgmusic.gotoAndPlay(2);
            _root.nowplaying = "under";
         }
      }
      else
      {
         stopAllSounds();
         _root.bgmusic.gotoAndStop(1);
         _root.nowplaying = "off";
      }
   }
}
