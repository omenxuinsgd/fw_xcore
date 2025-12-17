--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/getTopData到getTopDataaction
function getTopDataaction(url,context)
	json_table = JSON:decode(context)
	local num = 10
	if(json_table.num ~= nil) then
		num = json_table.num
	end
	topAlert = dealSql('Alertcap', 'name,channelNum','channelNum', num)
	topCapture = dealSql('Human', 'name,channelNum','channelNum', num)
	topFaceRecord = dealSql('FaceRecord', 'name as username,channelNum,channelName as name','channelNum', num)
	topVehicleRecord = dealSql('VehicleRecord', 'name as vehicleName,channelNum,channelName as name','channelNum', num)
	
	topEmotion = dealSql('Medical', 'channel, type', 'channel', num)
	topHeartRate = dealSql('Medical', 'channel, type', 'channel', num)
	topCerebralInfarction = dealSql('Medical', 'channel, type', 'channel', num)
	topParkinson = dealSql('Medical', 'channel, type', 'channel', num)

	json = {}
	json['topAlert'] = topAlert
	json['topCapture'] = topCapture
	json['topFaceRecord'] = topFaceRecord
	json['topVehicleRecord'] = topVehicleRecord
	
	json['topEmotion'] = topEmotion
	json['topHeartRate'] = topHeartRate
	json['topCerebralInfarction'] = topCerebralInfarction
	json['topParkinson'] = topParkinson
	
	jsonstr = {}
	jsonstr['status'] = 200
	jsonstr["data"] = json
	--返回必须是字符串
	return JSON:encode(jsonstr)
end

function dealSql(table,field,group, limit)
	local sql = string.format("select count(*) as total, %s from %s where time between datetime('now','start of month') and  datetime('now','start of month','+1 months','-1 seconds') group by %s  order by total desc limit %d;", field, table, group, limit)
	local res = cpp.sql_select(sql)
	local result = JSON:decode(res) 
	if(result["count"] == 0) then
		return {}
	else
		return result["data"]
	end
end