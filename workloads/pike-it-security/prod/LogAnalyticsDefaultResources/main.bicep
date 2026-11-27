// workloads/pike-it-security/prod/LogAnalyticsDefaultResources/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'LogAnalyticsDefaultResources' (d6d77122-e24c-4324-872c-ef9856238764), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource DefaultQueryPack 'microsoft.operationalInsights/querypacks@2025-07-01' = {
  location: 'eastus'
  name: 'DefaultQueryPack'
  properties: {}
}

resource DefaultQueryPack_04f4a308_8684_4079_8f4a_9541ef29a7ee 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '04f4a308-8684-4079-8f4a-9541ef29a7ee'
  properties: {
    body: 'let MaxEmailsPerhour = EmailEvents\r\n| where TimeGenerated >= ago(7d)\r\n| where EmailDirection == "Inbound"\r\n| where DeliveryAction == "Delivered"\r\n| summarize EmailsPerHour = count() by bin(TimeGenerated, 1hr), RecipientEmailAddress\r\n| summarize MaxEmailsPerhour = max(EmailsPerHour) by RecipientEmailAddress\r\n| order by RecipientEmailAddress asc\r\n| limit 20000;\r\nEmailEvents\r\n| where TimeGenerated >= ago(1hr)\r\n| where EmailDirection == "Inbound"\r\n| where DeliveryAction == "Delivered"\r\n| summarize EmailsPerhour = count() by RecipientEmailAddress\r\n| join MaxEmailsPerhour on RecipientEmailAddress\r\n| where EmailsPerhour > MaxEmailsPerhour * 2'
    displayName: 'Email Bomb'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_099de943_e85d_48b7_ac3b_e7a084a29a11 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '099de943-e85d-48b7-ac3b-e7a084a29a11'
  properties: {
    body: 'AuditLogs\n| where OperationName has "conditional access"\n// extend LocalTime to your time zone\n| extend LocalTime=TimeGenerated + 5h\n| extend [\'Conditional Access Policy Name\'] = tostring(TargetResources[0].displayName)\n| extend Actor = tostring(parse_json(tostring(InitiatedBy.user)).userPrincipalName)\n| project LocalTime, \n    OperationName, \n    [\'Conditional Access Policy Name\'], \n    Actor\n| sort by LocalTime desc'
    description: 'Pulls logs of all changes to conditional access policies'
    displayName: 'Conditional Access Change'
    related: {
      categories: [
        'audit'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_3a6e37ed_78c7_414c_a69f_5770f1cbdd51 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '3a6e37ed-78c7-414c-a69f-5770f1cbdd51'
  properties: {
    body: 'Heartbeat\n| mv-expand ComputerPrivateIPs\n| extend ComputerPrivateIPs = tostring(ComputerPrivateIPs)\n| extend Computer = split(Computer, ".", 0)\n| mv-expand Computer\n| extend Computer = tostring(Computer)\n| distinct ComputerPrivateIPs, Computer\n| sort by Computer asc\n| project Computer, ComputerPrivateIPs'
    displayName: 'AMA Agent Heartbeat'
    related: {
      categories: [
        'audit'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_3c8c3587_eedb_40ea_b735_1af7be92f58e 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '3c8c3587-eedb-40ea-b735-1af7be92f58e'
  properties: {
    body: 'let threshold = 3;\r\nlet whitelist = dynamic ([".com", ".uk"]);\r\nEmailEvents\r\n| where TimeGenerated between (ago(120d)..ago(8h))\r\n| summarize by SenderFromDomain\r\n| join kind = rightanti (EmailEvents\r\n| where TimeGenerated >= ago(8h)\r\n| where not (SenderFromDomain has_any (whitelist))\r\n| summarize count() by SenderFromDomain\r\n| where count_ > threshold\r\n)\r\non SenderFromDomain\r\n\r\nEmailEvents\r\n| where SenderFromDomain in ("gravitywrite.com", "lucedelmattino.com", "rijbewijscadeaus.nl", "drivedundeeelectric.co.uk","comein-restaurant.ch", "mitsubishiservice.gr", "claudiapenders.nl")\r\n| summarize count() by SenderFromDomain'
    description: 'Email Bomb Query InP rogress'
    displayName: 'EmailBombQueryInProgress1'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_41f6b0c6_a55c_4ae2_95aa_860a0067a22d 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '41f6b0c6-a55c-4ae2-95aa-860a0067a22d'
  properties: {
    body: 'OfficeActivity\n| where OfficeObjectId contains "password"'
    description: 'Pulls all files that contain the word "password"'
    displayName: 'File Contains Password'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_53cbf333_184c_4ce2_aaf8_9c7e02f36447 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '53cbf333-184c-4ce2-aaf8-9c7e02f36447'
  properties: {
    body: 'SigninLogs\n| where IsInteractive == true and ResultSignature == \'SUCCESS\' and not(NetworkLocationDetails has "Pike Network")\n| summarize count() by IPAddress\n| sort by count_ desc'
    displayName: 'Signin not from Pike Network'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_5adcf863_ba82_43bc_b728_15d112bb902e 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '5adcf863-ba82-43bc-b728-15d112bb902e'
  properties: {
    body: 'SecurityEvent\r\n| where EventID == 5136 and OperationType == "%%14674"\r\n| extend Data=parse_xml(EventData)\r\n| extend AttributeLDAPDisplayName=Data.EventData.Data[11]["#text"], AttributeValue=Data.EventData.Data[13]["#text"]\r\n| where AttributeLDAPDisplayName in ("msDS-AllowedToDelegateTo", "msDS-AllowedToActOnBehalfOfOtherIdentity", "scriptPath", "msTSInitialProgram", "msDS-KeyCredentialLink")\r\n| project TimeGenerated, EventID, OperationType, Account, AccountType, SubjectAccount, AttributeLDAPDisplayName, AttributeValue'
    description: 'Active Directory attributes: "msDS-AllowedToDelegateTo", "msDS-AllowedToActOnBehalfOfOtherIdentity", "msDS-KeyCredentialLink", "scriptPath", and "msTSInitialProgram"'
    displayName: 'AD Suspicious Attribute Modification'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_5c76c648_5366_46a4_b404_d0e43c7df33d 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '5c76c648-5366-46a4-b404-d0e43c7df33d'
  properties: {
    body: 'OfficeActivity\n| where TimeGenerated > ago(7d)\n| where OfficeWorkload == "OneDrive"\n| where Operation in ("SecureLinkCreated", "AddedToSecureLink")\n| where TargetUserOrGroupType == "Guest" or TargetUserOrGroupName contains "#EXT#"\n| project\n    TimeGenerated,\n    [\'User Who Shared\']=UserId,\n    [\'Guest Granted Access\']=TargetUserOrGroupName,\n    [\'File Shared\']=OfficeObjectId\n| sort by TimeGenerated desc '
    description: 'Pulls files that are being shared over the last 7 days.'
    displayName: 'OneDrive Document Sharing'
    related: {
      categories: [
        'applications'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_84efd771_da4b_4a17_b15d_9f26364cfbf2 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '84efd771-da4b-4a17-b15d-9f26364cfbf2'
  properties: {
    body: 'SecurityEvent\r\n| where EventID == 4625 and TimeGenerated >= now(-5m) and AccountType == "User"\r\n| summarize FailedAttempts = count() by Account, Computer, EventID, Activity\r\n| where FailedAttempts >= 3\r\n| order by FailedAttempts'
    displayName: 'Failed logins (last 5 mins)'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_92f8e291_2d80_4312_a6ba_7af4655f084e 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '92f8e291-2d80-4312-a6ba-7af4655f084e'
  properties: {
    body: 'Event\r\n| where EventID == 2889\r\n| extend DataInfo = parse_xml(ParameterXml).Param\r\n| extend SamAccountName = tostring(split(DataInfo[1], "\\\\", 1)[0])\r\n| extend LDAP_ClientIP = tostring(split(DataInfo[0], ":", 0)[0])\r\n| extend BindingType = case(tostring(DataInfo[2]) == "0", "0 – SASL Bind that does not use signing", tostring(DataInfo[2]) == "1", "1 – Simple Bind that does not support signing", "NULL")\r\n| extend LDAP_Server = Computer\r\n| distinct SamAccountName, LDAP_ClientIP, BindingType, LDAP_Server\r\n| sort by SamAccountName asc'
    description: 'EventID 2889'
    displayName: 'LDAP bind without signing'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_9ae1460b_a4c5_41cb_904d_50896878fea4 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '9ae1460b-a4c5-41cb-904d-50896878fea4'
  properties: {
    body: 'SigninLogs\n| where TimeGenerated > ago(30d)\n| where ResultType == 0\n| summarize\n    [\'Total Signin Count\']=count(),\n    [\'Total MFA Count\']=countif(AuthenticationRequirement == "multiFactorAuthentication"),\n    [\'Total non MFA Count\']=countif(AuthenticationRequirement == "singleFactorAuthentication")\n    by AppDisplayName\n| project\n    AppDisplayName,\n    [\'Total Signin Count\'],\n    [\'Total MFA Count\'],\n    [\'Total non MFA Count\'],\n   MFAPercentage=(todouble([\'Total MFA Count\']) * 100 / todouble([\'Total Signin Count\']))\n| sort by [\'Total Signin Count\'] desc, MFAPercentage asc'
    description: 'Pulls all sign-in logs and shows percentage of MFA on those sign-ins.'
    displayName: 'Sign in - Percent of MFA sign ins'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_9b478b35_5782_4866_b980_d68f07e1859b 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '9b478b35-5782-4866-b980-d68f07e1859b'
  properties: {
    body: 'SigninLogs\n| where Location != "US"\n| where ResultType == "0"\n| project TimeGenerated, UserPrincipalName, LocationDetails.city, LocationDetails.countryOrRegion, AuthenticationRequirement, MfaDetail.authMethod, IsInteractive, ResultType, IPAddress, AppDisplayName, DeviceDetail.operatingSystem, ClientAppUsed, DeviceDetail.browser, UserAgent\n| sort by TimeGenerated desc\n\n\n\n//let countries = dynamic([\'US\', \'GB\', \'MX\']);\n//SigninLogs\n//| where ResultType == 0\n//| extend l = parse_json(LocationDetails)\n//| extend d = parse_json(DeviceDetail)\n//| where l.countryOrRegion !in (countries) and isempty(Location) != true\n//| project TimeGenerated, UserDisplayName, UserPrincipalName, l.countryOrRegion, l.state, l.city, ClientAppUsed, d.operatingSystem, d.browser, IPAddress\n\n//let countries = dynamic([\'US\', \'GB\', \'MX\', \'IN\']);\n//SigninLogs\n//| where ResultType == 0\n//| extend l = parse_json(LocationDetails)\n//| extend d = parse_json(DeviceDetail)\n//| where l.countryOrRegion !in (countries) and isempty(Location) != true\n//| project TimeGenerated, UserDisplayName, UserPrincipalName, l.countryOrRegion, l.state, l.city, ClientAppUsed, d.operatingSystem, d.browser, IPAddress\n//| summarize count() by bin (TimeGenerated, 24h), tostring(UserPrincipalName), tostring(l_countryOrRegion)\n\n'
    description: 'Vairous queries to pull logs on sign-ins from outside the US.'
    displayName: 'Sign-In Success Outside US'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_9c9c781e_72ef_4d66_a970_b216a235b084 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '9c9c781e-72ef-4d66-a970-b216a235b084'
  properties: {
    body: 'OfficeActivity\n| where OfficeWorkload == "Exchange"\n| where (Operation =~ "Set-Mailbox" and Parameters contains \'ForwardingSmtpAddress\') \n    or (Operation in~ (\'New-InboxRule\', \'Set-InboxRule\') and (Parameters contains \'ForwardTo\' or Parameters contains \'RedirectTo\'))\n| where Parameters !contains "@pike.com"\n| extend parsed=parse_json(Parameters)'
    description: 'Pulls logs of when a forwarding rule was created in Outlook'
    displayName: 'Forwarding Rule'
    related: {
      categories: [
        'applications'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_ad597b2a_850c_4db2_b1d2_2b535930faa3 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: 'ad597b2a-850c-4db2-b1d2-2b535930faa3'
  properties: {
    body: 'SecurityEvent\r\n| where (EventID == 4771) or (EventID == 4625) // Combine conditions for both EventIDs and time ranges\r\n| extend Account = tostring(TargetUserName), IPAddress = tostring(IpAddress)\r\n| where isnotempty(IPAddress) and isnotempty(Account)\r\n| extend IPAddress = replace(@\'^::ffff:\', \'\', IPAddress)\r\n| project EventID, Account, IPAddress, TimeGenerated, Activity // Project the EventID along with other fields\r\n| summarize \r\n   FailedAttempts = count(),\r\n   UniqueUsers = dcount(Account),\r\n   Users = make_set(Account)\r\n   by IPAddress, bin(TimeGenerated, 10m), Activity, EventID\r\n| where FailedAttempts > 5 and UniqueUsers > 5 // Thresholds to identify suspicious behavior\r\n| sort by FailedAttempts desc'
    description: 'Security log EventID 4771 and 4625 where FatiledAttempts and UniqueUsers are greater then 5'
    displayName: 'Kerberoasting'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_ae2b3d55_334e_49c4_8b37_56dcf997c99f 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: 'ae2b3d55-334e-49c4-8b37-56dcf997c99f'
  properties: {
    body: 'SecurityEvent\r\n| where EventID == 5136\r\n| parse-where EventData with * \'<Data Name="SubjectUserName">\' SubjectUsername \'<\' * \'<Data Name="ObjectDN">\' AffectedObject \'<\' * \'<Data Name="AttributeLDAPDisplayName">\' ModifiedAttribute \'<\' *\r\n| where ModifiedAttribute == "msDS-KeyCredentialLink"\r\n| project TimeGenerated, Computer, Activity, ModifiedAttribute, SubjectUserName, AffectedObject'
    displayName: 'msDS-KeyCredentialLink'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_f0f7e8f6_f568_4497_a9fd_c2ef19a00337 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: 'f0f7e8f6-f568-4497-a9fd-c2ef19a00337'
  properties: {
    body: 'SigninLogs\r\n| where TimeGenerated >= ago(30d)\r\n| where IsInteractive == true \r\n| where ResultSignature == "SUCCESS"\r\n| where UserPrincipalName has_any ("training@pike.com", "Scan2email@pike.com", "Svc_PowerBI@pike.com", "boomi@pikeenterprises.onmicrosoft.com", "svc_timeentry@pike.com", "Pike-Dynamics-nprd@pikeenterprises.onmicrosoft.com", "Pike-Dynamics@pikeenterprises.onmicrosoft.com", "DTU11@pikeenterprises.onmicrosoft.com", "EDW-Alerts@pikeenterprises.onmicrosoft.com", "EngWorkOrderSetup@pikeenterprises.onmicrosoft.com", "Hargrove_DIS_Conf_Rm1@pikeenterprises.onmicrosoft.com", "qa_boomi@pikeenterprises.onmicrosoft.com", "svc_PowerContracting-PROD@pikeenterprises.onmicrosoft.com", "svc_DEV-SANDBOX@pikeenterprises.onmicrosoft.com", "SVC_EDW_DYN@pikeenterprises.onmicrosoft.com", "svc_edwpbireader@pike.com", "WorkOrderSetup_Burford@pikeenterprises.onmicrosoft.com", "svc_EngPwrAppsDev@pikeenterprises.onmicrosoft.com")\r\n| where not(ipv4_is_match(IPAddress, "104.218.24.0/24")) and not(ipv4_is_match(IPAddress, "104.218.26.0/24")) and not(ipv4_is_match(IPAddress, "208.104.247.50/32")) and not(ipv4_is_match(IPAddress, "71.41.63.234/29")) and not(ipv4_is_match(IPAddress, "75.130.201.136/29")) and not(ipv4_is_match(IPAddress, "4.71.215.158/30")) and not(ipv4_is_match(IPAddress, "50.240.32.153/29")) and not(ipv4_is_match(IPAddress, "173.95.5.178/30")) and not(ipv4_is_match(IPAddress, "4.7.252.82/29")) and not(ipv4_is_match(IPAddress, "4.43.187.158/30")) and not(ipv4_is_match(IPAddress, "24.182.217.102/30")) and not(ipv4_is_match(IPAddress, "4.43.187.154/30")) and not(ipv4_is_match(IPAddress, "70.92.35.250/30")) and not(ipv4_is_match(IPAddress, "96.10.80.229/32")) and not(ipv4_is_match(IPAddress, "4.8.160.50/32")) and not(ipv4_is_match(IPAddress, "96.67.225.218/29")) and not(ipv4_is_match(IPAddress, "4.43.108.218/30")) and not(ipv4_is_match(IPAddress, "4.59.85.110/30")) and not(ipv4_is_match(IPAddress, "4.7.63.182/30")) and not(ipv4_is_match(IPAddress, "66.57.51.90/30")) and not(ipv4_is_match(IPAddress, "52.226.67.5/32")) and not(ipv4_is_match(IPAddress, "20.124.208.77/32")) and not(ipv4_is_match(IPAddress, "165.225.33.113/32")) and not(ipv4_is_match(IPAddress, "165.225.33.74/32")) and not(ipv4_is_match(IPAddress, "165.225.33.70/32")) and not(ipv4_is_match(IPAddress, "165.225.33.117/32")) and not(ipv4_is_match(IPAddress, "165.225.33.80/32")) and not(ipv4_is_match(IPAddress, "202.142.4.100/32")) and not(ipv4_is_match(IPAddress, "206.180.193.10/32")) and not(ipv4_is_match(IPAddress, "148.9.68.140/32")) and not(ipv4_is_match(IPAddress, "104.129.204.0/23")) and not(ipv4_is_match(IPAddress, "104.129.206.0/23")) and not(ipv4_is_match(IPAddress, "136.226.0.0/16")) and not(ipv4_is_match(IPAddress, "170.85.0.0/16")) and not(ipv4_is_match(IPAddress, "108.74.118.221/32")) and not(ipv4_is_match(IPAddress, "165.225.32.0/23")) and not(ipv4_is_match(IPAddress, "40.71.43.92/32")) and not(ipv4_is_match(IPAddress, "48.216.131.240/28")) and not(ipv4_is_match(IPAddress, "66.57.161.50/30")) and not(ipv4_is_match(IPAddress, "4.39.145.66/30")) and not(ipv4_is_match(IPAddress, "96.10.22.196/30"))\r\n| extend DeviceID = tostring(DeviceDetail.deviceId)\r\n| summarize count() by UserPrincipalName, AppDisplayName, IPAddress'
    displayName: 'Service Accounts MFA Disabled'
    related: {
      categories: [
        'security'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}
