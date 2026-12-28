#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let en-name=if named{m("author_en")}else{""}
  let advisor=if named{m("advisor")}else{""}
  let en-advisor=if named{m("advisor_en")}else{""}
  let doctor=m("degree",d:"master")=="doctor"
  let deg=if doctor{"博士"}else{"碩士"}
  let title-en=m("title_en")
  let dt=m("publication_date").split("-")
  let valid=dt.len()==2 and dt.first().match(regex("^[0-9]{4}$"))!=none and dt.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let roc=if valid{[中華民國 #str(int(dt.first()) - 1911) 年 #str(int(dt.last())) 月]}else{m("publication_date")}
  let western=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dt.last()) - 1) #dt.first()]}else{m("publication_date")}
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let works=("abstract","abstract-en","body","acknowledgements","approval","appendix","bibliography","bib_manual","abbreviations","vita").any(k=>has(s(k)))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set text(font:("Times New Roman",)+zh-serif,lang:"zh",region:"TW",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:3pt,spacing:3pt,first-line-indent:(amount:2em,all:true),justify:false)
  let center-line(c,size:12pt,font:zh-serif,bold:false)=block(width:100%,align(center,{
    set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:6pt,spacing:5pt,justify:false)
    c
  }))
  let zh-title(c,size:20pt)=center-line(c,size:size,font:zh-kai,bold:true)
  let en-line(c,size:14pt,bold:false)=center-line(c,size:size,font:("Times New Roman",)+latin-serif,bold:bold)
  let front(t,b,listed:true,size:20pt,font:zh-kai)={
    next()
    show heading:set text(font:font,size:size,weight:"bold")
    show heading:set block(width:100%,above:0pt,below:16pt,sticky:true)
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  show heading.where(level:5):set text(size:12pt,weight:"regular")
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let footer(num)=context align(center,text(size:10pt,counter(page).display(num)))
  let front-font=zh-serif
  let front-size=14pt
  let ack-label=[誌謝]
  let toc-label=[目次]
  let tables-label=[表目次]
  let figures-label=[圖目次]
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  set page(paper:"a4",margin:30mm,numbering:none,background:align(center+horizon,image("watermark.jpg",width:54mm,alt:"國立臺中科技大學浮水印")))
  {
    v(12mm)
    zh-title([國立臺中科技大學],size:24pt)
    if has(m("department")){zh-title(m("department"),size:24pt)}
    zh-title([#deg#h(0pt)論文],size:22pt)
    v(.8fr)
    zh-title(meta.title,size:24pt)
    if has(title-en){en-line(title-en,size:20pt,bold:true)}
    v(1.4fr)
    if has(advisor) or has(en-advisor){center-line([指導教授：#advisor #en-advisor],size:14pt,font:zh-kai)}
    if has(name) or has(en-name){center-line([研究生：#name #en-name],size:14pt,font:zh-kai)}
    v(22mm)
    if has(roc){zh-title(roc,size:16pt)}
    v(8mm)
  }
  if works{
    next()
    center-line(meta.title,size:15pt,font:zh-kai,bold:true)
    if has(title-en){en-line(title-en,size:12pt)}
    v(12pt)
    if has(advisor) or has(en-advisor){center-line([指導教授：#advisor #en-advisor],size:13pt,font:zh-kai)}
    if has(name) or has(en-name){center-line([研究生：#name #en-name],size:13pt,font:zh-kai)}
    v(.6fr)
    center-line([國立臺中科技大學],size:14pt,font:zh-kai,bold:true)
    if has(m("department")){center-line(m("department"),size:14pt,font:zh-kai)}
    center-line([#deg#h(0pt)論文],size:14pt,font:zh-kai)
    v(14pt)
    en-line(if doctor{[A Dissertation]}else{[A Thesis]})
    en-line([Submitted to])
    if has(m("department_en")){en-line(m("department_en"))}
    en-line([National Taichung University of Science and Technology])
    if has(m("degree_en")){en-line([in Partial Fulfillment of the Requirements]);en-line([for the Degree of]);en-line(m("degree_en"))}
    v(.7fr)
    if has(western){en-line(western)}
    en-line([Taichung, Taiwan, Republic of China])
    if has(roc){center-line(roc,size:14pt,font:zh-kai)}
    v(15mm)
    if named and has(s("approval")){next();s("approval")}
    else if named and has(name) and has(m("committee")){
      next()
      zh-title([國立臺中科技大學博(碩)士學位考試委員會審定書],size:16pt)
      v(12pt)
      set text(font:zh-kai,size:14pt,weight:"bold")
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      if has(m("department")){m("department");parbreak()}
      [論文題目：#meta.title]
      parbreak()
      [研究生：#name]
      parbreak()
      [本論文業經學位考試委員會審議，符合#deg#h(0pt)論文標準，特此證明。]
      v(12pt)
      [學位考試委員會]
      v(12pt)
      for (i,n) in m("committee").split(";").filter(x=>has(x)).enumerate(){
        grid(columns:(45mm,1fr),if i==0{[委員兼召集人：]}else{[委 員：]},[#n #h(1fr) #line(length:55mm)])
        v(24pt)
      }
      if has(advisor){[指導教授：#advisor #h(1fr) #line(length:55mm)];v(24pt)}
      if has(m("chair")){[系所主管：#m("chair") #h(1fr) #line(length:55mm)]}
      if has(m("approval_date")){v(18pt);center-line(m("approval_date"),size:14pt,font:zh-kai)}
    }
    next()
    set page(numbering:"i",footer:footer("i"),footer-descent:6.5mm)
    counter(page).update(1)
    if has(s("abstract")){
      center-line(meta.title,size:14pt)
      v(12pt)
      if has(name) or has(advisor){
        block(width:100%,grid(columns:(1fr,1fr),column-gutter:12pt,align:left, [學生：#name],[指導教授：#advisor]))
      }
      v(20pt)
      center-line([國立臺中科技大學#m("department")],size:14pt)
      v(12pt)
      {
        show heading:set align(center)
        show heading:set text(size:14pt,weight:"bold")
        heading(level:1,numbering:none,[摘要])
      }
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();block([關鍵詞：#meta.keywords_list.join("、")],above:6pt)}
    }
    if has(s("abstract-en")){
      next()
      set text(font:("Times New Roman",)+latin-serif,lang:"en")
      if has(title-en){en-line(title-en,size:14pt)}
      v(12pt)
      if has(en-name) or has(en-advisor){
        block(width:100%,grid(columns:(1fr,1fr),column-gutter:12pt,align:left,[Student: #en-name],[Advisors: #en-advisor]))
      }
      v(20pt)
      if has(m("department_en")){en-line(m("department_en"),size:14pt)}
      en-line([National Taichung University of Science and Technology],size:14pt)
      v(12pt)
      {
        show heading:set align(center)
        show heading:set text(size:14pt,weight:"bold")
        heading(level:1,numbering:none,[ABSTRACT])
      }
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();block([Keywords: #meta.keywords_en_list.join(", ")],above:6pt)}
    }
    if has(s("acknowledgements")) and named{front(ack-label,s("acknowledgements"),size:front-size,font:front-font)}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front(toc-label,{
          set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
          show outline.entry:set text(size:13pt,weight:"regular")
          show outline.entry.where(level:2):set text(size:11pt)
          show outline.entry.where(level:3):set text(size:11pt)
          outline(title:none,depth:3,indent:1em)
        },size:front-size,font:front-font)
      }
      for (label,kind) in ((tables-label,table),(figures-label,image)){
        if query(figure.where(kind:kind)).len()>0{
          front(label,{
            set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
            outline(title:none,target:figure.where(kind:kind),indent:1em)
          },size:front-size,font:front-font)
        }
      }
    }
    if has(s("abbreviations")){front([符號說明],s("abbreviations"),size:front-size,font:front-font)}
    next()
    set page(numbering:"1",footer:footer("1"),footer-descent:6.5mm)
    counter(page).update(1)
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{[第#numbering("一",a.first())章]}
      else if a.len()==2{[第#numbering("一",a.last())節]}else{numbering("1-1",..a)}
    })
    show heading.where(level:1):h=>{
      if h.numbering==none{h}else{
        let n=counter(heading).at(h.location()).first()
        next()
        block(width:100%,above:0pt,below:12pt,sticky:true,align(center,[第#numbering("一",n)章 #h.body]))
      }
    }
    s("body")
    if has(s("bibliography")) or has(s("bib_manual")){
      front([參考文獻],{
        if has(s("bibliography")){render-bib(s("bibliography"),hanging-indent:2em,leading:6pt,entry-spacing:6pt)}else{s("bib_manual")}
      },size:front-size,font:front-font)
    }
    if has(s("appendix")){
      let app=s("appendix")
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[附錄#numbering("一",n.pos().first())]}else{numbering("1.1",..n.pos())},supplement:[節])
      show heading.where(level:1):h=>{
        next()
        let n=counter(heading).at(h.location()).first()
        block(width:100%,above:0pt,below:12pt,sticky:true,align(center,[附錄#numbering("一",n) #h.body]))
      }
      show heading.where(level:2):set heading(supplement:[節])
      show heading.where(level:3):set heading(supplement:[節])
      let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附錄 " + numbering("一",ns.first()) + " " }
      else { numbering("1.1",..ns) + " " }
    },supplement:[節])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附錄]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
      render-appendix(app)
    }
    if has(s("vita")) and named{front([自傳],s("vita"),size:front-size,font:front-font)}
  }
}
