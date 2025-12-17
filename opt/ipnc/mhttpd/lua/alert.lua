--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/system 就会执行到systemaction
function alertaction(url,context)
   --返回的是字符串
   local info = cpp.sql_select("select * from AlarmType where belong in (3,4,5,6);");
   --return info;
   json_table=JSON:decode(info)
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end