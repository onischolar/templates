#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let jsps-data = (
  "early": (
    ja: (
      (title: "１ 研究目的、研究方法など", pages: 4, instructions: (
        "本研究計画調書は「小区分」の審査区分で審査される。記述に当たっては、「科学研究費助成事業における審査及び評価に関する規程」（公募要領参照）を参考にすること。",
        "本研究の目的と方法などについて、４頁以内で記述すること。冒頭にその概要を簡潔にまとめて記述し、本文には、(1)本研究の学術的背景や本研究の着想に至った経緯、研究課題の核心をなす学術的「問い」、(2)本研究の目的および学術的独自性と創造性、(3)関連する国内外の研究動向と本研究の位置づけ(4)本研究で何をどのように、どこまで明らかにしようとするのか、(5)本研究の目的を達成するための準備状況について具体的かつ明確に記述すること。",
      )),
      (title: "２ 応募者の研究遂行能力及び研究環境", pages: 2, instructions: (
        "応募者の研究計画の実行可能性を示すため、(1)これまでの研究活動（主要な研究業績を含む）、(2)研究環境（研究遂行に必要な研究施設・設備・研究資料等を含む）について２頁以内で記述すること。「(1)これまでの研究活動」の記述には、研究計画に関連した国際的な取組（国際共同研究の実施歴や海外機関での研究歴等）がある場合には必要に応じてその内容を含めること。また、研究活動を中断していた期間がある場合にはその説明などを含めてもよい。",
      )),
      (title: "３ 人権の保護及び法令等の遵守への対応（公募要領参照）", pages: 1, instructions: (
        "本研究を遂行するに当たって、相手方の同意・協力を必要とする研究、個人情報の取扱いの配慮を必要とする研究、生命倫理・安全対策に対する取組を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）に基づく手続が必要な研究が含まれている場合、講じる対策と措置を、１頁以内で記述すること。",
        "個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、提供を受けた試料の使用、ヒト遺伝子解析研究、遺伝子組換え実験、動物実験など、研究機関内外の倫理委員会等における承認手続が必要となる調査・研究・実験などが対象となる。",
        "該当しない場合には、その旨記述すること。",
      )),
    ),
    en: (
      (title: "1. Research Objectives, Research Method, etc.", pages: 4, instructions: (
        "This research proposal will be reviewed in the Basic Section of the applicant’s choice. In filling this application form, refer to the Application Procedures for Grants-in-Aid for Scientific Research-KAKENHI-.",
        "Research objectives, research method, etc. should be described within 4 pages. A succinct summary of the research proposal should be given at the beginning. The main text should give descriptions, in concrete and clear terms, of (1) scientific background of the proposed research, the circumstances leading to the conception of the proposed research, and the “key scientific question” comprising the core of the research plan, (2) the purpose, scientific originality, and creativity of the research project, (3) domestic and overseas trends related to the proposed research and the positioning of this research in the relevant field, (4) what will be elucidated, and to what extent and how will it be pursued during the research period, and (5) preparation status towards achievement of the purpose of the research project.",
      )),
      (title: "2. Applicant’s Ability to Conduct the Research and the Research Environment", pages: 2, instructions: (
        "Descriptions of (1) applicant’s hitherto research activities (including main research achievements), and (2) research environments including research facilities and equipment, research materials, etc. relevant to the conduct of the proposed research should be given within 2 pages to show the feasibility of the research plan by the applicant (Principal Investigator).",
        "If the applicant has conducted any international efforts related to his/her research plan (such as his/her records of joint international research and research history in overseas institutions), they should be included as necessary in “(1) applicant’s hitherto research activities”. Also, if the applicant has taken leave of absence from research activity for some period, he/she may choose to write about it therein.",
      )),
      (title: "3. Issues Relevant to the Protection of Human Right and Compliance with Laws and Regulations", pages: 1, instructions: (
        "(cf. Application Procedures for Grants-in-Aid for Scientific Research) If the proposed research involves such issues that require obtaining the consent and/or cooperation of third parties, consideration in handling of personal information, or actions related bioethics and/or biosafety, including the laws, regulations and the guidelines in the country/region(s) where the joint international research is to be conducted, describe the measures and actions planned to be taken in responding to these issues within 1 page.",
        "This provision applies to research activities that would require approval by an internal or external ethical jury, such as research involving handling of personal information from questionnaire surveys, interviews and/or behavior surveys, including personal histories and images, handling of donated specimens, human genome analysis, recombinant DNA, and experimentation with animals.",
        "If the activities of the proposed research do not fall under such categories, enter “N/A (not applicable)”.",
      )),
    ),
  ),
  "pioneering-outline": (
    ja: (
      (title: "研究計画調書の概要", pages: 2, instructions: (
        "研究計画調書に記載した「１ 研究目的及び研究方法」「２ 挑戦的研究としての意義（本研究種目に応募する理由）」「３",
        "応募者の研究遂行能力」について、その概要を２頁以内で簡潔にまとめて記述すること。",
      )),
    ),
    en: (
      (title: "Summary of Research Proposal Document", pages: 2, instructions: (
        "The summary should include the contents of “1. Research Objectives and Research Method”, “2. Significance as Challenging Research (Reason for applying for this research category)”, and “3. Applicant’s Ability to Conduct the Research” in the research proposal document within 2 pages.",
      )),
    ),
  ),
  "pioneering": (
    ja: (
      (title: "１ 研究目的及び研究方法", pages: 3, instructions: (
        "本研究種目は審査区分表の「中区分」で審査される。記述に当たっては広い分野構成で多角的視点から審査が行われることに注意すること。",
        "① 本研究の目的② その研究目的を達成するための研究方法（研究体制（「研究組織」にある研究者及び研究協力者のそれぞれの役割）を含む）③ 本研究を実施するために使用する研究施設・設備・研究資料等、現在の研究環境の状況（研究期間の途中で異動や退職等により研究環境が大きく変わる場合は、研究実施場所の確保や研究実施方法等）について、３頁以内で焦点を絞って具体的かつ明確に記述すること。",
      )),
      (title: "２ 挑戦的研究としての意義（本研究種目に応募する理由）", pages: 1, instructions: (
        "本研究種目は、これまでの学術の体系や方向を大きく変革・転換させる潜在性を有する挑戦的研究を募集するものである。① これまでの研究活動を踏まえ、この研究構想に至った背景と経緯② 学術の現状を踏まえ、本研究構想が挑戦的研究としてどのような意義を有するかについて１頁以内で記述すること。",
        "なお（該当する応募課題のみ）、過去に挑戦的研究（萌芽）において採択された研究課題（実施中の研究課題を含む）を更に発展させる研究計画については、挑戦的研究（萌芽）で得られた研究成果を記述するとともに、発展・飛躍的な展開を図る部分が十分に挑戦的な内容となっているかについて、具体的かつ明確に記述すること。",
      )),
      (title: "３ 応募者の研究遂行能力", pages: 1, instructions: (
        "応募者の研究遂行能力を示すため、これまでの研究活動（主要な研究業績を含む）の具体的な内容等について１頁以内で記述すること。必要に応じて今回の研究構想に直接関係しないものを含めてもよい。また、国際共同研究の実施歴や海外機関での研究歴等がある場合には必要に応じてその内容を含めることとし、研究活動を中断していた期間がある場合にはその説明などを含めてもよい。",
      )),
      (title: "４ 人権の保護及び法令等の遵守への対応（公募要領参照）", pages: 1, instructions: (
        "本研究を遂行するに当たって、相手方の同意・協力を必要とする研究、個人情報の取扱いの配慮を必要とする研究、生命倫理・安全対策に対する取組を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）に基づく手続が必要な研究が含まれている場合、講じる対策と措置を、１頁以内で記述すること。",
        "個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、提供を受けた試料の使用、ヒト遺伝子解析研究、遺伝子組換え実験、動物実験など、研究機関内外の倫理委員会等における承認手続が必要となる調査・研究・実験などが対象となる。",
        "該当しない場合には、その旨記述すること。",
      )),
      (title: "５ 研究計画最終年度前年度応募を行う場合の記述事項（該当者は必ず記述すること（公募要領参照））", pages: 1, instructions: (
        "本研究の研究代表者が行っている、令和９(2027)年度が最終年度に当たる「挑戦的研究（萌芽）」の継続研究課題の当初研究計画、その研究によって得られた新たな知見等の研究成果を具体的に記述するとともに、当該研究の進展を踏まえ、本研究を前年度応募する理由（発展・飛躍的な展開を図る部分における挑戦的な研究構想、経費の必要性等）を１頁以内で記述すること。",
        "該当しない場合は記述欄を削除することなく、空欄のまま提出すること。",
      )),
    ),
    en: (
      (title: "1. Research Objectives and Research Method", pages: 3, instructions: (
        "This research category is reviewed by the Medium-sized Section of the Review Section Table. Please note that your Research Proposal Document is reviewed by review committee in a wide range of fields from a multilateral perspective.",
        "Describe the following points focused on concretely and clearly within 3 pages. 1. Objectives of this research 2. Research Method that the objective can be achieved (including each role of Researchers in Project Members List and Research Collaborators). 3. Status on the current research environment such as research facilities, equipment, research materials, etc. used to implement this research (In the case that the research environment changes greatly due to transfer or retirement during the research period, securing place and implementation method etc. should be described.",
      )),
      (title: "2. Significance as Challenging Research (Reason for applying for this research category)", pages: 1, instructions: (
        "This research category calls for a challenging research with the potential of radically transforming the existing research framework and/or changing the research direction.",
        "Describe the following points within 1 page. 1. Applicant’s research background and history leading to the conception of this research proposal based on applicant’s hitherto research activities 2. Based on the current research situation, what significance does this research concept have as a challenging research For applicable research proposals, the research plan that further develops research projects previously adopted under the Challenging Research (Exploratory) (including those currently in progress) must contain a description of the research accomplishments obtained through the Challenging Research (Exploratory) and a specific and clear explanation that the aspects aimed at further development and breakthroughs are sufficiently challenging.",
      )),
      (title: "3. Applicant’s Ability to Conduct the Research", pages: 1, instructions: (
        "Describe the concrete contents of applicant’s hitherto research activities (including main research achievements) etc. within 1 page to show applicant's ability to conduct the proposed research. If necessary, applicant may include those not directly related to proposed research. Moreover, if the applicant has records of joint international research and research history in overseas institutions, etc., they should be included as necessary, and if the applicant has taken leave of absence from research activity for some period, he/she may choose to write about it therein.",
      )),
      (title: "4. Issues Relevant to the Protection of Human Right and Compliance with Laws and Regulations", pages: 1, instructions: (
        "(cf. Application Procedures for Grants-in-Aid for Scientific Research) If the proposed research involves such issues that require obtaining the consent and/or cooperation of third parties, consideration in handling of personal information, or actions related bioethics and/or biosafety, including the laws, regulations and the guidelines in the country/region(s) where the joint international research is to be conducted, describe the measures and actions planned to be taken in responding to these issues within 1 page. This provision applies to research activities that would require approval by an internal or external ethical jury, such as research involving handling of personal information from questionnaire surveys, interviews and/or behavior surveys, including personal histories and images, handling of donated specimens, human genome analysis, recombinant DNA, and experimentation with animals. If the activities of the proposed research do not fall under such categories, enter “N/A (not applicable)”.",
      )),
      (title: "5. Items to be entered when new application is made in the fiscal year previous to the final year of an on-going KAKENHI project", pages: 1, instructions: (
        "Those who make this application must complete these items. See the Application Procedures for Grants-in-Aid for Scientific Research. (cf. Application Procedures for Grants-in-Aid for Scientific Research) The applicant should give within 1 page: (1) the relevant information on the on-going project (for which FY2027 is the final year of the research period) conducted by the Principal Investigator of the research, including the original plan of the continued research project at the time of application/adoption and the research accomplishments such as new knowledge acquired, and (2) the reason why he/she is submitting this new proposal for FY2027 on top of the on-going project (in terms of the development of the on-going research, necessity of new research budget, etc.) If not applicable, leave this page blank. (Do not eliminate the page.)",
      )),
    ),
  ),
  "exploratory-outline": (
    ja: (
      (title: "研究計画調書の概要", pages: 2, instructions: (
        "研究計画調書に記載した「１ 研究目的及び研究方法、応募者の研究遂行能力」「２ 挑戦的研究としての意義（本研究種目に応募する理由）」について、その概要を２頁以内で簡潔にまとめて記述すること。",
      )),
    ),
    en: (
      (title: "Summary of Research Proposal Document", pages: 2, instructions: (
        "The summary should include the contents of “1. Research Objectives and Research Method, Applicant’s Ability to Conduct the Research” and “2. Significance as Challenging Research (Reason for applying for this research category)” in the research proposal document within 2 pages.",
      )),
    ),
  ),
  "exploratory": (
    ja: (
      (title: "１ 研究目的及び研究方法、応募者の研究遂行能力", pages: 2, instructions: (
        "本研究種目は審査区分表の「中区分」で審査される。記述に当たっては広い分野構成で多角的視点から審査が行われることに注意すること。",
        "① 本研究の目的② その研究目的を達成するための研究方法（研究体制（「研究組織」にある研究者及び研究協力者のそれぞれの役割）を含む）③ 応募者の研究遂行能力（これまでの研究活動（主要な研究業績を含む）の具体的な内容等必要に応じて今回の研究構想に直接関係しないものを含めてもよい。また、国際共同研究の実施歴や海外機関での研究歴等がある場合には必要に応じてその内容を含めること。）について、２頁以内で焦点を絞って具体的かつ明確に記述すること。",
      )),
      (title: "２ 挑戦的研究としての意義（本研究種目に応募する理由）", pages: 1, instructions: (
        "本研究種目は、これまでの学術の体系や方向を大きく変革・転換させる潜在性を有する挑戦的研究を募集するものである。① これまでの研究活動を踏まえ、この研究構想に至った背景と経緯② 学術の現状を踏まえ、本研究構想が挑戦的研究としてどのような意義を有するか、探索的性質の強い、あるいは芽生え期の研究計画である場合には挑戦的研究としての可能性を有するかについて１頁以内で記述すること。",
      )),
      (title: "３ 人権の保護及び法令等の遵守への対応（公募要領参照）", pages: 1, instructions: (
        "本研究を遂行するに当たって、相手方の同意・協力を必要とする研究、個人情報の取扱いの配慮を必要とする研究、生命倫理・安全対策に対する取組を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）に基づく手続が必要な研究が含まれている場合、講じる対策と措置を、１頁以内で記述すること。",
        "個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、提供を受けた試料の使用、ヒト遺伝子解析研究、遺伝子組換え実験、動物実験など、研究機関内外の倫理委員会等における承認手続が必要となる調査・研究・実験などが対象となる。",
        "該当しない場合には、その旨記述すること。",
      )),
    ),
    en: (
      (title: "1. Research Objectives and Research Method, Applicant’s Ability to Conduct the Research", pages: 2, instructions: (
        "This research category is reviewed by the Medium-sized Section of the Review Section Table. Please note that your Research Proposal Document is reviewed by review committee in a wide range of fields from a multilateral perspective.",
        "Describe the following points focused on concretely and clearly within 2 pages. 1. Objectives of this research 2. Research Method that the objective can be achieved (including each role of Researchers in Project Members List and Research Collaborators). 3. Applicant’s Ability to Conduct the Research (If necessary, applicant may include those not directly related to proposed research therin (i.e. the concrete contents of applicant’s hitherto research activities (including main research achievements)). Moreover, if the applicant has records of joint international research and research history in overseas institutions, etc., they should be included as necessary.",
      )),
      (title: "2. Significance as Challenging Research (Reason for applying for this research category)", pages: 1, instructions: (
        "This research category calls for a challenging research with the potential of radically transforming the existing research framework and/or changing the research direction.",
        "Describe the following points within 1 page. 1. Applicant’s research background and history leading to the conception of this research proposal based on applicant’s hitherto research activities 2. Based on the current research situation, what significance does this research concept have as Challenging Research (If the research plan is highly exploratory and/or is in their budding stages, whether the plan has a possibility as Challenging Research).",
      )),
      (title: "3. Issues Relevant to the Protection of Human Right and Compliance with Laws and Regulations", pages: 1, instructions: (
        "(cf. Application Procedures for Grants-in-Aid for Scientific Research) If the proposed research involves such issues that require obtaining the consent and/or cooperation of third parties, consideration in handling of personal information, or actions related bioethics and/or biosafety, including the laws, regulations and the guidelines in the country/region(s) where the joint international research is to be conducted, describe the measures and actions planned to be taken in responding to these issues within 1 page. This provision applies to research activities that would require approval by an internal or external ethical jury, such as research involving handling of personal information from questionnaire surveys, interviews and/or behavior surveys, including personal histories and images, handling of donated specimens, human genome analysis, recombinant DNA, and experimentation with animals. If the activities of the proposed research do not fall under such categories, enter “N/A (not applicable)”.",
      )),
    ),
  ),
)
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = {
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let en=m("lang_code",default:"ja").starts-with("en")
  let mode=m("form",default:"early")
  let early=mode=="early"
  let pioneer=mode.starts-with("pioneering")
  let outline=mode.ends-with("outline")
  let form=if early{"21"}else if pioneer{if outline{"41-1"}else{"41-2"}}else{if outline{"42-1"}else{"42-2"}}
  let scheme=if en{
    (if early{"Early-Career Scientists"}else if pioneer{"Challenging Research (Pioneering)"}else{"Challenging Research (Exploratory)"}) + (if outline{" (Outline)"}else{""})
  }else{
    (if early{"若手研究"}else if pioneer{"挑戦的研究（開拓）"}else{"挑戦的研究（萌芽）"}) + (if outline{"概要"}else{""})
  }
  let lang=if en{"en"}else{"ja"}
  let body-font=if en{("Times New Roman",)+latin-serif}else{zh-serif}
  let head-font=if en{("Times New Roman",)+latin-serif}else{("MS Gothic",)+zh-sans}
  let info=jsps-data.at(mode).at(lang)
  set document(title:m("title"),author:())
  let page-head=context {
    set text(font:head-font,size:if en{12pt}else{10.6pt},weight:if en{"bold"}else{"regular"})
    set par(leading:1pt,spacing:0pt)
    let pg=here().page()
    if pg==1{
      move(dx:-15mm,dy:-3mm,align(left,text(size:if en{12pt}else{11pt},weight:"regular",if en{[Form S-#form: Research Proposal Document (forms to be uploaded)]}else{[様式 S-#form 研究計画調書（添付ファイル項目）]})))
    }
    align(right,[#scheme #pg])
    let prev=query(<jsps-section>).filter(x=>x.location().page() <= pg)
    if prev.len()>0 and prev.last().location().page() < pg {
      let sec=prev.last().value
      align(left,text(size:if en{10pt}else{11pt},if en{[[#sec (continued from the previous page)]]}else{[【#sec（つづき）】]}))
    }
  }
  set page(paper:"a4",margin:(x:25mm,y:20mm),header:page-head,header-ascent:25%)
  set text(font:body-font,size:if en{10pt}else{11pt},lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(leading:if en{8pt}else{7pt},spacing:if en{8pt}else{7pt},justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:if en{10pt}else{11pt},font:head-font,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  let prose(x)={
    set par(first-line-indent:1.2em)
    show heading:set par(first-line-indent:0pt)
    x
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,if en{[References]}else{[参考文献]})
    render-bib(s("bibliography"),size:if en{10pt}else{11pt},leading:4pt,entry-spacing:4pt)
  }
  let title-only=has(m("title")) and not ("body","abstract","research-ability","challenge-significance","ethics").any(k=>has(s(k)))
  for (i,sec) in info.enumerate(){
    if i>0{pagebreak()}
    [#metadata(sec.title)<jsps-section>]
    {
    block(width:100%,below:3pt,sticky:true,{
      set par(leading:1pt,spacing:0pt)
      text(font:head-font,size:if en{12pt}else{11pt},weight:"bold",sec.title)
    })
    block(width:100%,stroke:0.5pt+black,inset:3pt,below:6pt,sticky:true,{
      set text(font:body-font,size:if en{if early{8pt}else{8.5pt}}else{8pt},weight:"regular")
      set par(leading:if en{1.4pt}else{4pt},spacing:2pt,justify:false)
      for p in sec.instructions{p;parbreak()}
    })
    if i==0{
      if title-only{strong(m("title"));parbreak()}
      if early{
        text(font:head-font,weight:"bold",if en{[[SUMMARY]]}else{[（概要）]})
        if has(s("abstract")){parbreak();prose(s("abstract"))}
        parbreak()
        context {
          let used=if has(s("abstract")){measure(s("abstract"),width:160mm).height}else{0pt}
          v(calc.max(0pt,160pt - used))
        }
        text(font:head-font,weight:"bold",if en{[[MAIN TEXT]]}else{[（本文）]})
        parbreak()
      }else if has(s("abstract")){prose(s("abstract"));parbreak()}
      if has(s("body")){prose(s("body"))}
      if not early and not pioneer and not outline and has(s("research-ability")){parbreak();prose(s("research-ability"))}
      if has(s("appendix")){prose(s("appendix"))}
      refs()
    }else if early{
      if has(s(if i==1{"research-ability"}else{"ethics"})){prose(s(if i==1{"research-ability"}else{"ethics"}))}
    }else if i==1{
      if has(s("challenge-significance")){prose(s("challenge-significance"))}
    }else if pioneer and i==2{
      if has(s("research-ability")){prose(s("research-ability"))}
    }else if (pioneer and i==3) or (not pioneer and i==2){
      if has(s("ethics")){prose(s("ethics"))}
    }else if pioneer and i==4{
      table(columns:(1fr,0.65fr,2fr,0.9fr),stroke:0.5pt+black,align:left+top,inset:(x:3pt,y:5pt),
        ..(if en{([Research Category],[Project Number],[Title of the Research Project],[Research Period])}else{([研究種目名],[課題番号],[研究課題名],[研究期間])}),
        if en{[Challenging Research (Exploratory)]}else{[挑戦的研究（萌芽）]},
        m("prior_project_number"),m("prior_project_name"),
        if en{[FY #m("prior_project_start") to FY2027]}else{[令和 #m("prior_project_start") 年度～令和９年度]}
      )
      parbreak()
      text(font:head-font,weight:"bold",if en{[Research plan and research achievements in the Challenging Research (Exploratory)]}else{[挑戦的研究（萌芽）の研究計画及び研究成果]})
      if has(s("prior-project-results")){parbreak();prose(s("prior-project-results"))}
      context {
        let used=if has(s("prior-project-results")){measure(s("prior-project-results"),width:160mm).height}else{0pt}
        v(calc.max(0pt,150pt - used))
      }
      text(font:head-font,weight:"bold",if en{[The reason for submission of this new proposal. (Provide a specific and clear explanation of, among others, the reasons for advancing the research from Challenging Research (Exploratory) to Challenging Research (Pioneering).)]}else{[前年度応募する理由（挑戦的研究（萌芽）から挑戦的研究（開拓）へ発展させる理由等を具体的かつ明確に記述すること。）]})
      if has(s("early-application-reason")){parbreak();s("early-application-reason")}
    }
    }
    [#metadata(i)<jsps-end>]
    context {
      let starts=query(<jsps-section>)
      let ends=query(<jsps-end>)
      let used=if starts.len()>i and ends.len()>i{ends.at(i).location().page() - starts.at(i).location().page() + 1}else{1}
      for j in range(calc.max(0,sec.pages - used)){pagebreak();v(1pt)}
    }
  }
  if early and has(s("challenge-significance")) { block(above:5pt, inset:5pt, stroke:.5pt, if en {[Challenge significance belongs to a Challenging Research form. Select the corresponding form to review it.]}else{[挑戦的研究の意義は挑戦的研究様式で出力してください。]}) }
  if (not pioneer or outline or info.len() < 5) and (has(s("prior-project-results")) or has(s("early-application-reason"))) { block(above:5pt, inset:5pt, stroke:.5pt, if en {[Previous project results and early application reasons belong to the Pioneering full form. Select that form to review them.]}else{[前年度応募に関する記述は挑戦的研究（開拓）の計画調書を選択して確認してください。]}) }
}
