#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let ja-variants=("a-admin":("name":"学術変革（Ａ）（総括班）","form":"様式Ｓ－72　研究計画調書（総括班）（添付ファイル項目）","sections":(("title":"総括班の目的、計画など","slot":"body","pages":3,"ins":("総括班の目的と計画などについて記述すること。特に次の点について具体的かつ明確に記述すること（３頁以内）。なお、","本計画を研究分担者とともに行う場合は、研究代表者、研究分担者の具体的な役割を記述すること。","1)総括班の研究領域における位置付け・役割を踏まえて、領域設定期間内に、どのように研究領域の推進に貢献しようとす","るのか","2)研究領域全体の研究方針の作成、企画調整、各計画研究及び公募研究との連絡調整、研究領域における研究評価及び成果","の発信等について、計画・方法及び組織体制","3)研究領域における研究支援活動（国際活動支援及び研究領域内で共用される設備・装置の購入、開発、運用又は実験試料","や資材の提供など）について、計画・方法及び組織体制",)),)),"b-admin":("name":"学術変革（Ｂ）（総括班）","form":"様式Ｓ－77　研究計画調書（総括班）（添付ファイル項目）","sections":(("title":"総括班の目的、計画など","slot":"body","pages":1,"ins":("総括班の目的と計画などについて記述すること。特に次の点について具体的かつ明確に記述すること（１頁以内）。なお、","本計画を研究分担者とともに行う場合は、研究代表者、研究分担者の具体的な役割を記述すること。","1)総括班の研究領域における位置付け・役割を踏まえて、領域設定期間内に、どのように研究領域の推進に貢献しようとす","るのか","2)研究領域全体の研究方針の作成、企画調整、各計画研究との連絡調整、研究領域における研究評価及び成果の発信等につ","いて、計画・方法及び組織体制","3)研究領域外の研究者から、本研究領域に対する評価・助言等を受ける体制",)),)),"a-plan":("name":"学術変革（Ａ）（計画）","form":"様式Ｓ－73　研究計画調書（計画研究）（添付ファイル項目）","sections":(("title":"（ａ）研究計画、研究方法など","slot":"body","pages":6,"ins":("本研究の目的と方法などについて記述すること。","冒頭にその概要を簡潔にまとめて記述し、本文には、(1)本研究の学術的背景や本研究の着想に至った経緯、研究課題の核心","をなす学術的「問い」、(2)本研究の目的及び学術的独自性と創造性、(3)関連する国内外の研究動向と本研究の位置づけ、(4)","本研究の研究領域における位置付けや役割を踏まえて、何をどのように、どこまで明らかにして研究領域の推進に貢献しよう","とするのか、(5)本研究の目的を達成するための準備状況、について具体的かつ明確に記述すること（６頁以内）。","本研究を研究分担者とともに行う場合は、研究代表者、研究分担者の具体的な役割を記述すること。",)),("title":"人権の保護及び法令等の遵守への対応（公募要領参照）","slot":"ethics","pages":1,"ins":("本研究を遂行するに当たって、相手方の同意・協力を必要とする研究、個人情報の取扱いの配慮を必要とする研究、生命倫","理・安全対策に対する取組を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）に基づ","く手続が必要な研究が含まれている場合、講じる対策と措置を記述すること（１頁以内）。","個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、提供を受けた試料の使用、ヒト","遺伝子解析研究、遺伝子組換え実験、動物実験など、研究機関内外の倫理委員会等における承認手続が必要となる調査・研","究・実験などが対象となる。","該当しない場合には、その旨記述すること。",)),("title":"（ｂ）研究遂行能力及び研究環境（研究代表者）","slot":"research-capability","pages":2,"ins":("（１）研究代表者のこれまでの研究活動","（２）研究代表者の研究環境","（３）研究組織全体の研究環境",)),("title":"（ｂ）研究遂行能力及び研究環境（研究分担者）","slot":"co-investigator","pages":1,"ins":("（１）研究分担者のこれまでの研究活動","（２）研究分担者の研究環境",)),),"label-a":true),"b-plan":("name":"学術変革（Ｂ）（計画）","form":"様式Ｓ－78　研究計画調書（計画研究）（添付ファイル項目）","sections":(("title":"（ａ）研究計画、研究方法など","slot":"body","pages":4,"ins":("本研究の目的と方法などについて記述すること。","冒頭にその概要を簡潔にまとめて記述し、本文には、(1)本研究の学術的背景や本研究の着想に至った経緯、研究課題の核心","をなす学術的「問い」、(2)本研究の目的及び学術的独自性と創造性、(3)関連する国内外の研究動向と本研究の位置づけ、(4)","本研究の研究領域における位置付けや役割を踏まえて、何をどのように、どこまで明らかにして研究領域の推進に貢献しよう","とするのか、(5)本研究の目的を達成するための準備状況、について具体的かつ明確に記述すること（４頁以内）。","本研究を研究分担者とともに行う場合は、研究代表者、研究分担者の具体的な役割を記述すること。",)),("title":"（ｂ）研究遂行能力及び研究環境","slot":"research-capability","pages":2,"ins":("研究代表者、研究分担者の研究計画の実行可能性を示すため、(1)これまでの研究活動（主要な研究業績を含む）、(2)研究環","境（研究遂行に必要な研究施設・設備・研究資料等を含む）について記述すること（２頁以内）。","「(1)これまでの研究活動」の記述には、研究計画に関連した国際的な取組（国際共同研究の実施歴や海外機関での研究歴","等）がある場合には必要に応じてその内容を含めること。また、研究活動を中断していた期間がある場合には、その説明など","を含めてもよい。",)),("title":"人権の保護及び法令等の遵守への対応（公募要領参照）","slot":"ethics","pages":1,"ins":("本研究を遂行するに当たって、相手方の同意・協力を必要とする研究、個人情報の取扱いの配慮を必要とする研究、生命倫","理・安全対策に対する取組を必要とする研究など指針・法令等（国際共同研究を行う国・地域の指針・法令等を含む）に基づ","く手続が必要な研究が含まれている場合、講じる対策と措置を記述すること（１頁以内）。","個人情報を伴うアンケート調査・インタビュー調査・行動調査（個人履歴・映像を含む）、提供を受けた試料の使用、ヒト","遺伝子解析研究、遺伝子組換え実験、動物実験など、研究機関内外の倫理委員会等における承認手続が必要となる調査・研","究・実験などが対象となる。","該当しない場合には、その旨記述すること。",)),)),"a-co":("name":"学術変革（Ａ）（計画）","form":"様式Ｓ－７３　研究計画調書（計画研究）","sections":(("title":"（ｂ）研究遂行能力及び研究環境（研究分担者）","slot":"body","pages":1,"ins":("（１）研究分担者のこれまでの研究活動","（２）研究分担者の研究環境",)),)))
#let en-variants=("a-admin":("name":"Transformative Research Areas (Ａ) (Administrative Group)","form":"Form S-72: Research Proposal Document (Administrative Group)","sections":(("title":"Administrative Group Objectives, Plans, etc.","slot":"body","pages":3,"ins":("Describe the objectives and plans of the Administrative Group. In particular, details shall be given clearly with a focus","on the following points (within 3 pages). If the proposed research plan involves Co-Investigator(s) (Co-I(s)), a concrete","description of the role-sharing between the Principal Investigator (PI) and the Co-I(s) should be given.","1) In view of the positioning and role of the Administrative Group in the research area, how it intends to contribute","to promoting the research area during the set period of the area;","2)Plans, methods and organizational system for the formulation of research policy for the whole research area,","adjustment of projects, communication and coordination between each planned research and Publicly Offered","Research, assessment of research in the research area, and dissemination of research achievements, etc.","3) Plans, methods and organizational system for research support activities (support for international activities and","purchase, development, and operation of equipment and devices shared in the research area, and provision of","experimental samples and materials, etc.) in the research area.",)),)),"b-admin":("name":"Transformative Research Areas (Ｂ) (Administrative Group)","form":"Form S-77: Research Proposal Document (Administrative Group)","sections":(("title":"Administrative Group Objectives, Plans, etc.","slot":"body","pages":1,"ins":("on the following points (within 1 page). If the proposed research plan involves Co-Investigator(s) (Co-I(s)), a concrete","description of the role-sharing between the Principal Investigator (PI) and the Co-I(s) should be given.","1) In view of the positioning and role of the Administrative Group in the research area, how it intends to contribute","to promoting the research area during the set period of the area.","2)Plans, methods and organizational system for the formulation of research policy for the whole research area,","adjustment of projects, communication and coordination between each planned research, assessment of research in","the research area, and dissemination of research achievements, etc.","3) System to receive review and advice, etc. on the research area from researchers who are not the member of such","research area.",)),)),"a-plan":("name":"Transformative Research Areas (Ａ) (Planned Research)","form":"Form S-73: Research Proposal Document (Planned Research)","sections":(("title":"(a) Research Plan, Research Methods, etc.","slot":"body","pages":6,"ins":("A succinct summary of the research proposal should be given at the beginning. The main text should give descriptions,","in concrete and clear terms, of (1) scientific background of the proposed research, the circumstances leading to the","conception of the proposed research,, and the “key scientific question” comprising the core of the research plan, (2) the","purpose, scientific significance, and originality of the research project, (3) domestic and overseas trends related to the","proposed research and the positioning of this research in the relevant field, (4) in view of the positioning and role of this","research in the research area, what, how, and to what extent it intends to clarify in order to contribute to promoting the","research area and (5) preparation status towards achievement of the purpose of the research project. (within 6 pages).","If the proposed research project involves  Co-Investigator(s) (Co-I(s)), a concrete description of the role-sharing","between the Principal Investigator (PI) and the Co-I(s) should be given.",)),("title":"Issues Relevant to Human Right Protection and Legal Compliance","slot":"ethics","pages":1,"ins":("In case the proposed research involves such issues that require obtaining consent and/or cooperation of the third party,","consideration in handling of personal information, or actions related to bioethics and/or biosafety (including the laws and","regulations and the guidelines in the country/region(s) where the joint international research is to be conducted), the","planned measures and actions for these issues should be stated (within 1 page).","This applies to research activities that would require approval by an internal or external ethical jury, such as research","involving questionnaire surveys, interviews and/or behavior surveys (including personal histories and images) including","personal information, handling of donated specimens, human genome analysis, recombinant DNA, and experimentation","with animals.","If the proposed research does not fall under such categories, enter “N/A (not applicable).”",)),("title":"(b) Ability to Conduct the Research and the Research Environment (Principal Investigator)","slot":"research-capability","pages":2,"ins":("(1) Principal Investigator’s research activities","(2) Research environment of the Principal Investigator","(3) Research environment of the research group",)),("title":"(b) Ability to Conduct the Research and the Research Environment (Co-Investigator)","slot":"co-investigator","pages":1,"ins":("(1) Co-Investigator’s research activities","(2) Co-Investigator’s research environment",)),),"label-a":true),"b-plan":("name":"Transformative Research Areas (Ｂ) (Planned Research)","form":"Form S-78: Research Proposal Document (Planned Research)","sections":(("title":"(a) Research Plan, Research Methods, etc.","slot":"body","pages":4,"ins":("A succinct summary of the research proposal should be given at the beginning. The main text should give descriptions,","in concrete and clear terms, of (1) scientific background of the proposed research, the circumstances leading to the","conception of the proposed research, and the “key scientific question” comprising the core of the research plan, (2) the","purpose, scientific significance, and originality of the research project, (3) domestic and overseas trends related to the","proposed research and the positioning of this research in the relevant field,  (4) in view of the positioning and role of this","research in the research area, what, how, and to what extent it intends to clarify in order to contribute to promoting the","research area ,and (5) preparation status towards achievement of the purpose of the research project. (within 4 pages).","If the proposed research project involves Co-Investigator(s) (Co-I(s)), a concrete description of the role-sharing","between the Principal Investigator (PI) and the Co-I(s) should be given.",)),("title":"(b) Ability to Conduct the Research and the Research Environment","slot":"research-capability","pages":2,"ins":("descriptions of (1) hitherto research activities (including main research achievements), and (2) research environments","including research facilities and equipment, research materials, etc. relevant to the conduct of the proposed research","should be given (within 2 pages).","If the PI or any Co-I(s) has conducted any international efforts related to his/her research plan (such as his/her records","of joint international research and research history in overseas institutions), they should be included as necessary in “(1)","hitherto research activities”. Also, if the PI or any CO-I(s) has taken leave of absence from research activity for some","period, he/she may choose to write about it therein.",)),("title":"Issues Relevant to Human Right Protection and Legal Compliance","slot":"ethics","pages":1,"ins":("In case the proposed research involves such issues that require obtaining consent and/or cooperation of the third party,","consideration in handling of personal information, or actions related to bioethics and/or biosafety (including the laws and","regulations and the guidelines in the country/region(s) where the joint international research is to be conducted), the","planned measures and actions for these issues should be stated (within 1 page).","This applies to research activities that would require approval by an internal or external ethical jury, such as research","involving questionnaire surveys, interviews and/or behavior surveys (including personal histories and images) including","personal information, handling of donated specimens, human genome analysis, recombinant DNA, and experimentation","with animals.","If the proposed research does not fall under such categories, enter “N/A (not applicable).”",)),)),"a-co":("name":"Transformative Research Areas (A) (Planned Research)","form":"Form S-73: Research Proposal Document (Planned Research)","sections":(("title":"(b) Ability to Conduct the Research and the Research Environment (Co-Investigator)","slot":"body","pages":1,"ins":("(1) Co-Investigator’s research activities","(2) Co-Investigator’s research environment",)),)))
#let default-scheme="a-plan"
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
        if not applicant-footer {let p-label=if selected == "a-co" {[8－（#str(p+2)）]}else if group.at("label-a",default:false) and current >= 2{[8－（#str(sub + if current == 3{2}else{0})）]}else{str(p + page-start - 1)};place(top+right,dy:category-offset,box(width:100%,align(right,text(font:hfont,weight:"bold",size:10pt,[#group.at("name") #p-label]))))}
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
