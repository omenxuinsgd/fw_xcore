--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function algRulesaction(url,context)
   --return info;
   json_table=JSON:decode(context)
   sqltxt = string.format("select a.*,b.name,b.e_name,b.e_target,b.target from (select * from AlgRules where chn = %d) as a left join ChnType as b on a.algType=b.id;",
   json_table.chn)
   
   ret=cpp.sql_select(sqltxt)

	json_table = JSON:decode(ret)
   --返回必须是字符串
   return JSON:encode(json_table)
   --JSON:encode(json_table)
   --return xxx;
end