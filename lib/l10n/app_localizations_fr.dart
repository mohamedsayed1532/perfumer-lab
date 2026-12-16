// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Perfumer Lab';

  @override
  String get tabFormulas => 'Formules';

  @override
  String get tabMaterials => 'Matières';

  @override
  String get tabReadyOils => 'Huiles Prêtes';

  @override
  String get tabAging => 'Macération';

  @override
  String get tabUtilities => 'Outils';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get create => 'Créer';

  @override
  String get done => 'Terminé';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get remove => 'Retirer';

  @override
  String get apply => 'Appliquer';

  @override
  String get all => 'Tout';

  @override
  String allCount(int count) {
    return 'Tout ($count)';
  }

  @override
  String errorPrefix(String err) {
    return 'Erreur : $err';
  }

  @override
  String get formulasLabTitle => 'Studio de Formules';

  @override
  String get noFormulasTitle => 'Aucune formule créée';

  @override
  String get noFormulasSubtitle =>
      'Appuyez sur + pour créer votre première formule.';

  @override
  String get createFormula => 'Créer une formule';

  @override
  String get activeTrials => 'Essais actifs';

  @override
  String get formulationsSub => 'formules';

  @override
  String get ifra51st => 'IFRA 51e';

  @override
  String get compliantSub => 'conformes';

  @override
  String get readyLabel => 'Prêtes';

  @override
  String get balancedSub => 'équilibrées';

  @override
  String get concentrate => 'Concentré';

  @override
  String get edp => 'EdP';

  @override
  String get edt => 'EdT';

  @override
  String get ifraAlert => 'Alerte IFRA';

  @override
  String get ifra51Pass => 'IFRA 51 OK';

  @override
  String get pureConcentrate => 'Concentré Pur';

  @override
  String get eauDeParfum => 'Eau de Parfum';

  @override
  String get eauDeToilette => 'Eau de Toilette';

  @override
  String get volatilityProfile => 'Profil de volatilité';

  @override
  String materialsCount(int count) {
    return '$count matières';
  }

  @override
  String get inspector => 'Inspecter';

  @override
  String get compound => 'Peser';

  @override
  String get newFormula => 'Nouvelle formule';

  @override
  String get editFormula => 'Modifier la formule';

  @override
  String get formulaNameRequired => 'Nom requis';

  @override
  String get formulaNameRequiredMsg =>
      'Veuillez saisir un nom pour votre formule.';

  @override
  String get accordIdentity => 'Identité de l\'accord';

  @override
  String get formulaNameLabel => 'Nom de la formule *';

  @override
  String get versionLabel => 'Version';

  @override
  String get descriptionNotesLabel => 'Description / Notes';

  @override
  String get concentrationTarget => 'Concentration cible';

  @override
  String get customTargetPercent => 'Cible personnalisée %';

  @override
  String get customSegment => 'Perso';

  @override
  String get concentrationHelper =>
      'La concentration détermine le ratio concentré / alcool lors de la pesée.';

  @override
  String get formulaIntegrity => 'Équilibre de la formule';

  @override
  String balancedPercent(String percent) {
    return '$percent% Équilibré';
  }

  @override
  String get ifraComplianceCheck => 'Conformité IFRA';

  @override
  String ifraSafetyAlertTitle(int count) {
    return 'Alerte IFRA : $count matière restreinte';
  }

  @override
  String ifraSafetyAlertDesc(String category) {
    return 'Dépasse la limite IFRA $category ou contient une substance interdite.';
  }

  @override
  String ifraCompliantTitle(String category) {
    return 'Conforme IFRA 51e ($category)';
  }

  @override
  String get ifraCompliantDesc =>
      'Toutes les matières respectent les limites cutanées.';

  @override
  String get olfactoryVolatility => 'Volatilité olfactive';

  @override
  String get partsPer1000 => 'Pour 1000';

  @override
  String get weight100g => 'Poids (100g)';

  @override
  String get pureActive => 'Actif pur';

  @override
  String get topNotes => 'Notes de tête';

  @override
  String get heartNotes => 'Notes de cœur';

  @override
  String get baseNotes => 'Notes de fond';

  @override
  String get topNote => 'Note de tête';

  @override
  String get heartNote => 'Note de cœur';

  @override
  String get baseNote => 'Note de fond';

  @override
  String get topShort => 'Tête';

  @override
  String get heartShort => 'Cœur';

  @override
  String get baseShort => 'Fond';

  @override
  String get addIngredientBtn => 'Ingrédient';

  @override
  String get scaleAndCompound => 'Peser & Assembler';

  @override
  String get duplicateAsMod => 'Dupliquer en Mod';

  @override
  String get deleteFormula => 'Supprimer la formule';

  @override
  String get duplicateModTitle => 'Dupliquer en version Mod';

  @override
  String get duplicateModDesc =>
      'Créer une variante tout en conservant l\'originale.';

  @override
  String get duplicateBtn => 'Dupliquer';

  @override
  String get deleteFormulaTitle => 'Supprimer la formule ?';

  @override
  String deleteFormulaMsg(String name) {
    return 'Voulez-vous vraiment supprimer \"$name\" définitivement ?';
  }

  @override
  String get noIngredientsYet => 'Aucun ingrédient';

  @override
  String get noIngredientsHint => 'Appuyez sur + Ingrédient ci-dessous.';

  @override
  String get addIngredientTitle => 'Ajouter un ingrédient';

  @override
  String get editIngredientTitle => 'Modifier l\'ingrédient';

  @override
  String get rawMaterialSection => 'MATIÈRE PREMIÈRE';

  @override
  String get concentrationUnit => 'UNITÉ DE CONCENTRATION';

  @override
  String get amountPpt => 'Quantité (ppt) *';

  @override
  String get amountPercent => 'Quantité (%) *';

  @override
  String get specifiedDilution => 'Dilution spécifiée %';

  @override
  String get equivalentConversion => 'Conversion équivalente :';

  @override
  String get noMaterialsInCatalog => 'Aucune matière première enregistrée.';

  @override
  String compoundingTitle(String name) {
    return 'Pesée : $name';
  }

  @override
  String targetBadge(String grams) {
    return 'Cible ${grams}g';
  }

  @override
  String get cumulative => 'Cumulé';

  @override
  String get targetMass => 'Masse cible';

  @override
  String get yieldLabel => 'Avancement';

  @override
  String get nextToWeigh => 'Prochaine pesée';

  @override
  String get weighBtn => 'Peser';

  @override
  String get allIngredientsWeighed => 'Tous les ingrédients sont pesés';

  @override
  String get finishCompounding => 'Terminer & Déduire du stock';

  @override
  String get compoundingComplete => 'Pesée terminée';

  @override
  String get ifraSafetyAdvisory => 'Avis de sécurité IFRA';

  @override
  String get acknowledgeProceed => 'Confirmer & Continuer';

  @override
  String get rawMaterialsTitle => 'Matières Premières';

  @override
  String get searchRawMaterials => 'Rechercher une matière';

  @override
  String get noRawMaterialsYet => 'Aucune matière première';

  @override
  String get noMatchingMaterials => 'Aucun résultat';

  @override
  String get tapPlusMaterial =>
      'Appuyez sur + pour ajouter votre première matière.';

  @override
  String get tryAdjustingSearch => 'Modifiez votre recherche ou filtre.';

  @override
  String get vessels => 'Flacons';

  @override
  String get inStock => 'En stock';

  @override
  String get lowStock => 'Stock bas';

  @override
  String get newMaterial => 'Nouvelle matière';

  @override
  String get editMaterial => 'Modifier la matière';

  @override
  String get discardChangesTitle => 'Annuler les modifications ?';

  @override
  String get discardChangesMsg =>
      'Des modifications non enregistrées seront perdues.';

  @override
  String get discardChanges => 'Abandonner';

  @override
  String get keepEditing => 'Continuer';

  @override
  String get materialNameRequired => 'Nom requis';

  @override
  String get materialNameRequiredMsg => 'Veuillez saisir un nom de matière.';

  @override
  String get materialNameLabel => 'Nom de la matière *';

  @override
  String get casNumberLabel => 'Numéro CAS';

  @override
  String get botanicalNameLabel => 'Nom botanique';

  @override
  String get iupacNameLabel => 'Nom IUPAC';

  @override
  String get olfactoryPyramidNote => 'PYRAMIDE OLFACTIVE';

  @override
  String get categoriesSection => 'CATÉGORIES';

  @override
  String get dilutionBenchStock => 'DILUTION & STOCK';

  @override
  String get stockDilution => 'Dilution stock %';

  @override
  String get defaultSolvent => 'Solvant par défaut';

  @override
  String get stockAvailable => 'Stock disponible (g)';

  @override
  String get costPerGram => 'Coût par gramme (\$)';

  @override
  String get materialProfile => 'PROFIL DE LA MATIÈRE';

  @override
  String get densityLabel => 'Densité (g/cm³)';

  @override
  String get odorLifeLabel => 'Tenue sur mouillette';

  @override
  String get idealMaxIfra => 'Max idéal % (IFRA)';

  @override
  String get safetyClassification => 'CLASSIFICATION DE SÉCURITÉ';

  @override
  String get referencesNotes => 'RÉFÉRENCES & NOTES';

  @override
  String get tgscLink => 'Lien TGSC';

  @override
  String get perfumerNotes => 'Notes du parfumeur';

  @override
  String get hazardFlammable => 'Inflammable';

  @override
  String get hazardIrritant => 'Irritant';

  @override
  String get hazardHealth => 'Danger santé';

  @override
  String get hazardEnvironmental => 'Environnement';

  @override
  String get hazardCorrosive => 'Corrosif';

  @override
  String get hazardAcuteToxic => 'Toxique aigu';

  @override
  String get readyOilsTitle => 'Huiles Parfumées Prêtes';

  @override
  String get noReadyOilsYet => 'Aucune huile prête';

  @override
  String get tapPlusReadyOil => 'Appuyez sur + pour ajouter une base prête.';

  @override
  String get addReadyOil => 'Ajouter une huile';

  @override
  String get diluteAndBottle => 'Diluer';

  @override
  String get agingTitle => 'Macération & Lots';

  @override
  String get maturation => 'Maturation';

  @override
  String get maceration => 'Macération';

  @override
  String get noAgingBatches => 'Aucun lot en cours';

  @override
  String get noAgingBatchesMsg =>
      'Pesez une formule ou diluez une huile pour démarrer.';

  @override
  String get maturationOil => 'Maturation • Concentré';

  @override
  String get macerationPerfume => 'Macération • Parfum';

  @override
  String get editBatch => 'Modifier le lot';

  @override
  String get logSensoryCheck => 'Évaluation olfactive';

  @override
  String get maturityTargetReached => 'Durée cible atteinte !';

  @override
  String daysRemaining(int days) {
    return '$days jours restants';
  }

  @override
  String dayOfTarget(int current, int target) {
    return 'Jour $current sur $target';
  }

  @override
  String get labUtilitiesTitle => 'Outils du Labo';

  @override
  String get appPreferencesSection => 'Préférences';

  @override
  String get appearanceTitle => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get languageTitle => 'Langue';

  @override
  String get labCalculatorsSection => 'Calculateurs';

  @override
  String get alcoholGaugingTitle => 'Mouillage de l\'alcool';

  @override
  String get alcoholGaugingSub => 'Diluer 96° vers 80° ou 70° avec contraction';

  @override
  String get solventDensityTitle => 'Densité & Masse des solvants';

  @override
  String get solventDensitySub => 'Convertir ml en g via DPG, TEC, IPM';

  @override
  String get ifraLimitsTitle => 'Limites IFRA 51e Amendement';

  @override
  String get ifraLimitsSub => 'Rechercher 263 normes et 302 extraits naturels';

  @override
  String get formulasBackupsSection => 'Sauvegardes & Export';

  @override
  String get backupDatabaseTitle => 'Sauvegarder la base (JSON)';

  @override
  String get backupDatabaseSub => 'Exporter formules, matières et lots';

  @override
  String get restoreDatabaseTitle => 'Restaurer une sauvegarde (JSON)';

  @override
  String get restoreDatabaseSub => 'Importer un fichier JSON précédent';

  @override
  String get exportCsvTitle => 'Exporter le catalogue (CSV)';

  @override
  String get exportCsvSub => 'Télécharger le tableau d\'inventaire';

  @override
  String get restoreCompleteTitle => 'Restauration réussie';

  @override
  String get restoreFailedTitle => 'Échec de la restauration';

  @override
  String get ifraLibraryTitle => 'Bibliothèque IFRA 51e';

  @override
  String get addBtn => 'Ajouter';

  @override
  String get updateBtn => 'Mettre à jour';

  @override
  String get invalidQuantityTitle => 'Quantité invalide';

  @override
  String get invalidQuantityMsg =>
      'Veuillez saisir une quantité supérieure à 0.';

  @override
  String get removeIngredientBtn => 'Retirer l\'ingrédient';

  @override
  String removeIngredientTitle(String name) {
    return 'Retirer « $name » ?';
  }

  @override
  String get removeIngredientMsg =>
      'Cet ingrédient sera retiré de cette formule.';

  @override
  String dilutionShort(String percent) {
    return 'dilution $percent%';
  }

  @override
  String ifraViolationShort(String exposure, String max) {
    return 'Violation IFRA : $exposure% > Max $max%';
  }

  @override
  String ifraSafeShort(String cat, String exposure, String max) {
    return 'Conforme IFRA ($cat) : $exposure% (Max $max%)';
  }

  @override
  String get ifraSafetyViolations => 'Non-conformités IFRA';

  @override
  String targetWithGrams(String grams) {
    return 'Cible : $grams g';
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
  String get setTargetBatchSize => 'Définir la taille du lot';

  @override
  String get gramsUnit => 'grammes';

  @override
  String recordWeightTitle(String name) {
    return 'Enregistrer le poids : $name';
  }

  @override
  String recordWeightMsg(String grams) {
    return 'Cible : $grams g\nPosez le bécher, tarez et pesez la matière.';
  }

  @override
  String get recordScaleWeightBtn => 'Enregistrer la pesée et valider';

  @override
  String get incompleteCompoundingTitle => 'Pesée incomplète';

  @override
  String incompleteCompoundingMsg(int count) {
    return '$count ingrédient(s) non validé(s). Terminer quand même et déduire du stock ?';
  }

  @override
  String get returnToScale => 'Retour à la balance';

  @override
  String get finishAnyway => 'Terminer quand même';

  @override
  String get dilutionProperties => 'DILUTION ET PROPRIÉTÉS';

  @override
  String get dilutionRatio => 'Taux de dilution';

  @override
  String get odorIntensity => 'Intensité olfactive';

  @override
  String get odorLifeBlotter => 'Tenue sur mouillette';

  @override
  String get specificGravity => 'Densité';

  @override
  String get ifraMaxUsage => 'Limite max IFRA';

  @override
  String get inventoryCosts => 'STOCK ET COÛTS';

  @override
  String get currentStock => 'Stock actuel';

  @override
  String get inventoryValue => 'Valeur du stock';

  @override
  String get nomenclature => 'NOMENCLATURE';

  @override
  String get perfumerNotesSection => 'NOTES DU PARFUMEUR';

  @override
  String get editMaterialInfo => 'Modifier la matière';

  @override
  String get deleteMaterial => 'Supprimer la matière';

  @override
  String deleteMaterialTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteMaterialMsg =>
      'Cette matière première sera définitivement supprimée.';

  @override
  String get ifraProfileSection => 'PROFIL IFRA 51e AMENDEMENT';

  @override
  String get riskEndpoint => 'Critère de risque';

  @override
  String get viewAll18Ifra => 'Voir les 18 catégories IFRA et notes';

  @override
  String get naturalExtractNcs => 'Extrait naturel (NCS)';

  @override
  String get regulatedConstituents => 'Constituants réglementés';

  @override
  String supplierLotLine(String supplier, String lot) {
    return 'Fournisseur : $supplier • Lot : $lot';
  }

  @override
  String get editReadyOil => 'Modifier l\'huile parfumée';

  @override
  String get oilNameRequired => 'Nom requis';

  @override
  String get oilNameRequiredMsg =>
      'Veuillez saisir un nom pour l\'huile parfumée.';

  @override
  String deleteReadyOilTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteReadyOilMsg =>
      'Cette huile parfumée sera définitivement supprimée.';

  @override
  String get deleteReadyOilBtn => 'Supprimer l\'huile parfumée';

  @override
  String get oilInfoSection => 'INFORMATIONS HUILE';

  @override
  String get oilNameLabel => 'Nom de l\'huile *';

  @override
  String get supplierLabel => 'Fournisseur';

  @override
  String get lotBatchLabel => 'N° de lot';

  @override
  String get inventoryDosageSection => 'STOCK ET DOSAGE';

  @override
  String get stockGramsLabel => 'Stock (g)';

  @override
  String get recDosageLabel => 'Dosage rec. %';

  @override
  String get costGramLabel => 'Coût / Gramme (\$)';

  @override
  String get notesLabel => 'Notes';

  @override
  String get foDilutionRecipe => 'Recette de dilution FO';

  @override
  String get batchTargets => 'Paramètres du lot';

  @override
  String get batchNameLabel => 'Nom du lot';

  @override
  String get totalFinishedWeight => 'Poids total fini (g)';

  @override
  String get concentrationPercentLabel => 'Concentration (%)';

  @override
  String get distilledWaterLabel => 'Eau distillée';

  @override
  String get benchScaleRecipe => 'Formule de pesée sur balance';

  @override
  String get fragranceOilFo => 'Huile parfumée (FO)';

  @override
  String get perfumersAlcohol96 => 'Alcool de parfumeur 96°';

  @override
  String get distilledWater => 'Eau distillée';

  @override
  String ofTotalSolution(String percent) {
    return '$percent% de la solution totale';
  }

  @override
  String get totalBatchWeight => 'Poids total du lot';

  @override
  String get startMaceration30d => 'Lancer la macération (30j)';

  @override
  String get macerationStartedTitle => 'Lot en macération lancé';

  @override
  String macerationStartedMsg(String batch) {
    return 'Le lot $batch a été créé et suivi dans Vieillissement.';
  }

  @override
  String get greatBtn => 'Parfait';

  @override
  String batchConcLine(String grams, String conc) {
    return 'Lot : ${grams}g • Concentration : $conc%';
  }

  @override
  String get editAgingBatch => 'Modifier le lot';

  @override
  String get batchDetailsSection => 'DÉTAILS DU LOT';

  @override
  String get batchNameReqLabel => 'Nom du lot *';

  @override
  String get batchCodeLabel => 'Code du lot';

  @override
  String get agingStageSection => 'ÉTAPE';

  @override
  String get macerationPerfumeStage => 'Macération (Parfum)';

  @override
  String get maturationOilStage => 'Maturation (Huile)';

  @override
  String get parametersSection => 'PARAMÈTRES';

  @override
  String get targetDaysLabel => 'Jours cibles';

  @override
  String get totalBatchGramsLabel => 'Poids total (g)';

  @override
  String get markBatchCompleted => 'Marquer comme terminé';

  @override
  String get markBatchCompletedTitle => 'Marquer le lot comme terminé ?';

  @override
  String get markBatchCompletedMsg => 'Le lot sera archivé comme terminé.';

  @override
  String get completeBatchBtn => 'Terminer le lot';

  @override
  String get deleteAgingBatchBtn => 'Supprimer le lot';

  @override
  String get deleteAgingBatchMsg =>
      'Ce lot et ses évaluations seront définitivement supprimés.';

  @override
  String evaluationDayTitle(int day) {
    return 'Évaluation : Jour $day';
  }

  @override
  String get visualClarity => 'Clarté visuelle';

  @override
  String get crystalClear => 'Limpide';

  @override
  String get slightHaze => 'Léger trouble';

  @override
  String get sediment => 'Dépôt';

  @override
  String get solutionColor => 'Couleur de la solution';

  @override
  String get sensoryMaturityScores => 'Notes sensorielles (1–5)';

  @override
  String get alcoholSoftness => 'Douceur et dissipation de l\'alcool';

  @override
  String get blendBalanceHarmony => 'Équilibre et harmonie';

  @override
  String get chillFilteredQuestion => 'Filtration à froid ?';

  @override
  String get perfumerSensoryLog => 'Journal sensoriel du parfumeur';

  @override
  String get sensoryLogPlaceholder =>
      'Lissage de tête, tenue en fond, défauts éventuels';

  @override
  String get targetCompoundBatch => 'LOT CIBLE';

  @override
  String get targetFinalVolumeMl => 'Volume final cible (ml)';

  @override
  String get targetStrengthAbv => 'Titre cible (% ABV / °)';

  @override
  String get startingSpiritAbv => 'Alcool de départ (ex. 96°)';

  @override
  String get requiredQuantitiesContraction =>
      'QUANTITÉS REQUISES (AVEC CONTRACTION)';

  @override
  String get baseSpiritVolume => 'Volume d\'alcool de base :';

  @override
  String get distilledWaterVolume => 'Volume d\'eau distillée :';

  @override
  String get alcoholContractionNote =>
      'Note : inclut la compensation de contraction éthanol-eau à 20°C.';

  @override
  String get selectSolvent => 'Choisir le solvant';

  @override
  String get mlToGrams => 'ml → grammes';

  @override
  String get gramsToMl => 'grammes → ml';

  @override
  String get inputVolumeMl => 'Volume saisi (ml)';

  @override
  String get inputMassGrams => 'Masse saisie (grammes)';

  @override
  String calculatedValueDensity(String density) {
    return 'Valeur calculée (densité $density g/cm³)';
  }

  @override
  String get targetWeightScale => 'Poids cible (balance) :';

  @override
  String get volumeLabel => 'Volume :';

  @override
  String standardsCount(int count) {
    return 'Normes ($count)';
  }

  @override
  String naturalExtractsCount(int count) {
    return 'Extraits naturels ($count)';
  }

  @override
  String searchStandardsHint(int count) {
    return 'Rechercher $count normes, CAS, synonyme';
  }

  @override
  String searchNcsHint(int count) {
    return 'Rechercher $count huiles essentielles, CAS';
  }

  @override
  String get restrictedFilter => 'Restreint';

  @override
  String get prohibitedFilter => 'Interdit';

  @override
  String get specificationFilter => 'Spécification';

  @override
  String get noMatchingIfraStandards => 'Aucune norme IFRA correspondante';

  @override
  String get noMatchingNaturalExtracts => 'Aucun extrait naturel correspondant';

  @override
  String get cat4Max => 'Max Cat 4';

  @override
  String get synonymsSection => 'Synonymes';

  @override
  String get officialNotesSpecs => 'Notes officielles et spécifications';

  @override
  String get all18IfraLimits => 'Limites des 18 catégories IFRA';

  @override
  String ifraRegulatedConstituents(int count) {
    return 'Constituants réglementés IFRA ($count)';
  }

  @override
  String deadlinesLine(String newDate, String existingDate) {
    return 'Échéances — Nouveaux : $newDate • Existants : $existingDate';
  }

  @override
  String get detailsBtn => 'Détails';

  @override
  String get agingBatchDetailsTitle => 'Détails du lot';

  @override
  String get elapsedTimeLabel => 'Temps écoulé';

  @override
  String get remainingTimeLabel => 'Temps restant';

  @override
  String get alcoholUsedLabel => 'Base d\'alcool';

  @override
  String get waterPercentLabel => 'Eau %';

  @override
  String get sensoryHistorySection => 'ÉVALUATIONS SENSORIELLES';

  @override
  String get noEvaluationsYet => 'Aucune évaluation enregistrée.';

  @override
  String daysShortUnit(int days) {
    return '${days}j';
  }

  @override
  String get odorProfilesSection => 'PROFILS OLFACTIFS';

  @override
  String get selectOdorProfilesBtn => 'Choisir ou ajouter des profils';

  @override
  String get odorSchoolLabel => 'Classification olfactive';

  @override
  String get addCustomOdorBtn => 'Ajout manuel';

  @override
  String get addCustomOdorTitle => 'Nouveau profil olfactif';

  @override
  String get odorProfileNameLabel => 'Nom du profil *';

  @override
  String get odorProfileDescLabel => 'Description (optionnel)';

  @override
  String get chooseColorLabel => 'Couleur';

  @override
  String get odorTypeLabel => 'Type de profil';

  @override
  String get primaryOdorFamily => 'Famille principale';

  @override
  String get secondarySubProfile => 'Sous-profil existant';

  @override
  String get parentFamilyLabel => 'Famille parente';

  @override
  String get searchOdorProfilesHint => 'Rechercher familles et sous-profils';

  @override
  String get noOdorProfilesSelected => 'Aucun profil olfactif attribué.';

  @override
  String get formulaOdorProfileTitle => 'Profil olfactif de la formule';

  @override
  String get subProfilesHint =>
      'Appuyez sur une famille pour choisir ses sous-profils';

  @override
  String get odorManagerTitle => 'Catégories d\'odeurs';

  @override
  String get manageOdorsBtn => 'Gérer / Importer';

  @override
  String get uploadOdorDataTitle => 'Importer des classifications d\'odeurs';

  @override
  String get uploadOdorDataSub =>
      'Importez votre propre fichier JSON ou choisissez une liste prête.';

  @override
  String get tapPickJsonFile => 'Appuyez pour choisir un fichier JSON';

  @override
  String get orChoosePresetReplace =>
      'Ou choisissez parmi les listes prêtes (remplace les données actuelles)';

  @override
  String get loadPresetBtn => 'Charger la liste';

  @override
  String get disclaimerTitle => 'Avertissement';

  @override
  String get disclaimerBody =>
      'Ces listes prêtes sont fournies à titre de référence uniquement et peuvent contenir des approximations. Les marques citées appartiennent à leurs propriétaires respectifs.';

  @override
  String get totalCategoriesStat => 'Total des catégories';

  @override
  String get totalProfilesStat => 'Total des profils';

  @override
  String get linkedMaterialsStat => 'Matières liées';

  @override
  String get latestCategoryStat => 'Dernière catégorie';

  @override
  String get orderLabel => 'Ordre';

  @override
  String get usageLabel => 'Utilisation';

  @override
  String get profilesCountLabel => 'Profils';

  @override
  String get emptyOdorWorkspaceTitle => 'Aucune catégorie pour le moment';

  @override
  String get emptyOdorWorkspaceSub =>
      'Ajoutez vos profils manuellement, importez un JSON ou chargez une liste prête.';

  @override
  String get addCategoryBtn => 'Ajouter catégorie';

  @override
  String get importJsonOrPresetBtn => 'Importer JSON / Listes';

  @override
  String get editOdorProfileTitle => 'Modifier le profil';

  @override
  String confirmDeleteOdorTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get confirmDeleteOdorMsg =>
      'Cela supprimera cet élément de votre liste active.';

  @override
  String importSuccessMsg(int categories, int profiles) {
    return '$categories catégories et $profiles profils chargés.';
  }

  @override
  String get importInvalidJsonMsg =>
      'Impossible de lire ce fichier JSON de catégories d\'odeurs.';

  @override
  String odorCategoriesSummary(int categories, int profiles) {
    return '$categories catégories • $profiles profils';
  }

  @override
  String get searchOdorsShort => 'Rechercher...';

  @override
  String get tabCosting => 'Coûts';

  @override
  String get costingTitle => 'Coûts et prix';

  @override
  String get pricingDefaultsTitle => 'Paramètres de prix et densité';

  @override
  String get inventoryValuationTitle => 'Valorisation du stock';

  @override
  String get materialsStockValue => 'Valeur des matières';

  @override
  String get readyOilsStockValue => 'Valeur des huiles';

  @override
  String get totalLabStockValue => 'Valeur totale du stock';

  @override
  String get currencyLabel => 'Devise';

  @override
  String get alcoholCostPerLiterLabel => 'Coût alcool / L';

  @override
  String get alcoholDensityLabel => 'Densité alcool (g/ml)';

  @override
  String get solventCostPerGramLabel => 'Coût solvant / g';

  @override
  String get oilDensityFallbackLabel => 'Densité huile par défaut (g/ml)';

  @override
  String get packagingDefaultsSection =>
      'EMBALLAGE PAR DÉFAUT (FLACON + CAPUCHON + BOÎTE)';

  @override
  String get defaultPricingRuleLabel => 'Règle de prix par défaut';

  @override
  String get multiplierModeLabel => 'Multiplicateur ×';

  @override
  String get marginModeLabel => 'Marge %';

  @override
  String get multiplierValueLabel => 'Multiplicateur de coût (×)';

  @override
  String get marginPercentValueLabel => 'Marge brute (%)';

  @override
  String get concentrateCostPerGramLabel => 'Concentré / g';

  @override
  String get concentrateCostPer100gLabel => 'Concentré / 100g';

  @override
  String unpricedWarningBanner(int count) {
    return '$count ingrédient(s) sans prix';
  }

  @override
  String get alcoholNotPricedNote =>
      'Le coût de l\'alcool est à 0. Configurez-le dans les paramètres pour le COGS complet.';

  @override
  String get concentrationLabel => 'Concentration %';

  @override
  String get oilDensityLabel => 'Densité huile (g/ml)';

  @override
  String get resetAutoLabel => 'Auto';

  @override
  String get bottleSizeCol => 'Flacon';

  @override
  String get oilCostCol => 'Huile';

  @override
  String get alcoholPackagingCol => 'Alc + Emb';

  @override
  String get netCostCol => 'Coût net';

  @override
  String get sellingPriceCol => 'Prix vente';

  @override
  String get netProfitCol => 'Bénéfice';

  @override
  String get saveCustomPricingBtn => 'Enregistrer le tarif';

  @override
  String get resetToLabDefaultsBtn => 'Réinitialiser par défaut';

  @override
  String get savePriceSnapshotBtn => 'Enregistrer l\'instantané';

  @override
  String snapshotSavedDelta(String price, String delta) {
    return 'Enregistré : $price ($delta)';
  }

  @override
  String get customOverridesBadge => 'Personnalisé';

  @override
  String get productionCostLabel => 'Coût de production';

  @override
  String unpricedItemsSuffix(int count) {
    return '(+$count sans prix)';
  }

  @override
  String costPerGramWithCurrency(String currency) {
    return 'Coût par gramme ($currency)';
  }

  @override
  String costGramLabelWithCurrency(String currency) {
    return 'Coût / Gramme ($currency)';
  }

  @override
  String bottleMlLabel(int size) {
    return '$size ml';
  }

  @override
  String get packagingCostLabel => 'Emballage';

  @override
  String get alcoholAndSolventSection => 'ALCOOL ET SOLVANT';

  @override
  String get pricingRuleSection => 'RÈGLE DE PRIX';

  @override
  String get bottlePricingSection => 'TARIFS FLACONS (10 / 30 / 50 / 100 ML)';

  @override
  String get searchCostingHint => 'Rechercher formules ou huiles';

  @override
  String get noCostingItemsYet => 'Aucun parfum à chiffrer';

  @override
  String itemsCountLabel(int count) {
    return '$count éléments';
  }

  @override
  String bottleWeightsBreakdown(String oilGrams, String alcoholGrams) {
    return '‎$oilGrams g huile • ‎$alcoholGrams g alc.';
  }

  @override
  String bottleWeightsWithWater(
    String oilGrams,
    String alcoholGrams,
    String waterGrams,
  ) {
    return '‎$oilGrams g huile • ‎$alcoholGrams g alc. • ‎$waterGrams g eau';
  }

  @override
  String hiddenCasReference(String count) {
    return 'Référence CAS masquée ($count)';
  }

  @override
  String get typeCasAutoFillHint =>
      'Saisissez le n° CAS pour remplir limite IFRA et sécurité';

  @override
  String noEntryFoundForCas(String cas) {
    return 'Aucune entrée trouvée pour $cas';
  }

  @override
  String get ifraGuideMaxMatchTitle => 'Correspondance IFRA 51e et guide max';

  @override
  String get typeNameOrCasHint =>
      'Saisissez nom ou CAS pour rechercher dans IFRA/Matériaux';

  @override
  String get applyLabel => 'Appliquer';

  @override
  String get catNatural => 'Naturel';

  @override
  String get catSynthetic => 'Synthétique';

  @override
  String get catEssentialOil => 'Huile essentielle';

  @override
  String get catAbsolute => 'Absolue';

  @override
  String get catIsolate => 'Isolat';

  @override
  String get catMix => 'Mélange';

  @override
  String get catSolvent => 'Solvant';

  @override
  String get ghsFlammable => 'INFLAMMABLE';

  @override
  String get ghsIrritant => 'IRRITANT';

  @override
  String get ghsToxic => 'TOXIQUE';

  @override
  String get ghsCorrosive => 'CORROSIF';

  @override
  String get ghsEnvironmental => 'ENVIRONNEMENT';

  @override
  String get ghsHealthHazard => 'DANGER SANTÉ';

  @override
  String get ghsOxidizer => 'COMBURANT';

  @override
  String get ghsExplosive => 'EXPLOSIF';

  @override
  String get ghsCompressedGas => 'GAZ SOUS PRESSION';

  @override
  String get gramUnitShort => 'g';

  @override
  String get exportFormulaPdf => 'Exporter / Imprimer PDF';

  @override
  String get ifraCat1Desc => 'Cat 1 · Lèvres & oral';

  @override
  String get ifraCat2Desc => 'Cat 2 · Déodorants';

  @override
  String get ifraCat3Desc => 'Cat 3 · Visage / peau rasée';

  @override
  String get ifraCat4Desc => 'Cat 4 · Parfumerie fine';

  @override
  String get ifraCat5ADesc => 'Cat 5A · Lotion corporelle';

  @override
  String get ifraCat9Desc => 'Cat 9 · Savon / produit rincé';

  @override
  String get ifraCat10ADesc => 'Cat 10A · Diffuseurs / maison';

  @override
  String get ifraCat12Desc => 'Cat 12 · Bougies / air ambiant';

  @override
  String get ifra51stProhibited => 'INTERDIT IFRA 51e';

  @override
  String get bottleQrLabel => 'Étiquette QR flacon';

  @override
  String get compareFormulas => 'Comparer les formules';

  @override
  String get normalizeTo1000Ppt => 'Normaliser à 1 000 ppt';

  @override
  String get smartPasteIngredients => 'Collage intelligent des ingrédients';

  @override
  String get saveAsReusableAccord => 'Enregistrer comme accord réutilisable';

  @override
  String get insertSavedAccord => 'Insérer un accord enregistré';

  @override
  String get blotterLongevityTimer => 'Minuteur de tenue sur touche';

  @override
  String accordPartsTitle(String name, String count) {
    return '$name ($count parts)';
  }

  @override
  String get explodeAccordIntoMaterials =>
      'Décomposer l\'accord en matières premières';

  @override
  String get editAccordQuantity => 'Modifier la quantité de l\'accord';

  @override
  String accordSuffix(String name) {
    return 'Accord $name';
  }

  @override
  String get formulaNamePlaceholder => 'Nom de la formule';

  @override
  String get versionModTagPlaceholder => 'Version / tag Mod';

  @override
  String get stabilitySchiffTitle => 'Risque de base de Schiff et brunissement';

  @override
  String get stabilitySchiffDetail =>
      'La vanilline/aldéhydes associés à l\'anthranilate de méthyle ou à l\'indole peuvent fortement foncer durant la macération.';

  @override
  String get stabilityVanillinTitle =>
      'Changement de couleur dû à la vanilline';

  @override
  String get stabilityVanillinDetail =>
      'Plus de 8 % de vanilline/éthylvanilline pure peut virer à l\'ambre/brun sous UV ; conserver en flacon ambré.';

  @override
  String get stabilityAldehydeTitle => 'Alerte oxydation des aldéhydes';

  @override
  String get stabilityAldehydeDetail =>
      'Forte charge d\'aldéhydes/citral sans BHT ni tocophérol ; conserver au frais sous azote si possible.';

  @override
  String get stabilityCloudinessTitle =>
      'Risque de trouble à faible concentration';

  @override
  String get stabilityCloudinessDetail =>
      'Taux élevé de terpènes/agrumes (>25 %) sous 12 % peut troubler avec de l\'eau ; filtrer à froid avant mise en flacon.';

  @override
  String benchIfraWarningContent(String violations, String conc) {
    return 'Cette formule contient $violations ingrédient(s) restreint(s) dépassant les limites sûres à $conc%.\n\nPoursuivez uniquement pour évaluation technique ou test sur touche.';
  }

  @override
  String get batchMassColon => 'Masse du lot :';

  @override
  String requiredMaterialsCount(String count) {
    return 'MATIÈRES REQUISES ($count)';
  }

  @override
  String lowStockCount(String count) {
    return '$count stock faible';
  }

  @override
  String dilutionStockLine(String dilution, String stock) {
    return '$dilution% · Stock $stock g';
  }

  @override
  String startCompoundingMass(String grams) {
    return 'Lancer la pesée (${grams}g)';
  }

  @override
  String get stepLabel => 'Étape';

  @override
  String noteStepTag(String note, String index) {
    return '$note · #$index';
  }

  @override
  String get prepListBtn => 'Liste de prép.';

  @override
  String dilutionStockDetail(String dilution, String stock) {
    return 'Dilution $dilution% · Stock : $stock g';
  }

  @override
  String targetVolumeDensity(String density) {
    return 'VOLUME CIBLE (d=$density)';
  }

  @override
  String get targetWeightHeader => 'POIDS CIBLE';

  @override
  String get switchToGrams => 'Passer en g';

  @override
  String get tapForMl => 'Toucher pour ml';

  @override
  String get doneNextMaterial => 'Fait · Matière suivante';

  @override
  String get previousStepBtn => '← Précédent';

  @override
  String get skipStepBtn => 'Passer →';

  @override
  String batchWithNumber(String batch) {
    return 'Lot $batch';
  }

  @override
  String get yieldWeighedLabel => 'MASSE PESÉE';

  @override
  String get agingStageLabel => 'PHASE DE MATURATION';

  @override
  String get maturation14dValue => 'Maturation (14j)';

  @override
  String get inventoryLabel => 'INVENTAIRE';

  @override
  String deductedCountValue(String count) {
    return '$count déduit(s)';
  }

  @override
  String get stockDeductionSummary => 'RÉSUMÉ DES DÉDUCTIONS';

  @override
  String deductedGramsLine(String grams) {
    return 'Déduit : $grams g';
  }

  @override
  String gramsLeftShort(String grams) {
    return '$grams g restants';
  }

  @override
  String get depletedDeficit => 'Stock épuisé / déficit';

  @override
  String get lowStockAlert => 'Alerte stock bas';

  @override
  String get exportLabBatchSheetBtn =>
      'Exporter la fiche de lot (Imprimer / Partager)';

  @override
  String get calcMacerationBtn => 'Calculer alcool & eau de macération (g)';

  @override
  String get dilutionMakerTitle => 'Préparateur de dilutions';

  @override
  String get dilutionMakerSub =>
      'Préparer des dilutions 10% / 1% & déduire le stock';

  @override
  String get macerationDilutionTitle => 'Dilution de macération (g)';

  @override
  String get macerationDilutionSub =>
      'Calculer les grammes exacts d\'alcool & d\'eau (% m/m)';

  @override
  String get blotterTimerTitle => 'Minuteur de touche à sentir';

  @override
  String get blotterTimerSub =>
      'Suivre l\'évolution tête, cœur, fond & sillage';

  @override
  String get savedAccordsLibraryTitle => 'Bibliothèque d\'accords';

  @override
  String get savedAccordsLibrarySub =>
      'Gérer accords réutilisables & sous-formules';

  @override
  String get exportExcelTitle => 'Exporter en Excel (.xlsx)';

  @override
  String get exportExcelSub => 'Classeur d\'inventaire et de coûts';

  @override
  String get exportZipBackupTitle => 'Exporter sauvegarde ZIP';

  @override
  String get exportZipBackupSub => 'Archive complète compressée (.zip)';

  @override
  String get lowStockShoppingListTitle => 'Liste de réapprovisionnement';

  @override
  String get lowStockShoppingListSub =>
      'Voir et partager les matières sous le seuil';

  @override
  String get biometricAppLockTitle => 'Verrouillage biométrique';

  @override
  String get biometricsUnavailableTitle => 'Biométrie indisponible';

  @override
  String get biometricsUnavailableMsg =>
      'Aucun capteur biométrique ni code de verrouillage n\'est configuré sur cet appareil.';

  @override
  String get enableBiometricLockReason => 'Activer le verrouillage biométrique';

  @override
  String get noRawMaterialsAvailable => 'Aucune matière première disponible.';

  @override
  String sourceMaterialWithDilution(String dilution) {
    return 'MATIÈRE SOURCE ($dilution%)';
  }

  @override
  String stockColonGrams(String grams) {
    return 'Stock : $grams g';
  }

  @override
  String get targetConcentrationPercentLabel => 'Concentration cible %';

  @override
  String get totalDilutionBatchWeightG => 'Masse totale de la dilution (g)';

  @override
  String get carrierSolventLabel => 'Solvant / Support';

  @override
  String get weighOnScaleHeader => 'À PESER SUR LA BALANCE';

  @override
  String get dilutionSavedTitle => 'Dilution enregistrée';

  @override
  String dilutionSavedMsg(
    String used,
    String name,
    String solventGrams,
    String solvent,
    String batch,
  ) {
    return 'Utilisé $used g de $name + $solventGrams g de $solvent.\n$batch g ajoutés au stock dilué.';
  }

  @override
  String get mixDilutionUpdateStockBtn =>
      'Mélanger la dilution & mettre à jour le stock';

  @override
  String get actualConcentrateOnScale =>
      'Concentré réel pesé sur la balance (g)';

  @override
  String get targetStrengthWw => 'Titre cible % (m/m)';

  @override
  String get distilledWaterWw => 'Eau distillée % (m/m)';

  @override
  String get addOnScaleGramsHeader => 'À AJOUTER SUR LA BALANCE (GRAMMES)';

  @override
  String get totalFinishedBatch => 'Masse totale finale';

  @override
  String get blotterTopNotesStage => 'Notes de tête (0–15 min)';

  @override
  String get blotterHeartNotesStage => 'Notes de cœur (15m–4h)';

  @override
  String get blotterBaseNotesStage => 'Notes de fond (4h–12h)';

  @override
  String get blotterDeepDrydownStage => 'Fond ultime (12h+)';

  @override
  String blotterWithName(String name) {
    return 'Touche : $name';
  }

  @override
  String get pauseLabel => 'Pause';

  @override
  String get startStripLabel => 'Lancer';

  @override
  String get resetLabel => 'Réinitialiser';

  @override
  String get remind30mBtn => 'Rappel à 30m';

  @override
  String get remind4hBtn => 'Rappel à 4h';

  @override
  String blotterHeartCheck30m(String name) {
    return 'Contrôle cœur $name (30m)';
  }

  @override
  String blotterBaseCheck4h(String name) {
    return 'Contrôle fond $name (4h)';
  }

  @override
  String get blotterLogPlaceholder => 'Noter projection, fond, caractère...';

  @override
  String get logBtn => 'Noter';

  @override
  String get blotterGenericName => 'Touche';

  @override
  String get savedAccordsTitle => 'Accords enregistrés';

  @override
  String get noSavedAccordsMsg =>
      'Aucun accord enregistré.\nOuvrez une formule -> \"...\" -> \"Enregistrer comme accord réutilisable\".';

  @override
  String accordMatsPpt(String count, String ppt) {
    return '$count mat. · $ppt ppt';
  }

  @override
  String get insertAccordBtn => 'Insérer l\'accord';

  @override
  String get insertAndExplodeBtn => 'Insérer & décomposer';

  @override
  String get targetPptInFormulaTitle => 'PPT cible dans la formule';

  @override
  String get insertBtn => 'Insérer';

  @override
  String get smartFormulaPasteTitle => 'Collage intelligent de formule';

  @override
  String get smartPasteInstructions =>
      'Collez des lignes du type : « Bergamot 120 » ou « Ambroxan 10%: 45 »';

  @override
  String get parsedMatchesEmpty =>
      'Les correspondances analysées apparaîtront ici';

  @override
  String unmatchedMaterialName(String name) {
    return 'Sans correspondance : $name';
  }

  @override
  String smartPasteInputMeta(String name, String dilution) {
    return 'Saisie : « $name » · $dilution%';
  }

  @override
  String addMatchedIngredientsBtn(String count) {
    return 'Ajouter $count ingrédient(s) trouvé(s)';
  }

  @override
  String get needTwoFormulasToCompare =>
      'Créez au moins 2 formules pour comparer.';

  @override
  String get compareBaseBadge => 'BASE';

  @override
  String get compareWithDropdown => 'COMPARER AVEC ▾';

  @override
  String get topLabel => 'Tête';

  @override
  String get heartLabel => 'Cœur';

  @override
  String get baseLabel => 'Fond';

  @override
  String get ingredientPptDiffHeader => 'ÉCART D\'INGRÉDIENTS (PPT)';

  @override
  String get noCasLabel => 'Sans CAS';

  @override
  String lowStockShareHeader(String threshold) {
    return 'Perfumer Lab — Stock faible (≤ $threshold g)';
  }

  @override
  String get rawMaterialsRestockSubject => 'Liste de réapprovisionnement';

  @override
  String thresholdLeGrams(String grams) {
    return '≤ $grams g';
  }

  @override
  String allMaterialsAboveThreshold(String grams) {
    return 'Toutes les matières dépassent $grams g.';
  }

  @override
  String casWithNumber(String cas) {
    return 'CAS $cas';
  }

  @override
  String get printShareLabelPdfBtn => 'Imprimer / Partager l\'étiquette PDF';

  @override
  String get scanBottleBatchQrTitle => 'Scanner le QR flacon / lot';

  @override
  String get pointCameraQrHint =>
      'Pointez la caméra vers une étiquette QR ou un code-barres';

  @override
  String bluetoothUnavailableError(String error) {
    return 'Bluetooth indisponible : $error';
  }

  @override
  String connectingToDevice(String device) {
    return 'Connexion à $device...';
  }

  @override
  String connectedPlaceWeight(String device) {
    return 'Connecté à $device. Posez le poids sur la balance.';
  }

  @override
  String connectionFailedError(String error) {
    return 'Échec de connexion : $error';
  }

  @override
  String get bleLabScaleTitle => 'Balance de labo BLE';

  @override
  String get stopBtn => 'Arrêter';

  @override
  String get scanBtn => 'Scanner';

  @override
  String get waitingForReading => 'En attente de lecture...';

  @override
  String get useWeightBtn => 'Utiliser ce poids';

  @override
  String get scanningForBleScales => 'Recherche de balances BLE...';

  @override
  String get noBleDevicesFound => 'Aucun appareil BLE trouvé.';

  @override
  String get unnamedBleDevice => 'Appareil BLE sans nom';

  @override
  String get attachBlotterPhotoBtn => 'Joindre une photo de touche';

  @override
  String get colorPlaceholderHint => 'Paille pâle, ambre, incolore';

  @override
  String intensityWithScore(String score) {
    return 'Intensité : $score / 5';
  }

  @override
  String approxMlLine(String ml) {
    return '≈ $ml ml';
  }

  @override
  String get wifiBridgeTitle => 'Pont Labo Wi-Fi';

  @override
  String get wifiBridgeSub =>
      'Synchronisation complète bidirectionnelle via navigateur sur Wi-Fi local';

  @override
  String get wifiBridgeStartBtn => 'Démarrer le pont Wi-Fi';

  @override
  String get wifiBridgeStopBtn => 'Arrêter le pont';

  @override
  String get wifiBridgePinLabel => 'Code PIN';

  @override
  String get wifiBridgeUrlLabel => 'Adresse locale';

  @override
  String wifiBridgeClientsConnected(int count) {
    return '$count connecté(s)';
  }

  @override
  String get wifiBridgeOfflineNote =>
      'Wi-Fi 100 % local — sans Internet ni serveur cloud.';

  @override
  String get wifiBridgeCopyUrlBtn => 'Copier l\'URL';

  @override
  String get wifiBridgeUrlCopied => 'URL copiée dans le presse-papiers';

  @override
  String get scanFormulaPhotoBtn => 'Scanner une formule';

  @override
  String get scanMaterialLabelBtn => 'Scanner l\'étiquette';

  @override
  String get ocrChooseSourceTitle => 'Scan hors ligne (sur l\'appareil)';

  @override
  String get ocrCameraOption => 'Prendre une photo';

  @override
  String get ocrGalleryOption => 'Choisir dans la photothèque';

  @override
  String get ocrNoTextFound => 'Aucun texte lisible détecté dans l\'image.';

  @override
  String get pyramidTabLabel => 'Pyramide';

  @override
  String get tabMore => 'Plus';

  @override
  String get materialIdentity => 'Identité de la matière';
}
