--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updategataction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("replace into Gat(id,gatEnable,serial01,serial02,serverIp,username,password,syncTime,syncInterval,retryCount, retryInterval,view,keep,bgImgEnable,collectEnable,collectAuth,collectPort,collectUname,collectPwd,interval) values (%d,%d,\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,\"%s\",\"%s\",%d);",
   json_table.id,
	 json_table.gatEnable,
   json_table.serial01,
   json_table.serial02,
   json_table.serverIp,
	 json_table.username,
	 json_table.password,
	 json_table.syncTime,
	 json_table.syncInterval,
	 json_table.retryCount,
	 json_table.retryInterval,
	 json_table.view,
	 json_table.keep,
	 json_table.bgImgEnable,
	 json_table.collectEnable,
	 json_table.collectAuth,
	 json_table.collectPort,
	 json_table.collectUname,
	 json_table.collectPwd,
	 json_table.interval)
   
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]= i18n.t("AddEdit")
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("Failed")
   end

   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end