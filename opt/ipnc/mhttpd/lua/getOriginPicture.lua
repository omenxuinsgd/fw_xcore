--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function getOriginPictureaction(url,context)
	json = JSON:decode(context)
  sql = string.format("select * from Alertcap where trackId = %d and time = '%s' and target='origin';",json.trackId,json.time)
  local data = cpp.sql_select(sql)
	json_table = JSON:decode(data)
	if(json_table["count"] > 0) then
		for i=1, #json_table["data"] do
			json_table["data"][i]["id"] = tonumber(json_table["data"][i]["id"])
			json_table["data"][i]["trackId"] = tonumber(json_table["data"][i]["trackId"])
			json_table["data"][i]["channelNum"] = tonumber(json_table["data"][i]["channelNum"])
			json_table["data"][i]["areaType"] = tonumber(json_table["data"][i]["areaType"])
		end
	end
  return JSON:encode(json_table)
end