#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,default:"") = {
    let x=meta.at(k,default:default)
    if x in (none,"") {default} else {x}
  }
  let body(k)=slots.at(k,default:[])
  let valid(c)=c not in (none,"",[],[ ])
  let exists(k)=valid(body(k))
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let author=names.join(", ")
  let phd=get("degree_type",default:"phd")=="phd"
  let advisor=if meta.is_blind {""} else {get("advisor")}
  let month=if get("month")=="unspecified" {""} else {get("month")}
  let year=get("year")
  let copyright=get("copyright",default:false) and valid(author)
  let blank=get("blank_page",default:false)
  let front=exists("frontispiece")
  let end-plates=get("plate_section",default:false)
  let has-bib=exists("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("dedication","acknowledgements","preface","abstract","abbreviations","introduction","body","appendix","glossary","plates").any(exists) or has-bib
  let face=if get("font_style")=="sans" {latin-sans}else{latin-serif}
  let lh=27.6pt
  let gap=15.6pt
  let close()=pagebreak(weak:true)
  let trim(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    c
  }
  let full=(left:1in,right:1in,top:1in,bottom:1in)
  let numbered=(left:1in,right:1in,top:1in,bottom:2in)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:face,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:full,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:full,numbering:none,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    align(center,{
      v(26pt)
      meta.title
      v(55.2pt)
      [by]
      if valid(author){
        v(27.6pt)
        author
      }
      v(27.6pt)
      [A #if phd {[dissertation]}else{[thesis]} submitted in partial fulfillment]
      linebreak()
      [of the requirements for the degree of]
      linebreak()
      if phd {[Doctor of Philosophy]}else{[Master of Science]}
      if valid(get("department")){
        linebreak()
        [Department of #get("department")]
      }
      linebreak()
      [New York University]
      if valid(month) or valid(year){
        linebreak()
        if valid(month) and valid(year){[#month, #year]}else{[#month#year]}
      }
    })
    if valid(advisor){
      v(109pt)
      align(right,block(width:156pt,{
        line(length:100%,stroke:0.6pt)
        align(center,advisor)
      }))
    }
  })
  if copyright {
    page(paper:"us-letter",margin:full,numbering:none,header:none,footer:none,align(center,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      [© #author]
      linebreak()
      [All Rights Reserved#if valid(year){[, #year]}]
    }))
  }
  if blank {page(paper:"us-letter",margin:full,numbering:none,header:none,footer:none,[ ])}
  if front {
    page(paper:"us-letter",margin:full,numbering:none,header:none,footer:none,{
      show figure:set figure(numbering:none,outlined:false)
      align(center,trim(body("frontispiece")))
    })
  }
  let title(c,listed:true) = heading(level:1,numbering:none,outlined:listed,c)
  show heading: it=>block(width:100%,above:gap,below:if it.level==1 and it.supplement != [Appendix] and it.body not in ([TABLE OF CONTENTS],[LIST OF FIGURES],[LIST OF TABLES],[LIST OF APPENDICES],[LIST OF ABBREVIATIONS],[LIST OF PLATES]) {gap+2*lh}else{gap},sticky:true,{
    set text(size:12pt,weight:if it.level==1 {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    align(if it.level==1{center}else{left},it)
  })
  let prelim(k,c)=if exists(k){title(c);body(k);close()}
  let items(sel,c,minimum:1) = context {
    if query(sel).len()>=minimum{
      title(c)
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      outline(title:none,target:sel,indent:18pt)
      close()
    }
  }
  let figures=figure.where(kind:image,outlined:true,supplement:[Fig.])
  let plates=figure.where(kind:image,outlined:true,supplement:[Plate])
  let tables=figure.where(kind:table,outlined:true)
  if substantial {
    set page(margin:numbered,numbering:"i",footer:auto,number-align:bottom+center,footer-descent:44pt)
    counter(page).update(2+int(copyright)+int(blank)+int(front))
    prelim("dedication",[DEDICATION])
    prelim("acknowledgements",[ACKNOWLEDGMENTS])
    prelim("preface",[PREFACE])
    prelim("abstract",[ABSTRACT])
    title([TABLE OF CONTENTS],listed:false)
    {
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      show outline.entry: set text(weight:"regular")
      outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
    }
    close()
    items(figures,[LIST OF FIGURES])
    items(tables,[LIST OF TABLES])
    prelim("abbreviations",[LIST OF ABBREVIATIONS])
    context if query(plates).len()>0{
      title([LIST OF PLATES])
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      for f in query(plates){
        let n=counter(figure.where(kind:image)).at(f.location()).first()
        link(f.location(),[Plate #n #f.caption.body])
        parbreak()
      }
      close()
    }
    items(heading.where(level:1,supplement:[Appendix]),[LIST OF APPENDICES],minimum:2)
    if exists("introduction") or exists("body") or exists("appendix") or exists("glossary") or has-bib or exists("plates"){
      set page(numbering:"1",footer:auto,number-align:bottom+center,footer-descent:44pt)
      counter(page).update(1)
      show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let major-level(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
      let flow(c)={
        for x in seq(c){
          if major-level(x){close()}
          x
        }
      }
      show footnote.entry: it=>trim(text(size:10pt,it))
      show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      set table(align:left+top)
      show table:set table(stroke:0.5pt)
      set figure(gap:6pt)
      set figure.caption(separator:[ – ])
      show figure:set block(above:lh,below:lh)
      show figure.where(kind:image):set figure(supplement:[Fig.])
      show figure.where(kind:table):set figure.caption(position:bottom)
      show figure.caption:it=>block(width:100%,align(if it.kind==table {left}else{center},trim(strong(it))))
      if exists("introduction"){
        set heading(numbering:none)
        if not seq(body("introduction")).any(major-level){title([INTRODUCTION])}
        body("introduction")
        close()
      }
      if exists("body"){
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1 {[CHAPTER #ns.first()]}else{numbering("1.1",..ns)}
        },supplement:[Chapter])
        flow(body("body"))
      }
      if exists("appendix"){
        close()
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1 {[APPENDIX #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
        },supplement:[Appendix])
        flow(body("appendix"))
      }
      if exists("glossary"){
        close()
        title([GLOSSARY])
        body("glossary")
      }
      if exists("plates") and not end-plates{
        close()
        title([PLATES])
        show figure.where(kind:image):set figure(supplement:[Plate])
        counter(figure.where(kind:image)).update(0)
        body("plates")
      }
      if has-bib{
        close()
        title(if get("bib_title")=="references" {[REFERENCES]}else if get("bib_title")=="works" {[WORKS CITED]}else{[BIBLIOGRAPHY]})
        render-bib(body("bibliography"),size:12pt,leading:6pt,entry-spacing:gap,hanging-indent:36pt)
      }
      if exists("plates") and end-plates{
        close()
        set page(numbering:none,footer:none)
        title([PLATES],listed:false)
        show figure.where(kind:image):set figure(supplement:[Plate])
        counter(figure.where(kind:image)).update(0)
        body("plates")
      }
    }
  }
}
