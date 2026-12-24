on(keyPress "l"){
   if(_root.control == 0)
   {
      _root.control = 500;
      _root.list.gotoAndStop(2);
   }
   else if(_root.control == 500)
   {
      _root.control = 0;
      _root.list.gotoAndStop(1);
   }
}
