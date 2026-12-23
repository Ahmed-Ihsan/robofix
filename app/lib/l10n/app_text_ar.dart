// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_text.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppTextAr extends AppText {
  AppTextAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'روبوفيكس';

  @override
  String get tagline => 'نصلح المحطة ونتعلّم البرمجة';

  @override
  String get play => 'لنبدأ';

  @override
  String get start => 'لنبدأ';

  @override
  String get settings => 'الإعدادات';

  @override
  String get back => 'رجوع';

  @override
  String get stationName => 'محطة الإصلاح';

  @override
  String get stationMap => 'خريطة المحطة';

  @override
  String get playLevel => 'لنلعب المستوى [n]';

  @override
  String get levelNumber => 'المستوى [n]';

  @override
  String get levelWithTitle => 'المستوى [n]: [title]';

  @override
  String get levelLocked => 'المستوى [n]، مقفل';

  @override
  String get levelDone => 'المستوى [n]، تمّ إصلاحه';

  @override
  String get room => 'الغرفة [n]';

  @override
  String get run => 'تشغيل';

  @override
  String get step => 'خطوة';

  @override
  String get reset => 'إعادة';

  @override
  String get undo => 'تراجع';

  @override
  String get redo => 'إعادة التعديل';

  @override
  String get startOver => 'البدء من جديد';

  @override
  String get hint => 'تلميح';

  @override
  String get showPython => 'عرض بايثون';

  @override
  String get moveUp => 'نقل لأعلى';

  @override
  String get moveDown => 'نقل لأسفل';

  @override
  String get copy => 'نسخ';

  @override
  String get delete => 'حذف';

  @override
  String get dropToDelete => 'أفلت هنا للحذف';

  @override
  String get howMany => 'كم مرة؟';

  @override
  String get conditionTitle => 'ما الشرط؟';

  @override
  String get conditionEmpty => 'أي شرط؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get predictQuestion => 'أين سيقف بولت؟';

  @override
  String get checkAnswer => 'فحص الإجابة';

  @override
  String get predictRight => 'نعم! هنا يقف بولت.';

  @override
  String get predictWrong => 'وقف بولت في مكان آخر. لنشاهد الطريق مرة ثانية.';

  @override
  String get roundOf => 'الجولة [n] من [total]';

  @override
  String get hintOf => 'تلميح [n] من [total]';

  @override
  String get biggerHint => 'تلميح أوضح';

  @override
  String get tryIt => 'لنجرّب';

  @override
  String get skipForNow => 'تخطّي المستوى';

  @override
  String get pythonTitle => 'برنامجك بلغة بايثون';

  @override
  String get backToBlocks => 'العودة إلى الأوامر';

  @override
  String get fixed => 'تمّ الإصلاح!';

  @override
  String tidyCode(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'برنامج مرتّب: [n] أمرًا',
      few: 'برنامج مرتّب: [n] أوامر',
      two: 'برنامج مرتّب: أمران',
    );
    return '$_temp0';
  }

  @override
  String get nextLevel => 'المستوى التالي';

  @override
  String get replay => 'لعب من جديد';

  @override
  String get roomWorks => 'نجح في الغرفة [n]. والآن الغرفة [next].';

  @override
  String get worldDone => 'عادت المحطة للعمل';

  @override
  String get worldDoneBody => 'تعلّمنا ترتيب الخطوات واكتشاف الأخطاء والتكرار واتخاذ القرار. ونخطّط لعوالم جديدة.';

  @override
  String get soundEffects => 'المؤثرات الصوتية';

  @override
  String get music => 'الموسيقى';

  @override
  String get speed => 'سرعة بولت';

  @override
  String get speedSlow => 'بطيئة';

  @override
  String get speedNormal => 'متوسطة';

  @override
  String get speedFast => 'سريعة';

  @override
  String get lessMovement => 'حركة أقل';

  @override
  String get language => 'اللغة';

  @override
  String get languagePhone => 'مثل لغة الجهاز';

  @override
  String get numberStyle => 'شكل الأرقام';

  @override
  String get eraseProgress => 'مسح التقدّم';

  @override
  String get eraseTitle => 'هل نمسح كل التقدّم؟';

  @override
  String get eraseBody => 'ستُقفل كل المستويات من جديد، ولا يمكن التراجع عن ذلك.';

  @override
  String get erase => 'مسح';

  @override
  String get forParents => 'لأولياء الأمور';

  @override
  String get parentsLearnTitle => 'ماذا يتعلّم الأطفال؟';

  @override
  String get parentsLearnBody => 'ترتيب الخطوات، واكتشاف الأخطاء، واستخدام التكرار، واتخاذ القرار بالشرط.';

  @override
  String get parentsPrivacyTitle => 'الخصوصية';

  @override
  String get parentsPrivacyBody =>
      'يعمل روبوفيكس دون إنترنت، وبلا حسابات أو إعلانات أو تتبّع. ويبقى التقدّم على هذا الجهاز.';

  @override
  String get parentsHelpTitle => 'كيف نساعد؟';

  @override
  String get parentsHelpBody => 'نسأل: «ماذا توقّعت أن يفعل بولت؟ وماذا فعل؟»';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get contactUs => 'تواصل معنا';

  @override
  String get licences => 'التراخيص';

  @override
  String get gateTitle => 'سؤال للكبار';

  @override
  String get gateBody => 'سيفتح هذا الرابط صفحة خارج روبوفيكس. للمتابعة، ما الناتج؟';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get gateWrong => 'هذه ليست الإجابة. هذا سؤال جديد.';

  @override
  String get linkFailed => 'تعذّر فتح الرابط. العنوان هو [address].';

  @override
  String get failBumped => 'اصطدم بولت! يوجد حاجز هنا.';

  @override
  String get failNothingToRepair => 'لا شيء يحتاج إلى إصلاح هنا. أين يقف بولت الآن؟';

  @override
  String failRepairsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'محاولة جيدة! بقيت [n] آلة معطّلة.',
      few: 'محاولة جيدة! بقيت [n] آلات معطّلة.',
      two: 'محاولة جيدة! بقيت آلتان معطّلتان.',
      one: 'محاولة جيدة! بقيت آلة واحدة معطّلة.',
    );
    return '$_temp0';
  }

  @override
  String get failNotAtDock => 'كل الآلات تعمل! بقي أن يصل بولت إلى محطة الشحن.';

  @override
  String get failOtherRoom => 'البرنامج نجح في الغرفة [passed]. بقي أن ينجح في الغرفة [n] أيضًا.';

  @override
  String get failTooManySteps => 'بولت يدور بلا توقّف! لنراجع التكرار.';

  @override
  String get failUnknown => 'حدثت مشكلة في هذا الأمر. برنامجك محفوظ.';

  @override
  String get issueEmptyProgram => 'لنضع أمرًا أولًا.';

  @override
  String get issueEmptyCondition => '«إذا» تحتاج إلى شرط.';

  @override
  String get issueNotAllowed => 'لا يمكن استخدام هذا الأمر في هذا المستوى.';

  @override
  String get limitBlocks => 'عدد الأوامر المسموح في هذا المستوى: [n].';

  @override
  String get limitDepth => 'لا يمكن وضع أمر أعمق من ذلك هنا.';

  @override
  String get levelBroken => 'تعذّر فتح هذا المستوى.';

  @override
  String get saveReset => 'تعذّرت قراءة التقدّم المحفوظ، فبدأت اللعبة من جديد.';

  @override
  String get blockMove => 'تقدّم';

  @override
  String get blockTurnLeft => 'استدر يسارًا';

  @override
  String get blockTurnRight => 'استدر يمينًا';

  @override
  String get blockRepair => 'أصلِح';

  @override
  String blockRepeat(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'كرّر [count] مرات', two: 'كرّر [count]');
    return '$_temp0';
  }

  @override
  String chipRepeat(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '[n]', two: 'مرتين');
    return '$_temp0';
  }

  @override
  String get blockIf => 'إذا [condition]';

  @override
  String get blockElse => 'وإلا';

  @override
  String get condOnBroken => 'هنا آلة معطّلة';

  @override
  String get condPathAhead => 'الطريق أمامه سالك';

  @override
  String get condPathLeft => 'الطريق يساره سالك';

  @override
  String get condPathRight => 'الطريق يمينه سالك';

  @override
  String get paletteMove => 'تقدّم';

  @override
  String get paletteTurn => 'استدر';

  @override
  String get paletteRepair => 'أصلِح';

  @override
  String get paletteRepeat => 'كرّر';

  @override
  String get paletteIf => 'إذا';

  @override
  String get paletteIfElse => 'إذا/وإلا';

  @override
  String get a11yBlock => '[label]. الأمر [n] من [total]، المستوى [depth]';

  @override
  String get meanMove => 'تقدّم';

  @override
  String get meanTurnLeft => 'استدر يسارًا';

  @override
  String get meanTurnRight => 'استدر يمينًا';

  @override
  String get meanRepair => 'أصلِح الآلة';

  @override
  String get meanIfOnBroken => 'إذا كانت هنا آلة معطّلة';

  @override
  String get meanIfPathAhead => 'إذا كان الطريق أمامه سالكًا';

  @override
  String get meanIfPathLeft => 'إذا كان الطريق يساره سالكًا';

  @override
  String get meanIfPathRight => 'إذا كان الطريق يمينه سالكًا';

  @override
  String get meanIfEmpty => 'إذا … (ينقصها الشرط)';

  @override
  String get meanElse => 'وإلا';

  @override
  String get meanPass => 'لا شيء هنا بعد';

  @override
  String get changeDirection => 'تغيير الاتجاه';

  @override
  String get a11yBolt => 'بولت في العمود [n]، الصف [row]، وينظر إلى [direction]';

  @override
  String get a11yBroken => 'آلة معطّلة في العمود [n]، الصف [row]';

  @override
  String get a11yFixed => 'آلة تعمل في العمود [n]، الصف [row]';

  @override
  String get a11yDock => 'محطة الشحن في العمود [n]، الصف [row]';

  @override
  String get a11yRoomDone => 'الغرفة [n]، اكتملت';

  @override
  String get a11yRunning => 'يعمل الآن';

  @override
  String get a11yProblem => 'راجع هذا الأمر';

  @override
  String get a11yTidy => 'برنامج مرتّب';

  @override
  String get a11yHintReady => 'تلميح. يوجد تلميح قد يساعد';

  @override
  String get a11yTile => 'العمود [n]، الصف [row]';

  @override
  String get dirNorth => 'الأعلى';

  @override
  String get dirEast => 'اليمين';

  @override
  String get dirSouth => 'الأسفل';

  @override
  String get dirWest => 'اليسار';
}
