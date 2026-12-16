// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Perfumer Lab';

  @override
  String get tabFormulas => 'Formule';

  @override
  String get tabMaterials => 'Materie';

  @override
  String get tabReadyOils => 'Oli Pronti';

  @override
  String get tabAging => 'Maturazione';

  @override
  String get tabUtilities => 'Strumenti';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get create => 'Crea';

  @override
  String get done => 'Fine';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Modifica';

  @override
  String get delete => 'Elimina';

  @override
  String get remove => 'Rimuovi';

  @override
  String get apply => 'Applica';

  @override
  String get all => 'Tutto';

  @override
  String allCount(int count) {
    return 'Tutto ($count)';
  }

  @override
  String errorPrefix(String err) {
    return 'Errore: $err';
  }

  @override
  String get formulasLabTitle => 'Laboratorio Formule';

  @override
  String get noFormulasTitle => 'Nessuna formula creata';

  @override
  String get noFormulasSubtitle => 'Tocca + per creare la tua prima formula.';

  @override
  String get createFormula => 'Crea formula';

  @override
  String get activeTrials => 'Prove attive';

  @override
  String get formulationsSub => 'formule';

  @override
  String get ifra51st => 'IFRA 51a';

  @override
  String get compliantSub => 'conformi';

  @override
  String get readyLabel => 'Pronte';

  @override
  String get balancedSub => 'bilanciate';

  @override
  String get concentrate => 'Concentrato';

  @override
  String get edp => 'EdP';

  @override
  String get edt => 'EdT';

  @override
  String get ifraAlert => 'Avviso IFRA';

  @override
  String get ifra51Pass => 'IFRA 51 OK';

  @override
  String get pureConcentrate => 'Concentrato Puro';

  @override
  String get eauDeParfum => 'Eau de Parfum';

  @override
  String get eauDeToilette => 'Eau de Toilette';

  @override
  String get volatilityProfile => 'Profilo di volatilità';

  @override
  String materialsCount(int count) {
    return '$count materie';
  }

  @override
  String get inspector => 'Ispeziona';

  @override
  String get compound => 'Pesa';

  @override
  String get newFormula => 'Nuova formula';

  @override
  String get editFormula => 'Modifica formula';

  @override
  String get formulaNameRequired => 'Nome richiesto';

  @override
  String get formulaNameRequiredMsg => 'Inserisci un nome per la tua formula.';

  @override
  String get accordIdentity => 'Identità dell\'accordo';

  @override
  String get formulaNameLabel => 'Nome formula *';

  @override
  String get versionLabel => 'Versione';

  @override
  String get descriptionNotesLabel => 'Descrizione / Note';

  @override
  String get concentrationTarget => 'Concentrazione target';

  @override
  String get customTargetPercent => 'Target personalizzato %';

  @override
  String get customSegment => 'Pers.';

  @override
  String get concentrationHelper =>
      'La concentrazione determina il rapporto tra olio e alcol durante la preparazione.';

  @override
  String get formulaIntegrity => 'Equilibrio formula';

  @override
  String balancedPercent(String percent) {
    return '$percent% Bilanciata';
  }

  @override
  String get ifraComplianceCheck => 'Verifica IFRA';

  @override
  String ifraSafetyAlertTitle(int count) {
    return 'Avviso IFRA: $count materia limitata';
  }

  @override
  String ifraSafetyAlertDesc(String category) {
    return 'Supera il limite IFRA $category o contiene una sostanza vietata.';
  }

  @override
  String ifraCompliantTitle(String category) {
    return 'Conforme IFRA 51a ($category)';
  }

  @override
  String get ifraCompliantDesc =>
      'Tutte le materie rispettano i limiti cutanei.';

  @override
  String get olfactoryVolatility => 'Volatilità olfattiva';

  @override
  String get partsPer1000 => 'Parti / 1000';

  @override
  String get weight100g => 'Peso (100g)';

  @override
  String get pureActive => 'Attivo puro';

  @override
  String get topNotes => 'Note di testa';

  @override
  String get heartNotes => 'Note di cuore';

  @override
  String get baseNotes => 'Note di fondo';

  @override
  String get topNote => 'Nota di testa';

  @override
  String get heartNote => 'Nota di cuore';

  @override
  String get baseNote => 'Nota di fondo';

  @override
  String get topShort => 'Testa';

  @override
  String get heartShort => 'Cuore';

  @override
  String get baseShort => 'Fondo';

  @override
  String get addIngredientBtn => 'Ingrediente';

  @override
  String get scaleAndCompound => 'Pesa & Prepara';

  @override
  String get duplicateAsMod => 'Duplica come Mod';

  @override
  String get deleteFormula => 'Elimina formula';

  @override
  String get duplicateModTitle => 'Duplica come Mod';

  @override
  String get duplicateModDesc =>
      'Crea una variante mantenendo intatta l\'originale.';

  @override
  String get duplicateBtn => 'Duplica';

  @override
  String get deleteFormulaTitle => 'Eliminare la formula?';

  @override
  String deleteFormulaMsg(String name) {
    return 'Vuoi davvero eliminare \"$name\" definitivamente?';
  }

  @override
  String get noIngredientsYet => 'Nessun ingrediente';

  @override
  String get noIngredientsHint => 'Tocca + Ingrediente in basso per iniziare.';

  @override
  String get addIngredientTitle => 'Aggiungi ingrediente';

  @override
  String get editIngredientTitle => 'Modifica ingrediente';

  @override
  String get rawMaterialSection => 'MATERIA PRIMA';

  @override
  String get concentrationUnit => 'UNITÀ DI CONCENTRAZIONE';

  @override
  String get amountPpt => 'Quantità (ppt) *';

  @override
  String get amountPercent => 'Quantità (%) *';

  @override
  String get specifiedDilution => 'Diluizione specificata %';

  @override
  String get equivalentConversion => 'Conversione equivalente:';

  @override
  String get noMaterialsInCatalog => 'Nessuna materia prima in catalogo.';

  @override
  String compoundingTitle(String name) {
    return 'Preparazione: $name';
  }

  @override
  String targetBadge(String grams) {
    return 'Target ${grams}g';
  }

  @override
  String get cumulative => 'Cumulativo';

  @override
  String get targetMass => 'Massa target';

  @override
  String get yieldLabel => 'Progresso';

  @override
  String get nextToWeigh => 'Prossimo da pesare';

  @override
  String get weighBtn => 'Pesa';

  @override
  String get allIngredientsWeighed => 'Tutti gli ingredienti pesati';

  @override
  String get finishCompounding => 'Completa & Scala scorte';

  @override
  String get compoundingComplete => 'Preparazione completata';

  @override
  String get ifraSafetyAdvisory => 'Avviso sicurezza IFRA';

  @override
  String get acknowledgeProceed => 'Conferma & Procedi';

  @override
  String get rawMaterialsTitle => 'Materie Prime';

  @override
  String get searchRawMaterials => 'Cerca materie prime';

  @override
  String get noRawMaterialsYet => 'Nessuna materia prima';

  @override
  String get noMatchingMaterials => 'Nessun risultato';

  @override
  String get tapPlusMaterial => 'Tocca + per catalogare la prima materia.';

  @override
  String get tryAdjustingSearch => 'Prova a cambiare ricerca o filtro.';

  @override
  String get vessels => 'Flaconi';

  @override
  String get inStock => 'In scorta';

  @override
  String get lowStock => 'Scorta bassa';

  @override
  String get newMaterial => 'Nuova materia';

  @override
  String get editMaterial => 'Modifica materia';

  @override
  String get discardChangesTitle => 'Scartare le modifiche?';

  @override
  String get discardChangesMsg => 'Le modifiche non salvate andranno perse.';

  @override
  String get discardChanges => 'Scarta';

  @override
  String get keepEditing => 'Continua';

  @override
  String get materialNameRequired => 'Nome richiesto';

  @override
  String get materialNameRequiredMsg => 'Inserisci un nome per salvare.';

  @override
  String get materialNameLabel => 'Nome materia *';

  @override
  String get casNumberLabel => 'Numero CAS';

  @override
  String get botanicalNameLabel => 'Nome botanico';

  @override
  String get iupacNameLabel => 'Nome IUPAC';

  @override
  String get olfactoryPyramidNote => 'PIRAMIDE OLFATTIVA';

  @override
  String get categoriesSection => 'CATEGORIE';

  @override
  String get dilutionBenchStock => 'DILUIZIONE & SCORTE';

  @override
  String get stockDilution => 'Diluizione scorta %';

  @override
  String get defaultSolvent => 'Solvente predefinito';

  @override
  String get stockAvailable => 'Scorta disponibile (g)';

  @override
  String get costPerGram => 'Costo al grammo (\$)';

  @override
  String get materialProfile => 'PROFILO MATERIA';

  @override
  String get densityLabel => 'Densità (g/cm³)';

  @override
  String get odorLifeLabel => 'Persistenza su mouillette';

  @override
  String get idealMaxIfra => 'Max ideale % (IFRA)';

  @override
  String get safetyClassification => 'CLASSIFICAZIONE SICUREZZA';

  @override
  String get referencesNotes => 'RIFERIMENTI & NOTE';

  @override
  String get tgscLink => 'Link TGSC';

  @override
  String get perfumerNotes => 'Note del profumiere';

  @override
  String get hazardFlammable => 'Infiammabile';

  @override
  String get hazardIrritant => 'Irritante';

  @override
  String get hazardHealth => 'Rischio salute';

  @override
  String get hazardEnvironmental => 'Ambientale';

  @override
  String get hazardCorrosive => 'Corrosivo';

  @override
  String get hazardAcuteToxic => 'Tossico acuto';

  @override
  String get readyOilsTitle => 'Oli Profumati Pronti';

  @override
  String get noReadyOilsYet => 'Nessun olio pronto';

  @override
  String get tapPlusReadyOil => 'Tocca + per aggiungere oli pronti.';

  @override
  String get addReadyOil => 'Aggiungi olio';

  @override
  String get diluteAndBottle => 'Diluisci';

  @override
  String get agingTitle => 'Maturazione & Lotti';

  @override
  String get maturation => 'Maturazione';

  @override
  String get maceration => 'Macerazione';

  @override
  String get noAgingBatches => 'Nessun lotto attivo';

  @override
  String get noAgingBatchesMsg =>
      'Prepara una formula o diluisci un olio per iniziare.';

  @override
  String get maturationOil => 'Maturazione • Concentrato';

  @override
  String get macerationPerfume => 'Macerazione • Profumo';

  @override
  String get editBatch => 'Modifica lotto';

  @override
  String get logSensoryCheck => 'Valutazione olfattiva';

  @override
  String get maturityTargetReached => 'Obiettivo raggiunto!';

  @override
  String daysRemaining(int days) {
    return '$days giorni rimanenti';
  }

  @override
  String dayOfTarget(int current, int target) {
    return 'Giorno $current di $target';
  }

  @override
  String get labUtilitiesTitle => 'Strumenti Lab';

  @override
  String get appPreferencesSection => 'Preferenze app';

  @override
  String get appearanceTitle => 'Aspetto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get languageTitle => 'Lingua';

  @override
  String get labCalculatorsSection => 'Calcolatori';

  @override
  String get alcoholGaugingTitle => 'Gradazione alcolica';

  @override
  String get alcoholGaugingSub =>
      'Diluisci 96° a 80° o 70° con fattore di contrazione';

  @override
  String get solventDensityTitle => 'Densità e massa solventi';

  @override
  String get solventDensitySub => 'Converti ml in grammi tramite DPG, TEC, IPM';

  @override
  String get ifraLimitsTitle => 'Limiti IFRA 51° Emendamento';

  @override
  String get ifraLimitsSub => 'Cerca 263 standard e 302 estratti naturali';

  @override
  String get formulasBackupsSection => 'Backup ed esportazione';

  @override
  String get backupDatabaseTitle => 'Backup database (JSON)';

  @override
  String get backupDatabaseSub => 'Esporta formule, materie e lotti';

  @override
  String get restoreDatabaseTitle => 'Ripristina database (JSON)';

  @override
  String get restoreDatabaseSub => 'Importa un backup JSON salvato';

  @override
  String get exportCsvTitle => 'Esporta catalogo materie (CSV)';

  @override
  String get exportCsvSub => 'Scarica foglio inventario';

  @override
  String get restoreCompleteTitle => 'Ripristino completato';

  @override
  String get restoreFailedTitle => 'Ripristino fallito';

  @override
  String get ifraLibraryTitle => 'Libreria IFRA 51a';

  @override
  String get addBtn => 'Aggiungi';

  @override
  String get updateBtn => 'Aggiorna';

  @override
  String get invalidQuantityTitle => 'Quantità non valida';

  @override
  String get invalidQuantityMsg => 'Inserisci una quantità maggiore di 0.';

  @override
  String get removeIngredientBtn => 'Rimuovi ingrediente';

  @override
  String removeIngredientTitle(String name) {
    return 'Rimuovere «$name»?';
  }

  @override
  String get removeIngredientMsg =>
      'Questo ingrediente verrà rimosso dalla formula.';

  @override
  String dilutionShort(String percent) {
    return 'diluizione $percent%';
  }

  @override
  String ifraViolationShort(String exposure, String max) {
    return 'Violazione IFRA: $exposure% > Max $max%';
  }

  @override
  String ifraSafeShort(String cat, String exposure, String max) {
    return 'Conforme IFRA ($cat): $exposure% (Max $max%)';
  }

  @override
  String get ifraSafetyViolations => 'Violazioni sicurezza IFRA';

  @override
  String targetWithGrams(String grams) {
    return 'Obiettivo: $grams g';
  }

  @override
  String stockWithGrams(String grams) {
    return 'Scorta $grams g';
  }

  @override
  String noteWithDilution(String note, String dilution, String grams) {
    return '$note • $dilution% • Scorta $grams g';
  }

  @override
  String get setTargetBatchSize => 'Imposta dimensione lotto';

  @override
  String get gramsUnit => 'grammi';

  @override
  String recordWeightTitle(String name) {
    return 'Registra peso: $name';
  }

  @override
  String recordWeightMsg(String grams) {
    return 'Obiettivo: $grams g\nPosiziona il becher, tara e pesa.';
  }

  @override
  String get recordScaleWeightBtn => 'Registra peso e segna completato';

  @override
  String get incompleteCompoundingTitle => 'Preparazione incompleta';

  @override
  String incompleteCompoundingMsg(int count) {
    return '$count ingrediente/i non pesato/i. Terminare comunque e scalare le scorte?';
  }

  @override
  String get returnToScale => 'Torna alla bilancia';

  @override
  String get finishAnyway => 'Termina comunque';

  @override
  String get dilutionProperties => 'DILUIZIONE E PROPRIETÀ';

  @override
  String get dilutionRatio => 'Rapporto di diluizione';

  @override
  String get odorIntensity => 'Intensità olfattiva';

  @override
  String get odorLifeBlotter => 'Persistenza su mouillette';

  @override
  String get specificGravity => 'Densità specifica';

  @override
  String get ifraMaxUsage => 'Limite max IFRA';

  @override
  String get inventoryCosts => 'SCORTE E COSTI';

  @override
  String get currentStock => 'Scorta attuale';

  @override
  String get inventoryValue => 'Valore scorte';

  @override
  String get nomenclature => 'NOMENCLATURA';

  @override
  String get perfumerNotesSection => 'NOTE DEL PROFUMIERE';

  @override
  String get editMaterialInfo => 'Modifica materia prima';

  @override
  String get deleteMaterial => 'Elimina materia prima';

  @override
  String deleteMaterialTitle(String name) {
    return 'Eliminare «$name»?';
  }

  @override
  String get deleteMaterialMsg =>
      'Questa materia prima verrà eliminata definitivamente.';

  @override
  String get ifraProfileSection => 'PROFILO IFRA 51° EMENDAMENTO';

  @override
  String get riskEndpoint => 'Criterio di rischio';

  @override
  String get viewAll18Ifra => 'Vedi tutte le 18 categorie IFRA e note';

  @override
  String get naturalExtractNcs => 'Estratto naturale (NCS)';

  @override
  String get regulatedConstituents => 'Costituenti regolamentati';

  @override
  String supplierLotLine(String supplier, String lot) {
    return 'Fornitore: $supplier • Lotto: $lot';
  }

  @override
  String get editReadyOil => 'Modifica olio profumato';

  @override
  String get oilNameRequired => 'Nome richiesto';

  @override
  String get oilNameRequiredMsg => 'Inserisci un nome per l\'olio profumato.';

  @override
  String deleteReadyOilTitle(String name) {
    return 'Eliminare «$name»?';
  }

  @override
  String get deleteReadyOilMsg =>
      'Questo olio profumato verrà eliminato definitivamente.';

  @override
  String get deleteReadyOilBtn => 'Elimina olio profumato';

  @override
  String get oilInfoSection => 'INFORMAZIONI OLIO';

  @override
  String get oilNameLabel => 'Nome olio *';

  @override
  String get supplierLabel => 'Fornitore';

  @override
  String get lotBatchLabel => 'N° Lotto';

  @override
  String get inventoryDosageSection => 'SCORTE E DOSAGGIO';

  @override
  String get stockGramsLabel => 'Scorta (g)';

  @override
  String get recDosageLabel => 'Dosaggio cons. %';

  @override
  String get costGramLabel => 'Costo / Grammo (\$)';

  @override
  String get notesLabel => 'Note';

  @override
  String get foDilutionRecipe => 'Ricetta diluizione FO';

  @override
  String get batchTargets => 'Obiettivi lotto';

  @override
  String get batchNameLabel => 'Nome lotto';

  @override
  String get totalFinishedWeight => 'Peso totale finito (g)';

  @override
  String get concentrationPercentLabel => 'Concentrazione (%)';

  @override
  String get distilledWaterLabel => 'Acqua distillata';

  @override
  String get benchScaleRecipe => 'Ricetta per bilancia da banco';

  @override
  String get fragranceOilFo => 'Olio profumato (FO)';

  @override
  String get perfumersAlcohol96 => 'Alcol da profumeria 96°';

  @override
  String get distilledWater => 'Acqua distillata';

  @override
  String ofTotalSolution(String percent) {
    return '$percent% della soluzione totale';
  }

  @override
  String get totalBatchWeight => 'Peso totale lotto';

  @override
  String get startMaceration30d => 'Avvia macerazione (30g)';

  @override
  String get macerationStartedTitle => 'Lotto di macerazione avviato';

  @override
  String macerationStartedMsg(String batch) {
    return 'Lotto $batch creato e attivo in Invecchiamento.';
  }

  @override
  String get greatBtn => 'Ottimo';

  @override
  String batchConcLine(String grams, String conc) {
    return 'Lotto: ${grams}g • Concentrazione: $conc%';
  }

  @override
  String get editAgingBatch => 'Modifica lotto';

  @override
  String get batchDetailsSection => 'DETTAGLI LOTTO';

  @override
  String get batchNameReqLabel => 'Nome lotto *';

  @override
  String get batchCodeLabel => 'Codice lotto';

  @override
  String get agingStageSection => 'FASE';

  @override
  String get macerationPerfumeStage => 'Macerazione (Profumo)';

  @override
  String get maturationOilStage => 'Maturazione (Olio)';

  @override
  String get parametersSection => 'PARAMETRI';

  @override
  String get targetDaysLabel => 'Giorni obiettivo';

  @override
  String get totalBatchGramsLabel => 'Peso totale (g)';

  @override
  String get markBatchCompleted => 'Segna lotto come completato';

  @override
  String get markBatchCompletedTitle => 'Segnare il lotto come completato?';

  @override
  String get markBatchCompletedMsg =>
      'Il lotto verrà spostato nello storico completato.';

  @override
  String get completeBatchBtn => 'Completa lotto';

  @override
  String get deleteAgingBatchBtn => 'Elimina lotto';

  @override
  String get deleteAgingBatchMsg =>
      'Questo lotto e le sue valutazioni saranno eliminati definitivamente.';

  @override
  String evaluationDayTitle(int day) {
    return 'Valutazione: Giorno $day';
  }

  @override
  String get visualClarity => 'Limpidezza visiva';

  @override
  String get crystalClear => 'Cristallino';

  @override
  String get slightHaze => 'Leggera foschia';

  @override
  String get sediment => 'Sedimento';

  @override
  String get solutionColor => 'Colore soluzione';

  @override
  String get sensoryMaturityScores => 'Punteggi sensoriali (1–5)';

  @override
  String get alcoholSoftness => 'Morbidezza e dissipazione alcol';

  @override
  String get blendBalanceHarmony => 'Equilibrio e armonia';

  @override
  String get chillFilteredQuestion => 'Filtrato a freddo?';

  @override
  String get perfumerSensoryLog => 'Diario sensoriale profumiere';

  @override
  String get sensoryLogPlaceholder =>
      'Note di testa, persistenza di fondo, difetti';

  @override
  String get targetCompoundBatch => 'LOTTO TARGET';

  @override
  String get targetFinalVolumeMl => 'Volume finale target (ml)';

  @override
  String get targetStrengthAbv => 'Titolo target (% ABV / °)';

  @override
  String get startingSpiritAbv => 'Alcol di partenza (es. 96°)';

  @override
  String get requiredQuantitiesContraction =>
      'QUANTITÀ RICHIESTE (CON CONTRAZIONE)';

  @override
  String get baseSpiritVolume => 'Volume alcol base:';

  @override
  String get distilledWaterVolume => 'Volume acqua distillata:';

  @override
  String get alcoholContractionNote =>
      'Nota: include la compensazione di contrazione etanolo-acqua a 20°C.';

  @override
  String get selectSolvent => 'Seleziona solvente';

  @override
  String get mlToGrams => 'ml → grammi';

  @override
  String get gramsToMl => 'grammi → ml';

  @override
  String get inputVolumeMl => 'Volume inserito (ml)';

  @override
  String get inputMassGrams => 'Massa inserita (grammi)';

  @override
  String calculatedValueDensity(String density) {
    return 'Valore calcolato (densità $density g/cm³)';
  }

  @override
  String get targetWeightScale => 'Peso target (bilancia):';

  @override
  String get volumeLabel => 'Volume:';

  @override
  String standardsCount(int count) {
    return 'Standard ($count)';
  }

  @override
  String naturalExtractsCount(int count) {
    return 'Estratti naturali ($count)';
  }

  @override
  String searchStandardsHint(int count) {
    return 'Cerca $count standard, CAS, sinonimo';
  }

  @override
  String searchNcsHint(int count) {
    return 'Cerca $count oli essenziali, CAS';
  }

  @override
  String get restrictedFilter => 'Limitato';

  @override
  String get prohibitedFilter => 'Vietato';

  @override
  String get specificationFilter => 'Specifica';

  @override
  String get noMatchingIfraStandards => 'Nessuno standard IFRA corrispondente';

  @override
  String get noMatchingNaturalExtracts =>
      'Nessun estratto naturale corrispondente';

  @override
  String get cat4Max => 'Max Cat 4';

  @override
  String get synonymsSection => 'Sinonimi';

  @override
  String get officialNotesSpecs => 'Note ufficiali e specifiche';

  @override
  String get all18IfraLimits => 'Limiti delle 18 categorie IFRA';

  @override
  String ifraRegulatedConstituents(int count) {
    return 'Costituenti regolamentati IFRA ($count)';
  }

  @override
  String deadlinesLine(String newDate, String existingDate) {
    return 'Scadenze — Nuovi: $newDate • Esistenti: $existingDate';
  }

  @override
  String get detailsBtn => 'Dettagli';

  @override
  String get agingBatchDetailsTitle => 'Dettagli lotto';

  @override
  String get elapsedTimeLabel => 'Tempo trascorso';

  @override
  String get remainingTimeLabel => 'Tempo rimanente';

  @override
  String get alcoholUsedLabel => 'Alcol base';

  @override
  String get waterPercentLabel => 'Acqua %';

  @override
  String get sensoryHistorySection => 'VALUTAZIONI SENSORIALI';

  @override
  String get noEvaluationsYet => 'Nessuna valutazione registrata.';

  @override
  String daysShortUnit(int days) {
    return '${days}g';
  }

  @override
  String get odorProfilesSection => 'PROFILI OLFATTIVI';

  @override
  String get selectOdorProfilesBtn => 'Seleziona o aggiungi profili';

  @override
  String get odorSchoolLabel => 'Classificazione olfattiva';

  @override
  String get addCustomOdorBtn => 'Aggiungi manuale';

  @override
  String get addCustomOdorTitle => 'Nuovo profilo olfattivo';

  @override
  String get odorProfileNameLabel => 'Nome profilo *';

  @override
  String get odorProfileDescLabel => 'Descrizione (opzionale)';

  @override
  String get chooseColorLabel => 'Colore';

  @override
  String get odorTypeLabel => 'Tipo di profilo';

  @override
  String get primaryOdorFamily => 'Famiglia principale';

  @override
  String get secondarySubProfile => 'Sottoprofilo esistente';

  @override
  String get parentFamilyLabel => 'Famiglia principale';

  @override
  String get searchOdorProfilesHint => 'Cerca famiglie e sottoprofili';

  @override
  String get noOdorProfilesSelected => 'Nessun profilo olfattivo assegnato.';

  @override
  String get formulaOdorProfileTitle => 'Profilo olfattivo della formula';

  @override
  String get subProfilesHint =>
      'Tocca una famiglia per selezionare i sottoprofili';

  @override
  String get odorManagerTitle => 'Categorie olfattive';

  @override
  String get manageOdorsBtn => 'Gestisci / Importa';

  @override
  String get uploadOdorDataTitle => 'Carica dati categorie olfattive';

  @override
  String get uploadOdorDataSub =>
      'Carica un file JSON personalizzato oppure scegli una lista predefinita.';

  @override
  String get tapPickJsonFile => 'Tocca per scegliere un file JSON';

  @override
  String get orChoosePresetReplace =>
      'Oppure scegli una lista predefinita (sostituisce i dati attuali)';

  @override
  String get loadPresetBtn => 'Carica lista';

  @override
  String get disclaimerTitle => 'Esclusione di responsabilità';

  @override
  String get disclaimerBody =>
      'Queste liste predefinite sono fornite a scopo di riferimento e possono contenere interpretazioni personalizzate. I marchi appartengono ai rispettivi proprietari.';

  @override
  String get totalCategoriesStat => 'Totale categorie';

  @override
  String get totalProfilesStat => 'Totale profili';

  @override
  String get linkedMaterialsStat => 'Materie collegate';

  @override
  String get latestCategoryStat => 'Ultima categoria';

  @override
  String get orderLabel => 'Ordine';

  @override
  String get usageLabel => 'Utilizzo';

  @override
  String get profilesCountLabel => 'Profili';

  @override
  String get emptyOdorWorkspaceTitle => 'Nessuna categoria ancora';

  @override
  String get emptyOdorWorkspaceSub =>
      'Aggiungi profili manualmente, carica un JSON o usa una lista predefinita.';

  @override
  String get addCategoryBtn => 'Aggiungi categoria';

  @override
  String get importJsonOrPresetBtn => 'Carica JSON / Liste';

  @override
  String get editOdorProfileTitle => 'Modifica profilo';

  @override
  String confirmDeleteOdorTitle(String name) {
    return 'Eliminare «$name»?';
  }

  @override
  String get confirmDeleteOdorMsg =>
      'Questo elemento verrà rimosso dalla tua lista attiva.';

  @override
  String importSuccessMsg(int categories, int profiles) {
    return 'Caricate $categories categorie e $profiles profili olfattivi.';
  }

  @override
  String get importInvalidJsonMsg =>
      'Impossibile leggere il file JSON delle categorie olfattive.';

  @override
  String odorCategoriesSummary(int categories, int profiles) {
    return '$categories categorie • $profiles profili';
  }

  @override
  String get searchOdorsShort => 'Cerca odori...';

  @override
  String get tabCosting => 'Costi';

  @override
  String get costingTitle => 'Costi e prezzi';

  @override
  String get pricingDefaultsTitle => 'Impostazioni prezzi e densità';

  @override
  String get inventoryValuationTitle => 'Valutazione inventario';

  @override
  String get materialsStockValue => 'Valore materie prime';

  @override
  String get readyOilsStockValue => 'Valore oli pronti';

  @override
  String get totalLabStockValue => 'Valore totale stock';

  @override
  String get currencyLabel => 'Valuta';

  @override
  String get alcoholCostPerLiterLabel => 'Costo alcol / L';

  @override
  String get alcoholDensityLabel => 'Densità alcol (g/ml)';

  @override
  String get solventCostPerGramLabel => 'Costo solvente / g';

  @override
  String get oilDensityFallbackLabel => 'Densità olio predefinita (g/ml)';

  @override
  String get packagingDefaultsSection =>
      'CONFEZIONAMENTO PREDEFINITO (FLACONE + TAPPO + SCATOLA)';

  @override
  String get defaultPricingRuleLabel => 'Regola prezzo predefinita';

  @override
  String get multiplierModeLabel => 'Moltiplicatore ×';

  @override
  String get marginModeLabel => 'Margine %';

  @override
  String get multiplierValueLabel => 'Moltiplicatore costo (×)';

  @override
  String get marginPercentValueLabel => 'Margine lordo (%)';

  @override
  String get concentrateCostPerGramLabel => 'Concentrato / g';

  @override
  String get concentrateCostPer100gLabel => 'Concentrato / 100g';

  @override
  String unpricedWarningBanner(int count) {
    return '$count ingrediente/i senza prezzo';
  }

  @override
  String get alcoholNotPricedNote =>
      'Il costo dell\'alcol è impostato su 0. Configuralo nelle impostazioni per il COGS completo.';

  @override
  String get concentrationLabel => 'Concentrazione %';

  @override
  String get oilDensityLabel => 'Densità olio (g/ml)';

  @override
  String get resetAutoLabel => 'Auto';

  @override
  String get bottleSizeCol => 'Flacone';

  @override
  String get oilCostCol => 'Olio';

  @override
  String get alcoholPackagingCol => 'Alcol + Conf';

  @override
  String get netCostCol => 'Costo netto';

  @override
  String get sellingPriceCol => 'Vendita';

  @override
  String get netProfitCol => 'Profitto';

  @override
  String get saveCustomPricingBtn => 'Salva prezzi personalizzati';

  @override
  String get resetToLabDefaultsBtn => 'Ripristina predefiniti';

  @override
  String get savePriceSnapshotBtn => 'Salva snapshot prezzo';

  @override
  String snapshotSavedDelta(String price, String delta) {
    return 'Salvato: $price ($delta)';
  }

  @override
  String get customOverridesBadge => 'Personalizzato';

  @override
  String get productionCostLabel => 'Costo di produzione';

  @override
  String unpricedItemsSuffix(int count) {
    return '(+$count senza prezzo)';
  }

  @override
  String costPerGramWithCurrency(String currency) {
    return 'Costo al grammo ($currency)';
  }

  @override
  String costGramLabelWithCurrency(String currency) {
    return 'Costo / Grammo ($currency)';
  }

  @override
  String bottleMlLabel(int size) {
    return '$size ml';
  }

  @override
  String get packagingCostLabel => 'Confezione';

  @override
  String get alcoholAndSolventSection => 'ALCOL E SOLVENTE';

  @override
  String get pricingRuleSection => 'REGOLA PREZZI';

  @override
  String get bottlePricingSection => 'PREZZI FLACONI (10 / 30 / 50 / 100 ML)';

  @override
  String get searchCostingHint => 'Cerca formule o oli pronti';

  @override
  String get noCostingItemsYet => 'Nessuna fragranza da prezzare';

  @override
  String itemsCountLabel(int count) {
    return '$count elementi';
  }

  @override
  String bottleWeightsBreakdown(String oilGrams, String alcoholGrams) {
    return '‎$oilGrams g olio • ‎$alcoholGrams g alc.';
  }

  @override
  String bottleWeightsWithWater(
    String oilGrams,
    String alcoholGrams,
    String waterGrams,
  ) {
    return '‎$oilGrams g olio • ‎$alcoholGrams g alc. • ‎$waterGrams g acqua';
  }

  @override
  String hiddenCasReference(String count) {
    return 'Riferimento CAS nascosto ($count)';
  }

  @override
  String get typeCasAutoFillHint =>
      'Inserisci n° CAS per compilare limite IFRA e sicurezza';

  @override
  String noEntryFoundForCas(String cas) {
    return 'Nessuna voce trovata per $cas';
  }

  @override
  String get ifraGuideMaxMatchTitle => 'Corrispondenza IFRA 51ª e guida max';

  @override
  String get typeNameOrCasHint =>
      'Inserisci nome o CAS per cercare in IFRA e Materiali';

  @override
  String get applyLabel => 'Applica';

  @override
  String get catNatural => 'Naturale';

  @override
  String get catSynthetic => 'Sintetico';

  @override
  String get catEssentialOil => 'Olio essenziale';

  @override
  String get catAbsolute => 'Assoluta';

  @override
  String get catIsolate => 'Isolato';

  @override
  String get catMix => 'Miscela';

  @override
  String get catSolvent => 'Solvente';

  @override
  String get ghsFlammable => 'INFIAMMABILE';

  @override
  String get ghsIrritant => 'IRRITANTE';

  @override
  String get ghsToxic => 'TOSSICO';

  @override
  String get ghsCorrosive => 'CORROSIVO';

  @override
  String get ghsEnvironmental => 'AMBIENTALE';

  @override
  String get ghsHealthHazard => 'PERICOLO SALUTE';

  @override
  String get ghsOxidizer => 'COMBURENTE';

  @override
  String get ghsExplosive => 'ESPLOSIVO';

  @override
  String get ghsCompressedGas => 'GAS COMPRESSO';

  @override
  String get gramUnitShort => 'g';

  @override
  String get exportFormulaPdf => 'Esporta / Stampa PDF';

  @override
  String get ifraCat1Desc => 'Cat 1 · Labbra e orale';

  @override
  String get ifraCat2Desc => 'Cat 2 · Deodoranti';

  @override
  String get ifraCat3Desc => 'Cat 3 · Viso / pelle rasata';

  @override
  String get ifraCat4Desc => 'Cat 4 · Profumeria fine';

  @override
  String get ifraCat5ADesc => 'Cat 5A · Lozione corpo';

  @override
  String get ifraCat9Desc => 'Cat 9 · Sapone / a risciacquo';

  @override
  String get ifraCat10ADesc => 'Cat 10A · Diffusori / casa';

  @override
  String get ifraCat12Desc => 'Cat 12 · Candele / deodoranti';

  @override
  String get ifra51stProhibited => 'VIETATO IFRA 51ª';

  @override
  String get bottleQrLabel => 'Etichetta QR flacone';

  @override
  String get compareFormulas => 'Confronta formule';

  @override
  String get normalizeTo1000Ppt => 'Normalizza a 1.000 ppt';

  @override
  String get smartPasteIngredients => 'Incolla intelligente ingredienti';

  @override
  String get saveAsReusableAccord => 'Salva come accordo riutilizzabile';

  @override
  String get insertSavedAccord => 'Inserisci accordo salvato';

  @override
  String get blotterLongevityTimer => 'Timer persistenza su mouillette';

  @override
  String accordPartsTitle(String name, String count) {
    return '$name ($count parti)';
  }

  @override
  String get explodeAccordIntoMaterials => 'Esplodi accordo in materie prime';

  @override
  String get editAccordQuantity => 'Modifica quantità accordo';

  @override
  String accordSuffix(String name) {
    return 'Accordo $name';
  }

  @override
  String get formulaNamePlaceholder => 'Nome formula';

  @override
  String get versionModTagPlaceholder => 'Versione / tag Mod';

  @override
  String get stabilitySchiffTitle => 'Rischio base di Schiff e imbrunimento';

  @override
  String get stabilitySchiffDetail =>
      'Vanillina/aldeidi combinati con metil antranilato o indolo possono scurire notevolmente durante la macerazione.';

  @override
  String get stabilityVanillinTitle => 'Viraggio colore da alta vanillina';

  @override
  String get stabilityVanillinDetail =>
      'Oltre l\'8% di vanillina/etilvanillina pura può imbrunire ai raggi UV; conservare in vetro ambrato.';

  @override
  String get stabilityAldehydeTitle => 'Avviso ossidazione aldeidi';

  @override
  String get stabilityAldehydeDetail =>
      'Elevato carico di aldeidi/citrale senza BHT o tocoferolo; conservare al fresco sotto azoto se possibile.';

  @override
  String get stabilityCloudinessTitle =>
      'Possibile torbidità a bassa concentrazione';

  @override
  String get stabilityCloudinessDetail =>
      'Alta quota di terpeni/agrumi (>25%) sotto il 12% può velarsi aggiungendo acqua; filtrare a freddo.';

  @override
  String benchIfraWarningContent(String violations, String conc) {
    return 'Questa formula contiene $violations ingrediente/i con restrizioni oltre i limiti sicuri al $conc%.\n\nProcedi solo per valutazione tecnica o test su mouillette.';
  }

  @override
  String get batchMassColon => 'Massa lotto:';

  @override
  String requiredMaterialsCount(String count) {
    return 'MATERIE RICHIESTE ($count)';
  }

  @override
  String lowStockCount(String count) {
    return '$count scorte basse';
  }

  @override
  String dilutionStockLine(String dilution, String stock) {
    return '$dilution% · Scorta $stock g';
  }

  @override
  String startCompoundingMass(String grams) {
    return 'Inizia pesata (${grams}g)';
  }

  @override
  String get stepLabel => 'Passaggio';

  @override
  String noteStepTag(String note, String index) {
    return '$note · #$index';
  }

  @override
  String get prepListBtn => 'Lista prep.';

  @override
  String dilutionStockDetail(String dilution, String stock) {
    return 'Diluizione $dilution% · Scorta: $stock g';
  }

  @override
  String targetVolumeDensity(String density) {
    return 'VOLUME TARGET (d=$density)';
  }

  @override
  String get targetWeightHeader => 'PESO TARGET';

  @override
  String get switchToGrams => 'Passa a g';

  @override
  String get tapForMl => 'Tocca per ml';

  @override
  String get doneNextMaterial => 'Fatto · Materia successiva';

  @override
  String get previousStepBtn => '← Precedente';

  @override
  String get skipStepBtn => 'Salta →';

  @override
  String batchWithNumber(String batch) {
    return 'Lotto $batch';
  }

  @override
  String get yieldWeighedLabel => 'RESA PESATA';

  @override
  String get agingStageLabel => 'FASE MATURAZIONE';

  @override
  String get maturation14dValue => 'Maturazione (14g)';

  @override
  String get inventoryLabel => 'INVENTARIO';

  @override
  String deductedCountValue(String count) {
    return '$count scalati';
  }

  @override
  String get stockDeductionSummary => 'RIEPILOGO SCALO SCORTE';

  @override
  String deductedGramsLine(String grams) {
    return 'Scalati: $grams g';
  }

  @override
  String gramsLeftShort(String grams) {
    return '$grams g rimasti';
  }

  @override
  String get depletedDeficit => 'Scorta esaurita';

  @override
  String get lowStockAlert => 'Avviso scorte basse';

  @override
  String get exportLabBatchSheetBtn =>
      'Esporta scheda lotto (Stampa / Condividi)';

  @override
  String get calcMacerationBtn => 'Calcola alcol e acqua per macerazione (g)';

  @override
  String get dilutionMakerTitle => 'Calcolatore diluizioni';

  @override
  String get dilutionMakerSub =>
      'Prepara diluizioni 10% / 1% e scala le scorte';

  @override
  String get macerationDilutionTitle => 'Diluizione macerazione (g)';

  @override
  String get macerationDilutionSub =>
      'Calcola i grammi esatti di alcol e acqua (% p/p)';

  @override
  String get blotterTimerTitle => 'Timer persistenza mouillette';

  @override
  String get blotterTimerSub =>
      'Traccia evoluzione testa, cuore, fondo e drydown';

  @override
  String get savedAccordsLibraryTitle => 'Libreria accordi salvati';

  @override
  String get savedAccordsLibrarySub =>
      'Gestisci accordi riutilizzabili e sotto-formule';

  @override
  String get exportExcelTitle => 'Esporta Excel (.xlsx)';

  @override
  String get exportExcelSub => 'Cartella inventario materiali e costi';

  @override
  String get exportZipBackupTitle => 'Esporta backup ZIP';

  @override
  String get exportZipBackupSub => 'Archivio completo compresso (.zip)';

  @override
  String get lowStockShoppingListTitle => 'Lista materiali da ordinare';

  @override
  String get lowStockShoppingListSub =>
      'Visualizza e condividi materie sotto soglia';

  @override
  String get biometricAppLockTitle => 'Blocco biometrico app';

  @override
  String get biometricsUnavailableTitle => 'Biometria non disponibile';

  @override
  String get biometricsUnavailableMsg =>
      'Nessun sensore biometrico o codice di blocco configurato su questo dispositivo.';

  @override
  String get enableBiometricLockReason => 'Attiva blocco biometrico app';

  @override
  String get noRawMaterialsAvailable => 'Nessuna materia prima disponibile.';

  @override
  String sourceMaterialWithDilution(String dilution) {
    return 'MATERIA DI PARTENZA ($dilution%)';
  }

  @override
  String stockColonGrams(String grams) {
    return 'Scorta: $grams g';
  }

  @override
  String get targetConcentrationPercentLabel => 'Concentrazione target %';

  @override
  String get totalDilutionBatchWeightG => 'Peso totale lotto diluizione (g)';

  @override
  String get carrierSolventLabel => 'Solvente / Vettore';

  @override
  String get weighOnScaleHeader => 'DA PESARE SU BILANCIA';

  @override
  String get dilutionSavedTitle => 'Diluizione salvata';

  @override
  String dilutionSavedMsg(
    String used,
    String name,
    String solventGrams,
    String solvent,
    String batch,
  ) {
    return 'Usati $used g di $name + $solventGrams g di $solvent.\nAggiunti $batch g alle scorte diluite.';
  }

  @override
  String get mixDilutionUpdateStockBtn =>
      'Miscela diluizione e aggiorna scorte';

  @override
  String get actualConcentrateOnScale =>
      'Concentrato reale pesato su bilancia (g)';

  @override
  String get targetStrengthWw => 'Concentrazione target % (p/p)';

  @override
  String get distilledWaterWw => 'Acqua distillata % (p/p)';

  @override
  String get addOnScaleGramsHeader => 'AGGIUNGI SU BILANCIA (GRAMMI)';

  @override
  String get totalFinishedBatch => 'Lotto finito totale';

  @override
  String get blotterTopNotesStage => 'Note di testa (0–15 min)';

  @override
  String get blotterHeartNotesStage => 'Note di cuore (15m–4h)';

  @override
  String get blotterBaseNotesStage => 'Note di fondo (4h–12h)';

  @override
  String get blotterDeepDrydownStage => 'Drydown profondo (12h+)';

  @override
  String blotterWithName(String name) {
    return 'Mouillette: $name';
  }

  @override
  String get pauseLabel => 'Pausa';

  @override
  String get startStripLabel => 'Avvia test';

  @override
  String get resetLabel => 'Azzera';

  @override
  String get remind30mBtn => 'Ricorda tra 30m';

  @override
  String get remind4hBtn => 'Ricorda tra 4h';

  @override
  String blotterHeartCheck30m(String name) {
    return 'Controllo cuore $name (30m)';
  }

  @override
  String blotterBaseCheck4h(String name) {
    return 'Controllo fondo $name (4h)';
  }

  @override
  String get blotterLogPlaceholder =>
      'Annota proiezione, drydown, carattere...';

  @override
  String get logBtn => 'Registra';

  @override
  String get blotterGenericName => 'Mouillette';

  @override
  String get savedAccordsTitle => 'Accordi salvati';

  @override
  String get noSavedAccordsMsg =>
      'Nessun accordo salvato.\nApri una formula -> \"...\" -> \"Salva come accordo riutilizzabile\".';

  @override
  String accordMatsPpt(String count, String ppt) {
    return '$count mat. · $ppt ppt';
  }

  @override
  String get insertAccordBtn => 'Inserisci accordo';

  @override
  String get insertAndExplodeBtn => 'Inserisci ed esplodi';

  @override
  String get targetPptInFormulaTitle => 'PPT target nella formula';

  @override
  String get insertBtn => 'Inserisci';

  @override
  String get smartFormulaPasteTitle => 'Incolla intelligente formula';

  @override
  String get smartPasteInstructions =>
      'Incolla righe tipo: \"Bergamot 120\" o \"Ambroxan 10%: 45\"';

  @override
  String get parsedMatchesEmpty =>
      'Le corrispondenze analizzate appariranno qui';

  @override
  String unmatchedMaterialName(String name) {
    return 'Non trovato: $name';
  }

  @override
  String smartPasteInputMeta(String name, String dilution) {
    return 'Input: \"$name\" · $dilution%';
  }

  @override
  String addMatchedIngredientsBtn(String count) {
    return 'Aggiungi $count ingrediente/i trovato/i';
  }

  @override
  String get needTwoFormulasToCompare =>
      'Crea almeno 2 formule per confrontarle.';

  @override
  String get compareBaseBadge => 'BASE';

  @override
  String get compareWithDropdown => 'CONFRONTA CON ▾';

  @override
  String get topLabel => 'Testa';

  @override
  String get heartLabel => 'Cuore';

  @override
  String get baseLabel => 'Fondo';

  @override
  String get ingredientPptDiffHeader => 'DIFFERENZA INGREDIENTI (PPT)';

  @override
  String get noCasLabel => 'Senza CAS';

  @override
  String lowStockShareHeader(String threshold) {
    return 'Perfumer Lab — Scorte basse (≤ $threshold g)';
  }

  @override
  String get rawMaterialsRestockSubject => 'Lista riassortimento materie prime';

  @override
  String thresholdLeGrams(String grams) {
    return '≤ $grams g';
  }

  @override
  String allMaterialsAboveThreshold(String grams) {
    return 'Tutti i materiali superano $grams g.';
  }

  @override
  String casWithNumber(String cas) {
    return 'CAS $cas';
  }

  @override
  String get printShareLabelPdfBtn => 'Stampa / Condividi etichetta PDF';

  @override
  String get scanBottleBatchQrTitle => 'Scansiona QR flacone / lotto';

  @override
  String get pointCameraQrHint =>
      'Inquadra un\'etichetta QR Perfumer Lab o un codice a barre';

  @override
  String bluetoothUnavailableError(String error) {
    return 'Bluetooth non disponibile: $error';
  }

  @override
  String connectingToDevice(String device) {
    return 'Connessione a $device...';
  }

  @override
  String connectedPlaceWeight(String device) {
    return 'Connesso a $device. Posiziona il peso sulla bilancia.';
  }

  @override
  String connectionFailedError(String error) {
    return 'Connessione fallita: $error';
  }

  @override
  String get bleLabScaleTitle => 'Bilancia da lab BLE';

  @override
  String get stopBtn => 'Ferma';

  @override
  String get scanBtn => 'Scansiona';

  @override
  String get waitingForReading => 'In attesa di lettura...';

  @override
  String get useWeightBtn => 'Usa peso';

  @override
  String get scanningForBleScales => 'Ricerca bilance BLE...';

  @override
  String get noBleDevicesFound => 'Nessun dispositivo BLE trovato.';

  @override
  String get unnamedBleDevice => 'Dispositivo BLE senza nome';

  @override
  String get attachBlotterPhotoBtn => 'Allega foto mouillette';

  @override
  String get colorPlaceholderHint => 'Paglierino chiaro, ambrato, incolore';

  @override
  String intensityWithScore(String score) {
    return 'Intensità: $score / 5';
  }

  @override
  String approxMlLine(String ml) {
    return '≈ $ml ml';
  }

  @override
  String get wifiBridgeTitle => 'Ponte Lab Wi-Fi';

  @override
  String get wifiBridgeSub =>
      'Sincronizzazione bidirezionale completa via browser su Wi-Fi locale';

  @override
  String get wifiBridgeStartBtn => 'Avvia Ponte Wi-Fi';

  @override
  String get wifiBridgeStopBtn => 'Ferma Ponte';

  @override
  String get wifiBridgePinLabel => 'PIN di abbinamento';

  @override
  String get wifiBridgeUrlLabel => 'Indirizzo locale';

  @override
  String wifiBridgeClientsConnected(int count) {
    return '$count connessi';
  }

  @override
  String get wifiBridgeOfflineNote =>
      'Wi-Fi 100% locale — senza internet o server cloud.';

  @override
  String get wifiBridgeCopyUrlBtn => 'Copia URL';

  @override
  String get wifiBridgeUrlCopied => 'URL copiato negli appunti';

  @override
  String get scanFormulaPhotoBtn => 'Scansiona foto formula';

  @override
  String get scanMaterialLabelBtn => 'Scansiona etichetta';

  @override
  String get ocrChooseSourceTitle => 'Scansione offline (sul dispositivo)';

  @override
  String get ocrCameraOption => 'Scatta foto';

  @override
  String get ocrGalleryOption => 'Scegli dalla libreria';

  @override
  String get ocrNoTextFound => 'Nessun testo leggibile trovato nell\'immagine.';

  @override
  String get pyramidTabLabel => 'Piramide';

  @override
  String get tabMore => 'Altro';

  @override
  String get materialIdentity => 'Identità della materia';
}
