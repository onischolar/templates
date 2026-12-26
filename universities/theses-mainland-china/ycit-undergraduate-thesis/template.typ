#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let c(k)=slots.at(k,default:none)
  let p(k)=c(k) not in (none,[],[ ])
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let kind=g("work_type")
  let work=if kind=="design"{[毕业设计说明书]}else if kind=="report"{[毕业设计报告]}else{[毕业论文]}
  let art=g("discipline")=="humanities"
  let title=g("title")
  let year=g("year")
  let duplex=g("print_mode")=="double"
  let continuation(page,last)=if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      [续表 #numbering(f.numbering,..f.counter.at(f.location()))]
    }
  }}
  show: oni-academic-defaults.with(continued:continuation)
  set document(author:names,title:title)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,left:28mm,right:28mm))
  if not meta.is_blind{
    set page(..paper,numbering:none,header:none,footer:none)
    {
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      align(center,{
        v(66pt)
        image("assets/wordmark.png",width:66.7mm,alt:"盐城工学院")
        v(34pt)
        text(work,font:zh-serif,size:25pt)
        v(16pt)
        block(width:100%,{
          set text(size:30pt,font:zh-serif)
          set par(leading:9pt,spacing:9pt)
          title
        })
        v(1fr)
        block(width:87mm,{
          set text(size:14pt,font:zh-serif)
          set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
          let rows=(
            ([专　　业],g("major")),
            ([学生姓名],names.join("、")),
            ([班　　级],g("class_name")),
            ([学　　号],g("student_id")),
            ([指导教师],g("supervisor")),
            ([完成日期],g("date")),
          )
          grid(columns:(21mm,1fr),row-gutter:11pt,column-gutter:2mm,align:(left+top,left+top),
            ..rows.map(((k,v))=>(k,block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2pt),if v==""{box(height:15pt)}else{[#v]}))).flatten())
        })
        v(34mm)
      })
    }
    pagebreak(weak:true)
  }
  let heading-line(t,face:zh-sans,fs:16pt)=block(width:100%,above:18pt,below:18pt,sticky:true,{
    set text(font:face,size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,t)
  })
  let header-text=[盐城工学院本科生#work#if year!=""{h(.8em);str(year)}]
  let header(t)=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,t)
  })
  let footer=context{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt)
    align(if not duplex{center}else if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1"))
  }
  set page(paper:"a4",numbering:"1",header:header(header-text),footer:footer,
    margin:(top:33mm,bottom:25.4mm,left:31.7mm,right:31.7mm))
  counter(page).update(1)
  if p("abstract"){
    if title!=""{heading-line(title)}
    {
      set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:true)
      [#text(font:zh-sans,size:14pt,weight:"bold")[摘　要：]#c("abstract")]
      if meta.keywords_list.len()>0{
        v(12pt)
        [#text(font:zh-sans,size:14pt,weight:"bold")[关键词：]#meta.keywords_list.join("；")]
      }
    }
    pagebreak(weak:true)
  }
  if p("abstract-en"){
    if g("title_en")!=""{heading-line(g("title_en"),face:latin-serif)}
    {
      set text(font:latin-serif)
      set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:true)
      [#text(size:14pt,weight:"bold")[Abstract: ]#c("abstract-en")]
      if meta.at("keywords_en_list",default:()).len()>0{
        v(12pt)
        [#text(size:14pt,weight:"bold")[Key words: ]#meta.at("keywords_en_list",default:()).join("; ")]
      }
    }
    pagebreak(weak:true)
  }
  set page(..paper,header:context header(if calc.odd(counter(page).get().first()){header-text}else if title!=""{title}else{header-text}),footer:footer,numbering:"1")
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  if nodes(slots.body).any(x=>x.func()==heading) or p("bibliography") or p("appendix"){
    heading-line([目　　录])
    {
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      outline(title:none,depth:4,indent:1em)
    }
    pagebreak(weak:true)
  }
  let numer(..n)={
    let a=n.pos()
    let last=a.last()
    if art{
      if a.len()==1{[#numbering("一",last)、]}
      else if a.len()==2{if last<=10{str.from-unicode(0x3220 + last - 1)}else{[（#numbering("一",last)）]}}
      else if a.len()==3{[#last、]}
      else if a.len()==4{numbering("1）",last)}
      else if a.len()==5{numbering("①",last)}
      else{numbering("a.",last)}
    }else if a.len()<=4{numbering("1.1.1.1",..a)}
    else if a.len()==5{numbering("a)",last)}
    else{numbering("A.",last)}
  }
  set heading(numbering:numer)
  let reset-floats()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
  }
  show heading:h=>{
    if h.level==1{reset-floats()}
    let fs=if h.numbering==none{16pt}else if h.level==1{14pt}else{12pt}
    set text(font:if h.level<=2 or h.numbering==none{zh-sans}else{zh-serif},size:fs,weight:if h.level<=3 or h.numbering==none{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:calc.max(4pt,18pt-fs),spacing:calc.max(4pt,18pt-fs))
    block(width:100%,above:if h.level==1{18pt}else{9pt},below:if h.level==1{18pt}else{9pt},sticky:true,
      if h.numbering==none{align(center,h)}else if art{pad(left:24pt,h)}else{align(left,h)})
  }
  set figure(numbering:n=>[#counter(heading).get().first()—#n],gap:7pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first()—#n)],supplement:[式])
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  slots.body
  if p("bibliography") or p("bib_manual"){
    pagebreak(weak:true)
    heading([参考文献],numbering:none)
    {
      set text(size:10.5pt)
      if slots.bib_entries.len()>0{
        if p("bib_manual"){c("bib_manual")}
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:7.5pt,entry-spacing:7.5pt)
      }else if p("bibliography"){
        render-bib(c("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
      }else if p("bib_manual"){c("bib_manual")}
    }
  }
  if p("acknowledgements") and not meta.is_blind{
    heading([致　　谢],numbering:none)
    c("acknowledgements")
  }
  if p("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{[附录 #numbering("A",a.first())]}else{numbering("A.1",..a)}
    })
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first())—#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())—#n)])
    if not nodes(c("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    c("appendix")
  }
}
