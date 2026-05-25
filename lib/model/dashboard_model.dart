class DashboardModel{
  final String UserName;
  final String TotalCnt;
  final String CashAmt;
  final String onlineamt;
  final String totalamt;
  // "OnlineAmt": "0",
  // "TotalAmt": "0"
DashboardModel({
   required this.UserName,
   required this.TotalCnt,
  required this.CashAmt,
  required this.onlineamt,
  required this.totalamt
});

factory DashboardModel.fromJson(Map<String,dynamic> json){
  return DashboardModel(UserName: json['UserName'] ?? '',
      TotalCnt: json['TotalCnt'] ?? '',
      CashAmt: json['CashAmt'] ?? '',
      onlineamt: json['OnlineAmt'] ?? '',
      totalamt: json['TotalAmt']?? ''
  );
}
Map<String,dynamic> toJson(){
  return{
    "UserName":UserName,
    "TotalCnt":TotalCnt,
    "CashAmt":CashAmt,
    "OnlineAmt":onlineamt,
    "TotalAmt":totalamt,

  };
}
}
