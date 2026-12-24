on(keyPress "<Enter>"){
   if(_root.gold >= _root.shop.needgold2)
   {
      _root.hp += 800;
      _root.gold -= _root.shop.needgold2;
      _root.need2 += 2;
      _root.shop.needgold2 = _root.need2;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
