// CDAR/CDV reference data — extracted from:
//  - FNFE SCHEMATRONS FR CTC V1.4.0 (CDAR/schematron/BR-FR-CDV-Schematron-CDAR.sch, 43 asserts)
//  - XP Z12-012 Annexes A & B v1.5 (status tables, MDT-88 mapping, CDAR examples)

export const PROFILES = {
  invoice: 'urn.cpro.gouv.fr:1p0:CDV:invoice',
  einvoicingF2: 'urn.cpro.gouv.fr:1p0:CDV:einvoicingF2',
} as const;

// MDT-2 — business process (cadre de facturation). Not transmitted in CDV to PPF
// (only REGULATED flows produce CDVs to PPF). PPF CDVs: length must be < 3 chars.
export const BUSINESS_PROCESSES = [
  'REGULATED',
  'NON_REGULATED',
  'B2C',
  'B2CINT',
  'B2BINT',
  'OUTOFSCOPE',
] as const;

// MDT-77 — Acknowledgement block type code (phase)
export const ACK_TYPES = {
  transmission: '305', // Phase Transmission
  processing: '23', // Phase Traitement
} as const;

// MDT-88 (UNTDID 1373) allowed per phase, with the status it corresponds to
export const STATUS_CODE_BY_PHASE: Record<string, { code: string; label: string }[]> = {
  '305': [
    { code: '10', label: 'Déposée (Document valid)' },
    { code: '51', label: 'Emise' },
    { code: '43', label: 'Reçue' },
    { code: '8', label: 'Rejetée' },
    { code: '48', label: 'Mise à disposition (Acknowledge)' },
  ],
  '23': [
    { code: '45', label: 'Prise en charge (In Process)' },
    { code: '39', label: 'Suspendue (on hold)' },
    { code: '37', label: 'Complétée (Complete)' },
    { code: '50', label: 'Refusée (Rejected/Refused, by C4)' },
    { code: '49', label: 'Approuvée partiellement (Conditionally accepted)' },
    { code: '47', label: 'Paiement transmis ET Encaissée (Paid)' },
    { code: '46', label: 'En litige (Under Query)' },
    { code: '1', label: 'Approuvée (accepted)' },
    { code: '5', label: 'tous les autres statuts (Information only)' },
  ],
};

// MDT-105/MDT-115 — closed list of invoice status codes (CL-06, custom:is-valid-invoice-status-code).
// The assert message "200, 201, ..., 228" is misleading: the real list skips 215–219/222/223
// and extends past 228. Deliberately flag="warning" in the sch (bilateral additions allowed).
export const INVOICE_STATUS_CODES = [
  '200', '201', '202', '203', '204', '205', '206', '207', '208', '209',
  '210', '211', '212', '213', '214', '220', '221', '224', '225', '226',
  '227', '228', '250', '251', '300', '301', '400', '401', '500', '501', '601',
];

// MDT-105 — invoice processing status (CDV lifecycle).
// Labels from Z12-012 Annex A; codes marked * appear in rule texts with contradictory
// labels (BR-FR-CDV-15 vs CL-09 sub-rules) — both readings documented.
export const STATUSES: { code: string; label: string; en?: string; phase: '305' | '23'; note?: string }[] = [
  { code: '200', label: 'Déposée', en: 'Filed', phase: '305' },
  { code: '202', label: 'Reçue (de la plateforme)', en: 'Received (from platform)', phase: '305' },
  { code: '203', label: 'Mise à disposition', en: 'Made available', phase: '305' },
  { code: '204', label: 'Prise en charge', en: 'Taken in charge', phase: '23' },
  { code: '205', label: 'Approuvée', en: 'Approved', phase: '23' },
  { code: '206', label: 'Approuvée partiellement', en: 'Partially approved', phase: '23', note: 'BR-FR-CDV-15 reads 206 as "Suspendue"; CL-09_206 as "Approuvée partiellement"' },
  { code: '207', label: 'En litige', en: 'In dispute', phase: '23' },
  { code: '208', label: 'Suspendue', en: 'Suspended', phase: '23', note: 'BR-FR-CDV-15 reads 208 as "Approuvée partiellement"; CL-09_208 as "Suspendue"' },
  { code: '210', label: 'Refusée', en: 'Refused', phase: '23' },
  { code: '211', label: 'Paiement transmis', en: 'Payment transmitted', phase: '23' },
  { code: '212', label: 'Encaissée', en: 'Collected', phase: '23' },
  { code: '213', label: 'Rejetée', en: 'Rejected', phase: '305' },
  { code: '221', label: 'Erreur de routage', en: 'Routing error', phase: '23' },
  { code: '501', label: 'Irrecevable', en: 'Inadmissible', phase: '23' },
];

// Statuses that MUST carry a MOTIF (MDT-113) — BR-FR-CDV-15
export const MOTIF_REQUIRED_STATUSES = ['210', '213', '501', '207', '206', '208'];

// MDT-113 — reason codes. Global closed list (CL-09) + per-status subsets.
export const REASON_CODES_GLOBAL = [
  'RETRAIT_MAN_SERV', 'ST_CT_NON_DECLAR', 'SUPPR_COMP_AVOIR', 'TRANSF_PMNT_REGIE',
  'CONTACT_ACHTR', 'NON_TRANSMISE', 'JUSTIF_ABS', 'ROUTAGE_ERR', 'AUTRE',
  'COORD_BANC_ERR', 'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME',
  'DOUBLON', 'DEST_INC', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM',
  'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'SIRET_ERR', 'CODE_ROUTING_ERR', 'REF_CT_ABSENT',
  'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR', 'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR',
  'LIVR_INCOMP', 'REJ_SEMAN', 'REJ_UNI', 'REJ_COH', 'REJ_ADR', 'REJ_CONT_B2G',
  'REJ_REF_PJ', 'REJ_ASS_PJ', 'IRR_VIDE_F', 'IRR_TYPE_F', 'IRR_SYNTAX', 'IRR_TAILLE_PJ',
  'IRR_NOM_PJ', 'IRR_VID_PJ', 'IRR_EXT_DOC', 'IRR_TAILLE_F', 'IRR_ANTIVIRUS', 'IRR_NOM_F',
];

export const REASON_CODES_BY_STATUS: Record<string, string[]> = {
  '200': ['NON_TRANSMISE'],
  '213': ['MONTANTTOTAL_ERR', 'CALCUL_ERR', 'DOUBLON', 'DEST_INC', 'ADR_ERR', 'REJ_SEMAN', 'REJ_UNI', 'REJ_COH', 'REJ_ADR', 'REJ_CONT_B2G', 'REJ_REF_PJ', 'REJ_ASS_PJ'],
  '210': ['TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'REF_CT_ABSENT'],
  // B2G-only extended list for 210 (CL-09_210B2G)
  '210_B2G': ['RETRAIT_MAN_SERV', 'ST_CT_NON_DECLAR', 'SUPPR_COMP_AVOIR', 'TRANSF_PMNT_REGIE', 'CONTACT_ACHTR', 'AUTRE', 'COORD_BANC_ERR', 'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'REF_CT_ABSENT', 'LIVR_INCOMP'],
  '207': ['AUTRE', 'COORD_BANC_ERR', 'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_INC', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'SIRET_ERR', 'CODE_ROUTING_ERR', 'REF_CT_ABSENT', 'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR', 'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR', 'LIVR_INCOMP'],
  '206': ['AUTRE', 'CMD_ERR', 'SIRET_ERR', 'CODE_ROUTING_ERR', 'REF_CT_ABSENT', 'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR', 'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR', 'LIVR_INCOMP'],
  '208': ['JUSTIF_ABS', 'COORD_BANC_ERR', 'CMD_ERR', 'SIRET_ERR', 'CODE_ROUTING_ERR', 'REF_CT_ABSENT', 'REF_ERR'],
  '221': ['ROUTAGE_ERR'],
  '501': ['IRR_VIDE_F', 'IRR_TYPE_F', 'IRR_SYNTAX', 'IRR_TAILLE_PJ', 'IRR_NOM_PJ', 'IRR_VID_PJ', 'IRR_EXT_DOC', 'IRR_TAILLE_F', 'IRR_ANTIVIRUS', 'IRR_NOM_F'],
};

// MDT-121 — requested action codes (CL-10)
export const ACTION_CODES: { code: string; label: string }[] = [
  { code: 'NOA', label: 'No Action' },
  { code: 'PIN', label: 'Please Ignore Note' },
  { code: 'NIN', label: 'Create Credit Note (Créer une Facture Rectificative)' },
  { code: 'CNF', label: 'Confirm' },
  { code: 'CNP', label: 'Do Not Pay' },
  { code: 'CNA', label: 'Cancel' },
  { code: 'OTH', label: 'Other' },
];

// MDT-207 — data type codes inside SpecifiedDocumentCharacteristic (CL-11, closed list)
export const DATA_TYPE_CODES = ['MEN', 'MPA', 'RAP', 'ESC', 'RAB', 'REM', 'MAP', 'MAPTTC', 'MNA', 'MNATTC', 'CBB', 'DIV', 'DVA', 'MAJ'] as const;

// Party role codes (UNTDID 1229 subset used by FR specs)
export const ROLE_CODES = ['BY', 'AB', 'DL', 'SE', 'SR', 'WK', 'PE', 'PR', 'II', 'IV', 'DFH'] as const;
export const ROLE_LABELS: Record<string, string> = {
  BY: 'Buyer (Acheteur)', AB: 'Accounting buyer', DL: 'Delivery party', SE: 'Seller (Vendeur)',
  SR: 'Selling agent', WK: 'Worker / workplace platform role', PE: 'Principal', PR: 'Representative',
  II: 'Invoice issuer', IV: 'Invoice recipient', DFH: 'Dématérialisation Pour le Facteur (PPF)',
};

// MDT-91 — object type codes (BT-3). FR-allowed examples from BR-FR-04.
export const OBJECT_TYPE_CODES = ['380', '389', '393'];
export const OBJECT_TYPE_LABELS: Record<string, string> = {
  '380': 'Invoice (Facture)', '389': 'Credit note (Avoir)', '393': 'Debit note',
};

// GlobalID scheme IDs used in CDAR
export const ID_SCHEMES = {
  siren: { id: '0002', label: 'SIREN (ID légal entreprise)' },
  pa: { id: '0238', label: 'ID Plateforme Agréée (ex. 0000 = PPF)' },
  cef: { id: '0225', label: 'Adresse électronique réseau CEF' },
} as const;

// MDT field catalog — the fields that appear in a CDAR, as documented in the samples
export const MDT_FIELDS: { mdt: string; path: string; label: string; required: string }[] = [
  { mdt: 'MDT-2', path: 'ExchangedDocumentContext/BusinessProcessSpecifiedDocumentContextParameter/ID', label: 'Type de processus métier (cadre de facturation)', required: 'oui (sauf CDV PPF)' },
  { mdt: 'MDT-3', path: 'ExchangedDocumentContext/GuidelineSpecifiedDocumentContextParameter/ID', label: 'Type de profil (invoice / einvoicingF2)', required: 'oui' },
  { mdt: 'MDT-4', path: 'ExchangedDocument/ID', label: 'Id document CDV', required: 'oui' },
  { mdt: 'MDT-5', path: 'ExchangedDocument/Name', label: 'Nom document', required: 'non' },
  { mdt: 'MDT-8', path: 'ExchangedDocument/IssueDateTime', label: 'Date-heure de création du CDV', required: 'oui' },
  { mdt: 'MDT-21', path: 'ExchangedDocument/SenderTradeParty/RoleCode', label: 'Code rôle émetteur', required: 'oui' },
  { mdt: 'MDT-38/39', path: 'ExchangedDocument/IssuerTradeParty/GlobalID + Name', label: 'ID + raison sociale émetteur', required: 'si MDT-77=23' },
  { mdt: 'MDT-40', path: 'ExchangedDocument/IssuerTradeParty/RoleCode', label: 'Code rôle émetteur document', required: 'oui' },
  { mdt: 'MDT-57/58', path: 'ExchangedDocument/RecipientTradeParty/GlobalID + Name', label: 'ID + raison sociale destinataire', required: 'oui' },
  { mdt: 'MDT-59', path: 'ExchangedDocument/RecipientTradeParty/RoleCode', label: 'Code rôle destinataire', required: 'oui' },
  { mdt: 'MDT-73', path: 'ExchangedDocument/RecipientTradeParty/URIUniversalCommunication/URIID', label: 'Adresse électronique (réseau CEF)', required: 'si rôle ≠ WK/DFH' },
  { mdt: 'MDT-74', path: 'AcknowledgementDocument/MultipleReferencesIndicator', label: 'Indicateur CDV MONO (false) / MULTI (true)', required: 'oui' },
  { mdt: 'MDT-77', path: 'AcknowledgementDocument/TypeCode', label: 'Code type document (23 ou 305)', required: 'oui' },
  { mdt: 'MDT-78', path: 'AcknowledgementDocument/IssueDateTime', label: 'Date-heure de dépôt du statut CDV', required: 'oui' },
  { mdt: 'MDT-87', path: 'ReferenceReferencedDocument/IssuerAssignedID', label: 'ID objet (BT-1 de la facture)', required: 'oui' },
  { mdt: 'MDT-88', path: 'ReferenceReferencedDocument/StatusCode', label: 'Code statut (UNTDID 1373)', required: 'si présent' },
  { mdt: 'MDT-91', path: 'ReferenceReferencedDocument/TypeCode', label: 'Code type de l’objet (BT-3)', required: 'oui' },
  { mdt: 'MDT-95', path: 'ReferenceReferencedDocument/ReceiptDateTime', label: 'Date-heure de réception de l’objet', required: 'oui' },
  { mdt: 'MDT-100', path: 'ReferenceReferencedDocument/FormattedIssueDateTime', label: 'Date de facture (BT-2)', required: 'sauf statut 501' },
  { mdt: 'MDT-105', path: 'ReferenceReferencedDocument/ProcessConditionCode', label: 'Code statut traitement', required: 'oui' },
  { mdt: 'MDT-106', path: 'ReferenceReferencedDocument/ProcessCondition', label: 'Libellé statut traitement', required: 'non' },
  { mdt: 'MDT-113', path: 'SpecifiedDocumentStatus/ReasonCode', label: 'Code motif', required: 'statuts 206/207/208/210/213/501' },
  { mdt: 'MDT-114', path: 'SpecifiedDocumentStatus/Reason', label: 'Libellé motif', required: 'non' },
  { mdt: 'MDT-121', path: 'SpecifiedDocumentStatus/RequestedActionCode', label: 'Code action attendue', required: 'non' },
  { mdt: 'MDT-122', path: 'SpecifiedDocumentStatus/RequestedAction', label: 'Action attendue (libellé)', required: 'non' },
  { mdt: 'MDT-124-2', path: 'SpecifiedDocumentStatus/SequenceNumeric', label: 'Numéro incrémental de détail de statut', required: 'si MDG-37 présent' },
  { mdt: 'MDT-129', path: 'ReferenceReferencedDocument/IssuerTradeParty/GlobalID', label: 'Id émetteur document référencé (vendeur)', required: 'sauf statut 501' },
  { mdt: 'MDT-207', path: 'SpecifiedDocumentCharacteristic/TypeCode', label: 'Code du type de donnée', required: 'si MDG-43' },
  { mdt: 'MDT-215', path: 'SpecifiedDocumentCharacteristic/ValueAmount', label: 'Montant (ex. encaissé, net)', required: 'si MDT-207=MEN' },
  { mdt: 'MDT-224', path: 'SpecifiedDocumentCharacteristic/ValuePercent', label: 'Pourcentage (ex. TVA)', required: 'si MDT-207=MEN' },
];

export type Rule = { id: string; level: 'error' | 'warning'; text: string };

// The 43 asserts of BR-FR-CDV-Schematron-CDAR.sch (v1.4.0), condensed.
export const RULES: Rule[] = [
  { id: 'BR-FR-04/MDT-91', level: 'error', text: 'MDT-91 (type de l’objet) doit être un code autorisé par les specs FR (380, 389, 393, …).' },
  { id: 'BR-FR-CDV-01/MDG-3', level: 'error', text: 'ram:GuidelineSpecifiedDocumentContextParameter est obligatoire.' },
  { id: 'BR-FR-CDV-02/MDT-3', level: 'error', text: 'MDT-3 ∈ {urn.cpro.gouv.fr:1p0:CDV:invoice, urn.cpro.gouv.fr:1p0:CDV:einvoicingF2}; einvoicingF2 uniquement si destinataire unique = PPF (GlobalID 0000 scheme 0238, rôle DFH).' },
  { id: 'BR-FR-CDV-03/MDT-4', level: 'error', text: 'ram:ID (identifiant du document) obligatoire dans rsm:ExchangedDocument.' },
  { id: 'BR-FR-CDV-04/MDG-4', level: 'error', text: 'ram:IssueDateTime (date d’émission) obligatoire dans rsm:ExchangedDocument.' },
  { id: 'BR-FR-CDV-05/MDG-9', level: 'error', text: 'ram:SenderTradeParty obligatoire dans rsm:ExchangedDocument.' },
  { id: 'BR-FR-CDV-06/MDT-21', level: 'error', text: 'ram:RoleCode obligatoire dans ram:SenderTradeParty.' },
  { id: 'BR-FR-CDV-07/MDT-38', level: 'error', text: 'MDT-77=23 → ram:GlobalID obligatoire dans ram:IssuerTradeParty (autorisé aussi en 305, cf. échantillon PPF officiel).' },
  { id: 'BR-FR-CDV-08/MDT-73', level: 'error', text: 'Rôle destinataire (MDT-59) ≠ WK/DFH → ram:URIID obligatoire dans ram:URIUniversalCommunication.' },
  { id: 'BR-FR-CDV-09/MDT-77', level: 'error', text: 'MDT-77 obligatoire et égal à "23" ou "305".' },
  { id: 'BR-FR-CDV-10/MDT-87', level: 'error', text: 'ram:IssuerAssignedID (ID facture référencée) obligatoire.' },
  { id: 'BR-FR-CDV-11/MDG-35', level: 'error', text: 'ram:FormattedIssueDateTime (date facture BT-2) obligatoire sauf si MDT-105=501.' },
  { id: 'BR-FR-CDV-12/MDT-105', level: 'error', text: 'ram:ProcessConditionCode obligatoire.' },
  { id: 'BR-FR-CDV-13/MDT-129', level: 'error', text: 'MDT-129 (GlobalID vendeur référencé) obligatoire sauf MDT-105=501; une valeur doit correspondre au SIREN BT-30 de la facture.' },
  { id: 'BR-FR-CDV-13/MDT-129-2', level: 'warning', text: 'MDT-105 ≠ 501 sans MDT-129 schemeID=0002 (SIREN) : erreur sauf vendeur non assujetti TVA.' },
  { id: 'BR-FR-CDV-14/MDT-207', level: 'error', text: 'Statut 212 (Encaissée) → ≥1 bloc MDG-43 avec MDT-207=MEN, et chaque bloc MEN doit contenir MDT-215 (montant) et MDT-224 (% TVA).' },
  { id: 'BR-FR-CDV-15/MDT-113', level: 'error', text: 'Statut ∈ {210, 213, 501, 207, 206, 208} → un MOTIF (MDT-113) doit être présent.' },
  { id: 'BR-FR-CDV-16/MDT-124-2', level: 'error', text: 'MDT-124-2 (numéro incrémental) obligatoire si un détail de statut (MDG-37) est présent.' },
  { id: 'BR-FR-CDV-CL-01/MDT-2', level: 'error', text: 'MDT-2 ∈ {REGULATED, NON_REGULATED, B2C, B2CINT, B2BINT, OUTOFSCOPE}, sauf CDV PPF où la longueur doit être < 3 caractères.' },
  { id: 'BR-FR-CDV-CL-02/MDT-21', level: 'error', text: 'MDT-77=305 → rôle émetteur (MDT-21) = WK; MDT-77=23 → rôle ∈ {BY, AB, DL, SE, SR, WK, PE, PR, II, IV}.' },
  { id: 'BR-FR-CDV-CL-03/MDT-40', level: 'error', text: 'MDT-77=305 → rôle émetteur document (MDT-40) = WK; MDT-77=23 → rôle ∈ {BY, AB, DL, SE, SR, PE, PR, II, IV}.' },
  { id: 'BR-FR-CDV-CL-04/MDT-59', level: 'error', text: 'Rôle destinataire (MDT-59) ∈ {BY, AB, DL, SE, SR, PE, PR, II, IV, WK, DFH}.' },
  { id: 'BR-FR-CDV-CL-05/MDT-88', level: 'error', text: 'MDT-77=305 → MDT-88 ∈ {10, 51, 43, 8, 48}; MDT-77=23 → MDT-88 ∈ {45, 39, 37, 50, 49, 47, 46, 1, 5}.' },
  { id: 'BR-FR-CDV-CL-06/MDT-105', level: 'warning', text: 'MDT-105 (et MDT-115) dans la liste FERMÉE de 31 codes : 200–214, 220, 221, 224–228, 250, 251, 300, 301, 400, 401, 500, 501, 601. Le message « 200…228 » du .sch est trompeur. flag=warning volontaire (ajouts bilatéraux sans republication).' },
  { id: 'BR-FR-CDV-CL-07/MDT-132', level: 'error', text: 'Rôle du partenaire émetteur référencé (MDT-132) doit être "SE" (Vendeur).' },
  { id: 'BR-FR-CDV-CL-08/MDT-158', level: 'error', text: 'Rôle du partenaire destinataire référencé (MDT-158) ∈ {BY, AB, DL, SE, SR, WK, DFH, PE, PR, II, IV}.' },
  { id: 'BR-FR-CDV-CL-09/MDT-113', level: 'error', text: 'MDT-113 ∈ liste globale des motifs (52 codes) + sous-listes par statut (200, 206, 207, 208, 210, 210-B2G, 213, 221, 501).' },
  { id: 'BR-FR-CDV-CL-10/MDT-121', level: 'error', text: 'MDT-121 ∈ {NOA, PIN, NIN, CNF, CNP, CNA, OTH}.' },
  { id: 'BR-FR-CDV-CL-11/MDT-207', level: 'error', text: 'MDT-207 ∈ liste fermée {MEN, MPA, RAP, ESC, RAB, REM, MAP, MAPTTC, MNA, MNATTC, CBB, DIV, DVA, MAJ}.' },
];