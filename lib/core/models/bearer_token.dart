// To parse this JSON data, do
//
//     final bearerToken = bearerTokenFromJson(jsonString);

import 'dart:convert';

BearerToken bearerTokenFromJson(String str) => BearerToken.fromJson(json.decode(str));

String bearerTokenToJson(BearerToken data) => json.encode(data.toJson());

class BearerToken {
  String username;
  String userType;
  String ein;
  String photoUrl;
  String httpSchemasXmlsoapOrgWs200505IdentityClaimsName;
  String httpSchemasXmlsoapOrgWs200505IdentityClaimsMobilephone;
  String httpSchemasXmlsoapOrgWs200505IdentityClaimsEmailaddress;
  String workStationNo;
  String baseWorkStationNo;
  String workStationType;
  String programCode;
  String departmentCode;
  String departmentName;
  String postCode;
  String postName;
  String designationCode;
  String designationName;
  String genericPostCode;
  String isFirstTimeLogin;
  String divisionCode;
  String zoneCode;
  String regionCode;
  String areaCode;
  String branchCode;
  String branchName;
  String workStationDetails;
  DateTime workStationSystemDay;
  String workStationDayStatus;
  String isHoliday;
  int nbf;
  int exp;
  String iss;
  String aud;

  BearerToken({
    required this.username,
    required this.userType,
    required this.ein,
    required this.photoUrl,
    required this.httpSchemasXmlsoapOrgWs200505IdentityClaimsName,
    required this.httpSchemasXmlsoapOrgWs200505IdentityClaimsMobilephone,
    required this.httpSchemasXmlsoapOrgWs200505IdentityClaimsEmailaddress,
    required this.workStationNo,
    required this.baseWorkStationNo,
    required this.workStationType,
    required this.programCode,
    required this.departmentCode,
    required this.departmentName,
    required this.postCode,
    required this.postName,
    required this.designationCode,
    required this.designationName,
    required this.genericPostCode,
    required this.isFirstTimeLogin,
    required this.divisionCode,
    required this.zoneCode,
    required this.regionCode,
    required this.areaCode,
    required this.branchCode,
    required this.branchName,
    required this.workStationDetails,
    required this.workStationSystemDay,
    required this.workStationDayStatus,
    required this.isHoliday,
    required this.nbf,
    required this.exp,
    required this.iss,
    required this.aud,
  });

  factory BearerToken.fromJson(Map<String, dynamic> json) => BearerToken(
    username: json["Username"],
    userType: json["UserType"],
    ein: json["EIN"],
    photoUrl: json["PhotoURL"],
    httpSchemasXmlsoapOrgWs200505IdentityClaimsName: json["http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name"],
    httpSchemasXmlsoapOrgWs200505IdentityClaimsMobilephone: json["http://schemas.xmlsoap.org/ws/2005/05/identity/claims/mobilephone"],
    httpSchemasXmlsoapOrgWs200505IdentityClaimsEmailaddress: json["http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress"],
    workStationNo: json["WorkStationNo"],
    baseWorkStationNo: json["BaseWorkStationNo"],
    workStationType: json["WorkStationType"],
    programCode: json["ProgramCode"],
    departmentCode: json["DepartmentCode"],
    departmentName: json["DepartmentName"],
    postCode: json["PostCode"],
    postName: json["PostName"],
    designationCode: json["DesignationCode"],
    designationName: json["DesignationName"],
    genericPostCode: json["GenericPostCode"],
    isFirstTimeLogin: json["IsFirstTimeLogin"],
    divisionCode: json["DivisionCode"],
    zoneCode: json["ZoneCode"],
    regionCode: json["RegionCode"],
    areaCode: json["AreaCode"],
    branchCode: json["BranchCode"],
    branchName: json["BranchName"],
    workStationDetails: json["WorkStationDetails"],
    workStationSystemDay: DateTime.parse(json["WorkStationSystemDay"]),
    workStationDayStatus: json["WorkStationDayStatus"],
    isHoliday: json["IsHoliday"],
    nbf: json["nbf"],
    exp: json["exp"],
    iss: json["iss"],
    aud: json["aud"],
  );

  Map<String, dynamic> toJson() => {
    "Username": username,
    "UserType": userType,
    "EIN": ein,
    "PhotoURL": photoUrl,
    "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name": httpSchemasXmlsoapOrgWs200505IdentityClaimsName,
    "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/mobilephone": httpSchemasXmlsoapOrgWs200505IdentityClaimsMobilephone,
    "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress": httpSchemasXmlsoapOrgWs200505IdentityClaimsEmailaddress,
    "WorkStationNo": workStationNo,
    "BaseWorkStationNo": baseWorkStationNo,
    "WorkStationType": workStationType,
    "ProgramCode": programCode,
    "DepartmentCode": departmentCode,
    "DepartmentName": departmentName,
    "PostCode": postCode,
    "PostName": postName,
    "DesignationCode": designationCode,
    "DesignationName": designationName,
    "GenericPostCode": genericPostCode,
    "IsFirstTimeLogin": isFirstTimeLogin,
    "DivisionCode": divisionCode,
    "ZoneCode": zoneCode,
    "RegionCode": regionCode,
    "AreaCode": areaCode,
    "BranchCode": branchCode,
    "BranchName": branchName,
    "WorkStationDetails": workStationDetails,
    "WorkStationSystemDay": "${workStationSystemDay.year.toString().padLeft(4, '0')}-${workStationSystemDay.month.toString().padLeft(2, '0')}-${workStationSystemDay.day.toString().padLeft(2, '0')}",
    "WorkStationDayStatus": workStationDayStatus,
    "IsHoliday": isHoliday,
    "nbf": nbf,
    "exp": exp,
    "iss": iss,
    "aud": aud,
  };
}
