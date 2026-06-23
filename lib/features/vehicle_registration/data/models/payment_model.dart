class BillDeskResponse {
  final String bdorderid;
  final String redirectUrl;
  final String mercid;
  final String rdata;
  final String authorization;

  BillDeskResponse({
    required this.bdorderid,
    required this.redirectUrl,
    required this.mercid,
    required this.rdata,
    required this.authorization,
  });

  factory BillDeskResponse.fromJson(
      Map<String, dynamic> json) {
    return BillDeskResponse(
      bdorderid: json['bdorderid'],
      redirectUrl: json['redirectUrl'],
      mercid: json['mercid'],
      rdata: json['rdata'],
      authorization: json['authorization'],
    );
  }
}