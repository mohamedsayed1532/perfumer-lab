// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Perfumer Lab';

  @override
  String get tabFormulas => 'Formulas';

  @override
  String get tabMaterials => 'Materials';

  @override
  String get tabReadyOils => 'Ready Oils';

  @override
  String get tabAging => 'Aging';

  @override
  String get tabUtilities => 'Utilities';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String get done => 'Done';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get apply => 'Apply';

  @override
  String get all => 'All';

  @override
  String allCount(int count) {
    return 'All ($count)';
  }

  @override
  String errorPrefix(String err) {
    return 'Error: $err';
  }

  @override
  String get formulasLabTitle => 'Formulas Lab';

  @override
  String get noFormulasTitle => 'No Formulas Created Yet';

  @override
  String get noFormulasSubtitle =>
      'Tap + to create your first fragrance formula.';

  @override
  String get createFormula => 'Create Formula';

  @override
  String get activeTrials => 'Active Trials';

  @override
  String get formulationsSub => 'formulations';

  @override
  String get ifra51st => 'IFRA 51st';

  @override
  String get compliantSub => 'compliant';

  @override
  String get readyLabel => 'Ready';

  @override
  String get balancedSub => 'balanced';

  @override
  String get concentrate => 'Concentrate';

  @override
  String get edp => 'EdP';

  @override
  String get edt => 'EdT';

  @override
  String get ifraAlert => 'IFRA Alert';

  @override
  String get ifra51Pass => 'IFRA 51 Pass';

  @override
  String get pureConcentrate => 'Pure Concentrate';

  @override
  String get eauDeParfum => 'Eau de Parfum';

  @override
  String get eauDeToilette => 'Eau de Toilette';

  @override
  String get volatilityProfile => 'Volatility profile';

  @override
  String materialsCount(int count) {
    return '$count materials';
  }

  @override
  String get inspector => 'Inspector';

  @override
  String get compound => 'Compound';

  @override
  String get newFormula => 'New Formula';

  @override
  String get editFormula => 'Edit Formula';

  @override
  String get formulaNameRequired => 'Formula Name Required';

  @override
  String get formulaNameRequiredMsg =>
      'Please enter a name for your fragrance formula.';

  @override
  String get accordIdentity => 'Accord identity';

  @override
  String get formulaNameLabel => 'Formula Name *';

  @override
  String get versionLabel => 'Version';

  @override
  String get descriptionNotesLabel => 'Description / Notes';

  @override
  String get concentrationTarget => 'Concentration target';

  @override
  String get customTargetPercent => 'Custom Target %';

  @override
  String get customSegment => 'Custom';

  @override
  String get concentrationHelper =>
      'Concentration determines the oil concentrate to alcohol dilution ratio during bench compounding.';

  @override
  String get formulaIntegrity => 'Formula integrity';

  @override
  String balancedPercent(String percent) {
    return '$percent% Balanced';
  }

  @override
  String get ifraComplianceCheck => 'IFRA Compliance Check';

  @override
  String ifraSafetyAlertTitle(int count) {
    return 'IFRA Safety Alert: $count Restricted Material';
  }

  @override
  String ifraSafetyAlertDesc(String category) {
    return 'Exceeds IFRA $category limit or uses a prohibited material. Tap for details.';
  }

  @override
  String ifraCompliantTitle(String category) {
    return 'IFRA 51st Compliant ($category)';
  }

  @override
  String get ifraCompliantDesc =>
      'All restricted materials within safe skin limits.';

  @override
  String get olfactoryVolatility => 'Olfactory volatility';

  @override
  String get partsPer1000 => 'Parts / 1000';

  @override
  String get weight100g => 'Weight (100g)';

  @override
  String get pureActive => 'Pure Active';

  @override
  String get topNotes => 'Top notes';

  @override
  String get heartNotes => 'Heart notes';

  @override
  String get baseNotes => 'Base notes';

  @override
  String get topNote => 'Top Note';

  @override
  String get heartNote => 'Heart Note';

  @override
  String get baseNote => 'Base Note';

  @override
  String get topShort => 'Top';

  @override
  String get heartShort => 'Heart';

  @override
  String get baseShort => 'Base';

  @override
  String get addIngredientBtn => 'Ingredient';

  @override
  String get scaleAndCompound => 'Scale & Compound';

  @override
  String get duplicateAsMod => 'Duplicate as Mod';

  @override
  String get deleteFormula => 'Delete Formula';

  @override
  String get duplicateModTitle => 'Duplicate Formula as Mod';

  @override
  String get duplicateModDesc =>
      'Branch this formula to test a new iteration while preserving the original.';

  @override
  String get duplicateBtn => 'Duplicate';

  @override
  String get deleteFormulaTitle => 'Delete Formula?';

  @override
  String deleteFormulaMsg(String name) {
    return 'Are you sure you want to permanently delete \"$name\"?';
  }

  @override
  String get noIngredientsYet => 'No ingredients yet';

  @override
  String get noIngredientsHint => 'Tap + Ingredient below to start composing.';

  @override
  String get addIngredientTitle => 'Add Ingredient';

  @override
  String get editIngredientTitle => 'Edit Ingredient';

  @override
  String get rawMaterialSection => 'RAW MATERIAL';

  @override
  String get concentrationUnit => 'CONCENTRATION UNIT';

  @override
  String get amountPpt => 'Amount (ppt) *';

  @override
  String get amountPercent => 'Amount (%) *';

  @override
  String get specifiedDilution => 'Specified Dilution %';

  @override
  String get equivalentConversion => 'Equivalent Conversion:';

  @override
  String get noMaterialsInCatalog =>
      'No raw materials in catalog. Please catalog aroma chemicals in Materials tab first.';

  @override
  String compoundingTitle(String name) {
    return 'Compounding: $name';
  }

  @override
  String targetBadge(String grams) {
    return '${grams}g Target';
  }

  @override
  String get cumulative => 'Cumulative';

  @override
  String get targetMass => 'Target mass';

  @override
  String get yieldLabel => 'Yield';

  @override
  String get nextToWeigh => 'Next to weigh';

  @override
  String get weighBtn => 'Weigh';

  @override
  String get allIngredientsWeighed =>
      'All ingredients weighed and ready to log';

  @override
  String get finishCompounding => 'Finish Compounding & Deduct Stock';

  @override
  String get compoundingComplete => 'Compounding Complete';

  @override
  String get ifraSafetyAdvisory => 'IFRA Safety Advisory';

  @override
  String get acknowledgeProceed => 'Acknowledge & Proceed';

  @override
  String get rawMaterialsTitle => 'Raw Materials';

  @override
  String get searchRawMaterials => 'Search raw materials';

  @override
  String get noRawMaterialsYet => 'No Raw Materials Yet';

  @override
  String get noMatchingMaterials => 'No Matching Materials';

  @override
  String get tapPlusMaterial => 'Tap + to catalog your first aroma chemical.';

  @override
  String get tryAdjustingSearch => 'Try adjusting your search or filter.';

  @override
  String get vessels => 'Vessels';

  @override
  String get inStock => 'In stock';

  @override
  String get lowStock => 'Low stock';

  @override
  String get newMaterial => 'New Material';

  @override
  String get editMaterial => 'Edit Material';

  @override
  String get discardChangesTitle => 'Discard Changes?';

  @override
  String get discardChangesMsg =>
      'You have unsaved changes in this material form. Are you sure you want to discard them?';

  @override
  String get discardChanges => 'Discard Changes';

  @override
  String get keepEditing => 'Keep Editing';

  @override
  String get materialNameRequired => 'Material Name Required';

  @override
  String get materialNameRequiredMsg => 'Please enter a material name to save.';

  @override
  String get materialNameLabel => 'Material Name *';

  @override
  String get casNumberLabel => 'CAS Number';

  @override
  String get botanicalNameLabel => 'Botanical Name';

  @override
  String get iupacNameLabel => 'IUPAC Name';

  @override
  String get olfactoryPyramidNote => 'OLFACTORY PYRAMID NOTE';

  @override
  String get categoriesSection => 'CATEGORIES';

  @override
  String get dilutionBenchStock => 'DILUTION & BENCH STOCK';

  @override
  String get stockDilution => 'Stock Dilution %';

  @override
  String get defaultSolvent => 'Default Solvent';

  @override
  String get stockAvailable => 'Stock Available (g)';

  @override
  String get costPerGram => 'Cost per Gram (\$)';

  @override
  String get materialProfile => 'MATERIAL PROFILE';

  @override
  String get densityLabel => 'Density (g/cm³)';

  @override
  String get odorLifeLabel => 'Odor Life (Blotter)';

  @override
  String get idealMaxIfra => 'Ideal Max % (IFRA)';

  @override
  String get safetyClassification => 'SAFETY CLASSIFICATION';

  @override
  String get referencesNotes => 'REFERENCES & NOTES';

  @override
  String get tgscLink => 'TGSC Link';

  @override
  String get perfumerNotes => 'Perfumer Notes';

  @override
  String get hazardFlammable => 'Flammable';

  @override
  String get hazardIrritant => 'Irritant';

  @override
  String get hazardHealth => 'Health Hazard';

  @override
  String get hazardEnvironmental => 'Environmental';

  @override
  String get hazardCorrosive => 'Corrosive';

  @override
  String get hazardAcuteToxic => 'Acute Toxic';

  @override
  String get readyOilsTitle => 'Ready Fragrance Oils';

  @override
  String get noReadyOilsYet => 'No Fragrance Oils Yet';

  @override
  String get tapPlusReadyOil => 'Tap + to add your supplier fragrance oils.';

  @override
  String get addReadyOil => 'Add Fragrance Oil';

  @override
  String get diluteAndBottle => 'Dilute';

  @override
  String get agingTitle => 'Aging & Batches';

  @override
  String get maturation => 'Maturation';

  @override
  String get maceration => 'Maceration';

  @override
  String get noAgingBatches => 'No Active Aging Batches';

  @override
  String get noAgingBatchesMsg =>
      'Compound a formula or dilute an FO to start tracking aging.';

  @override
  String get maturationOil => 'Maturation • Oil';

  @override
  String get macerationPerfume => 'Maceration • Perfume';

  @override
  String get editBatch => 'Edit Batch';

  @override
  String get logSensoryCheck => 'Log Sensory Check';

  @override
  String get maturityTargetReached => 'Maturity Target Reached!';

  @override
  String daysRemaining(int days) {
    return '$days days remaining';
  }

  @override
  String dayOfTarget(int current, int target) {
    return 'Day $current of $target';
  }

  @override
  String get labUtilitiesTitle => 'Lab Utilities';

  @override
  String get appPreferencesSection => 'App preferences';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageTitle => 'Language';

  @override
  String get labCalculatorsSection => 'Lab calculators';

  @override
  String get alcoholGaugingTitle => 'Alcohol Gauging & Proof';

  @override
  String get alcoholGaugingSub =>
      'Dilute 96° to 80° or 70° with contraction factor';

  @override
  String get solventDensityTitle => 'Solvent Density & Mass';

  @override
  String get solventDensitySub =>
      'Convert ml to grams via DPG, TEC, IPM density';

  @override
  String get ifraLimitsTitle => 'IFRA 51st Amendment Limits';

  @override
  String get ifraLimitsSub => 'Search all 263 standards & 302 natural extracts';

  @override
  String get formulasBackupsSection => 'Formulas & backups';

  @override
  String get backupDatabaseTitle => 'Backup Database (JSON)';

  @override
  String get backupDatabaseSub => 'Export formulas, raw materials & aging logs';

  @override
  String get restoreDatabaseTitle => 'Restore Database (JSON)';

  @override
  String get restoreDatabaseSub =>
      'Import a previously exported JSON lab backup';

  @override
  String get exportCsvTitle => 'Export Materials Catalog (CSV)';

  @override
  String get exportCsvSub =>
      'Download spreadsheet for physical inventory binder';

  @override
  String get restoreCompleteTitle => 'Restore Complete';

  @override
  String get restoreFailedTitle => 'Restore Failed';

  @override
  String get ifraLibraryTitle => 'IFRA 51st Library';

  @override
  String get addBtn => 'Add';

  @override
  String get updateBtn => 'Update';

  @override
  String get invalidQuantityTitle => 'Invalid Quantity';

  @override
  String get invalidQuantityMsg => 'Please enter an amount greater than 0.';

  @override
  String get removeIngredientBtn => 'Remove Ingredient';

  @override
  String removeIngredientTitle(String name) {
    return 'Remove \"$name\"?';
  }

  @override
  String get removeIngredientMsg =>
      'This will remove this aroma chemical ingredient from this formula.';

  @override
  String dilutionShort(String percent) {
    return '$percent% dilution';
  }

  @override
  String ifraViolationShort(String exposure, String max) {
    return 'IFRA Violation: $exposure% > Max $max%';
  }

  @override
  String ifraSafeShort(String cat, String exposure, String max) {
    return 'IFRA Safe ($cat): $exposure% (Max $max%)';
  }

  @override
  String get ifraSafetyViolations => 'IFRA Safety Violations';

  @override
  String targetWithGrams(String grams) {
    return 'Target: $grams g';
  }

  @override
  String stockWithGrams(String grams) {
    return 'Stock $grams g';
  }

  @override
  String noteWithDilution(String note, String dilution, String grams) {
    return '$note • $dilution% • Stock $grams g';
  }

  @override
  String get setTargetBatchSize => 'Set Target Batch Size';

  @override
  String get gramsUnit => 'grams';

  @override
  String recordWeightTitle(String name) {
    return 'Record Weight: $name';
  }

  @override
  String recordWeightMsg(String grams) {
    return 'Target: $grams g\nPlace beaker on scale, tare, and dispense material.';
  }

  @override
  String get recordScaleWeightBtn => 'Record Scale Weight & Mark Done';

  @override
  String get incompleteCompoundingTitle => 'Incomplete Compounding';

  @override
  String incompleteCompoundingMsg(int count) {
    return '$count ingredient(s) have not been checked off on the scale. Finish compounding with only the recorded items and deduct their stock?';
  }

  @override
  String get returnToScale => 'Return to Scale';

  @override
  String get finishAnyway => 'Finish Anyway';

  @override
  String get dilutionProperties => 'DILUTION & PROPERTIES';

  @override
  String get dilutionRatio => 'Dilution Ratio';

  @override
  String get odorIntensity => 'Odor Intensity';

  @override
  String get odorLifeBlotter => 'Odor Life on Blotter';

  @override
  String get specificGravity => 'Specific Gravity';

  @override
  String get ifraMaxUsage => 'IFRA Max Usage';

  @override
  String get inventoryCosts => 'INVENTORY & COSTS';

  @override
  String get currentStock => 'Current Stock';

  @override
  String get inventoryValue => 'Inventory Value';

  @override
  String get nomenclature => 'NOMENCLATURE';

  @override
  String get perfumerNotesSection => 'PERFUMER NOTES';

  @override
  String get editMaterialInfo => 'Edit Material Information';

  @override
  String get deleteMaterial => 'Delete Material';

  @override
  String deleteMaterialTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteMaterialMsg =>
      'This will permanently delete this raw material from your lab inventory. This cannot be undone.';

  @override
  String get ifraProfileSection => 'IFRA 51ST AMENDMENT PROFILE';

  @override
  String get riskEndpoint => 'Risk Endpoint';

  @override
  String get viewAll18Ifra => 'View all 18 IFRA categories & notes';

  @override
  String get naturalExtractNcs => 'Natural Extract (NCS)';

  @override
  String get regulatedConstituents => 'Regulated Constituents';

  @override
  String supplierLotLine(String supplier, String lot) {
    return 'Supplier: $supplier • Lot: $lot';
  }

  @override
  String get editReadyOil => 'Edit Fragrance Oil';

  @override
  String get oilNameRequired => 'Oil Name Required';

  @override
  String get oilNameRequiredMsg => 'Please enter a name for the fragrance oil.';

  @override
  String deleteReadyOilTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteReadyOilMsg =>
      'This will permanently delete this ready fragrance oil from your inventory. This cannot be undone.';

  @override
  String get deleteReadyOilBtn => 'Delete Fragrance Oil';

  @override
  String get oilInfoSection => 'OIL INFORMATION';

  @override
  String get oilNameLabel => 'Oil Name *';

  @override
  String get supplierLabel => 'Supplier';

  @override
  String get lotBatchLabel => 'Lot / Batch #';

  @override
  String get inventoryDosageSection => 'INVENTORY & DOSAGE';

  @override
  String get stockGramsLabel => 'Stock (g)';

  @override
  String get recDosageLabel => 'Rec. Dosage %';

  @override
  String get costGramLabel => 'Cost / Gram (\$)';

  @override
  String get notesLabel => 'Notes';

  @override
  String get foDilutionRecipe => 'FO Dilution Recipe';

  @override
  String get batchTargets => 'Batch targets';

  @override
  String get batchNameLabel => 'Batch Name';

  @override
  String get totalFinishedWeight => 'Total Finished Weight (g)';

  @override
  String get concentrationPercentLabel => 'Concentration (%)';

  @override
  String get distilledWaterLabel => 'Distilled Water';

  @override
  String get benchScaleRecipe => 'Bench scale weigh-in recipe';

  @override
  String get fragranceOilFo => 'Fragrance Oil (FO)';

  @override
  String get perfumersAlcohol96 => 'Perfumer’s Alcohol 96°';

  @override
  String get distilledWater => 'Distilled Water';

  @override
  String ofTotalSolution(String percent) {
    return '$percent% of total solution';
  }

  @override
  String get totalBatchWeight => 'Total Batch Weight';

  @override
  String get startMaceration30d => 'Start Maceration (30d)';

  @override
  String get macerationStartedTitle => 'Maceration Batch Started';

  @override
  String macerationStartedMsg(String batch) {
    return 'Batch $batch created! Timer and aging evaluation schedule is now active in Aging & Batches.';
  }

  @override
  String get greatBtn => 'Great';

  @override
  String batchConcLine(String grams, String conc) {
    return 'Batch: ${grams}g • Concentration: $conc%';
  }

  @override
  String get editAgingBatch => 'Edit Aging Batch';

  @override
  String get batchDetailsSection => 'BATCH DETAILS';

  @override
  String get batchNameReqLabel => 'Batch Name *';

  @override
  String get batchCodeLabel => 'Batch Code';

  @override
  String get agingStageSection => 'AGING STAGE';

  @override
  String get macerationPerfumeStage => 'Maceration (Perfume)';

  @override
  String get maturationOilStage => 'Maturation (Oil)';

  @override
  String get parametersSection => 'PARAMETERS';

  @override
  String get targetDaysLabel => 'Target Days';

  @override
  String get totalBatchGramsLabel => 'Total Batch (g)';

  @override
  String get markBatchCompleted => 'Mark Batch as Completed';

  @override
  String get markBatchCompletedTitle => 'Mark Batch as Completed?';

  @override
  String get markBatchCompletedMsg =>
      'This will move this batch to completed aging history and conclude the maceration/maturation schedule.';

  @override
  String get completeBatchBtn => 'Complete Batch';

  @override
  String get deleteAgingBatchBtn => 'Delete Aging Batch';

  @override
  String get deleteAgingBatchMsg =>
      'This will permanently delete this aging batch and all its sensory evaluation records. This cannot be undone.';

  @override
  String evaluationDayTitle(int day) {
    return 'Evaluation: Day $day';
  }

  @override
  String get visualClarity => 'Visual clarity';

  @override
  String get crystalClear => 'Crystal Clear';

  @override
  String get slightHaze => 'Slight Haze';

  @override
  String get sediment => 'Sediment';

  @override
  String get solutionColor => 'Solution color';

  @override
  String get sensoryMaturityScores => 'Sensory maturity scores (1–5)';

  @override
  String get alcoholSoftness => 'Alcohol Softness / Dissipation';

  @override
  String get blendBalanceHarmony => 'Blend Balance & Harmony';

  @override
  String get chillFilteredQuestion => 'Chill-Filtered Solution?';

  @override
  String get perfumerSensoryLog => 'Perfumer sensory log';

  @override
  String get sensoryLogPlaceholder =>
      'Top notes smoothing, drydown longevity, off-notes';

  @override
  String get targetCompoundBatch => 'TARGET COMPOUND BATCH';

  @override
  String get targetFinalVolumeMl => 'Target Final Volume (ml)';

  @override
  String get targetStrengthAbv => 'Target Strength (% ABV / °)';

  @override
  String get startingSpiritAbv => 'Starting Spirit ABV (e.g. 96°)';

  @override
  String get requiredQuantitiesContraction =>
      'REQUIRED QUANTITIES (WITH CONTRACTION)';

  @override
  String get baseSpiritVolume => 'Base Spirit Volume:';

  @override
  String get distilledWaterVolume => 'Distilled Water Volume:';

  @override
  String get alcoholContractionNote =>
      'Note: Water volume includes thermodynamic ethanol-water contraction compensation for ambient 20°C.';

  @override
  String get selectSolvent => 'Select solvent';

  @override
  String get mlToGrams => 'ml → grams';

  @override
  String get gramsToMl => 'grams → ml';

  @override
  String get inputVolumeMl => 'Input Volume (ml)';

  @override
  String get inputMassGrams => 'Input Mass (grams)';

  @override
  String calculatedValueDensity(String density) {
    return 'Calculated value (density $density g/cm³)';
  }

  @override
  String get targetWeightScale => 'Target Weight (Scale):';

  @override
  String get volumeLabel => 'Volume:';

  @override
  String standardsCount(int count) {
    return 'Standards ($count)';
  }

  @override
  String naturalExtractsCount(int count) {
    return 'Natural Extracts ($count)';
  }

  @override
  String searchStandardsHint(int count) {
    return 'Search $count standards, CAS, synonym';
  }

  @override
  String searchNcsHint(int count) {
    return 'Search $count essential oils, botanical, CAS';
  }

  @override
  String get restrictedFilter => 'Restricted';

  @override
  String get prohibitedFilter => 'Prohibited';

  @override
  String get specificationFilter => 'Specification';

  @override
  String get noMatchingIfraStandards => 'No matching IFRA standards';

  @override
  String get noMatchingNaturalExtracts => 'No matching natural extracts';

  @override
  String get cat4Max => 'Cat 4 max';

  @override
  String get synonymsSection => 'Synonyms';

  @override
  String get officialNotesSpecs => 'Official Notes & Specifications';

  @override
  String get all18IfraLimits => 'All 18 IFRA Product Category Limits';

  @override
  String ifraRegulatedConstituents(int count) {
    return 'IFRA-regulated constituents ($count)';
  }

  @override
  String deadlinesLine(String newDate, String existingDate) {
    return 'Deadlines — New: $newDate • Existing: $existingDate';
  }

  @override
  String get detailsBtn => 'Details';

  @override
  String get agingBatchDetailsTitle => 'Batch Details';

  @override
  String get elapsedTimeLabel => 'Elapsed Time';

  @override
  String get remainingTimeLabel => 'Remaining Time';

  @override
  String get alcoholUsedLabel => 'Alcohol Base';

  @override
  String get waterPercentLabel => 'Water %';

  @override
  String get sensoryHistorySection => 'SENSORY EVALUATIONS';

  @override
  String get noEvaluationsYet => 'No sensory checks logged yet.';

  @override
  String daysShortUnit(int days) {
    return '${days}d';
  }

  @override
  String get odorProfilesSection => 'ODOR PROFILES';

  @override
  String get selectOdorProfilesBtn => 'Select or Add Odor Profiles';

  @override
  String get odorSchoolLabel => 'Odor Classification';

  @override
  String get addCustomOdorBtn => 'Add Custom';

  @override
  String get addCustomOdorTitle => 'New Custom Odor Profile';

  @override
  String get odorProfileNameLabel => 'Profile Name *';

  @override
  String get odorProfileDescLabel => 'Description (optional)';

  @override
  String get chooseColorLabel => 'Color';

  @override
  String get odorTypeLabel => 'Profile Type';

  @override
  String get primaryOdorFamily => 'Primary Family';

  @override
  String get secondarySubProfile => 'Sub-Profile of Existing';

  @override
  String get parentFamilyLabel => 'Parent Primary Family';

  @override
  String get searchOdorProfilesHint => 'Search primary families & sub-profiles';

  @override
  String get noOdorProfilesSelected => 'No odor profiles assigned yet.';

  @override
  String get formulaOdorProfileTitle => 'Formula odor profile';

  @override
  String get subProfilesHint =>
      'Tap a family to select or customize sub-profiles';

  @override
  String get odorManagerTitle => 'Odor Categories';

  @override
  String get manageOdorsBtn => 'Manage / Import';

  @override
  String get uploadOdorDataTitle => 'Upload Odor Classification Data';

  @override
  String get uploadOdorDataSub =>
      'Upload your own JSON odor profiles file, or choose a preset list.';

  @override
  String get tapPickJsonFile => 'Tap to pick a JSON file from device';

  @override
  String get orChoosePresetReplace =>
      'Or choose from preset lists (replaces current data)';

  @override
  String get loadPresetBtn => 'Load List';

  @override
  String get disclaimerTitle => 'Disclaimer';

  @override
  String get disclaimerBody =>
      'These preset lists were compiled manually for reference and workflow convenience and may contain unintentional errors or custom interpretations. Company names belong to their respective owners and are used for identification only.';

  @override
  String get totalCategoriesStat => 'Total Categories';

  @override
  String get totalProfilesStat => 'Total Odor Profiles';

  @override
  String get linkedMaterialsStat => 'Linked Materials';

  @override
  String get latestCategoryStat => 'Latest Category';

  @override
  String get orderLabel => 'Order';

  @override
  String get usageLabel => 'Usage';

  @override
  String get profilesCountLabel => 'Profiles';

  @override
  String get emptyOdorWorkspaceTitle => 'No Odor Categories Yet';

  @override
  String get emptyOdorWorkspaceSub =>
      'Add your own custom primary/secondary profiles, upload a JSON file, or load a preset list.';

  @override
  String get addCategoryBtn => 'Add Category';

  @override
  String get importJsonOrPresetBtn => 'Upload JSON / Presets';

  @override
  String get editOdorProfileTitle => 'Edit Odor Profile';

  @override
  String confirmDeleteOdorTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get confirmDeleteOdorMsg =>
      'This will remove it from your active odor categories list.';

  @override
  String importSuccessMsg(int categories, int profiles) {
    return 'Loaded $categories categories and $profiles odor profiles.';
  }

  @override
  String get importInvalidJsonMsg =>
      'Could not read odor categories JSON file. Please check the format.';

  @override
  String odorCategoriesSummary(int categories, int profiles) {
    return '$categories categories • $profiles profiles';
  }

  @override
  String get searchOdorsShort => 'Search odors...';

  @override
  String get tabCosting => 'Costing';

  @override
  String get costingTitle => 'Costing & Pricing';

  @override
  String get pricingDefaultsTitle => 'Pricing & Density Defaults';

  @override
  String get inventoryValuationTitle => 'Lab Inventory Valuation';

  @override
  String get materialsStockValue => 'Raw Materials Value';

  @override
  String get readyOilsStockValue => 'Ready Oils Value';

  @override
  String get totalLabStockValue => 'Total Lab Stock Value';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get alcoholCostPerLiterLabel => 'Alcohol Cost / L';

  @override
  String get alcoholDensityLabel => 'Alcohol Density (g/ml)';

  @override
  String get solventCostPerGramLabel => 'Solvent Cost / g';

  @override
  String get oilDensityFallbackLabel => 'Default Oil Density (g/ml)';

  @override
  String get packagingDefaultsSection =>
      'PACKAGING DEFAULTS (BOTTLE + CAP + BOX)';

  @override
  String get defaultPricingRuleLabel => 'Default Pricing Rule';

  @override
  String get multiplierModeLabel => 'Multiplier ×';

  @override
  String get marginModeLabel => 'Margin %';

  @override
  String get multiplierValueLabel => 'Cost Multiplier (×)';

  @override
  String get marginPercentValueLabel => 'Gross Margin (%)';

  @override
  String get concentrateCostPerGramLabel => 'Concentrate / g';

  @override
  String get concentrateCostPer100gLabel => 'Concentrate / 100g';

  @override
  String unpricedWarningBanner(int count) {
    return '$count ingredient(s) missing price';
  }

  @override
  String get alcoholNotPricedNote =>
      'Alcohol cost is set to 0. Configure it in Pricing Settings for full COGS.';

  @override
  String get concentrationLabel => 'Concentration %';

  @override
  String get oilDensityLabel => 'Oil Density (g/ml)';

  @override
  String get resetAutoLabel => 'Auto';

  @override
  String get bottleSizeCol => 'Bottle';

  @override
  String get oilCostCol => 'Oil';

  @override
  String get alcoholPackagingCol => 'Alc + Pkg';

  @override
  String get netCostCol => 'Net Cost';

  @override
  String get sellingPriceCol => 'Selling';

  @override
  String get netProfitCol => 'Profit';

  @override
  String get saveCustomPricingBtn => 'Save Custom Pricing';

  @override
  String get resetToLabDefaultsBtn => 'Reset to Lab Defaults';

  @override
  String get savePriceSnapshotBtn => 'Save Price Snapshot';

  @override
  String snapshotSavedDelta(String price, String delta) {
    return 'Saved: $price ($delta)';
  }

  @override
  String get customOverridesBadge => 'Custom';

  @override
  String get productionCostLabel => 'Production Cost';

  @override
  String unpricedItemsSuffix(int count) {
    return '(+$count unpriced)';
  }

  @override
  String costPerGramWithCurrency(String currency) {
    return 'Cost per Gram ($currency)';
  }

  @override
  String costGramLabelWithCurrency(String currency) {
    return 'Cost / Gram ($currency)';
  }

  @override
  String bottleMlLabel(int size) {
    return '$size ml';
  }

  @override
  String get packagingCostLabel => 'Packaging';

  @override
  String get alcoholAndSolventSection => 'ALCOHOL & SOLVENT';

  @override
  String get pricingRuleSection => 'PRICING RULE';

  @override
  String get bottlePricingSection => 'BOTTLE PRICING (10 / 30 / 50 / 100 ML)';

  @override
  String get searchCostingHint => 'Search formulas or ready oils';

  @override
  String get noCostingItemsYet => 'No Fragrances to Cost Yet';

  @override
  String itemsCountLabel(int count) {
    return '$count items';
  }

  @override
  String bottleWeightsBreakdown(String oilGrams, String alcoholGrams) {
    return '‎$oilGrams g oil • ‎$alcoholGrams g alc';
  }

  @override
  String bottleWeightsWithWater(
    String oilGrams,
    String alcoholGrams,
    String waterGrams,
  ) {
    return '‎$oilGrams g oil • ‎$alcoholGrams g alc • ‎$waterGrams g water';
  }

  @override
  String hiddenCasReference(String count) {
    return 'Hidden CAS Reference ($count)';
  }

  @override
  String get typeCasAutoFillHint =>
      'Type CAS number to auto-fill Ideal Max & Safety';

  @override
  String noEntryFoundForCas(String cas) {
    return 'No entry found for $cas';
  }

  @override
  String get ifraGuideMaxMatchTitle => 'IFRA 51st & Guide Max Match';

  @override
  String get typeNameOrCasHint =>
      'Type name or CAS to auto-match IFRA & Materials DB';

  @override
  String get applyLabel => 'Apply';

  @override
  String get catNatural => 'Natural';

  @override
  String get catSynthetic => 'Synthetic';

  @override
  String get catEssentialOil => 'Essential Oil';

  @override
  String get catAbsolute => 'Absolute';

  @override
  String get catIsolate => 'Isolate';

  @override
  String get catMix => 'Mix';

  @override
  String get catSolvent => 'Solvent';

  @override
  String get ghsFlammable => 'FLAMMABLE';

  @override
  String get ghsIrritant => 'IRRITANT';

  @override
  String get ghsToxic => 'TOXIC';

  @override
  String get ghsCorrosive => 'CORROSIVE';

  @override
  String get ghsEnvironmental => 'ENVIRONMENTAL';

  @override
  String get ghsHealthHazard => 'HEALTH HAZARD';

  @override
  String get ghsOxidizer => 'OXIDIZER';

  @override
  String get ghsExplosive => 'EXPLOSIVE';

  @override
  String get ghsCompressedGas => 'COMPRESSED GAS';

  @override
  String get gramUnitShort => 'g';

  @override
  String get exportFormulaPdf => 'Export / Print PDF';

  @override
  String get ifraCat1Desc => 'Cat 1 · Lip & Oral';

  @override
  String get ifraCat2Desc => 'Cat 2 · Deodorants';

  @override
  String get ifraCat3Desc => 'Cat 3 · Face / Shaved Skin';

  @override
  String get ifraCat4Desc => 'Cat 4 · Fine Fragrance';

  @override
  String get ifraCat5ADesc => 'Cat 5A · Body Lotion';

  @override
  String get ifraCat9Desc => 'Cat 9 · Soap / Rinse-Off';

  @override
  String get ifraCat10ADesc => 'Cat 10A · Diffusers / Home';

  @override
  String get ifraCat12Desc => 'Cat 12 · Candles / Air Care';

  @override
  String get ifra51stProhibited => 'IFRA 51st PROHIBITED';

  @override
  String get bottleQrLabel => 'Bottle QR Label';

  @override
  String get compareFormulas => 'Compare Formulas';

  @override
  String get normalizeTo1000Ppt => 'Normalize to 1,000 ppt';

  @override
  String get smartPasteIngredients => 'Smart Paste Ingredients';

  @override
  String get saveAsReusableAccord => 'Save as Reusable Accord';

  @override
  String get insertSavedAccord => 'Insert Saved Accord';

  @override
  String get blotterLongevityTimer => 'Blotter Longevity Timer';

  @override
  String accordPartsTitle(String name, String count) {
    return '$name ($count parts)';
  }

  @override
  String get explodeAccordIntoMaterials => 'Explode Accord into Raw Materials';

  @override
  String get editAccordQuantity => 'Edit Accord Quantity';

  @override
  String accordSuffix(String name) {
    return '$name Accord';
  }

  @override
  String get formulaNamePlaceholder => 'Formula Name';

  @override
  String get versionModTagPlaceholder => 'Version / Mod Tag';

  @override
  String get stabilitySchiffTitle => 'Schiff Base & Browning Risk';

  @override
  String get stabilitySchiffDetail =>
      'Vanillin/aldehydes combined with Methyl Anthranilate or Indole can darken significantly over maceration.';

  @override
  String get stabilityVanillinTitle => 'High Vanillin Color Shift';

  @override
  String get stabilityVanillinDetail =>
      'Over 8% neat vanillin/ethyl vanillin can turn amber/brown in UV light; store in amber glass.';

  @override
  String get stabilityAldehydeTitle => 'Aldehyde Oxidation Advisory';

  @override
  String get stabilityAldehydeDetail =>
      'Significant aldehyde/citral load without BHT or Tocopherol; keep chilled and nitrogen-blanketed if possible.';

  @override
  String get stabilityCloudinessTitle => 'Potential Cloudiness at Low Strength';

  @override
  String get stabilityCloudinessDetail =>
      'High terpene/citrus ratio (>25%) in <12% concentration may haze if water is added; chill-filter before bottling.';

  @override
  String benchIfraWarningContent(String violations, String conc) {
    return 'This formula contains $violations restricted ingredient(s) exceeding safe limits at $conc% concentration.\n\nProceed only if compounding for technical evaluation or blotter testing.';
  }

  @override
  String get batchMassColon => 'Batch Mass:';

  @override
  String requiredMaterialsCount(String count) {
    return 'REQUIRED MATERIALS ($count)';
  }

  @override
  String lowStockCount(String count) {
    return '$count low stock';
  }

  @override
  String dilutionStockLine(String dilution, String stock) {
    return '$dilution% · Stock $stock g';
  }

  @override
  String startCompoundingMass(String grams) {
    return 'Start Compounding (${grams}g)';
  }

  @override
  String get stepLabel => 'Step';

  @override
  String noteStepTag(String note, String index) {
    return '$note · #$index';
  }

  @override
  String get prepListBtn => 'Prep List';

  @override
  String dilutionStockDetail(String dilution, String stock) {
    return '$dilution% dilution · Stock: $stock g';
  }

  @override
  String targetVolumeDensity(String density) {
    return 'TARGET VOLUME (d=$density)';
  }

  @override
  String get targetWeightHeader => 'TARGET WEIGHT';

  @override
  String get switchToGrams => 'Switch to g';

  @override
  String get tapForMl => 'Tap for ml';

  @override
  String get doneNextMaterial => 'Done · Next Material';

  @override
  String get previousStepBtn => '← Previous';

  @override
  String get skipStepBtn => 'Skip →';

  @override
  String batchWithNumber(String batch) {
    return 'Batch $batch';
  }

  @override
  String get yieldWeighedLabel => 'YIELD WEIGHED';

  @override
  String get agingStageLabel => 'AGING STAGE';

  @override
  String get maturation14dValue => 'Maturation (14d)';

  @override
  String get inventoryLabel => 'INVENTORY';

  @override
  String deductedCountValue(String count) {
    return '$count Deducted';
  }

  @override
  String get stockDeductionSummary => 'STOCK DEDUCTION SUMMARY';

  @override
  String deductedGramsLine(String grams) {
    return 'Deducted: $grams g';
  }

  @override
  String gramsLeftShort(String grams) {
    return '$grams g left';
  }

  @override
  String get depletedDeficit => 'Depleted Deficit';

  @override
  String get lowStockAlert => 'Low Stock Alert';

  @override
  String get exportLabBatchSheetBtn => 'Export Lab Batch Sheet (Print / Share)';

  @override
  String get calcMacerationBtn =>
      'Calculate Alcohol & Water for Maceration (g)';

  @override
  String get dilutionMakerTitle => 'Dilution Maker';

  @override
  String get dilutionMakerSub => 'Prepare 10% / 1% dilutions & deduct stock';

  @override
  String get macerationDilutionTitle => 'Maceration Dilution (g)';

  @override
  String get macerationDilutionSub =>
      'Compute exact alcohol & water grams (w/w%)';

  @override
  String get blotterTimerTitle => 'Blotter Longevity Timer';

  @override
  String get blotterTimerSub => 'Track Top, Heart, Base & Drydown evolution';

  @override
  String get savedAccordsLibraryTitle => 'Saved Accords Library';

  @override
  String get savedAccordsLibrarySub => 'Manage reusable accords & sub-formulas';

  @override
  String get exportExcelTitle => 'Export Excel (.xlsx)';

  @override
  String get exportExcelSub => 'Materials inventory & costing workbook';

  @override
  String get exportZipBackupTitle => 'Export ZIP Backup';

  @override
  String get exportZipBackupSub => 'Compressed full database archive (.zip)';

  @override
  String get lowStockShoppingListTitle => 'Low-Stock Shopping List';

  @override
  String get lowStockShoppingListSub =>
      'View & share materials below threshold';

  @override
  String get biometricAppLockTitle => 'Biometric App Lock';

  @override
  String get biometricsUnavailableTitle => 'Biometrics Unavailable';

  @override
  String get biometricsUnavailableMsg =>
      'No biometric hardware or passcode lock is configured on this device.';

  @override
  String get enableBiometricLockReason => 'Enable Biometric App Lock';

  @override
  String get noRawMaterialsAvailable => 'No raw materials available.';

  @override
  String sourceMaterialWithDilution(String dilution) {
    return 'SOURCE MATERIAL ($dilution%)';
  }

  @override
  String stockColonGrams(String grams) {
    return 'Stock: $grams g';
  }

  @override
  String get targetConcentrationPercentLabel => 'Target Concentration %';

  @override
  String get totalDilutionBatchWeightG => 'Total Dilution Batch Weight (g)';

  @override
  String get carrierSolventLabel => 'Carrier / Solvent';

  @override
  String get weighOnScaleHeader => 'WEIGH ON SCALE';

  @override
  String get dilutionSavedTitle => 'Dilution Saved';

  @override
  String dilutionSavedMsg(
    String used,
    String name,
    String solventGrams,
    String solvent,
    String batch,
  ) {
    return 'Used $used g of $name + $solventGrams g $solvent.\nAdded $batch g to diluted stock.';
  }

  @override
  String get mixDilutionUpdateStockBtn => 'Mix Dilution & Update Stock';

  @override
  String get actualConcentrateOnScale => 'Actual Concentrate Oil on Scale (g)';

  @override
  String get targetStrengthWw => 'Target Strength % (w/w)';

  @override
  String get distilledWaterWw => 'Distilled Water % (w/w)';

  @override
  String get addOnScaleGramsHeader => 'ADD ON SCALE (GRAMS)';

  @override
  String get totalFinishedBatch => 'Total Finished Batch';

  @override
  String get blotterTopNotesStage => 'Top Notes (0–15 min)';

  @override
  String get blotterHeartNotesStage => 'Heart Notes (15m–4h)';

  @override
  String get blotterBaseNotesStage => 'Base Notes (4h–12h)';

  @override
  String get blotterDeepDrydownStage => 'Deep Drydown (12h+)';

  @override
  String blotterWithName(String name) {
    return 'Blotter: $name';
  }

  @override
  String get pauseLabel => 'Pause';

  @override
  String get startStripLabel => 'Start Strip';

  @override
  String get resetLabel => 'Reset';

  @override
  String get remind30mBtn => 'Remind @ 30m';

  @override
  String get remind4hBtn => 'Remind @ 4h';

  @override
  String blotterHeartCheck30m(String name) {
    return '$name Heart Check (30m)';
  }

  @override
  String blotterBaseCheck4h(String name) {
    return '$name Base Check (4h)';
  }

  @override
  String get blotterLogPlaceholder => 'Log projection, drydown, character...';

  @override
  String get logBtn => 'Log';

  @override
  String get blotterGenericName => 'Blotter';

  @override
  String get savedAccordsTitle => 'Saved Accords';

  @override
  String get noSavedAccordsMsg =>
      'No saved accords yet.\nOpen any formula -> \"...\" -> \"Save as Reusable Accord\".';

  @override
  String accordMatsPpt(String count, String ppt) {
    return '$count mats · $ppt ppt';
  }

  @override
  String get insertAccordBtn => 'Insert Accord';

  @override
  String get insertAndExplodeBtn => 'Insert & Explode';

  @override
  String get targetPptInFormulaTitle => 'Target PPT in Formula';

  @override
  String get insertBtn => 'Insert';

  @override
  String get smartFormulaPasteTitle => 'Smart Formula Paste';

  @override
  String get smartPasteInstructions =>
      'Paste lines like: \"Bergamot 120\" or \"Ambroxan 10%: 45\"';

  @override
  String get parsedMatchesEmpty => 'Parsed matches will appear here';

  @override
  String unmatchedMaterialName(String name) {
    return 'Unmatched: $name';
  }

  @override
  String smartPasteInputMeta(String name, String dilution) {
    return 'Input: \"$name\" · $dilution%';
  }

  @override
  String addMatchedIngredientsBtn(String count) {
    return 'Add $count Matched Ingredient(s)';
  }

  @override
  String get needTwoFormulasToCompare =>
      'Create at least 2 formulas to compare.';

  @override
  String get compareBaseBadge => 'BASE';

  @override
  String get compareWithDropdown => 'COMPARE WITH ▾';

  @override
  String get topLabel => 'Top';

  @override
  String get heartLabel => 'Heart';

  @override
  String get baseLabel => 'Base';

  @override
  String get ingredientPptDiffHeader => 'INGREDIENT PPT DIFF';

  @override
  String get noCasLabel => 'No CAS';

  @override
  String lowStockShareHeader(String threshold) {
    return 'Perfumer Lab — Low Stock (<=$threshold g)';
  }

  @override
  String get rawMaterialsRestockSubject => 'Raw Materials Restock List';

  @override
  String thresholdLeGrams(String grams) {
    return '<= $grams g';
  }

  @override
  String allMaterialsAboveThreshold(String grams) {
    return 'All materials are above $grams g.';
  }

  @override
  String casWithNumber(String cas) {
    return 'CAS $cas';
  }

  @override
  String get printShareLabelPdfBtn => 'Print / Share Label PDF';

  @override
  String get scanBottleBatchQrTitle => 'Scan Bottle / Batch QR';

  @override
  String get pointCameraQrHint =>
      'Point camera at a Perfumer Lab QR label or material barcode';

  @override
  String bluetoothUnavailableError(String error) {
    return 'Bluetooth unavailable: $error';
  }

  @override
  String connectingToDevice(String device) {
    return 'Connecting to $device...';
  }

  @override
  String connectedPlaceWeight(String device) {
    return 'Connected to $device. Place weight on scale.';
  }

  @override
  String connectionFailedError(String error) {
    return 'Connection failed: $error';
  }

  @override
  String get bleLabScaleTitle => 'BLE Lab Scale';

  @override
  String get stopBtn => 'Stop';

  @override
  String get scanBtn => 'Scan';

  @override
  String get waitingForReading => 'Waiting for reading...';

  @override
  String get useWeightBtn => 'Use Weight';

  @override
  String get scanningForBleScales => 'Scanning for BLE scales...';

  @override
  String get noBleDevicesFound => 'No BLE devices found.';

  @override
  String get unnamedBleDevice => 'Unnamed BLE Device';

  @override
  String get attachBlotterPhotoBtn => 'Attach Blotter Photo';

  @override
  String get colorPlaceholderHint => 'Pale straw, amber, colorless';

  @override
  String intensityWithScore(String score) {
    return 'Intensity: $score / 5';
  }

  @override
  String approxMlLine(String ml) {
    return '≈ $ml ml';
  }

  @override
  String get wifiBridgeTitle => 'Wi-Fi Lab Bridge';

  @override
  String get wifiBridgeSub =>
      'Full two-way desktop browser sync over local Wi-Fi';

  @override
  String get wifiBridgeStartBtn => 'Start Wi-Fi Bridge';

  @override
  String get wifiBridgeStopBtn => 'Stop Bridge';

  @override
  String get wifiBridgePinLabel => 'Pairing PIN';

  @override
  String get wifiBridgeUrlLabel => 'Local Address';

  @override
  String wifiBridgeClientsConnected(int count) {
    return '$count connected';
  }

  @override
  String get wifiBridgeOfflineNote =>
      '100% local Wi-Fi — no internet or cloud server used.';

  @override
  String get wifiBridgeCopyUrlBtn => 'Copy URL';

  @override
  String get wifiBridgeUrlCopied => 'URL copied to clipboard';

  @override
  String get scanFormulaPhotoBtn => 'Scan Formula Photo';

  @override
  String get scanMaterialLabelBtn => 'Scan Label';

  @override
  String get ocrChooseSourceTitle => 'Scan Offline (On-Device)';

  @override
  String get ocrCameraOption => 'Take Photo';

  @override
  String get ocrGalleryOption => 'Choose from Library';

  @override
  String get ocrNoTextFound => 'No readable text found in image.';

  @override
  String get pyramidTabLabel => 'Pyramid';

  @override
  String get tabMore => 'More';

  @override
  String get materialIdentity => 'Material identity';
}
