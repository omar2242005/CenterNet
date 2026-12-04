import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل'**
  String get loading;

  /// No description provided for @emptyDefault.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات لعرضها'**
  String get emptyDefault;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In ar, this message translates to:
  /// **'مسح البحث'**
  String get clearSearch;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة السر'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة السر'**
  String get hidePassword;

  /// No description provided for @qrSemantics.
  ///
  /// In ar, this message translates to:
  /// **'رمز QR الخاص بالطالب'**
  String get qrSemantics;

  /// No description provided for @validationRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get validationRequired;

  /// No description provided for @validationNameTooShort.
  ///
  /// In ar, this message translates to:
  /// **'الاسم قصير جدًا'**
  String get validationNameTooShort;

  /// No description provided for @validationNameTooLong.
  ///
  /// In ar, this message translates to:
  /// **'الاسم طويل جدًا'**
  String get validationNameTooLong;

  /// No description provided for @validationNameInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الاسم يجب أن يحتوي على حروف فقط'**
  String get validationNameInvalid;

  /// No description provided for @validationMobileInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل غير صالح، مثال: 01012345678'**
  String get validationMobileInvalid;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني غير صالح'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر يجب ألا تقل عن 8 أحرف'**
  String get validationPasswordTooShort;

  /// No description provided for @validationScoreInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة غير صالحة'**
  String get validationScoreInvalid;

  /// No description provided for @validationScoreOutOfRange.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة خارج النطاق المسموح'**
  String get validationScoreOutOfRange;

  /// No description provided for @validationScoreStep.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة تُكتب بخطوة 0.5 فقط'**
  String get validationScoreStep;

  /// No description provided for @currencyEgp.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ج.م'**
  String currencyEgp(String amount);

  /// No description provided for @dateFull.
  ///
  /// In ar, this message translates to:
  /// **'{day} {month} {year}'**
  String dateFull(int day, String month, int year);

  /// اسم الشهر. القيمة m1..m12، وأي قيمة تانية بترجّع ديسمبر.
  ///
  /// In ar, this message translates to:
  /// **'{month, select, m1{يناير} m2{فبراير} m3{مارس} m4{أبريل} m5{مايو} m6{يونيو} m7{يوليو} m8{أغسطس} m9{سبتمبر} m10{أكتوبر} m11{نوفمبر} other{ديسمبر}}'**
  String monthName(String month);

  /// No description provided for @timeFormat.
  ///
  /// In ar, this message translates to:
  /// **'{hour}:{minute} {period}'**
  String timeFormat(String hour, String minute, String period);

  /// No description provided for @am.
  ///
  /// In ar, this message translates to:
  /// **'ص'**
  String get am;

  /// No description provided for @pm.
  ///
  /// In ar, this message translates to:
  /// **'م'**
  String get pm;

  /// No description provided for @authLoginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get authLoginTitle;

  /// No description provided for @authEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get authPassword;

  /// No description provided for @authLoginButton.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get authLoginButton;

  /// No description provided for @authForgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟'**
  String get authForgotPassword;

  /// No description provided for @authCreateAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب جديد'**
  String get authCreateAccount;

  /// No description provided for @authRegisterTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get authRegisterTitle;

  /// No description provided for @authName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get authName;

  /// No description provided for @authPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get authPhone;

  /// No description provided for @authContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get authContinue;

  /// No description provided for @authHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لدي حساب بالفعل'**
  String get authHaveAccount;

  /// No description provided for @authAccountTypeTitle.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحساب'**
  String get authAccountTypeTitle;

  /// No description provided for @authAccountTypeNotice.
  ///
  /// In ar, this message translates to:
  /// **'اختيارك لنوع الحساب لا يمنحك أي صلاحيات. تحصل على الصلاحيات بإنشاء سنتر أو بإدخال كود دعوة.'**
  String get authAccountTypeNotice;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get authCreateAccountButton;

  /// No description provided for @accountTypeAdmin.
  ///
  /// In ar, this message translates to:
  /// **'مدير سنتر'**
  String get accountTypeAdmin;

  /// No description provided for @accountTypeStaff.
  ///
  /// In ar, this message translates to:
  /// **'معلم أو مساعد'**
  String get accountTypeStaff;

  /// No description provided for @accountTypeTeacher.
  ///
  /// In ar, this message translates to:
  /// **'معلم'**
  String get accountTypeTeacher;

  /// No description provided for @accountTypeAssistant.
  ///
  /// In ar, this message translates to:
  /// **'مساعد'**
  String get accountTypeAssistant;

  /// No description provided for @accountTypeGuardian.
  ///
  /// In ar, this message translates to:
  /// **'ولي أمر'**
  String get accountTypeGuardian;

  /// No description provided for @accountTypeStudent.
  ///
  /// In ar, this message translates to:
  /// **'طالب'**
  String get accountTypeStudent;

  /// No description provided for @authVerifyTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد البريد الإلكتروني'**
  String get authVerifyTitle;

  /// No description provided for @authVerifyBody.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رابط التأكيد إلى {email}. افتح الرابط ثم اضغط \"تم التأكيد\".'**
  String authVerifyBody(String email);

  /// No description provided for @authVerifyCheck.
  ///
  /// In ar, this message translates to:
  /// **'تم التأكيد'**
  String get authVerifyCheck;

  /// No description provided for @authVerifyResend.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرابط'**
  String get authVerifyResend;

  /// No description provided for @authVerifyNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تأكيد البريد بعد. افتح الرابط في الرسالة ثم حاول مرة أخرى.'**
  String get authVerifyNotYet;

  /// No description provided for @authVerifySent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الرابط من جديد.'**
  String get authVerifySent;

  /// No description provided for @authForgotTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة كلمة السر'**
  String get authForgotTitle;

  /// No description provided for @authForgotBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة السر.'**
  String get authForgotBody;

  /// No description provided for @authForgotSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرابط'**
  String get authForgotSend;

  /// No description provided for @authResetSent.
  ///
  /// In ar, this message translates to:
  /// **'لو كان البريد مسجلًا لدينا فسيصلك رابط إعادة التعيين خلال دقائق.'**
  String get authResetSent;

  /// No description provided for @authBackToLogin.
  ///
  /// In ar, this message translates to:
  /// **'العودة لتسجيل الدخول'**
  String get authBackToLogin;

  /// No description provided for @authSignOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get authSignOut;

  /// No description provided for @authSignOutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get authSignOutTitle;

  /// No description provided for @authSignOutMessage.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تسجيل الخروج من حسابك؟'**
  String get authSignOutMessage;

  /// No description provided for @authSignOutFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الخروج. حاول مرة أخرى.'**
  String get authSignOutFailed;

  /// No description provided for @authSignedInTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الدخول'**
  String get authSignedInTitle;

  /// No description provided for @authSignedInBody.
  ///
  /// In ar, this message translates to:
  /// **'أنت مسجل الدخول بالحساب {email}.'**
  String authSignedInBody(String email);

  /// No description provided for @centerCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء سنتر'**
  String get centerCreateTitle;

  /// No description provided for @centerCreateButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء السنتر'**
  String get centerCreateButton;

  /// No description provided for @centerSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات السنتر'**
  String get centerSettingsTitle;

  /// No description provided for @centerName.
  ///
  /// In ar, this message translates to:
  /// **'اسم السنتر'**
  String get centerName;

  /// No description provided for @centerYear.
  ///
  /// In ar, this message translates to:
  /// **'السنة الدراسية'**
  String get centerYear;

  /// No description provided for @centerLateAfter.
  ///
  /// In ar, this message translates to:
  /// **'مدة التأخير (بالدقائق)'**
  String get centerLateAfter;

  /// No description provided for @centerSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get centerSave;

  /// No description provided for @centerSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الإعدادات.'**
  String get centerSaved;

  /// No description provided for @centerNone.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك سنتر بعد.'**
  String get centerNone;

  /// No description provided for @centerYearInvalid.
  ///
  /// In ar, this message translates to:
  /// **'السنة غير صالحة'**
  String get centerYearInvalid;

  /// No description provided for @centerLateInvalid.
  ///
  /// In ar, this message translates to:
  /// **'المدة لازم تكون من 0 إلى 180 دقيقة'**
  String get centerLateInvalid;

  /// No description provided for @staffInviteTeacherTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة معلم'**
  String get staffInviteTeacherTitle;

  /// No description provided for @staffInviteAssistantTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مساعد'**
  String get staffInviteAssistantTitle;

  /// No description provided for @staffRoleTeacher.
  ///
  /// In ar, this message translates to:
  /// **'معلم'**
  String get staffRoleTeacher;

  /// No description provided for @staffRoleAssistant.
  ///
  /// In ar, this message translates to:
  /// **'مساعد'**
  String get staffRoleAssistant;

  /// No description provided for @staffInvitePhone.
  ///
  /// In ar, this message translates to:
  /// **'موبايل الموظف (اختياري، لإرسال الكود عبر واتساب)'**
  String get staffInvitePhone;

  /// No description provided for @staffInviteCreate.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الكود'**
  String get staffInviteCreate;

  /// No description provided for @staffInviteReadyTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء كود الدعوة'**
  String get staffInviteReadyTitle;

  /// No description provided for @staffInviteCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود الدعوة'**
  String get staffInviteCodeLabel;

  /// No description provided for @staffInviteValidUntil.
  ///
  /// In ar, this message translates to:
  /// **'صالح حتى {date}'**
  String staffInviteValidUntil(String date);

  /// No description provided for @staffInviteNote.
  ///
  /// In ar, this message translates to:
  /// **'الكود يُستخدم مرة واحدة فقط. بعد قبوله يصبح الموظف عضوًا في السنتر بالدور المحدد.'**
  String get staffInviteNote;

  /// No description provided for @staffInviteCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الكود'**
  String get staffInviteCopy;

  /// No description provided for @staffInviteCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الكود'**
  String get staffInviteCopied;

  /// No description provided for @staffInviteWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'إرسال عبر واتساب'**
  String get staffInviteWhatsapp;

  /// No description provided for @staffInviteAnother.
  ///
  /// In ar, this message translates to:
  /// **'إضافة موظف آخر'**
  String get staffInviteAnother;

  /// No description provided for @staffInviteMessageNoName.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا، تمت دعوتك للانضمام إلى {center} بصفة {role} على تطبيق CenterNet.\nكود الدعوة: {code}\nالكود صالح لمدة 7 أيام ويُستخدم مرة واحدة. سجّل حسابك في التطبيق ثم أدخل الكود.'**
  String staffInviteMessageNoName(String center, String role, String code);

  /// No description provided for @staffJoinEntry.
  ///
  /// In ar, this message translates to:
  /// **'لدي كود دعوة'**
  String get staffJoinEntry;

  /// No description provided for @staffJoinTitle.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام بكود دعوة'**
  String get staffJoinTitle;

  /// No description provided for @staffJoinIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كود الدعوة اللي وصلك من مدير السنتر.'**
  String get staffJoinIntro;

  /// No description provided for @staffJoinCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود الدعوة'**
  String get staffJoinCodeLabel;

  /// No description provided for @staffJoinCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الكود يتكون من 8 رموز (حروف إنجليزية وأرقام)'**
  String get staffJoinCodeInvalid;

  /// No description provided for @staffJoinButton.
  ///
  /// In ar, this message translates to:
  /// **'انضمام'**
  String get staffJoinButton;

  /// No description provided for @staffJoinSuccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم الانضمام بنجاح'**
  String get staffJoinSuccessTitle;

  /// No description provided for @staffJoinSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'أصبحت عضوًا في {center} بصفة {role}.'**
  String staffJoinSuccessBody(String center, String role);

  /// No description provided for @staffJoinContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get staffJoinContinue;

  /// No description provided for @staffJoinCheckButton.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get staffJoinCheckButton;

  /// No description provided for @staffJoinConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع بيانات الدعوة'**
  String get staffJoinConfirmTitle;

  /// No description provided for @staffJoinConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'الكود ده هيضيفك للسنتر بصفة {role}.'**
  String staffJoinConfirmBody(String role);

  /// No description provided for @staffJoinConfirmNote.
  ///
  /// In ar, this message translates to:
  /// **'هيظهر اسم السنتر بعد ما تنضم. لو الدور مش اللي المفروض يوصلك، اطلب كود تاني من مدير السنتر.'**
  String get staffJoinConfirmNote;

  /// No description provided for @staffJoinConfirmButton.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الانضمام'**
  String get staffJoinConfirmButton;

  /// No description provided for @staffJoinChangeCode.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الكود'**
  String get staffJoinChangeCode;

  /// No description provided for @staffListTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموظفون'**
  String get staffListTitle;

  /// No description provided for @staffListEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد موظفون'**
  String get staffListEmpty;

  /// No description provided for @staffRoleAdmin.
  ///
  /// In ar, this message translates to:
  /// **'مدير'**
  String get staffRoleAdmin;

  /// No description provided for @staffStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get staffStatusActive;

  /// No description provided for @staffStatusDisabled.
  ///
  /// In ar, this message translates to:
  /// **'معطّل'**
  String get staffStatusDisabled;

  /// No description provided for @staffMenuTooltip.
  ///
  /// In ar, this message translates to:
  /// **'خيارات الموظف'**
  String get staffMenuTooltip;

  /// No description provided for @staffActionDisable.
  ///
  /// In ar, this message translates to:
  /// **'تعطيل'**
  String get staffActionDisable;

  /// No description provided for @staffActionEnable.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get staffActionEnable;

  /// No description provided for @staffActionRename.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم'**
  String get staffActionRename;

  /// No description provided for @staffRenameTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل اسم الموظف'**
  String get staffRenameTitle;

  /// No description provided for @staffNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get staffNameLabel;

  /// No description provided for @staffDisableTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعطيل الموظف'**
  String get staffDisableTitle;

  /// No description provided for @staffDisableMessage.
  ///
  /// In ar, this message translates to:
  /// **'{name} لن يتمكن من استخدام السنتر حتى تعيد تفعيله. هل تريد المتابعة؟'**
  String staffDisableMessage(String name);

  /// No description provided for @staffEnableTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الموظف'**
  String get staffEnableTitle;

  /// No description provided for @staffEnableMessage.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إعادة تفعيل {name}؟'**
  String staffEnableMessage(String name);

  /// No description provided for @scanTitle.
  ///
  /// In ar, this message translates to:
  /// **'مسح الحضور'**
  String get scanTitle;

  /// No description provided for @scanTitleDemo.
  ///
  /// In ar, this message translates to:
  /// **'مسح الحضور (تجريبي)'**
  String get scanTitleDemo;

  /// No description provided for @scanHint.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا ناحية رمز الـ QR الخاص بالطالب'**
  String get scanHint;

  /// No description provided for @scanWaiting.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار مسح أول رمز'**
  String get scanWaiting;

  /// No description provided for @scanTorch.
  ///
  /// In ar, this message translates to:
  /// **'الفلاش'**
  String get scanTorch;

  /// No description provided for @scanSwitchCamera.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الكاميرا'**
  String get scanSwitchCamera;

  /// No description provided for @scanPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إذن الكاميرا لمسح الحضور. فعّله من إعدادات الجهاز ثم ارجع للشاشة.'**
  String get scanPermissionDenied;

  /// No description provided for @scanCameraUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا غير متاحة على هذا الجهاز'**
  String get scanCameraUnsupported;

  /// No description provided for @scanCameraError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل الكاميرا'**
  String get scanCameraError;

  /// No description provided for @scanRecordedPresent.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل حضور {student}'**
  String scanRecordedPresent(String student);

  /// No description provided for @scanRecordedLate.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل {student} متأخرًا'**
  String scanRecordedLate(String student);

  /// No description provided for @scanAlreadyRegistered.
  ///
  /// In ar, this message translates to:
  /// **'{student} مسجّل بالفعل'**
  String scanAlreadyRegistered(String student);

  /// No description provided for @scanVoidedBefore.
  ///
  /// In ar, this message translates to:
  /// **'{student} ملغى سابقًا — راجع المصحح'**
  String scanVoidedBefore(String student);

  /// No description provided for @scanNotRegistered.
  ///
  /// In ar, this message translates to:
  /// **'{student} غير مسجّل في مجموعة هذه الحصة'**
  String scanNotRegistered(String student);

  /// No description provided for @scanOtherCenter.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرمز تابع لسنتر آخر'**
  String get scanOtherCenter;

  /// No description provided for @scanInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز غير صالح'**
  String get scanInvalidCode;

  /// No description provided for @scanStorageError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ المسحة على الجهاز، حاول مرة أخرى'**
  String get scanStorageError;

  /// No description provided for @scanLocalListCorrupt.
  ///
  /// In ar, this message translates to:
  /// **'قائمة المسحات المحلية تالفة، المسح متوقف'**
  String get scanLocalListCorrupt;

  /// No description provided for @scanCountPresent.
  ///
  /// In ar, this message translates to:
  /// **'حاضر {count}'**
  String scanCountPresent(int count);

  /// No description provided for @scanCountLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر {count}'**
  String scanCountLate(int count);

  /// No description provided for @scanCountRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض {count}'**
  String scanCountRejected(int count);

  /// No description provided for @scanPendingCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} بانتظار المزامنة'**
  String scanPendingCount(int count);

  /// No description provided for @scanDemoBanner.
  ///
  /// In ar, this message translates to:
  /// **'نموذج أولي: بيانات تجريبية، والمسحات لا تُحفظ على الجهاز'**
  String get scanDemoBanner;

  /// No description provided for @scanDemoCasesTitle.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كل نتيجة'**
  String get scanDemoCasesTitle;

  /// No description provided for @scanDemoCasePresentPaid.
  ///
  /// In ar, this message translates to:
  /// **'حاضر ودافع'**
  String get scanDemoCasePresentPaid;

  /// No description provided for @scanDemoCasePresentUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'حاضر ومش دافع'**
  String get scanDemoCasePresentUnpaid;

  /// No description provided for @scanDemoCaseLatePaid.
  ///
  /// In ar, this message translates to:
  /// **'متأخر ودافع'**
  String get scanDemoCaseLatePaid;

  /// No description provided for @scanDemoCaseLateUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'متأخر ومش دافع'**
  String get scanDemoCaseLateUnpaid;

  /// No description provided for @scanDemoCaseAlready.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل بالفعل'**
  String get scanDemoCaseAlready;

  /// No description provided for @scanDemoCaseOtherCenter.
  ///
  /// In ar, this message translates to:
  /// **'تابع لسنتر آخر'**
  String get scanDemoCaseOtherCenter;

  /// No description provided for @scanDemoCaseNotRegistered.
  ///
  /// In ar, this message translates to:
  /// **'غير مسجّل في المجموعة'**
  String get scanDemoCaseNotRegistered;

  /// No description provided for @scanDemoCaseInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رمز غير صالح'**
  String get scanDemoCaseInvalid;

  /// No description provided for @scanDemoOtherCenterNote.
  ///
  /// In ar, this message translates to:
  /// **'الرمز ده كارت من سنتر تاني: الطالب ممكن يكون مسجّل في أكتر من سنتر، وكل سنتر ليه كارت لوحده. الحل إنه يفتح كارت السنتر الصح من التطبيق وامسحه.'**
  String get scanDemoOtherCenterNote;

  /// اسم طالب للعرض في أزرار وضع العرض
  ///
  /// In ar, this message translates to:
  /// **'طالب تجريبي {n}'**
  String scanDemoStudentName(int n);

  /// No description provided for @syncTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة المسحات'**
  String get syncTitle;

  /// No description provided for @syncSignOutWarning.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج قبل اكتمال المزامنة قد يؤدي إلى فقد بيانات حضور الطلاب.'**
  String get syncSignOutWarning;

  /// No description provided for @syncNoConnection.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get syncNoConnection;

  /// No description provided for @syncNoConnectionHint.
  ///
  /// In ar, this message translates to:
  /// **'أعد الاتصال بالإنترنت ثم حاول المزامنة مرة أخرى.'**
  String get syncNoConnectionHint;

  /// No description provided for @syncInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ رفع المسحات'**
  String get syncInProgress;

  /// No description provided for @syncProgress.
  ///
  /// In ar, this message translates to:
  /// **'تمت مزامنة {completed} من {total}'**
  String syncProgress(int completed, int total);

  /// No description provided for @syncDone.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت المزامنة'**
  String get syncDone;

  /// No description provided for @syncDoneCount.
  ///
  /// In ar, this message translates to:
  /// **'تم رفع {count} مسحة بنجاح.'**
  String syncDoneCount(int count);

  /// No description provided for @syncNeedsAction.
  ///
  /// In ar, this message translates to:
  /// **'{count} مسحة تحتاج إلى إجراء.'**
  String syncNeedsAction(int count);

  /// No description provided for @syncRetryFailed.
  ///
  /// In ar, this message translates to:
  /// **'إعادة محاولة المسحات الفاشلة'**
  String get syncRetryFailed;

  /// No description provided for @syncPending.
  ///
  /// In ar, this message translates to:
  /// **'{count} مسحة بانتظار المزامنة'**
  String syncPending(int count);

  /// No description provided for @syncStart.
  ///
  /// In ar, this message translates to:
  /// **'بدء المزامنة'**
  String get syncStart;

  /// No description provided for @syncEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مسحات بانتظار المزامنة'**
  String get syncEmpty;

  /// No description provided for @studentsListTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب'**
  String get studentsListTitle;

  /// No description provided for @studentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة طلاب بعد'**
  String get studentsEmpty;

  /// No description provided for @studentsNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طالب مطابق للبحث'**
  String get studentsNoResults;

  /// No description provided for @studentsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الرقم أو الموبايل'**
  String get studentsSearchHint;

  /// زر في قايمة الطلاب بيعمل كود فاضي الطالب بيسجل بيه بنفسه.
  ///
  /// In ar, this message translates to:
  /// **'كود طالب جديد'**
  String get studentsNewCode;

  /// No description provided for @studentsTabComplete.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب'**
  String get studentsTabComplete;

  /// No description provided for @studentsTabPending.
  ///
  /// In ar, this message translates to:
  /// **'مستنيين استكمال بيانات'**
  String get studentsTabPending;

  /// No description provided for @studentsTabPendingCount.
  ///
  /// In ar, this message translates to:
  /// **'مستنيين استكمال بيانات ({count})'**
  String studentsTabPendingCount(int count);

  /// No description provided for @studentsPendingEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلاب مستنيين استكمال بيانات'**
  String get studentsPendingEmpty;

  /// No description provided for @studentsEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات الطالب'**
  String get studentsEditTitle;

  /// No description provided for @studentsShowArchived.
  ///
  /// In ar, this message translates to:
  /// **'إظهار المؤرشفين'**
  String get studentsShowArchived;

  /// No description provided for @studentsHideArchived.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المؤرشفين'**
  String get studentsHideArchived;

  /// No description provided for @studentFieldName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطالب'**
  String get studentFieldName;

  /// No description provided for @studentFieldPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get studentFieldPhone;

  /// No description provided for @studentFieldGrade.
  ///
  /// In ar, this message translates to:
  /// **'الصف الدراسي'**
  String get studentFieldGrade;

  /// أول اختيار في قايمة الصفوف: الصف لسه مش محدد.
  ///
  /// In ar, this message translates to:
  /// **'بدون تحديد'**
  String get gradeNone;

  /// No description provided for @studentSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get studentSave;

  /// No description provided for @studentNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطالب: {no}'**
  String studentNumber(int no);

  /// No description provided for @studentDetailTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملف الطالب'**
  String get studentDetailTitle;

  /// No description provided for @studentEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات'**
  String get studentEdit;

  /// No description provided for @studentArchive.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الطالب'**
  String get studentArchive;

  /// No description provided for @studentRestore.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع الطالب'**
  String get studentRestore;

  /// No description provided for @studentArchiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الطالب'**
  String get studentArchiveTitle;

  /// No description provided for @studentArchiveMessage.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إخفاء {name} من القوائم، ولن يُحذف أي من بياناته أو سجل حضوره. هل تريد المتابعة؟'**
  String studentArchiveMessage(String name);

  /// No description provided for @studentArchiveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get studentArchiveConfirm;

  /// No description provided for @studentArchivedBadge.
  ///
  /// In ar, this message translates to:
  /// **'مؤرشف'**
  String get studentArchivedBadge;

  /// No description provided for @studentQrHint.
  ///
  /// In ar, this message translates to:
  /// **'يعرض الطالب هذا الرمز عند دخول الحصة'**
  String get studentQrHint;

  /// No description provided for @studentPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل: {phone}'**
  String studentPhoneLabel(String phone);

  /// No description provided for @studentGradeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصف: {grade}'**
  String studentGradeLabel(String grade);

  /// No description provided for @homeAdminTitle.
  ///
  /// In ar, this message translates to:
  /// **'رئيسية الأدمن'**
  String get homeAdminTitle;

  /// No description provided for @adminNavHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get adminNavHome;

  /// No description provided for @adminHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة السنتر'**
  String get adminHomeTitle;

  /// No description provided for @adminGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String adminGreeting(String name);

  /// No description provided for @studentGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String studentGreeting(String name);

  /// No description provided for @guardianGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String guardianGreeting(String name);

  /// No description provided for @adminShortcuts.
  ///
  /// In ar, this message translates to:
  /// **'الاختصارات'**
  String get adminShortcuts;

  /// No description provided for @adminStatsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرقام {month}'**
  String adminStatsTitle(String month);

  /// No description provided for @adminStatsStudents.
  ///
  /// In ar, this message translates to:
  /// **'طالب'**
  String get adminStatsStudents;

  /// No description provided for @adminStatsPaid.
  ///
  /// In ar, this message translates to:
  /// **'دفعوا'**
  String get adminStatsPaid;

  /// No description provided for @adminStatsLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخرين'**
  String get adminStatsLate;

  /// No description provided for @homeTeacherTitle.
  ///
  /// In ar, this message translates to:
  /// **'رئيسية المعلم'**
  String get homeTeacherTitle;

  /// No description provided for @homeAssistantTitle.
  ///
  /// In ar, this message translates to:
  /// **'رئيسية المساعد'**
  String get homeAssistantTitle;

  /// No description provided for @homeStudentTitle.
  ///
  /// In ar, this message translates to:
  /// **'رئيسية الطالب'**
  String get homeStudentTitle;

  /// No description provided for @homeGuardianTitle.
  ///
  /// In ar, this message translates to:
  /// **'رئيسية ولي الأمر'**
  String get homeGuardianTitle;

  /// No description provided for @homeComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشاشة قيد التطوير.'**
  String get homeComingSoon;

  /// No description provided for @homeInactiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب معطّل'**
  String get homeInactiveTitle;

  /// No description provided for @homeInactiveBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تعطيل حسابك من إدارة السنتر. تواصل مع الأدمن.'**
  String get homeInactiveBody;

  /// No description provided for @homeNoAccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد صلاحيات'**
  String get homeNoAccessTitle;

  /// No description provided for @homeNoAccessBody.
  ///
  /// In ar, this message translates to:
  /// **'حسابك غير مرتبط بسنتر بشكل صحيح. تواصل مع الأدمن أو سجّل الخروج.'**
  String get homeNoAccessBody;

  /// No description provided for @examsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الامتحانات'**
  String get examsTitle;

  /// No description provided for @examsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة امتحانات بعد'**
  String get examsEmpty;

  /// No description provided for @examAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء امتحان'**
  String get examAddTitle;

  /// No description provided for @examFieldTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الامتحان'**
  String get examFieldTitle;

  /// No description provided for @examFieldMax.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة النهائية'**
  String get examFieldMax;

  /// No description provided for @examMaxInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة النهائية لازم تكون رقمًا أكبر من صفر'**
  String get examMaxInvalid;

  /// No description provided for @examSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الامتحان'**
  String get examSave;

  /// No description provided for @examAnnounce.
  ///
  /// In ar, this message translates to:
  /// **'إعلان للطلاب'**
  String get examAnnounce;

  /// No description provided for @examAnnounceHint.
  ///
  /// In ar, this message translates to:
  /// **'هيظهر للطلاب في التحديثات والنتايج.'**
  String get examAnnounceHint;

  /// No description provided for @examAnnounceFailed.
  ///
  /// In ar, this message translates to:
  /// **'الامتحان اتحفظ، بس الإعلان ما نفعش. انشره من شاشة الامتحانات.'**
  String get examAnnounceFailed;

  /// No description provided for @examUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'الامتحان لسه جاي'**
  String get examUpcoming;

  /// No description provided for @examPublished.
  ///
  /// In ar, this message translates to:
  /// **'منشور'**
  String get examPublished;

  /// No description provided for @examDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get examDraft;

  /// No description provided for @examPublish.
  ///
  /// In ar, this message translates to:
  /// **'نشر الدرجات'**
  String get examPublish;

  /// No description provided for @examUnpublish.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء النشر'**
  String get examUnpublish;

  /// No description provided for @examMaxLabel.
  ///
  /// In ar, this message translates to:
  /// **'من {max}'**
  String examMaxLabel(String max);

  /// No description provided for @scoresTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدخال الدرجات'**
  String get scoresTitle;

  /// No description provided for @scoresEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب في المجموعة'**
  String get scoresEmpty;

  /// No description provided for @scoresRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم رصد {done} من {total}'**
  String scoresRecorded(int done, int total);

  /// No description provided for @scoreStateScored.
  ///
  /// In ar, this message translates to:
  /// **'له درجة'**
  String get scoreStateScored;

  /// No description provided for @scoreStateAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get scoreStateAbsent;

  /// No description provided for @scoreStateExcused.
  ///
  /// In ar, this message translates to:
  /// **'معفى'**
  String get scoreStateExcused;

  /// No description provided for @scoreNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لسه'**
  String get scoreNotYet;

  /// No description provided for @scoreFieldScore.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة'**
  String get scoreFieldScore;

  /// No description provided for @scoreFieldComment.
  ///
  /// In ar, this message translates to:
  /// **'تعليق (اختياري)'**
  String get scoreFieldComment;

  /// No description provided for @scoreSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get scoreSave;

  /// No description provided for @myGroupsTitle.
  ///
  /// In ar, this message translates to:
  /// **'مجموعاتي'**
  String get myGroupsTitle;

  /// No description provided for @myGroupsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مجموعات مسندة إليك'**
  String get myGroupsEmpty;

  /// No description provided for @teacherGroupsAdd.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء مجموعة جديدة'**
  String get teacherGroupsAdd;

  /// No description provided for @groupExamsButton.
  ///
  /// In ar, this message translates to:
  /// **'الامتحانات والدرجات'**
  String get groupExamsButton;

  /// No description provided for @groupNoStudents.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب في المجموعة'**
  String get groupNoStudents;

  /// No description provided for @groupStudentsSummary.
  ///
  /// In ar, this message translates to:
  /// **'{students} طالب · {sessions} حصة سابقة'**
  String groupStudentsSummary(int students, int sessions);

  /// No description provided for @groupAbsencesBadge.
  ///
  /// In ar, this message translates to:
  /// **'غياب {count}'**
  String groupAbsencesBadge(int count);

  /// No description provided for @groupsListTitle.
  ///
  /// In ar, this message translates to:
  /// **'المجموعات'**
  String get groupsListTitle;

  /// No description provided for @groupsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مجموعات بعد'**
  String get groupsEmpty;

  /// No description provided for @groupsNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مجموعة مطابقة للبحث'**
  String get groupsNoResults;

  /// No description provided for @groupsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو المادة أو الصف'**
  String get groupsSearchHint;

  /// No description provided for @groupsShowArchived.
  ///
  /// In ar, this message translates to:
  /// **'عرض المؤرشفة'**
  String get groupsShowArchived;

  /// No description provided for @groupsHideArchived.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المؤرشفة'**
  String get groupsHideArchived;

  /// No description provided for @groupArchivedBadge.
  ///
  /// In ar, this message translates to:
  /// **'مؤرشفة'**
  String get groupArchivedBadge;

  /// No description provided for @groupArchiveAction.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get groupArchiveAction;

  /// No description provided for @groupArchiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة المجموعة؟'**
  String get groupArchiveTitle;

  /// No description provided for @groupArchiveMessage.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إخفاء {name} من القوائم، ولن تُحذف بياناتها أو حصصها. هل تريد المتابعة؟'**
  String groupArchiveMessage(String name);

  /// No description provided for @groupArchiveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get groupArchiveConfirm;

  /// No description provided for @groupsAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مجموعة'**
  String get groupsAddTitle;

  /// No description provided for @groupEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المجموعة'**
  String get groupEditTitle;

  /// No description provided for @groupFieldName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المجموعة'**
  String get groupFieldName;

  /// No description provided for @groupFieldSubject.
  ///
  /// In ar, this message translates to:
  /// **'المادة (اختياري)'**
  String get groupFieldSubject;

  /// No description provided for @groupFieldGrade.
  ///
  /// In ar, this message translates to:
  /// **'الصف الدراسي'**
  String get groupFieldGrade;

  /// No description provided for @groupFieldRoom.
  ///
  /// In ar, this message translates to:
  /// **'القاعة (اختياري)'**
  String get groupFieldRoom;

  /// No description provided for @groupFieldTeacher.
  ///
  /// In ar, this message translates to:
  /// **'المعلم'**
  String get groupFieldTeacher;

  /// No description provided for @groupFieldAssistants.
  ///
  /// In ar, this message translates to:
  /// **'المساعدون (اختياري)'**
  String get groupFieldAssistants;

  /// No description provided for @groupFieldCapacity.
  ///
  /// In ar, this message translates to:
  /// **'السعة القصوى (اختياري)'**
  String get groupFieldCapacity;

  /// No description provided for @groupFieldFee.
  ///
  /// In ar, this message translates to:
  /// **'السعر الشهري بالجنيه (اختياري)'**
  String get groupFieldFee;

  /// No description provided for @groupSlotsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد الأسبوعية'**
  String get groupSlotsTitle;

  /// No description provided for @groupSlotDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get groupSlotDay;

  /// No description provided for @groupSlotDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة بالدقائق'**
  String get groupSlotDuration;

  /// No description provided for @groupAddSlot.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ميعاد'**
  String get groupAddSlot;

  /// No description provided for @groupSlotRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف الميعاد'**
  String get groupSlotRemove;

  /// No description provided for @groupNoTeachers.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد معلمون نشطون. أضفهم من شاشة الفريق أولًا.'**
  String get groupNoTeachers;

  /// No description provided for @groupInvalidCapacity.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقمًا صحيحًا (1 أو أكثر)'**
  String get groupInvalidCapacity;

  /// No description provided for @groupInvalidFee.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سعرًا صحيحًا (0 أو أكثر)'**
  String get groupInvalidFee;

  /// No description provided for @groupInvalidDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة لازم تكون من 1 لـ 480 دقيقة'**
  String get groupInvalidDuration;

  /// No description provided for @groupStudentsMenu.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الطلاب'**
  String get groupStudentsMenu;

  /// No description provided for @groupEnrolledCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} طالب مسجّل'**
  String groupEnrolledCount(int count);

  /// No description provided for @groupFullBadge.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة العدد'**
  String get groupFullBadge;

  /// No description provided for @groupStudentsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الرقم'**
  String get groupStudentsSearchHint;

  /// No description provided for @groupGradeRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر الصف الدراسي للمجموعة'**
  String get groupGradeRequired;

  /// No description provided for @groupStudentsGradeOnly.
  ///
  /// In ar, this message translates to:
  /// **'طلاب {grade} فقط'**
  String groupStudentsGradeOnly(String grade);

  /// No description provided for @groupStudentsEmptyForGrade.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب في هذا الصف'**
  String get groupStudentsEmptyForGrade;

  /// No description provided for @groupStudentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب لعرضهم'**
  String get groupStudentsEmpty;

  /// No description provided for @groupSessionsMenu.
  ///
  /// In ar, this message translates to:
  /// **'الحصص'**
  String get groupSessionsMenu;

  /// No description provided for @sessionsGenerateButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حصص الأسابيع الجاية'**
  String get sessionsGenerateButton;

  /// No description provided for @sessionsGenerateResult.
  ///
  /// In ar, this message translates to:
  /// **'اتكتبت {created} حصة جديدة ({skipped} موجودة بالفعل)'**
  String sessionsGenerateResult(int created, int skipped);

  /// No description provided for @sessionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حصص قادمة. أنشئ حصص الأسابيع الجاية من الزر بالأعلى.'**
  String get sessionsEmpty;

  /// No description provided for @sessionScheduledBadge.
  ///
  /// In ar, this message translates to:
  /// **'مجدولة'**
  String get sessionScheduledBadge;

  /// No description provided for @sessionCancelledBadge.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get sessionCancelledBadge;

  /// No description provided for @sessionCancelAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحصة'**
  String get sessionCancelAction;

  /// No description provided for @sessionCancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحصة؟'**
  String get sessionCancelTitle;

  /// No description provided for @sessionCancelMessage.
  ///
  /// In ar, this message translates to:
  /// **'حصة يوم {date} هتتلغي ولن تُعاد تلقائيًا. هل تريد المتابعة؟'**
  String sessionCancelMessage(String date);

  /// No description provided for @sessionDeleteAction.
  ///
  /// In ar, this message translates to:
  /// **'مسح الحصة نهائيًا'**
  String get sessionDeleteAction;

  /// No description provided for @sessionDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'مسح الحصة نهائيًا؟'**
  String get sessionDeleteTitle;

  /// No description provided for @sessionDeleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'حصة يوم {date} الملغاة هتتمسح من التطبيق ومن قاعدة البيانات ومش هترجع. هل تريد المتابعة؟'**
  String sessionDeleteMessage(String date);

  /// No description provided for @sessionDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'مسح نهائيًا'**
  String get sessionDeleteConfirm;

  /// No description provided for @sessionDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم مسح الحصة.'**
  String get sessionDeleted;

  /// No description provided for @sessionCancelConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحصة'**
  String get sessionCancelConfirm;

  /// No description provided for @sessionsScopeUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get sessionsScopeUpcoming;

  /// No description provided for @sessionsScopePast.
  ///
  /// In ar, this message translates to:
  /// **'السابقة'**
  String get sessionsScopePast;

  /// No description provided for @sessionsPastEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حصص سابقة لهذه المجموعة.'**
  String get sessionsPastEmpty;

  /// No description provided for @sessionAttendanceAction.
  ///
  /// In ar, this message translates to:
  /// **'حضور الحصة'**
  String get sessionAttendanceAction;

  /// No description provided for @sessionAttendanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'حضور الحصة'**
  String get sessionAttendanceTitle;

  /// No description provided for @myAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get myAccountTitle;

  /// No description provided for @myAccountName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get myAccountName;

  /// No description provided for @myAccountEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get myAccountEmail;

  /// No description provided for @myAccountPhone.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل'**
  String get myAccountPhone;

  /// No description provided for @myAccountType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحساب'**
  String get myAccountType;

  /// No description provided for @myAccountLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات الحساب'**
  String get myAccountLoadError;

  /// No description provided for @accountDeleteAction.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب نهائيًا'**
  String get accountDeleteAction;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب نهائيًا'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'هيتحذف حسابك وبياناته نهائيًا ومش هينفع ترجع. اكتب كلمة السر للتأكيد.'**
  String get accountDeleteMessage;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف نهائي'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الحساب. حاول مرة أخرى.'**
  String get accountDeleteFailed;

  /// No description provided for @groupRoomConflict.
  ///
  /// In ar, this message translates to:
  /// **'القاعة دي محجوزة لمجموعة «{group}» يوم {day} من {start} لـ {end}'**
  String groupRoomConflict(String group, String day, String start, String end);

  /// No description provided for @groupUnarchiveAction.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع'**
  String get groupUnarchiveAction;

  /// No description provided for @groupDeleteAction.
  ///
  /// In ar, this message translates to:
  /// **'حذف نهائي'**
  String get groupDeleteAction;

  /// No description provided for @groupDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف نهائي للمجموعة؟'**
  String get groupDeleteTitle;

  /// No description provided for @groupDeleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'«{name}» هتتحذف نهائيًا ومش هينفع ترجع. الحذف ممكن بس لمجموعة ملهاش حصص (مجدولة أو ملغية) ولا طلاب مسجلين — الأرشفة أأمن.'**
  String groupDeleteMessage(String name);

  /// No description provided for @groupDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف نهائي'**
  String get groupDeleteConfirm;

  /// No description provided for @linkEnterTitle.
  ///
  /// In ar, this message translates to:
  /// **'ربط الحساب بالطالب'**
  String get linkEnterTitle;

  /// No description provided for @linkStudentIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كود الربط اللي استلمته من السنتر عشان تربط حسابك بملفك كطالب.'**
  String get linkStudentIntro;

  /// No description provided for @linkGuardianIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كود الربط اللي استلمته من السنتر عشان تتابع حضور ودرجات ابنك أو ابنتك.'**
  String get linkGuardianIntro;

  /// No description provided for @linkCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود الربط'**
  String get linkCodeLabel;

  /// No description provided for @linkCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: AB3CD4EF'**
  String get linkCodeHint;

  /// No description provided for @linkConsentTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة على الربط'**
  String get linkConsentTitle;

  /// No description provided for @linkConsentStudent.
  ///
  /// In ar, this message translates to:
  /// **'بربط حسابك سيظهر لك جدولك وحضورك ونتايجك، ويقدر السنتر يربط بياناتك الدراسية بحسابك. تقدر تفك الربط في أي وقت.'**
  String get linkConsentStudent;

  /// No description provided for @linkConsentGuardian.
  ///
  /// In ar, this message translates to:
  /// **'بربط حسابك أنت توافق على عرض البيانات الدراسية للطالب لك (الحضور والدرجات والجدول). الحد الأقصى {max} أولياء أمور لكل طالب، وتقدر تفك الربط في أي وقت.'**
  String linkConsentGuardian(int max);

  /// No description provided for @linkConsentAgree.
  ///
  /// In ar, this message translates to:
  /// **'أوافق'**
  String get linkConsentAgree;

  /// No description provided for @linkSubmit.
  ///
  /// In ar, this message translates to:
  /// **'ربط'**
  String get linkSubmit;

  /// No description provided for @linkGradeLabel.
  ///
  /// In ar, this message translates to:
  /// **'صفك الدراسي'**
  String get linkGradeLabel;

  /// No description provided for @linkSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم الربط بنجاح'**
  String get linkSuccess;

  /// No description provided for @linkUnlink.
  ///
  /// In ar, this message translates to:
  /// **'فك الربط'**
  String get linkUnlink;

  /// No description provided for @linkUnlinkTitle.
  ///
  /// In ar, this message translates to:
  /// **'فك الربط'**
  String get linkUnlinkTitle;

  /// No description provided for @linkUnlinkMessage.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد فك ربط حسابك بالطالب {name}؟ لن تتمكن من رؤية بياناته بعد ذلك.'**
  String linkUnlinkMessage(String name);

  /// No description provided for @linkedAccountsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات المربوطة'**
  String get linkedAccountsTitle;

  /// No description provided for @linkedAccountsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حسابات مربوطة بالطالب ده.'**
  String get linkedAccountsEmpty;

  /// No description provided for @linkedAccountStudent.
  ///
  /// In ar, this message translates to:
  /// **'حساب الطالب'**
  String get linkedAccountStudent;

  /// No description provided for @linkedAccountGuardian.
  ///
  /// In ar, this message translates to:
  /// **'ولي أمر ({relation})'**
  String linkedAccountGuardian(String relation);

  /// No description provided for @linkedAccountNoName.
  ///
  /// In ar, this message translates to:
  /// **'حساب بدون اسم'**
  String get linkedAccountNoName;

  /// No description provided for @linkedAccountUnlinkMessage.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد فك ربط حساب {account} بالطالب {student}؟ الطالب هيفضل مسجّل في السنتر، والحساب بس هو اللي هيفقد الوصول لبياناته.'**
  String linkedAccountUnlinkMessage(String account, String student);

  /// No description provided for @linkedAccountUnlinked.
  ///
  /// In ar, this message translates to:
  /// **'تم فك ربط الحساب'**
  String get linkedAccountUnlinked;

  /// No description provided for @linkIssueStudentCode.
  ///
  /// In ar, this message translates to:
  /// **'كود ربط الطالب'**
  String get linkIssueStudentCode;

  /// No description provided for @linkIssueGuardianCode.
  ///
  /// In ar, this message translates to:
  /// **'كود ربط ولي الأمر'**
  String get linkIssueGuardianCode;

  /// No description provided for @linkIssueRelationTitle.
  ///
  /// In ar, this message translates to:
  /// **'صلة القرابة'**
  String get linkIssueRelationTitle;

  /// No description provided for @linkIssueExpires.
  ///
  /// In ar, this message translates to:
  /// **'صالح حتى {date}'**
  String linkIssueExpires(String date);

  /// No description provided for @linkIssueCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get linkIssueCopy;

  /// No description provided for @linkIssueCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الكود'**
  String get linkIssueCopied;

  /// No description provided for @linkIssueClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get linkIssueClose;

  /// No description provided for @relationFather.
  ///
  /// In ar, this message translates to:
  /// **'أب'**
  String get relationFather;

  /// No description provided for @relationMother.
  ///
  /// In ar, this message translates to:
  /// **'أم'**
  String get relationMother;

  /// No description provided for @relationBrother.
  ///
  /// In ar, this message translates to:
  /// **'أخ'**
  String get relationBrother;

  /// No description provided for @relationSister.
  ///
  /// In ar, this message translates to:
  /// **'أخت'**
  String get relationSister;

  /// No description provided for @relationOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get relationOther;

  /// No description provided for @areaNotLinked.
  ///
  /// In ar, this message translates to:
  /// **'حسابك غير مربوط بطالب بعد.'**
  String get areaNotLinked;

  /// No description provided for @areaLinkStudentButton.
  ///
  /// In ar, this message translates to:
  /// **'ربط حسابي بكود الطالب'**
  String get areaLinkStudentButton;

  /// No description provided for @areaScheduleTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجدول الأسبوعي'**
  String get areaScheduleTitle;

  /// No description provided for @areaAttendanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل الحضور'**
  String get areaAttendanceTitle;

  /// No description provided for @areaResultsTitle.
  ///
  /// In ar, this message translates to:
  /// **'النتائج'**
  String get areaResultsTitle;

  /// No description provided for @areaScheduleEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد مسجلة'**
  String get areaScheduleEmpty;

  /// No description provided for @classGroupsTitle.
  ///
  /// In ar, this message translates to:
  /// **'مجموعات صفي'**
  String get classGroupsTitle;

  /// No description provided for @classGroupsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مجموعات متاحة لصفك حاليًا'**
  String get classGroupsEmpty;

  /// No description provided for @classGroupsNoGrade.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تحديد صفك الدراسي بعد. تواصل مع السنتر.'**
  String get classGroupsNoGrade;

  /// No description provided for @classGroupTeacher.
  ///
  /// In ar, this message translates to:
  /// **'المعلم: {name}'**
  String classGroupTeacher(String name);

  /// No description provided for @classGroupPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر الشهري: {price}'**
  String classGroupPrice(String price);

  /// No description provided for @classGroupSeats.
  ///
  /// In ar, this message translates to:
  /// **'المقاعد: {taken} من {capacity}'**
  String classGroupSeats(int taken, int capacity);

  /// No description provided for @classGroupEnrolled.
  ///
  /// In ar, this message translates to:
  /// **'عدد المسجلين: {count}'**
  String classGroupEnrolled(int count);

  /// No description provided for @classGroupJoin.
  ///
  /// In ar, this message translates to:
  /// **'انضم للمجموعة'**
  String get classGroupJoin;

  /// No description provided for @classGroupLeave.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الانضمام'**
  String get classGroupLeave;

  /// No description provided for @classGroupFull.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت'**
  String get classGroupFull;

  /// No description provided for @areaAttendanceEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حضور مسجل بعد'**
  String get areaAttendanceEmpty;

  /// No description provided for @areaResultsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج منشورة بعد'**
  String get areaResultsEmpty;

  /// No description provided for @weekdayName.
  ///
  /// In ar, this message translates to:
  /// **'{day, select, d1{الاثنين} d2{الثلاثاء} d3{الأربعاء} d4{الخميس} d5{الجمعة} d6{السبت} other{الأحد}}'**
  String weekdayName(String day);

  /// No description provided for @scheduleRoom.
  ///
  /// In ar, this message translates to:
  /// **'القاعة: {room}'**
  String scheduleRoom(String room);

  /// No description provided for @scheduleTimeRange.
  ///
  /// In ar, this message translates to:
  /// **'{start} - {end}'**
  String scheduleTimeRange(String start, String end);

  /// No description provided for @attendanceStatusPresent.
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get attendanceStatusPresent;

  /// No description provided for @attendanceStatusLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get attendanceStatusLate;

  /// No description provided for @attendanceStatusExcused.
  ///
  /// In ar, this message translates to:
  /// **'غائب بعذر'**
  String get attendanceStatusExcused;

  /// No description provided for @attendanceSummary.
  ///
  /// In ar, this message translates to:
  /// **'حضر {attended} من {total} حصة'**
  String attendanceSummary(int attended, int total);

  /// No description provided for @attendanceDateTime.
  ///
  /// In ar, this message translates to:
  /// **'{date} - {time}'**
  String attendanceDateTime(String date, String time);

  /// No description provided for @resultsAverage.
  ///
  /// In ar, this message translates to:
  /// **'المتوسط العام: {percent}%'**
  String resultsAverage(String percent);

  /// No description provided for @resultsScoreOf.
  ///
  /// In ar, this message translates to:
  /// **'{score} من {max}'**
  String resultsScoreOf(String score, String max);

  /// No description provided for @resultsAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get resultsAbsent;

  /// No description provided for @resultsExcused.
  ///
  /// In ar, this message translates to:
  /// **'معفى'**
  String get resultsExcused;

  /// No description provided for @resultsPending.
  ///
  /// In ar, this message translates to:
  /// **'لم تُرصد بعد'**
  String get resultsPending;

  /// No description provided for @guardianNoChildren.
  ///
  /// In ar, this message translates to:
  /// **'لم تربط أي طالب بعد.'**
  String get guardianNoChildren;

  /// No description provided for @guardianLinkChild.
  ///
  /// In ar, this message translates to:
  /// **'ربط طالب بكود'**
  String get guardianLinkChild;

  /// No description provided for @guardianAddChild.
  ///
  /// In ar, this message translates to:
  /// **'ربط طالب آخر'**
  String get guardianAddChild;

  /// No description provided for @guardianRelation.
  ///
  /// In ar, this message translates to:
  /// **'صلتك: {relation}'**
  String guardianRelation(String relation);

  /// No description provided for @guardianChooseChild.
  ///
  /// In ar, this message translates to:
  /// **'اختر الطالب'**
  String get guardianChooseChild;

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'CenterNet'**
  String get appName;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get settingsTheme;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب الجهاز'**
  String get themeSystem;

  /// No description provided for @assistantHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة المساعد'**
  String get assistantHomeTitle;

  /// No description provided for @assistantGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String assistantGreeting(String name);

  /// No description provided for @assistantOnline.
  ///
  /// In ar, this message translates to:
  /// **'متصل بالإنترنت'**
  String get assistantOnline;

  /// No description provided for @assistantOffline.
  ///
  /// In ar, this message translates to:
  /// **'غير متصل بالإنترنت'**
  String get assistantOffline;

  /// No description provided for @assistantTodayCount.
  ///
  /// In ar, this message translates to:
  /// **'عندك {count} حصص النهارده'**
  String assistantTodayCount(int count);

  /// No description provided for @assistantNoSessionsToday.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حصص النهارده'**
  String get assistantNoSessionsToday;

  /// No description provided for @assistantCurrentSession.
  ///
  /// In ar, this message translates to:
  /// **'الحصة الجارية دلوقتي'**
  String get assistantCurrentSession;

  /// No description provided for @assistantNoCurrentSession.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حصة جارية حاليًا'**
  String get assistantNoCurrentSession;

  /// No description provided for @assistantStartScanning.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ المسح'**
  String get assistantStartScanning;

  /// No description provided for @assistantSessionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'حصص النهارده'**
  String get assistantSessionsTitle;

  /// No description provided for @assistantSessionDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحصة'**
  String get assistantSessionDetailsTitle;

  /// No description provided for @sessionStatusCurrent.
  ///
  /// In ar, this message translates to:
  /// **'جارية'**
  String get sessionStatusCurrent;

  /// No description provided for @sessionStatusUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادمة'**
  String get sessionStatusUpcoming;

  /// No description provided for @sessionStatusEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهت'**
  String get sessionStatusEnded;

  /// No description provided for @sessionStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get sessionStatusCancelled;

  /// No description provided for @sessionGroupLabel.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة'**
  String get sessionGroupLabel;

  /// No description provided for @sessionTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get sessionTimeLabel;

  /// No description provided for @sessionRoomLabel.
  ///
  /// In ar, this message translates to:
  /// **'القاعة'**
  String get sessionRoomLabel;

  /// No description provided for @sessionNoRoom.
  ///
  /// In ar, this message translates to:
  /// **'غير محددة'**
  String get sessionNoRoom;

  /// No description provided for @sessionScanStudent.
  ///
  /// In ar, this message translates to:
  /// **'مسح كود الطالب'**
  String get sessionScanStudent;

  /// No description provided for @sessionAttendanceSummary.
  ///
  /// In ar, this message translates to:
  /// **'حضر {attended} من {total} طالب'**
  String sessionAttendanceSummary(int attended, int total);

  /// No description provided for @sessionAttendanceWaiting.
  ///
  /// In ar, this message translates to:
  /// **'{count} بانتظار المزامنة'**
  String sessionAttendanceWaiting(int count);

  /// No description provided for @sessionAttendanceNotYetLabel.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما حضروش'**
  String get sessionAttendanceNotYetLabel;

  /// No description provided for @sessionAttendanceNotYet.
  ///
  /// In ar, this message translates to:
  /// **'{count} طالب'**
  String sessionAttendanceNotYet(int count);

  /// No description provided for @sessionLastScansTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر عمليات المسح'**
  String get sessionLastScansTitle;

  /// No description provided for @sessionAttendanceListButton.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الحضور'**
  String get sessionAttendanceListButton;

  /// No description provided for @assistantAttendanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الحضور'**
  String get assistantAttendanceTitle;

  /// No description provided for @assistantAttendanceNoSessions.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حصص النهارده'**
  String get assistantAttendanceNoSessions;

  /// No description provided for @attendanceSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الكود'**
  String get attendanceSearchHint;

  /// No description provided for @attendanceFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get attendanceFilterAll;

  /// No description provided for @attendanceFilterWaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المزامنة'**
  String get attendanceFilterWaiting;

  /// No description provided for @attendanceFilterFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشلت المزامنة'**
  String get attendanceFilterFailed;

  /// No description provided for @attendanceEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حضور مسجل في الحصة دي لحد دلوقتي'**
  String get attendanceEmpty;

  /// No description provided for @attendanceNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة للبحث'**
  String get attendanceNoResults;

  /// No description provided for @attendanceSyncSynced.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزامنة'**
  String get attendanceSyncSynced;

  /// No description provided for @attendanceSyncWaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المزامنة'**
  String get attendanceSyncWaiting;

  /// No description provided for @attendanceSyncFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشلت المزامنة'**
  String get attendanceSyncFailed;

  /// No description provided for @attendanceUnknownStudent.
  ///
  /// In ar, this message translates to:
  /// **'طالب مش في المجموعة'**
  String get attendanceUnknownStudent;

  /// No description provided for @attendanceStudentCode.
  ///
  /// In ar, this message translates to:
  /// **'كود {code}'**
  String attendanceStudentCode(int code);

  /// No description provided for @assistantNavHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get assistantNavHome;

  /// No description provided for @assistantNavSessions.
  ///
  /// In ar, this message translates to:
  /// **'الحصص'**
  String get assistantNavSessions;

  /// No description provided for @assistantNavAttendance.
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get assistantNavAttendance;

  /// No description provided for @assistantNavSync.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة'**
  String get assistantNavSync;

  /// No description provided for @teacherNavHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get teacherNavHome;

  /// No description provided for @teacherGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String teacherGreeting(String name);

  /// No description provided for @teacherActiveGroups.
  ///
  /// In ar, this message translates to:
  /// **'مجموعاتك النشطة'**
  String get teacherActiveGroups;

  /// No description provided for @teacherAcademicYear.
  ///
  /// In ar, this message translates to:
  /// **'العام الدراسي {from} – {to}'**
  String teacherAcademicYear(String from, String to);

  /// No description provided for @teacherGroupUnit.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة'**
  String get teacherGroupUnit;

  /// No description provided for @teacherStudentsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} طالبًا'**
  String teacherStudentsCount(int count);

  /// No description provided for @teacherSubjects.
  ///
  /// In ar, this message translates to:
  /// **'المواد: {subjects}'**
  String teacherSubjects(String subjects);

  /// No description provided for @teacherNextSession.
  ///
  /// In ar, this message translates to:
  /// **'الحصة القادمة'**
  String get teacherNextSession;

  /// No description provided for @teacherNoNextSession.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حصص قادمة في جدولك دلوقتي.'**
  String get teacherNoNextSession;

  /// No description provided for @teacherToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get teacherToday;

  /// No description provided for @teacherTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غدًا'**
  String get teacherTomorrow;

  /// No description provided for @teacherViewMyGroups.
  ///
  /// In ar, this message translates to:
  /// **'عرض مجموعاتي'**
  String get teacherViewMyGroups;

  /// No description provided for @teacherNavExams.
  ///
  /// In ar, this message translates to:
  /// **'الامتحانات'**
  String get teacherNavExams;

  /// No description provided for @teacherExamsTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الاختبارات'**
  String get teacherExamsTitle;

  /// No description provided for @teacherExamsOfSubject.
  ///
  /// In ar, this message translates to:
  /// **'اختبارات {subject}'**
  String teacherExamsOfSubject(String subject);

  /// No description provided for @teacherExamsOther.
  ///
  /// In ar, this message translates to:
  /// **'اختبارات أخرى'**
  String get teacherExamsOther;

  /// No description provided for @teacherExamsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش اختبارات. أنشئ أول اختبار.'**
  String get teacherExamsEmpty;

  /// No description provided for @teacherExamCreateButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء اختبار جديد'**
  String get teacherExamCreateButton;

  /// No description provided for @teacherExamStatusGraded.
  ///
  /// In ar, this message translates to:
  /// **'تم الرصد'**
  String get teacherExamStatusGraded;

  /// No description provided for @teacherExamStatusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد الرصد'**
  String get teacherExamStatusInProgress;

  /// No description provided for @teacherExamStatusUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادم'**
  String get teacherExamStatusUpcoming;

  /// No description provided for @teacherExamSummaryLine.
  ///
  /// In ar, this message translates to:
  /// **'{recorded} من {total} درجة مسجلة · من {max}'**
  String teacherExamSummaryLine(int recorded, int total, String max);

  /// No description provided for @teacherExamFormTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء اختبار'**
  String get teacherExamFormTitle;

  /// No description provided for @teacherExamFieldName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الاختبار'**
  String get teacherExamFieldName;

  /// No description provided for @teacherExamFieldGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة'**
  String get teacherExamFieldGroup;

  /// No description provided for @teacherExamFieldDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الاختبار'**
  String get teacherExamFieldDate;

  /// No description provided for @teacherExamFieldStart.
  ///
  /// In ar, this message translates to:
  /// **'وقت البداية'**
  String get teacherExamFieldStart;

  /// No description provided for @teacherExamGroupRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر المجموعة'**
  String get teacherExamGroupRequired;

  /// No description provided for @teacherExamNoGroups.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مجموعات نشطة تقدر تعمل فيها اختبار.'**
  String get teacherExamNoGroups;

  /// No description provided for @teacherExamDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الاختبار'**
  String get teacherExamDetailsTitle;

  /// No description provided for @teacherExamAverage.
  ///
  /// In ar, this message translates to:
  /// **'المتوسط'**
  String get teacherExamAverage;

  /// No description provided for @teacherExamRecordedCount.
  ///
  /// In ar, this message translates to:
  /// **'تم رصد {done} من {total}'**
  String teacherExamRecordedCount(int done, int total);

  /// No description provided for @teacherExamStudentScores.
  ///
  /// In ar, this message translates to:
  /// **'درجات الطلاب'**
  String get teacherExamStudentScores;

  /// No description provided for @teacherExamScoreRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم رصد الدرجة'**
  String get teacherExamScoreRecorded;

  /// No description provided for @teacherExamNotRecorded.
  ///
  /// In ar, this message translates to:
  /// **'لم تُرصد بعد'**
  String get teacherExamNotRecorded;

  /// No description provided for @teacherExamRecordButton.
  ///
  /// In ar, this message translates to:
  /// **'رصد الدرجات'**
  String get teacherExamRecordButton;

  /// No description provided for @teacherStudentNo.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطالب: {no}'**
  String teacherStudentNo(String no);

  /// No description provided for @teacherScoresTitle.
  ///
  /// In ar, this message translates to:
  /// **'رصد الدرجات'**
  String get teacherScoresTitle;

  /// No description provided for @teacherScoresSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم أو رقم الطالب'**
  String get teacherScoresSearchHint;

  /// No description provided for @teacherScoresSaveAll.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الدرجات'**
  String get teacherScoresSaveAll;

  /// No description provided for @teacherScoresNote.
  ///
  /// In ar, this message translates to:
  /// **'الخانة الفاضية لا تُحسب صفرًا. أي درجة أكبر من الدرجة النهائية تُرفض.'**
  String get teacherScoresNote;

  /// No description provided for @teacherScoresFinal.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة النهائية: {max}'**
  String teacherScoresFinal(String max);

  /// No description provided for @teacherScoresSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ {count} درجة'**
  String teacherScoresSaved(int count);

  /// No description provided for @teacherScoresNothing.
  ///
  /// In ar, this message translates to:
  /// **'مفيش درجات جديدة للحفظ'**
  String get teacherScoresNothing;

  /// No description provided for @teacherScoresSomeFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ {count} درجة. راجع الخانات الحمراء.'**
  String teacherScoresSomeFailed(int count);

  /// No description provided for @teacherScoresNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طالب بالاسم أو الرقم ده'**
  String get teacherScoresNoMatch;

  /// No description provided for @adminCenterCode.
  ///
  /// In ar, this message translates to:
  /// **'كود السنتر: {code}'**
  String adminCenterCode(String code);

  /// No description provided for @childNavHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get childNavHome;

  /// No description provided for @childNavSchedule.
  ///
  /// In ar, this message translates to:
  /// **'الجدول'**
  String get childNavSchedule;

  /// No description provided for @studentNavGrades.
  ///
  /// In ar, this message translates to:
  /// **'درجاتي'**
  String get studentNavGrades;

  /// No description provided for @guardianNavGrades.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات'**
  String get guardianNavGrades;

  /// No description provided for @guardianNavProfile.
  ///
  /// In ar, this message translates to:
  /// **'ملف الابن'**
  String get guardianNavProfile;

  /// No description provided for @childNextSession.
  ///
  /// In ar, this message translates to:
  /// **'الحصة القادمة'**
  String get childNextSession;

  /// No description provided for @childNoNextSession.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حصص قادمة'**
  String get childNoNextSession;

  /// No description provided for @childLatestResult.
  ///
  /// In ar, this message translates to:
  /// **'آخر نتيجة'**
  String get childLatestResult;

  /// No description provided for @childNextExam.
  ///
  /// In ar, this message translates to:
  /// **'الامتحان الجاي'**
  String get childNextExam;

  /// No description provided for @childNoNextExam.
  ///
  /// In ar, this message translates to:
  /// **'مفيش امتحان قادم'**
  String get childNoNextExam;

  /// No description provided for @childOverviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الشهر'**
  String get childOverviewTitle;

  /// No description provided for @childMonthAttendance.
  ///
  /// In ar, this message translates to:
  /// **'الحضور هذا الشهر'**
  String get childMonthAttendance;

  /// No description provided for @childMonthResults.
  ///
  /// In ar, this message translates to:
  /// **'نتائج هذا الشهر'**
  String get childMonthResults;

  /// No description provided for @childProfileGroups.
  ///
  /// In ar, this message translates to:
  /// **'المجموعات'**
  String get childProfileGroups;

  /// No description provided for @childProfileNoGroups.
  ///
  /// In ar, this message translates to:
  /// **'غير مسجل في أي مجموعة'**
  String get childProfileNoGroups;

  /// No description provided for @updatesBell.
  ///
  /// In ar, this message translates to:
  /// **'آخر التحديثات'**
  String get updatesBell;

  /// No description provided for @updatesBellGuardian.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات الأبناء'**
  String get updatesBellGuardian;

  /// No description provided for @updatesStudentTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر التحديثات'**
  String get updatesStudentTitle;

  /// No description provided for @updatesGuardianTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات الأبناء'**
  String get updatesGuardianTitle;

  /// No description provided for @updatesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحديثات'**
  String get updatesEmpty;

  /// No description provided for @updatesGrades.
  ///
  /// In ar, this message translates to:
  /// **'أحدث الدرجات'**
  String get updatesGrades;

  /// No description provided for @updatesSessions.
  ///
  /// In ar, this message translates to:
  /// **'حصص اليوم والقادمة'**
  String get updatesSessions;

  /// No description provided for @updatesAttendance.
  ///
  /// In ar, this message translates to:
  /// **'آخر حضور'**
  String get updatesAttendance;

  /// No description provided for @updatesAbsence.
  ///
  /// In ar, this message translates to:
  /// **'آخر غياب'**
  String get updatesAbsence;

  /// No description provided for @updatesExams.
  ///
  /// In ar, this message translates to:
  /// **'امتحانات قادمة'**
  String get updatesExams;

  /// No description provided for @updatesToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get updatesToday;

  /// No description provided for @filterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get filterAll;

  /// No description provided for @filterThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get filterThisWeek;

  /// No description provided for @filterNextWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع القادم'**
  String get filterNextWeek;

  /// No description provided for @filterPresent.
  ///
  /// In ar, this message translates to:
  /// **'حضور'**
  String get filterPresent;

  /// No description provided for @filterAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غياب'**
  String get filterAbsent;

  /// No description provided for @attendanceStatusAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get attendanceStatusAbsent;

  /// No description provided for @examDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الامتحان'**
  String get examDetailsTitle;

  /// No description provided for @examYourScore.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة'**
  String get examYourScore;

  /// No description provided for @examMaxScore.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة النهائية: {max}'**
  String examMaxScore(String max);

  /// No description provided for @examTeacherComment.
  ///
  /// In ar, this message translates to:
  /// **'تعليق المعلم'**
  String get examTeacherComment;

  /// No description provided for @examNoComment.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد تعليق'**
  String get examNoComment;

  /// No description provided for @editContactTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات التواصل'**
  String get editContactTitle;

  /// No description provided for @editContactAction.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات التواصل'**
  String get editContactAction;

  /// No description provided for @paymentsSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'حساب الرسوم'**
  String get paymentsSectionTitle;

  /// No description provided for @paymentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش دفعات مسجلة لسه.'**
  String get paymentsEmpty;

  /// No description provided for @paymentsRecord.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعة'**
  String get paymentsRecord;

  /// No description provided for @paymentsGroupLabel.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة'**
  String get paymentsGroupLabel;

  /// No description provided for @paymentsMonthLabel.
  ///
  /// In ar, this message translates to:
  /// **'الشهر'**
  String get paymentsMonthLabel;

  /// No description provided for @paymentsAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get paymentsAmountLabel;

  /// No description provided for @paymentsNoteLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get paymentsNoteLabel;

  /// No description provided for @paymentsSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الدفعة'**
  String get paymentsSave;

  /// No description provided for @paymentsInvalidAmount.
  ///
  /// In ar, this message translates to:
  /// **'اختار المجموعة واكتب مبلغ أكبر من صفر.'**
  String get paymentsInvalidAmount;

  /// No description provided for @paymentsStatusPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة'**
  String get paymentsStatusPaid;

  /// No description provided for @paymentsStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get paymentsStatusCancelled;

  /// No description provided for @paymentsCancelAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get paymentsCancelAction;

  /// No description provided for @paymentsCancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الدفعة'**
  String get paymentsCancelTitle;

  /// No description provided for @paymentsCancelReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get paymentsCancelReasonLabel;

  /// No description provided for @paymentsCancelReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء مطلوب.'**
  String get paymentsCancelReasonRequired;

  /// No description provided for @paymentsCancelConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الإلغاء'**
  String get paymentsCancelConfirm;

  /// No description provided for @paymentsBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get paymentsBack;

  /// No description provided for @paymentsNoGroups.
  ///
  /// In ar, this message translates to:
  /// **'الطالب مش مسجل في أي مجموعة.'**
  String get paymentsNoGroups;

  /// No description provided for @paymentsCancelledReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {reason}'**
  String paymentsCancelledReason(String reason);

  /// No description provided for @paymentsScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'المدفوعات'**
  String get paymentsScreenTitle;

  /// No description provided for @paymentsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الطالب'**
  String get paymentsSearchHint;

  /// No description provided for @paymentsFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get paymentsFilterAll;

  /// No description provided for @paymentsFilterPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع'**
  String get paymentsFilterPaid;

  /// No description provided for @paymentsFilterUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'غير مدفوع'**
  String get paymentsFilterUnpaid;

  /// No description provided for @paymentsAllGroups.
  ///
  /// In ar, this message translates to:
  /// **'كل المجموعات'**
  String get paymentsAllGroups;

  /// No description provided for @paymentsStatusUnknown.
  ///
  /// In ar, this message translates to:
  /// **'السداد غير معروف'**
  String get paymentsStatusUnknown;

  /// No description provided for @paymentsEmptyMonth.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلاب مسجلين في مجموعات نشطة.'**
  String get paymentsEmptyMonth;

  /// No description provided for @paymentsNoResults.
  ///
  /// In ar, this message translates to:
  /// **'مفيش نتايج مطابقة للبحث أو الفلاتر.'**
  String get paymentsNoResults;

  /// No description provided for @paymentsPaidOn.
  ///
  /// In ar, this message translates to:
  /// **'اتدفع {date}'**
  String paymentsPaidOn(String date);

  /// No description provided for @paymentsExportTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تصدير كشف المدفوعات'**
  String get paymentsExportTooltip;

  /// No description provided for @paymentsExportShareTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف المدفوعات'**
  String get paymentsExportShareTitle;

  /// No description provided for @paymentsExportEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش صفوف تتصدّر. غيّر البحث أو الفلاتر.'**
  String get paymentsExportEmpty;

  /// No description provided for @paymentsCsvStudentNo.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطالب'**
  String get paymentsCsvStudentNo;

  /// No description provided for @paymentsCsvStudent.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطالب'**
  String get paymentsCsvStudent;

  /// No description provided for @paymentsCsvGrade.
  ///
  /// In ar, this message translates to:
  /// **'الصف'**
  String get paymentsCsvGrade;

  /// No description provided for @paymentsCsvGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة'**
  String get paymentsCsvGroup;

  /// No description provided for @paymentsCsvMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر'**
  String get paymentsCsvMonth;

  /// No description provided for @paymentsCsvStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get paymentsCsvStatus;

  /// No description provided for @paymentsCsvDue.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب (ج.م)'**
  String get paymentsCsvDue;

  /// No description provided for @paymentsCsvPaid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع (ج.م)'**
  String get paymentsCsvPaid;

  /// No description provided for @paymentsCsvPaidOn.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدفع'**
  String get paymentsCsvPaidOn;

  /// No description provided for @paymentsCsvNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get paymentsCsvNote;

  /// No description provided for @childPaymentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المدفوعات'**
  String get childPaymentsTitle;

  /// No description provided for @childPaymentsRequired.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب'**
  String get childPaymentsRequired;

  /// No description provided for @childPaymentsPaid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get childPaymentsPaid;

  /// No description provided for @childPaymentsRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get childPaymentsRemaining;

  /// No description provided for @childPaymentsSettled.
  ///
  /// In ar, this message translates to:
  /// **'تم السداد'**
  String get childPaymentsSettled;

  /// No description provided for @updatesNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get updatesNew;

  /// No description provided for @manualAttendanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'حضور يدوي'**
  String get manualAttendanceTitle;

  /// No description provided for @manualAttendanceButton.
  ///
  /// In ar, this message translates to:
  /// **'حضور يدوي'**
  String get manualAttendanceButton;

  /// No description provided for @manualAttendanceHint.
  ///
  /// In ar, this message translates to:
  /// **'اختار الطلاب اللي حضروا. التسجيل بيتحفظ على التليفون وبيتزامن لما النت يرجع.'**
  String get manualAttendanceHint;

  /// No description provided for @manualAttendanceEmpty.
  ///
  /// In ar, this message translates to:
  /// **'كل طلاب الحصة اتسجلوا'**
  String get manualAttendanceEmpty;

  /// No description provided for @manualAttendanceRecord.
  ///
  /// In ar, this message translates to:
  /// **'حضور'**
  String get manualAttendanceRecord;

  /// No description provided for @manualAttendanceAlready.
  ///
  /// In ar, this message translates to:
  /// **'الطالب ده متسجل بالفعل'**
  String get manualAttendanceAlready;

  /// No description provided for @manualAttendanceFailed.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نسجل الحضور، حاول تاني'**
  String get manualAttendanceFailed;

  /// No description provided for @manualAttendanceRecorded.
  ///
  /// In ar, this message translates to:
  /// **'اتسجل حضور {name}'**
  String manualAttendanceRecorded(String name);

  /// No description provided for @attendanceActionsMenu.
  ///
  /// In ar, this message translates to:
  /// **'خيارات السطر'**
  String get attendanceActionsMenu;

  /// No description provided for @attendanceCancelAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحضور'**
  String get attendanceCancelAction;

  /// No description provided for @attendanceCancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحضور'**
  String get attendanceCancelTitle;

  /// No description provided for @attendanceCancelReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get attendanceCancelReasonLabel;

  /// No description provided for @attendanceCancelReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب السبب (مطلوب)'**
  String get attendanceCancelReasonHint;

  /// No description provided for @attendanceCancelConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحضور'**
  String get attendanceCancelConfirm;

  /// No description provided for @attendanceCancelDone.
  ///
  /// In ar, this message translates to:
  /// **'اتلغى الحضور'**
  String get attendanceCancelDone;

  /// No description provided for @attendanceQueueRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف من الطابور'**
  String get attendanceQueueRemove;

  /// No description provided for @attendanceQueueRemoveDone.
  ///
  /// In ar, this message translates to:
  /// **'اتشال من الطابور'**
  String get attendanceQueueRemoveDone;

  /// No description provided for @attendanceTransferAction.
  ///
  /// In ar, this message translates to:
  /// **'تحويل لطالب تاني'**
  String get attendanceTransferAction;

  /// No description provided for @attendanceTransferTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحويل الحضور'**
  String get attendanceTransferTitle;

  /// No description provided for @attendanceTransferPick.
  ///
  /// In ar, this message translates to:
  /// **'اختار الطالب الصح'**
  String get attendanceTransferPick;

  /// No description provided for @attendanceTransferConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تحويل حضور {from} إلى {to}؟'**
  String attendanceTransferConfirm(String from, String to);

  /// No description provided for @attendanceTransferDone.
  ///
  /// In ar, this message translates to:
  /// **'اتحوّل الحضور إلى {to}'**
  String attendanceTransferDone(String to);

  /// No description provided for @attendanceTransferNoCandidates.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طالب تاني في المجموعة من غير حضور'**
  String get attendanceTransferNoCandidates;

  /// No description provided for @attendanceTransferOffline.
  ///
  /// In ar, this message translates to:
  /// **'التحويل محتاج إنترنت، جرّبه لما الشبكة ترجع'**
  String get attendanceTransferOffline;

  /// No description provided for @absenceSummary.
  ///
  /// In ar, this message translates to:
  /// **'غاب {absent} من {total} حصة'**
  String absenceSummary(int absent, int total);

  /// No description provided for @absenceNoSessions.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حصص فاتت لسه'**
  String get absenceNoSessions;

  /// No description provided for @absenceVoidedLabel.
  ///
  /// In ar, this message translates to:
  /// **'غائب (حضور ملغي)'**
  String get absenceVoidedLabel;

  /// No description provided for @absenceWhen.
  ///
  /// In ar, this message translates to:
  /// **'{date} - {time}'**
  String absenceWhen(String date, String time);

  /// No description provided for @chooseCenterTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر السنتر'**
  String get chooseCenterTitle;

  /// No description provided for @chooseCenterHint.
  ///
  /// In ar, this message translates to:
  /// **'حسابك في أكثر من سنتر. اختر السنتر الذي تريد فتحه.'**
  String get chooseCenterHint;

  /// No description provided for @chooseCenterUnnamed.
  ///
  /// In ar, this message translates to:
  /// **'سنتر بدون اسم'**
  String get chooseCenterUnnamed;

  /// No description provided for @chooseCenterCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الحالي'**
  String get chooseCenterCurrent;

  /// No description provided for @chooseCenterEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سناتر في حسابك.'**
  String get chooseCenterEmpty;

  /// No description provided for @switchCenterAction.
  ///
  /// In ar, this message translates to:
  /// **'تبديل السنتر'**
  String get switchCenterAction;

  /// No description provided for @addCenterAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سنتر بكود'**
  String get addCenterAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
