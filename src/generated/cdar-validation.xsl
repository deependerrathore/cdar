<?xml version="1.0" encoding="UTF-8"?><!--
    Schematron Licensed under European Union Public Licence (EUPL) version 1.4.0
    Réalisé par Quentin Houard et Cyrille Sautereau pour le compte du FNFE-MPE.
--><!-- Schematron BR-FR-CDV-Schematron-CDAR_V1.4.0.04 - last fix04 2026 09 04
  Mode "FATAL" APPLICABLE EN RECEPTION AU PLUS TARD LE 1ER OCTOBRE 2026 ET EN EMISSION A COMPTER DU 1ER OCTOBRE 2026 -->
<xsl:transform xmlns:custom="http://www.example.org/custom" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:error="https://doi.org/10.5281/zenodo.1495494#error" xmlns:qdt="urn:un:unece:uncefact:data:standard:QualifiedDataType:100" xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100" xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#" xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100" xmlns:sch="http://purl.oclc.org/dsdl/schematron" xmlns:schxslt-api="https://doi.org/10.5281/zenodo.1495494#api" xmlns:schxslt="https://doi.org/10.5281/zenodo.1495494" xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="2.0">
  <xsl:param name="schxslt-is-master" select="false()" static="yes"/>
   <rdf:Description>
      <dc:creator>SchXslt 1.4-SNAPSHOT / SaxonJS 2.7 (Saxonica)</dc:creator>
      <dc:date>2026-12-17T01:15:34.608+01:00</dc:date>
   </rdf:Description>
   <xsl:output indent="yes"/>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-id-format" as="xs:boolean">
      <xsl:param name="id" as="xs:string"/>
      <xsl:sequence select="       matches(normalize-space($id), '^[A-Za-z0-9+\-_/]+$') and       not(matches($id, ' ')) and       not(starts-with($id, ' ')) and       not(ends-with($id, ' '))       "/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-date-format" as="xs:boolean">
      <xsl:param name="date" as="xs:string"/>
      <!-- Vérifie le format AAAAMMJJ -->
    <xsl:variable name="isFormatValid" select="matches($date, '^20\d{2}(0[1-9]|1[0-2])(0[1-9]|[12]\d|3[01])$')"/>
      <!-- Extraction des composantes -->
    <xsl:variable name="year" select="xs:decimal(substring($date, 1, 4))"/>
      <xsl:variable name="month" select="xs:decimal(substring($date, 5, 2))"/>
      <xsl:variable name="day" select="xs:decimal(substring($date, 7, 2))"/>
      <!-- Calcul année bissextile -->
    <xsl:variable name="isLeapYear" select="($year mod 4 = 0 and $year mod 100 != 0) or ($year mod 400 = 0)"/>
      <!-- Nombre de jours max selon le mois -->
    <xsl:variable name="maxDay" select="       if ($month = (1, 3, 5, 7, 8, 10, 12)) then 31       else if ($month = (4, 6, 9, 11)) then 30       else if ($month = 2 and $isLeapYear) then 29       else if ($month = 2) then 28       else 0"/>
      <!-- Résultat final -->
    <xsl:sequence select="$isFormatValid and $day le $maxDay"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-document-type-code" as="xs:boolean">
      <xsl:param name="code" as="xs:string"/>
      <xsl:variable name="custom:document-type-codes" as="xs:string" select="'380 389 393 501 386 500 384 471 472 473 261 262 381 396 502 503'"/>
      <xsl:sequence select="$code = tokenize($custom:document-type-codes, '\s+')"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-billing-mode" as="xs:boolean">
      <xsl:param name="code" as="xs:string"/>
      <xsl:variable name="custom:billing-modes" as="xs:string" select="'B1 S1 M1 B2 S2 S3 M2 B4 S4 M4 S5 S6 B7 S7 B8 S8 M8 B9 S9 M9'"/>
      <xsl:sequence select="$code = tokenize($custom:billing-modes, '\s+')"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:check-siret-siren-coherence" as="xs:boolean">
      <xsl:param name="siret" as="xs:string?"/>
      <xsl:param name="siren" as="xs:string?"/>
      <xsl:sequence select="matches($siret, '^\d{14}$') and substring($siret, 1, 9) = $siren"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-bar-treatment" as="xs:boolean">
      <xsl:param name="value" as="xs:string?"/>
      <xsl:sequence select="$value = ('B2B', 'B2BINT', 'B2C', 'OUTOFSCOPE', 'ARCHIVEONLY')"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-eas-code" as="xs:boolean">
      <xsl:param name="code" as="xs:string?"/>
      <xsl:variable name="custom:eas-codes" as="xs:string" select="'AN AQ AS AU EM 0002 0007 0009 0037 0060 0088 0096 0097 0106        0130 0135 0142 0147 0151 0154 0158 0170 0177 0183 0184 0188 0190        0191 0192 0193 0194 0195 0196 0198 0199 0200 0201 0202 0203 0204        0205 0208 0209 0210 0211 0212 0213 0215 0216 0217 0218 0221 0225        0230 0235 0240 0242 0244 0245 0246 0248        9910 9913 9914 9915 9918 9919 9920 9922 9923 9924        9925 9926 9927 9928 9929 9930 9931 9932 9933 9934 9935 9936 9937        9938 9939 9940 9941 9942 9943 9944 9945 9946 9947 9948 9949 9950        9951 9952 9953 9957 9959'"/>
      <xsl:sequence select="$code = tokenize($custom:eas-codes, '\s+')"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-vat-category-code" as="xs:boolean">
      <xsl:param name="code" as="xs:string"/>
      <xsl:variable name="validCodes" select="('S', 'E', 'AE', 'K', 'G', 'O', 'Z')"/>
      <xsl:sequence select="$code = $validCodes"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-vat-rate" as="xs:boolean">
      <xsl:param name="rate" as="xs:string"/>
      <xsl:variable name="validRates" select="(       '0', '0.0', '0.00', '10', '10.0', '10.00', '13', '13.0', '13.00', '20', '20.0', '20.00',       '8.5', '8.50', '19.6', '19.60', '2.1', '2.10', '5.5', '5.50', '7', '7.0', '7.00',       '20.6', '20.60', '1.05', '0.9', '0.90', '1.75', '9.2', '9.20', '9.6', '9.60'       )"/>
      <xsl:sequence select="$rate = $validRates"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-attachment-code" as="xs:boolean">
      <xsl:param name="code" as="xs:string"/>
      <xsl:variable name="validCodes" select="(       'RIB', 'LISIBLE', 'FEUILLE_DE_STYLE', 'PJA', 'BORDEREAU_SUIVI',       'DOCUMENT_ANNEXE', 'BON_LIVRAISON', 'BON_COMMANDE',       'BORDEREAU_SUIVI_VALIDATION', 'ETAT_ACOMPTE', 'FACTURE_PAIEMENT_DIRECT'       )"/>
      <xsl:sequence select="$code = $validCodes"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-schemeid-format" as="xs:boolean">
      <xsl:param name="value" as="xs:string"/>
      <!-- Autorise lettres, chiffres, + - _ / sans espaces -->
    <xsl:sequence select="matches($value, '^[A-Za-z0-9+\-_/]+$')"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-decimal-19-2" as="xs:boolean">
      <xsl:param name="amount" as="xs:string"/>
      <xsl:sequence select="matches($amount, '^[-]?\d{1,19}(\.\d{1,2})?$') and string-length(replace($amount, '\.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-decimal-19-4" as="xs:boolean">
      <xsl:param name="quantity" as="xs:string"/>
      <xsl:sequence select="matches($quantity, '^[-]?\d{1,19}(\.\d{1,4})?$') and string-length(replace($quantity, '\.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-decimal-19-6-positive" as="xs:boolean">
      <xsl:param name="amount" as="xs:string"/>
      <xsl:sequence select="matches($amount, '^\d{1,19}(\.\d{1,6})?$') and string-length(replace($amount, '\.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-percent-4-2-positive" as="xs:boolean">
      <xsl:param name="percent" as="xs:string"/>
      <xsl:sequence select="matches($percent, '^\d{1,4}(\.\d{1,2})?$') and string-length(replace($percent, '\.', '')) le 4"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-invoice-status-code" as="xs:boolean">
      <xsl:param name="code" as="xs:string"/>
      <xsl:variable name="custom:invoice-status-codes" as="xs:string" select="'200 201 202 203 204 205 206 207 208 209 210 211 212 213 214                220 221 224 225 226 227 228                250 251                300 301 400 401 500 501 601'"/>
      <xsl:sequence select="$code = tokenize($custom:invoice-status-codes, '\s+')"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-status-reason-code" as="xs:boolean">
      <xsl:param name="code" as="xs:string"/>
      <xsl:variable name="custom:status-reason-codes" as="xs:string" select="'RETRAIT_MAN_SERV ST_CT_NON_DECLAR SUPPR_COMP_AVOIR TRANSF_PMNT_REGIE CONTACT_ACHTR NON_TRANSMISE JUSTIF_ABS ROUTAGE_ERR AUTRE COORD_BANC_ERR TX_TVA_ERR MONTANTTOTAL_ERR CALCUL_ERR NON_CONFORME DOUBLON DEST_INC DEST_ERR TRANSAC_INC EMMET_INC CONTRAT_TERM DOUBLE_FACT CMD_ERR ADR_ERR SIRET_ERR CODE_ROUTAGE_ERR REF_CT_ABSENT REF_ERR PU_ERR REM_ERR QTE_ERR ART_ERR MODPAI_ERR QUALITE_ERR LIVR_INCOMP REJ_SEMAN REJ_UNI REJ_COH REJ_ADR REJ_CONT_B2G REJ_REF_PJ REJ_ASS_PJ IRR_VIDE_F IRR_TYPE_F IRR_SYNTAX IRR_TAILLE_PJ IRR_NOM_PJ IRR_VID_PJ IRR_EXT_DOC IRR_TAILLE_F IRR_ANTIVIRUS IRR_NOM_F'"/>
      <xsl:sequence select="$code = tokenize($custom:status-reason-codes, '\s+')"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron" name="custom:is-valid-invoice-action-code" as="xs:boolean">
      <xsl:param name="code" as="xs:string"/>
      <xsl:variable name="custom:invoice-action-codes" as="xs:string" select="'NOA PIN NIN CNF CNP CNA OTH'"/>
      <xsl:sequence select="$code = tokenize($custom:invoice-action-codes, '\s+')"/>
   </xsl:function>
   <xsl:template match="/" mode="#default schxslt:BR-FR-CDV-Schematron-CDAR.sch">
      <xsl:variable name="report" as="element(schxslt:report)">
         <schxslt:report>
            <xsl:call-template name="d45aCcj">
               <xsl:with-param name="default-document" as="document-node()" select="."/>
            </xsl:call-template>
         </schxslt:report>
      </xsl:variable>
      <xsl:variable name="schxslt:report" as="node()*">
         <xsl:for-each select="$report/schxslt:pattern">
            <xsl:sequence select="node()"/>
            <xsl:sequence select="$report/schxslt:rule[starts-with(@pattern, current()/@id)]/node()"/>
         </xsl:for-each>
      </xsl:variable>
      <svrl:schematron-output xmlns:svrl="http://purl.oclc.org/dsdl/svrl">
         <svrl:metadata>
            <dc:creator>
               <xsl:value-of select="normalize-space(concat(system-property('xsl:product-name'), ' ', system-property('xsl:product-version')))"/>
            </dc:creator>
            <dc:date>2026-12-17T01:15:34.608+01:00</dc:date>
            <dc:source>
               <rdf:Description>
                  <dc:creator>SchXslt 1.4-SNAPSHOT / SaxonJS 2.7 (Saxonica)</dc:creator>
                  <dc:date>2026-12-17T01:15:34.608+01:00</dc:date>
               </rdf:Description>
            </dc:source>
         </svrl:metadata>
         <svrl:ns-prefix-in-attribute-values prefix="custom" uri="http://www.example.org/custom"/>
         <svrl:ns-prefix-in-attribute-values prefix="rsm" uri="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100"/>
         <svrl:ns-prefix-in-attribute-values prefix="ram" uri="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"/>
         <svrl:ns-prefix-in-attribute-values prefix="qdt" uri="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"/>
         <svrl:ns-prefix-in-attribute-values prefix="udt" uri="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"/>
         <xsl:sequence select="$schxslt:report"/>
      </svrl:schematron-output>
   </xsl:template>
   <!--By default, the modes employed in this schxslt file are shallow skips...--><xsl:template match="text() | @*" mode="#default schxslt:BR-FR-CDV-Schematron-CDAR.sch d45aCcj"/>
   <xsl:template match="* | processing-instruction() | comment()" mode="#default schxslt:BR-FR-CDV-Schematron-CDAR.sch d45aCcj">
      <xsl:apply-templates mode="#current" select="@* | node()"/>
   </xsl:template>
   <!--...but all other template modes should defer to rules specified by any imported stylesheets.--><xsl:template match="document-node() | node() | @*" mode="#all" priority="-1" use-when="$schxslt-is-master">
      <xsl:apply-imports/>
   </xsl:template>
   <xsl:template name="d45aCcj">
      <xsl:param name="default-document" as="document-node()"/>
      <xsl:variable name="documents" as="item()+">
         <xsl:sequence select="$default-document"/>
      </xsl:variable>
      <xsl:for-each select="$documents">
         <xsl:variable name="this-base-uri" select="string((*/@xml:base, base-uri(.))[1])"/>
         <schxslt:pattern id="d45aCcj@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-04">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCcl@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-01">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCcn@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-02">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCcp@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-03">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCcr@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-04">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCct@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-05">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCcv@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-06">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCcx@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-07">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCcz@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-08">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdb@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-09">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdd@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-10">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdf@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-11">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdh@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-12">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdj@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-13">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdl@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-14">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdn@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-15">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdp@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-16">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdr@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-01">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdt@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-02">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdv@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-03">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdx@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-04">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCdz@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-05">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCeb@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-06">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCed@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-07">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCef@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-08">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCeh@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-09">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCej@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-10">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <schxslt:pattern id="d45aCel@{$this-base-uri}">
            <svrl:active-pattern xmlns:svrl="http://purl.oclc.org/dsdl/svrl" id="BR-FR-CDV-CL-11">
               <xsl:attribute name="documents" select="$this-base-uri"/>
            </svrl:active-pattern>
         </schxslt:pattern>
         <xsl:apply-templates mode="d45aCcj" select=".">
            <xsl:with-param tunnel="yes" name="doc-base-uri" select="$this-base-uri"/>
         </xsl:apply-templates>
      </xsl:for-each>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:TypeCode" priority="30" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcj'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcj@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:TypeCode"/>
               <xsl:if test="not(custom:is-valid-document-type-code(.))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-04_MDT-91" test="custom:is-valid-document-type-code(.)">
                     <svrl:text>
        [BR-FR-04/MDT-91] : Le code de type de document "<xsl:value-of select="."/>" n'est pas autorisé selon les spécifications françaises.
        Veuillez utiliser un code parmi ceux définis dans la documentation (ex. : 380, 389, 393, etc.).
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcj@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:TypeCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:TypeCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:TypeCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcj"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter" priority="29" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcl'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcl@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter"/>
               <xsl:if test="not(.)">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-01_MDG-3" test=".">
                     <svrl:text>
        [BR-FR-CDV-01/MDG-3] : Le paramètre de contexte MDG-3 est obligatoire dans le document.
        Veuillez vous assurer que l'élément ram:GuidelineSpecifiedDocumentContextParameter est bien présent et correctement renseigné.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcl@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcl"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext" priority="28" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcn'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcn@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext"/>
               <xsl:if test="not(./ram:GuidelineSpecifiedDocumentContextParameter/ram:ID = 'urn.cpro.gouv.fr:1p0:CDV:invoice'          or (./ram:GuidelineSpecifiedDocumentContextParameter/ram:ID = 'urn.cpro.gouv.fr:1p0:CDV:einvoicingF2' and count(../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID) = 1 and ../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID[@schemeID='0238'] = '0000' and ../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode = 'DFH'))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-02_MDT-3" test="./ram:GuidelineSpecifiedDocumentContextParameter/ram:ID = 'urn.cpro.gouv.fr:1p0:CDV:invoice'          or (./ram:GuidelineSpecifiedDocumentContextParameter/ram:ID = 'urn.cpro.gouv.fr:1p0:CDV:einvoicingF2' and count(../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID) = 1 and ../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID[@schemeID='0238'] = '0000' and ../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode = 'DFH')">
                     <svrl:text>
        [BR-FR-CDV-02/MDT-3] : La valeur de MDT-3 doit être :
        - "urn.cpro.gouv.fr:1p0:CDV:invoice", ou
        - "urn.cpro.gouv.fr:1p0:CDV:einvoicingF2" **uniquement si** il y a un unique Destinataire (Recipent) et que c'est le PPF : GlobalID = 0000 avec @shemeId = 0238 et CodeRole = DFH. 
        Valeurs actuelles : "<xsl:value-of select="./ram:GuidelineSpecifiedDocumentContextParameter/ram:ID"/>". Nombre de Recipient : "<xsl:value-of select="count(../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID)"/>" - GlobalID : "<xsl:value-of select="../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID"/>" - @shemeID : "<xsl:value-of select="../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID/@schemeID"/>" - CodeRole : "<xsl:value-of select="../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode"/>"
        Veuillez corriger cette valeur pour respecter les spécifications du format CDV.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcn@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcn"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument" priority="27" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcp'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcp@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument"/>
               <xsl:if test="not(ram:ID)">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-03_MDT-4" test="ram:ID">
                     <svrl:text>
        [BR-FR-CDV-03/MDT-4] : L'identifiant du document (ram:ID) est obligatoire.
        Veuillez vous assurer que l'élément "ram:ID" est bien présent dans "rsm:ExchangedDocument".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcp@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcp"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument/ram:IssueDateTime" priority="26" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcr'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcr@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:IssueDateTime"/>
               <xsl:if test="not(.)">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-04_MDG-4" test=".">
                     <svrl:text>
        [BR-FR-CDV-04/MDG-4] : La date d’émission du document (MDG-4) est obligatoire.
        Veuillez vous assurer que l’élément "ram:IssueDateTime" est bien présent dans "rsm:ExchangedDocument".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcr@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:IssueDateTime" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:IssueDateTime" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:IssueDateTime"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcr"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument/ram:SenderTradeParty" priority="25" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCct'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCct@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:SenderTradeParty"/>
               <xsl:if test="not(.)">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-05_MDG-9" test=".">
                     <svrl:text>
        [BR-FR-CDV-05/MDG-9] : Le partenaire commercial émetteur (MDG-9) est obligatoire.
        Veuillez vous assurer que l’élément "ram:SenderTradeParty" est bien présent dans "rsm:ExchangedDocument".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCct@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:SenderTradeParty" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:SenderTradeParty" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:SenderTradeParty"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCct"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument/ram:SenderTradeParty/ram:RoleCode" priority="24" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcv'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcv@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:SenderTradeParty/ram:RoleCode"/>
               <xsl:if test="not(.)">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-06_MDT-21" test=".">
                     <svrl:text>
        [BR-FR-CDV-06/MDT-21] : Le rôle du partenaire commercial émetteur (MDT-21) est obligatoire.
        Veuillez vous assurer que l’élément "ram:RoleCode" est bien présent dans "rsm:ExchangedDocument/ram:SenderTradeParty".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcv@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:SenderTradeParty/ram:RoleCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:SenderTradeParty/ram:RoleCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:SenderTradeParty/ram:RoleCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcv"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument/ram:IssuerTradeParty" priority="23" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcx'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcx@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:IssuerTradeParty"/>
               <xsl:if test="not(../../rsm:AcknowledgementDocument/ram:TypeCode != '23' or ram:GlobalID)">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-07_MDT-38_yes" test="../../rsm:AcknowledgementDocument/ram:TypeCode != '23' or ram:GlobalID">
                     <svrl:text>
        [BR-FR-CDV-07/MDT-38] : Lorsque le Code type du bloc Acknowledgement (MDT-77) est égal à "23", l'identifiant (MDT-38) doit être renseigné.
        Veuillez vous assurer que l'élément "ram:GlobalID" est présent dans "ram:IssuerTradeParty".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcx@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:IssuerTradeParty" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:IssuerTradeParty" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:IssuerTradeParty"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcx"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument/ram:IssuerTradeParty" priority="22" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcx'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcx@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:IssuerTradeParty"/>
               <xsl:if test="not((../../rsm:AcknowledgementDocument/ram:TypeCode != '305' or count(../ram:RecipientTradeParty/ram:RoleCode='DFH') ge 0) or not(ram:GlobalID))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-07_MDT-38_no" test="(../../rsm:AcknowledgementDocument/ram:TypeCode != '305' or count(../ram:RecipientTradeParty/ram:RoleCode='DFH') ge 0) or not(ram:GlobalID)">
                     <svrl:text>
        [BR-FR-CDV-07/MDT-38] : Lorsque Code type du bloc Acknowledgement (MDT-77) est égal à "305", l'identifiant (MDT-38) ne doit pas être renseigné.
        Veuillez retirer l'élément "ram:GlobalID" de "ram:IssuerTradeParty" dans ce cas.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcx@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:IssuerTradeParty" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:IssuerTradeParty" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:IssuerTradeParty"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcx"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument/ram:RecipientTradeParty" priority="21" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCcz'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCcz@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:RecipientTradeParty"/>
               <xsl:if test="not((ram:RoleCode = 'WK' or ram:RoleCode = 'DFH') or ram:URIUniversalCommunication/ram:URIID)">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-08_MDT-73" test="(ram:RoleCode = 'WK' or ram:RoleCode = 'DFH') or ram:URIUniversalCommunication/ram:URIID">
                     <svrl:text>
        [BR-FR-CDV-08/MDT-73] : Lorsque le rôle du destinataire (MDT-59) est différent de "WK" ou "DFH", l'adresse électronique du destinataire (MDT-73) est obligatoire.
        Veuillez vous assurer que l’élément "ram:URIID" est bien présent dans "ram:URIUniversalCommunication".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCcz@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:RecipientTradeParty" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:RecipientTradeParty" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:RecipientTradeParty"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCcz"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:TypeCode" priority="20" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdb'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdb@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:TypeCode"/>
               <xsl:if test="not(. = '23' or . = '305')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-09_MDT-77" test=". = '23' or . = '305'">
                     <svrl:text>
        [BR-FR-CDV-09/MDT-77] : Le code de type de document (MDT-77) est obligatoire et doit être égal à "23" ou "305".
        Valeur actuelle : "<xsl:value-of select="."/>". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdb@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:TypeCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:TypeCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:TypeCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdb"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerAssignedID" priority="19" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdd'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdd@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerAssignedID"/>
               <xsl:if test="not(.)">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-10_MDT-87" test=".">
                     <svrl:text>
        [BR-FR-CDV-10/MDT-87] : L'identifiant de la facture référencée (MDT-87) est obligatoire.
        Veuillez vous assurer que l’élément "ram:IssuerAssignedID" est bien présent dans "rsm:ReferenceReferencedDocument".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdd@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerAssignedID" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerAssignedID" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerAssignedID"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdd"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" priority="18" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdf'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdf@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
               <xsl:if test="not(exists(ram:FormattedIssueDateTime) or /rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode = '501')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-11_MDG-35" test="exists(ram:FormattedIssueDateTime) or /rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode = '501'">
                     <svrl:text>
        [BR-FR-CDV-11/MDG-35] : La date d’émission formatée de la facture référencée (MDG-35) est obligatoire,
        sauf si MDT-105 (code statut) est égal à "501" (IRRECEVABLE).
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdf@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdf"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" priority="17" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdh'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdh@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
               <xsl:if test="not(exists(ram:ProcessConditionCode))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-12_MDT-105" test="exists(ram:ProcessConditionCode)">
                     <svrl:text>
        [BR-FR-CDV-12/MDT-105] : Le code de condition de traitement (MDT-105) est obligatoire.
        Veuillez vous assurer que l’élément "ram:ProcessConditionCode" est bien présent dans "rsm:ReferenceReferencedDocument".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdh@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdh"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty" priority="16" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdj'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdj@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty"/>
               <xsl:if test="not((ram:GlobalID!='') or ../ram:ProcessConditionCode = '501')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-13_MDT-129" test="(ram:GlobalID!='') or ../ram:ProcessConditionCode = '501'">
                     <svrl:text>
        [BR-FR-CDV-13/MDT-129] : L'identifiant du vendeur émetteur de la facture (en direct ou pour son compte) (MDT-129) est obligatoire,
        sauf si MDT-105 est égal à "501".
        En cas de présence, une valeur au moins doit correspondre à l'Identifiant légal du VENDEUR tel que présent dans la facture en BT-30.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not(ram:GlobalID[@schemeID='0002']!='' or ../ram:ProcessConditionCode = '501')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="warning" id="BR-FR-CDV-13_MDT-129-2" test="ram:GlobalID[@schemeID='0002']!='' or ../ram:ProcessConditionCode = '501'">
                     <svrl:text>
        [BR-FR-CDV-13/MDT-129-2] : WARNING - MDT-105 est différent de "501" et il n'y a pas de MDT-129 (ID legal du Vendeur) avec un schemeID = 0002 pour un SIREN. C'est une erreur sauf si le Vendeur n'est pas assujetti à la TVA.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdj@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdj"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" priority="15" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdl'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdl@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
               <xsl:if test="not(not(ram:ProcessConditionCode = '212') or          ((count(ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic[ram:TypeCode = 'MEN']) ge 1 )         and (count(ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic[ram:TypeCode = 'MEN']) = count(ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic[ram:TypeCode = 'MEN' and ram:ValueAmount and ram:ValuePercent]))))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-14_MDT-207" test="not(ram:ProcessConditionCode = '212') or          ((count(ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic[ram:TypeCode = 'MEN']) ge 1 )         and (count(ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic[ram:TypeCode = 'MEN']) = count(ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic[ram:TypeCode = 'MEN' and ram:ValueAmount and ram:ValuePercent])))">
                     <svrl:text>
        [BR-FR-CDV-14/MDT-207] : Si le statut est "Encaissé" (MDT-105 = 212), ALORS il doit y avoir au moins 1 Bloc MDG-43 avec une valeur de MDT-207 = MEN et tous les blocs MDG-43 avec une valeur MDT-207 = "MEN" doivent contenir une valeur MDT-215 (Montant) et une valeur de MDT-224 (pourcentage de TVA).
        Veuillez vérifier la présence et le contenu de ces éléments.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdl@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdl"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode" priority="14" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdn'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdn@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode"/>
               <xsl:if test="not(not((.) = '210' or (.) = '213' or (.) = '501' or (.) = '207' or (.) = '206' or (.) = '208') or (((.) = '210' or (.) = '213' or (.) = '501' or (.) = '207' or (.) = '206' or (.) = '208') and ../ram:SpecifiedDocumentStatus/ram:ReasonCode))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-15_MDT-113" test="not((.) = '210' or (.) = '213' or (.) = '501' or (.) = '207' or (.) = '206' or (.) = '208') or (((.) = '210' or (.) = '213' or (.) = '501' or (.) = '207' or (.) = '206' or (.) = '208') and ../ram:SpecifiedDocumentStatus/ram:ReasonCode)">
                     <svrl:text>
        [BR-FR-CDV-15/MDT-113] : Code Statut : "<xsl:value-of select="."/>" : lorsque le statut (MDT-105 ou MDT-115) est égal à 210 (Refusée), 213 (Rejetée), 501 (Irrecevable), 207 (Litige), 206 (Suspendue) pu 208 (Approuvée Partiellement), lors un MOTIF (MDT-113) DOIT être présent.
        Veuillez vérifier la présence et le contenu du MOTIF (MDT-113).
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdn@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdn"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus" priority="13" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdp'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdp@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus"/>
               <xsl:if test="not(exists(ram:SequenceNumeric))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-16_MDT-124-2" test="exists(ram:SequenceNumeric)">
                     <svrl:text>
        [BR-FR-CDV-16/MDT-124-2] : Le numéro incrémental de détail de statut (MDT-124-2) est obligatoire si un détail de statut (MDG-37) est présent.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdp@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdp"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext" priority="12" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:variable name="TestPPF" select="(count(../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID) = 1 and ../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:GlobalID[@schemeID='0238'] = '0000' and ../rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode = 'DFH')"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdr'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdr@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext"/>
               <xsl:if test="not((not($TestPPF) and (ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID = ('REGULATED' ,'NON_REGULATED','B2C' ,'B2CINT','B2BINT', 'OUTOFSCOPE'))) or ($TestPPF and (string-length(normalize-space(ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID)) &lt;= 3)))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-01_MDT-2" test="(not($TestPPF) and (ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID = ('REGULATED' ,'NON_REGULATED','B2C' ,'B2CINT','B2BINT', 'OUTOFSCOPE'))) or ($TestPPF and (string-length(normalize-space(ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID)) &lt;= 3))">
                     <svrl:text>
        [BR-FR-CDV-CL-01/MDT-2] : La valeur de MDT-2 doit être l'une des suivantes : "REGULATED", "NON_REGULATED", "B2C", "B2CINT", "B2BINT", "OUTOFSCOPE" sauf pour un CDV pour le PPF pourlequel le nombre de caractères DOIT être inférieur à 3. 
        Valeur actuelle : CDV PPF ? (true) : "<xsl:value-of select="$TestPPF"/>" - Valeur MDT-2 : "<xsl:value-of select="ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID"/>". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdr@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdr"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument" priority="11" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdt'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdt@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument"/>
               <xsl:if test="not(not(../rsm:AcknowledgementDocument/ram:TypeCode = '305') or          ram:SenderTradeParty/ram:RoleCode = 'WK')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-02_MDT-21_305" test="not(../rsm:AcknowledgementDocument/ram:TypeCode = '305') or          ram:SenderTradeParty/ram:RoleCode = 'WK'">
                     <svrl:text>
        [BR-FR-CDV-CL-02/MDT-21] : Lorsque le statut (MDT-77) est "305", le rôle du partenaire commercial émetteur (MDT-21) doit être "WK".
        Valeur actuelle : "<xsl:value-of select="ram:SenderTradeParty/ram:RoleCode"/>".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not(not(../rsm:AcknowledgementDocument/ram:TypeCode = '23') or          ram:SenderTradeParty/ram:RoleCode = 'BY' or         ram:SenderTradeParty/ram:RoleCode = 'AB' or         ram:SenderTradeParty/ram:RoleCode = 'DL' or         ram:SenderTradeParty/ram:RoleCode = 'SE' or         ram:SenderTradeParty/ram:RoleCode = 'SR' or         ram:SenderTradeParty/ram:RoleCode = 'WK' or         ram:SenderTradeParty/ram:RoleCode = 'PE' or         ram:SenderTradeParty/ram:RoleCode = 'PR' or         ram:SenderTradeParty/ram:RoleCode = 'II' or         ram:SenderTradeParty/ram:RoleCode = 'IV')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-02_MDT-21_23" test="not(../rsm:AcknowledgementDocument/ram:TypeCode = '23') or          ram:SenderTradeParty/ram:RoleCode = 'BY' or         ram:SenderTradeParty/ram:RoleCode = 'AB' or         ram:SenderTradeParty/ram:RoleCode = 'DL' or         ram:SenderTradeParty/ram:RoleCode = 'SE' or         ram:SenderTradeParty/ram:RoleCode = 'SR' or         ram:SenderTradeParty/ram:RoleCode = 'WK' or         ram:SenderTradeParty/ram:RoleCode = 'PE' or         ram:SenderTradeParty/ram:RoleCode = 'PR' or         ram:SenderTradeParty/ram:RoleCode = 'II' or         ram:SenderTradeParty/ram:RoleCode = 'IV'">
                     <svrl:text>
        [BR-FR-CDV-CL-02/MDT-21] : Lorsque le statut (MDT-77) est "23", le rôle du partenaire commercial émetteur (MDT-21) doit être dans la liste suivante :
        "BY", "AB", "DL", "SE", "SR", "WK", "PE", "PR", "II", "IV".
        Valeur actuelle : "<xsl:value-of select="ram:SenderTradeParty/ram:RoleCode"/>".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdt@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdt"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument" priority="10" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdv'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdv@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument"/>
               <xsl:if test="not(not(../rsm:AcknowledgementDocument/ram:TypeCode = '305') or          ram:IssuerTradeParty/ram:RoleCode = 'WK')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-03_MDT-40_305" test="not(../rsm:AcknowledgementDocument/ram:TypeCode = '305') or          ram:IssuerTradeParty/ram:RoleCode = 'WK'">
                     <svrl:text>
        [BR-FR-CDV-CL-03/MDT-40] : Lorsque le statut (MDT-77) est "305", le rôle du partenaire commercial émetteur (MDT-40) doit être "WK".
        Valeur actuelle : "<xsl:value-of select="ram:IssuerTradeParty/ram:RoleCode"/>".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not(not(../rsm:AcknowledgementDocument/ram:TypeCode = '23') or          ram:IssuerTradeParty/ram:RoleCode = 'BY' or         ram:IssuerTradeParty/ram:RoleCode = 'AB' or         ram:IssuerTradeParty/ram:RoleCode = 'DL' or         ram:IssuerTradeParty/ram:RoleCode = 'SE' or         ram:IssuerTradeParty/ram:RoleCode = 'SR' or         ram:IssuerTradeParty/ram:RoleCode = 'PE' or         ram:IssuerTradeParty/ram:RoleCode = 'PR' or         ram:IssuerTradeParty/ram:RoleCode = 'II' or         ram:IssuerTradeParty/ram:RoleCode = 'IV')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-03_MDT-40_23" test="not(../rsm:AcknowledgementDocument/ram:TypeCode = '23') or          ram:IssuerTradeParty/ram:RoleCode = 'BY' or         ram:IssuerTradeParty/ram:RoleCode = 'AB' or         ram:IssuerTradeParty/ram:RoleCode = 'DL' or         ram:IssuerTradeParty/ram:RoleCode = 'SE' or         ram:IssuerTradeParty/ram:RoleCode = 'SR' or         ram:IssuerTradeParty/ram:RoleCode = 'PE' or         ram:IssuerTradeParty/ram:RoleCode = 'PR' or         ram:IssuerTradeParty/ram:RoleCode = 'II' or         ram:IssuerTradeParty/ram:RoleCode = 'IV'">
                     <svrl:text>
        [BR-FR-CDV-CL-03/MDT-40] : Lorsque le statut (MDT-77) est "23", le rôle du partenaire commercial émetteur (MDT-40) doit être dans la liste suivante :
        "BY", "AB", "DL", "SE", "SR", "PE", "PR", "II", "IV".
        Valeur actuelle : "<xsl:value-of select="ram:IssuerTradeParty/ram:RoleCode"/>".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdv@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdv"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode" priority="9" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdx'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdx@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode"/>
               <xsl:if test="not(. = 'BY' or . = 'AB' or . = 'DL' or . = 'SE' or . = 'SR' or          . = 'PE' or . = 'PR' or . = 'II' or . = 'IV' or . = 'WK' or . = 'DFH')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-04_MDT-59" test=". = 'BY' or . = 'AB' or . = 'DL' or . = 'SE' or . = 'SR' or          . = 'PE' or . = 'PR' or . = 'II' or . = 'IV' or . = 'WK' or . = 'DFH'">
                     <svrl:text>
        [BR-FR-CDV-CL-04/MDT-59] : Le rôle du partenaire commercial destinataire (MDT-59) doit être dans la liste suivante :
        "BY", "AB", "DL", "SE", "SR", "PE", "PR", "II", "IV", "WK", "DFH".
        Valeur actuelle : "<xsl:value-of select="."/>". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdx@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdx"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" priority="8" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCdz'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCdz@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
               <xsl:if test="not(../ram:TypeCode != '305' or          ram:StatusCode = '10' or          ram:StatusCode = '51' or          ram:StatusCode = '43' or          ram:StatusCode = '8' or          ram:StatusCode = '48' or         not(ram:StatusCode))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-05_MDT-88_305" test="../ram:TypeCode != '305' or          ram:StatusCode = '10' or          ram:StatusCode = '51' or          ram:StatusCode = '43' or          ram:StatusCode = '8' or          ram:StatusCode = '48' or         not(ram:StatusCode)">
                     <svrl:text>
        [BR-FR-CDV-CL-05/MDT-88] : Lorsque MDT-77 = "305" (Phase Transmission), siprésent, MDT-88 doit être l’un des codes suivants :
        "10", "51", "43", "8", "48".
        Valeur actuelle : "<xsl:value-of select="ram:StatusCode"/>".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not(../ram:TypeCode != '23' or          ram:StatusCode = '45' or          ram:StatusCode = '39' or          ram:StatusCode = '37' or          ram:StatusCode = '50' or          ram:StatusCode = '49' or          ram:StatusCode = '47' or          ram:StatusCode = '46' or          ram:StatusCode = '1'or         ram:StatusCode = '5'or         not(ram:StatusCode))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-05_MDT-88_23" test="../ram:TypeCode != '23' or          ram:StatusCode = '45' or          ram:StatusCode = '39' or          ram:StatusCode = '37' or          ram:StatusCode = '50' or          ram:StatusCode = '49' or          ram:StatusCode = '47' or          ram:StatusCode = '46' or          ram:StatusCode = '1'or         ram:StatusCode = '5'or         not(ram:StatusCode)">
                     <svrl:text>
        [BR-FR-CDV-CL-05/MDT-88] : Lorsque MDT-77 = "23" (Phase Traitement), si présent, MDT-88 doit être l’un des codes suivants :
        "45", "39", "37", "50", "49", "47", "46", "1", "5" (pour les autres statuts)
        Valeur actuelle : "<xsl:value-of select="ram:StatusCode"/>".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCdz@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCdz"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode" priority="7" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCeb'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCeb@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode"/>
               <xsl:if test="not(custom:is-valid-invoice-status-code(.))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="warning" id="BR-FR-CDV-CL-06_MDT-105" test="custom:is-valid-invoice-status-code(.)">
                     <svrl:text>
        [BR-FR-CDV-CL-06/MDT-105] : Le code de statut de facture (MDT-105) doit être dans la liste des codes autorisés :
        "200", "201", ..., "228".
        Valeur actuelle : "<xsl:value-of select="."/>".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCeb@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCeb"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ProcessConditionCode" priority="6" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCeb'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCeb@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ProcessConditionCode"/>
               <xsl:if test="not(custom:is-valid-invoice-status-code(.))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="warning" id="BR-FR-CDV-CL-06_MDT-115" test="custom:is-valid-invoice-status-code(.)">
                     <svrl:text>
        [BR-FR-CDV-CL-06/MDT-115] : Le code de statut de facture (MDT-115) doit être dans la liste des codes autorisés :
        "200", "201", ..., "228".
        Valeur actuelle : "<xsl:value-of select="."/>".
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCeb@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ProcessConditionCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ProcessConditionCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ProcessConditionCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCeb"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty/ram:RoleCode" priority="5" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCed'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCed@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty/ram:RoleCode"/>
               <xsl:if test="not(. = 'SE')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-07_MDT-132" test=". = 'SE'">
                     <svrl:text>
        [BR-FR-CDV-CL-07/MDT-132] : Le rôle du partenaire commercial émetteur (MDT-132) doit être "SE" (Vendeur).
        Valeur actuelle : "<xsl:value-of select="."/>". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCed@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty/ram:RoleCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty/ram:RoleCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty/ram:RoleCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCed"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:RecipientTradeParty/ram:RoleCode" priority="4" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCef'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCef@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:RecipientTradeParty/ram:RoleCode"/>
               <xsl:if test="not(. = 'BY' or . = 'AB' or . = 'DL' or . = 'SE' or . = 'SR' or          . = 'WK' or . = 'DFH' or . = 'PE' or . = 'PR' or          . = 'II' or . = 'IV')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-08_MDT-158" test=". = 'BY' or . = 'AB' or . = 'DL' or . = 'SE' or . = 'SR' or          . = 'WK' or . = 'DFH' or . = 'PE' or . = 'PR' or          . = 'II' or . = 'IV'">
                     <svrl:text>
        [BR-FR-CDV-CL-08/MDT-158] : Le rôle du partenaire commercial destinataire (MDT-158) doit être dans la liste suivante :
        "BY", "AB", "DL", "SE", "SR", "WK", "DFH", "PE", "PR", "II", "IV".
        Valeur actuelle : "<xsl:value-of select="."/>". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCef@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:RecipientTradeParty/ram:RoleCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:RecipientTradeParty/ram:RoleCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:RecipientTradeParty/ram:RoleCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCef"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ReasonCode" priority="3" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCeh'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCeh@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ReasonCode"/>
               <xsl:if test="not(custom:is-valid-status-reason-code(.))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113" test="custom:is-valid-status-reason-code(.)">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>" n'est pas dans la liste des codes autorisés :
        "RETRAIT_MAN_SERV", "ST_CT_NON_DECLAR", "SUPPR_COMP_AVOIR", "TRANSF_PMNT_REGIE", "CONTACT_ACHTR", 
        "NON_TRANSMISE", "JUSTIF_ABS", "ROUTAGE_ERR", "AUTRE", "COORD_BANC_ERR", "TX_TVA_ERR", "MONTANTTOTAL_ERR", "CALCUL_ERR", "NON_CONFORME", "DOUBLON", "DEST_INC", "DEST_ERR", "TRANSAC_INC", "EMMET_INC", "CONTRAT_TERM", "DOUBLE_FACT", "CMD_ERR", "ADR_ERR", "SIRET_ERR", "CODE_ROUTAGE_ERR", "REF_CT_ABSENT", "REF_ERR", "PU_ERR", "REM_ERR", "QTE_ERR", "ART_ERR", "MODPAI_ERR", "QUALITE_ERR", "LIVR_INCOMP", "REJ_SEMAN", "REJ_UNI", "REJ_COH", "REJ_ADR", "REJ_CONT_B2G", "REJ_REF_PJ", "REJ_ASS_PJ", "IRR_VIDE_F", "IRR_TYPE_F", "IRR_SYNTAX", "IRR_TAILLE_PJ", "IRR_NOM_PJ", "IRR_VID_PJ", "IRR_EXT_DOC", "IRR_TAILLE_F", "IRR_ANTIVIRUS", "IRR_NOM_F".
        Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '200' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '200' )) or (../../ram:ProcessConditionCode = '200' and ../ram:ProcessConditionCode != '200' )         or (.) = 'NON_TRANSMISE')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_200" test="(../../ram:ProcessConditionCode != '200' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '200' )) or (../../ram:ProcessConditionCode = '200' and ../ram:ProcessConditionCode != '200' )         or (.) = 'NON_TRANSMISE'">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_200] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut DÉPOSÉE (200) :
        "NON_TRANSMISE". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '213' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '213' )) or (../../ram:ProcessConditionCode = '213' and ../ram:ProcessConditionCode != '213' )         or (.) = 'MONTANTTOTAL_ERR' or (.) = 'CALCUL_ERR' or (.) = 'DOUBLON' or (.) = 'DEST_INC' or (.) = 'ADR_ERR'         or (.) = 'REJ_SEMAN' or (.) = 'REJ_UNI' or (.) = 'REJ_COH' or (.) = 'REJ_ADR' or (.) = 'REJ_CONT_B2G' or (.) = 'REJ_REF_PJ' or (.) = 'REJ_ASS_PJ')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_213" test="(../../ram:ProcessConditionCode != '213' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '213' )) or (../../ram:ProcessConditionCode = '213' and ../ram:ProcessConditionCode != '213' )         or (.) = 'MONTANTTOTAL_ERR' or (.) = 'CALCUL_ERR' or (.) = 'DOUBLON' or (.) = 'DEST_INC' or (.) = 'ADR_ERR'         or (.) = 'REJ_SEMAN' or (.) = 'REJ_UNI' or (.) = 'REJ_COH' or (.) = 'REJ_ADR' or (.) = 'REJ_CONT_B2G' or (.) = 'REJ_REF_PJ' or (.) = 'REJ_ASS_PJ'">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_213] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut REJETÉE (213) :
        "MONTANTTOTAL_ERR", "CALCUL_ERR", "DOUBLON", "DEST_INC", "ADR_ERR", "REJ_SEMAN", "REJ_UNI", "REJ_COH", "REJ_ADR", "REJ_CONT_B2G", "REJ_REF_PJ", "REJ_ASS_PJ".
        Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '210' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '210' )) or (../../ram:ProcessConditionCode = '210' and ../ram:ProcessConditionCode != '210' )         or (/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID[@schemeID = '0238'] = '9999')          or (.) = 'TX_TVA_ERR' or (.) = 'MONTANTTOTAL_ERR' or (.) = 'CALCUL_ERR' or (.) = 'NON_CONFORME' or (.) = 'DOUBLON' or (.) = 'DEST_ERR'         or (.) = 'TRANSAC_INC' or (.) = 'EMMET_INC' or (.) = 'CONTRAT_TERM' or (.) = 'DOUBLE_FACT' or (.) = 'CMD_ERR' or (.) = 'ADR_ERR' or (.) = 'REF_CT_ABSENT')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_210" test="(../../ram:ProcessConditionCode != '210' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '210' )) or (../../ram:ProcessConditionCode = '210' and ../ram:ProcessConditionCode != '210' )         or (/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID[@schemeID = '0238'] = '9999')          or (.) = 'TX_TVA_ERR' or (.) = 'MONTANTTOTAL_ERR' or (.) = 'CALCUL_ERR' or (.) = 'NON_CONFORME' or (.) = 'DOUBLON' or (.) = 'DEST_ERR'         or (.) = 'TRANSAC_INC' or (.) = 'EMMET_INC' or (.) = 'CONTRAT_TERM' or (.) = 'DOUBLE_FACT' or (.) = 'CMD_ERR' or (.) = 'ADR_ERR' or (.) = 'REF_CT_ABSENT'">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_210] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut REFUSÉE (210) :
        "TX_TVA_ERR", "MONTANTTOTAL_ERR", "CALCUL_ERR", "NON_CONFORME", "DOUBLON", "DEST_ERR", "TRANSAC_INC", "EMMET_INC", "CONTRAT_TERM", "DOUBLE_FACT", "CMD_ERR", "ADR_ERR", "REF_CT_ABSENT".
        Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '210' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '210' )) or (../../ram:ProcessConditionCode = '210' and ../ram:ProcessConditionCode != '210' )         or not(exists(//rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID)) or not(//rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID[@schemeID = '0238'] = '9999')         or (//rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID[@schemeID = '0238'] = '9999'         and ((.) = 'RETRAIT_MAN_SERV' or (.) = 'ST_CT_NON_DECLAR' or (.) = 'SUPPR_COMP_AVOIR' or (.) = 'TRANSF_PMNT_REGIE' or (.) = 'AUTRE' or (.) = 'COORD_BANC_ERR'         or (.) = 'TX_TVA_ERR' or (.) = 'MONTANTTOTAL_ERR' or (.) = 'CALCUL_ERR' or (.) = 'NON_CONFORME' or (.) = 'DOUBLON' or (.) = 'DEST_ERR'         or (.) = 'TRANSAC_INC' or (.) = 'EMMET_INC' or (.) = 'CONTRAT_TERM' or (.) = 'DOUBLE_FACT' or (.) = 'CMD_ERR' or (.) = 'ADR_ERR' or (.) = 'REF_CT_ABSENT' or (.) = 'LIVR_INCOMP')))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_210B2G" test="(../../ram:ProcessConditionCode != '210' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '210' )) or (../../ram:ProcessConditionCode = '210' and ../ram:ProcessConditionCode != '210' )         or not(exists(//rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID)) or not(//rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID[@schemeID = '0238'] = '9999')         or (//rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID[@schemeID = '0238'] = '9999'         and ((.) = 'RETRAIT_MAN_SERV' or (.) = 'ST_CT_NON_DECLAR' or (.) = 'SUPPR_COMP_AVOIR' or (.) = 'TRANSF_PMNT_REGIE' or (.) = 'AUTRE' or (.) = 'COORD_BANC_ERR'         or (.) = 'TX_TVA_ERR' or (.) = 'MONTANTTOTAL_ERR' or (.) = 'CALCUL_ERR' or (.) = 'NON_CONFORME' or (.) = 'DOUBLON' or (.) = 'DEST_ERR'         or (.) = 'TRANSAC_INC' or (.) = 'EMMET_INC' or (.) = 'CONTRAT_TERM' or (.) = 'DOUBLE_FACT' or (.) = 'CMD_ERR' or (.) = 'ADR_ERR' or (.) = 'REF_CT_ABSENT' or (.) = 'LIVR_INCOMP'))">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_210B2G] : SEULEMENT B2G : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut REFUSÉE B2G (210) :
        "RETRAIT_MAN_SERV", "ST_CT_NON_DECLAR", "SUPPR_COMP_AVOIR", "TRANSF_PMNT_REGIE", "CONTACT_ACHTR", "AUTRE", "COORD_BANC_ERR", "TX_TVA_ERR", "MONTANTTOTAL_ERR", "CALCUL_ERR", "NON_CONFORME", "DOUBLON", "DEST_ERR", "TRANSAC_INC", "EMMET_INC", "CONTRAT_TERM", "DOUBLE_FACT", "CMD_ERR", "ADR_ERR", "REF_CT_ABSENT", "LIVR_INCOMP".
        Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '207' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '207' )) or (../../ram:ProcessConditionCode = '207' and ../ram:ProcessConditionCode != '207' )         or (.) = 'AUTRE' or (.) = 'COORD_BANC_ERR' or (.) = 'TX_TVA_ERR' or (.) = 'MONTANTTOTAL_ERR' or (.) = 'CALCUL_ERR' or (.) = 'NON_CONFORME' or (.) = 'DOUBLON'         or (.) = 'DEST_INC' or (.) = 'DEST_ERR' or (.) = 'TRANSAC_INC' or (.) = 'EMMET_INC' or (.) = 'CONTRAT_TERM' or (.) = 'DOUBLE_FACT' or (.) = 'CMD_ERR'         or (.) = 'ADR_ERR' or (.) = 'SIRET_ERR' or (.) = 'CODE_ROUTAGE_ERR' or (.) = 'REF_CT_ABSENT' or (.) = 'REF_ERR' or (.) = 'PU_ERR' or (.) = 'REM_ERR'         or (.) = 'QTE_ERR' or (.) = 'ART_ERR' or (.) = 'MODPAI_ERR' or (.) = 'QUALITE_ERR' or (.) = 'LIVR_INCOMP')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_207" test="(../../ram:ProcessConditionCode != '207' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '207' )) or (../../ram:ProcessConditionCode = '207' and ../ram:ProcessConditionCode != '207' )         or (.) = 'AUTRE' or (.) = 'COORD_BANC_ERR' or (.) = 'TX_TVA_ERR' or (.) = 'MONTANTTOTAL_ERR' or (.) = 'CALCUL_ERR' or (.) = 'NON_CONFORME' or (.) = 'DOUBLON'         or (.) = 'DEST_INC' or (.) = 'DEST_ERR' or (.) = 'TRANSAC_INC' or (.) = 'EMMET_INC' or (.) = 'CONTRAT_TERM' or (.) = 'DOUBLE_FACT' or (.) = 'CMD_ERR'         or (.) = 'ADR_ERR' or (.) = 'SIRET_ERR' or (.) = 'CODE_ROUTAGE_ERR' or (.) = 'REF_CT_ABSENT' or (.) = 'REF_ERR' or (.) = 'PU_ERR' or (.) = 'REM_ERR'         or (.) = 'QTE_ERR' or (.) = 'ART_ERR' or (.) = 'MODPAI_ERR' or (.) = 'QUALITE_ERR' or (.) = 'LIVR_INCOMP'">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_207] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut LITIGE (207) :
       "AUTRE", "COORD_BANC_ERR", "TX_TVA_ERR", "MONTANTTOTAL_ERR", "CALCUL_ERR", "NON_CONFORME", "DOUBLON", "DEST_INC", "DEST_ERR", "TRANSAC_INC", "EMMET_INC", "CONTRAT_TERM", "DOUBLE_FACT",
        "CMD_ERR", "ADR_ERR", "SIRET_ERR", "CODE_ROUTAGE_ERR", "REF_CT_ABSENT", "REF_ERR", "PU_ERR", "REM_ERR", "QTE_ERR", "ART_ERR", "MODPAI_ERR", "QUALITE_ERR", "LIVR_INCOMP".
        Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '206' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '206' )) or (../../ram:ProcessConditionCode = '206' and ../ram:ProcessConditionCode != '206' )         or (.) = 'AUTRE' or (.) = 'CMD_ERR' or (.) = 'SIRET_ERR' or (.) = 'CODE_ROUTAGE_ERR' or (.) = 'REF_CT_ABSENT' or (.) = 'REF_ERR' or (.) = 'PU_ERR' or (.) = 'REM_ERR'         or (.) = 'QTE_ERR' or (.) = 'ART_ERR' or (.) = 'MODPAI_ERR' or (.) = 'QUALITE_ERR' or (.) = 'LIVR_INCOMP')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_206" test="(../../ram:ProcessConditionCode != '206' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '206' )) or (../../ram:ProcessConditionCode = '206' and ../ram:ProcessConditionCode != '206' )         or (.) = 'AUTRE' or (.) = 'CMD_ERR' or (.) = 'SIRET_ERR' or (.) = 'CODE_ROUTAGE_ERR' or (.) = 'REF_CT_ABSENT' or (.) = 'REF_ERR' or (.) = 'PU_ERR' or (.) = 'REM_ERR'         or (.) = 'QTE_ERR' or (.) = 'ART_ERR' or (.) = 'MODPAI_ERR' or (.) = 'QUALITE_ERR' or (.) = 'LIVR_INCOMP'">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_206] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut APPROUVÉE PARTIELLEMENT (206) :
        "AUTRE", "CMD_ERR", "SIRET_ERR", "CODE_ROUTAGE_ERR", "REF_CT_ABSENT", "REF_ERR", "PU_ERR", "REM_ERR", "QTE_ERR", "ART_ERR", "MODPAI_ERR", "QUALITE_ERR", "LIVR_INCOMP".
        Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '208' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '208' )) or (../../ram:ProcessConditionCode = '208' and ../ram:ProcessConditionCode != '208' )         or (.) = 'JUSTIF_ABS' or (.) = 'COORD_BANC_ERR' or (.) = 'CMD_ERR' or (.) = 'SIRET_ERR' or (.) = 'CODE_ROUTAGE_ERR' or (.) = 'REF_CT_ABSENT' or (.) = 'REF_ERR')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_208" test="(../../ram:ProcessConditionCode != '208' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '208' )) or (../../ram:ProcessConditionCode = '208' and ../ram:ProcessConditionCode != '208' )         or (.) = 'JUSTIF_ABS' or (.) = 'COORD_BANC_ERR' or (.) = 'CMD_ERR' or (.) = 'SIRET_ERR' or (.) = 'CODE_ROUTAGE_ERR' or (.) = 'REF_CT_ABSENT' or (.) = 'REF_ERR'">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_208] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut SUSPENDUE (208) :
        "JUSTIF_ABS", "COORD_BANC_ERR", "CMD_ERR", "SIRET_ERR", "CODE_ROUTAGE_ERR", "REF_CT_ABSENT", "REF_ERR".
        Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '221' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '221' )) or (../../ram:ProcessConditionCode = '221' and ../ram:ProcessConditionCode != '221' )         or (.) = 'ROUTAGE_ERR')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_221" test="(../../ram:ProcessConditionCode != '221' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '221' )) or (../../ram:ProcessConditionCode = '221' and ../ram:ProcessConditionCode != '221' )         or (.) = 'ROUTAGE_ERR'">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_221] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut ERREUR_ROUTAGE (221) :
        "ROUTAGE_ERR". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
               <xsl:if test="not((../../ram:ProcessConditionCode != '501' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '501' )) or (../../ram:ProcessConditionCode = '501' and ../ram:ProcessConditionCode != '501' )         or (.) = 'IRR_VIDE_F'  or (.) = 'IRR_TYPE_F'  or (.) = 'IRR_SYNTAX'  or (.) = 'IRR_TAILLE_PJ'  or (.) = 'IRR_NOM_PJ'  or (.) = 'IRR_VID_PJ'  or (.) = 'IRR_EXT_DOC'  or (.) = 'IRR_TAILLE_F'  or (.) = 'IRR_ANTIVIRUS' or (.) = 'IRR_NOM_F')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113_501" test="(../../ram:ProcessConditionCode != '501' and (not(../ram:ProcessConditionCode) or ../ram:ProcessConditionCode != '501' )) or (../../ram:ProcessConditionCode = '501' and ../ram:ProcessConditionCode != '501' )         or (.) = 'IRR_VIDE_F'  or (.) = 'IRR_TYPE_F'  or (.) = 'IRR_SYNTAX'  or (.) = 'IRR_TAILLE_PJ'  or (.) = 'IRR_NOM_PJ'  or (.) = 'IRR_VID_PJ'  or (.) = 'IRR_EXT_DOC'  or (.) = 'IRR_TAILLE_F'  or (.) = 'IRR_ANTIVIRUS' or (.) = 'IRR_NOM_F'">
                     <svrl:text>
        [BR-FR-CDV-CL-09/MDT-113_501] : Le code motif de statut (MDT-113) : "<xsl:value-of select="."/>", n'est pas dans la liste des codes autorisés pour le statut IRRECEVABLE (501) :
        "IRR_VIDE_F", "IRR_TYPE_F", "IRR_SYNTAX", "IRR_TAILLE_PJ", "IRR_NOM_PJ", "IRR_VID_PJ", "IRR_EXT_DOC, "IRR_TAILLE_F", "IRR_ANTIVIRUS, IRR_NOM_F". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCeh@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ReasonCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ReasonCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ReasonCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCeh"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:RequestedActionCode" priority="2" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCej'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCej@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:RequestedActionCode"/>
               <xsl:if test="not(custom:is-valid-invoice-action-code(.))">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-10_MDT-121" test="custom:is-valid-invoice-action-code(.)">
                     <svrl:text>
        [BR-FR-CDV-CL-10/MDT-121] : Le code d'action de facture (MDT-121) doit être dans la liste des codes autorisés :
        "NOA", "PIN", "NIN", "CNF", "CNP", "CNA", "OTH".
        Valeur actuelle : "<xsl:value-of select="."/>". Veuillez corriger cette valeur si nécessaire.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCej@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:RequestedActionCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:RequestedActionCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:RequestedActionCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCej"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:template match="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:TypeCode" priority="1" mode="d45aCcj">
      <xsl:param name="schxslt:rules" as="element(schxslt:rule)*"/>
      <xsl:param name="doc-base-uri" tunnel="yes" as="xs:string" select="''"/>
      <xsl:choose>
         <xsl:when test="empty($schxslt:rules[@pattern = 'd45aCel'][@context = generate-id(current())])">
            <schxslt:rule pattern="d45aCel@{$doc-base-uri}">
               <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:TypeCode"/>
               <xsl:if test="not(. = 'MEN' or . = 'MPA' or . = 'RAP' or . = 'ESC' or . = 'RAB' or . = 'REM' or . = 'MAP' or . = 'MAPTTC' or . = 'MNA' or . = 'MNATTC' or . = 'CBB' or . = 'DIV' or . = 'DVA' or . = 'MAJ')">
                  <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" location="{schxslt:location(.)}" flag="fatal" id="BR-FR-CDV-CL-11_MDT-207" test=". = 'MEN' or . = 'MPA' or . = 'RAP' or . = 'ESC' or . = 'RAB' or . = 'REM' or . = 'MAP' or . = 'MAPTTC' or . = 'MNA' or . = 'MNATTC' or . = 'CBB' or . = 'DIV' or . = 'DVA' or . = 'MAJ'">
                     <svrl:text>
        [BR-FR-CDV-CL-11/MDT-207] : La valeur du TypeCode (MDT-207) doit appartenir à la liste fermée des codes autorisés :
        MEN, MPA, RAP, ESC, RAB, REM, MAP, MAPTTC, MNA, MNATTC, CBB, DIV, DVA, MAJ.
        Valeur actuelle : "<xsl:value-of select="."/>". Veuillez corriger cette valeur si elle ne correspond pas à un code valide.
      </svrl:text>
                  </svrl:failed-assert>
               </xsl:if>
            </schxslt:rule>
         </xsl:when>
         <xsl:otherwise>
            <schxslt:rule pattern="d45aCel@{$doc-base-uri}">
               <xsl:comment xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:TypeCode" shadowed by preceeding rule</xsl:comment>
               <xsl:message xmlns:svrl="http://purl.oclc.org/dsdl/svrl">WARNING: Rule for context "rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:TypeCode" shadowed by preceeding rule</xsl:message>
               <svrl:suppressed-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl" context="rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:TypeCode"/>
            </schxslt:rule>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:next-match>
         <xsl:with-param name="schxslt:rules" as="element(schxslt:rule)*">
            <xsl:sequence select="$schxslt:rules"/>
            <schxslt:rule context="{generate-id()}" pattern="d45aCel"/>
         </xsl:with-param>
      </xsl:next-match>
   </xsl:template>
   <xsl:function xmlns:svrl="http://purl.oclc.org/dsdl/svrl" xmlns="http://www.w3.org/1999/XSL/TransformAlias" name="schxslt:location" as="xs:string">
      <xsl:param name="node" as="node()"/>
      <xsl:variable name="segments" as="xs:string*">
         <xsl:for-each select="($node/ancestor-or-self::node())">
            <xsl:variable name="position">
               <xsl:number level="single"/>
            </xsl:variable>
            <xsl:choose>
               <xsl:when test=". instance of element()">
                  <xsl:value-of select="concat('Q{', namespace-uri(.), '}', local-name(.), '[', $position, ']')"/>
               </xsl:when>
               <xsl:when test=". instance of attribute()">
                  <xsl:value-of select="concat('@Q{', namespace-uri(.), '}', local-name(.))"/>
               </xsl:when>
               <xsl:when test=". instance of processing-instruction()">
                  <xsl:value-of select="concat('processing-instruction(&#34;', name(.), '&#34;)[', $position, ']')"/>
               </xsl:when>
               <xsl:when test=". instance of comment()">
                  <xsl:value-of select="concat('comment()[', $position, ']')"/>
               </xsl:when>
               <xsl:when test=". instance of text()">
                  <xsl:value-of select="concat('text()[', $position, ']')"/>
               </xsl:when>
               <xsl:otherwise/>
            </xsl:choose>
         </xsl:for-each>
      </xsl:variable>
      <xsl:value-of select="concat('/', string-join($segments, '/'))"/>
   </xsl:function>
</xsl:transform>