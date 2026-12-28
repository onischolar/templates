#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let chinese=meta.lang.starts-with("zh")
  let degree=if g("degree")=="phd"{"Doctor of Philosophy"}else{"Master of Philosophy"}
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let body=if slots.body.has("children"){slots.body.children}else{(slots.body,)}
  let real=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let heads=body.any(x=>x!=none and x.func()==heading)
  let paper=(paper:"a4",margin:(left:40mm,right:30mm,top:30mm,bottom:30mm),header:none)
  let lead=15.6pt
  let folio(fmt)=context align(center,text(numbering(fmt,counter(page).get().first()),font:latin-serif,size:12pt))
  set document(title:if meta.title==""{"Thesis"}else{meta.title},author:if candidate==""{()}else{(candidate,)})
  show:oni-academic-defaults
  set text(font:if chinese{zh-serif}else{latin-serif},size:12pt,lang:if chinese{"zh"}else{"en"},region:if chinese{"TW"}else{"GB"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(width:100%,sticky:true,above:lead,below:7pt,align(center,p.captions))
      p.body
    }else{
      p.body
      block(width:100%,above:7pt,below:lead,align(center,p.captions))
    }
    if p.note!=none{block(width:100%,above:5pt,p.note)}
    p.footnotes
  })
  page(..paper,numbering:none,footer:none,{
    set align(center)
    set par(leading:6pt,spacing:6pt)
    v(35mm)
    block(width:100%,meta.title)
    v(1fr)
    if not meta.is_blind{
      block(candidate)
      if g("candidate_zh")!=""{block(text(g("candidate_zh"),font:zh-serif))}
    }
    v(14mm)
    [Thesis submitted to the Hong Kong Metropolitan University]
    linebreak()
    [in partial fulfilment of the degree of #degree]
    v(8mm)
    g("date")
    v(5mm)
  })
  let trans(en,zh)=if chinese{zh}else{en}
  let front-title(c,outlined:true)={
    show heading:it=>block(width:100%,sticky:true,below:lead,align(center,text(it.body,weight:"bold",size:14pt)))
    heading(c,numbering:none,outlined:outlined)
  }
  let full= (
    real or has("abstract") or has("supervisor-certificate") or has("student-certificate")
    or has("bibliography")
    or has("appendix")
    or (not meta.is_blind and (has("acknowledgements")))
  )
  if full{
    set page(..paper,footer:folio("i"),footer-descent:12pt,numbering:"i")
    counter(page).update(1)
    if not meta.is_blind and has("supervisor-certificate"){
      front-title(trans([SUPERVISOR'S CERTIFICATE],[指導教授證明]),outlined:false)
      s("supervisor-certificate")
      pagebreak(weak:true)
    }
    if not meta.is_blind and has("student-certificate"){
      front-title(trans([STUDENT'S CERTIFICATE],[研究生聲明]),outlined:false)
      s("student-certificate")
      pagebreak(weak:true)
    }
    if has("abstract"){
      front-title(trans([ABSTRACT],[摘要]))
      s("abstract")
      if meta.keywords_list.len()>0{
        parbreak()
        [#trans([Keywords:],[關鍵詞：]) #meta.keywords_list.join("; ")]
      }
      pagebreak(weak:true)
    }
    if not meta.is_blind and has("acknowledgements"){
      front-title(trans([ACKNOWLEDGEMENTS],[謝辭]))
      s("acknowledgements")
      pagebreak(weak:true)
    }
    if heads{
      front-title(trans([TABLE OF CONTENTS],[目錄]),outlined:false)
      show outline.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
      outline(title:none,depth:2,indent:12pt)
      context{
        if query(figure.where(kind:table)).len()>0{
          pagebreak(weak:true)
          front-title(trans([LIST OF TABLES],[表目錄]))
          outline(title:none,target:figure.where(kind:table),indent:0pt)
        }
        if query(figure.where(kind:image)).len()>0{
          pagebreak(weak:true)
          front-title(trans([LIST OF FIGURES],[圖目錄]))
          outline(title:none,target:figure.where(kind:image),indent:0pt)
        }
      }
    }
    if real{pagebreak(weak:true)}
  }
  set page(..paper,footer:if real{folio("1")}else{none},footer-descent:12pt,numbering:if real{"1"}else{none})
  if real{counter(page).update(1)}
  set par(spacing:lead + (lead + 12pt) / 2)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead + (lead + 12pt) / 2,below:lead)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:lead - 2pt + (lead + 12pt) / 2,below:lead)
  show heading.where(level:1):it=>{
    let n=if it.numbering!=none{counter(heading).display(it.numbering)+h(0.5em)}else{[]}
    block(width:100%,sticky:true,above:lead + (lead + 12pt) / 2,below:lead,n+upper(it.body))
  }
  show heading.where(level:2):it=>{
    let n=if it.numbering!=none{counter(heading).display(it.numbering)+h(0.5em)}else{[]}
    block(width:100%,sticky:true,above:lead + (lead + 12pt) / 2,below:lead,n+upper(it.body))
  }
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  let chapter-number(n)=[#calc.max(1,counter(heading).get().first()).#n]
  show figure.where(kind:image):set figure(numbering:chapter-number)
  show figure.where(kind:table):set figure(numbering:chapter-number)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(numbering:n=>[(#chapter-number(n))],number-align:right)
  set footnote(numbering:"1")
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let started=false
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if started{pagebreak(weak:true)}
      reset()
    }
    if x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none){started=true}
    x
  }
  if has("bibliography"){
    pagebreak(weak:true)
    heading(trans([REFERENCES],[參考文獻]),numbering:none)
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:36pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    let app-num(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let children=if s("appendix").has("children"){s("appendix").children}else{(s("appendix"),)}
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading(trans([Appendix],[附錄]),numbering:none)}
    let first=true
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        first=false
        reset()
      }
      x
    }
  }
}
