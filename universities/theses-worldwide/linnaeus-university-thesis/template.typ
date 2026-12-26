#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "sv" or meta.at("thesis_language", default: "") == "sv" { "abstract-sv" } else { "abstract-en" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let sv=meta.at("lang_code",default:"en")=="sv" or val("thesis_language")=="sv"
  let tr(a,b)=if sv {a} else {b}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let title=meta.title
  let duplex=val("print_mode")=="duplex"
  let degree=if val("degree")=="bachelor" {tr([Kandidatuppsats],[Bachelor's thesis])}
    else if val("degree")=="one-year" {tr([Magisteruppsats],[One-year master's thesis])}
    else {tr([Masteruppsats],[Master's thesis])}
  let level=if val("degree")=="bachelor" {tr([Kandidatnivå],[Bachelor])}
    else {tr([Avancerad nivå],[Master])}
  let work=("abstract","abstract-en","abstract-sv","acknowledgements","body","bibliography","appendix").any(has)
  let serif=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  let university=tr([Linnéuniversitetet],[Linnaeus University])
  let brand=text(font:sans,size:13pt,weight:"bold",university)
  let cover-art(k)={
    show figure:set figure(numbering:none)
    show figure.caption:_=>none
    show figure:set align(left)
    s(k)
  }
  let header=align(left,move(dx:-25mm,brand))
  let folio(mark)=context {
    let q=query(mark)
    let n=counter(page).get().first()
    let total=if q.len()>0 {counter(page).at(q.first().location()).first()} else {n}
    align(right,text(font:sans,size:10pt,[#tr([Sida],[Page]) #n (#total)]))
  }
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if title in (none,[], "") {degree} else {title},author:names)
  set page(paper:"a4",margin:(top:40mm,bottom:25.4mm,left:35mm,right:35mm),numbering:none)
  set text(font:serif,size:11pt,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  // Word LNU-Normal Times 11 inherits Normal's after=12pt.
  // Source measured baseline 15.12pt; distinct paragraph baseline 27.12pt.
  set par(leading:4.12pt,spacing:16.12pt,justify:false,first-line-indent:0pt)
  show link:set text(fill:black)
  {
    set page(margin:(top:10mm,bottom:19mm,left:35mm,right:35mm),header:none)
    set text(font:sans)
    set par(leading:3.15pt,spacing:3.15pt)
    if named and has("cover-logo") {
      place(top+left,dx:-25mm,block(width:60mm,cover-art("cover-logo")))
    } else if named {
      place(top+left,dx:-25mm,brand)
    }
    v(67mm + 13pt)
    if title not in (none,[], "") {
      block(text(size:30pt,weight:"bold",title))
    }
    if val("subtitle")!="" {block(text(size:14pt,weight:"bold",val("subtitle")))}
    v(1fr)
    grid(columns:(76mm,1fr),column-gutter:4mm,align:left+bottom,
      if named and has("cover-artwork"){cover-art("cover-artwork")}else{[]},
      {
        set text(size:9pt)
        set par(leading:3.15pt,spacing:3.15pt)
        block(degree)
        if names.len()>0 {block([*#tr([Författare:],[Author:])* #names.join(", ")])}
        if named and val("supervisor")!="" {block([*#tr([Handledare:],[Supervisor:])* #val("supervisor")])}
        if named and val("examiner")!="" {block([*#tr([Examinator:],[Examiner:])* #val("examiner")])}
        block([*#tr([Lärosäte:],[University:])* #university])
        if val("term")!="" {block([*#tr([Termin:],[Term:])* #val("term")])}
        if val("subject")!="" {block([*#tr([Ämne:],[Subject:])* #val("subject")])}
        block([*#tr([Nivå:],[Level:])* #level])
        if val("course_code")!="" {block([*#tr([Kurskod:],[Course code:])* #val("course_code")])}
      })
  }
  if work {
    pagebreak(weak:true)
    if duplex {
      {
        set page(header:none,footer:none,numbering:none)
        block(height:1pt)
      }
      pagebreak()
    }
    set page(header:header,footer:none,numbering:none,header-ascent:28mm)
    set heading(numbering:none)
    show heading:set text(font:sans,weight:"bold",size:18pt)
    show heading:set block(above:24pt,below:9.9pt,sticky:true)
    let intro(k,label)=if has(k){heading(numbering:none,outlined:false,label);s(k)}
    if sv and val("title_en")!="" {
      heading(numbering:none,outlined:false,[Engelsk titel])
      block(val("title_en"))
    }
    intro("abstract",tr([Abstrakt],[Abstract]))
    intro("abstract-en",[Abstract])
    intro("abstract-sv",[Sammanfattning])
    if meta.keywords_list.len()>0 {
      heading(numbering:none,outlined:false,tr([Nyckelord],[Keywords]))
      block(meta.keywords_list.join(", "))
    }
    if named {intro("acknowledgements",tr([Tack],[Acknowledgments]))}
    if has("abstract") or has("abstract-en") or has("abstract-sv") or meta.keywords_list.len()>0 or (named and has("acknowledgements")) or (sv and val("title_en")!="") {pagebreak(weak:true)}
    let app=tr([Bilaga],[Appendix])
    let chap=tr([Avsnitt],[Section])
    context if query(heading.where(supplement:chap,outlined:true)).len()>0 or has("appendix") {
      heading(numbering:none,outlined:false,tr([Innehållsförteckning],[Table of Contents]))
      {
        set par(leading:1.65pt,spacing:1.65pt)
        show outline.entry.where(level:1):set text(weight:"bold")
        outline(title:none,target:heading.where(supplement:chap),depth:3,indent:11.35pt)
      }
      if has("appendix") {
        heading(numbering:none,outlined:false,tr([Bilagor],[Appendices]))
        {
          set par(leading:1.65pt,spacing:1.65pt)
          outline(title:none,target:heading.where(supplement:app),depth:1)
        }
      }
    }
    // Main text and appendices use independent page counts.
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio(<lnu-main-end>))
    counter(page).update(1)
    set heading(numbering:"1.1",supplement:chap)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set block(above:23.9pt,below:9.9pt,sticky:true)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:18.2pt,below:7.2pt,sticky:true)
    show heading.where(level:3):set text(size:12pt)
    show heading.where(level:3):set block(above:15.3pt,below:6.5pt,sticky:true)
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt)
    show heading.where(level:4):set heading(outlined:false)
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:13.1pt,below:5.7pt,sticky:true)
    set figure(numbering:"1",gap:6.5pt)
    show figure.caption:set text(font:serif,size:10pt)
    show figure.caption:set par(leading:3.75pt,spacing:3.75pt,justify:false)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.caption: c=>context [
      #if c.numbering!=none {strong([#c.supplement #numbering(c.numbering,..c.counter.at(c.location())).])} #c.body
    ]
    set table(inset:3pt,align:left+top)
    show table.cell:set par(leading:3.75pt,spacing:3.75pt,first-line-indent:0pt)
    show table.cell:set text(size:10pt)
    set math.equation(numbering:"(1)",number-align:right)
    show footnote.entry:set par(leading:3pt,spacing:3pt)
    if has("body") {s("body")}
    if has("bibliography") {
      heading(level:1,numbering:none,supplement:chap,tr([Referenser],[References]))
      render-bib(s("bibliography"),size:11pt,leading:4.12pt,entry-spacing:9pt,hanging-indent:14pt)
    }
    if has("body") or has("bibliography") { [#metadata(none)<lnu-main-end>] }
    if has("appendix") {
      counter(heading).update(0)
      pagebreak(weak:true)
      set page(numbering:"1",footer:folio(<lnu-app-end>))
      counter(page).update(1)
      set heading(numbering:"1.1",supplement:app)
      show heading.where(level:1):set heading(numbering:n=>[#app #n],supplement:app)
      s("appendix")
      [#metadata(none)<lnu-app-end>]
    }
  }
}
