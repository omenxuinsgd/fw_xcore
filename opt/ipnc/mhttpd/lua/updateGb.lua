--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updateGbaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("replace into Gb281(id,SipServerIp,SipServerPort,SipServerId,LoginDomain,UserId,UserPwd,DevPort,TransUDP,AudioId,AlaramId,DeviceName,HeartBeatTime,ExpiresTime,MaxHeartBeatTimes,nUnregister,bEnableGB28181) values (%d,\"%s\",%d,\"%s\",\"%s\",\"%s\",\"%s\",%d,%d,\"%s\",\"%s\",\"%s\",%d,%d,%d,%d,%d);",
   json_table.id,
	 json_table.SipServerIp,
   json_table.SipServerPort,
   json_table.SipServerId,
   json_table.LoginDomain,
	 json_table.UserId,
	 json_table.UserPwd,
	 json_table.DevPort,
	 json_table.TransUDP,
	 json_table.AudioId,
	 json_table.AlaramId,
	 json_table.DeviceName,
	 json_table.HeartBeatTime,
	 json_table.ExpiresTime,
	 json_table.MaxHeartBeatTimes,
	 json_table.nUnregister,
	 json_table.bEnableGB28181)
   
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t("AddEdit")
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("Failed")
			-- jsonstr["sql"] = sqltxt
   end
   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end