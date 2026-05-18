 

/*=============================================================================================================
Author:			sdrose
Create date:	2016-11-07
Description:	[sp_ddw_t_dim_application_load]
				loads the t_dim_application with date information

				

NOTES:			

Dependencies:	

Source:			[ODWH].[dbo].[V_odwApplication]
		

Output:			[DDWH].[dbo].[t_dim_application]

Version:		1.0
Parameters :	N/A
usage
--truncate table [DDWH].[dbo].[t_dim_application]
exec [DDWH].[dbo].[sp_ddw_t_dim_application_load] 


--select * from [DDWH].[dbo].[t_dim_application] 

-------------------------------------------------------------------------------------------------------------
changelog:
2016-11-07:		sdrose		initial version
2016-12-06:		sdrose		addition of business logic
2016-12-19:		sdrose		add FSA and riskValue from lookup based on security postcode
2016-12-21:		sdrose		add [miInsurance] column
2016-12-19:		sdrose		add [qualifyingBorrowerTotalIncome] 
2017-01-04:		sdrose		add lendingValue (missed)

2017-06-24:		aneitz	    add new columns pendingflag,pendingstatus
2018-07-13		dmacrohon	casted a column to big int because of overflow issue
2018-11-09		dmacrohon	added approval gds and tds columns, which is applicable only for funded deals
2018-12-10		dmacrohon	added isnull catch for comparison of nulls for gds and tds, for a more 
							accurate comparison (null is casted as 0.00)
2018-12-13		dmacrohon	added approval gds and tds values for committed deals
2019-01-24		ggodoroja	new set of rules for approval gds and tds values (see end of the script)
							disbale old Non-Compliant and Non-Conforming rules initaslly implemented in this procedure
2019-02-11      ggodoroja   add the NEW Non-Compliant and Non-Conforming rules from sp_ddw_materialize_v_app_data to this procedure  
							update the Non_Compliant rule: add rule #15 (see end of the script)
2019-03-06		AThompson	INC0071232 Changed approval GDS/TDS logic to prevent comparisons to NULL value. Treating the NULL value as a 0
							since that was what was assumed when this change was made.

							Logic for approval GDS/TDS missed a case in the requirements. Modified the logic to catch that case.
2019-04-02		AThompson	TASK0052296 Updated compliance flag to reflect manual overrides done in MDS by underwriting.
2019-10-30		SAntymis	TASK0062482 - Updating Non-Conforming and Non-Compliant rules
2019-12-04		SAntymis	TASK0064193 - Non-Conforming rules were not being calculated properly and time buckets needed to be changed
2020-01-24		BLam		INC0089545 - Updating logic on how the Credit score gets updated. In one instance, they change the primary borrower to be someone else,
							but was still reporting the previous primary borrower's score. By using hte personApplicationAssoc "ISCURRENT" field, we can determine who is
							the current primary borrower and update the borrower's credit score using that.
2020-01-24		CSonmor		INC0088901 - Update non-compliance rules to exclude any mortgages prior to June 1, 2013
2020-02-28		BLam		INC0091512 - Fix recieved date so that it takes the first recieved date
2020-12-14		RTaylor		Bug fix 'FX Borrower' to 'FLX Borrower' - Peter Tran email approval

2021-03-31      TOM LI		add a new rule for  Non - Compliant -16 Unknown – higher approval required ( more detail please Non - Compliant v6 doc)

2021-04-05		TOM LI       new rules for Non - Conforming ( more detail please Non - Compliant v6 doc)

2021-04-19		TOM LI       change fund date rule to receive date  for new rules for NonConforming/Non-Compliant   

2021-04-21		TOM LI        change credit from 550 to 500 for nonCompliantReason Credit

2021-06-09		TPeschke	Add rule 17 for Non-Compliant: Loan is non-compliant if total loan (funded mortgage amount) is less than $100,000

2021-06-25      TPESCHKE    Edited rule 4 for new non-conforming: Changed from >45 to <=45

2021-07-06		TOM LI      TASK0097762  - New Non-Conforming Rules - Deal Notes in Filogix 
									10YRDOUBLEBANKO -  Double Bankruptcy withing 10 years 
									UNIQUEHOME99 - Unique Property 
									NONTRADINCOME21 - Non Traditional Income
2021-07-08		TOM LI		TASK0097879  Non-Conforming Rules -- per borrower who contributes income  
								Update Non- conforming Rules for credit to be adjusted to look at all borrowers beacons, 
								if any of the borrower credit score is within threshold of 500 - 550 and if they contribute any income to the application (income >=$10) then file should be flagged as non-conforming. 

2021-07-12		TOM LI		TASK0098041   Non-Compliant Rules  -- per borrower who contributes income  

2021-12-22		TOM LI		Updating risk value,  
                                   1. remove from [MDM].[dbo].[riskStatScore], using securityMaster instead
								   2. replace [ODWH].[dbo].[security] S with t_dim_security

2022-02-28		TPeschke	TASK0113332 Adjusted the logic of appStatus to narrow down "Approval Recommend" to "Pending"

2022-10-24		RonBTaylor	NF.committedDate, --  non compliant parameter logic change from received date as per assessment from Luan and approval from Randy

2022-11-30		TOM LI	TASK0133735 Task to modify the non-conforming and Non-Compliant rules to reflect changes on December 5th  forward for GDS/TDS and creditscore                            

2022-12-06		TOM LI TASK0134032  for fixing hard code for FLX Borrower, should remove -LEFT JOIN [dbo].[personApplicationAssoc] as PAA,  useless in join 

2022-02-21		Poonam Phagura INC0159295 to apply the new finance program rule to the non-complaint rules "Credit"

2023-06-14		RBT	RESL Phase 3 LMS changes subPurpose, funder, UnderwritingAssoc, assets

2024-01-02		DOBrien INC0184647 Make sure insurer = 'Sagen' corresponds to GENW code, account for "current" mortgage status from LMS

2024-07-05		TOM LI INC0194534 Fixing caluation of qualifyingBorrowerTotalIncome

2025-01-08		Edson Landa Add two new LMS status into the appstatus field

2025-04-15		TOM LI US162875 Qualifying GDS and TDS Incorrect Source
				    fixing approval_gds & approval_tds

2026-03-01		Edson Landa Adding update fundmore data columns at the bottom of the SP.

==========================================================================================================+====================================*/
CREATE PROCEDURE [dbo].[sp_ddw_t_dim_application_load]
		
AS
BEGIN

	SET NOCOUNT ON;

	truncate table [dbo].[t_dim_application]

	INSERT INTO [dbo].[t_dim_application]
			([applicationRecId]
			,[applicationId]
			,[lineOfBusinessId]
			,[applicationSource]
			,[recordDateTime]
			,[productId]
			,[applicationTypeId]
			,[branch]
			,[totalLoan]
			,[netLoan]
			,[cmhcPremium]
			,[currentStatus]
			,[statusDate]
			,[Pending_Flag]
			,[Pending_Status]
			,[receivedDate]
			,[committedDate]
			,[commitmentIssued]
			,[applicationDate]
			,[sysFundingDate]
			,[GDS]
			,[TDS]
			,[LTV]
			,[GDS3Yr]
			,[TDS3Yr]
			,[taxPayor]
			,[combinedLendingValue]
			,[additionalPrincipal]
			,[downPayment]
			,[postedRate]
			,[discount]
			,[premium]
			,[buyDown]
			,[rate]
			,[rateName]
			,[productDescription]
			,[term]
			,[IAD]
			,[firstPmnt]
			,[maturity]
			,[amortTerm]
			,[effectiveAmort]
			,[paymentOptions]
			,[privilegePayments]
			,[applPurpose]
			,[subPurpose]
			,[applType]
			,[paymentFrequency]
			,[escrow]
			,[PandI]
			,[totalPayment]
			,[secondaryFinancing]
			,[rateLock]
			,[specialFeature]
			,[NumBorrowers]
			,[NumGuarantors]
			,[funder]
			,[uwUserId]
			,[underwriterLastName]
			,[underwriterFirstName]
			,[underwriterAssocLastName]
			,[underwriterAssocFirstName]
			,[approvedByLastName]
			,[approvedByFirstName]
			,[mortgageOfficerLastName]
			,[mortgageOfficerFirstName]
			,[mortgageOfficerLogin]
			,[closingDate]
			,[financeProgram]
			,[lineOfBusiness]
			,[brokerCompany]
			,[brokerId]
			,[agentShortName]
			,[agentName]
			,[agentPhone]
			,[agentFax]
			,[sourceAppId]
			,[agentAddress]
			,[agentCity]
			,[agentProvince]
			,[agentPostal]
			,[agentRegion]
			,[systemType]
			,[lendingValue]
			,[primaryProperty]
			,[serviceNum]
			,[denialReason]
			,[sourceTier]
			,[refCompany]
			,[refName]
			,[refAddress]
			,[csDescription]
			,[mccMarketType]
			,[IPS_DIPS]
			,[miAgent]
			,[funderName]
			,[miIndicator]
			,[miStatus]
			,[miExistingPolicy]
			,[miType]
			,[miInsurance]
			,[miInsurer]
			,[miPayor]
			,[pre_QualCertificate]
			,[miPremium]
			,[miCertificate]
			,[miUpfront]
			,[miRUIntervention]
			,[commissionCode]
			,[cashBackAmount]
			,[brokerFee]
			,[lenderFee]
			,[totalAssets]
            ,[totalAssetDate]
			,[buyDownAmount]
			,[iadAmount]
			,[originationFee]
			,[HeatType]
			,[SewageType]
			,[StructureAge]
			,[LivingSpace]
			,[LivingSpaceUnitOfMeasure]
			,[MLSListingFlag]
			,[TenureType]
			,[ExceptionReason]

			 ,[LTITotalIncome]
			 ,[LTITotalLoanAmounts]
			 ,[LoantoIncome]

			,[insOprId]
			,[insDateTime]
			,[sourcePath]
			,[startDate]
			,[endDate]
			,[isCurrent]
			,[startDay]
			,[endDay])
	SELECT	[applicationRecId]
			,[applicationId]
			,[lineOfBusinessId]
			,[applicationSource]
			,[recordDateTime]
			,[productId]
			,[applicationTypeId]
			,[branch]
			,[totalLoan]
			,[netLoan]
			,[cmhcPremium]
			,[currentStatus]
			,[statusDate]
			,[Pending_Flag]
			,[Pending_Status]
			,[applicationDate] as [receivedDate]
			,[commitmentissued] as [committedDate]
			,[commitmentIssued]
			,[applicationDate]
			,[fundingDate] as [sysFundingDate]
			,[GDS]
			,[TDS]
			,[LTV]
			,[GDS3Yr]
			,[TDS3Yr]
			,[taxPayor]
			,[combinedLendingValue]
			,[additionalPrincipal]
			,[downPayment]
			,[postedRate]
			,[discount]
			,[premium]
			,[buyDown]
			,[rate]
			,[rateName]
			,[productDescription]
			,[term]
			,[IAD]
			,[firstPmnt]
			,[maturity]
			,[amortTerm]
			,[effectiveAmort]
			,[paymentOptions]
			,[privilegePayments]
			,[applPurpose]
			,[subPurpose]
			,[applType]
			,[paymentFrequency]
			,[escrow]
			,[PandI]
			,[totalPayment]
			,[secondaryFinancing]
			,[rateLock]
			,[specialFeature]
			,[NumBorrowers]
			,[NumGuarantors]
			,[funder]
			,[uwUserId]
			,[underwriterLastName]
			,[underwriterFirstName]
			,[underwriterAssocLastName]
			,[underwriterAssocFirstName]
			,[approvedByLastName]
			,[approvedByFirstName]
			,[mortgageOfficerLastName]
			,[mortgageOfficerFirstName]
			,[mortgageOfficerLogin]
			,[closingDate]
			,[financeProgram]
			,[lineOfBusiness]
			,[brokerCompany]
			,[brokerId]
			,[agentShortName]
			,[agentName]
			,[agentPhone]
			,[agentFax]
			,[sourceAppId]
			,[agentAddress]
			,[agentCity]
			,[agentProvince]
			,[agentPostal]
			,[agentRegion]
			,[systemType]
			,[lendingValue]
			,[primaryProperty]
			,[serviceNum]
			,[denialReason]
			,[sourceTier]
			,[refCompany]
			,[refName]
			,[refAddress]
			,[csDescription]
			,[mccMarketType]
			,[IPS_DIPS]
			,[miAgent]
			,[funderName]
			,[miIndicator]
			,[miStatus]
			,[miExistingPolicy]
			,[miType]
			,[miInsurer] as [miInsurance]
			,[miInsurer]
			,[miPayor]
			,[pre_QualCertificate]
			,[miPremium]
			,[miCertificate]
			,[miUpfront]
			,[miRUIntervention]
			,[commissionCode]
			,[cashBackAmount]
			,[brokerFee]
			,[lenderFee]
			,[totalAssets]
            ,[totalAssetDate]
			,[buyDownAmount]
			,[iadAmount]
			,[originationFee]
			,[HeatType]
			,[SewageType]
			,[StructureAge]
			,[LivingSpace]
			,[LivingSpaceUnitOfMeasure]
			,[MLSListingFlag]
			,[TenureType]
			,[ExceptionReason]

			 ,[LTITotalIncome]
			 ,[LTITotalLoanAmounts]
             ,[LoantoIncome]

			,[insOprId]
			,[insDateTime]
			,[sourcePath]
			,[startDate]
			,[endDate]
			,[isCurrent]
			,[startDay]
			,[endDay] 
			FROM [ODWH].[dbo].[V_odwApplication]





			--------------------------
			-- APPLY BUSINESS LOGIC --				
			--------------------------

			-- appStatus
			update L
			set L.[appStatus] = CASE [currentStatus]
				WHEN 'Collapsed' THEN 'Collapsed'
				WHEN 'Commit Offered' THEN 'Committed'
				WHEN 'Closing Instructed/Cond. Out' THEN 'Committed'
				WHEN 'Conditions Out' THEN 'Committed'
				WHEN 'Conditions Satisfied' THEN 'Committed'
				WHEN 'Closing Instructed/Cond. Satisfied' THEN 'Committed'
				WHEN 'Incomplete'	 THEN 'Denied'
				WHEN 'Denied' THEN 'Denied'
				WHEN 'Funded' THEN 'Funded'
				WHEN 'Post Dated Funding' THEN 'Funded'
				WHEN 'Approve with changes' THEN 'Pending'
				WHEN 'Approval Recommended' THEN 'Pending'
				WHEN 'REvised Approval Requested' THEN 'Pending'
				WHEN 'Higher Approval Requested' THEN 'Pending'
				WHEN 'In Underwriting' THEN 'Pending'
				WHEN 'Received' THEN 'Received'
				WHEN 'Application - Accepted' THEN 'Received' --2025-01-08 Added to map the 2 missing LMs status
				WHEN 'Commitment - Recommend Approve' THEN 'Received' --2025-01-08 Added to map the 2 missing LMs status
				ELSE NULL END
			from [dbo].[t_dim_application] L



			-- Pivot historical status data values onto record

			--set date application first received a Received status
			update L
			set L.[receivedDate] = R.[statusDate]
			from [dbo].[t_dim_application] L
			join
			(
				select [applicationId], min([statusDate]) as [statusDate]	--MIN received status date for deal
				from [dbo].[t_dim_application] 
				where [currentStatus] = 'Received'
				group by [applicationId]
				
			) R
			on L.[applicationId] = R.[applicationId]

			--set date application first received a Denied status
			update L
			set L.[deniedDate] = R.[statusDate]
			from [dbo].[t_dim_application] L
			join
			(
				select [applicationId], min([statusDate]) as [statusDate]	--MIN denied status date for deal
				from [dbo].[t_dim_application] 
				where [currentStatus] = 'denied'
				group by [applicationId]
				
			) R
			on L.[applicationId] = R.[applicationId]


			--set date application first received a Collapsed status
			update L
			set L.[collapsedDate] = R.[statusDate]
			from [dbo].[t_dim_application] L
			join
			(
				select [applicationId], min([statusDate]) as [statusDate]	--MIN collapsed status date for deal
				from [dbo].[t_dim_application] 
				where [currentStatus] = 'collapsed'
				group by [applicationId]
				
			) R
			on L.[applicationId] = R.[applicationId]


			--set date application first received a Funded status
			update L
			set L.[fundDate] = R.[statusDate]
			from [dbo].[t_dim_application] L
			join
			(
				select [applicationId], min([statusDate]) as [statusDate]	--MIN Funded status date for deal
				from [dbo].[t_dim_application] 
				where [currentStatus] = 'funded'
				group by [applicationId]
				
			) R
			on L.[applicationId] = R.[applicationId]


			--update MIInsurer
			update L
			set L.[miinsurer] = case when isnull([mistatus],'') NOT IN ('approved', 'Current') then 'none' --DOBrien 2024-01-02: Approved -> Filogix, Current -> LMS360
									 when [miinsurer] IN ('Genworth', 'Sagen') then 'GENW'		 --DOBrien 2024-01-02: Include Sagen in this clause
									 when [miinsurer] = 'Canada Guaranty' then 'AIG'
									 else [miinsurer]
								end
			from [dbo].[t_dim_application] L


			--clean Denial reason
			update L
			set L.[denialReason] = CASE isnull([denialReason],'') WHEN '' THEN 'Unknown' ELSE [denialReason] END	
			from [dbo].[t_dim_application] L
			

			--update NIQ flag from Income data
			update L
			set L.[NIQ] = 1					--set NIQ flag to 1 where income source is NIQ
			from [dbo].[t_dim_application] L
			where L.[applicationId] in
			(
				SELECT [applicationId] --one or more of income sources is flagged as nonIncomeQualifying
				FROM [ODWH].[dbo].[income]
				where [isCurrent] = 1
				group by [applicationId]
				having sum([NIQ]) > 0
			)

			
			--set primary Borrower's creditscore (from Person) required for additional logic
			--(copying over from person dim)
			update A
			set A.[creditScore] = A.[cscore]
			from
			(	select A.[applicationRecId]				--join applications to all persons across all time
				,A.[creditScore]
				,P.[personRecId]
				,P.[creditScore] as [cscore]
				,row_number() over (partition by A.[applicationId], A.[recordDateTime] order by abs(cast(datediff(minute,A.[recordDateTime] --handicap person records occuring after the application by 1 day to give preference to existing person records
																				,case when P.[recordDateTime] > A.[recordDateTime] then dateadd(dd, 1, P.[recordDateTime]) else P.[recordDateTime] end
																				) as bigint)*60)) as [rnk]
				from [dbo].[t_dim_application] A
				join [dbo].[personApplicationAssoc] AX
				on A.[applicationId] = AX.[applicationId]  --sk for lob and deal
				join [ODWH].[dbo].[Person] P
				on AX.[personSourceID] = P.[personSourceID]
				where
				AX.[personTypeGroup] = 'Borrower'	--borrowers only
				AND ax.iscurrent = 1 --INC0089545 Make sure it is the most current primary borrower for the application. OR else you may get 2 or more primary borrower
			) A
			where A.[rnk] = 1	--only update closest matches to person dates
								--unfortunately can't use effective dates as person may be created after application


			--========================================================================================================================================
			-- Jan 24, 2019: ggodoroja
			-- disbale the nonConforming & nonCompliant data processing as it is old and obsolete
			-- =======================================================================================================================================

			--update nonConforming application flag
			--update L
			--set L.[nonConforming] = 'Y'
			--,L.[nonConformingReason] = case when (NIQ = 1 AND [closingDate] > '2016-06-01') then 'NIQ'
			--								when ([creditScore] <= 550 AND [closingDate] > '2016-06-01') then 'CREDIT'
			--								when ([GDS] >= 45.00 AND [closingDate] > '2016-06-01') then 'GDS'
			--								when ([TDS] >= 50.00 AND [closingDate] > '2016-06-01') then 'TDS'
			--								else null end
			--from [dbo].[t_dim_application] L
			--where
			--(NIQ = 1 AND [closingDate] > '2016-06-01')
			--or ([creditScore] <= 550 AND [closingDate] > '2016-06-01')
			--or ([GDS] >= 45.00 AND [closingDate] > '2016-06-01')
			--or ([TDS] >= 50.00 AND [closingDate] > '2016-06-01')




			----update nonCompliant application flag
			--update L
			--set L.[nonCompliant] = 'Y'
			--,L.[nonCompliantReason] = case  when ([NIQ] = 1 AND [LTV] > 65.00 AND [closingDate] > '2013-06-01') then 'NIQ and LTV'
			--								when ([creditScore] < 500 AND [closingDate] > '2013-06-01') then 'Credit Below 500'
			--								when ([GDS] > 50.00 AND [closingDate] > '2013-06-01') then 'GDS greater than 50.00'
			--								when ([TDS] > 60.00 AND [closingDate] > '2013-06-01') then 'TDS greater than 60.00'
			--								when ([NIQ] = 1 AND [creditScore] <= 550 AND [closingDate] > '2013-06-01') then 'NIQ and Credit less than 550'
			--								when ([NIQ] = 1 AND [GDS] >= 45.00 AND [closingDate] > '2013-06-01') then 'NIQ and GDS greater than 45.00'
			--								when ([NIQ] = 1 AND [TDS] >= 50.00 AND [closingDate] > '2013-06-01') then 'NIQ and TDS greater than 50.00'
			--								when ([effectiveAmort] > 30 AND [closingDate] > '2013-06-01') then 'Amortization greater than 30 years'
			--								else null end
			--from [dbo].[t_dim_application] L
			--where
			--([NIQ] = 1 AND [LTV] > 65.00 AND [closingDate] > '2013-06-01')
			--or ([creditScore] < 500 AND [closingDate] > '2013-06-01')
			--or ([GDS] > 50.00 AND [closingDate] > '2013-06-01')
			--or ([TDS] > 60.00 AND [closingDate] > '2013-06-01')
			--or ([NIQ] = 1 AND [creditScore] <= 550 AND [closingDate] > '2013-06-01')
			--or ([NIQ] = 1 AND [GDS] >= 45.00 AND [closingDate] > '2013-06-01')
			--or ([NIQ] = 1 AND [TDS] >= 50.00 AND [closingDate] > '2013-06-01')
			--or ([effectiveAmort] > 30 AND [closingDate] > '2013-06-01')
			--=========================================================================================================================
			-- end disbale the nonConforming & nonCompliant data processing
			-- ========================================================================================================================


			--update FSA inorder to determine fsaRiskValue
			update A
			set A.[FSA] = LEFT(REPLACE(REPLACE(LTRIM(A.[sPost]	),' ', ''), 'O', '0'),3) --take first 3 chars of postcode to get FSA
			from
			(	
				select A.[applicationRecId]				--join applications to all related securities across all time
				,A.[recordDateTime]
				,A.[FSA]
				,A.[riskValue]
				,S.[securityId]
				,S.[securityRecId]
				,S.[sPost]												--RANK date Distance of all securities relative to application date (to find the closest)
				,row_number() over (partition by A.[applicationId], A.[recordDateTime] order by abs(datediff(ss, A.[recordDateTime]	--handicap security records occuring after the application by 1 day to give preference to pre existing securities
																			,case when S.[recordDateTime] > A.[recordDateTime] then dateadd(dd,1,S.[recordDateTime]) else S.[recordDateTime] end
																				))) as [rnk]
				from [dbo].[t_dim_application] A
				join [dbo].[applicationSecurityAssoc] AX
				on A.[applicationId] = AX.[applicationId]  --sk for lob and deal
				join  t_dim_security S ---[ODWH].[dbo].[security] S
				on AX.[securityID] = S.[securityID] and AX.lineOfBusinessId = s.lineOfBusinessId
				where
				AX.[applicationType] = 'Mortgage'	
			) A
			where A.[rnk] = 1	--only update closest matches to security dates
								--unfortunately can't use effective dates as security may be created after application	

-- ==========================================================================================
--  update Risk Value municipalZoning    
-- ==========================================================================================
			----update Risk Value
			----get time variant risk metrics
			--;with cte_FSARisk
			--as
			--(
			--	SELECT
			--	F.[FSA_NAME] 
			--	,S.[Score_Key]
			--	,S.[startDate]
			--	,S.[endDate]
			--	,S.[isCurrent]
			--	,S.[Risk_Key]
			--	,ISNULL(R.[Risk_value], 'Z') AS [RISK_VALUE]
			--	FROM [MDM].[dbo].[riskStatFSA] F
			--	LEFT JOIN [MDM].[dbo].[riskStatScore] S
			--	ON S.[fsa_key] = F.[fsa_key]
			--	LEFT JOIN [MDM].[dbo].[riskStatRisk] R
			--	ON R.[Risk_Key] = S.[Risk_Key]
			--	UNION --create unknown member
			--	select 'unknown',null,'1900-01-01',dateadd(ss,-1,'2100-01-01'),1,'unknown','Z'
			--)

			--update A
			--set A.[riskValue] = R.[RISK_VALUE]
			--from [dbo].[t_dim_application] A
			--left join cte_FSARisk R
			--on  isnull(A.[FSA],'unknown') = R.[FSA_NAME]
			--WHERE A.[recordDateTime] between R.[startDate] and R.[endDate]	--can rely on effective dates for risk score



	IF object_id('tempdb..#TEMP_securityMaster_TAPP') IS NOT NULL DROP TABLE #TEMP_securityMaster_TAPP 
	SELECT * INTO #TEMP_securityMaster_TAPP from [MDM].[dbo].[securityMaster] WITH(NOLOCK) WHERE iscurrent = 1  
	CREATE INDEX IX_#TEMPMDS_#TEMP_securityMaster_TAPP ON #TEMP_securityMaster_TAPP (fullAddress) 

 
		
		update A
		set A.[riskValue] = sm.Zoning  
		from [dbo].[t_dim_application] A
		join [dbo].[applicationSecurityAssoc] AX
		on A.[applicationId] = AX.[applicationId]  --sk for lob and deal
		join  t_dim_security S ---[ODWH].[dbo].[security] S
		on AX.[securityID] = S.[securityID] and AX.lineOfBusinessId = s.lineOfBusinessId and s.isCurrent = 1
		join #TEMP_securityMaster_TAPP sm on s.fullAddress = sm.fullAddress  and s.isCurrent = 1			
		 
	
	update A
		set A.[riskValue] =  B.zoning 
		from [dbo].[t_dim_application] A
		join [dbo].[applicationSecurityAssoc] AX
		on A.[applicationId] = AX.[applicationId]  --sk for lob and deal
		join  t_dim_security S ---[ODWH].[dbo].[security] S
		on AX.[securityID] = S.[securityID] and AX.lineOfBusinessId = s.lineOfBusinessId and s.isCurrent = 1
	   Join mdm.dbo.municipalZoning B
			ON B.municipality = s.sCity and B.province = s.sProvince and b.iscurrent = 1
	 where a.[riskValue]  is null	 

	 update A
		set A.[riskValue] = 'Z'
		from [dbo].[t_dim_application] A
	   	 where a.[riskValue]  is null	 

	IF object_id('tempdb..#TEMP_securityMaster_TAPP') IS NOT NULL DROP TABLE #TEMP_securityMaster_TAPP 
-- ==========================================================================================
	--determine [qualifyingBorrowerTotalIncome] and add as attribute to the application
	--application is 1 to many with borrowers/coborrowers and all income must be added.
	--the v_app_data logic this is required for uses totalIncome from Borrower, rather than from income tables
	--replicate logic to use only most recent borrower records
	--i.e. this attribute is not time variant   
	---2024-07-05		TOM LI INC0194534 Fixing caluation of qualifyingBorrowerTotalIncome
-- ==========================================================================================
		
			;with cte_qualifyingBorrowerTotalIncome
			as
			(
				select A.[applicationRecId]				--join applications to most recent person records
				-- ,A.[applicationId]
				-- ,A.[lineOfBusinessId]
				--,P.[personRecId]
				--,P.[personSourceId]
				--,P.[personTypeId]
				,sum(P.[incomeAmount]) as [qualifyingBorrowerTotalIncome]

				from [dbo].[t_dim_application] A
				join [dbo].[personApplicationAssoc] AX
				on  -- A.[applicationId] = AX.[applicationId]  --sk for lob and deal
				 a.applicationSource = ax.applicationSource and a.lineOfBusinessId = ax.lineOfBusinessId
				join [ODWH].[dbo].[Person] P
				on
				  --AX.[personSourceID] = P.[personSourceID]
				    ax.personSource = p.personSource and ax.personTypeId = p.personTypeId
					 and ax.lineOfBusinessId = p.lineOfBusinessId
				where
				AX.[personTypeGroup] in ('Borrower','Co-Borrower')	--borrowers only
				and AX.[isCurrent] = 1 --only current associations
				and P.[isCurrent] = 1 --only most recent record for the person
				group by A.[applicationRecId]	
			)
			update L
			set L.[qualifyingBorrowerTotalIncome] = R.qualifyingBorrowerTotalIncome
			from [dbo].[t_dim_application] L
			left join cte_qualifyingBorrowerTotalIncome R
			on L.[applicationRecId] = R.[applicationRecId]



			--==================================================================================
			-- UPDATING approval GDS and TDS
			-- 2019-01-24		ggodoroja
			--==================================================================================
			IF OBJECT_ID('tempdb..#cte_app_data') IS NOT NULL DROP TABLE #cte_app_data

			CREATE TABLE #cte_app_data
			( -- used for approval GDS & TDS updates
				receivedDate DATE,	
				lineOfBusinessId INT,
				applicationSource VARCHAR(50),
				productDescription VARCHAR(255),
				appRateType VARCHAR(15)
			)
			
			CREATE INDEX IDX_CTE_APP_DATA ON #cte_app_data (applicationSource, lineOfBusinessId)

			;WITH
			cte_Received_date as
			( -- first ever recorded date of the application (at origination)
				Select min(app.receivedDate) as ReceivedDate, app.lineOfBusinessId, app.applicationSource  
				FROM [dbo].[t_dim_application] app
				Group by app.lineOfBusinessId, app.applicationSource 
			)
			,
			cte_rate_type as
			( 
				Select rd.ReceivedDate, app1.lineOfBusinessId, app1.applicationSource, app1.productDescription,
				CASE
					WHEN app1.productDescription = '5 Year ARM B' THEN 'Variable'
					WHEN app1.productDescription = '5 Year ARM G' THEN 'Variable'
					WHEN app1.productDescription = '5 Year ARM S' THEN 'Variable'
					WHEN app1.productDescription = 'AMA 3 Year Closed Conv Variable B' THEN 'Variable'
					WHEN app1.productDescription = 'AMA 3 Year Closed Conv Variable G' THEN 'Variable'
					WHEN app1.productDescription = 'AMA 3 Year Closed Variable B' THEN 'Variable' 
					WHEN app1.productDescription = 'AMA 3 Year Closed Variable G' THEN 'Variable'
					WHEN app1.productDescription = 'AMA 5 Year ARM B' THEN 'Variable'
					WHEN app1.productDescription = 'AMA 5 Year ARM G' THEN 'Variable'
					WHEN app1.productDescription = 'CMLS 5 year Variable' THEN 'Variable'
					WHEN app1.productDescription = 'LWC - HELOC, Conventional' THEN 'Variable'
					WHEN app1.productDescription = 'RBC 5 Year ARM B' THEN 'Variable'
					WHEN app1.productDescription = 'RBC 5 Year ARM S' THEN 'Variable'
					WHEN app1.productDescription = 'Variable 3 year closed' THEN 'Variable'
					WHEN app1.productDescription IS NULL THEN 'N/A'
					ELSE 'Fixed'
				END as appRateType  
				FROM [dbo].[t_dim_application] app1
				INNER JOIN cte_Received_date rd ON rd.applicationSource = app1.applicationSource and rd.lineOfBusinessId = app1.lineOfBusinessId
				Where app1.isCurrent = 1 --only most recent record for the person
				Group by rd.ReceivedDate, app1.lineOfBusinessId, app1.applicationSource, app1.productDescription  
			)

			INSERT INTO #cte_app_data SELECT * FROM cte_rate_type

			-- APPROVAL GDS
			update [dbo].[t_dim_application] 
			set [dbo].[t_dim_application].approval_gds =

				CASE 
					-- #case 1 - files before feb 2010 
					WHEN CTEAPP.ReceivedDate < '2010-02-01' THEN isnull(GDS,0.00) 
		 
					-- #case 2 - files between feb 2010 and Oct 16, 2016
					WHEN CTEAPP.ReceivedDate between '2010-02-01' and '2016-10-16' THEN  
						CASE 
							WHEN (term < 5 or CTEAPP.appRateType = 'Variable') THEN-- use the higher of the GDS and GDS3yr
								CASE 
									WHEN GDS > isnull(GDS3Yr,0.00) THEN isnull(GDS,0.00) ELSE isnull(GDS3Yr,0.00)
								END
							ELSE isnull(GDS,0.00)
						END

					-- #case 3 - files greater or equal of Oct 17, 2016 
					WHEN CTEAPP.ReceivedDate >= '2016-10-17' THEN  
						CASE -- use the higher of the GDS and GDS3yr
							WHEN GDS > isnull(GDS3Yr,0.00) THEN isnull(GDS,0.00) ELSE isnull(GDS3Yr,0.00) 
						END	   		   
				END

			from #cte_app_data CTEAPP
			where 
				[dbo].[t_dim_application].applicationSource = CTEAPP.applicationSource and
				[dbo].[t_dim_application].lineOfBusinessId = CTEAPP.lineOfBusinessId and
				[dbo].[t_dim_application].isCurrent = 1



			-- APPROVAL TDS
			update [dbo].[t_dim_application] 
			set [dbo].[t_dim_application].approval_tds =

				CASE 
					-- #case 1 - files before feb 2010 
					WHEN CTEAPP.ReceivedDate < '2010-02-01' THEN isnull(TDS,0.00) 
		 
					-- #case 2 - files between feb 2010 and Oct 16, 2016
					WHEN CTEAPP.ReceivedDate between '2010-02-01' and '2016-10-16' THEN
						CASE
							WHEN (term < 5 or CTEAPP.appRateType = 'Variable') THEN  
								CASE -- use the higher of the TDS and TDS3yr
									WHEN TDS > isnull(TDS3Yr,0.00) THEN isnull(TDS,0.00) ELSE isnull(TDS3Yr,0.00)
								END
							ELSE isnull(TDS,0.00)
						END 

					-- #case 3 - files greater or equal of Oct 17, 2016 
					WHEN CTEAPP.ReceivedDate >= '2016-10-17' THEN  
						CASE -- use the higher of the TDS and TDS3yr
							WHEN TDS > isnull(TDS3Yr,0.00) THEN isnull(TDS,0.00) ELSE isnull(TDS3Yr,0.00) 
						END	   		   
				END

			from #cte_app_data CTEAPP
			where 
				[dbo].[t_dim_application].applicationSource = CTEAPP.applicationSource and
				[dbo].[t_dim_application].lineOfBusinessId = CTEAPP.lineOfBusinessId and
				[dbo].[t_dim_application].isCurrent = 1


			/*==================================================================================
			2025-04-15	 TOM LI US162875 Qualifying GDS and TDS Incorrect Source
				fixing approval_gds & approval_tds 
				Application received After 2016-10-17, please use following:
				Qualifying GDS =  Higher of 3YR GDS or GDS
				Qualifying TDS =  Higher of 3YR TDS or TDS

			==================================================================================*/
			 update [t_dim_application] set approval_gds =NULLIF( CASE WHEN GDS3Yr IS NULL THEN  GDS 
															    WHEN GDS IS NULL THEN  GDS3Yr
																WHEN GDS > GDS3Yr THEN GDS
																ELSE GDS3Yr END, 0)
			 where [receivedDate] >= '2016-10-17'

			 update [t_dim_application] set approval_tds = NULLIF(  CASE WHEN TDS3Yr IS NULL THEN TDS 
															    WHEN TDS IS NULL THEN  TDS3Yr
																WHEN TDS > TDS3Yr THEN TDS
																ELSE TDS3Yr END, 0)
			 where [receivedDate] >= '2016-10-17'


			--==================================================================================
			-- UPDATING Non-Compliant & Non-Conforming
			-- 2019-02-11		ggodoroja
			--==================================================================================

			--\\ Update Non Conforming first
			--\\ some non-compliant rules are is based on non-conforming status

			;WITH cte_app_non_conforming_data as
			(	--SAntymis	TASK0062482
				SELECT A.[creditscore]
					  ,A.approval_gds
					  ,A.approval_tds
					  ,A.receivedDate
					  ,A.closingDate
					  ,A.recordDateTime
					  ,A.NIQ
					  ,A.applicationId
					  ,A.applicationSource
					  ,A.lineOfBusinessId
					  ,A.isCurrent
					  ,SEC.propertyUse
					  ,A.LTV
					  ,A.effectiveAmort
					  ,A.applType
					--,  CASE  WHEN A.currentstatus = 'funded' 
								--THEN	(SELECT CAST(max(statusdate) AS DATE) 
								--		FROM dbo.t_dim_application FUND 
								--		WHERE FUND.applicationSource = A.applicationSource
								--		AND FUND.lineOfBusinessId = A.lineOfBusinessId
								--		AND FUND.currentstatus = 'funded')
								--ELSE 'January 01, 1900' 
								--END	AS fund_Date
					   ,A.committedDate		
				FROM [dbo].[t_dim_application] as A
				--LEFT JOIN [dbo].[personApplicationAssoc] as PAA
				--on A.applicationSource = PAA.applicationSource
				--and PAA.personTypeId = 'FLX Borrower'			 
				Left Join [dbo].[t_dim_security] as SEC
				ON SEC.securitySource = A.ApplicationSource
				and SEC.lineOfBusinessID = A.lineOfBusinessId 
				and SEC.isCurrent = 1 
				WHERE A.isCurrent = 1
			)
	

			--\\ START UPDATING nonConforming in t_dim_application
			UPDATE [dbo].[t_dim_application] 
			SET  [dbo].[t_dim_application].nonConforming = b.nonConforming 
				,[dbo].[t_dim_application].nonConformingReason = b.NonConformingReason		 

			FROM cte_app_non_conforming_data NF
			CROSS APPLY ( select * from [dbo].[fBWB_get_NonConforming] (
			                            NF.applicationId,
										NF.applicationSource,
										NF.lineOfBusinessId,
										NF.recordDateTime,
										NF.isCurrent,
										NF.NIQ ,				 
										NF.receivedDate,
										NF.creditscore,
										NF.approval_gds,
										NF.approval_tds,
										NF.propertyUse,
										NF.committedDate )  ) as b
			WHERE
				[dbo].[t_dim_application].applicationSource = NF.applicationSource AND
				[dbo].[t_dim_application].lineOfBusinessId = NF.lineOfBusinessId AND
				[dbo].[t_dim_application].isCurrent = 1 
				 


			--\\ Update Non-Compliant
			--

			;WITH
			cte_app_non_compliant_data as
			(	--SAntymis	TASK0062482
				SELECT A.[creditscore]
					  ,A.approval_gds
					  ,A.approval_tds
					  ,A.receivedDate
					  ,A.committedDate
					  ,A.closingDate
					  ,A.NIQ
					  ,A.applicationSource
					  ,A.applicationId
					  ,A.lineOfBusinessId
					  ,A.recordDateTime
					  ,SEC.propertyUse
					  ,A.LTV
					  ,A.effectiveAmort
					  ,A.amortTerm
					  ,A.applType
					  ,A.nonConforming
					  ,A.financeprogram	--pphagura --INC0159295
					  ,A.totalLoan						--TPeschke TASK0096085
					  ,  CASE  WHEN A.currentstatus = 'funded' 
									THEN	(SELECT CAST(max(statusdate) AS DATE) 
											FROM dbo.t_dim_application FUND 
											WHERE FUND.applicationSource = A.applicationSource
											AND FUND.lineOfBusinessId = A.lineOfBusinessId
											AND FUND.currentstatus = 'funded')
									ELSE 'January 01, 1900' 
									END	AS fund_Date
					 ,A.nonConformingReason		
				FROM [dbo].[t_dim_application] as A
				--LEFT JOIN [dbo].[personApplicationAssoc] as PAA
				--on A.applicationSource = PAA.applicationSource
				--and PAA.personTypeId = 'FLX Borrower'			
				Left Join [dbo].[t_dim_security] as SEC
				ON SEC.securitySource = A.ApplicationSource
				and SEC.lineOfBusinessID = A.lineOfBusinessId 
				and SEC.isCurrent = 1 
				WHERE A.isCurrent = 1
			)

 
 	 /*=============================================================================================================
	   TOM LI 2021-07-09
	     extract nonCompliant into function  
	   =============================================================================================================*/ 
			--\\ START UPDATING nonCompliant in t_dim_application
			UPDATE [dbo].[t_dim_application] 
			SET  [dbo].[t_dim_application].nonCompliant = b.NonCompliant 
				,[dbo].[t_dim_application].nonCompliantReason = b.NonCompliantReason  
			FROM cte_app_non_compliant_data NF

			CROSS APPLY ( select * from [dbo].[fBWB_get_NonCompliant] (
			                NF.applicationId,
							NF.lineOfBusinessId,
							NF.recordDateTime,
						    NF.NIQ,  
--							NF.receivedDate,
							NF.committedDate, -- logic change from received date as per assessment from Luan and approval from Randy
							NF.closingDate,
							NF.creditscore,
							NF.approval_gds,
							NF.approval_tds,
							NF.ltv,
							NF.applType,
							NF.nonConforming	 ,
							NF.propertyUse , 
							NF.effectiveAmort,
							NF.amortTerm,
							NF.totalLoan,
							NF.committedDate,
							NF.nonConformingReason,
							NF.financeProgram
							) ) as b

			WHERE
				[dbo].[t_dim_application].applicationSource = NF.applicationSource AND
				[dbo].[t_dim_application].lineOfBusinessId = NF.lineOfBusinessId   AND
				[dbo].[t_dim_application].isCurrent = 1
		 
		  

			DROP TABLE #cte_app_data

		   
		   -- Update compliance flag based on view in MDS (Manual override by Underwriting)
			--update App
			--set nonCompliant = App.new_nonCompliant 
			--from ( Select dimApp.applicationSource
			--			  ,dimApp.lineOfBusinessId
			--			  ,dimApp.nonCompliant
			--			  ,mdsComp.nonCompliant as new_nonCompliant 
			--		From [dbo].[t_dim_application] dimApp
			--			 INNER JOIN MDM.dbo.appComplianceAudit mdsComp
			--				ON dimApp.applicationSource = mdsComp.deal_id
			--				and dimApp.lineOfBusinessId = mdsComp.lineOfBusinessId
			--		Where mdsComp.isCurrent = 1) App

			update a
			  set  nonCompliant = m.nonCompliant
			     , nonCompliantReason = m.nonCompliantReason
			from  [dbo].[t_dim_application] a
			INNER JOIN MDM.dbo.appComplianceAudit m
			ON a.applicationSource = m.deal_id
			and a.lineOfBusinessId = m.lineOfBusinessId
			where  m.isCurrent = 1
			and a.isCurrent = 1

--=======================================================================
--Update data with fundomre details from [dbo].[fm_ods_01_appdata_fullhistory] --2026-03-01		Edson Landa
--=======================================================================

UPDATE A
SET
	A.appStatus = B.[app_status],
	A.receivedDate = B.[received_date],
	A.deniedDate = B.[denied_date],
	A.collapsedDate = B.[collapsed_date],
	A.fundDate = B.[fund_date],
	A.creditScore = B.[borrower_beacon],
	A.approval_gds = B.[approval_gds],
	A.approval_tds = B.[approval_tds],
	--A.denialReason = B.[denial_reason], --new column which needs to be added into fm_ods_01_appdata_fullhistory
	A.miInsurer = B.[mi_insurer],
	A.NIQ = B.[niq],
	A.FSA = B.[property_fsa],
	-- A.riskValue = B.[risk_value], --when it exists in fm_ods_01_appdata_fullhistory
	A.nonConforming = B.[non_conforming],
	A.nonConformingReason = B.[non_conforming_reason],
	A.nonCompliant = B.[non_compliant],
	A.nonCompliantReason = B.[non_compliant_reason],
	A.financeProgram = B.[FinanceProgram]
	--A.qualifyingBorrowerTotalIncome = B.[qualifying_borrower_total_income] --ask Tom for the matching field
FROM [dbo].[t_dim_application] A
INNER JOIN  [BWB-P-SQLSTG-V1].[Fundmore_Extracts].[dbo].[fm_ods_01_appdata_fullhistory] B
		ON A.applicationSource = B.[deal_id_fx] AND CAST(a.recordDateTime AS DATE) = CAST(B.[recordatetime] AS DATE)
WHERE A.sourcePath = 'FM_Deal'

END

