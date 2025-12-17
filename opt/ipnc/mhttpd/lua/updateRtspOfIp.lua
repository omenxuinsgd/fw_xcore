--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updateRtspOfIpaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
	 if json_table == nil then
		return JSON:encode({status=203,message="参数缺少：oldIp和newIp",data={}})
	 end
	 if json_table.oldIp == nil or json_table.oldIp == "" then
		return JSON:encode({status=203,message="参数缺少：oldIp",data={}})
	 end
	 if json_table.newIp == nil or json_table.newIp == "" then
		return JSON:encode({status=203,message="参数缺少：newIp",data={}})
	 end
   sqltxt = string.format("update Place set rtsp=REPLACE(rtsp,\"%s\",\"%s\");",
   json_table.oldIp,
	 json_table.newIp)
   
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