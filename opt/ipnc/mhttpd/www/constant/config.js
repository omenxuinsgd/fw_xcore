window.aiboxConfig = {
  apiHost:'127.0.0.1', // 本地api主机地址
  apiPort:'10010', // 本地api 端口
  timeout:30000 ,// 延时 30秒
  host: '192.168.1.132', // 盒子地址
  port: '80' ,// 盒子端口
  baiduMapAk: '33B192o1jPaqOHASGGAIkoMuwi8W76j3',
  secret: '035c73f7-bb6b-4889-a715-d9eb2d1925cc',
  getBaseHttp(mode,path) {
    if(mode == 'local') {
      return `http://${this.apiHost}:${this.apiPort}${path||''}`
    } else {
      return `http://${this.host}:${this.port}${path||''}`
    }
  }
}
