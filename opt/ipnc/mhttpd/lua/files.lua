--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function filesaction(url,context)
   info = cpp.sql_select("select a.*,IFNULL(b.fileName, '无') as fileName, IFNULL(b.path, '无') as path from AlarmType as a left join AudioFiles as b on a.id = b.id where a.belong  in (3,4,5,6);")
   --返回必须是字符串
   return info
   --return xxx;
end