
/****** Object:  StoredProcedure [dbo].[sp_ddw_materialize_v_app_data]    Script Date: 1/12/2017 8:15:27 PM ******/

--======================================================
-- Author:		Edson Landa
-- Date:		2026-01-30
-- Desc:		Add Fundmore fields
--======================================================

CREATE PROCEDURE [dbo].[sp_ddw_materialize_v_app_data]

AS
BEGIN
	
	SET NOCOUNT ON;
-- =========================================================================================================
IF OBJECT_ID('tempdb..#APPDATATEMP') IS NOT NULL DROP TABLE #APPDATATEMP

CREATE TABLE #APPDATATEMP(
	[line_Of_Business_Id] [int] NULL,
	[Lob_Name] [nvarchar](50) NULL,
	[deal_id_fx] [int] NULL,
	[municipal_risk_score] [nvarchar](3) NULL,
	[tier] [nvarchar](50) NULL,
	[risk_value] [int] NULL,
	[service_number] [nvarchar](255) NULL,
	[app_stage] [nvarchar](255) NULL,
	[app_status] [nvarchar](255) NULL,
	[status_date] [datetime2](3) NULL,
	[received_date] [datetime] NULL,
	[denied_date] [datetime] NULL,
	[committed_date] [datetime] NULL,
	[original_committed_date] [datetime] NULL,
	[collapsed_date] [datetime] NULL,
	[original_collapsed_date] [datetime] NULL,
	[fund_date] [datetime] NULL,
	[forecasted_fund_date] [datetime] NULL,
	[closing_date] [datetime] NULL,
	[system_fund_date] [datetime] NULL,
	[maturity_date] [datetime] NULL,
	[product_desc] [nvarchar](100) NULL,
	[product_type] [nvarchar](100) NULL,
	[financeProgram] [nvarchar](255) NULL,
	[total_loan] [money] NULL,
	[insurer_premium] [money] NULL,
	[fx_ltv] [decimal](12, 4) NULL,
	[gds] [decimal](12, 4) NULL,
	[tds] [decimal](12, 4) NULL,
	[gds3yr] [decimal](12, 4) NULL,
	[tds3yr] [decimal](12, 4) NULL,
	[approval_gds] [decimal](12, 4) NULL,
	[approval_tds] [decimal](12, 4) NULL,
	[TaxPayor] [nvarchar](255) NULL,
	[Down_payment] [money] NULL,
	[posted_rate] [decimal](12, 4) NULL,
	[fx_rate] [decimal](12, 4) NULL,
	[rate_premium] [decimal](12, 4) NULL,
	[rate_buydown] [decimal](12, 4) NULL,
	[fx_term] [int] NULL,
	[term_months] [int] NULL,
	[term_amortization] [decimal](12, 4) NULL,
	[effective_amortization] [decimal](12, 4) NULL,
	[deal_purpose] [nvarchar](255) NULL,
	[subPurpose] [nvarchar](255) NULL,
	[deal_type] [nvarchar](255) NULL,
	[total_payment] [money] NULL,
	[numBorrowers] [nvarchar](255) NULL,
	[finders_fee] [money] NULL,
	[underwriter_lastname] [nvarchar](255) NULL,
	[underwriter_firstname] [nvarchar](255) NULL,
	[underwriterAssocLastname] [nvarchar](255) NULL,
	[underwriterAssocFirstname] [nvarchar](255) NULL,
	[underwriter] [nvarchar](512) NULL,
	[underwriterAssoc] [nvarchar](512) NULL,
	[approver_lastname] [nvarchar](255) NULL,
	[approver_firstname] [nvarchar](255) NULL,
	[approver] [nvarchar](512) NULL,
	[mortgage_officer_lastname] [nvarchar](255) NULL,
	[mortgage_officer_firstname] [nvarchar](255) NULL,
	[mortgage_officer] [nvarchar](512) NULL,
	--rnyud add space from 1 char -> 50
	[funder] [nvarchar](50) NULL,
	[broker_company] [nvarchar](255) NULL,
	[broker_id] [nvarchar](25) NULL,
	[broker_name] [nvarchar](101) NULL,
	[broker_fsa] [nvarchar](3) NULL,
	[broker_province] [nvarchar](2) NULL,
	[broker_province_long] [nvarchar](25) NULL,
	[brokerEmail] [nvarchar](255) NULL,
	[subbroker_id] [nvarchar](25) NULL,
	[subbroker_name] [nvarchar](101) NULL,
	[subbroker_fsa] [nvarchar](3) NULL,
	[subbroker_province] [nvarchar](2) NULL,
	[subbroker_province_long] [nvarchar](25) NULL,
	[subBrokerEmail] [nvarchar](255) NULL,
	[sourceapp_id] [nvarchar](255) NULL,
	[bdm_region] [nvarchar](25) NULL,
	[bdm_name] [nvarchar](102) NULL,
	[property_city] [nvarchar](75) NULL,
	[property_province] [nvarchar](25) NULL,
	[property_province_abbr] [nvarchar](2) NULL,
	[property_fsa] [nvarchar](3) NULL,
	[dwelling_style] [nvarchar](150) NULL,
	[dwelling_type] [nvarchar](150) NULL,
	[propertyType] [nvarchar](255) NULL,
	[occupancy] [nvarchar](50) NULL,
	[newConstruction] [nvarchar](255) NULL,
	[property_usage] [nvarchar](150) NULL,
	[purchase_price] [money] NULL,
	[lending_value] [money] NULL,
	[appraisal_value] [money] NULL,
	[primary_property] [nvarchar](1) NULL,
	[propertyLocation] [nvarchar](255) NULL,
	[niq] [int] NULL,
	[mi_insurance] [nvarchar](255) NULL,
	[mi_indicator] [nvarchar](255) NULL,
	[mi_insurer] [nvarchar](255) NULL,
	[mi_existing_policy_number] [nvarchar](255) NULL,
	[mi_certificate_number] [nvarchar](255) NULL,
	[mi_status] [nvarchar](255) NULL,
	[mi_type] [nvarchar](255) NULL,
	[Pending_Flag] [nvarchar](255) NULL,
	[Pending_Status] [nvarchar](255) NULL,
	[mi_premium] [money] NULL,
	[borrower_key] [nvarchar](25) NULL,
	[borrower_beacon] [int] NULL,
	[borrower_surname] [nvarchar](50) NULL,
	[HigherCreditRisk] [nvarchar](100) NULL,
	[HigherCreditRiskReason] [nvarchar](100) NULL,
	[CreditSecurityRisk] [nvarchar](100) NULL,
	[CreditSecurityRiskReason] [nvarchar](100) NULL,
	[borrower_dob] [datetime] NULL,
	[borrower_income] [money] NULL,
	[total_income] [money] NULL,
	[borrower_income_status] [nvarchar](255) NULL,
	[borrowerEmail] [nvarchar](255) NULL,
	[citizenship] [nvarchar](255) NULL,
	[BrokerStatus] [nvarchar](255) NULL,
	[Liability] [decimal](38, 2) NULL,
	[Credit_Bureau_Date] [date] NULL,
	[bureauIdentifier] [nvarchar](255) NULL,
	[borrower_bankruptcy] [nvarchar](50) NULL,
	[borrower_timesBankrupt] [nvarchar](1) NULL,
	[max_credit] [int] NULL,
	[max_w_credt] [money] NULL,
	[Non_Conforming] [nvarchar](1) NULL,
	[Non_Conforming_reason] [nvarchar](200) NULL,
	[Non_Compliant] [nvarchar](1) NULL,
	[Non_Compliant_reason] [nvarchar](200) NULL,
	[denied_reason] [nvarchar](255) NULL,
	[legalLine1] [nvarchar](4000) NULL,
	[iad_date] [date] NULL,
	[iad_amount] [money] NULL,
	[cmhc_premium] [money] NULL,
	[lender_fee] [money] NULL,
	[totalAssets]  [money] NULL,
    [totalAssetDate] [Date] NULL,
	[buydown_amount] [money] NULL,
	[origination_fee] [money] NULL,
	[waterType] [nvarchar](255) NULL,
	[HeatType] [nvarchar](255) NULL,
	[SewageType] [nvarchar](255) NULL,
	[StructureAge] [nvarchar](255) NULL,
	[LivingSpace] [nvarchar](255) NULL,
	[LivingSpaceUnitOfMeasure] [nvarchar](255) NULL,
	[MLSListingFlag] [nvarchar](255) NULL,
	[TenureType] [nvarchar](255) NULL,
	[ExceptionReason] [nvarchar](255) NULL,
	[cashback_amount] [money] NULL,
	[record_datetime] [datetime2](3) NULL,
	[firstpymt_date] [date] NULL,
	[first_time_home_buyer] [nvarchar](1) NULL,
	[new_construction] [nvarchar](1) NULL,
	[existing_client] [nvarchar](255) NULL,
	[special_feature] [nvarchar](255) NULL,
	[number_of_units] [nvarchar](50) NULL,
	[res_status] [nvarchar](50) NULL,
	[first_payment_date] [datetime] NULL,
	[sourcePath] [nvarchar](300) NULL,
	[occupation] [nvarchar](255) NULL,
	[industrySector] [nvarchar](255) NULL,
	[jobTitle] [nvarchar](255) NULL,
	[customJobTitle] [nvarchar](300) NULL,
	[incomeType] [nvarchar](255) NULL,
	[legacy_municipal_risk_score]  [nvarchar](3) NULL,	
	[underwritingRiskValue]          [NVARCHAR] (20)   NULL 
	,[fullAddress]				  NVARCHAR (300)   NULL
	,[totalQulifyincome]           MONEY           NULL
	,[totalQulifyRentalincome]     MONEY           NULL
	,[LTITotalIncome] [money] NULL
	,[LTITotalLoanAmounts] [money] NULL
	,[LoantoIncome] [decimal](12, 4) NULL
	-- DOBrien TASK0170214: Fields for Mortgage Pipeline Report
	,[applicationOpened] [datetime] NULL -- Amritpal Raikhy : Fields (TASK0188860)
	,[brokerConditionsSatisfied] [datetime] NULL -- Amritpal Raikhy : Fields (TASK0188860)
	,[contactBroker] [datetime] NULL -- Amritpal Raikhy : Fields (TASK0202887)
	,[security_postal_code] [nvarchar](255) NULL
	,[application_fee] [decimal](10,2) NULL
	,[condo_flag] [nvarchar](2) NULL
	,[borrower_beacon_2] [nvarchar](8) NULL
	,[borrower_beacon_3] [nvarchar](8) NULL
	,[down_payment_description] [nvarchar](1024) NULL
)

	INSERT INTO #APPDATATEMP
	SELECT        
			APPL.[lineOfBusinessId]																AS [line_Of_Business_Id]
           ,LOB.[shortDesc]																		AS [Lob_Name]
           ,Convert(int,APPL.applicationSource)													AS [deal_id_fx]
           ,NULL																                AS [municipal_risk_score]
		   ,NULL																				AS [tier]
		   ,NULL																				AS [risk_value]
           ,APPL.[serviceNum]																	AS [service_number]
           ,APPL.[currentStatus]																AS [app_stage]
           ,APPL.[appstatus]																	AS [app_status]
           ,convert(datetime2(3),APPL.statusDate)												AS [status_date]
           ,CONVERT(datetime, APPL.receivedDate)														AS [received_date]
           ,CASE 
			WHEN APPL.currentstatus = 'denied' 
			THEN	(SELECT CAST(MIN(statusdate) AS datetime) 
					FROM dbo.t_dim_application DENI 
					WHERE DENI.applicationSource = APPL.applicationSource
					AND DENI.[lineOfBusinessId] = APPL.[lineOfBusinessId]		
					AND DENI.currentstatus = 'denied')
			ELSE 'January 01, 1900' 
			END																					AS [denied_date]
           ,CONVERT(datetime,APPL.commitmentissued)													AS [committed_date]
		   ,ISNULL( (SELECT MIN(t2.committeddate) 
					FROM [t_dim_application] t2 
					WHERE t2.applicationSource = APPL.applicationSource 
						AND t2.lineOfBusinessId = APPL.lineOfBusinessId AND
						t2.appStatus = 'committed'), '1900-01-01')								AS [original_committed_date]
          
		   , ISNULL( (SELECT CAST(MIN(statusdate) AS datetime) 
					FROM dbo.t_dim_application COLL 
					WHERE COLL.applicationSource = APPL.applicationSource
					AND COLL.lineOfBusinessId = APPL.lineOfBusinessId
					AND COLL.currentstatus = 'collapsed'   ),   'January 01, 1900' )     		AS [original_collapsed_date]

		   ,CASE 
			WHEN APPL.currentstatus = 'collapsed' 
			THEN	(SELECT CAST(MIN(statusdate) AS datetime) 
					FROM dbo.t_dim_application COLL 
					WHERE COLL.applicationSource = APPL.applicationSource
					AND COLL.lineOfBusinessId = APPL.lineOfBusinessId
					AND COLL.currentstatus = 'collapsed'   )
			ELSE 'January 01, 1900' 
			END																	  AS  [collapsed_date]

           ,CASE
			WHEN (APPL.lineOfBusinessId = 2 AND CONVERT(datetime,APPL.sysFundingDate) >= '2015-01-01') 
				THEN CONVERT(datetime,APPL.sysFundingDate)											--for bwb loans, use sysFundingDate (from Filogix) TASK0101997
			ELSE
				CASE																			--for PR loans, use original calculation
				WHEN APPL.currentstatus = 'funded' 
					THEN	(SELECT CAST(max(statusdate) AS datetime) 
							FROM dbo.t_dim_application FUND 
							WHERE FUND.applicationSource = APPL.applicationSource
							AND FUND.lineOfBusinessId = APPL.lineOfBusinessId
							AND FUND.currentstatus = 'funded')
				ELSE 'January 01, 1900' 
				END
            END																					AS [fund_date]
           ,CONVERT(datetime,APPL.closingdate)														AS [forecasted_fund_date]
           ,CONVERT(datetime,APPL.closingdate)														AS [closing_date]
           ,CONVERT(datetime,APPL.sysFundingDate)													AS [system_fund_date]
           ,CONVERT(datetime,APPL.maturity)															AS [maturity_date]
           ,isnull(PROD.productName,'')															AS [product_desc]   -- was APPL.productDescription, t_dim_product.productDescription is null
           ,isnull(PROD.[productLine],'unknown')												AS [product_type]
		   ,APPL.financeProgram																	AS [financeProgram]
           ,APPL.[totalLoan]																	AS [total_loan]
           ,isnull(APPL.mipremium,0.00)															AS [insurer_premium]
           ,APPL.[LTV]																			AS [fx_ltv]
           ,isnull(APPL.[gds],0.00)																AS [gds]
           ,isnull(APPL.[tds],00)																AS [tds]
		   ,isnull(APPL.[gds3yr],0.00)															AS [gds3yr]
           ,isnull(APPL.[tds3yr],00)															AS [tds3yr]
		   ,isnull(APPL.[approval_gds],0.00)													AS [approval_gds]
           ,isnull(APPL.[approval_tds],00)														AS [approval_tds]
	   	   ,APPL.[taxPayor]																		AS [taxPayor]
           ,APPL.[downPayment]																	AS [Down_payment]
           ,isnull(APPL.[postedRate],0.0000)													AS [posted_rate]
           ,APPL.[rate]																			AS [fx_rate]
           ,isnull(APPL.[premium],0.00)															AS [rate_premium]
           ,isnull(APPL.[buyDown],0.00)															AS [rate_buydown]
		   --,case when APPL.lineOfBusinessId = 2 and APPL.sourcePath = 'lmsDealOut' then APPL.[term]/12
		   --else APPL.[term]
		   --End																					AS [fx_term]
     --      ,case when APPL.lineOfBusinessId = 2 and APPL.sourcePath = 'lmsDealOut' then APPL.[term]
		   --else APPL.[term]*12
		   --End																					AS [term_months]
           ,APPL.[term]																			AS [fx_term]
           ,APPL.term*12																		AS [term_months]
           ,APPL.[amortTerm]																	as [term_amortization]
           ,isnull(APPL.[effectiveAmort],0.0000)												AS [effective_amortization]
           ,APPL.[applPurpose]																	AS [deal_purpose]
		   ,APPL.[subPurpose]																	AS [subPurpose]
           ,APPL.[applType]																		AS [deal_type]
           ,isnull(APPL.[totalPayment],0.00)													AS [total_payment]
		   ,APPL.[NumBorrowers]																	AS [numBorrowers]
           ,APPL.[brokerfee]																	AS [finders_fee]
           ,APPL.[underWriterLastName]															AS [underwriter_lastname]
           ,APPL.[underWriterFirstName]															AS [underwriter_firstname]
		   ,APPL.[underwriterAssocLastname]														AS [underwriterAssocLastname]
		   ,APPL.[underwriterAssocFirstname]													AS [[underwriterAssocFirstname]
           ,APPL.[underWriterLastname] + ', ' + APPL.[underWriterFirstname]						AS [underwriter]
		   ,APPL.[underwriterAssocLastname] + ', ' + APPL.[underwriterAssocFirstname]			AS [underwriterAssoc]
           ,APPL.[approvedByLastName]															AS [approver_lastname]
           ,APPL.[approvedByFirstName]															AS [approver_firstname]
           ,APPL.approvedByLastname + ', ' + APPL.[approvedByFirstname]							AS [approver]
           ,APPL.[mortgageOfficerLastName]														AS [mortgage_officer_lastname]
           ,APPL.[mortgageOfficerFirstName]														AS [mortgage_officer_firstname]
           ,APPL.[mortgageOfficerLastname] + ', ' + APPL.[mortgageOfficerFirstname]				AS [mortgage_officer]
		   -- interesting
           --,''																					AS [funder]

		   --rnyud TASK0138280 add funder name
		   ,APPL.funderName																		AS [funder]
           ,APPL.[brokerCompany]																AS [broker_company]
           ,BRO.[personSource]																	AS [broker_id]
            , CASE WHEN BRO.[givenName] IS NULL OR BRO.[givenName] LIKE '' THEN
				ltrim(rtrim(APPL.agentName))
				ELSE
				ltrim(rtrim(BRO.[givenName])) + ' ' + ltrim(rtrim(BRO.[surname]))
				END AS [broker_name]
           ,isnull(Left(ltrim(BRO.mailingPost),3),'')											AS [broker_fsa]
           ,BRO.[mailingProvince]																AS [broker_province]
           ,CASE BRO.[mailingProvince]
					WHEN ''								THEN 'NA'
					WHEN 'Alberta'						THEN 'Alberta'
					WHEN 'British Columbia'				THEN 'British Columbia'
					WHEN 'Manitoba'						THEN 'Manitoba'
					WHEN 'New Brunswick'				THEN 'New Brunswick'
					WHEN 'Newfoundland and Labrador'	THEN 'Newfoundland and Labrador'
					WHEN 'Northwest Territories'		THEN 'Northwest Territories'
					WHEN 'Nova Scotia'					THEN 'Nova Scotia'
					WHEN 'Nunavut'						THEN 'Nunavut'
					WHEN 'Ontario'						THEN 'Ontario'
					WHEN 'Prince Edward Island'			THEN 'Prince Edward Island'
					WHEN 'Quebec'						THEN 'Quebec'
					WHEN 'Saskatchewan'					THEN 'Saskatchewan'
					WHEN 'Yukon'						THEN 'Yukon'
					WHEN 'Other'						THEN 'NA'
					WHEN 'BC'							THEN 'British Columbia'
					WHEN 'AB'							THEN 'Alberta'
					WHEN 'SK'							THEN 'Saskatchewan'
					WHEN 'MB'							THEN 'Manitoba'					
					WHEN 'ON'							THEN 'Ontario'
					WHEN 'NB'							THEN 'New Brunswick'
					WHEN 'NS'							THEN 'Nova Scotia'
					WHEN 'PE'							THEN 'Prince Edward Island'
					WHEN 'NL'							THEN 'Newfoundland and Labrador'
					WHEN 'NT'							THEN 'Northwest Territories'
					WHEN 'YT'							THEN 'Yukon'
					WHEN 'NU'							THEN 'Nunavut'
					ELSE BRO.[mailingProvince]
		   END																					AS [broker_province_long]
		   ,BRO.[email]																				AS [brokerEmail]
		   --sub broker
		   ,subbro.[personSource]																	AS [subbroker_id]
           ,ltrim(rtrim(subbro.[givenName])) + ' ' + ltrim(rtrim(subbro.[surname]))				    AS [subbroker_name]
           ,isnull(Left(ltrim(subbro.mailingPost),3),'')											AS [subbroker_fsa]
           ,subbro.[mailingProvince]																AS [subbroker_province]
           ,CASE subbro.[mailingProvince]
					WHEN ''								THEN 'NA'
					WHEN 'Alberta'						THEN 'Alberta'
					WHEN 'British Columbia'				THEN 'British Columbia'
					WHEN 'Manitoba'						THEN 'Manitoba'
					WHEN 'New Brunswick'				THEN 'New Brunswick'
					WHEN 'Newfoundland and Labrador'	THEN 'Newfoundland and Labrador'
					WHEN 'Northwest Territories'		THEN 'Northwest Territories'
					WHEN 'Nova Scotia'					THEN 'Nova Scotia'
					WHEN 'Nunavut'						THEN 'Nunavut'
					WHEN 'Ontario'						THEN 'Ontario'
					WHEN 'Prince Edward Island'			THEN 'Prince Edward Island'
					WHEN 'Quebec'						THEN 'Quebec'
					WHEN 'Saskatchewan'					THEN 'Saskatchewan'
					WHEN 'Yukon'						THEN 'Yukon'
					WHEN 'Other'						THEN 'NA'
					WHEN 'BC'							THEN 'British Columbia'
					WHEN 'AB'							THEN 'Alberta'
					WHEN 'SK'							THEN 'Saskatchewan'
					WHEN 'MB'							THEN 'Manitoba'					
					WHEN 'ON'							THEN 'Ontario'
					WHEN 'NB'							THEN 'New Brunswick'
					WHEN 'NS'							THEN 'Nova Scotia'
					WHEN 'PE'							THEN 'Prince Edward Island'
					WHEN 'NL'							THEN 'Newfoundland and Labrador'
					WHEN 'NT'							THEN 'Northwest Territories'
					WHEN 'YT'							THEN 'Yukon'
					WHEN 'NU'							THEN 'Nunavut'
					ELSE subbro.[mailingProvince]
		   END																					AS [subbroker_province_long]
		   ,subBro.[email]																		AS [subBrokerEmail]
           ,APPL.[sourceAppId]																	AS [sourceapp_id]
		   ,appl.agentRegion																	AS [BDM_REGION]
           ,isnull(BDM.[BDMLastName],'Unassigned') + ', ' + isnull(BDM.[BDMFirstName],'')		AS [bdm_name]
           ,isnull(SEC.[sCity],bor.[residenceCity])												AS [property_city]
		   ,CASE isnull(SEC.[sProvince] ,Bor.residenceProvince)
					WHEN ''								THEN 'NA'
					WHEN 'Alberta'						THEN 'Alberta'
					WHEN 'British Columbia'				THEN 'British Columbia'
					WHEN 'Manitoba'						THEN 'Manitoba'
					WHEN 'New Brunswick'				THEN 'New Brunswick'
					WHEN 'Newfoundland and Labrador'	THEN 'Newfoundland and Labrador'
					WHEN 'Northwest Territories'		THEN 'Northwest Territories'
					WHEN 'Nova Scotia'					THEN 'Nova Scotia'
					WHEN 'Nunavut'						THEN 'Nunavut'
					WHEN 'Ontario'						THEN 'Ontario'
					WHEN 'Prince Edward Island'			THEN 'Prince Edward Island'
					WHEN 'Quebec'						THEN 'Quebec'
					WHEN 'Saskatchewan'					THEN 'Saskatchewan'
					WHEN 'Yukon'						THEN 'Yukon'
					WHEN 'Other'						THEN 'NA'
					WHEN 'BC'							THEN 'British Columbia'
					WHEN 'AB'							THEN 'Alberta'
					WHEN 'SK'							THEN 'Saskatchewan'
					WHEN 'MB'							THEN 'Manitoba'					
					WHEN 'ON'							THEN 'Ontario'
					WHEN 'NB'							THEN 'New Brunswick'
					WHEN 'NS'							THEN 'Nova Scotia'
					WHEN 'PE'							THEN 'Prince Edward Island'
					WHEN 'NL'							THEN 'Newfoundland and Labrador'
					WHEN 'NT'							THEN 'Northwest Territories'
					WHEN 'YT'							THEN 'Yukon'
					WHEN 'NU'							THEN 'Nunavut'
					ELSE isnull(SEC.[sProvince] ,Bor.residenceProvince)
		   END																					AS [property_province]
           ,SEC.[sProvince]																		AS [property_province_abbr]
           ,Left(ltrim(isnull(SEC.sPost,'')),3)													AS [property_fsa]
           ,SEC.[dwellingStyle]																	AS [dwelling_style]
           ,SEC.[dwellingType]																	AS [dwelling_type]
		   ,SEC.[buildingType]																	AS [propertyType]
           ,SEC.[occupancyStatus]																AS [occupancy]
		   ,SEC.[newConstruction]																AS [newConstruction]
           ,SEC.[propertyUse]																	AS [property_usage]
           ,isnull(SEC.[purchasePrice],0.00)													AS [purchase_price]
           ,APPL.[combinedlendingValue]															AS [lending_value]
           ,SEC.[appraisedPrice]																AS [appraisal_value]
           ,APPL.[primaryProperty]																AS [primary_property]
		   ,SEC.[propertyLocation]																AS [propertyLocation]
           ,APPL.[NIQ]																			AS [niq]
           ,APPL.[miInsurance]																	AS [mi_insurance]
           ,APPL.[miIndicator]																	AS [mi_indicator]
           ,APPL.[miInsurer]																	AS [mi_insurer]
           ,APPL.[miExistingPolicy]																AS [mi_existing_policy_number]
           ,APPL.[miCertificate]															    AS [mi_certificate_number]
           ,APPL.[miStatus]																		AS [mi_status]
           ,APPL.[miType]																		AS [mi_type]
		   ,APPL.[Pending_Flag]
		   ,APPL.[Pending_Status]
           ,isnull(APPL.[miPremium],0.00)														AS [mi_premium]
           ,BOR.[personSource]																	AS [borrower_key]
           ,Case
				   When BOR.[creditScore] is null then CRE.[MAX_CREDIT] 										
				   When BOR.[creditScore] < 1 then CRE.[MAX_CREDIT] 
			   Else BOR.[creditScore]
		   End																					AS [borrower_beacon]													
		   ,BOR.[surname]																		AS [borrower_surname]

		   
			--=================================================================================================================
			,'N' as'HigherCreditRisk'
			,NULL as'HigherCreditRiskReason'
			,'N' as'CreditSecurityRisk'
			,NULL as'CreditSecurityRiskReason'
			--==================================================================================================================

		   ,convert(dateTime,BOR.[dateOfBirth])													AS [borrower_dob]
           ,BOR.[incomeAmount]																	AS [borrower_income]
		   ,APPL.[qualifyingBorrowerTotalIncome]												AS [total_income]
		   ,NULL																				AS [borrower_income_Status]
		   ,BOR.[email]																			AS [borrowerEmail]
		   ,BOR.[Citizenship]																	AS [citizenship]
		   ,BRO.[BrokerStatus]	--should this be on the broker person, deal or borrower, originates in borrower ???
		   ,BOR.[Liability]
		   ,BOR.[Credit_Bureau_Date]
		   ,NULL																				AS [bureauIdentifier] -- updated latter
		   ,BOR.[bankruptcy]																	AS borrower_bankruptcy
		   ,BOR.[timesBankrupt]                                                                 AS borrower_timesBankrupt
           ,CRE.[MAX_CREDIT]																	AS [max_credit]
           ,CRE.[MAX_CREDIT] * APPL.[totalLoan]													AS [max_w_credt]
		   --
           ,APPL.nonConforming																	AS [Non_Conforming]
           ,APPL.nonConformingReason															AS [Non_Conforming_reason]
           ,APPL.nonCompliant																	AS [Non_Compliant]
           ,APPL.nonCompliantReason																AS [Non_Compliant_reason]
			--
           ,CASE APPL.denialReason WHEN '' THEN 'Unknown' ELSE APPL.denialReason END			AS [denied_reason]
		   ,SEC.[legalDesc1]																	AS [legalLine1]
           ,CONVERT(DATE,APPL.[IAD])															AS [iad_date]
           ,APPL.[iadAmount]																	AS [iad_amount]
           ,isnull(APPL.[cmhcPremium],0.00)														AS [cmhc_premium]
           ,APPL.[lenderFee]																	AS [lender_fee]
		   ,APPL.[totalAssets]																	AS [totalAssets]
		   ,APPL.[totalAssetDate]																AS [totalAssetDate]
           ,APPL.[buyDownAmount]																AS [buydown_amount]
           ,APPL.[originationFee]		   														AS [origination_fee]
		   ,SEC.[waterType]																		AS [waterType]
		   ,APPL.[HeatType]																	    AS [HeatType]
		   ,APPL.[SewageType]																	AS [SewageType]	
		   ,APPL.[StructureAge]																	AS [StructureAge]
           ,APPL.[LivingSpace]																	AS [LivingSpace]
           ,APPL.[LivingSpaceUnitOfMeasure]														AS [LivingSpaceUnitOfMeasure]
           ,APPL.[MLSListingFlag]																AS [MLSListingFlag]
           ,APPL.[TenureType]																	AS [TenureType]
           ,APPL.[ExceptionReason]																AS [ExceptionReason]
           ,isnull(APPL.[cashBackAmount],0.00)													AS [cashback_amount]
           ,CONVERT(DateTime2(3),APPL.[recordDateTime])											AS [record_datetime]
           ,CONVERT(DATE,APPL.[firstPmnt])													    AS [firstpymt_date]
           ,BOR.[firstTimeHomeBuyer]														    AS [first_time_home_buyer]
           ,CASE SEC.NewConstruction
			WHEN 'no' THEN 'N'
			WHEN '' THEN 'N'
			ELSE 'Y'
			END																					AS [new_construction]
           ,BOR.[existingClient]																AS [existing_client]
           ,APPL.[specialFeature]																AS [special_feature]
           ,SEC.[numberOfUnits]																	AS [number_of_units]
		   ,BOR.[residentialStatus]																AS [res_status]
		   ,CONVERT(DATE,APPL.[firstPmnt])														AS [first_payment_date]
		   ,APPL.[sourcePath]		   
		   ,ti.occupation
		   ,ti.industrySector
		   ,ti.jobTitle
		   ,ti.customJobTitle
		   ,ti.incomeType

		   ,NULL [legacy_municipal_risk_score]

		   ,NULL [underwritingRiskValue]
		   ,sec.fullAddress

		   ,NULL  [totalQulifyincome]
		   ,NULL  [totalQulifyRentalincome]
		   ,APPL.[LTITotalIncome]
		   ,APPL.[LTITotalLoanAmounts]
		   ,APPL.[LoantoIncome]
		   ,NULL [applicationOpened]          -- Amritpal Raikhy : Fields (TASK0188860)
		   ,NULL [brokerConditionsSatisfied]  -- Amritpal Raikhy : Fields (TASK0188860)
		   ,NULL [contactBroker]              -- Amritpal Raikhy : Fields (TASK0202887)
		    -- DOBrien TASK0174245: Adding 6 fields below as per request 
		   ,sec.sPost [postal_code] 
		   ,CASE
				WHEN APPL.totalLoan = 0 OR APPL.totalLoan IS NULL THEN 0
				ELSE ROUND((ISNULL(APPL.lenderFee, 0) / APPL.totalLoan) * 100, 2, 1)
			END [application_fee] 
		   ,CASE WHEN TenureType LIKE '%Condo%' THEN 'Y' else '' END AS [condo_flag]
		   ,'' [borrower_beacon_2]	-- DOBrien TASK0170214: blanks instead of NULL requested, treating as NVARCHAR
		   ,'' [borrower_beacon_3]
		   ,'' [down_payment_description]

		 FROM dbo.t_dim_application APPL
-- ===========================================================
		Left Join dbo.t_dim_lob LOB
		ON LOB.lineOfBusinessID = APPL.lineOfBusinessId 
		and LOB.isCurrent = 1
-- ===========================================================
		Left Join dbo.t_dim_product PROD
		ON PROD.productId = APPL.productId 
		and PROD.lineOfBusinessID = APPL.lineOfBusinessId 
		and PROD.isCurrent = 1
-- ===========================================================
-- Note: THis join is for dimBrokerId but is not currently populated
		Left Join dbo.t_fact_current FACT
		ON FACT.dimApplicationId = APPL.applicationId 
		and FACT.lineOfBusinessID = APPL.lineOfBusinessId 
		and FACT.isCurrent = 1
-- ===========================================================
-- Join person for Broker
		Left Join dbo.t_dim_Person BRO
		ON BRO.personSourceId = FACT.dimBrokerId
		and BRO.lineOfBusinessID = FACT.lineOfBusinessId 
		and BRO.isCurrent = 1 and BRO.personTypeGroup = 'Broker' 
-- ===========================================================
-- Join person for SubBroker
		Left Join dbo.t_dim_Person SubBro
		ON SubBro.personSourceId = FACT.dimSubBrokerId
		and SubBro.lineOfBusinessID = FACT.lineOfBusinessId 
		and SubBro.isCurrent = 1 and SubBro.personTypeGroup = 'SubBroker' 
-- ===========================================================
-- Join MDM.dbo.refBDM
	left Join MDM.dbo.refBDM BDM
	ON APPL.agentRegion = BDM.regionId
	and APPL.applicationDate between BDM.recStartDate and BDM.recEndDate -- Bug, this must be current BDM
--	and BDM.isCurrent = 1
-- ===========================================================
-- Join person for BDM
		--Left Join dbo.t_dim_Person BDM
		--ON BDM.personSourceId = FACT.dimBDMId
		--and BDM.lineOfBusinessID = FACT.lineOfBusinessId 
		--and BDM.personStatus = 'Active' and BDM.personTypeGroup = 'BDM' 
		--and BDM.recorddatetime = (Select max(BDM2.recorddatetime)
		--						  From dbo.t_dim_Person BDM2 
		--						  where BDM2.[personsourceid] = BDM.personSourceId
		--						  and  BDM.personStatus = 'Active' and BDM.personTypeGroup = 'BDM'
		--						  )
-- ===========================================================
-- Join person for borrower
-- DOBRIEN TASK0170214 2023-10-23: Changed logic for borrower income. If there is self-employed income, get the highest self-employed income attached to loan
		Left Join dbo.t_dim_Person BOR
		ON BOR.personSource = FACT.[dimClientBorrowerSource]	-- fix join conditions (source not id)
		and BOR.lineOfBusinessID = FACT.lineOfBusinessId 
		and BOR.isCurrent = 1 
		and BOR.personTypeGroup = 'Borrower'

		-- look for self employment income first. others will be filled down below
		outer apply (Select Top 1 ti.occupation, ti.industrySector,ti.jobTitle, ti.customJobTitle, ti.incomeType from t_dim_income ti 
	    where ti.applicationSource =  APPL.applicationSource
		AND ti.lineOfBusinessId = APPL.lineOfBusinessId
		and ti.isCurrent = 1 
		and ti.employmentHistoryStatus in ('Current','Active') 
		AND (ti.incomeType LIKE '%self%employed%' OR ti.incomeType LIKE '%BFS%')
		ORDER BY IncomeAmount DESC) ti
--Added this in to get the most recent record, confirmed with business this is the rule
		--and BOR.recorddatetime = (Select max(BOR2.recorddatetime)
		--						  From dbo.t_dim_Person BOR2 
		--						  where BOR2.[personsourceid] = BOR2.personSourceId
		--						  and  BOR2.isCurrent = 1 and BOR2.personTypeGroup = 'Borrower'
		--						  )
-- ===========================================================
-- Join Application Security Assoc
		Left Join dbo.t_dim_security SEC
		ON
		SEC.securitySource = FACT.dimApplicationSource -- original
		and SEC.lineOfBusinessID = FACT.lineOfBusinessId 
		--and SEC.recordDatetime  = (Select MAX(recordDatetime) FROM dbo.t_dim_security SEC2 where SEC2.securitySource = SEC.securitySOurce and SEC2.lineOfBusinessId = SEC.lineOfBusinessId)
		and SEC.isCurrent = 1
-- ===========================================================
-- Join PAA/person for borrower MAX_CREDIT
		Left Join (Select t1.ApplicationId, t1.lineofBusinessId, max(t2.creditScore) AS MAX_CREDIT
		FROM  dbo.personApplicationAssoc t1
		inner Join dbo.t_dim_Person t2
		ON t2.personsourceId = t1.personSourceId
		and t2.lineOfBusinessId = t1.lineOfBusinessId
		Group By t1.ApplicationId, t1.lineOfBusinessId) CRE
		ON CRE.ApplicationId = FACT.[dimApplicationId]
		and CRE.lineOfBusinessID = FACT.lineOfBusinessId 		
---- ===========================================================
---- Join Liability for credit risk checks
--		left join [dbo].[t_dim_liability] L
--		on FACT.dimliabilityid = L.liabilityid		
--		and FACT.[isCurrent] = 1	
-- ===========================================================
-- Join Application 1st time receives
		--left join dbo.t_dim_application APPL
		--ON Convert(int,APPL.applicationSource) = Convert(int,APPL.applicationSource)
		--and APPL.currentStatus	= 'Received'
		--and?APPL.receivedDate?=?(select?min(APPL2.receivedDate)?from?dbo.t_dim_application APPL2?where?APPL2.applicationSource?=?applicationSource)

		where APPL.isCurrent = 1 AND APPL.sourcePath NOT LIKE 'FM_Deal'
		--and appl.applicationSource = 171841

-- ===========================================================================================
-- Updates Section
-- ===========================================================================================

--=====================================================================
--	Borrower 2 and 3 beacon update DOBRIEN TASK0170214
IF OBJECT_ID('tempdb..#coborr') IS NOT NULL DROP TABLE #coborr
CREATE TABLE #coborr (
	deal_id_fx INT,
	line_of_business_id INT,
	creditScore INT,
	rnk INT
)

INSERT INTO #coborr
SELECT V.deal_id_fx,
	V.line_Of_Business_Id,
	P.creditScore,
	rnk = DENSE_RANK() OVER(PARTITION BY V.deal_id_fx, V.line_of_business_id ORDER BY P.incomeAmount DESC)
FROM #APPDATATEMP V

INNER JOIN personApplicationAssoc PAA
ON V.deal_id_fx = PAA.applicationSource
AND V.line_Of_Business_Id = PAA.lineOfBusinessId
AND PAA.isCurrent = 1

INNER JOIN t_dim_person P
ON P.personSourceId = PAA.personSourceId
AND P.lineOfBusinessId = PAA.lineOfBusinessId
AND P.iscurrent = 1 
AND P.personTypeId LIKE '%Co-Borrower'

WHERE PAA.personTypeGroup LIKE '%Co-Borrower'

	UPDATE A
	SET A.borrower_beacon_2 = ISNULL(CO.creditScore, '')
	FROM #APPDATATEMP A
	INNER JOIN #coborr CO
	ON A.deal_id_fx = CO.deal_id_fx
	AND A.line_Of_Business_Id = CO.line_Of_Business_Id
	AND CO.rnk = 1

	UPDATE A
	SET A.borrower_beacon_3 = ISNULL(CO.creditScore, '')
	FROM #APPDATATEMP A
	INNER JOIN #coborr CO
	ON A.deal_id_fx = CO.deal_id_fx
	AND A.line_Of_Business_Id = CO.line_Of_Business_Id
	AND CO.rnk = 2

IF OBJECT_ID('tempdb..#coborr') IS NOT NULL DROP TABLE #coborr



--=====================================================================
--	Downpayment Description Update DOBRIEN TASK0170214
IF OBJECT_ID('tempdb..#downpay') IS NOT NULL DROP TABLE #downpay
CREATE TABLE #downpay (
	applicationSource INT,
	lineofbusinessid NVARCHAR(255),
	[description] NVARCHAR(1024)
)

INSERT INTO #downpay
SELECT
	applicationSource,
	lineofbusinessid,
    [description] = STUFF((
          SELECT ', ' + dp2.description
          FROM t_dim_downPayment dp2
          WHERE dp2.applicationSource = dp.applicationSource
		  AND dp2.lineOfBusinessId = dp.lineOfBusinessId
		  AND dp2.iscurrent = 1
		  AND dp2.[description] <> ''	-- ignore blank down payment reasons for now
          FOR XML PATH('')), 1, 1, '')
FROM t_dim_downPayment dp

UPDATE A
SET A.[down_payment_description] = ISNULL(DP.[description], '')
FROM #APPDATATEMP A
INNER JOIN #downpay DP
ON A.deal_id_fx = DP.applicationSource
AND A.line_Of_Business_Id = DP.lineofbusinessid

IF OBJECT_ID('tempdb..#downpay') IS NOT NULL DROP TABLE #downpay




-- Updates for Income Status 20180508 RBT
	Select applicationSource,lineofBusinessId,incomeSource, borrowerSource, 'NIQ' as [incomeStatus]  
	INTO #TEMP
	FROM dbo.t_dim_income
	where NIQ = 1 --(jobTitle like '%NIQ%' OR customJobTitle like 'NIQ%'or incomeDescription like '%NIQ%')
	and incomeAmount > 10

	UNION ALL

	Select applicationSource,lineofBusinessId,incomeSource, borrowerSource, 'AlternateProvable' AS [incomeStatus] 
	FROM dbo.t_dim_income
	where  incomeType = 'Alternative Provable Income' and incomeAmount > 10
-- ===========================================================
-- Borrower income status
-- ===========================================================
	Update A
	Set A.[borrower_income_status] = B.[incomeSTatus]
	FROM #APPDATATEMP A
	Left Outer Join #TEMP B
	ON B.applicationSource = A.deal_id_fx
	and B.lineOfBusinessId = A.line_Of_Business_Id
	Where B.incomeStatus = 'AlternateProvable'
	and A.line_Of_Business_Id = B.lineOfBusinessId

	Update A
	Set A.[borrower_income_status] = B.[incomeSTatus]
	FROM #APPDATATEMP A
	Left Outer Join #TEMP B
	ON B.applicationSource = A.deal_id_fx
	and B.lineOfBusinessId = A.line_Of_Business_Id
	Where B.incomeStatus = 'NIQ'
	and A.line_Of_Business_Id = B.lineOfBusinessId

	--SAntymis - INC0083131
	Update A
	Set A.[borrower_income_status] = 'Provable'
	FROM #APPDATATEMP A
	Where A.[borrower_income_status] is NULL

	DROP TABLE #TEMP

-- ==========================================================================================
-- BureauIdentifier Update
	Update A
	Set A.bureauIdentifier = CS.bureauIdentifier
	FROM #APPDATATEMP A
	Left Outer Join t_dim_creditScore CS
	ON CS.personSource = A.borrower_key
	Where A.line_Of_Business_Id = CS.lineOfBusinessId
	and CS.isCurrent = 1
-- ==========================================================================================
-- ==========================================================================================
-- municipalZoning Updates based on mds1.mdm.municipalZoning
-- ==========================================================================================

	IF object_id('tempdb..#TEMP_securityMaster_APP') IS NOT NULL DROP TABLE #TEMP_securityMaster_APP 
	SELECT * INTO #TEMP_securityMaster_APP from [MDM].[dbo].[securityMaster] WITH(NOLOCK) WHERE iscurrent = 1  
	CREATE INDEX IX_#TEMPMDS_#TEMP_securityMaster_APP ON #TEMP_securityMaster_APP (fullAddress) 

	CREATE INDEX IX_#APPDATATEMP_APP ON #APPDATATEMP (fullAddress) 

		Update A
			Set A.[municipal_risk_score] = B.zoning
			FROM #APPDATATEMP A
		    -- Left Outer 
			 Join #TEMP_securityMaster_APP B  
			 ON a.fullAddress = B.fullAddress 
			-- where A.municipal_risk_score is NULL

		IF object_id('tempdb..#TEMP_securityMaster_APP') IS NOT NULL DROP TABLE #TEMP_securityMaster_APP 	
-- ======================================================================================
   -- due to securityMaster only built funded apps,  using municipalZoning for not funded apps
      
	Update A
			Set A.[municipal_risk_score] = B.zoning
			FROM #APPDATATEMP A
			Left Join mdm.dbo.municipalZoning B
			ON B.municipality = A.property_city and B.province = A.property_province_abbr 
			and B.isCurrent = 1
			where A.municipal_risk_score is NULL
			and B.municipality = A.property_city and B.province = A.property_province_abbr

-- Final Record Cleanup
			Update A
			Set A.[municipal_risk_score] = 'Z'
			FROM #APPDATATEMP A
			where [municipal_risk_score] is NULL -- Moves all field values to Z if a data quailty or FSA issue exists
-- ==========================================================================================
-- [legacy_municipal_risk_score] Updates based on mdm.municipalZoning
-- ==========================================================================================
	Update A
			Set A.[legacy_municipal_risk_score] = B.zoning 
			FROM #APPDATATEMP A
			Left Join mdm.dbo.[legacyMunicipalZoning] B
			ON B.municipality = A.property_city and B.province = A.property_province_abbr
        	and B.recordDatetime = (select max(recordDatetime) FROM mdm.dbo.[legacyMunicipalZoning] B2 
										where B2.municipality = B.municipality 
										and B2.province = B.province 
										--and B2.recordDatetime <= A.record_datetime
										 )   
			where A.[legacy_municipal_risk_score] is NULL
			and B.municipality = A.property_city and B.province = A.property_province_abbr

		Update A
			Set A.[legacy_municipal_risk_score] = 'Z'
			FROM #APPDATATEMP A
			where [legacy_municipal_risk_score] is NULL -- Moves all field values to Z if a data quailty or FSA issue exists
-- Final Record Cleanup
			--Update A
			--Set A.[legacy_municipal_risk_score] = 'Z'
			--FROM #APPDATATEMP A
			--where [legacy_municipal_risk_score] is NULL 

/* moved to [dbo].[sp_ddwh_t_dim_risk_load]; Dec 9, 2020 GG

-- Updates for tier and riskValue
	Update AD
	Set AD.tier = dr.tier,
		AD.risk_value = dr.riskValue
	FROM #APPDATATEMP AD
	Left Outer Join dbo.t_dim_risk dr
	ON AD.deal_id_fx = dr.applicationSource and dr.isCurrent = 1
	--SAntymis  - TASK0057157 - Grabs riskValue from dim_risk instead of fact_risk

*/		

--========================================================================================
 -- Update(s) for Risk Flagging		
			update A
			set A.HigherCreditRisk = 'Y'
			
			--CASE
			--							 WHEN LiabilityType = 'Judgements' and A.borrower_income > 0 or A.borrower_bankruptcy <> 'Never Bankrupt' THEN 'Y'
			--							  WHEN LiabilityType = 'Collections' and A.borrower_income > 0 or A.borrower_bankruptcy <> 'Never Bankrupt' THEN 'Y'
			--							   WHEN LiabilityType = 'Mortgage Arrears' and A.borrower_income > 0 or A.borrower_bankruptcy <> 'Never Bankrupt'THEN 'Y'
			--							   --Else 'N' (Already defaulted to 'N'
			--						 END
			
			from #APPDATATEMP A
			left join t_dim_liability L
			on  A.deal_id_fx = L.ApplicationSource
			AND A.line_Of_Business_Id = L.lineOfBusinessId
			WHERE (LiabilityType in ('Judgements','Collections','Mortgage Arrears') 
			and A.borrower_income > 0 and L.includedInTDS = 'Y') 
			or  A.borrower_bankruptcy <> 'Never Bankrupt' 

--======================================================================================
-- Update(s) for Risk Flagging				
		update A
			set A.HigherCreditRiskReason = CASE
												When L.LiabilityType = ('Judgements') and Borrower_Income > 0 Then 'Judgements'
												When L.LiabilityType = ('Collections') and Borrower_Income > 0 Then 'Collections'
												When L.LiabilityType = ('Mortgage Arrears') and Borrower_Income > 0 Then 'Mortgage Arrears'
												When Borrower_Bankruptcy = ('Consumer Proposal Ongoing') Then 'Consumer Proposal'
												When Borrower_Bankruptcy = ('Consumer Proposal Discharged') Then 'Consumer Proposal'
												When Borrower_Bankruptcy = ('Fully Discharged') Then 'Bankrupt'
												When Borrower_Bankruptcy = ('Partially Discharged') Then 'Bankrupt'
												When Borrower_Bankruptcy = ('%Bnkrpcy%') Then 'Bankrupt'
												When Borrower_Bankruptcy = ('%Bankruptcy%') Then 'Bankrupt'
												--Else NULL (field is already defaulted null)
											END
			from #APPDATATEMP A
			left join t_dim_liability L
			on  A.deal_id_fx = L.ApplicationSource
			AND A.line_Of_Business_Id = L.lineOfBusinessId
			where (L.LiabilityType in ('Judgements','Collections','Mortgage Arrears') 
			or Borrower_Bankruptcy in ('Consumer Proposal Ongoing','Consumer Proposal Discharged','Fully Discharged','Partially Discharged','%Bnkrpcy%','%Bankruptcy%'))
			and includedInTDS = 'Y'
--======================================================================================
-- Update(s) for Risk Flagging		
	Update A
	Set A.CreditSecurityRisk = 'Y'
	from #APPDATATEMP A
	left join t_dim_liability L
	on  A.deal_id_fx = L.ApplicationSource
	AND A.line_Of_Business_Id = L.lineOfBusinessId
	where L.LiabilityType in ('Personal Income Tax Arrears', 'Property Tax Arrears')
	and Borrower_Income > 0 and includedInTDS = 'Y'

--======================================================================================
-- Update(s) for Risk Flagging		
	Update A
	Set A.CreditSecurityRiskReason = CASE 
										When L.liabilityType = 'Personal Income Tax Arrears' and Borrower_Income > 0 Then 'Personal Income Tax Arrears'
										When L.liabilityType = 'Property Tax Arrears' and Borrower_Income > 0 Then 'Property Tax Arrears'
										--Else NULL (field is already defaulted null)
										END

	from #APPDATATEMP A
	left join t_dim_liability L
	on  A.deal_id_fx = L.ApplicationSource
	AND A.line_Of_Business_Id = L.lineOfBusinessId
	where L.LiabilityType in ('Personal Income Tax Arrears', 'Property Tax Arrears')
	and Borrower_Income > 0 and includedInTDS = 'Y'

--======================================================================================

-- Update(s) for BDM REGION
	Update A
	Set BDM_REGION = A2.AgentRegion
	From #APPDATATEMP A
	left outer join t_dim_application a2 on a2.applicationsource = a.deal_id_fx and a2.iscurrent = 1
	and A.line_Of_Business_Id = a2.lineOfBusinessId
	Where BDM_REGION is null

--======================================================================================
--======================================================================================

-- Update(s) for Borrower_Beacon
	Update A
	Set A.borrower_beacon = BOR.creditScore
	From #APPDATATEMP A
	left outer join t_dim_person BOR on BOR.personSource = a.Borrower_Key
	where BOR.recordDatetime = (Select max(recordDAtetime) 
								  From dbo.t_dim_Person BOR2 
								  where BOR2.[personsourceid] = BOR2.personSourceId
								  and  BOR2.isCurrent = 1 and BOR2.personTypeGroup = 'Borrower'
								  )



-- ===============================================================
--  calculate value for [underwritingRiskValue] 
-- ===============================================================
			update #APPDATATEMP set [underwritingRiskValue] =  [dbo].[fBWB_get_RiskMatrixScore]
										(
											NIQ ,			
											fx_ltv ,			
											borrower_beacon ,				
											approval_gds , 
											approval_tds ,		
											[municipal_risk_score],	
											Occupancy,
											[Non_Compliant], 
											[Non_Conforming],
											[Non_Conforming_reason],
											[fund_date],
											received_date,
											CASE --INC0137925
												WHEN ISNULL(mi_insurer, 'None') = 'None' THEN 0
												ELSE 1
											END	
										    ,committed_date								  
										)
             
		     WHERE  [underwritingRiskValue] IS NULL
-- ===============================================================
-- update original Advance Date from post funded loan to system_fund_date of app_data if it exists

	--;with AdvanceDate
	--AS
	--(
	--SELECT  L.loanId
	--	  ,AD.[deal_id_fx]
	--	  ,AD.[line_Of_Business_Id]  
	--	  ,[Original_Advance_Date]
	--	  ,[Current_Advance_Date]
	--	  ,AD.fund_date
	--	  ,AD.system_fund_date
	 
  
	--  FROM [dbo].[t_dim_loan] L
	--  inner join #APPDATATEMP AD
	--  ON AD.deal_id_fx = L.dealId
	--  and L.iscurrent = 1
	--  and L.lineOfBusinessId = 2
	--  and AD.line_Of_Business_Id = 2
	--  )


	--  Update TAD
	--  Set TAD.system_fund_date = AD.original_advance_date
	--  FROM #APPDATATEMP TAD
	--  Left Join AdvanceDate AD
	--  ON AD.Deal_Id_fx = TAD.deal_id_fx
	--  where TAD.line_Of_Business_Id = 2
	--  and AD.line_Of_Business_Id= 2
	
-- ===============================================================
  /* Calcuate [totalQulifyincome] and [totalQulifyRentalincome]   */

  ; with cte_income as (  
			select a.lineOfBusinessId, cast( a.applicationSource  as int) dealId
			, SUM( cast ( 
						case when  [IncomeType] like  '%Rental%'   then 
							case when b.[incomePeriod] ='Weekly'  then a.[incomeAmount] * 52 * b.percentGDS
									when b.[incomePeriod] ='Bi-Weekly'  then a.[incomeAmount] * 26 * b.percentGDS
									when b.[incomePeriod] ='Semi-Monthly'  then a.[incomeAmount] * 24 * b.percentGDS
									when b.[incomePeriod] ='Monthly'  then a.[incomeAmount] * 12 * b.percentGDS
									when b.[incomePeriod] ='Quarterly'  then a.[incomeAmount] * 4 * b.percentGDS
									when b.[incomePeriod] ='Annual'  then a.[incomeAmount] * 1 * b.percentGDS
									else a.[incomeAmount] * b.percentGDS end
						else 0 end  as money )
			
					 )  [totalQulifyRentalincome]  

			/*
			, SUM( cast ( 
						case when  [IncomeType] like  '%Rental%'   then 
							case when b.[incomePeriod] ='Weekly'  then a.[incomeAmount] * 52 * b.percentGDS
									when b.[incomePeriod] ='Bi-Weekly'  then a.[incomeAmount] * 26 * b.percentGDS
									when b.[incomePeriod] ='Semi-Monthly'  then a.[incomeAmount] * 24 * b.percentGDS
									when b.[incomePeriod] ='Monthly'  then a.[incomeAmount] * 12 * b.percentGDS
									when b.[incomePeriod] ='Quarterly'  then a.[incomeAmount] * 4 * b.percentGDS
									when b.[incomePeriod] ='Annual'  then a.[incomeAmount] * 1 * b.percentGDS
									else a.[incomeAmount] * b.percentGDS end
						else 0 end  as money )
			
					 )  +

			SUM ( cast ( 
							case when  [IncomeType] not like  '%Rental%'   then 
								case when b.[incomePeriod] ='Weekly'  then a.[incomeAmount] * 52 
										when b.[incomePeriod] ='Bi-Weekly'  then a.[incomeAmount] * 26 
										when b.[incomePeriod] ='Semi-Monthly'  then a.[incomeAmount] * 24 
										when b.[incomePeriod] ='Monthly'  then a.[incomeAmount] * 12 
										when b.[incomePeriod] ='Quarterly'  then a.[incomeAmount] * 4 
										when b.[incomePeriod] ='Annual'  then a.[incomeAmount] * 1 
										else a.[incomeAmount]  end
							else 0 end  as money )
			
								) [totalQulifyincome]
                  */

				,  SUM( cast (  
							case when b.[incomePeriod] ='Weekly'  then a.[incomeAmount] * 52 * b.percentGDS
									when b.[incomePeriod] ='Bi-Weekly'  then a.[incomeAmount] * 26 * b.percentGDS
									when b.[incomePeriod] ='Semi-Monthly'  then a.[incomeAmount] * 24 * b.percentGDS
									when b.[incomePeriod] ='Monthly'  then a.[incomeAmount] * 12 * b.percentGDS
									when b.[incomePeriod] ='Quarterly'  then a.[incomeAmount] * 4 * b.percentGDS
									when b.[incomePeriod] ='Annual'  then a.[incomeAmount] * 1 * b.percentGDS
									else a.[incomeAmount] * b.percentGDS end
						   as money ) 
					 ) [totalQulifyincome]
			FROM [dbo].[t_dim_income] a

			cross apply (  select isnull(nullif(LTRIM(RTRIM(a.[incomePeriod])), '') , 'Annual' ) [incomePeriod]
						   , case when ISNUMERIC( a.[percentGDS] ) = 1 and CAST( a.[percentGDS] as decimal(8,2))< 100
							 then CAST( a.[percentGDS] as decimal(8,2)) / 100.00 else 1.00 end [percentGDS] ) b
 

			where isCurrent = 1 and employmentHistoryStatus not in ( 'Inactive', 'Previous', 'Deleted')
			  -- and a.[incomePeriod] is not null and a.[incomePeriod] != 'Unknown'  
			group by lineOfBusinessId, applicationSource      
  )

  update a set [totalQulifyincome] =  i.[totalQulifyincome]
             , [totalQulifyRentalincome] = i.[totalQulifyRentalincome]

  from cte_income i 
  join #APPDATATEMP a 
  on a.line_Of_Business_Id = i.lineOfBusinessId
  and a.[deal_id_fx] = i.dealId



  /**
	2024-07-04 TOM LI INC0194534  FLX [Income], using app_TotalIncome to replace income if income less 
**/

	update t set [totalQulifyincome] = a.qualifyingBorrowerTotalIncome 
				  from t_dim_application a 
				  join #APPDATATEMP t 
				  on a.lineOfBusinessId = t.line_Of_Business_Id
				  and a.applicationSource =t.deal_id_fx  
				  where   a.lineOfBusinessId = 2
				    and a.isCurrent = 1
					--- INC0233233 remove this condition: and t.[totalQulifyincome] <  a.qualifyingBorrowerTotalIncome 
				   -- and t.[totalQulifyincome] <  a.qualifyingBorrowerTotalIncome 
				    and a.applicationsource < 200000  
				    and  t.deal_id_fx < 200000

-- ===============================================================
-- ===============================================================
--	DOBrien: Update income information of the file if the income type is not self-employed
-- ==================================================================

UPDATE A
SET		   A.occupation = T.occupation,
		   A.industrySector = T.industrySector,
		   A.jobTitle = T.jobTitle,
		   A.customJobTitle = T.customJobTitle,
		   A.incomeType = T.incomeType,
		   A.borrower_key = T.borrowerSource
FROM #APPDATATEMP A
INNER JOIN
(SELECT 
		I.borrowerSource,
		I.incomeAmount,
		I.occupation, 
		I.industrySector, 
		I.jobTitle, 
		I.customJobTitle, 
		I.incomeType, 
		I.applicationSource, 
		I.lineOfBusinessId, 
		I.isCurrent, 
		I.employmentHistoryStatus
FROM t_dim_income I
) T

-- get the highest earning income on application that is over $100
ON T.applicationSource =  A.deal_id_fx
	AND T.lineOfBusinessId = A.line_of_business_id
	and T.isCurrent = 1 
	and T.employmentHistoryStatus in ('Current','Active', '') 
	AND T.incomeAmount = (SELECT MAX(T2.incomeAmount)
							FROM t_dim_income T2
							WHERE T.applicationSource = T2.applicationSource
							AND T.lineOfBusinessId = T2.lineOfBusinessId
							AND T2.employmentHistoryStatus IN ('Current', 'Active', '')
							AND T2.iscurrent = 1
							AND T.incomeAmount > 100
							)
WHERE A.incomeType IS NULL


----Below script is used to add three columns 'Application Opened', 'Broker Conditions Satisfied' and 'contactBroker' in the appdata table
-------------------------------Amritpal Raikhy (TASK0188860/TASK0202887)
UPDATE A
SET A.applicationOpened=U.endDate
From #APPDATATEMP A
--left outer 
left join  [lnkStaging].[LMS_Extracts].[dbo].[BWB_UWTimeAnalysis] U
    on U.account = A.deal_id_fx 
	Where U.processTask = 'Application Opened'

-- Update brokerConditionsSatisfied column
UPDATE A
SET A.brokerConditionsSatisfied=U.endDate
From #APPDATATEMP A
--left outer 
left join  [lnkStaging].[LMS_Extracts].[dbo].[BWB_UWTimeAnalysis] U
    on U.account = A.deal_id_fx 
	Where U.processTask = 'Broker Conditions Satisfied'

-- Update contactBroker column
UPDATE A
SET A.contactBroker=U.endDate
From #APPDATATEMP A
--left outer 
left join  [lnkStaging].[LMS_Extracts].[dbo].[BWB_UWTimeAnalysis] U
    on U.account = A.deal_id_fx 
	Where U.processTask = 'Contact Broker'


----------------------------------Amritpal Raikhy  (TASK0188860/TASK0202887)

-- ===============================================================
	TRUNCATE TABLE dbo.appData
-- ===============================================================
INSERT INTO [dbo].[appData]
       (  [line_Of_Business_Id]
		,[Lob_Name]
		,[deal_id_fx]
        ,[municipal_risk_score]
	    ,[tier] 
	    ,[risk_value] 
		,[service_number]
		,[app_stage]
		,[app_status]
		,[status_date]
		,[received_date]
		,[denied_date]
		,[committed_date]
		,[original_committed_date]
		,[collapsed_date]
		,[original_collapsed_date]
		,[fund_date]
		,[forecasted_fund_date]
		,[closing_date]
		,[system_fund_date]
		,[maturity_date]
		,[product_desc]
		,[product_type]
		,[financeProgram]
		,[total_loan]
		,[insurer_premium]
		,[fx_ltv]
		,[gds]
		,[tds]
		,[gds3yr]
		,[tds3yr]
		,[approval_gds]
		,[approval_tds]
		,[TaxPayor]
		,[Down_payment]
		,[posted_rate]
		,[fx_rate]
		,[rate_premium]
		,[rate_buydown]
		,[fx_term]
		,[term_months]
		,[term_amortization]
		,[effective_amortization]
		,[deal_purpose]
		,[subPurpose]
		,[deal_type]
		,[total_payment]
		,[numBorrowers]
		,[finders_fee]
		,[underwriter_lastname]
		,[underwriter_firstname]
		,[underwriterAssocLastname]
		,[underwriterAssocFirstname]
		,[underwriter]
		,[underwriterAssoc]
		,[approver_lastname]
		,[approver_firstname]
		,[approver]
		,[mortgage_officer_lastname]
		,[mortgage_officer_firstname]
		,[mortgage_officer]
		,[funder]
		,[broker_company]
		,[broker_id]
		,[broker_name]
		,[broker_fsa]
		,[broker_province]
		,[broker_province_long]
		,[brokerEmail]
		,[subbroker_id]
		,[subbroker_name]
		,[subbroker_fsa]
		,[subbroker_province]
		,[subbroker_province_long]
		,[subBrokerEmail]
		,[sourceapp_id]
		,[bdm_region]
		,[bdm_name]
		,[property_city]
		,[property_province]
		,[property_province_abbr]
		,[property_fsa]
		,[dwelling_style]
		,[dwelling_type]
		,[propertyType]
		,[occupancy]
		,[newConstruction]
		,[property_usage]
		,[purchase_price]
		,[lending_value]
		,[appraisal_value]
		,[primary_property]
		,[propertyLocation]
		,[niq]
		,[mi_insurance]
		,[mi_indicator]
		,[mi_insurer]
		,[mi_existing_policy_number]
		,[mi_certificate_number]
		,[mi_status]
		,[mi_type]
		,[Pending_Flag]
		,[Pending_Status]
		,[mi_premium]
		,[borrower_key]
		,[borrower_beacon]
		,[bureauIdentifier]
		,[borrower_surname]
		,[HigherCreditRisk]
		,[HigherCreditRiskReason]
		,[CreditSecurityRisk]
		,[CreditSecurityRiskReason]
		,[borrower_dob]
		,[borrower_income]
		,[total_income]
		,[borrower_income_status]
		,[borrowerEmail]
		,[citizenship]
		,[BrokerStatus]
		,[Liability]
		,[Credit_Bureau_Date]
		,[borrower_bankruptcy]
		,[borrower_timesBankrupt]
		,[max_credit]
		,[max_w_credt]
		,[Non_Conforming]
		,[Non_Conforming_reason]
		,[Non_Compliant]
		,[Non_Compliant_reason]
		,[denied_reason]
		,[legalLine1]
		,[iad_date]
		,[iad_amount]
		,[cmhc_premium]
		,[lender_fee]
		,[totalAssets]
		,[totalAssetDate]
		,[buydown_amount]
		,[origination_fee]
		,[waterType]
		,[HeatType]
		,[SewageType]
		,[StructureAge]
		,[LivingSpace]
		,[LivingSpaceUnitOfMeasure]
		,[MLSListingFlag]
		,[TenureType]
		,[ExceptionReason]
		,[cashback_amount]
		,[record_datetime]
		,[firstpymt_date]
		,[first_time_home_buyer]
		,[new_construction]
		,[existing_client]
		,[special_feature]
		,[number_of_units]
		,[res_status]
		,[first_payment_date]
		,[sourcePath]
		,[occupation]
		,[industrySector]
		,[jobTitle]
		,[customJobTitle]
		,[incomeType]
		,[legacy_municipal_risk_score]
		,[underwritingRiskValue]  

		,[totalQulifyincome]
		,[totalQulifyRentalincome] 
		,[LTITotalIncome]
	    ,[LTITotalLoanAmounts]
	    ,[LoantoIncome]
		  -- DOBRIEN: Add fields
		,[applicationOpened]           -- Amritpal Raikhy : Fields
	    ,[brokerConditionsSatisfied]   -- Amritpal Raikhy : Fields
		,[contactBroker]               -- Amritpal Raikhy : Fields
		,[security_postal_code]
		,[application_fee]
		,[condo_flag]
		,[borrower_beacon_2]
		,[borrower_beacon_3]
		,[down_payment_description]
			-- Edson Landa: Add Fundmore fields 2026-01-30
		,[app_stage_LMS]
		,[app_stage_FM]
		,[sourcesystem]
		,[rate_discretion]
		,[mortgageclassification]
		,[SourceFlag]
		,[denial_type]
		,[exception_type]
		,[underwritindate]
		,[documentreviewdate]
		,[qcreviewdate]
		,[lawyerinstructeddate]
		)
SELECT [line_Of_Business_Id]
		,[Lob_Name]
		,[deal_id_fx]
        ,[municipal_risk_score]
	    ,[tier] 
	    ,[risk_value] 
		,[service_number]
		/*,CASE WHEN sourcePath LIKE 'lmsDealOut' AND app_status like 'Collapsed' then 'Cancelled' 
			  WHEN sourcePath LIKE 'lmsDealOut' AND app_stage  like 'Closing Instructed/Cond. Out' OR app_stage like 'Closing Instructed/Cond. Satisfied' then 'Lawyer Instructed'
			  WHEN sourcePath LIKE 'lmsDealOut' AND app_stage  like 'Commit Offered' OR app_stage like 'Conditions Out' then 'Document Review'
			  WHEN sourcePath LIKE 'lmsDealOut' AND app_stage  like 'Conditions Satisfied' then 'QC Review'
			  WHEN sourcePath LIKE 'lmsDealOut' AND app_status like 'Denied' then 'Declined'
			  WHEN sourcePath LIKE 'lmsDealOut' AND app_status like 'Funded' then 'Funded'
			  WHEN sourcePath LIKE 'lmsDealOut' AND app_status like 'Pending' then 'Underwriting' 
			  WHEN sourcePath LIKE 'lmsDealOut' AND app_status like 'Received' then 'Application'
         	ELSE 'app stage mapping no found'
			END AS [app_stage]*/
		,CASE WHEN app_status like 'Collapsed' then 'Cancelled' 
			  WHEN app_stage  like 'Closing Instructed/Cond. Out' OR app_stage like 'Closing Instructed/Cond. Satisfied' then 'Lawyer Instructed'
			  WHEN app_stage  like 'Commit Offered' OR app_stage like 'Conditions Out' then 'Document Review'
			  WHEN app_stage  like 'Conditions Satisfied' then 'QC Review'
			  WHEN app_status like 'Denied' then 'Declined'
			  WHEN app_status like 'Funded' then 'Funded'
			  WHEN app_status like 'Pending' then 'Underwriting' 
			  WHEN app_status like 'Received' then 'Application'
         	ELSE 'app stage mapping no found'
			END AS [app_stage]
		,[app_status]
		,[status_date]
		,[received_date]
		,[denied_date]
		,[committed_date]
		,[original_committed_date]
		,[collapsed_date]
		,[original_collapsed_date]
		,[fund_date]
		,[forecasted_fund_date]
		,[closing_date]
		,[system_fund_date]
		,[maturity_date]
		,[product_desc]
		,[product_type]
		,[financeProgram]
		,[total_loan]
		,[insurer_premium]
		,[fx_ltv]
		,[gds]
		,[tds]
		,[gds3yr]
		,[tds3yr]
		,[approval_gds]
		,[approval_tds]
		,[TaxPayor]
		,[Down_payment]
		,[posted_rate]
		,[fx_rate]
		,[rate_premium]
		,[rate_buydown]
		,[fx_term]
		,[term_months]
		,[term_amortization]
		,[effective_amortization]
		,[deal_purpose]
		,[subPurpose]
		,[deal_type]
		,[total_payment]
		,[numBorrowers]
		,[finders_fee]
		,[underwriter_lastname]
		,[underwriter_firstname]
		,[underwriterAssocLastname]
		,[underwriterAssocFirstname]
		,[underwriter]
		,[underwriterAssoc]
		,[approver_lastname]
		,[approver_firstname]
		,[approver]
		,[mortgage_officer_lastname]
		,[mortgage_officer_firstname]
		,[mortgage_officer]
		,[funder]
		,[broker_company]
		,[broker_id]
		,[broker_name]
		,[broker_fsa]
		,[broker_province]
		,[broker_province_long]
		,[brokerEmail]
		,[subbroker_id]
		,[subbroker_name]
		,[subbroker_fsa]
		,[subbroker_province]
		,[subbroker_province_long]
		,[subBrokerEmail]
		,[sourceapp_id]
		,[bdm_region]
		,[bdm_name]
		,[property_city]
		,[property_province]
		,[property_province_abbr]
		,[property_fsa]
		,[dwelling_style]
		,[dwelling_type]
		,[propertyType]
		,[occupancy]
		,[newConstruction]
		,[property_usage]
		,[purchase_price]
		,[lending_value]
		,[appraisal_value]
		,[primary_property]
		,[propertyLocation]
		,[niq]
		,[mi_insurance]
		,[mi_indicator]
		,[mi_insurer]
		,[mi_existing_policy_number]
		,[mi_certificate_number]
		,[mi_status]
		,[mi_type]
		,[Pending_Flag]
		,[Pending_Status]
		,[mi_premium]
		,[borrower_key]
		,[borrower_beacon]
		,[bureauIdentifier]
		,[borrower_surname]
		,[HigherCreditRisk]
		,[HigherCreditRiskReason]
		,[CreditSecurityRisk]
		,[CreditSecurityRiskReason]
		,[borrower_dob]
		,[borrower_income]
		,[total_income]
		,[borrower_income_status]
		,[borrowerEmail]
		,[citizenship]
		,[BrokerStatus]
		,[Liability]
		,[Credit_Bureau_Date]
		,[borrower_bankruptcy]
		,[borrower_timesBankrupt]
		,[max_credit]
		,[max_w_credt]
		,[Non_Conforming]
		,[Non_Conforming_reason]
		,[Non_Compliant]
		,[Non_Compliant_reason]
		,[denied_reason]
		,[legalLine1]
		,[iad_date]
		,[iad_amount]
		,[cmhc_premium]
		,[lender_fee]
		,[totalAssets]
		,[totalAssetDate]
		,[buydown_amount]
		,[origination_fee]
		,[waterType]
		,[HeatType]
		,[SewageType]
		,[StructureAge]
		,[LivingSpace]
		,[LivingSpaceUnitOfMeasure]
		,[MLSListingFlag]
		,[TenureType]
		,[ExceptionReason]
		,[cashback_amount]
		,[record_datetime]
		,[firstpymt_date]
		,[first_time_home_buyer]
		,[new_construction]
		,[existing_client]
		,[special_feature]
		,[number_of_units]
		,[res_status]
		,[first_payment_date]
		,[sourcePath]
		,[occupation]
		,[industrySector]
		,[jobTitle]
		,[customJobTitle]
		,[incomeType]
		,[legacy_municipal_risk_score]
		,[underwritingRiskValue] 
		,[totalQulifyincome]
		,[totalQulifyRentalincome] 
		,[LTITotalIncome]
		,[LTITotalLoanAmounts]
	    ,[LoantoIncome]
		  		  -- DOBRIEN: Add fields
		,[applicationOpened]              -- Amritpal Raikhy : Fields
	    ,[brokerConditionsSatisfied]      -- Amritpal Raikhy : Fields
		,[contactBroker]                  -- Amritpal Raikhy : Fields
		,[security_postal_code]
		,[application_fee]
		,[condo_flag]
		,[borrower_beacon_2]
		,[borrower_beacon_3]
		,[down_payment_description]
		  		-- Edson Landa: Add Fundmore fields 2026-01-30
		,CASE WHEN sourcePath LIKE 'lmsDealOut' THEN [app_stage] ELSE NULL END AS 'app_stage_LMS'
		,NULL AS 'app_stage_FM'
		,NULL AS 'sourcesystem'
    	,NULL AS 'rate_discretion'
    	,NULL AS 'mortgageclassification'
		,'Legacy' AS 'SourceFlag'
		,NULL AS 'denial_type'
		,NULL AS 'exception_type'
		,NULL AS 'underwritindate'
		,NULL AS 'documentreviewdate'
		,NULL AS 'qcreviewdate'
		,NULL AS 'lawyerinstructeddate'
	 FROM #APPDATATEMP






	--###########################################
	--Testing records from Fundmore
	--Delete below code after testing
	--###########################################

;WITH CTE_security_master AS (
    SELECT
        scity,
        sprovince,
        zoning,
        ROW_NUMBER() OVER (
            PARTITION BY scity, sprovince
            ORDER BY zoning ASC
        ) AS rn
    FROM [MDM].[dbo].[securityMaster]
    WHERE iscurrent = 1
),
CTE_municipal_zoning AS (
    SELECT
        municipality,
        province,
        zoning,
        ROW_NUMBER() OVER (
            PARTITION BY municipality, province
            ORDER BY recordDateTime DESC
        ) AS rn
    FROM mdm.dbo.municipalZoning
)


INSERT INTO [dbo].[appData]
       ( [line_Of_Business_Id]
		,[Lob_Name]
		,[deal_id_fx]
        ,[municipal_risk_score]
	    ,[tier] 
	    ,[risk_value] 
		,[service_number]
		,[app_stage]
		,[app_status]
		,[status_date]
		,[received_date]
		,[denied_date]
		,[committed_date]
		,[original_committed_date]
		,[collapsed_date]
		,[original_collapsed_date]
		,[fund_date]
		,[forecasted_fund_date]
		,[closing_date]
		,[system_fund_date]
		,[maturity_date]
		,[product_desc]
		,[product_type]
		,[financeProgram]
		,[total_loan]
		,[insurer_premium]
		,[fx_ltv]
		,[gds]
		,[tds]
		,[gds3yr]
		,[tds3yr]
		,[approval_gds]
		,[approval_tds]
		,[TaxPayor]
		,[Down_payment]
		,[posted_rate]
		,[fx_rate]
		,[rate_premium]
		,[rate_buydown]
		,[fx_term]
		,[term_months]
		,[term_amortization]
		,[effective_amortization]
		,[deal_purpose]
		,[subPurpose]
		,[deal_type]
		,[total_payment]
		,[numBorrowers]
		,[finders_fee]
		,[underwriter_lastname]
		,[underwriter_firstname]
		,[underwriterAssocLastname]
		,[underwriterAssocFirstname]
		,[underwriter]
		,[underwriterAssoc]
		,[approver_lastname]
		,[approver_firstname]
		,[approver]
		,[mortgage_officer_lastname]
		,[mortgage_officer_firstname]
		,[mortgage_officer]
		,[funder]
		,[broker_company]
		,[broker_id]
		,[broker_name]
		,[broker_fsa]
		,[broker_province]
		,[broker_province_long]
		,[brokerEmail]
		,[subbroker_id]
		,[subbroker_name]
		,[subbroker_fsa]
		,[subbroker_province]
		,[subbroker_province_long]
		,[subBrokerEmail]
		,[sourceapp_id]
		,[bdm_region]
		,[bdm_name]
		,[property_city]
		,[property_province]
		,[property_province_abbr]
		,[property_fsa]
		,[dwelling_style]
		,[dwelling_type]
		,[propertyType]
		,[occupancy]
		,[newConstruction]
		,[property_usage]
		,[purchase_price]
		,[lending_value]
		,[appraisal_value]
		,[primary_property]
		,[propertyLocation]
		,[niq]
		,[mi_insurance]
		,[mi_indicator]
		,[mi_insurer]
		,[mi_existing_policy_number]
		,[mi_certificate_number]
		,[mi_status]
		,[mi_type]
		,[Pending_Flag]
		,[Pending_Status]
		,[mi_premium]
		,[borrower_key]
		,[borrower_beacon]
		,[bureauIdentifier]
		,[borrower_surname]
		,[HigherCreditRisk]
		,[HigherCreditRiskReason]
		,[CreditSecurityRisk]
		,[CreditSecurityRiskReason]
		,[borrower_dob]
		,[borrower_income]
		,[total_income]
		,[borrower_income_status]
		,[borrowerEmail]
		,[citizenship]
		,[BrokerStatus]
		,[Liability]
		,[Credit_Bureau_Date]
		,[borrower_bankruptcy]
		,[borrower_timesBankrupt]
		,[max_credit]
		,[max_w_credt]
		,[Non_Conforming]
		,[Non_Conforming_reason]
		,[Non_Compliant]
		,[Non_Compliant_reason]
		,[denied_reason]
		,[legalLine1]
		,[iad_date]
		,[iad_amount]
		,[cmhc_premium]
		,[lender_fee]
		,[totalAssets]
		,[totalAssetDate]
		,[buydown_amount]
		,[origination_fee]
		,[waterType]
		,[HeatType]
		,[SewageType]
		,[StructureAge]
		,[LivingSpace]
		,[LivingSpaceUnitOfMeasure]
		,[MLSListingFlag]
		,[TenureType]
		,[ExceptionReason]
		,[cashback_amount]
		,[record_datetime]
		,[firstpymt_date]
		,[first_time_home_buyer]
		,[new_construction]
		,[existing_client]
		,[special_feature]
		,[number_of_units]
		,[res_status]
		,[first_payment_date]
		,[sourcePath]
		,[occupation]
		,[industrySector]
		,[jobTitle]
		,[customJobTitle]
		,[incomeType]
		,[legacy_municipal_risk_score]
		,[underwritingRiskValue]  

		,[totalQulifyincome]
		,[totalQulifyRentalincome] 
		,[LTITotalIncome]
	    ,[LTITotalLoanAmounts]
	    ,[LoantoIncome]
		,[applicationOpened]
	    ,[brokerConditionsSatisfied]
		,[contactBroker]
		,[security_postal_code]
		,[application_fee]
		,[condo_flag]
		,[borrower_beacon_2]
		,[borrower_beacon_3]
		,[down_payment_description]
		,[app_stage_LMS]
		,[app_stage_FM]
		,[sourcesystem]
		,[rate_discretion]
		,[mortgageclassification]
		,[SourceFlag]
		,[denial_type]
		,[exception_type]
		,[underwritindate]
		,[documentreviewdate]
		,[qcreviewdate]
		,[lawyerinstructeddate]
	)
SELECT [line_Of_Business_Id]
		,[Lob_Name]
		,[deal_id_fx]
        ,CASE WHEN sm.zoning IS NOT NULL THEN sm.zoning
        	WHEN mz.zoning IS NOT NULL THEN mz.zoning
        	ELSE 'Z' END AS [municipal_risk_score]
	    ,[tier] 
	    ,[risk_value] 
		,[service_number]
		,[app_stage]
		,[app_status]
		,[status_date]
		,[received_date]
		,[denied_date]
		,[committed_date]
		,[original_committed_date]
		,[collapsed_date]
		,[original_collapsed_date]
		,[fund_date]
		,[forecasted_fund_date]
		,[closing_date]
		,[system_fund_date]
		,[maturity_date]
		,[product_desc]
		,[product_type]
		,[financeProgram]
		,[total_loan]
		,[insurer_premium]
		,[fx_ltv]
		,[gds]
		,[tds]
		,[gds3yr]
		,[tds3yr]
		,[approval_gds]
		,[approval_tds]
		,[TaxPayor]
		,[Down_payment]
		,[posted_rate]
		,[fx_rate]
		,[rate_premium]
		,[rate_buydown]
		,[fx_term]
		,[term_months]
		,[term_amortization]
		,[effective_amortization]
		,[deal_purpose]
		,[subPurpose]
		,[deal_type]
		,[total_payment]
		,[numBorrowers]
		,[finders_fee]
		,[underwriter_lastname]
		,[underwriter_firstname]
		,[underwriterAssocLastname]
		,[underwriterAssocFirstname]
		,[underwriter]
		,[underwriterAssoc]
		,[approver_lastname]
		,[approver_firstname]
		,[approver]
		,[mortgage_officer_lastname]
		,[mortgage_officer_firstname]
		,[mortgage_officer]
		,[funder]
		,[broker_company]
		,[broker_id]
		,[broker_name]
		,[broker_fsa]
		,LEFT([broker_province],2)
		,left([broker_province_long],25)
		,[brokerEmail]
		,[subbroker_id]
		,[subbroker_name]
		,[subbroker_fsa]
		,LEFT([subbroker_province],2)
		,left([subbroker_province_long],25)
		,[subBrokerEmail]
		,[sourceapp_id]
		,[bdm_region]
		,[bdm_name]
		,[property_city]
		,[property_province]
		,left([property_province_abbr],2)
		,[property_fsa]
		,[dwelling_style]
		,[dwelling_type]
		,[propertyType]
		,[occupancy]
		,[newConstruction]
		,[property_usage]
		,[purchase_price]
		,[lending_value]
		,[appraisal_value]
		,[primary_property]
		,[propertyLocation]
		,[niq]
		,[mi_insurance]
		,[mi_indicator]
		,[mi_insurer]
		,[mi_existing_policy_number]
		,[mi_certificate_number]
		,[mi_status]
		,[mi_type]
		,[Pending_Flag]
		,[Pending_Status]
		,[mi_premium]
		,[borrower_key]
		,[borrower_beacon]
		,[bureauIdentifier]
		,[borrower_surname]
		,[HigherCreditRisk]
		,[HigherCreditRiskReason]
		,[CreditSecurityRisk]
		,[CreditSecurityRiskReason]
		,[borrower_dob]
		,[borrower_income]
		,[total_income]
		,[borrower_income_status]
		,[borrowerEmail]
		,[citizenship]
		,[BrokerStatus]
		,[Liability]
		,[Credit_Bureau_Date]
		,[borrower_bankruptcy]
		,[borrower_timesBankrupt]
		,[max_credit]
		,[max_w_credt]
		,[Non_Conforming]
		,[Non_Conforming_reason]
		,[Non_Compliant]
		,[Non_Compliant_reason]
		,[denied_reason]
		,[legalLine1]
		,[iad_date]
		,[iad_amount]
		,[cmhc_premium]
		,[lender_fee]
		,[totalAssets]
		,[totalAssetDate]
		,[buydown_amount]
		,[origination_fee]
		,[waterType]
		,[HeatType]
		,[SewageType]
		,[StructureAge]
		,[LivingSpace]
		,[LivingSpaceUnitOfMeasure]
		,[MLSListingFlag]
		,[TenureType]
		,[ExceptionReason]
		,[cashback_amount]
		,[record_datetime]
		,[firstpymt_date]
		,CASE WHEN [first_time_home_buyer] LIKE 'false' THEN 'N'
              WHEN [first_time_home_buyer] LIKE 'true' THEN 'Y'
              ELSE first_time_home_buyer END AS [first_time_home_buyer]
		,[new_construction]
		,[existing_client]
		,[special_feature]
		,[number_of_units]
		,[res_status]
		,[first_payment_date]
		,[sourcePath]
		,[occupation]
		,[industrySector]
		,[jobTitle]
		,[customJobTitle]
		,[incomeType]
		,[legacy_municipal_risk_score]
		,[underwriting_risk_value]
		,[totalQulifyincome]
		,[totalQulifyRentalincome] 
		,[LTITotalIncome]
		,[LTITotalLoanAmounts]
	    ,[LoantoIncome]
		  		  -- DOBRIEN: Add fields
		,[applicationOpened]              -- Amritpal Raikhy : Fields
	    ,[brokerConditionsSatisfied]      -- Amritpal Raikhy : Fields
		,[contactBroker]                  -- Amritpal Raikhy : Fields
		,[security_postal_code]
		,[application_fee]
		,[condo_flag]
		,[borrower_beacon_2]
		,[borrower_beacon_3]
		,[down_payment_description]
		  		-- Edson Landa: Add Fundmore fields 2026-01-30
      	,Null AS 'app_stage_LMS'
      	,[app_stage] AS 'app_stage_FM'
    	,[sourcesystem]
    	,[rate_discretion]
    	,[mortgageclassification]
    	,'Fundmore' AS 'SourceFlag'
		,[denial_type]
		,[exception_type]
		,[underwritindate]
		,[documentreviewdate]
		,[qcreviewdate]
		,[lawyerinstructeddate]
	FROM [BWB-P-SQLSTG-V1].[Fundmore_Extracts].[dbo].[ops_appdata] V
	left join CTE_security_master  sm ON sm.scity = v.property_city AND sm.sprovince = v.property_province_abbr AND sm.rn = 1
	left join CTE_municipal_zoning mz ON mz.municipality = v.property_city AND mz.province = v.property_province_abbr AND mz.rn = 1

	update appData set [underwritingRiskValue] =  [dbo].[fBWB_get_RiskMatrixScore]
										(
											NIQ ,			
											fx_ltv ,			
											borrower_beacon ,				
											approval_gds , 
											approval_tds ,		
											[municipal_risk_score],	
											Occupancy,
											[Non_Compliant], 
											[Non_Conforming],
											[Non_Conforming_reason],
											[fund_date],
											received_date,
											CASE --INC0137925
												WHEN ISNULL(mi_insurer, 'None') = 'None' THEN 0
												ELSE 1
											END	
										    ,committed_date								  
										)
             
	WHERE [underwritingRiskValue] IS NULL AND SourceFlag like 'Fundmore'

	--##########################################


SET ANSI_NULLS OFF
SET QUOTED_IDENTIFIER OFF

END

