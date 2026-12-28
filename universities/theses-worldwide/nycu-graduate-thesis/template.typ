#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=g("degree-type",d:"master")=="doctor"
  let zh-degree=if doctor{"博士論文"}else{"碩士論文"}
  let en-degree=if doctor{"Doctoral Dissertation"}else{"Master’s Thesis"}
  let printing=g("output-mode",d:"electronic")=="print"
  let named=not meta.is_blind
  let primary=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let trans=if named{g("author-translation")}else{""}
  let zh-name=if en{trans}else{primary}
  let en-name=if en{primary}else{trans}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let zh-advisor=if named{if en{g("advisor-translation")}else{g("advisor")}}else{""}
  let en-advisor=if named{if en{g("advisor")}else{g("advisor-translation")}}else{""}
  let zh-dept=if en{g("department-translation")}else{g("department")}
  let en-dept=if en{g("department")}else{g("department-translation")}
  let zh-title=if en{g("title-translation")}else{meta.title}
  let en-title=if en{meta.title}else{g("title-translation")}
  let roman=if en{"i"}else{"i"}
  let fs=12pt
  let lead=8.7pt
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let zh(c,kind:"serif")=oni-passage("zh-TW",c,kind:kind)
  let text-en(c)={set text(font:latin-serif,lang:"en");c}
  let center-line(c,size:12pt,bold:false)=block(width:100%,align(center,{
    set text(size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c
  }))
  let clean(c)={set par(first-line-indent:0pt,leading:single,spacing:single,justify:false);c}
  set document(title:meta.title,author:())
  set text(font:if en{latin-serif}else{zh-serif},size:fs,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:2em,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set page(paper:"a4",margin:(top:30mm,bottom:30mm,left:30mm,right:20mm),numbering:none)
  // Current Attachment 1 bilingual cover, all lines centered.
  zh(center-line([國立陽明交通大學],size:18pt),kind:"emph")
  zh(center-line(zh-dept,size:18pt),kind:"emph")
  zh(center-line(zh-degree,size:18pt),kind:"emph")
  v(1fr)
  text-en(center-line(en-dept,size:14pt))
  text-en(center-line([National Yang Ming Chiao Tung University],size:16pt))
  text-en(center-line(en-degree,size:16pt))
  v(1fr)
  zh(center-line(zh-title,size:18pt),kind:"emph")
  text-en(center-line(en-title,size:18pt))
  v(1fr)
  if named{
    zh(center-line([研究生：#zh-name#if has(en-name){[（#en-name）]}],size:18pt),kind:"emph")
    v(11mm)
    zh(center-line([指導教授：#zh-advisor#if has(en-advisor){[（#en-advisor）]}],size:18pt),kind:"emph")
  }
  v(1fr)
  zh(center-line(g("submission-roc"),size:16pt),kind:"emph")
  text-en(center-line(g("submission-en"),size:16pt))
  next()
  set page(margin:(top:20mm,bottom:20mm,left:30mm,right:20mm),numbering:none)
  // Current Attachment 2 title page, centered Chinese and English institutional statement.
  zh(center-line(zh-title,size:18pt),kind:"emph")
  text-en(center-line(en-title,size:18pt))
  v(10mm)
  if named{
    clean(grid(columns:(1fr,1fr),align:left+top,column-gutter:10mm,row-gutter:7pt,
      zh(text(size:14pt,[研 究 生：#zh-name]),kind:"emph"),text(size:14pt,[Student: #en-name]),
      zh(text(size:14pt,[指導教授：#zh-advisor]),kind:"emph"),text(size:14pt,[Advisor: #en-advisor])))
  }
  v(1fr)
  zh(center-line([國立陽明交通大學],size:14pt),kind:"emph")
  zh(center-line(zh-dept,size:14pt),kind:"emph")
  zh(center-line(zh-degree,size:14pt),kind:"emph")
  v(1fr)
  text-en(center-line(clean(text(size:14pt,[
    A #if doctor{[Dissertation]}else{[Thesis]}#linebreak()
    Submitted to #en-dept#linebreak()
    #g("college-en")#linebreak()
    National Yang Ming Chiao Tung University#linebreak()
    in Partial Fulfillment of the Requirements#linebreak()
    for the Degree of#linebreak()
    #if doctor{[Doctor]}else{[Master]} of #g("degree-field")#linebreak()
    in#linebreak()
    #g("study-field")
  ])),size:14pt))
  v(1fr)
  text-en(center-line([#g("submission-en")#linebreak()Taiwan, Republic of China],size:14pt))
  v(8mm)
  zh(center-line(g("submission-roc"),size:14pt),kind:"emph")
  next()
  set page(margin:(top:25mm,bottom:25mm,left:30mm,right:20mm),numbering:none)
  let signed-slot(k)=if has(s(k)){s(k);next()}
  // The library requires these signed forms separately for electronic upload.
  if named and not printing and ("embargo","recommendation","format-form","coauthor-contribution","submitted-work-declaration").any(k=>has(s(k))) {block(width:100%,above:6pt,below:6pt,if en{[The supplied signed forms are submitted separately from the electronic thesis. Select Printed binding to include them. The doctoral recommendation applies to doctoral dissertations only.]}else{[已填的簽署文件不納入電子論文；請另行繳交，或選「紙本裝訂」輸出。博士推薦相關文件僅適用博士論文。]})}
  if printing and named{
    signed-slot("authorization")
    signed-slot("embargo")
    if doctor{signed-slot("recommendation")}
    if has(s("approval")){signed-slot("approval")}else if has(g("committee")){
      zh(center-line([國立陽明交通大學 #if doctor{[博士]}else{[碩士]}學位論文審定同意書],size:18pt,bold:true),kind:"emph")
      v(9mm)
      zh([#zh-dept　#zh-name 君])
      parbreak()
      zh([所提之論文])
      parbreak()
      zh([題目：（中文） #zh-title])
      parbreak()
      text-en([(英文) #en-title])
      parbreak()
      v(8mm)
      zh([經學位考試委員會審查通過，特此證明。])
      parbreak()
      zh([學位考試委員會（簽名）])
      v(9mm)
      let committee=lines(g("committee"))
      zh(clean(grid(columns:(30mm,1fr,40mm),align:left+top,column-gutter:4mm,row-gutter:12mm,
        ..committee.enumerate().map(((i,n))=>(if i==0{[口試委員：]}else{[]},if i==0{[#n（召集人）]}else{n},align(bottom,line(length:40mm,stroke:.5pt)))).flatten()
      )))
      v(9mm)
      zh([論文已完成修改])
      v(6mm)
      zh(clean(grid(columns:(30mm,1fr,40mm),row-gutter:13mm,align:left+top,
        [指導教授],zh-advisor,align(bottom,line(length:40mm,stroke:.5pt)),
        [所長],g("chair"),align(bottom,line(length:40mm,stroke:.5pt))
      )))
      v(1fr)
      zh(center-line(g("approval-date"),size:14pt))
      next()
    }
  }
  let pre-title(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and has(s("acknowledgements")){
    pre-title(if en{[ACKNOWLEDGEMENT]}else{zh([誌謝])},listed:false)
    s("acknowledgements")
    next()
  }
  set page(numbering:roman,number-align:center,footer-descent:5.77mm)
  counter(page).update(1)
  let title-heading(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let zabs=if en{s("abstract-zh")}else{merge-primary("abstract-zh")}
  if has(zabs){
    zh({
      title-heading(zh([中文摘要]))
      zabs
      parbreak()
      let kw=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(kw){clean([#strong[關鍵詞：]#kw])}
    })
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({
      title-heading(if en{[ABSTRACT]}else{[Abstract]})
      eabs
      parbreak()
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{clean([#strong[Keywords:] #keys.join(", ")])}
    })
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[TABLE OF CONTENTS]}else{zh([目錄])})
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if not en and e.body()==[Abstract]{zh([英文摘要])}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:4)
    next()
  }
  let listing(c,target)=context if query(target).len()>0{
    title-heading(c)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,target:target)
    next()
  }
  listing(if en{[LIST OF FIGURES]}else{zh([圖目錄])},figure.where(kind:image,outlined:true))
  listing(if en{[LIST OF TABLES]}else{zh([表目錄])},figure.where(kind:table,outlined:true))
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  let number-by-chapter(n)=[#counter(heading).get().first().#n]
  set figure(numbering:number-by-chapter,gap:lead)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:2):set block(above:6.7pt,below:6.7pt,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{if en{[Chapter #n.first() ]}else{[第#numbering("一",n.first())章　]}}
    else if not en and g("heading-style",d:"decimal")=="chinese"{
      if n.len()==2{[第#numbering("一",n.last())節　]}else{numbering("一、",n.last())}
    }else{numbering("1.1",..n)}
  },supplement:if en{[Chapter]}else{[章]})
  {
    let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
    let groups=()
    let header=none
    let body=()
    let lead-in=()
    let nodes=s("body").at("children",default:(s("body"),))
    let blank(n)=n in ([],[ ]) or n.func()==parbreak
    for e in nodes{
      if top(e){
        let k=body.enumerate().filter(q=>not blank(q.last())).last(default:none)
        let marker=if k!=none and k.last().func()==(context []).func(){body.slice(k.first())}else{()}
        if marker.len()>0{body=body.slice(0,k.first())}
        if header!=none or body.any(x=>not blank(x)){groups.push((header,lead-in,body))}
        header=e
        lead-in=marker
        body=()
      }else{body.push(e)}
    }
    if header!=none or body.len()>0{groups.push((header,lead-in,body))}
    for (i,(hd,markers,content)) in groups.enumerate(){
      if hd!=none{
        if i>0{next()}
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        markers.join()
        hd
      }
      content.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    title-heading(if en{[REFERENCES]}else{zh([參考文獻])})
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,hanging-indent:2em,entry-spacing:lead)}else{clean(s("bib_manual"))}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{if en{[Appendix #numbering("A",ns.pos().first()) ]}else{[附錄 #numbering("A",ns.pos().first())　]}}else{numbering("A.1",..ns.pos())},supplement:if en{[Appendix]}else{[附錄]})
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):hd=>{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      hd
    }
    let a=s("appendix")
    let cs=a.at("children",default:(a,))
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if cs.any(top){
      let i=cs.position(top)
      let prefix=cs.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      cs.at(i)
      prefix.join()
      cs.slice(i+1).join()
    }else{heading(level:1,if en{[Supplementary Data]}else{[補充資料]});a}
  }
  if printing and named{
    next()
    set page(numbering:none)
    signed-slot("format-form")
    signed-slot("coauthor-contribution")
    signed-slot("submitted-work-declaration")
  }
  if printing{
    next()
    set page(numbering:none)
    // Blank physical back cover specified by official attachment; never inserted in electronic export.
    v(1pt)
  }

}
