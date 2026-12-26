#let instructions-ja = (("本研究計画調書は「令和８（2026）年度研究活動スタート支援 審査区分表」の審査区分で審査される。記述に当たって", "は、「科学研究費助成事業における審査及び評価に関する規程」（公募要領参照）を参考にすること。", "本研究の目的と方法などについて、３頁以内で記述すること。", "冒頭にその概要を簡潔にまとめて記述し、本文には、(1)本研究の学術的背景や本研究の着想に至った経緯、研究課題の核", "心をなす学術的「問い」、(2)本研究の目的及び学術的独自性と創造性、(3)関連する国内外の研究動向と本研究の位置づけ、", "(4)本研究で何をどのように、どこまで明らかにしようとするのか、(5)本研究の目的を達成するための準備状況、について", "具体的かつ明確に記述すること。",),
("応募者の研究計画の実行可能性を示すため、(1)これまでの研究活動（主要な研究業績を含む）、(2)研究環境（研究遂行に", "必要な研究施設・設備・研究資料等を含む）について２頁以内で記述すること。", "「(1)これまでの研究活動」の記述には、研究計画に関連した国際的な取組（国際共同研究の実施歴や海外機関での研究歴", "等）がある場合には必要に応じてその内容を含めること。また、研究活動を中断していた期間がある場合にはその説明など", "を含めてもよい。",),
("本研究を遂行するに当たって、相手方の同意・協力を必要とする研究、個人情報の取扱いの配慮を必要とする研究、生命倫", "理・安全対策に対する取組を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）等に", "基づく手続が必要な研究が含まれている場合、講じる対策と措置を、１頁以内で記述すること。", "個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、提供を受けた試料の使用、ヒト", "遺伝子解析研究、遺伝子組換え実験、動物実験など、研究機関内外の倫理委員会等における承認手続が必要となる調査・研", "究・実験などが対象となります。", "該当しない場合には、その旨記述すること。",),)
#let instructions-en = (("This research proposal will be reviewed in the Grants-in-Aid for Scientific Research-KAKENHI- “Research Activity Start-", "up FY2026” review section of the applicant’s choice. In filling this application form, refer to the Application Procedures", "for Grants-in-Aid for Scientific Research-KAKENHI-.", "Research objectives, research method, etc. should be described within 3pages.", "A succinct summary of the research proposal should be given at the beginning.", "The main text should give descriptions, in concrete and clear terms, of  (1) scientific background of the proposed research,", "the circumstances leading to the conception of the proposed research, and the “key scientific question” comprising the core", "of the research plan,(2) the purpose, scientific originality, and creativity of the research project,  (3) domestic and overseas", "trends related to the proposed research and the positioning of this research in the relevant field, (4) what will be elucidated,", "and to what extent and how will it be pursued during the research period, and (5) preparation status towards achievement", "of the purpose of the research project.",),
("Descriptions of (1) applicant’s hitherto research activities (including main research achievements), and", "(2) research environments including research facilities and equipment, research materials, etc. relevant to", "the conduct of the proposed research should be given within 2 pages to show the feasibility of the research", "plan by the applicant (Principal Investigator).", "If the applicant has conducted any international efforts related to his/her research plan (such as his/her", "records of joint international research and research history in overseas institutions), they should be", "included as necessary in “(1) applicant’s hitherto research activities”. Also, if the applicant has taken leave", "of absence from research activity for some period, he/she may choose to write about it therein.",),
("In case the proposed research involves such issues that require obtaining consent and/or cooperation of the third party,", "consideration in handling of personal information, or actions related bioethics and/or biosafety (including the laws and", "regulations and the guidelines in the country/region(s) where the joint international research is to be conducted), the planned", "measures and actions for these issues should be stated within 1 page.", "This applies to research activities that would require approval by an internal or external ethical jury, such as research", "involving questionnaire surveys, interviews and/or behavior surveys (including personal histories and images) including", "personal information, handling of donated specimens, human genome analysis, recombinant DNA, and experimentation", "with animals.", "If the proposed research does not fall under such categories, enter “N/A (not applicable)”.",),)
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let ja=meta.lang_code=="ja"
  let bi(j,e)=if ja{j}else{e}
  let font=bi(zh-serif,latin-serif)
  let hf=bi(zh-sans,latin-serif)
  let size=bi(11pt,10pt)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  set document(title:if meta.at("title",default:"") in (none,"",[]) {"S-22"} else {meta.title},author:())
  set text(font:font,size:size,lang:bi("ja","en"),top-edge:size,bottom-edge:0pt)
  set par(leading:18pt - size,spacing:18pt - size,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(font:hf,size:size,weight:"bold")
  show heading:set block(above:10pt,below:5pt,sticky:true)
  set figure(gap:7pt)
  show figure.caption:set text(size:size)
  show figure.caption:set par(leading:3pt,spacing:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:3pt)
  let starts=(<s22-start-a>,<s22-start-b>,<s22-start-c>)
  let ends=(<s22-end-a>,<s22-end-b>,<s22-end-c>)
  let titles=(bi([１　研究目的、研究方法など],[1. Research Objectives, Research Method, etc.]),bi([２　応募者の研究遂行能力及び研究環境],[2. Applicant’s Ability to Conduct the Research and the Research Environment]),bi([３　人権の保護及び法令等の遵守への対応（公募要領参照）],[3. Issues Relevant to the Protection of Human Right and Compliance with Laws and Regulations]))
  let continued=(bi([【１　研究目的、研究方法など（つづき）】],[1. Research Objectives, Research Method, etc. (continued from the previous page)]),bi([【２　応募者の研究遂行能力及び研究環境（つづき）】],[2. Applicant’s Ability to Conduct the Research and the Research Environment (continued from the previous page)]),[])
  set page(paper:"a4",margin:(x:25mm,y:20mm),header:context{
    let p=here().page()
    let index=range(3).filter(i=>{let found=query(starts.at(i));found.len() > 0 and found.first().location().page() <= p}).last(default:0)
    let first=query(starts.at(index)).first(default:none)
    let sub=if first==none{1}else{p - first.location().page()+1}
    set par(spacing:0pt,leading:0pt)
    block(width:100%,height:36pt,{
      if p==1{place(top+left,dx:-43pt,dy:4pt,text(font:font,size:bi(11pt,10.5pt),bi([様式Ｓ－２２ 研究計画調書（添付ファイル項目）],[Form S-22: Research Proposal Document (forms to be uploaded)])))}
      place(top+right,dy:20pt,text(font:hf,size:bi(10.5pt,12pt),weight:"bold",[#bi([研究活動スタート支援],[Grant-in-Aid for Research Activity Start-up]) #p]))
      if sub > 1 and index < 2{place(top+left,dy:39pt,text(font:hf,size:10pt,continued.at(index)))}
    })
  })
  let fixed(i)=block(width:100%,stroke:1.2pt,inset:(x:5pt,y:4pt),above:4pt,below:8pt,{
    set text(font:font,size:if ja{8pt}else{if i==1{10pt}else{9pt}})
    set par(first-line-indent:0pt,leading:if ja{4pt}else{2pt},spacing:0pt)
    let lines=if ja{instructions-ja.at(i)}else{instructions-en.at(i)}
    for (n,line) in lines.enumerate() {if n > 0 {linebreak()};text(line)}
  })
  let label-line(x)=block(above:8pt,below:5pt,sticky:true,text(font:hf,weight:"bold",x))
  let caps=(3,2,1)
  for i in range(3){
    [#metadata(i)#starts.at(i)]
    block(above:0pt,below:3pt,sticky:true,text(font:hf,size:bi(11pt,12pt),weight:"bold",titles.at(i)))
    if i==2 and not ja {block(above:0pt,below:3pt,[(cf. Application Procedures for Grants-in-Aid for Scientific Research)])}
    fixed(i)
    if i==0{
      label-line(bi([（概要）],[[SUMMARY]]))
      if has("abstract"){s("abstract")}else{v(45pt)}
      label-line(bi([（本文）],[[MAIN TEXT]]))
      s("body")
      if has("bib_manual") or has("bibliography") or slots.at("bib_entries",default:()).len() > 0{render-bib(slots.bibliography,size:size,leading:3pt,entry-spacing:5pt)}
    }else if i==1{
      label-line(bi([（１）これまでの研究活動],[(1) Hitherto research activities]))
      s("research-capability")
      label-line(bi([（２）研究環境],[(2) Research environments]))
      s("research-environment")
    }else{s("ethics")}
    [#metadata(i)#ends.at(i)]
    context{
      let a=query(starts.at(i)).first().location().page()
      let b=query(ends.at(i)).first().location().page()
      for j in range(calc.max(0,caps.at(i) - (b - a + 1))){pagebreak(weak:false)}
      if i < 2 {pagebreak(weak:false)}
    }
  }
}
