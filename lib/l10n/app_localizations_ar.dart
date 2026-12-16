// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Perfumer Lab';

  @override
  String get tabFormulas => 'التركيبات';

  @override
  String get tabMaterials => 'المواد الخام';

  @override
  String get tabReadyOils => 'الزيوت';

  @override
  String get tabAging => 'التعتيق';

  @override
  String get tabUtilities => 'الأدوات';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get create => 'إنشاء';

  @override
  String get done => 'تم';

  @override
  String get ok => 'حسناً';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get remove => 'إزالة';

  @override
  String get apply => 'تطبيق';

  @override
  String get all => 'الكل';

  @override
  String allCount(int count) {
    return 'الكل ($count)';
  }

  @override
  String errorPrefix(String err) {
    return 'خطأ: $err';
  }

  @override
  String get formulasLabTitle => 'مختبر التركيبات';

  @override
  String get noFormulasTitle => 'لا توجد تركيبات بعد';

  @override
  String get noFormulasSubtitle => 'اضغط + لإنشاء أول تركيبة عطرية.';

  @override
  String get createFormula => 'إنشاء تركيبة';

  @override
  String get activeTrials => 'التركيبات';

  @override
  String get formulationsSub => 'تركيبة';

  @override
  String get ifra51st => 'IFRA 51st';

  @override
  String get compliantSub => 'متوافقة';

  @override
  String get readyLabel => 'جاهزة';

  @override
  String get balancedSub => 'متوازنة';

  @override
  String get concentrate => 'مركز';

  @override
  String get edp => 'EdP';

  @override
  String get edt => 'EdT';

  @override
  String get ifraAlert => 'تنبيه IFRA';

  @override
  String get ifra51Pass => 'مطابق لـ IFRA 51';

  @override
  String get pureConcentrate => 'عطر خام مركز';

  @override
  String get eauDeParfum => 'ماء العطر (EdP)';

  @override
  String get eauDeToilette => 'ماء التواليت (EdT)';

  @override
  String get volatilityProfile => 'توازن التطاير';

  @override
  String materialsCount(int count) {
    return '$count مادة';
  }

  @override
  String get inspector => 'فحص';

  @override
  String get compound => 'تحضير';

  @override
  String get newFormula => 'تركيبة جديدة';

  @override
  String get editFormula => 'تعديل التركيبة';

  @override
  String get formulaNameRequired => 'اسم التركيبة مطلوب';

  @override
  String get formulaNameRequiredMsg => 'يرجى إدخال اسم التركيبة العطرية.';

  @override
  String get accordIdentity => 'هوية التركيبة';

  @override
  String get formulaNameLabel => 'اسم التركيبة *';

  @override
  String get versionLabel => 'الإصدار';

  @override
  String get descriptionNotesLabel => 'الوصف والملاحظات';

  @override
  String get concentrationTarget => 'نسبة التركيز المستهدفة';

  @override
  String get customTargetPercent => 'نسبة مخصصة %';

  @override
  String get customSegment => 'مخصص';

  @override
  String get concentrationHelper =>
      'يحدد التركيز نسبة الزيت العطري إلى الكحول أثناء التحضير المعملي.';

  @override
  String get formulaIntegrity => 'توازن التركيبة';

  @override
  String balancedPercent(String percent) {
    return '$percent% متوازن';
  }

  @override
  String get ifraComplianceCheck => 'فحص التوافق مع IFRA';

  @override
  String ifraSafetyAlertTitle(int count) {
    return 'تنبيه سلامة IFRA: $count مادة مقيدة';
  }

  @override
  String ifraSafetyAlertDesc(String category) {
    return 'تتجاوز حد IFRA $category أو تحتوي على مادة محظورة. اضغط للتفاصيل.';
  }

  @override
  String ifraCompliantTitle(String category) {
    return 'متوافق مع IFRA 51st ($category)';
  }

  @override
  String get ifraCompliantDesc =>
      'جميع المواد المقيدة ضمن الحدود الآمنة للبشرة.';

  @override
  String get olfactoryVolatility => 'التطاير العطري';

  @override
  String get partsPer1000 => 'جزء / 1000';

  @override
  String get weight100g => 'الوزن (100 جم)';

  @override
  String get pureActive => 'المادة الفعّالة';

  @override
  String get topNotes => 'الافتتاحية (Top)';

  @override
  String get heartNotes => 'القلب (Heart)';

  @override
  String get baseNotes => 'القاعدة (Base)';

  @override
  String get topNote => 'نوتة افتتاحية';

  @override
  String get heartNote => 'نوتة قلب';

  @override
  String get baseNote => 'نوتة قاعدة';

  @override
  String get topShort => 'افتتاحية';

  @override
  String get heartShort => 'قلب';

  @override
  String get baseShort => 'قاعدة';

  @override
  String get addIngredientBtn => 'مادة';

  @override
  String get scaleAndCompound => 'الوزن والتحضير';

  @override
  String get duplicateAsMod => 'نسخ كتعديل (Mod)';

  @override
  String get deleteFormula => 'حذف التركيبة';

  @override
  String get duplicateModTitle => 'نسخ التركيبة كتعديل جديد';

  @override
  String get duplicateModDesc =>
      'إنشاء نسخة معدّلة للتجربة مع الحفاظ على التركيبة الأصلية.';

  @override
  String get duplicateBtn => 'نسخ';

  @override
  String get deleteFormulaTitle => 'حذف التركيبة؟';

  @override
  String deleteFormulaMsg(String name) {
    return 'هل أنت متأكد من حذف \"$name\" نهائياً؟';
  }

  @override
  String get noIngredientsYet => 'لا توجد مواد مضافة بعد';

  @override
  String get noIngredientsHint => 'اضغط + مادة بالأسفل لبدء التكوين.';

  @override
  String get addIngredientTitle => 'إضافة مادة';

  @override
  String get editIngredientTitle => 'تعديل مادة';

  @override
  String get rawMaterialSection => 'المادة الخام';

  @override
  String get concentrationUnit => 'وحدة التركيز';

  @override
  String get amountPpt => 'الكمية (جزء من ألف) *';

  @override
  String get amountPercent => 'الكمية (%) *';

  @override
  String get specifiedDilution => 'نسبة التخفيف %';

  @override
  String get equivalentConversion => 'التحويل المكافئ:';

  @override
  String get noMaterialsInCatalog =>
      'لا توجد مواد خام مسجلة. أضف المواد في تبويب المواد الخام أولاً.';

  @override
  String compoundingTitle(String name) {
    return 'تحضير: $name';
  }

  @override
  String targetBadge(String grams) {
    return 'الهدف $grams جم';
  }

  @override
  String get cumulative => 'الموزون';

  @override
  String get targetMass => 'المستهدف';

  @override
  String get yieldLabel => 'الإنجاز';

  @override
  String get nextToWeigh => 'التالي للوزن';

  @override
  String get weighBtn => 'وزن';

  @override
  String get allIngredientsWeighed => 'تم وزن جميع المواد وجاهزة للتسجيل';

  @override
  String get finishCompounding => 'إنهاء التحضير وخصم المخزون';

  @override
  String get compoundingComplete => 'اكتمل التحضير';

  @override
  String get ifraSafetyAdvisory => 'إرشاد سلامة IFRA';

  @override
  String get acknowledgeProceed => 'أقر وأتابع';

  @override
  String get rawMaterialsTitle => 'المواد الخام';

  @override
  String get searchRawMaterials => 'ابحث في المواد الخام';

  @override
  String get noRawMaterialsYet => 'لا توجد مواد خام بعد';

  @override
  String get noMatchingMaterials => 'لا توجد نتائج مطابقة';

  @override
  String get tapPlusMaterial => 'اضغط + لتسجيل أول مادة عطرية.';

  @override
  String get tryAdjustingSearch => 'جرّب تعديل البحث أو الفلتر.';

  @override
  String get vessels => 'العبوات';

  @override
  String get inStock => 'متوفرة';

  @override
  String get lowStock => 'مخزون منخفض';

  @override
  String get newMaterial => 'مادة جديدة';

  @override
  String get editMaterial => 'تعديل المادة';

  @override
  String get discardChangesTitle => 'تجاهل التغييرات؟';

  @override
  String get discardChangesMsg => 'لديك تعديلات غير محفوظة. هل تريد تجاهلها؟';

  @override
  String get discardChanges => 'تجاهل';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get materialNameRequired => 'اسم المادة مطلوب';

  @override
  String get materialNameRequiredMsg => 'يرجى إدخال اسم المادة للحفظ.';

  @override
  String get materialNameLabel => 'اسم المادة *';

  @override
  String get casNumberLabel => 'رقم CAS';

  @override
  String get botanicalNameLabel => 'الاسم النباتي';

  @override
  String get iupacNameLabel => 'الاسم الكيميائي (IUPAC)';

  @override
  String get olfactoryPyramidNote => 'موضع الهرم العطري';

  @override
  String get categoriesSection => 'التصنيفات';

  @override
  String get dilutionBenchStock => 'التخفيف والمخزون';

  @override
  String get stockDilution => 'نسبة تخفيف المخزون %';

  @override
  String get defaultSolvent => 'المذيب الافتراضي';

  @override
  String get stockAvailable => 'المخزون المتاح (جم)';

  @override
  String get costPerGram => 'التكلفة لكل جرام (\$)';

  @override
  String get materialProfile => 'ملف المادة';

  @override
  String get densityLabel => 'الكثافة (جم/سم³)';

  @override
  String get odorLifeLabel => 'الثبات على الورق';

  @override
  String get idealMaxIfra => 'الحد الأقصى المثالي % (IFRA)';

  @override
  String get safetyClassification => 'تصنيف السلامة';

  @override
  String get referencesNotes => 'المراجع والملاحظات';

  @override
  String get tgscLink => 'رابط TGSC';

  @override
  String get perfumerNotes => 'ملاحظات العطّار';

  @override
  String get hazardFlammable => 'قابل للاشتعال';

  @override
  String get hazardIrritant => 'مهيّج';

  @override
  String get hazardHealth => 'خطر صحي';

  @override
  String get hazardEnvironmental => 'ضار بالبيئة';

  @override
  String get hazardCorrosive => 'آكّل';

  @override
  String get hazardAcuteToxic => 'سمّية حادة';

  @override
  String get readyOilsTitle => 'الزيوت الجاهزة';

  @override
  String get noReadyOilsYet => 'لا توجد زيوت جاهزة بعد';

  @override
  String get tapPlusReadyOil => 'اضغط + لإضافة زيوت المورّدين الجاهزة.';

  @override
  String get addReadyOil => 'إضافة زيت جاهز';

  @override
  String get diluteAndBottle => 'تخفيف';

  @override
  String get agingTitle => 'التعتيق والدفعات';

  @override
  String get maturation => 'النضج';

  @override
  String get maceration => 'التعتيق';

  @override
  String get noAgingBatches => 'لا توجد دفعات تعتيق نشطة';

  @override
  String get noAgingBatchesMsg =>
      'حضّر تركيبة أو خفّف زيتاً لبدء تتبع التعتيق.';

  @override
  String get maturationOil => 'نضج • زيت مركز';

  @override
  String get macerationPerfume => 'تعتيق • عطر مخفف';

  @override
  String get editBatch => 'تعديل الدفعة';

  @override
  String get logSensoryCheck => 'تسجيل تقييم حسي';

  @override
  String get maturityTargetReached => 'اكتملت مدة التعتيق المستهدفة!';

  @override
  String daysRemaining(int days) {
    return 'متبقي $days يوم';
  }

  @override
  String dayOfTarget(int current, int target) {
    return 'اليوم $current من $target';
  }

  @override
  String get labUtilitiesTitle => 'أدوات المختبر';

  @override
  String get appPreferencesSection => 'تفضيلات التطبيق';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get labCalculatorsSection => 'حاسبات المختبر';

  @override
  String get alcoholGaugingTitle => 'تخفيف ومعايرة الكحول';

  @override
  String get alcoholGaugingSub => 'تخفيف 96° إلى 80° أو 70° مع معامل الانكماش';

  @override
  String get solventDensityTitle => 'كثافة المذيبات والكتلة';

  @override
  String get solventDensitySub => 'تحويل مل إلى جرام عبر كثافة DPG وTEC وIPM';

  @override
  String get ifraLimitsTitle => 'حدود معيار IFRA الـ 51';

  @override
  String get ifraLimitsSub => 'البحث في 263 معياراً و302 مستخلص طبيعي';

  @override
  String get formulasBackupsSection => 'النسخ الاحتياطي والتصدير';

  @override
  String get backupDatabaseTitle => 'نسخ احتياطي (JSON)';

  @override
  String get backupDatabaseSub => 'تصدير التركيبات والمواد وسجلات التعتيق';

  @override
  String get restoreDatabaseTitle => 'استعادة نسخة احتياطية (JSON)';

  @override
  String get restoreDatabaseSub => 'استيراد نسخة محفوظة مسبقاً بصيغة JSON';

  @override
  String get exportCsvTitle => 'تصدير دليل المواد (CSV)';

  @override
  String get exportCsvSub => 'تصدير جدول المخزون للطباعة أو الجداول';

  @override
  String get restoreCompleteTitle => 'اكتملت الاستعادة';

  @override
  String get restoreFailedTitle => 'فشلت الاستعادة';

  @override
  String get ifraLibraryTitle => 'مكتبة IFRA 51st';

  @override
  String get addBtn => 'إضافة';

  @override
  String get updateBtn => 'تحديث';

  @override
  String get invalidQuantityTitle => 'كمية غير صالحة';

  @override
  String get invalidQuantityMsg => 'يرجى إدخال كمية أكبر من 0.';

  @override
  String get removeIngredientBtn => 'إزالة المكوّن';

  @override
  String removeIngredientTitle(String name) {
    return 'إزالة «$name»؟';
  }

  @override
  String get removeIngredientMsg =>
      'سيؤدي هذا إلى إزالة هذه المادة العطرية من هذه التركيبة.';

  @override
  String dilutionShort(String percent) {
    return 'تخفيف $percent%';
  }

  @override
  String ifraViolationShort(String exposure, String max) {
    return 'مخالفة IFRA: $exposure% > الحد $max%';
  }

  @override
  String ifraSafeShort(String cat, String exposure, String max) {
    return 'آمن IFRA ($cat): $exposure% (الحد $max%)';
  }

  @override
  String get ifraSafetyViolations => 'مخالفات سلامة IFRA';

  @override
  String targetWithGrams(String grams) {
    return 'المستهدف: ‎$grams g';
  }

  @override
  String stockWithGrams(String grams) {
    return 'المخزون ‎$grams g';
  }

  @override
  String noteWithDilution(String note, String dilution, String grams) {
    return '$note • $dilution% • المخزون ‎$grams g';
  }

  @override
  String get setTargetBatchSize => 'تحديد حجم الدفعة المستهدف';

  @override
  String get gramsUnit => 'جم';

  @override
  String recordWeightTitle(String name) {
    return 'تسجيل الوزن: $name';
  }

  @override
  String recordWeightMsg(String grams) {
    return 'المستهدف: ‎$grams g\nضع الكأس على الميزان، صفّره، ثم أضف المادة.';
  }

  @override
  String get recordScaleWeightBtn => 'تسجيل وزن الميزان وتحديد كمكتمل';

  @override
  String get incompleteCompoundingTitle => 'تحضير غير مكتمل';

  @override
  String incompleteCompoundingMsg(int count) {
    return 'لم يتم تأكيد وزن $count مكوّن(ات) على الميزان. هل تريد إنهاء التحضير بالعناصر المسجلة فقط وخصمها من المخزون؟';
  }

  @override
  String get returnToScale => 'العودة للميزان';

  @override
  String get finishAnyway => 'إنهاء على أي حال';

  @override
  String get dilutionProperties => 'التخفيف والخصائص';

  @override
  String get dilutionRatio => 'نسبة التخفيف';

  @override
  String get odorIntensity => 'قوة الرائحة';

  @override
  String get odorLifeBlotter => 'ثبات الرائحة على الشريط';

  @override
  String get specificGravity => 'الكثافة النوعية';

  @override
  String get ifraMaxUsage => 'الحد الأقصى IFRA';

  @override
  String get inventoryCosts => 'المخزون والتكلفة';

  @override
  String get currentStock => 'المخزون الحالي';

  @override
  String get inventoryValue => 'قيمة المخزون';

  @override
  String get nomenclature => 'التسمية العلمية';

  @override
  String get perfumerNotesSection => 'ملاحظات العطّار';

  @override
  String get editMaterialInfo => 'تعديل بيانات المادة';

  @override
  String get deleteMaterial => 'حذف المادة';

  @override
  String deleteMaterialTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get deleteMaterialMsg =>
      'سيتم حذف هذه المادة الخام نهائياً من مخزون المختبر ولا يمكن التراجع.';

  @override
  String get ifraProfileSection => 'ملف معيار IFRA الـ 51';

  @override
  String get riskEndpoint => 'نقطة الخطر';

  @override
  String get viewAll18Ifra => 'عرض جميع فئات IFRA الـ 18 والملاحظات';

  @override
  String get naturalExtractNcs => 'مستخلص طبيعي (NCS)';

  @override
  String get regulatedConstituents => 'المكونات المقيدة';

  @override
  String supplierLotLine(String supplier, String lot) {
    return 'المورد: $supplier • التشغيلة: $lot';
  }

  @override
  String get editReadyOil => 'تعديل الزيت العطري';

  @override
  String get oilNameRequired => 'اسم الزيت مطلوب';

  @override
  String get oilNameRequiredMsg => 'يرجى إدخال اسم للزيت العطري.';

  @override
  String deleteReadyOilTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get deleteReadyOilMsg =>
      'سيتم حذف هذا الزيت العطري الجاهز نهائياً من المخزون ولا يمكن التراجع.';

  @override
  String get deleteReadyOilBtn => 'حذف الزيت العطري';

  @override
  String get oilInfoSection => 'معلومات الزيت';

  @override
  String get oilNameLabel => 'اسم الزيت *';

  @override
  String get supplierLabel => 'المورد';

  @override
  String get lotBatchLabel => 'رقم التشغيلة';

  @override
  String get inventoryDosageSection => 'المخزون والجرعة';

  @override
  String get stockGramsLabel => 'المخزون (جم)';

  @override
  String get recDosageLabel => 'النسبة الموصى بها %';

  @override
  String get costGramLabel => 'التكلفة / جم (\$)';

  @override
  String get notesLabel => 'ملاحظات';

  @override
  String get foDilutionRecipe => 'وصفة تخفيف الزيت';

  @override
  String get batchTargets => 'أهداف الدفعة';

  @override
  String get batchNameLabel => 'اسم الدفعة';

  @override
  String get totalFinishedWeight => 'الوزن النهائي الكلي (جم)';

  @override
  String get concentrationPercentLabel => 'التركيز (%)';

  @override
  String get distilledWaterLabel => 'ماء مقطر';

  @override
  String get benchScaleRecipe => 'وصفة الوزن على الميزان';

  @override
  String get fragranceOilFo => 'الزيت العطري (FO)';

  @override
  String get perfumersAlcohol96 => 'كحول العطور 96°';

  @override
  String get distilledWater => 'ماء مقطر';

  @override
  String ofTotalSolution(String percent) {
    return '$percent% من إجمالي المحلول';
  }

  @override
  String get totalBatchWeight => 'إجمالي وزن الدفعة';

  @override
  String get startMaceration30d => 'بدء التعتيق (30 يوم)';

  @override
  String get macerationStartedTitle => 'بدأت دفعة التعتيق';

  @override
  String macerationStartedMsg(String batch) {
    return 'تم إنشاء الدفعة $batch! المؤقت وجدول التقييم نشطان الآن في تبويب التعتيق.';
  }

  @override
  String get greatBtn => 'حسناً';

  @override
  String batchConcLine(String grams, String conc) {
    return 'الدفعة: ‎${grams}g • التركيز: $conc%';
  }

  @override
  String get editAgingBatch => 'تعديل دفعة التعتيق';

  @override
  String get batchDetailsSection => 'تفاصيل الدفعة';

  @override
  String get batchNameReqLabel => 'اسم الدفعة *';

  @override
  String get batchCodeLabel => 'رمز الدفعة';

  @override
  String get agingStageSection => 'مرحلة التعتيق';

  @override
  String get macerationPerfumeStage => 'تعتيق (عطر)';

  @override
  String get maturationOilStage => 'نضج (زيت)';

  @override
  String get parametersSection => 'المعاملات';

  @override
  String get targetDaysLabel => 'الأيام المستهدفة';

  @override
  String get totalBatchGramsLabel => 'إجمالي الدفعة (جم)';

  @override
  String get markBatchCompleted => 'تحديد الدفعة كمكتملة';

  @override
  String get markBatchCompletedTitle => 'تحديد الدفعة كمكتملة؟';

  @override
  String get markBatchCompletedMsg =>
      'سيتم نقل هذه الدفعة إلى سجل التعتيق المكتمل وإنهاء جدول التقييم.';

  @override
  String get completeBatchBtn => 'إكمال الدفعة';

  @override
  String get deleteAgingBatchBtn => 'حذف دفعة التعتيق';

  @override
  String get deleteAgingBatchMsg =>
      'سيتم حذف دفعة التعتيق هذه وجميع سجلات التقييم الحسي نهائياً.';

  @override
  String evaluationDayTitle(int day) {
    return 'التقييم: اليوم $day';
  }

  @override
  String get visualClarity => 'الصفاء البصري';

  @override
  String get crystalClear => 'صافي تماماً';

  @override
  String get slightHaze => 'عكارة خفيفة';

  @override
  String get sediment => 'رواسب';

  @override
  String get solutionColor => 'لون المحلول';

  @override
  String get sensoryMaturityScores => 'درجات النضج الحسي (1–5)';

  @override
  String get alcoholSoftness => 'نعومة الكحول وتلاشيه';

  @override
  String get blendBalanceHarmony => 'توازن المزيج وتناغمه';

  @override
  String get chillFilteredQuestion => 'هل المحلول مفلتر بالتبريد؟';

  @override
  String get perfumerSensoryLog => 'سجل التقييم الحسي للعطّار';

  @override
  String get sensoryLogPlaceholder =>
      'تنعيم الافتتاحية، ثبات القاعدة، أي روائح غير مرغوبة';

  @override
  String get targetCompoundBatch => 'بيانات الدفعة المستهدفة';

  @override
  String get targetFinalVolumeMl => 'الحجم النهائي المستهدف (مل)';

  @override
  String get targetStrengthAbv => 'التركيز المستهدف (% ABV / °)';

  @override
  String get startingSpiritAbv => 'تركيز الكحول الأصلي (مثل 96°)';

  @override
  String get requiredQuantitiesContraction =>
      'الكميات المطلوبة (مع معامل الانكماش)';

  @override
  String get baseSpiritVolume => 'حجم الكحول الأساسي:';

  @override
  String get distilledWaterVolume => 'حجم الماء المقطر:';

  @override
  String get alcoholContractionNote =>
      'ملاحظة: يتضمن حجم الماء تعويض الانكماش الحراري بين الإيثانول والماء عند 20°م.';

  @override
  String get selectSolvent => 'اختر المذيب';

  @override
  String get mlToGrams => 'مل ← جم';

  @override
  String get gramsToMl => 'جم ← مل';

  @override
  String get inputVolumeMl => 'الحجم المدخل (مل)';

  @override
  String get inputMassGrams => 'الكتلة المدخلة (جم)';

  @override
  String calculatedValueDensity(String density) {
    return 'القيمة المحسوبة (الكثافة ‎$density g/cm³)';
  }

  @override
  String get targetWeightScale => 'الوزن المستهدف (الميزان):';

  @override
  String get volumeLabel => 'الحجم:';

  @override
  String standardsCount(int count) {
    return 'المعايير ($count)';
  }

  @override
  String naturalExtractsCount(int count) {
    return 'المستخلصات ($count)';
  }

  @override
  String searchStandardsHint(int count) {
    return 'ابحث في $count معياراً أو CAS أو مرادف';
  }

  @override
  String searchNcsHint(int count) {
    return 'ابحث في $count مستخلصاً أو CAS أو اسم نباتي';
  }

  @override
  String get restrictedFilter => 'مقيد';

  @override
  String get prohibitedFilter => 'محظور';

  @override
  String get specificationFilter => 'مواصفات';

  @override
  String get noMatchingIfraStandards => 'لا توجد معايير IFRA مطابقة';

  @override
  String get noMatchingNaturalExtracts => 'لا توجد مستخلصات طبيعية مطابقة';

  @override
  String get cat4Max => 'حد Cat 4';

  @override
  String get synonymsSection => 'المرادفات';

  @override
  String get officialNotesSpecs => 'الملاحظات والمواصفات الرسمية';

  @override
  String get all18IfraLimits => 'حدود فئات IFRA الـ 18';

  @override
  String ifraRegulatedConstituents(int count) {
    return 'المكونات المقيدة وفق IFRA ($count)';
  }

  @override
  String deadlinesLine(String newDate, String existingDate) {
    return 'المواعيد — جديد: $newDate • حالي: $existingDate';
  }

  @override
  String get detailsBtn => 'التفاصيل';

  @override
  String get agingBatchDetailsTitle => 'تفاصيل الدفعة';

  @override
  String get elapsedTimeLabel => 'الوقت المنصرم';

  @override
  String get remainingTimeLabel => 'الوقت المتبقي';

  @override
  String get alcoholUsedLabel => 'الكحول المستخدم';

  @override
  String get waterPercentLabel => 'نسبة الماء';

  @override
  String get sensoryHistorySection => 'سجل التقييمات الحسية';

  @override
  String get noEvaluationsYet => 'لم يتم تسجيل تقييم حسي بعد.';

  @override
  String daysShortUnit(int days) {
    return '$days يوم';
  }

  @override
  String get odorProfilesSection => 'بروفايلات الرائحة';

  @override
  String get selectOdorProfilesBtn => 'اختيار أو إضافة بروفايلات الرائحة';

  @override
  String get odorSchoolLabel => 'تصنيف البروفايلات';

  @override
  String get addCustomOdorBtn => 'إضافة يدوية';

  @override
  String get addCustomOdorTitle => 'إضافة بروفايل عطري جديد';

  @override
  String get odorProfileNameLabel => 'اسم البروفايل العطري *';

  @override
  String get odorProfileDescLabel => 'الوصف (اختياري)';

  @override
  String get chooseColorLabel => 'اختيار اللون';

  @override
  String get odorTypeLabel => 'نوع البروفايل';

  @override
  String get primaryOdorFamily => 'عائلة أساسية';

  @override
  String get secondarySubProfile => 'ثانوي لعائلة موجودة';

  @override
  String get parentFamilyLabel => 'العائلة الأساسية الأم';

  @override
  String get searchOdorProfilesHint => 'ابحث في العائلات والبروفايلات الثانوية';

  @override
  String get noOdorProfilesSelected => 'لم يتم تحديد بروفايلات رائحة بعد.';

  @override
  String get formulaOdorProfileTitle => 'البروفايل العطري للتركيبة';

  @override
  String get subProfilesHint =>
      'اضغط على أي عائلة لاختيار البروفايلات الثانوية التابعة لها';

  @override
  String get odorManagerTitle => 'تصنيفات الروائح';

  @override
  String get manageOdorsBtn => 'إدارة / استيراد';

  @override
  String get uploadOdorDataTitle => 'رفع بيانات تصنيفات الروائح';

  @override
  String get uploadOdorDataSub =>
      'قم برفع ملفات تصنيفات الروائح بصيغة JSON، أو اختر من القوائم الجاهزة.';

  @override
  String get tapPickJsonFile => 'انقر لاختيار ملف JSON من جهازك';

  @override
  String get orChoosePresetReplace =>
      'أو اختر من القوائم الجاهزة (سيتم استبدال البيانات القديمة)';

  @override
  String get loadPresetBtn => 'تحميل القائمة';

  @override
  String get disclaimerTitle => 'إخلاء مسؤولية';

  @override
  String get disclaimerBody =>
      'تم جمع هذه البيانات الجاهزة يدوياً لأغراض مرجعية وتسهيل العمل، وقد تحتوي على أخطاء غير مقصودة أو تفسيرات مخصصة. أسماء الشركات هي علامات تجارية لأصحابها وتُستخدم للتوضيح فقط.';

  @override
  String get totalCategoriesStat => 'إجمالي التصنيفات';

  @override
  String get totalProfilesStat => 'بروفايلات الرائحة';

  @override
  String get linkedMaterialsStat => 'المواد المرتبطة';

  @override
  String get latestCategoryStat => 'التصنيف الأحدث';

  @override
  String get orderLabel => 'الترتيب';

  @override
  String get usageLabel => 'الاستخدام';

  @override
  String get profilesCountLabel => 'بروفايلات الرائحة';

  @override
  String get emptyOdorWorkspaceTitle => 'لا توجد تصنيفات روائح بعد';

  @override
  String get emptyOdorWorkspaceSub =>
      'أضف تصنيفاتك وبروفايلاتك يدوياً، أو ارفع ملف JSON خاصاً بك، أو حمّل إحدى القوائم الجاهزة.';

  @override
  String get addCategoryBtn => 'إضافة تصنيف';

  @override
  String get importJsonOrPresetBtn => 'رفع JSON / قوائم جاهزة';

  @override
  String get editOdorProfileTitle => 'تعديل البروفايل العطري';

  @override
  String confirmDeleteOdorTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get confirmDeleteOdorMsg =>
      'سيتم حذف هذا التصنيف من قائمة تصنيفاتك النشطة.';

  @override
  String importSuccessMsg(int categories, int profiles) {
    return 'تم تحميل $categories تصنيفاً و$profiles بروفايل رائحة.';
  }

  @override
  String get importInvalidJsonMsg =>
      'تعذر قراءة ملف JSON لتصنيفات الروائح. يرجى التأكد من صحة التنسيق.';

  @override
  String odorCategoriesSummary(int categories, int profiles) {
    return '$categories تصنيفاً • $profiles بروفايل';
  }

  @override
  String get searchOdorsShort => 'ابحث في الروائح...';

  @override
  String get tabCosting => 'التكلفة';

  @override
  String get costingTitle => 'التكلفة والتسعير';

  @override
  String get pricingDefaultsTitle => 'إعدادات التسعير والكثافة';

  @override
  String get inventoryValuationTitle => 'تقييم مخزون المختبر';

  @override
  String get materialsStockValue => 'قيمة المواد الخام';

  @override
  String get readyOilsStockValue => 'قيمة الزيوت الجاهزة';

  @override
  String get totalLabStockValue => 'إجمالي قيمة المخزون';

  @override
  String get currencyLabel => 'العملة';

  @override
  String get alcoholCostPerLiterLabel => 'تكلفة الكحول / لتر';

  @override
  String get alcoholDensityLabel => 'كثافة الكحول (جم/مل)';

  @override
  String get solventCostPerGramLabel => 'تكلفة المذيب / جم';

  @override
  String get oilDensityFallbackLabel => 'كثافة الزيت الافتراضية (جم/مل)';

  @override
  String get packagingDefaultsSection =>
      'تكاليف التعبئة الافتراضية (زجاجة + غطاء + علبة)';

  @override
  String get defaultPricingRuleLabel => 'قاعدة التسعير الافتراضية';

  @override
  String get multiplierModeLabel => 'المضاعف ×';

  @override
  String get marginModeLabel => 'هامش الربح %';

  @override
  String get multiplierValueLabel => 'مضاعف التكلفة (×)';

  @override
  String get marginPercentValueLabel => 'هامش الربح (%)';

  @override
  String get concentrateCostPerGramLabel => 'تكلفة المركز / جم';

  @override
  String get concentrateCostPer100gLabel => 'تكلفة المركز / 100 جم';

  @override
  String unpricedWarningBanner(int count) {
    return '$count مكوّن(ات) بدون سعر';
  }

  @override
  String get alcoholNotPricedNote =>
      'تكلفة الكحول مضبوطة على 0. قم بضبطها في إعدادات التسعير لحساب التكلفة الكاملة.';

  @override
  String get concentrationLabel => 'نسبة التركيز %';

  @override
  String get oilDensityLabel => 'كثافة الزيت (جم/مل)';

  @override
  String get resetAutoLabel => 'تلقائي';

  @override
  String get bottleSizeCol => 'العبوة';

  @override
  String get oilCostCol => 'الزيت';

  @override
  String get alcoholPackagingCol => 'كحول + تعبئة';

  @override
  String get netCostCol => 'التكلفة';

  @override
  String get sellingPriceCol => 'البيع';

  @override
  String get netProfitCol => 'الربح';

  @override
  String get saveCustomPricingBtn => 'حفظ التسعير المخصص';

  @override
  String get resetToLabDefaultsBtn => 'استعادة إعدادات المختبر';

  @override
  String get savePriceSnapshotBtn => 'حفظ لقطة السعر';

  @override
  String snapshotSavedDelta(String price, String delta) {
    return 'المحفوظ: $price ($delta)';
  }

  @override
  String get customOverridesBadge => 'مخصص';

  @override
  String get productionCostLabel => 'تكلفة الإنتاج';

  @override
  String unpricedItemsSuffix(int count) {
    return '(+$count غير مسعّرة)';
  }

  @override
  String costPerGramWithCurrency(String currency) {
    return 'التكلفة لكل جرام ($currency)';
  }

  @override
  String costGramLabelWithCurrency(String currency) {
    return 'التكلفة / جم ($currency)';
  }

  @override
  String bottleMlLabel(int size) {
    return '$size مل';
  }

  @override
  String get packagingCostLabel => 'التعبئة';

  @override
  String get alcoholAndSolventSection => 'الكحول والمذيب';

  @override
  String get pricingRuleSection => 'قاعدة التسعير';

  @override
  String get bottlePricingSection => 'تسعير العبوات (10 / 30 / 50 / 100 مل)';

  @override
  String get searchCostingHint => 'ابحث في التركيبات أو الزيوت الجاهزة';

  @override
  String get noCostingItemsYet => 'لا توجد عطور للتسعير بعد';

  @override
  String itemsCountLabel(int count) {
    return '$count عناصر';
  }

  @override
  String bottleWeightsBreakdown(String oilGrams, String alcoholGrams) {
    return '‎$oilGrams جم زيت • ‎$alcoholGrams جم كحول';
  }

  @override
  String bottleWeightsWithWater(
    String oilGrams,
    String alcoholGrams,
    String waterGrams,
  ) {
    return '‎$oilGrams جم زيت • ‎$alcoholGrams جم كحول • ‎$waterGrams جم ماء';
  }

  @override
  String hiddenCasReference(String count) {
    return 'مرجع CAS المخفي ($count)';
  }

  @override
  String get typeCasAutoFillHint =>
      'أدخل رقم CAS لملء الحد الأقصى والسلامة تلقائياً';

  @override
  String noEntryFoundForCas(String cas) {
    return 'لم يُعثر على سجل لـ $cas';
  }

  @override
  String get ifraGuideMaxMatchTitle => 'مطابقة IFRA الـ 51 والحد الاسترشادي';

  @override
  String get typeNameOrCasHint =>
      'أدخل الاسم أو CAS للمطابقة مع قاعدة IFRA والمواد';

  @override
  String get applyLabel => 'تطبيق';

  @override
  String get catNatural => 'طبيعي';

  @override
  String get catSynthetic => 'تخليقي';

  @override
  String get catEssentialOil => 'زيت عطري';

  @override
  String get catAbsolute => 'أبسولوت';

  @override
  String get catIsolate => 'معزول (Isolate)';

  @override
  String get catMix => 'خليط';

  @override
  String get catSolvent => 'مذيب';

  @override
  String get ghsFlammable => 'قابل للاشتعال';

  @override
  String get ghsIrritant => 'مهيّج';

  @override
  String get ghsToxic => 'سام';

  @override
  String get ghsCorrosive => 'آكل';

  @override
  String get ghsEnvironmental => 'خطر بيئي';

  @override
  String get ghsHealthHazard => 'خطر صحي';

  @override
  String get ghsOxidizer => 'مؤكسد';

  @override
  String get ghsExplosive => 'متفجر';

  @override
  String get ghsCompressedGas => 'غاز مضغوط';

  @override
  String get gramUnitShort => 'جم';

  @override
  String get exportFormulaPdf => 'تصدير / طباعة PDF';

  @override
  String get ifraCat1Desc => 'فئة 1 · الشفاه والفم';

  @override
  String get ifraCat2Desc => 'فئة 2 · مزيلات العرق';

  @override
  String get ifraCat3Desc => 'فئة 3 · الوجه / البشرة المحلوقة';

  @override
  String get ifraCat4Desc => 'فئة 4 · العطور الفاخرة';

  @override
  String get ifraCat5ADesc => 'فئة 5A · لوشن الجسم';

  @override
  String get ifraCat9Desc => 'فئة 9 · الصابون / يُشطف';

  @override
  String get ifraCat10ADesc => 'فئة 10A · الفواحات / المنزل';

  @override
  String get ifraCat12Desc => 'فئة 12 · الشموع / معطرات الجو';

  @override
  String get ifra51stProhibited => 'محظور حسب IFRA 51';

  @override
  String get bottleQrLabel => 'ملصق QR للزجاجة';

  @override
  String get compareFormulas => 'مقارنة التركيبات';

  @override
  String get normalizeTo1000Ppt => 'تطبيع إلى 1,000 ppt';

  @override
  String get smartPasteIngredients => 'لصق ذكي للمكونات';

  @override
  String get saveAsReusableAccord => 'حفظ كـ Accord قابل لإعادة الاستخدام';

  @override
  String get insertSavedAccord => 'إدراج Accord محفوظ';

  @override
  String get blotterLongevityTimer => 'مؤقت ثبات شريط الاختبار';

  @override
  String accordPartsTitle(String name, String count) {
    return '$name ($count أجزاء)';
  }

  @override
  String get explodeAccordIntoMaterials => 'تفكيك الـ Accord إلى مواد خام';

  @override
  String get editAccordQuantity => 'تعديل كمية الـ Accord';

  @override
  String accordSuffix(String name) {
    return 'أكورد $name';
  }

  @override
  String get formulaNamePlaceholder => 'اسم التركيبة';

  @override
  String get versionModTagPlaceholder => 'الإصدار / وسم التعديل';

  @override
  String get stabilitySchiffTitle => 'خطر قاعدة شيف واسمرار اللون';

  @override
  String get stabilitySchiffDetail =>
      'اجتماع الفانيلين/الألدهيدات مع ميثيل أنثرانيلات أو الإندول قد يسبب تغميقاً ملحوظاً أثناء التعتيق.';

  @override
  String get stabilityVanillinTitle => 'تغير لوني بسبب ارتفاع الفانيلين';

  @override
  String get stabilityVanillinDetail =>
      'تجاوز 8% من الفانيلين الصافي قد يحوّل اللون للعنبري أو البني في الضوء؛ يُحفظ في زجاج داكن.';

  @override
  String get stabilityAldehydeTitle => 'تنبيه أكسدة الألدهيدات';

  @override
  String get stabilityAldehydeDetail =>
      'نسبة ألدهيدات/سيترال مرتفعة دون BHT أو توكوفيرول؛ يُفضّل الحفظ مبرداً وبعيداً عن الأكسجين.';

  @override
  String get stabilityCloudinessTitle => 'احتمال تعكّر عند التركيز المنخفض';

  @override
  String get stabilityCloudinessDetail =>
      'نسبة حمضيات/تربينات (>25%) مع تركيز <12% قد تتعكّر عند إضافة الماء؛ قم بالترشيح البارد قبل التعبئة.';

  @override
  String benchIfraWarningContent(String violations, String conc) {
    return 'تحتوي التركيبة على $violations مكوّن(ات) مقيدة تتجاوز الحدود الآمنة عند تركيز $conc%.\n\nتابع فقط إذا كان التحضير للتقييم الفني أو شرائط الاختبار.';
  }

  @override
  String get batchMassColon => 'وزن الدفعة:';

  @override
  String requiredMaterialsCount(String count) {
    return 'المواد المطلوبة ($count)';
  }

  @override
  String lowStockCount(String count) {
    return '$count مخزون منخفض';
  }

  @override
  String dilutionStockLine(String dilution, String stock) {
    return '‎$dilution% · المخزون ‎$stock g';
  }

  @override
  String startCompoundingMass(String grams) {
    return 'بدء التحضير (‎${grams}g)';
  }

  @override
  String get stepLabel => 'الخطوة';

  @override
  String noteStepTag(String note, String index) {
    return '$note · #$index';
  }

  @override
  String get prepListBtn => 'قائمة التجهيز';

  @override
  String dilutionStockDetail(String dilution, String stock) {
    return 'تخفيف ‎$dilution% · المخزون: ‎$stock g';
  }

  @override
  String targetVolumeDensity(String density) {
    return 'الحجم المستهدف (d=$density)';
  }

  @override
  String get targetWeightHeader => 'الوزن المستهدف';

  @override
  String get switchToGrams => 'التبديل إلى جم';

  @override
  String get tapForMl => 'اضغط للمل';

  @override
  String get doneNextMaterial => 'تم · المادة التالية';

  @override
  String get previousStepBtn => '← السابق';

  @override
  String get skipStepBtn => 'تخطي →';

  @override
  String batchWithNumber(String batch) {
    return 'تشغيلة $batch';
  }

  @override
  String get yieldWeighedLabel => 'الوزن الفعلي';

  @override
  String get agingStageLabel => 'مرحلة التعتيق';

  @override
  String get maturation14dValue => 'تعتيق (14 يوم)';

  @override
  String get inventoryLabel => 'المخزون';

  @override
  String deductedCountValue(String count) {
    return 'تم خصم $count';
  }

  @override
  String get stockDeductionSummary => 'ملخص خصم المخزون';

  @override
  String deductedGramsLine(String grams) {
    return 'المخصوم: ‎$grams g';
  }

  @override
  String gramsLeftShort(String grams) {
    return 'متبقي ‎$grams g';
  }

  @override
  String get depletedDeficit => 'نفاد / عجز بالمخزون';

  @override
  String get lowStockAlert => 'تنبيه انخفاض المخزون';

  @override
  String get exportLabBatchSheetBtn =>
      'تصدير ورقة تشغيلة المختبر (طباعة / مشاركة)';

  @override
  String get calcMacerationBtn => 'حساب الكحول والماء للتعتيق (بالجرام)';

  @override
  String get dilutionMakerTitle => 'صانع التخفيفات';

  @override
  String get dilutionMakerSub => 'تجهيز تخفيفات 10% / 1% وخصم المخزون';

  @override
  String get macerationDilutionTitle => 'تخفيف التعتيق (بالجرام)';

  @override
  String get macerationDilutionSub =>
      'حساب جرامات الكحول والماء بدقة (وزن/وزن%)';

  @override
  String get blotterTimerTitle => 'مؤقت ثبات شرائط الاختبار';

  @override
  String get blotterTimerSub =>
      'تتبع تطور القمة والقلب والقاعدة والثبات الأخير';

  @override
  String get savedAccordsLibraryTitle => 'مكتبة الـ Accords المحفوظة';

  @override
  String get savedAccordsLibrarySub =>
      'إدارة الأكوردات القابلة لإعادة الاستخدام';

  @override
  String get exportExcelTitle => 'تصدير إكسل (.xlsx)';

  @override
  String get exportExcelSub => 'ملف جرد المواد الخام والتكاليف';

  @override
  String get exportZipBackupTitle => 'تصدير نسخة احتياطية ZIP';

  @override
  String get exportZipBackupSub => 'أرشيف مضغوط لكامل قاعدة البيانات (.zip)';

  @override
  String get lowStockShoppingListTitle => 'قائمة شراء النواقص';

  @override
  String get lowStockShoppingListSub =>
      'عرض ومشاركة المواد الأقل من الحد الأدنى';

  @override
  String get biometricAppLockTitle => 'قفل التطبيق بالبصمة';

  @override
  String get biometricsUnavailableTitle => 'المصادقة الحيوية غير متاحة';

  @override
  String get biometricsUnavailableMsg =>
      'لا يوجد مستشعر بصمة أو رمز قفل مُعدّ على هذا الجهاز.';

  @override
  String get enableBiometricLockReason => 'تفعيل قفل التطبيق بالبصمة';

  @override
  String get noRawMaterialsAvailable => 'لا توجد مواد خام متاحة.';

  @override
  String sourceMaterialWithDilution(String dilution) {
    return 'المادة المصدر (‎$dilution%)';
  }

  @override
  String stockColonGrams(String grams) {
    return 'المخزون: ‎$grams g';
  }

  @override
  String get targetConcentrationPercentLabel => 'نسبة التركيز المستهدفة %';

  @override
  String get totalDilutionBatchWeightG => 'إجمالي وزن دفعة التخفيف (جم)';

  @override
  String get carrierSolventLabel => 'المذيب / الحامل';

  @override
  String get weighOnScaleHeader => 'للوزن على الميزان';

  @override
  String get dilutionSavedTitle => 'تم حفظ التخفيف';

  @override
  String dilutionSavedMsg(
    String used,
    String name,
    String solventGrams,
    String solvent,
    String batch,
  ) {
    return 'تم استخدام $used جم من $name + $solventGrams جم من $solvent.\nتمت إضافة $batch جم إلى مخزون التخفيف.';
  }

  @override
  String get mixDilutionUpdateStockBtn => 'مزج التخفيف وتحديث المخزون';

  @override
  String get actualConcentrateOnScale =>
      'الوزن الفعلي للزيت العطري على الميزان (جم)';

  @override
  String get targetStrengthWw => 'التركيز المستهدف % (وزن/وزن)';

  @override
  String get distilledWaterWw => 'نسبة الماء المقطر % (وزن/وزن)';

  @override
  String get addOnScaleGramsHeader => 'الإضافات على الميزان (جرام)';

  @override
  String get totalFinishedBatch => 'إجمالي الدفعة النهائية';

  @override
  String get blotterTopNotesStage => 'نوتات القمة (0–15 دقيقة)';

  @override
  String get blotterHeartNotesStage => 'نوتات القلب (15 د – 4 س)';

  @override
  String get blotterBaseNotesStage => 'نوتات القاعدة (4 س – 12 س)';

  @override
  String get blotterDeepDrydownStage => 'الأثر العميق (12+ ساعة)';

  @override
  String blotterWithName(String name) {
    return 'اختبار: $name';
  }

  @override
  String get pauseLabel => 'إيقاف مؤقت';

  @override
  String get startStripLabel => 'بدء الاختبار';

  @override
  String get resetLabel => 'إعادة ضبط';

  @override
  String get remind30mBtn => 'تذكير بعد 30 د';

  @override
  String get remind4hBtn => 'تذكير بعد 4 س';

  @override
  String blotterHeartCheck30m(String name) {
    return 'فحص قلب $name (30 د)';
  }

  @override
  String blotterBaseCheck4h(String name) {
    return 'فحص قاعدة $name (4 س)';
  }

  @override
  String get blotterLogPlaceholder => 'سجّل الفوحان والثبات والطابع العطري...';

  @override
  String get logBtn => 'تسجيل';

  @override
  String get blotterGenericName => 'شريط اختبار';

  @override
  String get savedAccordsTitle => 'الأكوردات المحفوظة';

  @override
  String get noSavedAccordsMsg =>
      'لا توجد أكوردات محفوظة بعد.\nافتح أي تركيبة ← \"...\" ← \"حفظ كـ Accord قابل لإعادة الاستخدام\".';

  @override
  String accordMatsPpt(String count, String ppt) {
    return '$count مواد · $ppt ppt';
  }

  @override
  String get insertAccordBtn => 'إدراج الـ Accord';

  @override
  String get insertAndExplodeBtn => 'إدراج وتفكيك';

  @override
  String get targetPptInFormulaTitle => 'النسبة المستهدفة في التركيبة (ppt)';

  @override
  String get insertBtn => 'إدراج';

  @override
  String get smartFormulaPasteTitle => 'لصق التركيبة الذكي';

  @override
  String get smartPasteInstructions =>
      'الصق الأسطر هكذا: \"Bergamot 120\" أو \"Ambroxan 10%: 45\"';

  @override
  String get parsedMatchesEmpty => 'ستظهر النتائج المطابقة هنا';

  @override
  String unmatchedMaterialName(String name) {
    return 'غير مطابق: $name';
  }

  @override
  String smartPasteInputMeta(String name, String dilution) {
    return 'الإدخال: \"$name\" · ‎$dilution%';
  }

  @override
  String addMatchedIngredientsBtn(String count) {
    return 'إضافة $count مكوّن(ات) مطابقة';
  }

  @override
  String get needTwoFormulasToCompare => 'أنشئ تركيبتين على الأقل للمقارنة.';

  @override
  String get compareBaseBadge => 'الأساس';

  @override
  String get compareWithDropdown => 'مقارنة مع ▾';

  @override
  String get topLabel => 'قمة';

  @override
  String get heartLabel => 'قلب';

  @override
  String get baseLabel => 'قاعدة';

  @override
  String get ingredientPptDiffHeader => 'فارق نسب المكونات (PPT)';

  @override
  String get noCasLabel => 'بدون CAS';

  @override
  String lowStockShareHeader(String threshold) {
    return 'Perfumer Lab — نواقص المخزون (≤ $threshold جم)';
  }

  @override
  String get rawMaterialsRestockSubject => 'قائمة إعادة تعبئة المواد الخام';

  @override
  String thresholdLeGrams(String grams) {
    return '≤ ‎$grams g';
  }

  @override
  String allMaterialsAboveThreshold(String grams) {
    return 'جميع المواد تتجاوز ‎$grams g.';
  }

  @override
  String casWithNumber(String cas) {
    return 'CAS ‎$cas';
  }

  @override
  String get printShareLabelPdfBtn => 'طباعة / مشاركة ملصق PDF';

  @override
  String get scanBottleBatchQrTitle => 'مسح QR الزجاجة / التشغيلة';

  @override
  String get pointCameraQrHint => 'وجّه الكاميرا نحو ملصق QR أو باركود المادة';

  @override
  String bluetoothUnavailableError(String error) {
    return 'البلوتوث غير متاح: $error';
  }

  @override
  String connectingToDevice(String device) {
    return 'جارٍ الاتصال بـ $device...';
  }

  @override
  String connectedPlaceWeight(String device) {
    return 'تم الاتصال بـ $device. ضع الوزن على الميزان.';
  }

  @override
  String connectionFailedError(String error) {
    return 'فشل الاتصال: $error';
  }

  @override
  String get bleLabScaleTitle => 'ميزان المختبر البلوتوث (BLE)';

  @override
  String get stopBtn => 'إيقاف';

  @override
  String get scanBtn => 'بحث';

  @override
  String get waitingForReading => 'بانتظار القراءة...';

  @override
  String get useWeightBtn => 'اعتماد الوزن';

  @override
  String get scanningForBleScales => 'جارٍ البحث عن موازين BLE...';

  @override
  String get noBleDevicesFound => 'لم يُعثر على أجهزة BLE.';

  @override
  String get unnamedBleDevice => 'جهاز BLE بدون اسم';

  @override
  String get attachBlotterPhotoBtn => 'إرفاق صورة شريط الاختبار';

  @override
  String get colorPlaceholderHint => 'أصفر قشي باهت، عنبري، شفاف';

  @override
  String intensityWithScore(String score) {
    return 'الشدة: $score / 5';
  }

  @override
  String approxMlLine(String ml) {
    return '≈ ‎$ml ml';
  }

  @override
  String get wifiBridgeTitle => 'جسر المختبر عبر Wi-Fi';

  @override
  String get wifiBridgeSub =>
      'مزامنة ثنائية الاتجاه كاملة عبر متصفح الحاسوب على شبكة Wi-Fi المحلية';

  @override
  String get wifiBridgeStartBtn => 'تشغيل جسر Wi-Fi';

  @override
  String get wifiBridgeStopBtn => 'إيقاف الجسر';

  @override
  String get wifiBridgePinLabel => 'رمز الاقتران';

  @override
  String get wifiBridgeUrlLabel => 'العنوان المحلي';

  @override
  String wifiBridgeClientsConnected(int count) {
    return '$count متصل';
  }

  @override
  String get wifiBridgeOfflineNote =>
      'شبكة Wi-Fi محلية 100% — بدون إنترنت أو خادم سحابي.';

  @override
  String get wifiBridgeCopyUrlBtn => 'نسخ الرابط';

  @override
  String get wifiBridgeUrlCopied => 'تم نسخ الرابط';

  @override
  String get scanFormulaPhotoBtn => 'مسح صورة تركيبة';

  @override
  String get scanMaterialLabelBtn => 'مسح ملصق المادة';

  @override
  String get ocrChooseSourceTitle => 'مسح ضوئي محلي (بدون إنترنت)';

  @override
  String get ocrCameraOption => 'التقاط صورة';

  @override
  String get ocrGalleryOption => 'اختيار من المعرض';

  @override
  String get ocrNoTextFound => 'لم يتم العثور على نص مقروء في الصورة.';

  @override
  String get pyramidTabLabel => 'الهرم';

  @override
  String get tabMore => 'المزيد';

  @override
  String get materialIdentity => 'هوية المادة';
}
