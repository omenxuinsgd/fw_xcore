--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function updatemodbusaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
   sqltxt = string.format("replace into Modbus(id,enable,type,name,unit,deviceAddr,dataAddr,count,numerical,low,high,osd,way) values (%d,%d,'%s','%s','%s','%s','%s',%d,%d,%d,%d,%d,'%s');",
   json_table.id,
	 json_table.enable,
   json_table.type,
   json_table.name,
   json_table.unit,
	 json_table.deviceAddr,
	 json_table.dataAddr,
	 json_table.count,
	 json_table.numerical,
	 json_table.low,
	 json_table.high,
	 json_table.osd,
	 json_table.way)
   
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