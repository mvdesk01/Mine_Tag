class DashboardModel{
  final String UserName;
  final String cascnt;
  final String onlinecnt;
  final String TotalCnt;
  final String CashAmt;
  final String onlineamt;
  final String totalamt;
  // "OnlineAmt": "0",
  // "TotalAmt": "0"
DashboardModel({
   required this.UserName,
  required this.cascnt,
  required this.onlinecnt,
   required this.TotalCnt,
  required this.CashAmt,
  required this.onlineamt,
  required this.totalamt
});

factory DashboardModel.fromJson(Map<String,dynamic> json){
  return DashboardModel(UserName: json['UserName'] ?? '',
      cascnt: json['CashCnt'] ?? '',
      onlinecnt: json['OnlineCnt'] ??'',
      TotalCnt: json['TotalCnt'] ?? '',
      CashAmt: json['CashAmt'] ?? '',
      onlineamt: json['OnlineAmt'] ?? '',
      totalamt: json['TotalAmt']?? ''
  );
}
Map<String,dynamic> toJson(){
  return{
    "UserName":UserName,
    "CashCnt": cascnt,
    "OnlineCnt": onlinecnt,
    "TotalCnt":TotalCnt,
    "CashAmt":CashAmt,
    "OnlineAmt":onlineamt,
    "TotalAmt":totalamt,

  };
}
}
