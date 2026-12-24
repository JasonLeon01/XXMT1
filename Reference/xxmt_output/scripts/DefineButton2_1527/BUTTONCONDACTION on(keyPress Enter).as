on(keyPress "<Enter>"){
   _root.control = 2;
   _root.getitem.itemname = "{invalid_utf8=192}H{invalid_utf8=183}N{invalid_utf8=170}{invalid_utf8=249},{invalid_utf8=171}{invalid_utf8=246}\'T\'{invalid_utf8=168}ϥ{invalid_utf8=206}";
   _root.getitem.play();
   _root.nod = 10;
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
