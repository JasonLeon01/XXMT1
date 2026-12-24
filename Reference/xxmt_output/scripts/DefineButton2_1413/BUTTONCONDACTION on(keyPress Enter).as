on(keyPress "<Enter>"){
   if(_root.gold >= _root.shop.needgold1)
   {
      _root.hp += 500;
      _root.gold -= _root.shop.needgold1;
      _root.need1 += 1;
      _root.shop.needgold1 = _root.need1;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
