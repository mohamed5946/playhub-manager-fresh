import 'package:flutter_test/flutter_test.dart';
import 'package:playhub_manager/core/password_hasher.dart';

void main(){
 test('Argon2id salted hash verifies and differs for another password',()async{
  final h=PasswordHasher();final encoded=await h.hash('secure-password-123');
  expect(encoded.startsWith('argon2id|'),true);
  expect(await h.verify('secure-password-123',encoded),true);
  expect(await h.verify('incorrect-password',encoded),false);
 });
 test('rejects passwords shorter than policy',()async{
  await expectLater(PasswordHasher().hash('short'),throwsArgumentError);
 });
}
