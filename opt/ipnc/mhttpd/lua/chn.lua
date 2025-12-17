--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/chn 就会执行到chnaction
function chnaction(url,context)
   --返回的是字符串
   local info = cpp.sql_select("select * from Chn;");
   json_table=JSON:decode(info)
	 if(json_table["count"]>0) then
		for i=1, #json_table["data"] do 
			res = cpp.sql_select("select chn from Place where point='"..json_table["data"][i].id.."'")
			j_res = JSON:decode(res)
			if(j_res["count"]==0) then
				json_table["data"][i]["channel"] = ''
				-- json_table["data"][i]['sql']= "select chn from Place where point='"..json_table["data"][i].id.."'"
			else
				str = ''
				for j=1, #j_res["data"] do
					 str = str..j_res["data"][j]["chn"]..','
				end
				json_table["data"][i]['channel'] = string.sub(str,1,-2)
				-- json_table["data"][i]['sql']= "select chn from Place where point='"..json_table["data"][i].id.."'"
			end
			
		end
	end
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end