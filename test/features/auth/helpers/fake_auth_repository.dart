import 'dart:async';

import 'package:center_net/core/errors/failure.dart';
import 'package:center_net/features/auth/models/account_type.dart';
import 'package:center_net/features/auth/models/app_user.dart';
import 'package:center_net/features/auth/repository/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Repository مزيف للاختبارات: بيسجّل النداءات، ولو [failure] اتحدد بيرميه.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.failure, this.verified = false});

  Failure? failure;
  bool verified;

  /// البروفايل اللي [loadProfile] بترجّعه.
  AppUser? profile;

  final List<String> calls = <String>[];

  void _maybeFail() {
    final f = failure;
    if (f != null) throw f;
  }

  @override
  User? get currentUser => null;

  @override
  bool get isEmailVerified => verified;

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add('signIn:$email');
    _maybeFail();
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required AccountType accountType,
  }) async {
    calls.add('register:$email:${accountType.wire}');
    _maybeFail();
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    _maybeFail();
  }

  @override
  Future<void> resendVerificationEmail() async {
    calls.add('resend');
    _maybeFail();
  }

  @override
  Future<bool> reloadAndCheckVerified() async {
    calls.add('check');
    _maybeFail();
    return verified;
  }

  /// اسم عضوية الموظف (لو محدد). null = مش موظف.
  String? staffName;

  @override
  Future<String?> staffMemberName() async {
    calls.add('staffName');
    _maybeFail();
    return staffName;
  }

  /// اسم سجل الطالب (لو محدد). null = مش طالب.
  String? studentName;

  @override
  Future<String?> studentRecordName() async {
    calls.add('studentName');
    _maybeFail();
    return studentName;
  }

  /// الاسم المعتمد الحي (عضوية/سجل)، وبيتبعت منه تحديثات في الاختبار.
  String? linkedName;
  final StreamController<String?> linkedNameUpdates =
      StreamController<String?>.broadcast();

  @override
  Stream<String?> watchLinkedName() async* {
    calls.add('watchName');
    yield linkedName;
    yield* linkedNameUpdates.stream;
  }

  @override
  Future<AppUser?> loadProfile() async {
    calls.add('profile');
    _maybeFail();
    return profile;
  }

  @override
  Future<void> updateContact({
    required String name,
    required String phone,
  }) async {
    calls.add('updateContact:$name:$phone');
    _maybeFail();
    // زي الكتابة الحقيقية: الاسم في العضوية/السجل بيتغيّر فالـ stream بيبعت.
    linkedName = name;
    linkedNameUpdates.add(name);
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    calls.add('delete:$password');
    _maybeFail();
  }
}
