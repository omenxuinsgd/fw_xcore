--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function getPlaceRuleaction(url,context)
   --返回的是字符串
   local info = cpp.sql_select("select a.chn,a.chnName,a.rtsp,a.enable from Place as a left join ChnType as b on a.type=b.id limit 16;");
   --return info;
   json_table=JSON:decode(info)
   
   if(json_table["count"] > 0) then
		   for i = 1, #json_table["data"] do 
				 
				 json_table["data"][i]["chn"]    = tonumber(json_table["data"][i]["chn"])
				 json_table["data"][i]["enable"] = tonumber(json_table["data"][i]["enable"])
				 json_table["data"][i]["type"]   = tonumber(json_table["data"][i]["type"])
				sqltxt = string.format("select a.*,b.name,b.e_name,b.e_target,b.target from (select * from AlgRules where chn = %d) as a left join ChnType as b on a.algType=b.id;",
					tonumber(json_table["data"][i]["chn"]))
					ruleInfo = cpp.sql_select(sqltxt)
					js = JSON:decode(ruleInfo)
					for j = 1, #js["data"] do
					if(js["data"][j]["ruleIndex"]=='1') then
						json_table["data"][i]["rule1"] = js["data"][j]["name"]
						json_table["data"][i]["ruleEnable1"] = tonumber(js["data"][j]["ruleEnable"])
						json_table["data"][i]["e_rule1"] = js["data"][j]["e_name"]
					else
						json_table["data"][i]["rule2"] = js["data"][j]["name"]
						json_table["data"][i]["ruleEnable2"] = tonumber(js["data"][j]["ruleEnable"])
						json_table["data"][i]["e_rule2"] = js["data"][j]["e_name"]
						end
					end
		   end 
    end
  
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end