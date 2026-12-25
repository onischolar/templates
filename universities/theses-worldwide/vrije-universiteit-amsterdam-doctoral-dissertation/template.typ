#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let nl=meta.at("lang_code",default:"nl")=="nl"
  let tr(a,b)=if nl {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let degree=if val("degree")=="phd" {[Doctor of Philosophy]} else {[Doctor]}
  let base=if val("spacing")=="2" {24pt} else {18pt}
  let lead=base - 12pt
  let committee=named and ("supervisors","co_supervisors","committee","advisors").any(k=>val(k)!="")
  let work=("abstract","summary-other","acknowledgements","abbreviations","body","contributions","bibliography","appendix").any(has) or (named and has("external-support"))
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set document(title:if meta.title in (none,[], "") {[Academisch proefschrift]} else {meta.title},author:authors)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  {
    set text(size:11pt,lang:"nl")
    set par(justify:false,leading:2pt,spacing:2pt)
    align(center,context {
      v(55pt)
      [VRIJE UNIVERSITEIT]
      v(78pt)
      let title-block=block(width:435pt,text(size:26pt,meta.title))
      let title-height=measure(title-block).height
      block(width:100%,height:calc.max(155pt,title-height+55pt),align(top,title-block))
      [ACADEMISCH PROEFSCHRIFT]
      v(13pt)
      [ter verkrijging van de graad #degree aan]
      parbreak()
      [de Vrije Universiteit Amsterdam,]
      if val("rector")!="" {
        parbreak()
        [op gezag van de rector magnificus]
        parbreak()
        [#val("rector"),]
      }
      if val("faculty")!="" {
        parbreak()
        [volgens besluit van de decaan]
        parbreak()
        val("faculty")
      }
      if val("defence")!="" {
        parbreak()
        [in het openbaar te verdedigen]
        parbreak()
        val("defence")
        parbreak()
        [in de universiteit]
      }
      if authors.len()>0 {
        v(107pt)
        [door]
        v(13pt)
        authors.join(", ")
        if val("birthplace")!="" {v(13pt);[geboren te #val("birthplace")]}
      }
    })
  }
  if work or committee {
    pagebreak(weak:true)
    if committee {
      set text(size:11pt,lang:"nl")
      set par(justify:false,leading:4pt,spacing:4pt)
      for (key,single,multi) in (("supervisors",[promotor:],[promotoren:]),("co_supervisors",[copromotor:],[copromotoren:]),("committee",[promotiecommissie:],[promotiecommissie:]),("advisors",[adviseur:],[adviseurs:])) {
        let names=val(key).split("\n").filter(x=>x!="")
        if names.len()>0 and val(key)!="" {
          grid(columns:(135pt,1fr),column-gutter:7pt,align:left+top,if names.len()==1 {single} else {multi},block(for name in names {name;parbreak()}))
          v(14pt)
        }
      }
      pagebreak(weak:true)
    }
    if named and has("external-support") {s("external-support");pagebreak(weak:true)}
    set page(numbering:"I",footer:context align(center,counter(page).display()))
    counter(page).update(1)
    set heading(numbering:"1.1",supplement:tr([Hoofdstuk],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above: lead + (base / 2),below:lead)
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:lead - 2pt + (base / 2),below:lead)
    show heading.where(level:3):set text(size:12pt)
    let front(k,label)=if has(k) {heading(level:1,numbering:none,label);s(k);pagebreak(weak:true)}
    if named {front("acknowledgements",tr([Dankwoord],[Acknowledgements]))}
    front("abstract",tr([Samenvatting],[Abstract]))
    if nl and has("summary-other") {
      heading(level:1,numbering:none,[Abstract])
      if val("title_en")!="" {block(text(weight:"bold",val("title_en")))}
      s("summary-other")
      pagebreak(weak:true)
    }
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhoudsopgave],[Table of Contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Lijst van afkortingen],[List of Abbreviations]))
    set page(numbering:"1",footer:context align(center,counter(page).display()))
    counter(page).update(1)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
    show figure.caption:set block(width:100%,sticky:true)
    show table.cell:set text(size:11pt)
    set table(inset:3pt,align:left+top)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    set par(spacing: lead + if nl{base / 2}else{0pt}, first-line-indent: if nl{0pt}else{(amount: 1.5em, all: true)})
    if has("body") {s("body")}
    if named and has("contributions") {heading(level:1,numbering:none,tr([Verantwoording eigen bijdrage],[Author Contributions]));s("contributions")}
    if not nl and has("summary-other") {heading(level:1,numbering:none,[Samenvatting]);s("summary-other")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Literatuurlijst],[Bibliography]))
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      s("appendix")
    }
  }
}
