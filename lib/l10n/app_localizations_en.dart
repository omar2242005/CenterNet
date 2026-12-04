// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading';

  @override
  String get emptyDefault => 'No data to show';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get searchHint => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get qrSemantics => 'Student QR code';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationNameTooShort => 'The name is too short';

  @override
  String get validationNameTooLong => 'The name is too long';

  @override
  String get validationNameInvalid => 'The name must contain letters only';

  @override
  String get validationMobileInvalid =>
      'Invalid mobile number, example: 01012345678';

  @override
  String get validationEmailInvalid => 'Invalid email address';

  @override
  String get validationPasswordTooShort =>
      'The password must be at least 8 characters';

  @override
  String get validationScoreInvalid => 'Invalid score';

  @override
  String get validationScoreOutOfRange =>
      'The score is outside the allowed range';

  @override
  String get validationScoreStep => 'The score must be in steps of 0.5';

  @override
  String currencyEgp(String amount) {
    return '$amount EGP';
  }

  @override
  String dateFull(int day, String month, int year) {
    return '$month $day, $year';
  }

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'January',
      'm2': 'February',
      'm3': 'March',
      'm4': 'April',
      'm5': 'May',
      'm6': 'June',
      'm7': 'July',
      'm8': 'August',
      'm9': 'September',
      'm10': 'October',
      'm11': 'November',
      'other': 'December',
    });
    return '$_temp0';
  }

  @override
  String timeFormat(String hour, String minute, String period) {
    return '$hour:$minute $period';
  }

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authLoginButton => 'Sign in';

  @override
  String get authForgotPassword => 'Forgot your password?';

  @override
  String get authCreateAccount => 'Create a new account';

  @override
  String get authRegisterTitle => 'Create account';

  @override
  String get authName => 'Name';

  @override
  String get authPhone => 'Mobile number';

  @override
  String get authContinue => 'Continue';

  @override
  String get authHaveAccount => 'I already have an account';

  @override
  String get authAccountTypeTitle => 'Account type';

  @override
  String get authAccountTypeNotice =>
      'Choosing an account type does not give you any permissions. You get permissions by creating a center or entering an invite code.';

  @override
  String get authCreateAccountButton => 'Create account';

  @override
  String get accountTypeAdmin => 'Center manager';

  @override
  String get accountTypeStaff => 'Teacher or assistant';

  @override
  String get accountTypeTeacher => 'Teacher';

  @override
  String get accountTypeAssistant => 'Assistant';

  @override
  String get accountTypeGuardian => 'Guardian';

  @override
  String get accountTypeStudent => 'Student';

  @override
  String get authVerifyTitle => 'Verify your email';

  @override
  String authVerifyBody(String email) {
    return 'We sent a verification link to $email. Open the link, then tap \"Verified\".';
  }

  @override
  String get authVerifyCheck => 'Verified';

  @override
  String get authVerifyResend => 'Resend the link';

  @override
  String get authVerifyNotYet =>
      'Your email is not verified yet. Open the link in the message, then try again.';

  @override
  String get authVerifySent => 'The link was sent again.';

  @override
  String get authForgotTitle => 'Reset your password';

  @override
  String get authForgotBody =>
      'Enter your email and we will send you a link to reset your password.';

  @override
  String get authForgotSend => 'Send the link';

  @override
  String get authResetSent =>
      'If the email is registered with us, you will receive a reset link within minutes.';

  @override
  String get authBackToLogin => 'Back to sign in';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authSignOutTitle => 'Sign out';

  @override
  String get authSignOutMessage => 'Do you want to sign out of your account?';

  @override
  String get authSignOutFailed => 'Could not sign out. Please try again.';

  @override
  String get authSignedInTitle => 'Signed in';

  @override
  String authSignedInBody(String email) {
    return 'You are signed in as $email.';
  }

  @override
  String get centerCreateTitle => 'Create a center';

  @override
  String get centerCreateButton => 'Create the center';

  @override
  String get centerSettingsTitle => 'Center settings';

  @override
  String get centerName => 'Center name';

  @override
  String get centerYear => 'Academic year';

  @override
  String get centerLateAfter => 'Late threshold (minutes)';

  @override
  String get centerSave => 'Save';

  @override
  String get centerSaved => 'Settings saved.';

  @override
  String get centerNone => 'You do not have a center yet.';

  @override
  String get centerYearInvalid => 'Invalid year';

  @override
  String get centerLateInvalid =>
      'The duration must be between 0 and 180 minutes';

  @override
  String get staffInviteTeacherTitle => 'Add a teacher';

  @override
  String get staffInviteAssistantTitle => 'Add an assistant';

  @override
  String get staffRoleTeacher => 'Teacher';

  @override
  String get staffRoleAssistant => 'Assistant';

  @override
  String get staffInvitePhone =>
      'Staff mobile (optional, to send the code via WhatsApp)';

  @override
  String get staffInviteCreate => 'Create the code';

  @override
  String get staffInviteReadyTitle => 'Invite code created';

  @override
  String get staffInviteCodeLabel => 'Invite code';

  @override
  String staffInviteValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get staffInviteNote =>
      'The code can be used only once. After it is accepted, the staff member joins the center with the selected role.';

  @override
  String get staffInviteCopy => 'Copy the code';

  @override
  String get staffInviteCopied => 'Code copied';

  @override
  String get staffInviteWhatsapp => 'Send via WhatsApp';

  @override
  String get staffInviteAnother => 'Add another staff member';

  @override
  String staffInviteMessageNoName(String center, String role, String code) {
    return 'Hello, you have been invited to join $center as $role on the CenterNet app.\nInvite code: $code\nThe code is valid for 7 days and can be used once. Create your account in the app, then enter the code.';
  }

  @override
  String get staffJoinEntry => 'I have an invite code';

  @override
  String get staffJoinTitle => 'Join with an invite code';

  @override
  String get staffJoinIntro =>
      'Enter the invite code you received from the center manager.';

  @override
  String get staffJoinCodeLabel => 'Invite code';

  @override
  String get staffJoinCodeInvalid =>
      'The code is 8 characters (English letters and numbers)';

  @override
  String get staffJoinButton => 'Join';

  @override
  String get staffJoinSuccessTitle => 'Joined successfully';

  @override
  String staffJoinSuccessBody(String center, String role) {
    return 'You are now a member of $center as $role.';
  }

  @override
  String get staffJoinContinue => 'Continue';

  @override
  String get staffJoinCheckButton => 'Continue';

  @override
  String get staffJoinConfirmTitle => 'Review the invite details';

  @override
  String staffJoinConfirmBody(String role) {
    return 'This code will add you to the center as $role.';
  }

  @override
  String get staffJoinConfirmNote =>
      'The center name will appear after you join. If the role is not the one you expected, ask the center manager for another code.';

  @override
  String get staffJoinConfirmButton => 'Confirm joining';

  @override
  String get staffJoinChangeCode => 'Change the code';

  @override
  String get staffListTitle => 'Staff';

  @override
  String get staffListEmpty => 'No staff members';

  @override
  String get staffRoleAdmin => 'Manager';

  @override
  String get staffStatusActive => 'Active';

  @override
  String get staffStatusDisabled => 'Disabled';

  @override
  String get staffMenuTooltip => 'Staff options';

  @override
  String get staffActionDisable => 'Disable';

  @override
  String get staffActionEnable => 'Enable';

  @override
  String get staffActionRename => 'Edit name';

  @override
  String get staffRenameTitle => 'Edit staff name';

  @override
  String get staffNameLabel => 'Name';

  @override
  String get staffDisableTitle => 'Disable staff member';

  @override
  String staffDisableMessage(String name) {
    return '$name will not be able to use the center until you enable them again. Do you want to continue?';
  }

  @override
  String get staffEnableTitle => 'Enable staff member';

  @override
  String staffEnableMessage(String name) {
    return 'Do you want to enable $name again?';
  }

  @override
  String get scanTitle => 'Scan attendance';

  @override
  String get scanTitleDemo => 'Scan attendance (demo)';

  @override
  String get scanHint => 'Point the camera at the student QR code';

  @override
  String get scanWaiting => 'Waiting for the first scan';

  @override
  String get scanTorch => 'Flash';

  @override
  String get scanSwitchCamera => 'Switch camera';

  @override
  String get scanPermissionDenied =>
      'We need camera permission to scan attendance. Enable it from the device settings, then come back to this screen.';

  @override
  String get scanCameraUnsupported =>
      'The camera is not available on this device';

  @override
  String get scanCameraError => 'Could not start the camera';

  @override
  String scanRecordedPresent(String student) {
    return 'Attendance recorded for $student';
  }

  @override
  String scanRecordedLate(String student) {
    return '$student was recorded as late';
  }

  @override
  String scanAlreadyRegistered(String student) {
    return '$student is already registered';
  }

  @override
  String scanVoidedBefore(String student) {
    return '$student was cancelled earlier, check with the supervisor';
  }

  @override
  String scanNotRegistered(String student) {
    return '$student is not enrolled in this session group';
  }

  @override
  String get scanOtherCenter => 'This code belongs to another center';

  @override
  String get scanInvalidCode => 'Invalid code';

  @override
  String get scanStorageError =>
      'Could not save the scan on the device, please try again';

  @override
  String get scanLocalListCorrupt =>
      'The local scan list is corrupted, scanning is stopped';

  @override
  String scanCountPresent(int count) {
    return 'Present $count';
  }

  @override
  String scanCountLate(int count) {
    return 'Late $count';
  }

  @override
  String scanCountRejected(int count) {
    return 'Rejected $count';
  }

  @override
  String scanPendingCount(int count) {
    return '$count waiting to sync';
  }

  @override
  String get scanDemoBanner =>
      'Prototype: demo data, scans are not saved on the device';

  @override
  String get scanDemoCasesTitle => 'Try each outcome';

  @override
  String get scanDemoCasePresentPaid => 'Present, paid';

  @override
  String get scanDemoCasePresentUnpaid => 'Present, unpaid';

  @override
  String get scanDemoCaseLatePaid => 'Late, paid';

  @override
  String get scanDemoCaseLateUnpaid => 'Late, unpaid';

  @override
  String get scanDemoCaseAlready => 'Already registered';

  @override
  String get scanDemoCaseOtherCenter => 'Other center';

  @override
  String get scanDemoCaseNotRegistered => 'Not in the group';

  @override
  String get scanDemoCaseInvalid => 'Invalid code';

  @override
  String get scanDemoOtherCenterNote =>
      'This code is a card from another center: a student can be registered in more than one center, and each center has its own card. The fix is to open the correct center\'s card in the app and scan it.';

  @override
  String scanDemoStudentName(int n) {
    return 'Demo student $n';
  }

  @override
  String get syncTitle => 'Sync scans';

  @override
  String get syncSignOutWarning =>
      'Signing out before the sync completes may cause loss of student attendance data.';

  @override
  String get syncNoConnection => 'No internet connection';

  @override
  String get syncNoConnectionHint =>
      'Reconnect to the internet, then try syncing again.';

  @override
  String get syncInProgress => 'Uploading scans';

  @override
  String syncProgress(int completed, int total) {
    return 'Synced $completed of $total';
  }

  @override
  String get syncDone => 'Sync complete';

  @override
  String syncDoneCount(int count) {
    return '$count scans uploaded successfully.';
  }

  @override
  String syncNeedsAction(int count) {
    return '$count scans need attention.';
  }

  @override
  String get syncRetryFailed => 'Retry failed scans';

  @override
  String syncPending(int count) {
    return '$count scans waiting to sync';
  }

  @override
  String get syncStart => 'Start sync';

  @override
  String get syncEmpty => 'No scans waiting to sync';

  @override
  String get studentsListTitle => 'Students';

  @override
  String get studentsEmpty => 'No students have been added yet';

  @override
  String get studentsNoResults => 'No student matches the search';

  @override
  String get studentsSearchHint => 'Search by name, number or mobile';

  @override
  String get studentsNewCode => 'New student code';

  @override
  String get studentsTabComplete => 'Students';

  @override
  String get studentsTabPending => 'Awaiting details';

  @override
  String studentsTabPendingCount(int count) {
    return 'Awaiting details ($count)';
  }

  @override
  String get studentsPendingEmpty => 'No students awaiting details';

  @override
  String get studentsEditTitle => 'Edit student details';

  @override
  String get studentsShowArchived => 'Show archived';

  @override
  String get studentsHideArchived => 'Hide archived';

  @override
  String get studentFieldName => 'Student name';

  @override
  String get studentFieldPhone => 'Mobile number';

  @override
  String get studentFieldGrade => 'Grade';

  @override
  String get gradeNone => 'Not specified';

  @override
  String get studentSave => 'Save';

  @override
  String studentNumber(int no) {
    return 'Student no.: $no';
  }

  @override
  String get studentDetailTitle => 'Student profile';

  @override
  String get studentEdit => 'Edit details';

  @override
  String get studentArchive => 'Archive student';

  @override
  String get studentRestore => 'Restore student';

  @override
  String get studentArchiveTitle => 'Archive student';

  @override
  String studentArchiveMessage(String name) {
    return '$name will be hidden from the lists, and none of their data or attendance history will be deleted. Do you want to continue?';
  }

  @override
  String get studentArchiveConfirm => 'Archive';

  @override
  String get studentArchivedBadge => 'Archived';

  @override
  String get studentQrHint =>
      'The student shows this code when entering the session';

  @override
  String studentPhoneLabel(String phone) {
    return 'Mobile: $phone';
  }

  @override
  String studentGradeLabel(String grade) {
    return 'Grade: $grade';
  }

  @override
  String get homeAdminTitle => 'Admin home';

  @override
  String get adminNavHome => 'Home';

  @override
  String get adminHomeTitle => 'Center management';

  @override
  String adminGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String studentGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String guardianGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get adminShortcuts => 'Shortcuts';

  @override
  String adminStatsTitle(String month) {
    return '$month numbers';
  }

  @override
  String get adminStatsStudents => 'Students';

  @override
  String get adminStatsPaid => 'Paid';

  @override
  String get adminStatsLate => 'Late';

  @override
  String get homeTeacherTitle => 'Teacher home';

  @override
  String get homeAssistantTitle => 'Assistant home';

  @override
  String get homeStudentTitle => 'Student home';

  @override
  String get homeGuardianTitle => 'Guardian home';

  @override
  String get homeComingSoon => 'This screen is under development.';

  @override
  String get homeInactiveTitle => 'Account disabled';

  @override
  String get homeInactiveBody =>
      'Your account has been disabled by the center management. Contact the admin.';

  @override
  String get homeNoAccessTitle => 'No permissions';

  @override
  String get homeNoAccessBody =>
      'Your account is not linked to a center correctly. Contact the admin or sign out.';

  @override
  String get examsTitle => 'Exams';

  @override
  String get examsEmpty => 'No exams have been added yet';

  @override
  String get examAddTitle => 'Create an exam';

  @override
  String get examFieldTitle => 'Exam title';

  @override
  String get examFieldMax => 'Maximum score';

  @override
  String get examMaxInvalid =>
      'The maximum score must be a number greater than zero';

  @override
  String get examSave => 'Save the exam';

  @override
  String get examAnnounce => 'Announce to students';

  @override
  String get examAnnounceHint =>
      'It will show up in their updates and results.';

  @override
  String get examAnnounceFailed =>
      'The exam was saved, but announcing it failed. Publish it from the exams screen.';

  @override
  String get examUpcoming => 'This exam is upcoming';

  @override
  String get examPublished => 'Published';

  @override
  String get examDraft => 'Draft';

  @override
  String get examPublish => 'Publish scores';

  @override
  String get examUnpublish => 'Unpublish';

  @override
  String examMaxLabel(String max) {
    return 'out of $max';
  }

  @override
  String get scoresTitle => 'Enter scores';

  @override
  String get scoresEmpty => 'There are no students in the group';

  @override
  String scoresRecorded(int done, int total) {
    return '$done of $total recorded';
  }

  @override
  String get scoreStateScored => 'Has a score';

  @override
  String get scoreStateAbsent => 'Absent';

  @override
  String get scoreStateExcused => 'Excused';

  @override
  String get scoreNotYet => 'Not yet';

  @override
  String get scoreFieldScore => 'Score';

  @override
  String get scoreFieldComment => 'Comment (optional)';

  @override
  String get scoreSave => 'Save';

  @override
  String get myGroupsTitle => 'My groups';

  @override
  String get myGroupsEmpty => 'No groups are assigned to you';

  @override
  String get teacherGroupsAdd => 'Create a new group';

  @override
  String get groupExamsButton => 'Exams and scores';

  @override
  String get groupNoStudents => 'There are no students in the group';

  @override
  String groupStudentsSummary(int students, int sessions) {
    return '$students students · $sessions past sessions';
  }

  @override
  String groupAbsencesBadge(int count) {
    return 'Absences $count';
  }

  @override
  String get groupsListTitle => 'Groups';

  @override
  String get groupsEmpty => 'No groups yet';

  @override
  String get groupsNoResults => 'No group matches the search';

  @override
  String get groupsSearchHint => 'Search by name, subject or grade';

  @override
  String get groupsShowArchived => 'Show archived';

  @override
  String get groupsHideArchived => 'Hide archived';

  @override
  String get groupArchivedBadge => 'Archived';

  @override
  String get groupArchiveAction => 'Archive';

  @override
  String get groupArchiveTitle => 'Archive the group?';

  @override
  String groupArchiveMessage(String name) {
    return '$name will be hidden from the lists, and its data and sessions will not be deleted. Do you want to continue?';
  }

  @override
  String get groupArchiveConfirm => 'Archive';

  @override
  String get groupsAddTitle => 'Add a group';

  @override
  String get groupEditTitle => 'Edit the group';

  @override
  String get groupFieldName => 'Group name';

  @override
  String get groupFieldSubject => 'Subject (optional)';

  @override
  String get groupFieldGrade => 'Grade';

  @override
  String get groupFieldRoom => 'Room (optional)';

  @override
  String get groupFieldTeacher => 'Teacher';

  @override
  String get groupFieldAssistants => 'Assistants (optional)';

  @override
  String get groupFieldCapacity => 'Maximum capacity (optional)';

  @override
  String get groupFieldFee => 'Monthly fee in EGP (optional)';

  @override
  String get groupSlotsTitle => 'Weekly schedule';

  @override
  String get groupSlotDay => 'Day';

  @override
  String get groupSlotDuration => 'Duration in minutes';

  @override
  String get groupAddSlot => 'Add a time slot';

  @override
  String get groupSlotRemove => 'Remove the time slot';

  @override
  String get groupNoTeachers =>
      'There are no active teachers. Add them from the team screen first.';

  @override
  String get groupInvalidCapacity => 'Enter a valid number (1 or more)';

  @override
  String get groupInvalidFee => 'Enter a valid price (0 or more)';

  @override
  String get groupInvalidDuration =>
      'The duration must be from 1 to 480 minutes';

  @override
  String get groupStudentsMenu => 'Enroll students';

  @override
  String groupEnrolledCount(int count) {
    return '$count students enrolled';
  }

  @override
  String get groupFullBadge => 'Full';

  @override
  String get groupStudentsSearchHint => 'Search by name or number';

  @override
  String get groupGradeRequired => 'Choose the group\'s grade';

  @override
  String groupStudentsGradeOnly(String grade) {
    return '$grade students only';
  }

  @override
  String get groupStudentsEmptyForGrade => 'No students in this grade';

  @override
  String get groupStudentsEmpty => 'No students to show';

  @override
  String get groupSessionsMenu => 'Sessions';

  @override
  String get sessionsGenerateButton => 'Generate sessions for the coming weeks';

  @override
  String sessionsGenerateResult(int created, int skipped) {
    return '$created new sessions were created ($skipped already existed)';
  }

  @override
  String get sessionsEmpty =>
      'No upcoming sessions. Generate the coming weeks sessions from the button above.';

  @override
  String get sessionScheduledBadge => 'Scheduled';

  @override
  String get sessionCancelledBadge => 'Cancelled';

  @override
  String get sessionCancelAction => 'Cancel the session';

  @override
  String get sessionCancelTitle => 'Cancel the session?';

  @override
  String sessionCancelMessage(String date) {
    return 'The session on $date will be cancelled and will not be recreated automatically. Do you want to continue?';
  }

  @override
  String get sessionDeleteAction => 'Delete the session permanently';

  @override
  String get sessionDeleteTitle => 'Delete the session permanently?';

  @override
  String sessionDeleteMessage(String date) {
    return 'The cancelled session on $date will be deleted from the app and from the database and cannot be restored. Do you want to continue?';
  }

  @override
  String get sessionDeleteConfirm => 'Delete permanently';

  @override
  String get sessionDeleted => 'The session was deleted.';

  @override
  String get sessionCancelConfirm => 'Cancel the session';

  @override
  String get sessionsScopeUpcoming => 'Upcoming';

  @override
  String get sessionsScopePast => 'Past';

  @override
  String get sessionsPastEmpty => 'There are no past sessions for this group.';

  @override
  String get sessionAttendanceAction => 'Session attendance';

  @override
  String get sessionAttendanceTitle => 'Session attendance';

  @override
  String get myAccountTitle => 'My account';

  @override
  String get myAccountName => 'Name';

  @override
  String get myAccountEmail => 'Email';

  @override
  String get myAccountPhone => 'Mobile';

  @override
  String get myAccountType => 'Account type';

  @override
  String get myAccountLoadError => 'Could not load the account data';

  @override
  String get accountDeleteAction => 'Delete the account permanently';

  @override
  String get accountDeleteTitle => 'Delete the account permanently';

  @override
  String get accountDeleteMessage =>
      'Your account and its data will be deleted permanently and cannot be restored. Enter your password to confirm.';

  @override
  String get accountDeleteConfirm => 'Delete permanently';

  @override
  String get accountDeleteFailed =>
      'Could not delete the account. Please try again.';

  @override
  String groupRoomConflict(String group, String day, String start, String end) {
    return 'This room is booked for the group \"$group\" on $day from $start to $end';
  }

  @override
  String get groupUnarchiveAction => 'Restore';

  @override
  String get groupDeleteAction => 'Delete permanently';

  @override
  String get groupDeleteTitle => 'Delete the group permanently?';

  @override
  String groupDeleteMessage(String name) {
    return '\"$name\" will be deleted permanently and cannot be restored. Deleting is only possible for a group with no sessions (scheduled or cancelled) and no enrolled students. Archiving is safer.';
  }

  @override
  String get groupDeleteConfirm => 'Delete permanently';

  @override
  String get linkEnterTitle => 'Link the account to a student';

  @override
  String get linkStudentIntro =>
      'Enter the link code you received from the center to link your account to your student profile.';

  @override
  String get linkGuardianIntro =>
      'Enter the link code you received from the center to follow your child attendance and scores.';

  @override
  String get linkCodeLabel => 'Link code';

  @override
  String get linkCodeHint => 'Example: AB3CD4EF';

  @override
  String get linkConsentTitle => 'Link consent';

  @override
  String get linkConsentStudent =>
      'By linking your account you will see your schedule, attendance and results, and the center can connect your study data to your account. You can unlink at any time.';

  @override
  String linkConsentGuardian(int max) {
    return 'By linking your account you agree to see the student study data (attendance, scores and schedule). The maximum is $max guardians per student, and you can unlink at any time.';
  }

  @override
  String get linkConsentAgree => 'I agree';

  @override
  String get linkSubmit => 'Link';

  @override
  String get linkGradeLabel => 'Your grade';

  @override
  String get linkSuccess => 'Linked successfully';

  @override
  String get linkUnlink => 'Unlink';

  @override
  String get linkUnlinkTitle => 'Unlink';

  @override
  String linkUnlinkMessage(String name) {
    return 'Do you want to unlink your account from the student $name? You will no longer be able to see their data.';
  }

  @override
  String get linkedAccountsTitle => 'Linked accounts';

  @override
  String get linkedAccountsEmpty =>
      'There are no accounts linked to this student.';

  @override
  String get linkedAccountStudent => 'Student account';

  @override
  String linkedAccountGuardian(String relation) {
    return 'Guardian ($relation)';
  }

  @override
  String get linkedAccountNoName => 'Account without a name';

  @override
  String linkedAccountUnlinkMessage(String account, String student) {
    return 'Do you want to unlink the account $account from the student $student? The student stays enrolled in the center, and only the account loses access to their data.';
  }

  @override
  String get linkedAccountUnlinked => 'The account was unlinked';

  @override
  String get linkIssueStudentCode => 'Student link code';

  @override
  String get linkIssueGuardianCode => 'Guardian link code';

  @override
  String get linkIssueRelationTitle => 'Relationship';

  @override
  String linkIssueExpires(String date) {
    return 'Valid until $date';
  }

  @override
  String get linkIssueCopy => 'Copy';

  @override
  String get linkIssueCopied => 'Code copied';

  @override
  String get linkIssueClose => 'Close';

  @override
  String get relationFather => 'Father';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationBrother => 'Brother';

  @override
  String get relationSister => 'Sister';

  @override
  String get relationOther => 'Other';

  @override
  String get areaNotLinked => 'Your account is not linked to a student yet.';

  @override
  String get areaLinkStudentButton => 'Link my account with the student code';

  @override
  String get areaScheduleTitle => 'Weekly schedule';

  @override
  String get areaAttendanceTitle => 'Attendance record';

  @override
  String get areaResultsTitle => 'Results';

  @override
  String get areaScheduleEmpty => 'No scheduled times';

  @override
  String get classGroupsTitle => 'My grade groups';

  @override
  String get classGroupsEmpty =>
      'No groups are currently available for your grade';

  @override
  String get classGroupsNoGrade =>
      'Your grade has not been set yet. Contact the center.';

  @override
  String classGroupTeacher(String name) {
    return 'Teacher: $name';
  }

  @override
  String classGroupPrice(String price) {
    return 'Monthly price: $price';
  }

  @override
  String classGroupSeats(int taken, int capacity) {
    return 'Seats: $taken of $capacity';
  }

  @override
  String classGroupEnrolled(int count) {
    return 'Enrolled: $count';
  }

  @override
  String get classGroupJoin => 'Join the group';

  @override
  String get classGroupLeave => 'Leave the group';

  @override
  String get classGroupFull => 'Full';

  @override
  String get areaAttendanceEmpty => 'No attendance recorded yet';

  @override
  String get areaResultsEmpty => 'No published results yet';

  @override
  String weekdayName(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'Monday',
      'd2': 'Tuesday',
      'd3': 'Wednesday',
      'd4': 'Thursday',
      'd5': 'Friday',
      'd6': 'Saturday',
      'other': 'Sunday',
    });
    return '$_temp0';
  }

  @override
  String scheduleRoom(String room) {
    return 'Room: $room';
  }

  @override
  String scheduleTimeRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String get attendanceStatusPresent => 'Present';

  @override
  String get attendanceStatusLate => 'Late';

  @override
  String get attendanceStatusExcused => 'Excused absence';

  @override
  String attendanceSummary(int attended, int total) {
    return 'Attended $attended of $total sessions';
  }

  @override
  String attendanceDateTime(String date, String time) {
    return '$date - $time';
  }

  @override
  String resultsAverage(String percent) {
    return 'Overall average: $percent%';
  }

  @override
  String resultsScoreOf(String score, String max) {
    return '$score of $max';
  }

  @override
  String get resultsAbsent => 'Absent';

  @override
  String get resultsExcused => 'Excused';

  @override
  String get resultsPending => 'Not recorded yet';

  @override
  String get guardianNoChildren => 'You have not linked any student yet.';

  @override
  String get guardianLinkChild => 'Link a student with a code';

  @override
  String get guardianAddChild => 'Link another student';

  @override
  String guardianRelation(String relation) {
    return 'Your relation: $relation';
  }

  @override
  String get guardianChooseChild => 'Choose the student';

  @override
  String get appName => 'CenterNet';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get assistantHomeTitle => 'Assistant dashboard';

  @override
  String assistantGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get assistantOnline => 'Online';

  @override
  String get assistantOffline => 'Offline';

  @override
  String assistantTodayCount(int count) {
    return 'You have $count sessions today';
  }

  @override
  String get assistantNoSessionsToday => 'No sessions today';

  @override
  String get assistantCurrentSession => 'Current session';

  @override
  String get assistantNoCurrentSession => 'No session is running now';

  @override
  String get assistantStartScanning => 'Start scanning';

  @override
  String get assistantSessionsTitle => 'Today sessions';

  @override
  String get assistantSessionDetailsTitle => 'Session details';

  @override
  String get sessionStatusCurrent => 'Running';

  @override
  String get sessionStatusUpcoming => 'Upcoming';

  @override
  String get sessionStatusEnded => 'Ended';

  @override
  String get sessionStatusCancelled => 'Cancelled';

  @override
  String get sessionGroupLabel => 'Group';

  @override
  String get sessionTimeLabel => 'Time';

  @override
  String get sessionRoomLabel => 'Room';

  @override
  String get sessionNoRoom => 'Not specified';

  @override
  String get sessionScanStudent => 'Scan student code';

  @override
  String sessionAttendanceSummary(int attended, int total) {
    return '$attended of $total students attended';
  }

  @override
  String sessionAttendanceWaiting(int count) {
    return '$count waiting to sync';
  }

  @override
  String get sessionAttendanceNotYetLabel => 'Not attended yet';

  @override
  String sessionAttendanceNotYet(int count) {
    return '$count students';
  }

  @override
  String get sessionLastScansTitle => 'Latest scans';

  @override
  String get sessionAttendanceListButton => 'Attendance list';

  @override
  String get assistantAttendanceTitle => 'Attendance list';

  @override
  String get assistantAttendanceNoSessions => 'No sessions today';

  @override
  String get attendanceSearchHint => 'Search by name or code';

  @override
  String get attendanceFilterAll => 'All';

  @override
  String get attendanceFilterWaiting => 'Waiting to sync';

  @override
  String get attendanceFilterFailed => 'Sync failed';

  @override
  String get attendanceEmpty => 'No attendance recorded in this session so far';

  @override
  String get attendanceNoResults => 'No results match the search';

  @override
  String get attendanceSyncSynced => 'Synced';

  @override
  String get attendanceSyncWaiting => 'Waiting to sync';

  @override
  String get attendanceSyncFailed => 'Sync failed';

  @override
  String get attendanceUnknownStudent => 'Student not in the group';

  @override
  String attendanceStudentCode(int code) {
    return 'Code $code';
  }

  @override
  String get assistantNavHome => 'Home';

  @override
  String get assistantNavSessions => 'Sessions';

  @override
  String get assistantNavAttendance => 'Attendance';

  @override
  String get assistantNavSync => 'Sync';

  @override
  String get teacherNavHome => 'Home';

  @override
  String teacherGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get teacherActiveGroups => 'Your active groups';

  @override
  String teacherAcademicYear(String from, String to) {
    return 'Academic year $from – $to';
  }

  @override
  String get teacherGroupUnit => 'groups';

  @override
  String teacherStudentsCount(int count) {
    return '$count students';
  }

  @override
  String teacherSubjects(String subjects) {
    return 'Subjects: $subjects';
  }

  @override
  String get teacherNextSession => 'Next session';

  @override
  String get teacherNoNextSession =>
      'No upcoming sessions in your schedule right now.';

  @override
  String get teacherToday => 'Today';

  @override
  String get teacherTomorrow => 'Tomorrow';

  @override
  String get teacherViewMyGroups => 'View my groups';

  @override
  String get teacherNavExams => 'Exams';

  @override
  String get teacherExamsTitle => 'Exams list';

  @override
  String teacherExamsOfSubject(String subject) {
    return '$subject exams';
  }

  @override
  String get teacherExamsOther => 'Other exams';

  @override
  String get teacherExamsEmpty => 'No exams yet. Create the first exam.';

  @override
  String get teacherExamCreateButton => 'Create a new exam';

  @override
  String get teacherExamStatusGraded => 'Graded';

  @override
  String get teacherExamStatusInProgress => 'In progress';

  @override
  String get teacherExamStatusUpcoming => 'Upcoming';

  @override
  String teacherExamSummaryLine(int recorded, int total, String max) {
    return '$recorded of $total scores recorded · out of $max';
  }

  @override
  String get teacherExamFormTitle => 'Create an exam';

  @override
  String get teacherExamFieldName => 'Exam name';

  @override
  String get teacherExamFieldGroup => 'Group';

  @override
  String get teacherExamFieldDate => 'Exam date';

  @override
  String get teacherExamFieldStart => 'Start time';

  @override
  String get teacherExamGroupRequired => 'Choose the group';

  @override
  String get teacherExamNoGroups =>
      'There are no active groups you can create an exam for.';

  @override
  String get teacherExamDetailsTitle => 'Exam details';

  @override
  String get teacherExamAverage => 'Average';

  @override
  String teacherExamRecordedCount(int done, int total) {
    return '$done of $total recorded';
  }

  @override
  String get teacherExamStudentScores => 'Student scores';

  @override
  String get teacherExamScoreRecorded => 'Score recorded';

  @override
  String get teacherExamNotRecorded => 'Not recorded yet';

  @override
  String get teacherExamRecordButton => 'Record scores';

  @override
  String teacherStudentNo(String no) {
    return 'Student no.: $no';
  }

  @override
  String get teacherScoresTitle => 'Record scores';

  @override
  String get teacherScoresSearchHint => 'Name or student number';

  @override
  String get teacherScoresSaveAll => 'Save scores';

  @override
  String get teacherScoresNote =>
      'An empty field is not counted as zero. Any score above the maximum is rejected.';

  @override
  String teacherScoresFinal(String max) {
    return 'Maximum score: $max';
  }

  @override
  String teacherScoresSaved(int count) {
    return '$count scores saved';
  }

  @override
  String get teacherScoresNothing => 'No new scores to save';

  @override
  String teacherScoresSomeFailed(int count) {
    return 'Could not save $count scores. Check the red fields.';
  }

  @override
  String get teacherScoresNoMatch => 'No student with this name or number';

  @override
  String adminCenterCode(String code) {
    return 'Center code: $code';
  }

  @override
  String get childNavHome => 'Home';

  @override
  String get childNavSchedule => 'Schedule';

  @override
  String get studentNavGrades => 'My scores';

  @override
  String get guardianNavGrades => 'Scores';

  @override
  String get guardianNavProfile => 'Child profile';

  @override
  String get childNextSession => 'Next session';

  @override
  String get childNoNextSession => 'No upcoming sessions';

  @override
  String get childLatestResult => 'Latest result';

  @override
  String get childNextExam => 'Next exam';

  @override
  String get childNoNextExam => 'No upcoming exam';

  @override
  String get childOverviewTitle => 'Monthly follow-up';

  @override
  String get childMonthAttendance => 'Attendance this month';

  @override
  String get childMonthResults => 'Results this month';

  @override
  String get childProfileGroups => 'Groups';

  @override
  String get childProfileNoGroups => 'Not enrolled in any group';

  @override
  String get updatesBell => 'Latest updates';

  @override
  String get updatesBellGuardian => 'Children updates';

  @override
  String get updatesStudentTitle => 'Latest updates';

  @override
  String get updatesGuardianTitle => 'Children updates';

  @override
  String get updatesEmpty => 'No updates';

  @override
  String get updatesGrades => 'Latest scores';

  @override
  String get updatesSessions => 'Today and upcoming sessions';

  @override
  String get updatesAttendance => 'Latest attendance';

  @override
  String get updatesAbsence => 'Latest absence';

  @override
  String get updatesExams => 'Upcoming exams';

  @override
  String get updatesToday => 'Today';

  @override
  String get filterAll => 'All';

  @override
  String get filterThisWeek => 'This week';

  @override
  String get filterNextWeek => 'Next week';

  @override
  String get filterPresent => 'Present';

  @override
  String get filterAbsent => 'Absent';

  @override
  String get attendanceStatusAbsent => 'Absent';

  @override
  String get examDetailsTitle => 'Exam details';

  @override
  String get examYourScore => 'Score';

  @override
  String examMaxScore(String max) {
    return 'Maximum score: $max';
  }

  @override
  String get examTeacherComment => 'Teacher comment';

  @override
  String get examNoComment => 'No comment';

  @override
  String get editContactTitle => 'Edit contact details';

  @override
  String get editContactAction => 'Edit contact details';

  @override
  String get paymentsSectionTitle => 'Fees account';

  @override
  String get paymentsEmpty => 'No payments recorded yet.';

  @override
  String get paymentsRecord => 'Record a payment';

  @override
  String get paymentsGroupLabel => 'Group';

  @override
  String get paymentsMonthLabel => 'Month';

  @override
  String get paymentsAmountLabel => 'Amount';

  @override
  String get paymentsNoteLabel => 'Note (optional)';

  @override
  String get paymentsSave => 'Save the payment';

  @override
  String get paymentsInvalidAmount =>
      'Choose the group and enter an amount greater than zero.';

  @override
  String get paymentsStatusPaid => 'Paid';

  @override
  String get paymentsStatusCancelled => 'Cancelled';

  @override
  String get paymentsCancelAction => 'Cancel';

  @override
  String get paymentsCancelTitle => 'Cancel the payment';

  @override
  String get paymentsCancelReasonLabel => 'Cancellation reason';

  @override
  String get paymentsCancelReasonRequired =>
      'The cancellation reason is required.';

  @override
  String get paymentsCancelConfirm => 'Confirm cancellation';

  @override
  String get paymentsBack => 'Back';

  @override
  String get paymentsNoGroups => 'The student is not enrolled in any group.';

  @override
  String paymentsCancelledReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get paymentsScreenTitle => 'Payments';

  @override
  String get paymentsSearchHint => 'Search by student name';

  @override
  String get paymentsFilterAll => 'All';

  @override
  String get paymentsFilterPaid => 'Paid';

  @override
  String get paymentsFilterUnpaid => 'Unpaid';

  @override
  String get paymentsAllGroups => 'All groups';

  @override
  String get paymentsStatusUnknown => 'Payment status unknown';

  @override
  String get paymentsEmptyMonth => 'No students are enrolled in active groups.';

  @override
  String get paymentsNoResults => 'No results match the search or filters.';

  @override
  String paymentsPaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String get paymentsExportTooltip => 'Export the payments sheet';

  @override
  String get paymentsExportShareTitle => 'Payments sheet';

  @override
  String get paymentsExportEmpty =>
      'No rows to export. Change the search or filters.';

  @override
  String get paymentsCsvStudentNo => 'Student no.';

  @override
  String get paymentsCsvStudent => 'Student name';

  @override
  String get paymentsCsvGrade => 'Grade';

  @override
  String get paymentsCsvGroup => 'Group';

  @override
  String get paymentsCsvMonth => 'Month';

  @override
  String get paymentsCsvStatus => 'Status';

  @override
  String get paymentsCsvDue => 'Due (EGP)';

  @override
  String get paymentsCsvPaid => 'Paid (EGP)';

  @override
  String get paymentsCsvPaidOn => 'Payment date';

  @override
  String get paymentsCsvNote => 'Note';

  @override
  String get childPaymentsTitle => 'Payments';

  @override
  String get childPaymentsRequired => 'Required';

  @override
  String get childPaymentsPaid => 'Paid';

  @override
  String get childPaymentsRemaining => 'Remaining';

  @override
  String get childPaymentsSettled => 'Settled';

  @override
  String get updatesNew => 'New';

  @override
  String get manualAttendanceTitle => 'Manual attendance';

  @override
  String get manualAttendanceButton => 'Manual attendance';

  @override
  String get manualAttendanceHint =>
      'Choose the students who attended. The record is saved on the phone and synced when the internet is back.';

  @override
  String get manualAttendanceEmpty => 'All the session students are recorded';

  @override
  String get manualAttendanceRecord => 'Present';

  @override
  String get manualAttendanceAlready => 'This student is already recorded';

  @override
  String get manualAttendanceFailed =>
      'We could not record the attendance, please try again';

  @override
  String manualAttendanceRecorded(String name) {
    return 'Attendance recorded for $name';
  }

  @override
  String get attendanceActionsMenu => 'Row options';

  @override
  String get attendanceCancelAction => 'Cancel attendance';

  @override
  String get attendanceCancelTitle => 'Cancel attendance';

  @override
  String get attendanceCancelReasonLabel => 'Cancellation reason';

  @override
  String get attendanceCancelReasonHint => 'Write the reason (required)';

  @override
  String get attendanceCancelConfirm => 'Cancel attendance';

  @override
  String get attendanceCancelDone => 'Attendance cancelled';

  @override
  String get attendanceQueueRemove => 'Remove from the queue';

  @override
  String get attendanceQueueRemoveDone => 'Removed from the queue';

  @override
  String get attendanceTransferAction => 'Transfer to another student';

  @override
  String get attendanceTransferTitle => 'Transfer attendance';

  @override
  String get attendanceTransferPick => 'Choose the correct student';

  @override
  String attendanceTransferConfirm(String from, String to) {
    return 'Transfer the attendance of $from to $to?';
  }

  @override
  String attendanceTransferDone(String to) {
    return 'Attendance transferred to $to';
  }

  @override
  String get attendanceTransferNoCandidates =>
      'No other student in the group without attendance';

  @override
  String get attendanceTransferOffline =>
      'Transfer needs the internet, try again when the network is back';

  @override
  String absenceSummary(int absent, int total) {
    return 'Absent $absent of $total sessions';
  }

  @override
  String get absenceNoSessions => 'No past sessions yet';

  @override
  String get absenceVoidedLabel => 'Absent (attendance cancelled)';

  @override
  String absenceWhen(String date, String time) {
    return '$date - $time';
  }

  @override
  String get chooseCenterTitle => 'Choose a center';

  @override
  String get chooseCenterHint =>
      'Your account is in more than one center. Choose the one to open.';

  @override
  String get chooseCenterUnnamed => 'Unnamed center';

  @override
  String get chooseCenterCurrent => 'Current';

  @override
  String get chooseCenterEmpty => 'There are no centers in your account.';

  @override
  String get switchCenterAction => 'Switch center';

  @override
  String get addCenterAction => 'Add a center with a code';
}
