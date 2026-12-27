#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let ja-variants=("general":("name":"奨励研究","form":"様式Ｓ－３１ 研究計画調書（添付ファイル項目）","sections":(("title":"１　研究目的、研究方法など　※１頁以内で記述すること。","slot":"body","pages":1,"ins":("本研究計画調書は「令和９(2027)年度奨励研究審査区分表（公募要領参照）」の審査区分で審査される。記述に当たっては、","「科学研究費助成事業における審査及び評価に関する規程」（公募要領参照）を参考にすること。","以下の①～③について簡明に記述すること。","① 本研究種目の目的（教育的・社会的意義を有する研究への助成）に留意し、どのような背景（本研究を応募するに当たり、","着想に至った経緯等）、問題意識で、研究期間（１年）で何をどのように、どこまで明らかにしようとするのか、本研究の特","色と意義が分かるように研究目的、研究計画・方法を記述すること。","② これまでに本研究計画に関連する研究を行っている場合には、その過程や準備状況と実行可能性（研究計画の実施をサポー","トする研究指導者、研究協力者がいる場合はその内容等を含む）を記述すること。","③ 企業の職員については、商品・役務の開発・販売等を直接の目的とする研究（市場動向調査を含む。）及び業として行う受","託研究との相違点についても記述すること。",)),("title":"２　これまでの研究活動及びその成果　※１頁以内で記述すること。","slot":"research-capability","pages":1,"ins":("た、研究計画に関連した国際的な取組（国際共同研究の実施歴や海外機関での研究歴等）がある場合には必要に応じてその内容","を含めること。","なお、過去５年以内に奨励研究の交付を受けて行った研究課題がある場合には、当該研究課題の「交付年度」「課題番号」「研","究課題名」「交付決定額」「研究概要（今回の応募との関連性や相違点等の記述も含む）」について記述すること。（複数課題があ","る場合は、それぞれ記述すること。）",)),)))
#let en-variants=none
#let default-scheme="general"
#let form-dx=-39pt
#let narrow-english=false
#let top-margin=21mm
#let left-margin=25mm
#let right-margin=25mm
#let bottom-margin=20mm
#let form-offset=12pt
#let category-offset=29pt
#let continued-offset=42pt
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
