--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function getSysParamsaction(url,context)
   --返回的是字符串
   local info = cpp.sql_select("select * from ParamsSet;");
   --return info;
   json_table=JSON:decode(info)
	 if(json_table["count"]>0) then
		for i = 1, #json_table["data"] do
			json_table["data"][i]["security"] = tonumber(json_table["data"][i]["security"])
			json_table["data"][i]["storage"] = tonumber(json_table["data"][i]["storage"])
			json_table["data"][i]["capStorage"] = tonumber(json_table["data"][i]["capStorage"])
			json_table["data"][i]["lanMark"] = tonumber(json_table["data"][i]["lanMark"])
			json_table["data"][i]["rtsp"] = tonumber(json_table["data"][i]["rtsp"])
			json_table["data"][i]["auth"] = tonumber(json_table["data"][i]["auth"])
			json_table["data"][i]["enable"] = tonumber(json_table["data"][i]["enable"])
			json_table["data"][i]["id"] = tonumber(json_table["data"][i]["id"])
			json_table["data"][i]["alarmVideo"] = tonumber(json_table["data"][i]["alarmVideo"])
			json_table["data"][i]["alarmVideoTime"] = tonumber(json_table["data"][i]["alarmVideoTime"])
			json_table["data"][i]["bgLevel"] = tonumber(json_table["data"][i]["bgLevel"])
			json_table["data"][i]["capCache"] = tonumber(json_table["data"][i]["capCache"])
			json_table["data"][i]["imgStream"] = tonumber(json_table["data"][i]["imgStream"])
			json_table["data"][i]["interval"] = tonumber(json_table["data"][i]["interval"])
			json_table["data"][i]["language"] = tonumber(json_table["data"][i]["language"])
			json_table["data"][i]["loginLimit"] = tonumber(json_table["data"][i]["loginLimit"])
			json_table["data"][i]["port"] = tonumber(json_table["data"][i]["port"])
			json_table["data"][i]["regCache"] = tonumber(json_table["data"][i]["regCache"])
			json_table["data"][i]["reliablity"] = tonumber(json_table["data"][i]["reliablity"])
			json_table["data"][i]["retryImg"] = tonumber(json_table["data"][i]["retryImg"])
			json_table["data"][i]["showLog"] = tonumber(json_table["data"][i]["showLog"])
			json_table["data"][i]["unlockTime"] = tonumber(json_table["data"][i]["unlockTime"])
			json_table["data"][i]["loudspeakerVolume"] = tonumber(json_table["data"][i]["loudspeakerVolume"])
			json_table["data"][i]["microphoneVolume"] = tonumber(json_table["data"][i]["microphoneVolume"])
			json_table["data"][i]["audioEnable"] = tonumber(json_table["data"][i]["audioEnable"])
			json_table["data"][i]["hdmiEnable"] = tonumber(json_table["data"][i]["hdmiEnable"])
		end
	end
   --返回必须是字符串
   return JSON:encode(json_table)
   --return xxx;
end