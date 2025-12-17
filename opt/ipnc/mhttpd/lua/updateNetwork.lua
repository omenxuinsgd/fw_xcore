--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updateNetworkaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("replace into Network(id,dhcp,ip,mask,gateway,mac,dns0,dns1,enable) values (%d,%d,\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",%d);",
   json_table.id,
	 json_table.dhcp,
	 json_table.ip,
	 json_table.mask,
	 json_table.gateway,
	 json_table.mac,
	 json_table.dns0,
	 json_table.dns1,
	 json_table.enable)
   
   ret=cpp.sql_noselect(sqltxt)
   jsonstr={}
   if(ret==1) then
     jsonstr["status"]=200
	   jsonstr["msg"]=i18n.t("AddEdit") 
   else
     jsonstr["status"]=201
	   jsonstr["msg"]= i18n.t("Failed")
   end
   --返回必须是字符串
   return JSON:encode(jsonstr)
   --JSON:encode(json_table)
   --return xxx;
end