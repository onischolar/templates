#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let zh=meta.lang.starts-with("zh")
  let tr(en,cn)=if zh{cn}else{en}
  let degree=if g("degree")=="phd"{tr("Doctor of Philosophy","哲學博士")}else if g("degree")=="taught-doctorate"{g("degree_name")}else{tr("Master of Philosophy","哲學碩士")}
  let candidate=if meta.is_blind{""}else if g("candidate_print")!=""{g("candidate_print")}else{meta.authors.map(a=>a.name).first(default:"")}
  let sequence(c)=if c.has("children"){c.children}else{(c,)}
  let body=sequence(slots.body)
  let content-present(x)=x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none))
  let real=body.any(content-present)
  let heads=body.any(x=>x!=none and x.func()==heading)
  let paper=(paper:"a4",margin:(left:40mm,right:25mm,top:25mm,bottom:25mm),header:none)
  let size=12pt
  let lead=if g("spacing")=="1.5"{8.7pt}else{15.6pt}
  let single=1.8pt
  let folio(fmt)=context align(center,text(numbering(fmt,counter(page).get().first()),font:latin-serif,size:12pt))
  show:oni-academic-defaults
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
  set document(title:if meta.title==""{"Thesis"}else{meta.title},author:if candidate==""{()}else{(candidate,)})
  set text(font:if zh{zh-serif}else{latin-serif},size:size,lang:if zh{"zh"}else{"en"},region:if zh{"TW"}else{"GB"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
  let title=if zh{meta.title}else{upper(meta.title)}
  page(..paper,footer:none,numbering:none,{
    set align(center)
    set par(leading:single,spacing:single)
    v(40mm)
    text(title,size:14pt,weight:"bold")
    v(1fr)
    candidate
    v(1fr)
    block(degree)
    block([Lingnan University])
    v(12mm)
    str(g("year"))
    v(15mm)
  })
  let plain-title(c,outlined:false)={
    show heading:it=>block(width:100%,sticky:true,below:lead,align(center,text(it.body,size:14pt,weight:"bold")))
    heading(c,numbering:none,outlined:outlined)
  }
  let unnumbered(c)=page(..paper,footer:none,numbering:none,c)
  if has("abstract"){
    unnumbered({
      set par(leading:single,spacing:single)
      plain-title(tr([ABSTRACT],[摘要]))
      align(center,block(width:100%,{
        title
        if candidate!=""{parbreak();candidate}
        if degree!=""{parbreak();degree}
      }))
      v(single)
      s("abstract")
      if meta.keywords_list.len()>0{
        parbreak()
        [#tr([Keywords:],[關鍵詞：]) #meta.keywords_list.join("; ")]
      }
    })
  }
  if not meta.is_blind and has("declaration"){
    unnumbered({
      plain-title(tr([DECLARATION OF ORIGINALITY],[原創性聲明]))
      s("declaration")
    })
  }
  if not meta.is_blind and has("approval"){
    unnumbered({
      plain-title(tr([APPROVAL SHEET],[審查核可頁]))
      s("approval")
    })
  }
  if not meta.is_blind and has("copyright"){
    unnumbered(s("copyright"))
  }
  if real or has("preface") or has("acknowledgements"){
    set page(..paper,footer:folio("i"),footer-descent:10pt,numbering:"i")
    counter(page).update(2)
    if heads{
      plain-title(tr([TABLE OF CONTENTS],[目錄]))
      show outline.entry:set par(leading:4pt,spacing:4pt)
      outline(title:none,depth:3,indent:12pt)
      context{
        if query(figure.where(kind:table)).len()>0{
          pagebreak(weak:true)
          plain-title(tr([LIST OF TABLES],[表目錄]),outlined:true)
          outline(title:none,target:figure.where(kind:table),indent:0pt)
        }
        if query(figure.where(kind:image)).len()>0{
          pagebreak(weak:true)
          plain-title(tr([LIST OF FIGURES],[圖目錄]),outlined:true)
          outline(title:none,target:figure.where(kind:image),indent:0pt)
        }
      }
    }
    for (key,en,cn) in (("plates","LIST OF PLATES","圖版目錄"),("symbols","LIST OF SYMBOLS","符號目錄"),("abbreviations","LIST OF ABBREVIATIONS","縮寫目錄"),("preface","PREFACE","序言"),("acknowledgements","ACKNOWLEDGEMENTS","謝辭")){
      if has(key) and (key!="acknowledgements" or not meta.is_blind){
        pagebreak(weak:true)
        plain-title(tr(en,cn),outlined:true)
        s(key)
      }
    }
    if real{pagebreak(weak:true)}
  }
  set page(..paper,footer:if real{folio("1")}else{none},footer-descent:10pt,numbering:if real{"1"}else{none})
  if real{counter(page).update(1)}
  set par(spacing:lead + (lead + 12pt) / 2)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead + (lead + 12pt) / 2,below:lead)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:lead - 2pt + (lead + 12pt) / 2,below:lead)
  show quote.where(block:true):set par(leading:single,spacing:single)
  show footnote.entry:set par(leading:single,spacing:single)
  set footnote(numbering:"1")
  let chapter-number(n)=[#calc.max(1,counter(heading).get().first()).#n]
  show figure.where(kind:image):set figure(numbering:chapter-number)
  show figure.where(kind:table):set figure(numbering:chapter-number)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:single,spacing:0pt)
  show figure.caption:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:single,spacing:0pt)
  set math.equation(numbering:n=>[(#chapter-number(n))],number-align:right)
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
    if content-present(x){started=true}
    x
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr("Appendix","附錄") #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    let app-num(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let children=sequence(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading(tr([Appendix],[附錄]),numbering:none)}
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
  let end(title,c)={
    pagebreak(weak:true)
    heading(title,numbering:none)
    c
  }
  if has("glossary"){end(tr([GLOSSARY],[詞彙表]),s("glossary"))}
  if has("endnotes"){
    end(tr([ENDNOTES],[尾註]),{
      set par(leading:single,spacing:single)
      s("endnotes")
    })
  }
  if has("bibliography"){
    end(tr([BIBLIOGRAPHY],[參考文獻]),render-bib(slots.bibliography,size:12pt,leading:single,entry-spacing:single,hanging-indent:36pt))
  }
  if has("index"){end(tr([INDEX],[索引]),s("index"))}
}
