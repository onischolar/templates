#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let ja-variants=("general":("name":"学術変革（Ａ）（公募）","form":"様式Ｓ－７４ 研究計画調書（添付ファイル項目）","sections":(("title":"１　研究目的、研究方法など","slot":"body","pages":5,"ins":("本研究の目的と方法などについて記述すること。記述に当たっては、「公募要領に示された公募研究の内容」（公募要領を","参照）を踏まえること。","冒頭にその概要を簡潔にまとめて記述し、本文には、(1)本研究の学術的背景や本研究の着想に至った経緯、研究課題の核心","をなす学術的「問い」、(2)本研究の目的及び学術的独自性と創造性、(3)関連する国内外の研究動向と本研究の位置づけ、(4)","本研究で何をどのように、どこまで明らかにしようとするのか、(5)本研究により、どのような点で当該研究領域の推進に貢献","できるか、(6)本研究の目的を達成するための準備状況について具体的かつ明確に記述すること（５頁以内）。",)),("title":"２　応募者の研究遂行能力及び研究環境","slot":"research-capability","pages":2,"ins":("応募者の研究計画の実行可能性を示すため、(1)これまでの研究活動（主要な研究業績を含む）、(2)研究環境（研究遂行に必","要な研究施設・設備・研究資料等を含む）について記述すること（２頁以内）。","「(1)これまでの研究活動」の記述には、研究計画に関連した国際的な取組（国際共同研究の実施歴や海外機関での研究歴","等）がある場合には必要に応じてその内容を含めること。また、研究活動を中断していた期間がある場合は、その説明などを","含めてもよい。",)),("title":"３　人権の保護及び法令等の遵守への対応（公募要領参照）","slot":"ethics","pages":1,"ins":("本研究を遂行するに当たって、相手方の同意・協力を必要とする研究、個人情報の取扱いの配慮を必要とする研究、生命倫","理・安全対策に対する取組を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）に基づ","く手続が必要な研究が含まれている場合、講じる対策と措置を記述すること（１頁以内）。","個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、提供を受けた試料の使用、ヒト","遺伝子解析研究、遺伝子組換え実験、動物実験など、研究機関内外の倫理委員会等における承認手続が必要となる調査・研","究・実験などが対象となる。","該当しない場合には、その旨記述すること。",)),)))
#let en-variants=("general":("name":"Transformative Research Areas (A) (Publicly Offered Research)","form":"Form S-74: Research Proposal Document (forms to be uploaded)","sections":(("title":"1. Research Objectives, Research Method, etc.","slot":"body","pages":5,"ins":("Describe the objectives and methods, etc. of the proposed research. For the description, take into careful consideration the “Details of","the Publicly Offered Research” shown in Attached Table 1.","A succinct summary of the research proposal should be given at the beginning. The main text should give descriptions, in","concrete and clear terms, of (1) scientific background of the proposed research, the circumstances leading to the conception of the","proposed research, and the “key scientific question” comprising the core of the research plan, (2) the purpose, scientific originality,","and creativity of the research project, (3) domestic and overseas trends related to the proposed research and the positioning of this","research in the relevant field, (4) what will be elucidated, and to what extent and how will it be pursued during the research period, (5)","in what ways your research will contribute to the advancement of the research area concerned, and (6) preparation status towards","achievement of the purpose of the research project.(within 5 pages).",)),("title":"2. Applicant’s Ability to Conduct the Research and the Research Environment","slot":"research-capability","pages":2,"ins":("Descriptions of (1) applicant’s hitherto research activities (including main research achievements), and (2) research environments","including research facilities and equipment, research materials, etc. relevant to the conduct of the proposed research should be given","to show the feasibility of the research plan by the applicant (within 2 pages).","If the applicant has conducted any international efforts related to his/her research plan (such as his/her records of joint international","research and research history in overseas institutions), they should be included as necessary in “(1) applicant’s hitherto research","activities”. Also, if the applicant has taken leave of absence from research activity for some period, (e.g. due to maternity and/or","child-care), he/she may choose to write about it therein.",)),("title":"3. Issues Relevant to the Protection of Human Rights and Compliance with Laws and Regulations","slot":"ethics","pages":1,"ins":("(cf. Application Procedures for Grants-in-Aid for Scientific Research)","In case the proposed research involves such issues that require obtaining consent and/or cooperation of the third","party, consideration in handling of personal information, or actions related bioethics and/or biosafety (including the","laws and regulations and the guidelines in the country/region(s) where the joint international research is to be conducted), the","planned measures and actions for these issues should be stated (within 1 page).","This applies to research activities that would require approval by an internal or external ethical jury, such as","research involving questionnaire surveys, interviews and/or behavior surveys (including personal histories and images)","including personal information, handling of donated specimens, human genome analysis, recombinant DNA, and","experimentation with animals.","If the proposed research does not fall under such categories, enter “N/A (not applicable)”.",)),)))
#let default-scheme="general"
#let form-dx=-43pt
#let narrow-english=true
#let top-margin=23.5mm
#let left-margin=25mm
#let right-margin=25mm
#let bottom-margin=20mm
#let form-offset=13pt
#let category-offset=29pt
#let continued-offset=43pt
#let every-form-header=false
#let continuation-header=true
#let page-start=1
#let applicant-footer=false
#let show-project-title=false

#let oni-template(meta:(:),slots:(:))={ 
  show: oni-academic-defaults
  show: oni-figures
  let ja=meta.lang_code=="ja"
  let get(k,d:"")=meta.at(k,default:d)
  let selected=get("scheme",d:default-scheme)
  let group=(if ja or en-variants==none {ja-variants}else{en-variants}).at(selected)
  let sections=group.at("sections")
  let lang-font=if ja{zh-serif}else{latin-serif}
  let hfont=if ja{zh-sans}else{latin-serif}
  let size=if ja{11pt}else{10pt}
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let marker(i)=label("official-section-"+str(i))
  let endmarker(i)=label("official-end-"+str(i))
  set document(title:if has(get("title")){get("title")}else{group.at("name")},author:())
  set text(lang:if ja{"ja"}else{"en"},font:lang-font,size:size,top-edge:size,bottom-edge:0pt)
  set par(leading:18pt - size,spacing:18pt - size,first-line-indent:0pt)
  set page(paper:"a4",margin:(top:top-margin,left:if narrow-english and not ja{20mm}else{left-margin},right:if narrow-english and not ja{20mm}else{right-margin},bottom:bottom-margin),
    header:context{
      let p=here().page()
      let current=range(sections.len()).filter(i=>{let el=query(marker(i));el.len() > 0 and el.first().location().page() <= p}).last(default:0)
      let first=query(marker(current)).first(default:none)
      let sub=if first==none{1}else{p - first.location().page() + 1}
      set par(leading:2pt,spacing:0pt)
      block(width:100%,height:42pt,{
        if applicant-footer {if p==1{place(top+right,dy:form-offset,text(font:lang-font,size:10pt,group.at("form")))}}else if p==1 or every-form-header{place(top+left,dx:form-dx,dy:form-offset,text(font:lang-font,size:10pt,group.at("form")))}
        if not applicant-footer {let p-label=if group.at("label-a",default:false) and current >= 2{[8－（#str(sub + if current == 3{2}else{0})）]}else{str(p + page-start - 1)};place(top+right,dy:category-offset,box(width:100%,align(right,text(font:hfont,weight:"bold",size:10pt,[#group.at("name") #p-label]))))}
        if sub > 1 and continuation-header{
          place(top+left,dy:continued-offset,box(width:100%,text(font:hfont,size:8.5pt,[#sections.at(current).at("title") #if ja{[（つづき）]}else{[(continued)]}])))
        }
      })
    },
    footer:if applicant-footer {context {
      set text(size:10pt)
      block(width:100%,height:15pt,{place(top+center,text("－"+str(here().page() + page-start - 1)+"－"));place(top+right,box(width:40%,[申請者登録名　#get("applicant")]))})
    }}else{none})
  set heading(numbering:"1.1")
  show heading:set text(font:hfont,size:size,weight:"bold")
  show heading:set block(above:9pt,below:5pt,sticky:true)
  set figure(gap:7pt)
  show figure.caption:set text(size:size)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:3pt)
  let bib()=if has(s("bib_manual")) or has(s("bibliography")) or slots.at("bib_entries",default:()).len() > 0{
    render-bib(slots.bibliography,size:size,leading:4pt,entry-spacing:5pt)
  }
  for i in range(sections.len()){
    let section=sections.at(i)
    [#metadata(i)#marker(i)]
    block(width:100%,sticky:true,above:0pt,below:4pt,text(font:hfont,weight:"bold",size:size,section.at("title")))
    if section.at("ins").len() > 0{
      block(width:100%,stroke:0.9pt,inset:(x:4pt,y:4pt),below:9pt,{
        set text(font:lang-font,size:if ja{8pt}else{9pt},top-edge:.9em,bottom-edge:.2em)
        set par(first-line-indent:0pt,leading:if ja{3pt}else{2pt},spacing:0pt)
        text(section.at("ins").join(if ja{""}else{" "}))
      })
    }
    if show-project-title and i==0 and has(get("title")){[研究課題名：#get("title")]}
    if has(s("abstract")) and section.at("slot")=="body" and not sections.any(t=>t.at("slot")=="abstract"){block(above:6pt,below:6pt,sticky:true,text(weight:"bold",if ja{[（概要）]}else{[[SUMMARY]]}));s("abstract");block(above:8pt,below:5pt,sticky:true,text(weight:"bold",if ja{[（本文）]}else{[[MAIN TEXT]]}))}
    s(section.at("slot"))
    if section.at("slot")=="body"{bib()}
    [#metadata(i)#endmarker(i)]
    context{
      let a=query(marker(i)).first().location().page()
      let b=query(endmarker(i)).first().location().page()
      for j in range(calc.max(0,section.at("pages")-(b - a + 1))){pagebreak(weak:false)}
      if i < sections.len() - 1{pagebreak(weak:false)}
    }
  }
}
