---
title: "澳洲職場統計數據：2024 澳洲 DevOps 工程師薪資大揭秘"
description: "澳洲 DevOps 工程師的年薪大概是多少？整理業界朋友的分享和求職網站的數據，比較 2023 和 2024 年的薪資範圍。"
date: 2024-02-19
slug: "2024-02-19-devops-2023-2024-salary"
cover:
  image: "images/medium-0*wVIVFXLLPPZ4yFC4.jpg"
  alt: "澳洲DevOps工程師薪資分析"
  credit:
    photographer: "Eldar Nazarov"
    photographer_url: "https://unsplash.com/@eldarnazarov"
    photo_url: "https://unsplash.com"
images: ['images/medium-0*wVIVFXLLPPZ4yFC4.jpg']
categories: ["澳洲求職"]
tags: ["薪資", "澳洲職場統計數據", "DevOps 工程師"]

---

{{< outdated written="2024 年 2 月" title="本文寫於 2024 年 2 月，部分數字可能已經改變" >}}
文中的澳洲養老金 (Superannuation) 提撥比例 11% 是 2023–2024 財年的規定，2025 年 7 月 1 日起已調高到 12%。文中的薪資範圍是 2023–2024 年的調查結果，請以最新資訊為準。
{{< /outdated >}}

閒來無事研究了一下澳洲 DevOps Engineers 的薪水 (中文可翻為「開發維運工程師」，但其實 DevOps 這個詞通常直接用英文陳述居多)，想說順便可以跟大家分享一下。

在繼續看下去之前，你們覺得澳洲 DevOps Engineers 薪資範圍大概會是多少呢？可以先在心中想好一個數字 (澳幣年薪)，然後看看你有沒有猜對喔～

### DevOps Engineers vs Software Engineers

我覺得 DevOps Engineers 算是 Software Engineers (軟體工程師) 裡面的一個小眾分支，基本上職缺遠比 Software Engineers 少，但入行門檻通常遠比 Software Engineers 高。

基本上 junior 的 DevOps Engineers 職缺非常少見，企業通常也只招聘 Mid-level or Senior DevOps Engineers。其實另一個跟 DevOps Engineers 相似的職缺稱為 SRE (Site Reliability Engineer)。關於 DevOps Engineers 的討論不少，例如有些人覺得 DevOps 是一個 practice (流派/文化)，而非一個職缺。有些人覺得 DevOps 跟 SRE 跟 ITops 之間的界線非常模糊，這裡我們就不多贅述。

### DevOps 工程師的技能樹：

  * cloud infrastructure: AWS, Azure or GCP
  * **infrastructure as code (IaC)** : 如果是 AWS 平台那就是 AWS CloudFormation in JSON or YAML、SDK、CDK。如果是 Azure 平台那就是 Bicep 或 Azure Resource Manager。如果是要跨平台的話，目前業界最常用的工具是 Terraform。
  * **程式語言** ：最常見的是 TypeScript 或 Python。
  * CI/CD tools: AWS 的 CodePipeline 系列、Azure 的 Azure DevOps、第三方軟體像是 Jenkins、Octopus Deploy 等等
  * Logging/monitoring：AWS CloudWatch、Azure Monitor、DataDog、Splunk 等等
  * **Scripting** ：Bash script, PowerShell script



### 2023 年 DevOps 工程師薪水

在 2023 年轉職 DevOps 工程師之前，我做過一系列的薪水調查，但那時候我發現網路上的資訊眾說紛紜，薪資範圍的落差不小。以下我會透過幾個面向來提供盡可能全面的分析與資料來源：

**當時的我利用人脈跟 LinkedIn Connections，聯繫到了兩位願意跟我分享薪資範圍的業界人士：**

{{< exchange-note >}}
本文澳幣換算台幣的金額以「1 澳幣≈20 台幣」粗略換算，方便讀者參考；實際匯率會隨時間變動，請以換匯當時的匯率為準。
{{< /exchange-note >}}

  * 一位在大型科技公司擔任 SRE Team Lead 的朋友，他們的澳洲團隊大概有 5–10 人，公司在另外兩個時區各有一個 SRE 團隊，三個團隊各負責 8 個小時的 shift，這樣就達成了 24 小時的 SRE 維護。根據她的經驗，Junior DevOps 的薪水天花板大約是年薪 12 萬澳幣 (約為台幣 240 萬)，Senior DevOps 則大概是年薪 15–20 萬澳幣 (約為台幣 300–400 萬)。
  * 另一位在大型顧問／會計事務所擔任 in-house DevOps Engineer 的朋友，他們基本上是個 1–2 人的小團隊，就可以負責整個組織的 DevOps 流程與維護。她認為 Senior DevOps 的年薪大概就是 15–20 萬澳幣 (約為台幣 300–400 萬)。



除了業界人士的分享，根據我 2023 年轉職前的調查，全澳 DevOps 工程師的薪水大致如下：

  * Junior: 年薪 9 萬澳幣 (約為台幣 180 萬)。這裡要再次強調我大概只查到三個以內的 Junior 職缺，所以這個數字不一定具代表性。
  * **Mid-level: 年薪 13–15 萬澳幣 (約為台幣 260–300 萬)**
  * **Senior: 年薪 15–17 萬澳幣 (約為台幣 300–340 萬)**



### 2024 年 DevOps 工程師薪水

事隔一年，我又重新再做了一次 DevOps 工程師薪資調查。以下是我的資料來源：

  * 「Seek.com (澳洲最大求職網，大概就像是台灣的 104 人力銀行吧)」公布的薪資範圍在年薪 12–14 萬澳幣 (約為台幣 240–280 萬) 之間。Seek 的資料來源就是他們自己的網站，他們只截取了過去三個月內、full-time 且雇主有名列薪資的職缺。網址：<https://www.seek.com.au/career-advice/role/devops-engineer/salary>
  * 「Glassdoor (全球知名薪資網站)」公布的薪資範圍在年薪 95–136K 澳幣之間 (約為台幣 190–272 萬)，平均年薪 124K 澳幣 (約為台幣 248 萬)。Glassdoor 來源為 594 名澳洲 DevOps Engineers 提供的薪資資訊，網址：<https://www.glassdoor.com.au/Salaries/devops-engineer-salary-SRCH_KO0,15.htm>



**這裡幫大家快速複習一下澳洲薪水結構：**

  * **Base Salary 稅前年薪** : 以上我提到的年薪指的都是這個 base salary，澳洲大學新鮮人的年薪起薪約澳幣 5.5 萬 (約 110 萬台幣) (一般文職、會計、市場行銷等等)，如果是工程師的話，年薪則大約是澳幣 6.5 萬 (約 130 萬台幣)。澳洲科技業起薪是澳幣 7–9 萬 (約 140 萬 - 180 萬台幣) (這裡指的是 FAANG 等級的公司，如果是一般小公司可能大概也就是 5.5 萬–6.5 萬澳幣 (約 110 萬 - 130 萬台幣) 之間)。
  * **Super 退休金** : 澳洲政府規定雇主必須提撥一定比例的退休金進員工的退休金帳戶 (Super 帳戶)，這筆錢會直接匯入員工的退休金帳戶，而且在一般情況下，員工直到退休後才有辦法從退休金帳戶中提錢。目前退休金的提撥比例是 11% (澳洲政府已經規劃好這個比例會隨之增高，詳情請參考官方網站：<https://www.ato.gov.au/tax-rates-and-codes/key-superannuation-rates-and-thresholds/super-guarantee>)。



也就是說一個年薪 15 萬的 DevOps Engineer，2024 年的薪資整體 package 為：150,000 + 150,000 x 11% = 166,500 澳幣 (約 333 萬台幣)。

看完我整理的澳洲 DevOps Engineers 薪資範圍，你們有什麼想法呢？這個薪資比你們想像中的要高，還是低呢？歡迎留言跟我分享你們的想法喔！
