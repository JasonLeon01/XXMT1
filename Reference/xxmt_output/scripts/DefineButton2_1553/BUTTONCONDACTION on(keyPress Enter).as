on(keyPress "<Enter>"){
   if(_root.gold >= 700)
   {
      _root.control = 2;
      _root.getitem.itemname = "{invalid_utf8=197}]{invalid_utf8=170}k{invalid_utf8=197}@{invalid_utf8=178}{invalid_utf8=197},{invalid_utf8=197}]{invalid_utf8=170}k{invalid_utf8=174}v{invalid_utf8=168}{invalid_utf8=190}{invalid_utf8=191}m{invalid_utf8=164}U{invalid_utf8=173}{invalid_utf8=176}";
      _root.getitem.play();
      _root.betterdf = 1;
      _root.gold -= 700;
      if(_root.direction == "up")
      {
         eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(126);
      }
      else if(_root.direction == "down")
      {
         eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1)).gotoAndStop(126);
      }
      else if(_root.direction == "left")
      {
         eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty).gotoAndStop(126);
      }
      else if(_root.direction == "right")
      {
         eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty).gotoAndStop(126);
      }
      gotoAndStop(1);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
