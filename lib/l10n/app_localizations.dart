import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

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
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Perfumer Lab'**
  String get appTitle;

  /// No description provided for @tabFormulas.
  ///
  /// In en, this message translates to:
  /// **'Formulas'**
  String get tabFormulas;

  /// No description provided for @tabMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get tabMaterials;

  /// No description provided for @tabReadyOils.
  ///
  /// In en, this message translates to:
  /// **'Ready Oils'**
  String get tabReadyOils;

  /// No description provided for @tabAging.
  ///
  /// In en, this message translates to:
  /// **'Aging'**
  String get tabAging;

  /// No description provided for @tabUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get tabUtilities;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allCount.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String allCount(int count);

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: {err}'**
  String errorPrefix(String err);

  /// No description provided for @formulasLabTitle.
  ///
  /// In en, this message translates to:
  /// **'Formulas Lab'**
  String get formulasLabTitle;

  /// No description provided for @noFormulasTitle.
  ///
  /// In en, this message translates to:
  /// **'No Formulas Created Yet'**
  String get noFormulasTitle;

  /// No description provided for @noFormulasSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create your first fragrance formula.'**
  String get noFormulasSubtitle;

  /// No description provided for @createFormula.
  ///
  /// In en, this message translates to:
  /// **'Create Formula'**
  String get createFormula;

  /// No description provided for @activeTrials.
  ///
  /// In en, this message translates to:
  /// **'Active Trials'**
  String get activeTrials;

  /// No description provided for @formulationsSub.
  ///
  /// In en, this message translates to:
  /// **'formulations'**
  String get formulationsSub;

  /// No description provided for @ifra51st.
  ///
  /// In en, this message translates to:
  /// **'IFRA 51st'**
  String get ifra51st;

  /// No description provided for @compliantSub.
  ///
  /// In en, this message translates to:
  /// **'compliant'**
  String get compliantSub;

  /// No description provided for @readyLabel.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get readyLabel;

  /// No description provided for @balancedSub.
  ///
  /// In en, this message translates to:
  /// **'balanced'**
  String get balancedSub;

  /// No description provided for @concentrate.
  ///
  /// In en, this message translates to:
  /// **'Concentrate'**
  String get concentrate;

  /// No description provided for @edp.
  ///
  /// In en, this message translates to:
  /// **'EdP'**
  String get edp;

  /// No description provided for @edt.
  ///
  /// In en, this message translates to:
  /// **'EdT'**
  String get edt;

  /// No description provided for @ifraAlert.
  ///
  /// In en, this message translates to:
  /// **'IFRA Alert'**
  String get ifraAlert;

  /// No description provided for @ifra51Pass.
  ///
  /// In en, this message translates to:
  /// **'IFRA 51 Pass'**
  String get ifra51Pass;

  /// No description provided for @pureConcentrate.
  ///
  /// In en, this message translates to:
  /// **'Pure Concentrate'**
  String get pureConcentrate;

  /// No description provided for @eauDeParfum.
  ///
  /// In en, this message translates to:
  /// **'Eau de Parfum'**
  String get eauDeParfum;

  /// No description provided for @eauDeToilette.
  ///
  /// In en, this message translates to:
  /// **'Eau de Toilette'**
  String get eauDeToilette;

  /// No description provided for @volatilityProfile.
  ///
  /// In en, this message translates to:
  /// **'Volatility profile'**
  String get volatilityProfile;

  /// No description provided for @materialsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} materials'**
  String materialsCount(int count);

  /// No description provided for @inspector.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get inspector;

  /// No description provided for @compound.
  ///
  /// In en, this message translates to:
  /// **'Compound'**
  String get compound;

  /// No description provided for @newFormula.
  ///
  /// In en, this message translates to:
  /// **'New Formula'**
  String get newFormula;

  /// No description provided for @editFormula.
  ///
  /// In en, this message translates to:
  /// **'Edit Formula'**
  String get editFormula;

  /// No description provided for @formulaNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Formula Name Required'**
  String get formulaNameRequired;

  /// No description provided for @formulaNameRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name for your fragrance formula.'**
  String get formulaNameRequiredMsg;

  /// No description provided for @accordIdentity.
  ///
  /// In en, this message translates to:
  /// **'Accord identity'**
  String get accordIdentity;

  /// No description provided for @formulaNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Formula Name *'**
  String get formulaNameLabel;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @descriptionNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Description / Notes'**
  String get descriptionNotesLabel;

  /// No description provided for @concentrationTarget.
  ///
  /// In en, this message translates to:
  /// **'Concentration target'**
  String get concentrationTarget;

  /// No description provided for @customTargetPercent.
  ///
  /// In en, this message translates to:
  /// **'Custom Target %'**
  String get customTargetPercent;

  /// No description provided for @customSegment.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customSegment;

  /// No description provided for @concentrationHelper.
  ///
  /// In en, this message translates to:
  /// **'Concentration determines the oil concentrate to alcohol dilution ratio during bench compounding.'**
  String get concentrationHelper;

  /// No description provided for @formulaIntegrity.
  ///
  /// In en, this message translates to:
  /// **'Formula integrity'**
  String get formulaIntegrity;

  /// No description provided for @balancedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Balanced'**
  String balancedPercent(String percent);

  /// No description provided for @ifraComplianceCheck.
  ///
  /// In en, this message translates to:
  /// **'IFRA Compliance Check'**
  String get ifraComplianceCheck;

  /// No description provided for @ifraSafetyAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'IFRA Safety Alert: {count} Restricted Material'**
  String ifraSafetyAlertTitle(int count);

  /// No description provided for @ifraSafetyAlertDesc.
  ///
  /// In en, this message translates to:
  /// **'Exceeds IFRA {category} limit or uses a prohibited material. Tap for details.'**
  String ifraSafetyAlertDesc(String category);

  /// No description provided for @ifraCompliantTitle.
  ///
  /// In en, this message translates to:
  /// **'IFRA 51st Compliant ({category})'**
  String ifraCompliantTitle(String category);

  /// No description provided for @ifraCompliantDesc.
  ///
  /// In en, this message translates to:
  /// **'All restricted materials within safe skin limits.'**
  String get ifraCompliantDesc;

  /// No description provided for @olfactoryVolatility.
  ///
  /// In en, this message translates to:
  /// **'Olfactory volatility'**
  String get olfactoryVolatility;

  /// No description provided for @partsPer1000.
  ///
  /// In en, this message translates to:
  /// **'Parts / 1000'**
  String get partsPer1000;

  /// No description provided for @weight100g.
  ///
  /// In en, this message translates to:
  /// **'Weight (100g)'**
  String get weight100g;

  /// No description provided for @pureActive.
  ///
  /// In en, this message translates to:
  /// **'Pure Active'**
  String get pureActive;

  /// No description provided for @topNotes.
  ///
  /// In en, this message translates to:
  /// **'Top notes'**
  String get topNotes;

  /// No description provided for @heartNotes.
  ///
  /// In en, this message translates to:
  /// **'Heart notes'**
  String get heartNotes;

  /// No description provided for @baseNotes.
  ///
  /// In en, this message translates to:
  /// **'Base notes'**
  String get baseNotes;

  /// No description provided for @topNote.
  ///
  /// In en, this message translates to:
  /// **'Top Note'**
  String get topNote;

  /// No description provided for @heartNote.
  ///
  /// In en, this message translates to:
  /// **'Heart Note'**
  String get heartNote;

  /// No description provided for @baseNote.
  ///
  /// In en, this message translates to:
  /// **'Base Note'**
  String get baseNote;

  /// No description provided for @topShort.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get topShort;

  /// No description provided for @heartShort.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get heartShort;

  /// No description provided for @baseShort.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get baseShort;

  /// No description provided for @addIngredientBtn.
  ///
  /// In en, this message translates to:
  /// **'Ingredient'**
  String get addIngredientBtn;

  /// No description provided for @scaleAndCompound.
  ///
  /// In en, this message translates to:
  /// **'Scale & Compound'**
  String get scaleAndCompound;

  /// No description provided for @duplicateAsMod.
  ///
  /// In en, this message translates to:
  /// **'Duplicate as Mod'**
  String get duplicateAsMod;

  /// No description provided for @deleteFormula.
  ///
  /// In en, this message translates to:
  /// **'Delete Formula'**
  String get deleteFormula;

  /// No description provided for @duplicateModTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Formula as Mod'**
  String get duplicateModTitle;

  /// No description provided for @duplicateModDesc.
  ///
  /// In en, this message translates to:
  /// **'Branch this formula to test a new iteration while preserving the original.'**
  String get duplicateModDesc;

  /// No description provided for @duplicateBtn.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicateBtn;

  /// No description provided for @deleteFormulaTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Formula?'**
  String get deleteFormulaTitle;

  /// No description provided for @deleteFormulaMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete \"{name}\"?'**
  String deleteFormulaMsg(String name);

  /// No description provided for @noIngredientsYet.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet'**
  String get noIngredientsYet;

  /// No description provided for @noIngredientsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + Ingredient below to start composing.'**
  String get noIngredientsHint;

  /// No description provided for @addIngredientTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Ingredient'**
  String get addIngredientTitle;

  /// No description provided for @editIngredientTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Ingredient'**
  String get editIngredientTitle;

  /// No description provided for @rawMaterialSection.
  ///
  /// In en, this message translates to:
  /// **'RAW MATERIAL'**
  String get rawMaterialSection;

  /// No description provided for @concentrationUnit.
  ///
  /// In en, this message translates to:
  /// **'CONCENTRATION UNIT'**
  String get concentrationUnit;

  /// No description provided for @amountPpt.
  ///
  /// In en, this message translates to:
  /// **'Amount (ppt) *'**
  String get amountPpt;

  /// No description provided for @amountPercent.
  ///
  /// In en, this message translates to:
  /// **'Amount (%) *'**
  String get amountPercent;

  /// No description provided for @specifiedDilution.
  ///
  /// In en, this message translates to:
  /// **'Specified Dilution %'**
  String get specifiedDilution;

  /// No description provided for @equivalentConversion.
  ///
  /// In en, this message translates to:
  /// **'Equivalent Conversion:'**
  String get equivalentConversion;

  /// No description provided for @noMaterialsInCatalog.
  ///
  /// In en, this message translates to:
  /// **'No raw materials in catalog. Please catalog aroma chemicals in Materials tab first.'**
  String get noMaterialsInCatalog;

  /// No description provided for @compoundingTitle.
  ///
  /// In en, this message translates to:
  /// **'Compounding: {name}'**
  String compoundingTitle(String name);

  /// No description provided for @targetBadge.
  ///
  /// In en, this message translates to:
  /// **'{grams}g Target'**
  String targetBadge(String grams);

  /// No description provided for @cumulative.
  ///
  /// In en, this message translates to:
  /// **'Cumulative'**
  String get cumulative;

  /// No description provided for @targetMass.
  ///
  /// In en, this message translates to:
  /// **'Target mass'**
  String get targetMass;

  /// No description provided for @yieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Yield'**
  String get yieldLabel;

  /// No description provided for @nextToWeigh.
  ///
  /// In en, this message translates to:
  /// **'Next to weigh'**
  String get nextToWeigh;

  /// No description provided for @weighBtn.
  ///
  /// In en, this message translates to:
  /// **'Weigh'**
  String get weighBtn;

  /// No description provided for @allIngredientsWeighed.
  ///
  /// In en, this message translates to:
  /// **'All ingredients weighed and ready to log'**
  String get allIngredientsWeighed;

  /// No description provided for @finishCompounding.
  ///
  /// In en, this message translates to:
  /// **'Finish Compounding & Deduct Stock'**
  String get finishCompounding;

  /// No description provided for @compoundingComplete.
  ///
  /// In en, this message translates to:
  /// **'Compounding Complete'**
  String get compoundingComplete;

  /// No description provided for @ifraSafetyAdvisory.
  ///
  /// In en, this message translates to:
  /// **'IFRA Safety Advisory'**
  String get ifraSafetyAdvisory;

  /// No description provided for @acknowledgeProceed.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge & Proceed'**
  String get acknowledgeProceed;

  /// No description provided for @rawMaterialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Raw Materials'**
  String get rawMaterialsTitle;

  /// No description provided for @searchRawMaterials.
  ///
  /// In en, this message translates to:
  /// **'Search raw materials'**
  String get searchRawMaterials;

  /// No description provided for @noRawMaterialsYet.
  ///
  /// In en, this message translates to:
  /// **'No Raw Materials Yet'**
  String get noRawMaterialsYet;

  /// No description provided for @noMatchingMaterials.
  ///
  /// In en, this message translates to:
  /// **'No Matching Materials'**
  String get noMatchingMaterials;

  /// No description provided for @tapPlusMaterial.
  ///
  /// In en, this message translates to:
  /// **'Tap + to catalog your first aroma chemical.'**
  String get tapPlusMaterial;

  /// No description provided for @tryAdjustingSearch.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search or filter.'**
  String get tryAdjustingSearch;

  /// No description provided for @vessels.
  ///
  /// In en, this message translates to:
  /// **'Vessels'**
  String get vessels;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// No description provided for @newMaterial.
  ///
  /// In en, this message translates to:
  /// **'New Material'**
  String get newMaterial;

  /// No description provided for @editMaterial.
  ///
  /// In en, this message translates to:
  /// **'Edit Material'**
  String get editMaterial;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMsg.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes in this material form. Are you sure you want to discard them?'**
  String get discardChangesMsg;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes'**
  String get discardChanges;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep Editing'**
  String get keepEditing;

  /// No description provided for @materialNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Material Name Required'**
  String get materialNameRequired;

  /// No description provided for @materialNameRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'Please enter a material name to save.'**
  String get materialNameRequiredMsg;

  /// No description provided for @materialNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Material Name *'**
  String get materialNameLabel;

  /// No description provided for @casNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'CAS Number'**
  String get casNumberLabel;

  /// No description provided for @botanicalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Botanical Name'**
  String get botanicalNameLabel;

  /// No description provided for @iupacNameLabel.
  ///
  /// In en, this message translates to:
  /// **'IUPAC Name'**
  String get iupacNameLabel;

  /// No description provided for @olfactoryPyramidNote.
  ///
  /// In en, this message translates to:
  /// **'OLFACTORY PYRAMID NOTE'**
  String get olfactoryPyramidNote;

  /// No description provided for @categoriesSection.
  ///
  /// In en, this message translates to:
  /// **'CATEGORIES'**
  String get categoriesSection;

  /// No description provided for @dilutionBenchStock.
  ///
  /// In en, this message translates to:
  /// **'DILUTION & BENCH STOCK'**
  String get dilutionBenchStock;

  /// No description provided for @stockDilution.
  ///
  /// In en, this message translates to:
  /// **'Stock Dilution %'**
  String get stockDilution;

  /// No description provided for @defaultSolvent.
  ///
  /// In en, this message translates to:
  /// **'Default Solvent'**
  String get defaultSolvent;

  /// No description provided for @stockAvailable.
  ///
  /// In en, this message translates to:
  /// **'Stock Available (g)'**
  String get stockAvailable;

  /// No description provided for @costPerGram.
  ///
  /// In en, this message translates to:
  /// **'Cost per Gram (\$)'**
  String get costPerGram;

  /// No description provided for @materialProfile.
  ///
  /// In en, this message translates to:
  /// **'MATERIAL PROFILE'**
  String get materialProfile;

  /// No description provided for @densityLabel.
  ///
  /// In en, this message translates to:
  /// **'Density (g/cm³)'**
  String get densityLabel;

  /// No description provided for @odorLifeLabel.
  ///
  /// In en, this message translates to:
  /// **'Odor Life (Blotter)'**
  String get odorLifeLabel;

  /// No description provided for @idealMaxIfra.
  ///
  /// In en, this message translates to:
  /// **'Ideal Max % (IFRA)'**
  String get idealMaxIfra;

  /// No description provided for @safetyClassification.
  ///
  /// In en, this message translates to:
  /// **'SAFETY CLASSIFICATION'**
  String get safetyClassification;

  /// No description provided for @referencesNotes.
  ///
  /// In en, this message translates to:
  /// **'REFERENCES & NOTES'**
  String get referencesNotes;

  /// No description provided for @tgscLink.
  ///
  /// In en, this message translates to:
  /// **'TGSC Link'**
  String get tgscLink;

  /// No description provided for @perfumerNotes.
  ///
  /// In en, this message translates to:
  /// **'Perfumer Notes'**
  String get perfumerNotes;

  /// No description provided for @hazardFlammable.
  ///
  /// In en, this message translates to:
  /// **'Flammable'**
  String get hazardFlammable;

  /// No description provided for @hazardIrritant.
  ///
  /// In en, this message translates to:
  /// **'Irritant'**
  String get hazardIrritant;

  /// No description provided for @hazardHealth.
  ///
  /// In en, this message translates to:
  /// **'Health Hazard'**
  String get hazardHealth;

  /// No description provided for @hazardEnvironmental.
  ///
  /// In en, this message translates to:
  /// **'Environmental'**
  String get hazardEnvironmental;

  /// No description provided for @hazardCorrosive.
  ///
  /// In en, this message translates to:
  /// **'Corrosive'**
  String get hazardCorrosive;

  /// No description provided for @hazardAcuteToxic.
  ///
  /// In en, this message translates to:
  /// **'Acute Toxic'**
  String get hazardAcuteToxic;

  /// No description provided for @readyOilsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready Fragrance Oils'**
  String get readyOilsTitle;

  /// No description provided for @noReadyOilsYet.
  ///
  /// In en, this message translates to:
  /// **'No Fragrance Oils Yet'**
  String get noReadyOilsYet;

  /// No description provided for @tapPlusReadyOil.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your supplier fragrance oils.'**
  String get tapPlusReadyOil;

  /// No description provided for @addReadyOil.
  ///
  /// In en, this message translates to:
  /// **'Add Fragrance Oil'**
  String get addReadyOil;

  /// No description provided for @diluteAndBottle.
  ///
  /// In en, this message translates to:
  /// **'Dilute'**
  String get diluteAndBottle;

  /// No description provided for @agingTitle.
  ///
  /// In en, this message translates to:
  /// **'Aging & Batches'**
  String get agingTitle;

  /// No description provided for @maturation.
  ///
  /// In en, this message translates to:
  /// **'Maturation'**
  String get maturation;

  /// No description provided for @maceration.
  ///
  /// In en, this message translates to:
  /// **'Maceration'**
  String get maceration;

  /// No description provided for @noAgingBatches.
  ///
  /// In en, this message translates to:
  /// **'No Active Aging Batches'**
  String get noAgingBatches;

  /// No description provided for @noAgingBatchesMsg.
  ///
  /// In en, this message translates to:
  /// **'Compound a formula or dilute an FO to start tracking aging.'**
  String get noAgingBatchesMsg;

  /// No description provided for @maturationOil.
  ///
  /// In en, this message translates to:
  /// **'Maturation • Oil'**
  String get maturationOil;

  /// No description provided for @macerationPerfume.
  ///
  /// In en, this message translates to:
  /// **'Maceration • Perfume'**
  String get macerationPerfume;

  /// No description provided for @editBatch.
  ///
  /// In en, this message translates to:
  /// **'Edit Batch'**
  String get editBatch;

  /// No description provided for @logSensoryCheck.
  ///
  /// In en, this message translates to:
  /// **'Log Sensory Check'**
  String get logSensoryCheck;

  /// No description provided for @maturityTargetReached.
  ///
  /// In en, this message translates to:
  /// **'Maturity Target Reached!'**
  String get maturityTargetReached;

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days remaining'**
  String daysRemaining(int days);

  /// No description provided for @dayOfTarget.
  ///
  /// In en, this message translates to:
  /// **'Day {current} of {target}'**
  String dayOfTarget(int current, int target);

  /// No description provided for @labUtilitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab Utilities'**
  String get labUtilitiesTitle;

  /// No description provided for @appPreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'App preferences'**
  String get appPreferencesSection;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @labCalculatorsSection.
  ///
  /// In en, this message translates to:
  /// **'Lab calculators'**
  String get labCalculatorsSection;

  /// No description provided for @alcoholGaugingTitle.
  ///
  /// In en, this message translates to:
  /// **'Alcohol Gauging & Proof'**
  String get alcoholGaugingTitle;

  /// No description provided for @alcoholGaugingSub.
  ///
  /// In en, this message translates to:
  /// **'Dilute 96° to 80° or 70° with contraction factor'**
  String get alcoholGaugingSub;

  /// No description provided for @solventDensityTitle.
  ///
  /// In en, this message translates to:
  /// **'Solvent Density & Mass'**
  String get solventDensityTitle;

  /// No description provided for @solventDensitySub.
  ///
  /// In en, this message translates to:
  /// **'Convert ml to grams via DPG, TEC, IPM density'**
  String get solventDensitySub;

  /// No description provided for @ifraLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'IFRA 51st Amendment Limits'**
  String get ifraLimitsTitle;

  /// No description provided for @ifraLimitsSub.
  ///
  /// In en, this message translates to:
  /// **'Search all 263 standards & 302 natural extracts'**
  String get ifraLimitsSub;

  /// No description provided for @formulasBackupsSection.
  ///
  /// In en, this message translates to:
  /// **'Formulas & backups'**
  String get formulasBackupsSection;

  /// No description provided for @backupDatabaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup Database (JSON)'**
  String get backupDatabaseTitle;

  /// No description provided for @backupDatabaseSub.
  ///
  /// In en, this message translates to:
  /// **'Export formulas, raw materials & aging logs'**
  String get backupDatabaseSub;

  /// No description provided for @restoreDatabaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Database (JSON)'**
  String get restoreDatabaseTitle;

  /// No description provided for @restoreDatabaseSub.
  ///
  /// In en, this message translates to:
  /// **'Import a previously exported JSON lab backup'**
  String get restoreDatabaseSub;

  /// No description provided for @exportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Materials Catalog (CSV)'**
  String get exportCsvTitle;

  /// No description provided for @exportCsvSub.
  ///
  /// In en, this message translates to:
  /// **'Download spreadsheet for physical inventory binder'**
  String get exportCsvSub;

  /// No description provided for @restoreCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Complete'**
  String get restoreCompleteTitle;

  /// No description provided for @restoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Failed'**
  String get restoreFailedTitle;

  /// No description provided for @ifraLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'IFRA 51st Library'**
  String get ifraLibraryTitle;

  /// No description provided for @addBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addBtn;

  /// No description provided for @updateBtn.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateBtn;

  /// No description provided for @invalidQuantityTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Quantity'**
  String get invalidQuantityTitle;

  /// No description provided for @invalidQuantityMsg.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount greater than 0.'**
  String get invalidQuantityMsg;

  /// No description provided for @removeIngredientBtn.
  ///
  /// In en, this message translates to:
  /// **'Remove Ingredient'**
  String get removeIngredientBtn;

  /// No description provided for @removeIngredientTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\"?'**
  String removeIngredientTitle(String name);

  /// No description provided for @removeIngredientMsg.
  ///
  /// In en, this message translates to:
  /// **'This will remove this aroma chemical ingredient from this formula.'**
  String get removeIngredientMsg;

  /// No description provided for @dilutionShort.
  ///
  /// In en, this message translates to:
  /// **'{percent}% dilution'**
  String dilutionShort(String percent);

  /// No description provided for @ifraViolationShort.
  ///
  /// In en, this message translates to:
  /// **'IFRA Violation: {exposure}% > Max {max}%'**
  String ifraViolationShort(String exposure, String max);

  /// No description provided for @ifraSafeShort.
  ///
  /// In en, this message translates to:
  /// **'IFRA Safe ({cat}): {exposure}% (Max {max}%)'**
  String ifraSafeShort(String cat, String exposure, String max);

  /// No description provided for @ifraSafetyViolations.
  ///
  /// In en, this message translates to:
  /// **'IFRA Safety Violations'**
  String get ifraSafetyViolations;

  /// No description provided for @targetWithGrams.
  ///
  /// In en, this message translates to:
  /// **'Target: {grams} g'**
  String targetWithGrams(String grams);

  /// No description provided for @stockWithGrams.
  ///
  /// In en, this message translates to:
  /// **'Stock {grams} g'**
  String stockWithGrams(String grams);

  /// No description provided for @noteWithDilution.
  ///
  /// In en, this message translates to:
  /// **'{note} • {dilution}% • Stock {grams} g'**
  String noteWithDilution(String note, String dilution, String grams);

  /// No description provided for @setTargetBatchSize.
  ///
  /// In en, this message translates to:
  /// **'Set Target Batch Size'**
  String get setTargetBatchSize;

  /// No description provided for @gramsUnit.
  ///
  /// In en, this message translates to:
  /// **'grams'**
  String get gramsUnit;

  /// No description provided for @recordWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Weight: {name}'**
  String recordWeightTitle(String name);

  /// No description provided for @recordWeightMsg.
  ///
  /// In en, this message translates to:
  /// **'Target: {grams} g\nPlace beaker on scale, tare, and dispense material.'**
  String recordWeightMsg(String grams);

  /// No description provided for @recordScaleWeightBtn.
  ///
  /// In en, this message translates to:
  /// **'Record Scale Weight & Mark Done'**
  String get recordScaleWeightBtn;

  /// No description provided for @incompleteCompoundingTitle.
  ///
  /// In en, this message translates to:
  /// **'Incomplete Compounding'**
  String get incompleteCompoundingTitle;

  /// No description provided for @incompleteCompoundingMsg.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredient(s) have not been checked off on the scale. Finish compounding with only the recorded items and deduct their stock?'**
  String incompleteCompoundingMsg(int count);

  /// No description provided for @returnToScale.
  ///
  /// In en, this message translates to:
  /// **'Return to Scale'**
  String get returnToScale;

  /// No description provided for @finishAnyway.
  ///
  /// In en, this message translates to:
  /// **'Finish Anyway'**
  String get finishAnyway;

  /// No description provided for @dilutionProperties.
  ///
  /// In en, this message translates to:
  /// **'DILUTION & PROPERTIES'**
  String get dilutionProperties;

  /// No description provided for @dilutionRatio.
  ///
  /// In en, this message translates to:
  /// **'Dilution Ratio'**
  String get dilutionRatio;

  /// No description provided for @odorIntensity.
  ///
  /// In en, this message translates to:
  /// **'Odor Intensity'**
  String get odorIntensity;

  /// No description provided for @odorLifeBlotter.
  ///
  /// In en, this message translates to:
  /// **'Odor Life on Blotter'**
  String get odorLifeBlotter;

  /// No description provided for @specificGravity.
  ///
  /// In en, this message translates to:
  /// **'Specific Gravity'**
  String get specificGravity;

  /// No description provided for @ifraMaxUsage.
  ///
  /// In en, this message translates to:
  /// **'IFRA Max Usage'**
  String get ifraMaxUsage;

  /// No description provided for @inventoryCosts.
  ///
  /// In en, this message translates to:
  /// **'INVENTORY & COSTS'**
  String get inventoryCosts;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current Stock'**
  String get currentStock;

  /// No description provided for @inventoryValue.
  ///
  /// In en, this message translates to:
  /// **'Inventory Value'**
  String get inventoryValue;

  /// No description provided for @nomenclature.
  ///
  /// In en, this message translates to:
  /// **'NOMENCLATURE'**
  String get nomenclature;

  /// No description provided for @perfumerNotesSection.
  ///
  /// In en, this message translates to:
  /// **'PERFUMER NOTES'**
  String get perfumerNotesSection;

  /// No description provided for @editMaterialInfo.
  ///
  /// In en, this message translates to:
  /// **'Edit Material Information'**
  String get editMaterialInfo;

  /// No description provided for @deleteMaterial.
  ///
  /// In en, this message translates to:
  /// **'Delete Material'**
  String get deleteMaterial;

  /// No description provided for @deleteMaterialTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteMaterialTitle(String name);

  /// No description provided for @deleteMaterialMsg.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this raw material from your lab inventory. This cannot be undone.'**
  String get deleteMaterialMsg;

  /// No description provided for @ifraProfileSection.
  ///
  /// In en, this message translates to:
  /// **'IFRA 51ST AMENDMENT PROFILE'**
  String get ifraProfileSection;

  /// No description provided for @riskEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Risk Endpoint'**
  String get riskEndpoint;

  /// No description provided for @viewAll18Ifra.
  ///
  /// In en, this message translates to:
  /// **'View all 18 IFRA categories & notes'**
  String get viewAll18Ifra;

  /// No description provided for @naturalExtractNcs.
  ///
  /// In en, this message translates to:
  /// **'Natural Extract (NCS)'**
  String get naturalExtractNcs;

  /// No description provided for @regulatedConstituents.
  ///
  /// In en, this message translates to:
  /// **'Regulated Constituents'**
  String get regulatedConstituents;

  /// No description provided for @supplierLotLine.
  ///
  /// In en, this message translates to:
  /// **'Supplier: {supplier} • Lot: {lot}'**
  String supplierLotLine(String supplier, String lot);

  /// No description provided for @editReadyOil.
  ///
  /// In en, this message translates to:
  /// **'Edit Fragrance Oil'**
  String get editReadyOil;

  /// No description provided for @oilNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Oil Name Required'**
  String get oilNameRequired;

  /// No description provided for @oilNameRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name for the fragrance oil.'**
  String get oilNameRequiredMsg;

  /// No description provided for @deleteReadyOilTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteReadyOilTitle(String name);

  /// No description provided for @deleteReadyOilMsg.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this ready fragrance oil from your inventory. This cannot be undone.'**
  String get deleteReadyOilMsg;

  /// No description provided for @deleteReadyOilBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete Fragrance Oil'**
  String get deleteReadyOilBtn;

  /// No description provided for @oilInfoSection.
  ///
  /// In en, this message translates to:
  /// **'OIL INFORMATION'**
  String get oilInfoSection;

  /// No description provided for @oilNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Oil Name *'**
  String get oilNameLabel;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierLabel;

  /// No description provided for @lotBatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Lot / Batch #'**
  String get lotBatchLabel;

  /// No description provided for @inventoryDosageSection.
  ///
  /// In en, this message translates to:
  /// **'INVENTORY & DOSAGE'**
  String get inventoryDosageSection;

  /// No description provided for @stockGramsLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock (g)'**
  String get stockGramsLabel;

  /// No description provided for @recDosageLabel.
  ///
  /// In en, this message translates to:
  /// **'Rec. Dosage %'**
  String get recDosageLabel;

  /// No description provided for @costGramLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost / Gram (\$)'**
  String get costGramLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @foDilutionRecipe.
  ///
  /// In en, this message translates to:
  /// **'FO Dilution Recipe'**
  String get foDilutionRecipe;

  /// No description provided for @batchTargets.
  ///
  /// In en, this message translates to:
  /// **'Batch targets'**
  String get batchTargets;

  /// No description provided for @batchNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch Name'**
  String get batchNameLabel;

  /// No description provided for @totalFinishedWeight.
  ///
  /// In en, this message translates to:
  /// **'Total Finished Weight (g)'**
  String get totalFinishedWeight;

  /// No description provided for @concentrationPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Concentration (%)'**
  String get concentrationPercentLabel;

  /// No description provided for @distilledWaterLabel.
  ///
  /// In en, this message translates to:
  /// **'Distilled Water'**
  String get distilledWaterLabel;

  /// No description provided for @benchScaleRecipe.
  ///
  /// In en, this message translates to:
  /// **'Bench scale weigh-in recipe'**
  String get benchScaleRecipe;

  /// No description provided for @fragranceOilFo.
  ///
  /// In en, this message translates to:
  /// **'Fragrance Oil (FO)'**
  String get fragranceOilFo;

  /// No description provided for @perfumersAlcohol96.
  ///
  /// In en, this message translates to:
  /// **'Perfumer’s Alcohol 96°'**
  String get perfumersAlcohol96;

  /// No description provided for @distilledWater.
  ///
  /// In en, this message translates to:
  /// **'Distilled Water'**
  String get distilledWater;

  /// No description provided for @ofTotalSolution.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of total solution'**
  String ofTotalSolution(String percent);

  /// No description provided for @totalBatchWeight.
  ///
  /// In en, this message translates to:
  /// **'Total Batch Weight'**
  String get totalBatchWeight;

  /// No description provided for @startMaceration30d.
  ///
  /// In en, this message translates to:
  /// **'Start Maceration (30d)'**
  String get startMaceration30d;

  /// No description provided for @macerationStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Maceration Batch Started'**
  String get macerationStartedTitle;

  /// No description provided for @macerationStartedMsg.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch} created! Timer and aging evaluation schedule is now active in Aging & Batches.'**
  String macerationStartedMsg(String batch);

  /// No description provided for @greatBtn.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get greatBtn;

  /// No description provided for @batchConcLine.
  ///
  /// In en, this message translates to:
  /// **'Batch: {grams}g • Concentration: {conc}%'**
  String batchConcLine(String grams, String conc);

  /// No description provided for @editAgingBatch.
  ///
  /// In en, this message translates to:
  /// **'Edit Aging Batch'**
  String get editAgingBatch;

  /// No description provided for @batchDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'BATCH DETAILS'**
  String get batchDetailsSection;

  /// No description provided for @batchNameReqLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch Name *'**
  String get batchNameReqLabel;

  /// No description provided for @batchCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch Code'**
  String get batchCodeLabel;

  /// No description provided for @agingStageSection.
  ///
  /// In en, this message translates to:
  /// **'AGING STAGE'**
  String get agingStageSection;

  /// No description provided for @macerationPerfumeStage.
  ///
  /// In en, this message translates to:
  /// **'Maceration (Perfume)'**
  String get macerationPerfumeStage;

  /// No description provided for @maturationOilStage.
  ///
  /// In en, this message translates to:
  /// **'Maturation (Oil)'**
  String get maturationOilStage;

  /// No description provided for @parametersSection.
  ///
  /// In en, this message translates to:
  /// **'PARAMETERS'**
  String get parametersSection;

  /// No description provided for @targetDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Days'**
  String get targetDaysLabel;

  /// No description provided for @totalBatchGramsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Batch (g)'**
  String get totalBatchGramsLabel;

  /// No description provided for @markBatchCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark Batch as Completed'**
  String get markBatchCompleted;

  /// No description provided for @markBatchCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark Batch as Completed?'**
  String get markBatchCompletedTitle;

  /// No description provided for @markBatchCompletedMsg.
  ///
  /// In en, this message translates to:
  /// **'This will move this batch to completed aging history and conclude the maceration/maturation schedule.'**
  String get markBatchCompletedMsg;

  /// No description provided for @completeBatchBtn.
  ///
  /// In en, this message translates to:
  /// **'Complete Batch'**
  String get completeBatchBtn;

  /// No description provided for @deleteAgingBatchBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete Aging Batch'**
  String get deleteAgingBatchBtn;

  /// No description provided for @deleteAgingBatchMsg.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this aging batch and all its sensory evaluation records. This cannot be undone.'**
  String get deleteAgingBatchMsg;

  /// No description provided for @evaluationDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Evaluation: Day {day}'**
  String evaluationDayTitle(int day);

  /// No description provided for @visualClarity.
  ///
  /// In en, this message translates to:
  /// **'Visual clarity'**
  String get visualClarity;

  /// No description provided for @crystalClear.
  ///
  /// In en, this message translates to:
  /// **'Crystal Clear'**
  String get crystalClear;

  /// No description provided for @slightHaze.
  ///
  /// In en, this message translates to:
  /// **'Slight Haze'**
  String get slightHaze;

  /// No description provided for @sediment.
  ///
  /// In en, this message translates to:
  /// **'Sediment'**
  String get sediment;

  /// No description provided for @solutionColor.
  ///
  /// In en, this message translates to:
  /// **'Solution color'**
  String get solutionColor;

  /// No description provided for @sensoryMaturityScores.
  ///
  /// In en, this message translates to:
  /// **'Sensory maturity scores (1–5)'**
  String get sensoryMaturityScores;

  /// No description provided for @alcoholSoftness.
  ///
  /// In en, this message translates to:
  /// **'Alcohol Softness / Dissipation'**
  String get alcoholSoftness;

  /// No description provided for @blendBalanceHarmony.
  ///
  /// In en, this message translates to:
  /// **'Blend Balance & Harmony'**
  String get blendBalanceHarmony;

  /// No description provided for @chillFilteredQuestion.
  ///
  /// In en, this message translates to:
  /// **'Chill-Filtered Solution?'**
  String get chillFilteredQuestion;

  /// No description provided for @perfumerSensoryLog.
  ///
  /// In en, this message translates to:
  /// **'Perfumer sensory log'**
  String get perfumerSensoryLog;

  /// No description provided for @sensoryLogPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Top notes smoothing, drydown longevity, off-notes'**
  String get sensoryLogPlaceholder;

  /// No description provided for @targetCompoundBatch.
  ///
  /// In en, this message translates to:
  /// **'TARGET COMPOUND BATCH'**
  String get targetCompoundBatch;

  /// No description provided for @targetFinalVolumeMl.
  ///
  /// In en, this message translates to:
  /// **'Target Final Volume (ml)'**
  String get targetFinalVolumeMl;

  /// No description provided for @targetStrengthAbv.
  ///
  /// In en, this message translates to:
  /// **'Target Strength (% ABV / °)'**
  String get targetStrengthAbv;

  /// No description provided for @startingSpiritAbv.
  ///
  /// In en, this message translates to:
  /// **'Starting Spirit ABV (e.g. 96°)'**
  String get startingSpiritAbv;

  /// No description provided for @requiredQuantitiesContraction.
  ///
  /// In en, this message translates to:
  /// **'REQUIRED QUANTITIES (WITH CONTRACTION)'**
  String get requiredQuantitiesContraction;

  /// No description provided for @baseSpiritVolume.
  ///
  /// In en, this message translates to:
  /// **'Base Spirit Volume:'**
  String get baseSpiritVolume;

  /// No description provided for @distilledWaterVolume.
  ///
  /// In en, this message translates to:
  /// **'Distilled Water Volume:'**
  String get distilledWaterVolume;

  /// No description provided for @alcoholContractionNote.
  ///
  /// In en, this message translates to:
  /// **'Note: Water volume includes thermodynamic ethanol-water contraction compensation for ambient 20°C.'**
  String get alcoholContractionNote;

  /// No description provided for @selectSolvent.
  ///
  /// In en, this message translates to:
  /// **'Select solvent'**
  String get selectSolvent;

  /// No description provided for @mlToGrams.
  ///
  /// In en, this message translates to:
  /// **'ml → grams'**
  String get mlToGrams;

  /// No description provided for @gramsToMl.
  ///
  /// In en, this message translates to:
  /// **'grams → ml'**
  String get gramsToMl;

  /// No description provided for @inputVolumeMl.
  ///
  /// In en, this message translates to:
  /// **'Input Volume (ml)'**
  String get inputVolumeMl;

  /// No description provided for @inputMassGrams.
  ///
  /// In en, this message translates to:
  /// **'Input Mass (grams)'**
  String get inputMassGrams;

  /// No description provided for @calculatedValueDensity.
  ///
  /// In en, this message translates to:
  /// **'Calculated value (density {density} g/cm³)'**
  String calculatedValueDensity(String density);

  /// No description provided for @targetWeightScale.
  ///
  /// In en, this message translates to:
  /// **'Target Weight (Scale):'**
  String get targetWeightScale;

  /// No description provided for @volumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Volume:'**
  String get volumeLabel;

  /// No description provided for @standardsCount.
  ///
  /// In en, this message translates to:
  /// **'Standards ({count})'**
  String standardsCount(int count);

  /// No description provided for @naturalExtractsCount.
  ///
  /// In en, this message translates to:
  /// **'Natural Extracts ({count})'**
  String naturalExtractsCount(int count);

  /// No description provided for @searchStandardsHint.
  ///
  /// In en, this message translates to:
  /// **'Search {count} standards, CAS, synonym'**
  String searchStandardsHint(int count);

  /// No description provided for @searchNcsHint.
  ///
  /// In en, this message translates to:
  /// **'Search {count} essential oils, botanical, CAS'**
  String searchNcsHint(int count);

  /// No description provided for @restrictedFilter.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get restrictedFilter;

  /// No description provided for @prohibitedFilter.
  ///
  /// In en, this message translates to:
  /// **'Prohibited'**
  String get prohibitedFilter;

  /// No description provided for @specificationFilter.
  ///
  /// In en, this message translates to:
  /// **'Specification'**
  String get specificationFilter;

  /// No description provided for @noMatchingIfraStandards.
  ///
  /// In en, this message translates to:
  /// **'No matching IFRA standards'**
  String get noMatchingIfraStandards;

  /// No description provided for @noMatchingNaturalExtracts.
  ///
  /// In en, this message translates to:
  /// **'No matching natural extracts'**
  String get noMatchingNaturalExtracts;

  /// No description provided for @cat4Max.
  ///
  /// In en, this message translates to:
  /// **'Cat 4 max'**
  String get cat4Max;

  /// No description provided for @synonymsSection.
  ///
  /// In en, this message translates to:
  /// **'Synonyms'**
  String get synonymsSection;

  /// No description provided for @officialNotesSpecs.
  ///
  /// In en, this message translates to:
  /// **'Official Notes & Specifications'**
  String get officialNotesSpecs;

  /// No description provided for @all18IfraLimits.
  ///
  /// In en, this message translates to:
  /// **'All 18 IFRA Product Category Limits'**
  String get all18IfraLimits;

  /// No description provided for @ifraRegulatedConstituents.
  ///
  /// In en, this message translates to:
  /// **'IFRA-regulated constituents ({count})'**
  String ifraRegulatedConstituents(int count);

  /// No description provided for @deadlinesLine.
  ///
  /// In en, this message translates to:
  /// **'Deadlines — New: {newDate} • Existing: {existingDate}'**
  String deadlinesLine(String newDate, String existingDate);

  /// No description provided for @detailsBtn.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsBtn;

  /// No description provided for @agingBatchDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Details'**
  String get agingBatchDetailsTitle;

  /// No description provided for @elapsedTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Elapsed Time'**
  String get elapsedTimeLabel;

  /// No description provided for @remainingTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining Time'**
  String get remainingTimeLabel;

  /// No description provided for @alcoholUsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Alcohol Base'**
  String get alcoholUsedLabel;

  /// No description provided for @waterPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Water %'**
  String get waterPercentLabel;

  /// No description provided for @sensoryHistorySection.
  ///
  /// In en, this message translates to:
  /// **'SENSORY EVALUATIONS'**
  String get sensoryHistorySection;

  /// No description provided for @noEvaluationsYet.
  ///
  /// In en, this message translates to:
  /// **'No sensory checks logged yet.'**
  String get noEvaluationsYet;

  /// No description provided for @daysShortUnit.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String daysShortUnit(int days);

  /// No description provided for @odorProfilesSection.
  ///
  /// In en, this message translates to:
  /// **'ODOR PROFILES'**
  String get odorProfilesSection;

  /// No description provided for @selectOdorProfilesBtn.
  ///
  /// In en, this message translates to:
  /// **'Select or Add Odor Profiles'**
  String get selectOdorProfilesBtn;

  /// No description provided for @odorSchoolLabel.
  ///
  /// In en, this message translates to:
  /// **'Odor Classification'**
  String get odorSchoolLabel;

  /// No description provided for @addCustomOdorBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Custom'**
  String get addCustomOdorBtn;

  /// No description provided for @addCustomOdorTitle.
  ///
  /// In en, this message translates to:
  /// **'New Custom Odor Profile'**
  String get addCustomOdorTitle;

  /// No description provided for @odorProfileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile Name *'**
  String get odorProfileNameLabel;

  /// No description provided for @odorProfileDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get odorProfileDescLabel;

  /// No description provided for @chooseColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get chooseColorLabel;

  /// No description provided for @odorTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile Type'**
  String get odorTypeLabel;

  /// No description provided for @primaryOdorFamily.
  ///
  /// In en, this message translates to:
  /// **'Primary Family'**
  String get primaryOdorFamily;

  /// No description provided for @secondarySubProfile.
  ///
  /// In en, this message translates to:
  /// **'Sub-Profile of Existing'**
  String get secondarySubProfile;

  /// No description provided for @parentFamilyLabel.
  ///
  /// In en, this message translates to:
  /// **'Parent Primary Family'**
  String get parentFamilyLabel;

  /// No description provided for @searchOdorProfilesHint.
  ///
  /// In en, this message translates to:
  /// **'Search primary families & sub-profiles'**
  String get searchOdorProfilesHint;

  /// No description provided for @noOdorProfilesSelected.
  ///
  /// In en, this message translates to:
  /// **'No odor profiles assigned yet.'**
  String get noOdorProfilesSelected;

  /// No description provided for @formulaOdorProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Formula odor profile'**
  String get formulaOdorProfileTitle;

  /// No description provided for @subProfilesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a family to select or customize sub-profiles'**
  String get subProfilesHint;

  /// No description provided for @odorManagerTitle.
  ///
  /// In en, this message translates to:
  /// **'Odor Categories'**
  String get odorManagerTitle;

  /// No description provided for @manageOdorsBtn.
  ///
  /// In en, this message translates to:
  /// **'Manage / Import'**
  String get manageOdorsBtn;

  /// No description provided for @uploadOdorDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Odor Classification Data'**
  String get uploadOdorDataTitle;

  /// No description provided for @uploadOdorDataSub.
  ///
  /// In en, this message translates to:
  /// **'Upload your own JSON odor profiles file, or choose a preset list.'**
  String get uploadOdorDataSub;

  /// No description provided for @tapPickJsonFile.
  ///
  /// In en, this message translates to:
  /// **'Tap to pick a JSON file from device'**
  String get tapPickJsonFile;

  /// No description provided for @orChoosePresetReplace.
  ///
  /// In en, this message translates to:
  /// **'Or choose from preset lists (replaces current data)'**
  String get orChoosePresetReplace;

  /// No description provided for @loadPresetBtn.
  ///
  /// In en, this message translates to:
  /// **'Load List'**
  String get loadPresetBtn;

  /// No description provided for @disclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'These preset lists were compiled manually for reference and workflow convenience and may contain unintentional errors or custom interpretations. Company names belong to their respective owners and are used for identification only.'**
  String get disclaimerBody;

  /// No description provided for @totalCategoriesStat.
  ///
  /// In en, this message translates to:
  /// **'Total Categories'**
  String get totalCategoriesStat;

  /// No description provided for @totalProfilesStat.
  ///
  /// In en, this message translates to:
  /// **'Total Odor Profiles'**
  String get totalProfilesStat;

  /// No description provided for @linkedMaterialsStat.
  ///
  /// In en, this message translates to:
  /// **'Linked Materials'**
  String get linkedMaterialsStat;

  /// No description provided for @latestCategoryStat.
  ///
  /// In en, this message translates to:
  /// **'Latest Category'**
  String get latestCategoryStat;

  /// No description provided for @orderLabel.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get orderLabel;

  /// No description provided for @usageLabel.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get usageLabel;

  /// No description provided for @profilesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get profilesCountLabel;

  /// No description provided for @emptyOdorWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'No Odor Categories Yet'**
  String get emptyOdorWorkspaceTitle;

  /// No description provided for @emptyOdorWorkspaceSub.
  ///
  /// In en, this message translates to:
  /// **'Add your own custom primary/secondary profiles, upload a JSON file, or load a preset list.'**
  String get emptyOdorWorkspaceSub;

  /// No description provided for @addCategoryBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategoryBtn;

  /// No description provided for @importJsonOrPresetBtn.
  ///
  /// In en, this message translates to:
  /// **'Upload JSON / Presets'**
  String get importJsonOrPresetBtn;

  /// No description provided for @editOdorProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Odor Profile'**
  String get editOdorProfileTitle;

  /// No description provided for @confirmDeleteOdorTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String confirmDeleteOdorTitle(String name);

  /// No description provided for @confirmDeleteOdorMsg.
  ///
  /// In en, this message translates to:
  /// **'This will remove it from your active odor categories list.'**
  String get confirmDeleteOdorMsg;

  /// No description provided for @importSuccessMsg.
  ///
  /// In en, this message translates to:
  /// **'Loaded {categories} categories and {profiles} odor profiles.'**
  String importSuccessMsg(int categories, int profiles);

  /// No description provided for @importInvalidJsonMsg.
  ///
  /// In en, this message translates to:
  /// **'Could not read odor categories JSON file. Please check the format.'**
  String get importInvalidJsonMsg;

  /// No description provided for @odorCategoriesSummary.
  ///
  /// In en, this message translates to:
  /// **'{categories} categories • {profiles} profiles'**
  String odorCategoriesSummary(int categories, int profiles);

  /// No description provided for @searchOdorsShort.
  ///
  /// In en, this message translates to:
  /// **'Search odors...'**
  String get searchOdorsShort;

  /// No description provided for @tabCosting.
  ///
  /// In en, this message translates to:
  /// **'Costing'**
  String get tabCosting;

  /// No description provided for @costingTitle.
  ///
  /// In en, this message translates to:
  /// **'Costing & Pricing'**
  String get costingTitle;

  /// No description provided for @pricingDefaultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pricing & Density Defaults'**
  String get pricingDefaultsTitle;

  /// No description provided for @inventoryValuationTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab Inventory Valuation'**
  String get inventoryValuationTitle;

  /// No description provided for @materialsStockValue.
  ///
  /// In en, this message translates to:
  /// **'Raw Materials Value'**
  String get materialsStockValue;

  /// No description provided for @readyOilsStockValue.
  ///
  /// In en, this message translates to:
  /// **'Ready Oils Value'**
  String get readyOilsStockValue;

  /// No description provided for @totalLabStockValue.
  ///
  /// In en, this message translates to:
  /// **'Total Lab Stock Value'**
  String get totalLabStockValue;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @alcoholCostPerLiterLabel.
  ///
  /// In en, this message translates to:
  /// **'Alcohol Cost / L'**
  String get alcoholCostPerLiterLabel;

  /// No description provided for @alcoholDensityLabel.
  ///
  /// In en, this message translates to:
  /// **'Alcohol Density (g/ml)'**
  String get alcoholDensityLabel;

  /// No description provided for @solventCostPerGramLabel.
  ///
  /// In en, this message translates to:
  /// **'Solvent Cost / g'**
  String get solventCostPerGramLabel;

  /// No description provided for @oilDensityFallbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Oil Density (g/ml)'**
  String get oilDensityFallbackLabel;

  /// No description provided for @packagingDefaultsSection.
  ///
  /// In en, this message translates to:
  /// **'PACKAGING DEFAULTS (BOTTLE + CAP + BOX)'**
  String get packagingDefaultsSection;

  /// No description provided for @defaultPricingRuleLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Pricing Rule'**
  String get defaultPricingRuleLabel;

  /// No description provided for @multiplierModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Multiplier ×'**
  String get multiplierModeLabel;

  /// No description provided for @marginModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Margin %'**
  String get marginModeLabel;

  /// No description provided for @multiplierValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost Multiplier (×)'**
  String get multiplierValueLabel;

  /// No description provided for @marginPercentValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Gross Margin (%)'**
  String get marginPercentValueLabel;

  /// No description provided for @concentrateCostPerGramLabel.
  ///
  /// In en, this message translates to:
  /// **'Concentrate / g'**
  String get concentrateCostPerGramLabel;

  /// No description provided for @concentrateCostPer100gLabel.
  ///
  /// In en, this message translates to:
  /// **'Concentrate / 100g'**
  String get concentrateCostPer100gLabel;

  /// No description provided for @unpricedWarningBanner.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredient(s) missing price'**
  String unpricedWarningBanner(int count);

  /// No description provided for @alcoholNotPricedNote.
  ///
  /// In en, this message translates to:
  /// **'Alcohol cost is set to 0. Configure it in Pricing Settings for full COGS.'**
  String get alcoholNotPricedNote;

  /// No description provided for @concentrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Concentration %'**
  String get concentrationLabel;

  /// No description provided for @oilDensityLabel.
  ///
  /// In en, this message translates to:
  /// **'Oil Density (g/ml)'**
  String get oilDensityLabel;

  /// No description provided for @resetAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get resetAutoLabel;

  /// No description provided for @bottleSizeCol.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get bottleSizeCol;

  /// No description provided for @oilCostCol.
  ///
  /// In en, this message translates to:
  /// **'Oil'**
  String get oilCostCol;

  /// No description provided for @alcoholPackagingCol.
  ///
  /// In en, this message translates to:
  /// **'Alc + Pkg'**
  String get alcoholPackagingCol;

  /// No description provided for @netCostCol.
  ///
  /// In en, this message translates to:
  /// **'Net Cost'**
  String get netCostCol;

  /// No description provided for @sellingPriceCol.
  ///
  /// In en, this message translates to:
  /// **'Selling'**
  String get sellingPriceCol;

  /// No description provided for @netProfitCol.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get netProfitCol;

  /// No description provided for @saveCustomPricingBtn.
  ///
  /// In en, this message translates to:
  /// **'Save Custom Pricing'**
  String get saveCustomPricingBtn;

  /// No description provided for @resetToLabDefaultsBtn.
  ///
  /// In en, this message translates to:
  /// **'Reset to Lab Defaults'**
  String get resetToLabDefaultsBtn;

  /// No description provided for @savePriceSnapshotBtn.
  ///
  /// In en, this message translates to:
  /// **'Save Price Snapshot'**
  String get savePriceSnapshotBtn;

  /// No description provided for @snapshotSavedDelta.
  ///
  /// In en, this message translates to:
  /// **'Saved: {price} ({delta})'**
  String snapshotSavedDelta(String price, String delta);

  /// No description provided for @customOverridesBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customOverridesBadge;

  /// No description provided for @productionCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Production Cost'**
  String get productionCostLabel;

  /// No description provided for @unpricedItemsSuffix.
  ///
  /// In en, this message translates to:
  /// **'(+{count} unpriced)'**
  String unpricedItemsSuffix(int count);

  /// No description provided for @costPerGramWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Cost per Gram ({currency})'**
  String costPerGramWithCurrency(String currency);

  /// No description provided for @costGramLabelWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Cost / Gram ({currency})'**
  String costGramLabelWithCurrency(String currency);

  /// No description provided for @bottleMlLabel.
  ///
  /// In en, this message translates to:
  /// **'{size} ml'**
  String bottleMlLabel(int size);

  /// No description provided for @packagingCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get packagingCostLabel;

  /// No description provided for @alcoholAndSolventSection.
  ///
  /// In en, this message translates to:
  /// **'ALCOHOL & SOLVENT'**
  String get alcoholAndSolventSection;

  /// No description provided for @pricingRuleSection.
  ///
  /// In en, this message translates to:
  /// **'PRICING RULE'**
  String get pricingRuleSection;

  /// No description provided for @bottlePricingSection.
  ///
  /// In en, this message translates to:
  /// **'BOTTLE PRICING (10 / 30 / 50 / 100 ML)'**
  String get bottlePricingSection;

  /// No description provided for @searchCostingHint.
  ///
  /// In en, this message translates to:
  /// **'Search formulas or ready oils'**
  String get searchCostingHint;

  /// No description provided for @noCostingItemsYet.
  ///
  /// In en, this message translates to:
  /// **'No Fragrances to Cost Yet'**
  String get noCostingItemsYet;

  /// No description provided for @itemsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCountLabel(int count);

  /// No description provided for @bottleWeightsBreakdown.
  ///
  /// In en, this message translates to:
  /// **'‎{oilGrams} g oil • ‎{alcoholGrams} g alc'**
  String bottleWeightsBreakdown(String oilGrams, String alcoholGrams);

  /// No description provided for @bottleWeightsWithWater.
  ///
  /// In en, this message translates to:
  /// **'‎{oilGrams} g oil • ‎{alcoholGrams} g alc • ‎{waterGrams} g water'**
  String bottleWeightsWithWater(
    String oilGrams,
    String alcoholGrams,
    String waterGrams,
  );

  /// No description provided for @hiddenCasReference.
  ///
  /// In en, this message translates to:
  /// **'Hidden CAS Reference ({count})'**
  String hiddenCasReference(String count);

  /// No description provided for @typeCasAutoFillHint.
  ///
  /// In en, this message translates to:
  /// **'Type CAS number to auto-fill Ideal Max & Safety'**
  String get typeCasAutoFillHint;

  /// No description provided for @noEntryFoundForCas.
  ///
  /// In en, this message translates to:
  /// **'No entry found for {cas}'**
  String noEntryFoundForCas(String cas);

  /// No description provided for @ifraGuideMaxMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'IFRA 51st & Guide Max Match'**
  String get ifraGuideMaxMatchTitle;

  /// No description provided for @typeNameOrCasHint.
  ///
  /// In en, this message translates to:
  /// **'Type name or CAS to auto-match IFRA & Materials DB'**
  String get typeNameOrCasHint;

  /// No description provided for @applyLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyLabel;

  /// No description provided for @catNatural.
  ///
  /// In en, this message translates to:
  /// **'Natural'**
  String get catNatural;

  /// No description provided for @catSynthetic.
  ///
  /// In en, this message translates to:
  /// **'Synthetic'**
  String get catSynthetic;

  /// No description provided for @catEssentialOil.
  ///
  /// In en, this message translates to:
  /// **'Essential Oil'**
  String get catEssentialOil;

  /// No description provided for @catAbsolute.
  ///
  /// In en, this message translates to:
  /// **'Absolute'**
  String get catAbsolute;

  /// No description provided for @catIsolate.
  ///
  /// In en, this message translates to:
  /// **'Isolate'**
  String get catIsolate;

  /// No description provided for @catMix.
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get catMix;

  /// No description provided for @catSolvent.
  ///
  /// In en, this message translates to:
  /// **'Solvent'**
  String get catSolvent;

  /// No description provided for @ghsFlammable.
  ///
  /// In en, this message translates to:
  /// **'FLAMMABLE'**
  String get ghsFlammable;

  /// No description provided for @ghsIrritant.
  ///
  /// In en, this message translates to:
  /// **'IRRITANT'**
  String get ghsIrritant;

  /// No description provided for @ghsToxic.
  ///
  /// In en, this message translates to:
  /// **'TOXIC'**
  String get ghsToxic;

  /// No description provided for @ghsCorrosive.
  ///
  /// In en, this message translates to:
  /// **'CORROSIVE'**
  String get ghsCorrosive;

  /// No description provided for @ghsEnvironmental.
  ///
  /// In en, this message translates to:
  /// **'ENVIRONMENTAL'**
  String get ghsEnvironmental;

  /// No description provided for @ghsHealthHazard.
  ///
  /// In en, this message translates to:
  /// **'HEALTH HAZARD'**
  String get ghsHealthHazard;

  /// No description provided for @ghsOxidizer.
  ///
  /// In en, this message translates to:
  /// **'OXIDIZER'**
  String get ghsOxidizer;

  /// No description provided for @ghsExplosive.
  ///
  /// In en, this message translates to:
  /// **'EXPLOSIVE'**
  String get ghsExplosive;

  /// No description provided for @ghsCompressedGas.
  ///
  /// In en, this message translates to:
  /// **'COMPRESSED GAS'**
  String get ghsCompressedGas;

  /// No description provided for @gramUnitShort.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gramUnitShort;

  /// No description provided for @exportFormulaPdf.
  ///
  /// In en, this message translates to:
  /// **'Export / Print PDF'**
  String get exportFormulaPdf;

  /// No description provided for @ifraCat1Desc.
  ///
  /// In en, this message translates to:
  /// **'Cat 1 · Lip & Oral'**
  String get ifraCat1Desc;

  /// No description provided for @ifraCat2Desc.
  ///
  /// In en, this message translates to:
  /// **'Cat 2 · Deodorants'**
  String get ifraCat2Desc;

  /// No description provided for @ifraCat3Desc.
  ///
  /// In en, this message translates to:
  /// **'Cat 3 · Face / Shaved Skin'**
  String get ifraCat3Desc;

  /// No description provided for @ifraCat4Desc.
  ///
  /// In en, this message translates to:
  /// **'Cat 4 · Fine Fragrance'**
  String get ifraCat4Desc;

  /// No description provided for @ifraCat5ADesc.
  ///
  /// In en, this message translates to:
  /// **'Cat 5A · Body Lotion'**
  String get ifraCat5ADesc;

  /// No description provided for @ifraCat9Desc.
  ///
  /// In en, this message translates to:
  /// **'Cat 9 · Soap / Rinse-Off'**
  String get ifraCat9Desc;

  /// No description provided for @ifraCat10ADesc.
  ///
  /// In en, this message translates to:
  /// **'Cat 10A · Diffusers / Home'**
  String get ifraCat10ADesc;

  /// No description provided for @ifraCat12Desc.
  ///
  /// In en, this message translates to:
  /// **'Cat 12 · Candles / Air Care'**
  String get ifraCat12Desc;

  /// No description provided for @ifra51stProhibited.
  ///
  /// In en, this message translates to:
  /// **'IFRA 51st PROHIBITED'**
  String get ifra51stProhibited;

  /// No description provided for @bottleQrLabel.
  ///
  /// In en, this message translates to:
  /// **'Bottle QR Label'**
  String get bottleQrLabel;

  /// No description provided for @compareFormulas.
  ///
  /// In en, this message translates to:
  /// **'Compare Formulas'**
  String get compareFormulas;

  /// No description provided for @normalizeTo1000Ppt.
  ///
  /// In en, this message translates to:
  /// **'Normalize to 1,000 ppt'**
  String get normalizeTo1000Ppt;

  /// No description provided for @smartPasteIngredients.
  ///
  /// In en, this message translates to:
  /// **'Smart Paste Ingredients'**
  String get smartPasteIngredients;

  /// No description provided for @saveAsReusableAccord.
  ///
  /// In en, this message translates to:
  /// **'Save as Reusable Accord'**
  String get saveAsReusableAccord;

  /// No description provided for @insertSavedAccord.
  ///
  /// In en, this message translates to:
  /// **'Insert Saved Accord'**
  String get insertSavedAccord;

  /// No description provided for @blotterLongevityTimer.
  ///
  /// In en, this message translates to:
  /// **'Blotter Longevity Timer'**
  String get blotterLongevityTimer;

  /// No description provided for @accordPartsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} ({count} parts)'**
  String accordPartsTitle(String name, String count);

  /// No description provided for @explodeAccordIntoMaterials.
  ///
  /// In en, this message translates to:
  /// **'Explode Accord into Raw Materials'**
  String get explodeAccordIntoMaterials;

  /// No description provided for @editAccordQuantity.
  ///
  /// In en, this message translates to:
  /// **'Edit Accord Quantity'**
  String get editAccordQuantity;

  /// No description provided for @accordSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} Accord'**
  String accordSuffix(String name);

  /// No description provided for @formulaNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Formula Name'**
  String get formulaNamePlaceholder;

  /// No description provided for @versionModTagPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Version / Mod Tag'**
  String get versionModTagPlaceholder;

  /// No description provided for @stabilitySchiffTitle.
  ///
  /// In en, this message translates to:
  /// **'Schiff Base & Browning Risk'**
  String get stabilitySchiffTitle;

  /// No description provided for @stabilitySchiffDetail.
  ///
  /// In en, this message translates to:
  /// **'Vanillin/aldehydes combined with Methyl Anthranilate or Indole can darken significantly over maceration.'**
  String get stabilitySchiffDetail;

  /// No description provided for @stabilityVanillinTitle.
  ///
  /// In en, this message translates to:
  /// **'High Vanillin Color Shift'**
  String get stabilityVanillinTitle;

  /// No description provided for @stabilityVanillinDetail.
  ///
  /// In en, this message translates to:
  /// **'Over 8% neat vanillin/ethyl vanillin can turn amber/brown in UV light; store in amber glass.'**
  String get stabilityVanillinDetail;

  /// No description provided for @stabilityAldehydeTitle.
  ///
  /// In en, this message translates to:
  /// **'Aldehyde Oxidation Advisory'**
  String get stabilityAldehydeTitle;

  /// No description provided for @stabilityAldehydeDetail.
  ///
  /// In en, this message translates to:
  /// **'Significant aldehyde/citral load without BHT or Tocopherol; keep chilled and nitrogen-blanketed if possible.'**
  String get stabilityAldehydeDetail;

  /// No description provided for @stabilityCloudinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Potential Cloudiness at Low Strength'**
  String get stabilityCloudinessTitle;

  /// No description provided for @stabilityCloudinessDetail.
  ///
  /// In en, this message translates to:
  /// **'High terpene/citrus ratio (>25%) in <12% concentration may haze if water is added; chill-filter before bottling.'**
  String get stabilityCloudinessDetail;

  /// No description provided for @benchIfraWarningContent.
  ///
  /// In en, this message translates to:
  /// **'This formula contains {violations} restricted ingredient(s) exceeding safe limits at {conc}% concentration.\n\nProceed only if compounding for technical evaluation or blotter testing.'**
  String benchIfraWarningContent(String violations, String conc);

  /// No description provided for @batchMassColon.
  ///
  /// In en, this message translates to:
  /// **'Batch Mass:'**
  String get batchMassColon;

  /// No description provided for @requiredMaterialsCount.
  ///
  /// In en, this message translates to:
  /// **'REQUIRED MATERIALS ({count})'**
  String requiredMaterialsCount(String count);

  /// No description provided for @lowStockCount.
  ///
  /// In en, this message translates to:
  /// **'{count} low stock'**
  String lowStockCount(String count);

  /// No description provided for @dilutionStockLine.
  ///
  /// In en, this message translates to:
  /// **'{dilution}% · Stock {stock} g'**
  String dilutionStockLine(String dilution, String stock);

  /// No description provided for @startCompoundingMass.
  ///
  /// In en, this message translates to:
  /// **'Start Compounding ({grams}g)'**
  String startCompoundingMass(String grams);

  /// No description provided for @stepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get stepLabel;

  /// No description provided for @noteStepTag.
  ///
  /// In en, this message translates to:
  /// **'{note} · #{index}'**
  String noteStepTag(String note, String index);

  /// No description provided for @prepListBtn.
  ///
  /// In en, this message translates to:
  /// **'Prep List'**
  String get prepListBtn;

  /// No description provided for @dilutionStockDetail.
  ///
  /// In en, this message translates to:
  /// **'{dilution}% dilution · Stock: {stock} g'**
  String dilutionStockDetail(String dilution, String stock);

  /// No description provided for @targetVolumeDensity.
  ///
  /// In en, this message translates to:
  /// **'TARGET VOLUME (d={density})'**
  String targetVolumeDensity(String density);

  /// No description provided for @targetWeightHeader.
  ///
  /// In en, this message translates to:
  /// **'TARGET WEIGHT'**
  String get targetWeightHeader;

  /// No description provided for @switchToGrams.
  ///
  /// In en, this message translates to:
  /// **'Switch to g'**
  String get switchToGrams;

  /// No description provided for @tapForMl.
  ///
  /// In en, this message translates to:
  /// **'Tap for ml'**
  String get tapForMl;

  /// No description provided for @doneNextMaterial.
  ///
  /// In en, this message translates to:
  /// **'Done · Next Material'**
  String get doneNextMaterial;

  /// No description provided for @previousStepBtn.
  ///
  /// In en, this message translates to:
  /// **'← Previous'**
  String get previousStepBtn;

  /// No description provided for @skipStepBtn.
  ///
  /// In en, this message translates to:
  /// **'Skip →'**
  String get skipStepBtn;

  /// No description provided for @batchWithNumber.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch}'**
  String batchWithNumber(String batch);

  /// No description provided for @yieldWeighedLabel.
  ///
  /// In en, this message translates to:
  /// **'YIELD WEIGHED'**
  String get yieldWeighedLabel;

  /// No description provided for @agingStageLabel.
  ///
  /// In en, this message translates to:
  /// **'AGING STAGE'**
  String get agingStageLabel;

  /// No description provided for @maturation14dValue.
  ///
  /// In en, this message translates to:
  /// **'Maturation (14d)'**
  String get maturation14dValue;

  /// No description provided for @inventoryLabel.
  ///
  /// In en, this message translates to:
  /// **'INVENTORY'**
  String get inventoryLabel;

  /// No description provided for @deductedCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count} Deducted'**
  String deductedCountValue(String count);

  /// No description provided for @stockDeductionSummary.
  ///
  /// In en, this message translates to:
  /// **'STOCK DEDUCTION SUMMARY'**
  String get stockDeductionSummary;

  /// No description provided for @deductedGramsLine.
  ///
  /// In en, this message translates to:
  /// **'Deducted: {grams} g'**
  String deductedGramsLine(String grams);

  /// No description provided for @gramsLeftShort.
  ///
  /// In en, this message translates to:
  /// **'{grams} g left'**
  String gramsLeftShort(String grams);

  /// No description provided for @depletedDeficit.
  ///
  /// In en, this message translates to:
  /// **'Depleted Deficit'**
  String get depletedDeficit;

  /// No description provided for @lowStockAlert.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alert'**
  String get lowStockAlert;

  /// No description provided for @exportLabBatchSheetBtn.
  ///
  /// In en, this message translates to:
  /// **'Export Lab Batch Sheet (Print / Share)'**
  String get exportLabBatchSheetBtn;

  /// No description provided for @calcMacerationBtn.
  ///
  /// In en, this message translates to:
  /// **'Calculate Alcohol & Water for Maceration (g)'**
  String get calcMacerationBtn;

  /// No description provided for @dilutionMakerTitle.
  ///
  /// In en, this message translates to:
  /// **'Dilution Maker'**
  String get dilutionMakerTitle;

  /// No description provided for @dilutionMakerSub.
  ///
  /// In en, this message translates to:
  /// **'Prepare 10% / 1% dilutions & deduct stock'**
  String get dilutionMakerSub;

  /// No description provided for @macerationDilutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Maceration Dilution (g)'**
  String get macerationDilutionTitle;

  /// No description provided for @macerationDilutionSub.
  ///
  /// In en, this message translates to:
  /// **'Compute exact alcohol & water grams (w/w%)'**
  String get macerationDilutionSub;

  /// No description provided for @blotterTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Blotter Longevity Timer'**
  String get blotterTimerTitle;

  /// No description provided for @blotterTimerSub.
  ///
  /// In en, this message translates to:
  /// **'Track Top, Heart, Base & Drydown evolution'**
  String get blotterTimerSub;

  /// No description provided for @savedAccordsLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Accords Library'**
  String get savedAccordsLibraryTitle;

  /// No description provided for @savedAccordsLibrarySub.
  ///
  /// In en, this message translates to:
  /// **'Manage reusable accords & sub-formulas'**
  String get savedAccordsLibrarySub;

  /// No description provided for @exportExcelTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Excel (.xlsx)'**
  String get exportExcelTitle;

  /// No description provided for @exportExcelSub.
  ///
  /// In en, this message translates to:
  /// **'Materials inventory & costing workbook'**
  String get exportExcelSub;

  /// No description provided for @exportZipBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Export ZIP Backup'**
  String get exportZipBackupTitle;

  /// No description provided for @exportZipBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Compressed full database archive (.zip)'**
  String get exportZipBackupSub;

  /// No description provided for @lowStockShoppingListTitle.
  ///
  /// In en, this message translates to:
  /// **'Low-Stock Shopping List'**
  String get lowStockShoppingListTitle;

  /// No description provided for @lowStockShoppingListSub.
  ///
  /// In en, this message translates to:
  /// **'View & share materials below threshold'**
  String get lowStockShoppingListSub;

  /// No description provided for @biometricAppLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric App Lock'**
  String get biometricAppLockTitle;

  /// No description provided for @biometricsUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometrics Unavailable'**
  String get biometricsUnavailableTitle;

  /// No description provided for @biometricsUnavailableMsg.
  ///
  /// In en, this message translates to:
  /// **'No biometric hardware or passcode lock is configured on this device.'**
  String get biometricsUnavailableMsg;

  /// No description provided for @enableBiometricLockReason.
  ///
  /// In en, this message translates to:
  /// **'Enable Biometric App Lock'**
  String get enableBiometricLockReason;

  /// No description provided for @noRawMaterialsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No raw materials available.'**
  String get noRawMaterialsAvailable;

  /// No description provided for @sourceMaterialWithDilution.
  ///
  /// In en, this message translates to:
  /// **'SOURCE MATERIAL ({dilution}%)'**
  String sourceMaterialWithDilution(String dilution);

  /// No description provided for @stockColonGrams.
  ///
  /// In en, this message translates to:
  /// **'Stock: {grams} g'**
  String stockColonGrams(String grams);

  /// No description provided for @targetConcentrationPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Concentration %'**
  String get targetConcentrationPercentLabel;

  /// No description provided for @totalDilutionBatchWeightG.
  ///
  /// In en, this message translates to:
  /// **'Total Dilution Batch Weight (g)'**
  String get totalDilutionBatchWeightG;

  /// No description provided for @carrierSolventLabel.
  ///
  /// In en, this message translates to:
  /// **'Carrier / Solvent'**
  String get carrierSolventLabel;

  /// No description provided for @weighOnScaleHeader.
  ///
  /// In en, this message translates to:
  /// **'WEIGH ON SCALE'**
  String get weighOnScaleHeader;

  /// No description provided for @dilutionSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Dilution Saved'**
  String get dilutionSavedTitle;

  /// No description provided for @dilutionSavedMsg.
  ///
  /// In en, this message translates to:
  /// **'Used {used} g of {name} + {solventGrams} g {solvent}.\nAdded {batch} g to diluted stock.'**
  String dilutionSavedMsg(
    String used,
    String name,
    String solventGrams,
    String solvent,
    String batch,
  );

  /// No description provided for @mixDilutionUpdateStockBtn.
  ///
  /// In en, this message translates to:
  /// **'Mix Dilution & Update Stock'**
  String get mixDilutionUpdateStockBtn;

  /// No description provided for @actualConcentrateOnScale.
  ///
  /// In en, this message translates to:
  /// **'Actual Concentrate Oil on Scale (g)'**
  String get actualConcentrateOnScale;

  /// No description provided for @targetStrengthWw.
  ///
  /// In en, this message translates to:
  /// **'Target Strength % (w/w)'**
  String get targetStrengthWw;

  /// No description provided for @distilledWaterWw.
  ///
  /// In en, this message translates to:
  /// **'Distilled Water % (w/w)'**
  String get distilledWaterWw;

  /// No description provided for @addOnScaleGramsHeader.
  ///
  /// In en, this message translates to:
  /// **'ADD ON SCALE (GRAMS)'**
  String get addOnScaleGramsHeader;

  /// No description provided for @totalFinishedBatch.
  ///
  /// In en, this message translates to:
  /// **'Total Finished Batch'**
  String get totalFinishedBatch;

  /// No description provided for @blotterTopNotesStage.
  ///
  /// In en, this message translates to:
  /// **'Top Notes (0–15 min)'**
  String get blotterTopNotesStage;

  /// No description provided for @blotterHeartNotesStage.
  ///
  /// In en, this message translates to:
  /// **'Heart Notes (15m–4h)'**
  String get blotterHeartNotesStage;

  /// No description provided for @blotterBaseNotesStage.
  ///
  /// In en, this message translates to:
  /// **'Base Notes (4h–12h)'**
  String get blotterBaseNotesStage;

  /// No description provided for @blotterDeepDrydownStage.
  ///
  /// In en, this message translates to:
  /// **'Deep Drydown (12h+)'**
  String get blotterDeepDrydownStage;

  /// No description provided for @blotterWithName.
  ///
  /// In en, this message translates to:
  /// **'Blotter: {name}'**
  String blotterWithName(String name);

  /// No description provided for @pauseLabel.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// No description provided for @startStripLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Strip'**
  String get startStripLabel;

  /// No description provided for @resetLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetLabel;

  /// No description provided for @remind30mBtn.
  ///
  /// In en, this message translates to:
  /// **'Remind @ 30m'**
  String get remind30mBtn;

  /// No description provided for @remind4hBtn.
  ///
  /// In en, this message translates to:
  /// **'Remind @ 4h'**
  String get remind4hBtn;

  /// No description provided for @blotterHeartCheck30m.
  ///
  /// In en, this message translates to:
  /// **'{name} Heart Check (30m)'**
  String blotterHeartCheck30m(String name);

  /// No description provided for @blotterBaseCheck4h.
  ///
  /// In en, this message translates to:
  /// **'{name} Base Check (4h)'**
  String blotterBaseCheck4h(String name);

  /// No description provided for @blotterLogPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Log projection, drydown, character...'**
  String get blotterLogPlaceholder;

  /// No description provided for @logBtn.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get logBtn;

  /// No description provided for @blotterGenericName.
  ///
  /// In en, this message translates to:
  /// **'Blotter'**
  String get blotterGenericName;

  /// No description provided for @savedAccordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Accords'**
  String get savedAccordsTitle;

  /// No description provided for @noSavedAccordsMsg.
  ///
  /// In en, this message translates to:
  /// **'No saved accords yet.\nOpen any formula -> \"...\" -> \"Save as Reusable Accord\".'**
  String get noSavedAccordsMsg;

  /// No description provided for @accordMatsPpt.
  ///
  /// In en, this message translates to:
  /// **'{count} mats · {ppt} ppt'**
  String accordMatsPpt(String count, String ppt);

  /// No description provided for @insertAccordBtn.
  ///
  /// In en, this message translates to:
  /// **'Insert Accord'**
  String get insertAccordBtn;

  /// No description provided for @insertAndExplodeBtn.
  ///
  /// In en, this message translates to:
  /// **'Insert & Explode'**
  String get insertAndExplodeBtn;

  /// No description provided for @targetPptInFormulaTitle.
  ///
  /// In en, this message translates to:
  /// **'Target PPT in Formula'**
  String get targetPptInFormulaTitle;

  /// No description provided for @insertBtn.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get insertBtn;

  /// No description provided for @smartFormulaPasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Formula Paste'**
  String get smartFormulaPasteTitle;

  /// No description provided for @smartPasteInstructions.
  ///
  /// In en, this message translates to:
  /// **'Paste lines like: \"Bergamot 120\" or \"Ambroxan 10%: 45\"'**
  String get smartPasteInstructions;

  /// No description provided for @parsedMatchesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Parsed matches will appear here'**
  String get parsedMatchesEmpty;

  /// No description provided for @unmatchedMaterialName.
  ///
  /// In en, this message translates to:
  /// **'Unmatched: {name}'**
  String unmatchedMaterialName(String name);

  /// No description provided for @smartPasteInputMeta.
  ///
  /// In en, this message translates to:
  /// **'Input: \"{name}\" · {dilution}%'**
  String smartPasteInputMeta(String name, String dilution);

  /// No description provided for @addMatchedIngredientsBtn.
  ///
  /// In en, this message translates to:
  /// **'Add {count} Matched Ingredient(s)'**
  String addMatchedIngredientsBtn(String count);

  /// No description provided for @needTwoFormulasToCompare.
  ///
  /// In en, this message translates to:
  /// **'Create at least 2 formulas to compare.'**
  String get needTwoFormulasToCompare;

  /// No description provided for @compareBaseBadge.
  ///
  /// In en, this message translates to:
  /// **'BASE'**
  String get compareBaseBadge;

  /// No description provided for @compareWithDropdown.
  ///
  /// In en, this message translates to:
  /// **'COMPARE WITH ▾'**
  String get compareWithDropdown;

  /// No description provided for @topLabel.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get topLabel;

  /// No description provided for @heartLabel.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get heartLabel;

  /// No description provided for @baseLabel.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get baseLabel;

  /// No description provided for @ingredientPptDiffHeader.
  ///
  /// In en, this message translates to:
  /// **'INGREDIENT PPT DIFF'**
  String get ingredientPptDiffHeader;

  /// No description provided for @noCasLabel.
  ///
  /// In en, this message translates to:
  /// **'No CAS'**
  String get noCasLabel;

  /// No description provided for @lowStockShareHeader.
  ///
  /// In en, this message translates to:
  /// **'Perfumer Lab — Low Stock (<={threshold} g)'**
  String lowStockShareHeader(String threshold);

  /// No description provided for @rawMaterialsRestockSubject.
  ///
  /// In en, this message translates to:
  /// **'Raw Materials Restock List'**
  String get rawMaterialsRestockSubject;

  /// No description provided for @thresholdLeGrams.
  ///
  /// In en, this message translates to:
  /// **'<= {grams} g'**
  String thresholdLeGrams(String grams);

  /// No description provided for @allMaterialsAboveThreshold.
  ///
  /// In en, this message translates to:
  /// **'All materials are above {grams} g.'**
  String allMaterialsAboveThreshold(String grams);

  /// No description provided for @casWithNumber.
  ///
  /// In en, this message translates to:
  /// **'CAS {cas}'**
  String casWithNumber(String cas);

  /// No description provided for @printShareLabelPdfBtn.
  ///
  /// In en, this message translates to:
  /// **'Print / Share Label PDF'**
  String get printShareLabelPdfBtn;

  /// No description provided for @scanBottleBatchQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Bottle / Batch QR'**
  String get scanBottleBatchQrTitle;

  /// No description provided for @pointCameraQrHint.
  ///
  /// In en, this message translates to:
  /// **'Point camera at a Perfumer Lab QR label or material barcode'**
  String get pointCameraQrHint;

  /// No description provided for @bluetoothUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth unavailable: {error}'**
  String bluetoothUnavailableError(String error);

  /// No description provided for @connectingToDevice.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {device}...'**
  String connectingToDevice(String device);

  /// No description provided for @connectedPlaceWeight.
  ///
  /// In en, this message translates to:
  /// **'Connected to {device}. Place weight on scale.'**
  String connectedPlaceWeight(String device);

  /// No description provided for @connectionFailedError.
  ///
  /// In en, this message translates to:
  /// **'Connection failed: {error}'**
  String connectionFailedError(String error);

  /// No description provided for @bleLabScaleTitle.
  ///
  /// In en, this message translates to:
  /// **'BLE Lab Scale'**
  String get bleLabScaleTitle;

  /// No description provided for @stopBtn.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopBtn;

  /// No description provided for @scanBtn.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanBtn;

  /// No description provided for @waitingForReading.
  ///
  /// In en, this message translates to:
  /// **'Waiting for reading...'**
  String get waitingForReading;

  /// No description provided for @useWeightBtn.
  ///
  /// In en, this message translates to:
  /// **'Use Weight'**
  String get useWeightBtn;

  /// No description provided for @scanningForBleScales.
  ///
  /// In en, this message translates to:
  /// **'Scanning for BLE scales...'**
  String get scanningForBleScales;

  /// No description provided for @noBleDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'No BLE devices found.'**
  String get noBleDevicesFound;

  /// No description provided for @unnamedBleDevice.
  ///
  /// In en, this message translates to:
  /// **'Unnamed BLE Device'**
  String get unnamedBleDevice;

  /// No description provided for @attachBlotterPhotoBtn.
  ///
  /// In en, this message translates to:
  /// **'Attach Blotter Photo'**
  String get attachBlotterPhotoBtn;

  /// No description provided for @colorPlaceholderHint.
  ///
  /// In en, this message translates to:
  /// **'Pale straw, amber, colorless'**
  String get colorPlaceholderHint;

  /// No description provided for @intensityWithScore.
  ///
  /// In en, this message translates to:
  /// **'Intensity: {score} / 5'**
  String intensityWithScore(String score);

  /// No description provided for @approxMlLine.
  ///
  /// In en, this message translates to:
  /// **'≈ {ml} ml'**
  String approxMlLine(String ml);

  /// No description provided for @wifiBridgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi Lab Bridge'**
  String get wifiBridgeTitle;

  /// No description provided for @wifiBridgeSub.
  ///
  /// In en, this message translates to:
  /// **'Full two-way desktop browser sync over local Wi-Fi'**
  String get wifiBridgeSub;

  /// No description provided for @wifiBridgeStartBtn.
  ///
  /// In en, this message translates to:
  /// **'Start Wi-Fi Bridge'**
  String get wifiBridgeStartBtn;

  /// No description provided for @wifiBridgeStopBtn.
  ///
  /// In en, this message translates to:
  /// **'Stop Bridge'**
  String get wifiBridgeStopBtn;

  /// No description provided for @wifiBridgePinLabel.
  ///
  /// In en, this message translates to:
  /// **'Pairing PIN'**
  String get wifiBridgePinLabel;

  /// No description provided for @wifiBridgeUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Local Address'**
  String get wifiBridgeUrlLabel;

  /// No description provided for @wifiBridgeClientsConnected.
  ///
  /// In en, this message translates to:
  /// **'{count} connected'**
  String wifiBridgeClientsConnected(int count);

  /// No description provided for @wifiBridgeOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'100% local Wi-Fi — no internet or cloud server used.'**
  String get wifiBridgeOfflineNote;

  /// No description provided for @wifiBridgeCopyUrlBtn.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get wifiBridgeCopyUrlBtn;

  /// No description provided for @wifiBridgeUrlCopied.
  ///
  /// In en, this message translates to:
  /// **'URL copied to clipboard'**
  String get wifiBridgeUrlCopied;

  /// No description provided for @scanFormulaPhotoBtn.
  ///
  /// In en, this message translates to:
  /// **'Scan Formula Photo'**
  String get scanFormulaPhotoBtn;

  /// No description provided for @scanMaterialLabelBtn.
  ///
  /// In en, this message translates to:
  /// **'Scan Label'**
  String get scanMaterialLabelBtn;

  /// No description provided for @ocrChooseSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Offline (On-Device)'**
  String get ocrChooseSourceTitle;

  /// No description provided for @ocrCameraOption.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get ocrCameraOption;

  /// No description provided for @ocrGalleryOption.
  ///
  /// In en, this message translates to:
  /// **'Choose from Library'**
  String get ocrGalleryOption;

  /// No description provided for @ocrNoTextFound.
  ///
  /// In en, this message translates to:
  /// **'No readable text found in image.'**
  String get ocrNoTextFound;

  /// No description provided for @pyramidTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Pyramid'**
  String get pyramidTabLabel;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @materialIdentity.
  ///
  /// In en, this message translates to:
  /// **'Material identity'**
  String get materialIdentity;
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
      <String>['ar', 'en', 'fr', 'it'].contains(locale.languageCode);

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
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
