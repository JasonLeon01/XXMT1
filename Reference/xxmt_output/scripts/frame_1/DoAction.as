function initLocalConnection()
{
   var _loc2_ = _root.lcName;
   if(!_loc2_)
   {
      setTimeout(initLocalConnection,300);
      return undefined;
   }
   _loc2_ = "_baidu_app_" + _loc2_;
   _loc2_ += "__AS1";
   var _loc3_ = new LocalConnection();
   _loc3_.onStatus = function(status)
   {
   };
   _loc3_.allowDomain = function()
   {
      return true;
   };
   _loc3_.connect(_loc2_);
   _loc3_.__message__ = messageHandler;
}
function messageHandler(msg)
{
   if(!msg || !msg.hasOwnProperty("apiName"))
   {
      return undefined;
   }
   trace(msg.apiName);
   trace(msg.args);
   var _loc3_ = msg.apiName;
   var _loc2_ = msg.args;
   var _loc0_;
   var _loc4_;
   if((_loc0_ = _loc3_) === "APP.Utils.setMute")
   {
      _loc4_ = _loc2_[0] == true || _loc2_[0] == 1 || _loc2_[0] == "true";
      setMute(_loc4_);
   }
}
function setMute(mute)
{
   trace("setMute:" + mute);
   if(mute)
   {
      _root.GlobalSound.setVolume(0);
      if(_root.muteInterval == undefined)
      {
         _root.muteInterval = setInterval(function()
         {
            if(_root.GlobalSound.getVolume() != 0)
            {
               _root.GlobalSound.setVolume(0);
            }
         }
         ,50);
      }
      trace(_root.muteInterval);
   }
   else
   {
      if(_root.muteInterval)
      {
         clearInterval(_root.muteInterval);
         delete _root.muteInterval;
      }
      _root.GlobalSound.setVolume(100);
   }
}
function createMenu()
{
}
function menuHandler(obj, item)
{
   getURL("http://app.baidu.com", "_blank");
}
function initAPP()
{
   initLocalConnection();
   setTimeout(createMenu,5000);
   APP.lcClient.onMessage = messageHandler;
   _root.GlobalSound = new Sound();
   setMute(true);
   setTimeout(setMute,40000,false);
}
if(!_root.__initializedAPP)
{
   _root.__initializedAPP = true;
   initAPP();
}
