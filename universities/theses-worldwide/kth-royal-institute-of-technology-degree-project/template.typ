#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let slot(k)=slots.at(k,default:none)
  let filled(k)=slot(k) not in (none,[],[ ])
  let field(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let swedish=meta.at("lang_code",default:"en")=="sv"
  let tr(s,e)=if swedish {s} else {e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let under=field("cycle")=="first"
  let credits=field("credits")
  let level=if under {tr([Grundnivå],[First cycle])} else {tr([Avancerad nivå],[Second cycle])}
  let body-ready=("abstract","abstract-other","acknowledgements","abbreviations","body","bibliography","appendix").any(filled)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set document(title:if meta.title in (none,[],"") {[Degree Project]} else {meta.title},author:names)
  set page(paper:"a4",margin:(top:12mm,bottom:25mm,x:20mm),numbering:none)
  set text(font:("Figtree",)+latin-sans,size:12pt,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:3pt,spacing:3pt)
  if field("cover")!="inner" {
    align(center,{
      // Official centered 2026 cover; logo supplied by eligible student.
      block(height:191pt,width:100%,align(top,{
        if filled("cover-logo") {
          show figure:set figure(numbering:none,outlined:false)
          show figure.caption:_=>none
          show image: set image(width:37mm,height:42mm,fit:"contain")
          slot("cover-logo")
        }
      }))
      if field("subject")!="" {
        block(tr([Examensarbete inom #field("subject")],[Degree Project in #field("subject")]))
      }
      block(text(size:10pt,[#level#if credits!="" {[, #credits #tr([hp],[credits])]}]))
      v(28pt)
      block(width:100%,text(size:26pt,weight:"bold",meta.title))
      if field("subtitle")!="" {
        v(4pt)
        block(text(size:16pt,field("subtitle")))
      }
      if named and names.len()>0 {
        v(21pt)
        block(text(weight:"bold",upper(names.join(", "))))
      }
    })
    if field("trita")!="" or field("year")!="" {
      v(1fr)
      block(width:100%,{
        if field("trita")!="" {block(text(size:10pt,field("trita")))}
        if field("year")!="" {block(text(size:8pt,[Stockholm, #tr([Sverige],[Sweden]) #field("year")]))}
        v(10pt)
        text(size:8pt,fill:rgb("#1954A6"),[www.kth.se])
      })
    }
  }
  if body-ready or field("cover")=="inner" {
    if field("cover")!="inner" {pagebreak(weak:true)}
    set page(margin:(left:36mm,right:18mm,top:30mm,bottom:30mm))
    {
      set text(font:("Arial",)+latin-sans,size:16pt)
      set par(justify:false,leading:3pt,spacing:3pt)
      pad(left:24mm,{
        v(146pt)
        block(text(size:24pt,meta.title))
        if field("subtitle")!="" {v(9pt);block(text(size:16pt,style:"italic",field("subtitle")))}
        if names.len()>0 {v(40pt);block(names.join(", "))}
        if field("date")!="" {v(13pt);block(text(size:12pt,field("date")))}
        v(36pt)
        block(if under {tr([Kandidatarbete],[Bachelor’s Thesis])} else {tr([Examensarbete på avancerad nivå],[Master’s Thesis])})
        if named {
          v(24pt)
          for (key,label) in (("examiner",tr([Examinator],[Examiner])),("advisor",tr([Handledare],[Academic adviser])),("industry_advisor",tr([Extern handledare],[Industrial adviser]))) {
            if field(key)!="" {
              block(label)
              block(field(key))
              v(8pt)
            }
          }
        }
        v(1fr)
        block(text(size:8pt,{
          block(tr([Kungliga Tekniska högskolan],[KTH Royal Institute of Technology]))
          if field("school")!="" {block(field("school"))}
          if field("department")!="" {block(field("department"))}
          block([SE-100 44 Stockholm, #tr([Sverige],[Sweden])])
        }))
      })
    }
    if body-ready {pagebreak(weak:true)}
    set text(font:("Georgia",)+latin-serif,size:10pt,lang:tr("sv","en"))
    set par(justify:true,leading:3pt,spacing:6pt,first-line-indent:18pt)
    set page(numbering:"i",footer:context align(right,text(font:("Arial",)+latin-sans,size:10pt,counter(page).display("i"))))
    counter(page).update(1)
    set heading(numbering:"1.1",supplement:tr([Kapitel],[Chapter]))
    show heading:set text(font:("Arial",)+latin-sans,weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:14pt,below:13pt)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:1):set block(above:16pt,below:16pt)
    show heading.where(level:2):set text(size:10pt)
    show heading.where(level:3):set text(size:10pt,weight:"regular")
    let abstract(k,keytitle,language,words)=if filled(k) {
      heading(level:1,numbering:none,keytitle)
      text(lang:language,slot(k))
      if filled(words) {
        heading(level:2,numbering:none,if language=="sv" {[Nyckelord]} else {[Keywords]})
        text(lang:language,slot(words))
      }
      pagebreak(weak:true)
    }
    abstract("abstract",tr([Sammanfattning],[Abstract]),tr("sv","en"),"keywords")
    abstract("abstract-other",tr([Abstract],[Sammanfattning]),tr("en","sv"),"keywords-other")
    if named and filled("acknowledgements") {
      heading(level:1,numbering:none,tr([Tack],[Acknowledgments]))
      slot("acknowledgements")
      pagebreak(weak:true)
    }
    context if filled("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Innehållsförteckning],[Table of contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    context if filled("body") and query(figure.where(kind:image)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Figurförteckning],[List of Figures]))
      outline(title:none,target:figure.where(kind:image))
      pagebreak(weak:true)
    }
    context if filled("body") and query(figure.where(kind:table)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Tabellförteckning],[List of Tables]))
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    if filled("abbreviations") {
      heading(level:1,numbering:none,tr([Förkortningar],[List of acronyms and abbreviations]))
      slot("abbreviations")
      pagebreak(weak:true)
    }
    set page(numbering:"1",footer:context align(if calc.odd(counter(page).get().first()) {right} else {left},text(font:("Arial",)+latin-sans,size:10pt,counter(page).display())))
    counter(page).update(1)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:4pt)
    show figure:set block(above:8pt,below:8pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(font:("Arial",)+latin-sans,size:8pt,weight:"bold")
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt)
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(size:10pt)
    show footnote.entry:set text(size:8pt)
    show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if filled("body") {slot("body")}
    if filled("bibliography") {
      heading(level:1,numbering:none,tr([Referenser],[References]))
      render-bib(slot("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt,hanging-indent:18pt)
    }
    if filled("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bilaga],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      slot("appendix")
    }
  }
}
