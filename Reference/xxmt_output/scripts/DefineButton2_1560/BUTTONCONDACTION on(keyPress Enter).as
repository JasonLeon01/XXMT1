on(keyPress "<Enter>"){
   if(_root.exp >= 100)
   {
      _root.control = 2;
      _root.getitem.itemname = "{invalid_utf8=188}W{invalid_utf8=180}T{invalid_utf8=190}{invalid_utf8=185},{invalid_utf8=197}Q{invalid_utf8=170}̤{invalid_utf8=167}{invalid_utf8=181}{invalid_utf8=253}Lv2{invalid_utf8=161}{invalid_utf8=247}Lv3";
      _root.getitem.play();
      _root.king = 30;
      _root.exp -= 100;
      gotoAndStop(1);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
