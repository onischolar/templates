#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let ja=str(get("lang",d:"ja-JP")).starts-with("ja")
  let bi(j,e)=if ja{j}else{e}
  let cat=get("scheme",d:"C")
  let lim=if cat=="A"{6}else if cat=="B"{5}else{4}
  let cat-wide=if cat=="A"{"Ａ"}else if cat=="B"{"Ｂ"}else{"Ｃ"}
  let form=if cat=="A"{"12"}else if cat=="B"{"13"}else{"14"}
  let sizes=(lim,2,1,1)
  let names=(
    bi([１　研究目的、研究方法など],[1. Research Objectives, Research Method, etc.]),
    bi([２　応募者の研究遂行能力及び研究環境],[2. Applicant’s Ability to Conduct the Research and the Research Environment]),
    bi([３　人権の保護及び法令等の遵守への対応（公募要領参照）],[3. Issues Relevant to the Protection of Human Right and Compliance with Laws and Regulations]),
    bi([４　研究計画最終年度前年度応募を行う場合の記述事項],[4. Items to be Entered When New Application is Made in the Fiscal Year Previous to the Final Year of the Research Period of an On-Going KAKENHI Project]),
  )
  let marker(i)=label("kiban-section-"+str(i))
  let head-font=if ja{zh-sans}else{latin-serif}
  let body-font=if ja{zh-serif}else{latin-serif}
  let body-size=if ja{11pt}else{10pt}
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,bi([（つづき）],[Continued]));v(4pt)})},repeat-caption:true)
  set document(title:if filled(meta.title){meta.title}else{bi([研究計画調書],[Research Proposal Document])},author:())
  set text(font:body-font,lang:if ja{"ja"}else{"en"},size:body-size,top-edge:body-size,bottom-edge:0pt)
  set par(leading:18pt - body-size,spacing:18pt - body-size,first-line-indent:0pt,justify:false)
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:25mm,right:25mm),numbering:none,footer:none,
    header-ascent:0pt,
    header:context {
      let p=here().page()
      set text(font:head-font,size:if ja{10.6pt}else{12pt},top-edge:if ja{10.6pt}else{12pt},weight:"bold")
      set par(leading:0pt,spacing:0pt)
      let idx=range(4).filter(i=>{let a=query(marker(i));a.len() > 0 and a.first().location().page() < p}).at(-1,default:none)
      let first=range(4).any(i=>{let a=query(marker(i));a.len() > 0 and a.first().location().page()==p})
      block(width:100%,height:43pt,{
        if p==1{
          place(top+left,dx:-43.5pt,dy:0pt,text(font:body-font,size:10pt,weight:"regular",bi([様式Ｓ－#form　研究計画調書（添付ファイル項目）],[Form S-#form: Research Proposal Document (forms to be uploaded)])))
        }
        place(top+right,dy:if ja{15pt}else{12pt},bi([基盤研究（#cat-wide）#p],[Scientific Research (#cat) #p]))
        if not first and idx!=none{
          let cont=if ja{[【#names.at(idx)（つづき）】]}else if idx==0{"[1. Research Objectives, Research Method, etc. (continued from the previous page)]"}else if idx==1{"[2. Applicant’s Ability to Conduct the Research and the Research Environment (continued from the previous page)]"}else{[ #names.at(idx) (continued from the previous page) ]}
          place(top+left,dy:if ja{29pt}else{25pt},box(width:100%,text(size:if ja{10.6pt}else if idx==0{12pt}else{9pt},weight:if ja{"bold"}else{"regular"},cont)))
        }
      })
    })
  set heading(numbering:none)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:set text(font:head-font,size:body-size,weight:"bold")
  show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
  show figure.caption:set text(size:body-size)
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,top:3pt,bottom:7pt))
  let instructions(i)=if i==0{
    if ja{
      [本研究計画調書は「#if cat=="A"{[中]}else{[小]}区分」の審査区分で審査される。記述に当たっては、「科学研究費助成事業における審査及び評価に関する規程」（公募要領参照）を参考にすること。
      #linebreak() 本研究の目的と方法などについて、#lim 頁以内で記述すること。
      #linebreak() 冒頭にその概要を簡潔にまとめて記述し、本文には、(1)本研究の学術的背景や本研究の着想に至った経緯、研究課題の核心をなす学術的「問い」、(2)本研究の目的及び学術的独自性と創造性、(3)関連分野の研究動向と本研究の位置づけ、(4)本研究で何をどのように、どこまで明らかにしようとするのか、(5)本研究の目的を達成するための準備状況、(6)本研究がどのような国際性（将来的に世界の研究をけん引する、協同を通じて世界の研究の発展に貢献する、我が国独自の研究としての高い価値を創出する等）を有するかについて具体的かつ明確に記述すること。
      #linebreak() 本研究を研究分担者とともに行う場合は、研究代表者、研究分担者の具体的な役割を記述すること。]
    }else{
      [This research proposal will be reviewed in the #if cat=="A"{[Medium-sized Section]}else{[Basic Section]} of the applicant’s choice. In filling this application form, refer to the Application Procedures for Grants-in-Aid for Scientific Research -KAKENHI-.
      #linebreak() Research objectives, research method, etc. should be described within #lim pages.
      #linebreak() A succinct summary of the research proposal should be given at the beginning.
      #linebreak() The main text should give descriptions, in concrete and clear terms, of (1) scientific background of the proposed research, the circumstances leading to the conception of the proposed research, and the “key scientific question” comprising the core of the research plan, (2) the purpose, scientific originality, and creativity of the research project, (3) research trends in the relevant area and the positioning of this research in the area, (4) what will be elucidated, and to what extent and how will it be pursued during the research period, (5) preparation status towards achievement of the purpose of the research project., and (6) what sort of internationality this proposed research has (e.g. it will be a future world-leading research project, it will contribute to the development of global research projects through collaboration, it will create high value as a research project unique to Japan, etc.).
      #linebreak() If the proposed research project involves Co-Investigator(s) (Co-I(s)), a concrete description of the role-sharing between the Principal Investigator (PI) and the Co-I(s) should be given.]
    }
  }else if i==1{
    bi([応募者（研究代表者、研究分担者）の研究計画の実行可能性を示すため、(1)これまでの研究活動（主要な研究業績を含む）、(2)研究環境（研究遂行に必要な研究施設・設備・研究資料等を含む）について２頁以内で記述すること。
      #linebreak() 「(1)これまでの研究活動」の記述には、研究計画に関連した国際的な取組（国際共同研究の実施歴や海外機関での研究歴等）がある場合には必要に応じてその内容を含めること。また、研究活動を中断していた期間がある場合にはその説明などを含めてもよい。],
      [Descriptions of (1) applicant’s hitherto research activities (including main research achievements), and (2) research environments including research facilities and equipment, research materials, etc. relevant to the conduct of the proposed research should be given within 2 pages to show the feasibility of the research plan by the applicant (PI) (and Co-I(s), if any).
      #linebreak() If the applicant has conducted any international efforts related to his/her research plan (such as his/her records of joint international research and research history in overseas institutions), they should be included as necessary in “(1) applicant’s hitherto research activities”. Also, if the applicant has taken leave of absence from research activity for some period, he/she may choose to write about it therein.])
  }else if i==2{
    bi([本研究を遂行するに当たって、相手方の同意・協力を必要とする研究、個人情報の取扱いの配慮を必要とする研究、生命倫理・安全対策に対する取組を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）に基づく手続が必要な研究が含まれている場合、講じる対策と措置を、１頁以内で記述すること。
      #linebreak() 個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、提供を受けた試料の使用、ヒト遺伝子解析研究、遺伝子組換え実験、動物実験など、研究機関内外の倫理委員会等における承認手続が必要となる調査・研究・実験などが対象となる。
      #linebreak() 該当しない場合には、その旨記述すること。],
      [If the proposed research involves such issues that require obtaining the consent and/or cooperation of third parties, consideration in handling of personal information, or actions related bioethics and/or biosafety, including the laws, regulations and the guidelines in the country/region(s) where the joint international research is to be conducted, describe the measures and actions planned to be taken in responding to these issues within 1 page.
      #linebreak() This provision applies to research activities that would require approval by an internal or external ethical jury, such as research involving handling of personal information from questionnaire surveys, interviews and/or behavior surveys, including personal histories and images, handling of donated specimens, human genome analysis, recombinant DNA, and experimentation with animals.
      #linebreak() If the activities of the proposed research do not fall under such categories, enter “N/A (not applicable)”.])
  }else{
    bi([本研究の研究代表者が行っている、令和９(2027)年度が最終年度に当たる継続研究課題の当初研究計画、その研究によって得られた新たな知見等の研究成果を記述するとともに、当該研究の進展を踏まえ、本研究を前年度応募する理由（研究の展開状況、経費の必要性等）を１頁以内で記述すること。
      #linebreak() 該当しない場合は記述欄を削除することなく、空欄のまま提出すること。],
      [The applicant should give within 1 page: (1) the relevant information on the on-going project (for which FY2027 is the final year of the research period) including the original plan at the time of application/adoption and the research accomplishment such as new knowledge acquired, and (2) the reason why he/she is submitting this new proposal for FY2027 on top of the on-going project (in terms of the development of the on-going research, necessity of new research budget, etc.). If not applicable, leave this page blank. (Do not delete the page.)])
  }
  let title-row(i)={
    heading(level:1,numbering:none,outlined:false,text(font:head-font,size:if ja{11pt}else{12pt},weight:"bold",if i==2 and not ja{[3. #text(size:10.56pt)[Issues Relevant to the Protection of Human Right and Compliance with Laws and Regulations]]}else{names.at(i)}))
    if i==2 and not ja{block(above:0pt,below:5pt,text(size:8pt,[(cf. Application Procedures for Grants-in-Aid for Scientific Research)]))}
    if i==3{block(above:0pt,below:4pt,text(size:if ja{7pt}else{5pt},bi([（該当者は必ず記述すること（公募要領参照））],[(For an application that comes under this category, this column is a mandatory entry. (cf. Application Procedures for Grants-in-Aid for Scientific Research))])))}
    block(width:100%,stroke:1.44pt,inset:3pt,above:0pt,below:0pt,{
      set text(font:body-font,size:8pt,top-edge:8pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:if ja{4pt}else{.5pt},spacing:0pt,justify:true)
      instructions(i)
    })
    v(4pt)
  }
  let narrative(b)={
    set par(spacing:18pt - body-size + 9pt)
    b
  }
  let section(i,b)={
    [#metadata(i)#marker(i)]
    title-row(i)
    b
    [#metadata(i)#label("kiban-end-"+str(i))]
    context {
      let p=query(label("kiban-end-"+str(i))).first().location().page()
      let first=query(marker(i)).first().location().page()
      let n=calc.max(0,sizes.at(i) - (p - first + 1))
      for unused in range(n){pagebreak(weak:false)}
      if i < 3{pagebreak(weak:false)}
    }
  }
  section(0,{
    block(above:0pt,below:4pt,text(weight:"bold",bi([（概要）],[[SUMMARY]])))
    if filled(s("abstract")){narrative(s("abstract"))}else{v(172pt)}
    block(above:0pt,below:4pt,text(weight:"bold",bi([（本文）],[[MAIN TEXT]])))
    if filled(s("body")){narrative(s("body"))}
    if filled(s("bibliography")){render-bib(s("bibliography"))}
  })
  section(1,if filled(s("research-capability")){narrative(s("research-capability"))}else{[]})
  section(2,if filled(s("ethics")){narrative(s("ethics"))}else{[]})
  section(3,{
    let named=not meta.is_blind
    grid(columns:(1.2fr,.7fr,2.4fr,.8fr),rows:auto,stroke:.5pt,inset:(x:2pt,top:3pt,bottom:5pt),align:(center+top,center+top,center+top,center+top),
      ..(bi([研究種目名],[Research Category]),bi([課題番号],[Project Number]),bi([研究課題名],[Title of the Research Project]),bi([研究期間],[Research Period])).map(x=>text(size:8pt,weight:"bold",x)),
      if named{get("previous_category")}else{[]},if named{get("previous_number")}else{[]},if named{get("previous_title")}else{[]},
      text(size:8pt,bi([令和 #if named{get("previous_start")} 年度～令和９年度],[FY#if named{get("previous_start")} to FY2027])))
    block(above:3pt,below:3pt,text(weight:"bold",bi([当初研究計画及び研究成果],[The original plan at the time of application/adoption and the research accomplishment of the on-going project.])))
    if named and filled(s("previous-results")){narrative(s("previous-results"))}
    v(1fr)
    block(above:3pt,below:3pt,text(weight:"bold",bi([前年度応募する理由],[The reason for submission of this new proposal.])))
    if named and filled(s("previous-reason")){narrative(s("previous-reason"))}
    v(1fr)
  })
}
