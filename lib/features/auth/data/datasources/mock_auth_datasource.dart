import '../models/me_response.dart';import '../models/register_request.dart';import '../models/staff_invite.dart';
class MockAuthDataSource {
 static const demoPhone='01000000000',demoPassword='GoalPro123!',demoOtp='123456',demoToken='goalpro-mock-token';
 String _name='GoalPro Demo Owner';String? _phone;String _password=demoPassword;bool _registered=false;
 Future<String> login(String phone,String password) async {if(!((phone==demoPhone)||(_registered&&phone==_phone))||password!=_password)throw const MockAuthException(401,'Invalid credentials');return demoToken;}
 Future<MeResponse> me()=>Future.value(MeResponse(user:MeUser(id:'demo-owner',name:_name,phone:_phone??demoPhone,role:'owner',locale:'en'),memberships:const [AcademyMembership(academyId:'academy-demo',academyName:'GoalPro Demo Academy',role:'owner')],permissions:const ['academy.read','academy.update','players.read','coaches.read']));
 Future<void> sendOtp(String phone) async {if(phone.trim().isEmpty)throw const MockAuthException(422,'Phone required');}
 Future<String> register(RegisterRequest request) async {if(request.otp!=demoOtp)throw const MockAuthException(422,'Invalid OTP');if(_registered&&request.phone==_phone)throw const MockAuthException(409,'Phone already registered');_registered=true;_phone=request.phone;_name=request.name;_password=request.password;return demoToken;}
 Future<StaffInvite> invite(String token) async {if(token.isEmpty||token=='invalid')throw const MockAuthException(404,'Invite not found');return StaffInvite(academyName:'GoalPro Demo Academy',role:'coach',invitedBy:'Demo Owner',groups:const ['U12','U14']);}
 Future<String> accept(String token,String password,String confirmation) async {if(password!=confirmation)throw const MockAuthException(422,'Passwords do not match');return demoToken;}
}
class MockAuthException implements Exception {const MockAuthException(this.code,this.message);final int code;final String message;}