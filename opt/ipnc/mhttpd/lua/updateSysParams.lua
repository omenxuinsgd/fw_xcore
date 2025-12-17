--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updateSysParamsaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("update ParamsSet set security=%d, alarmVideo=%d,alarmVideoTime=%d, storage=%d,capStorage=%d,lanMark=%d,bgLevel=%d,reliablity=%d,deviceName=\"%s\",regCache=%d,capCache=%d,rtsp=%d, showLog=%d, language=%d, copyright = \"%s\", loudspeakerVolume=%d, microphoneVolume=%d, audioEnable=%d, hdmiEnable=%d, soundWay=%d where id = %d;",
   json_table.security,
	 json_table.alarmVideo,
	 json_table.alarmVideoTime,
   json_table.storage,
   json_table.capStorage,
	 json_table.lanMark,
	 json_table.bgLevel,
	 json_table.reliablity,
	 json_table.deviceName,
	 json_table.regCache,
	 json_table.capCache,
	 json_table.rtsp,
	 json_table.showLog,
	 json_table.language,
	 json_table.copyright,
	 json_table.loudspeakerVolume,
	 json_table.microphoneVolume,
	 json_table.audioEnable,
	 json_table.hdmiEnable,
	 json_table.soundWay,
	 json_table.id)
   
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t("UpdateSuc")
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("UpdateFail")
   end

   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end