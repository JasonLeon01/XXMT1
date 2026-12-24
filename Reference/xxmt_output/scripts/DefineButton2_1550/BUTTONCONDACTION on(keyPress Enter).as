on(keyPress "<Enter>"){
   if(_root.gold >= 500)
   {
      _root.control = 2;
      _root.getitem.itemname = "{invalid_utf8=188}W{invalid_utf8=180}T{invalid_utf8=190}{invalid_utf8=185},{invalid_utf8=171}i{invalid_utf8=170}̤{invalid_utf8=167}{invalid_utf8=181}{invalid_utf8=253}Lv1{invalid_utf8=161}{invalid_utf8=247}Lv2";
      _root.getitem.play();
      _root.attimes++;
      _root.brave++;
      _root.gold -= 500;
      gotoAndStop(1);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
