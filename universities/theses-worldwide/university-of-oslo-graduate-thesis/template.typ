#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = {
    let x = meta.at(k,default:"")
    if x == none { "" } else { x }
  }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  let nb = meta.at("lang_code",default:"nb") in ("nb","no","nn")
  let tr(n,e) = if nb { n } else { e }
  let names = if not meta.is_blind {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let work = ("colophon","dedication","preface","abstract","summary-no","acknowledgements","abbreviations","body","publications","vita","ai-use","bibliography","index","appendix").any(has)
  let scale = if val("paper")=="book" { 0.81 } else { 1 }
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if meta.title in (none,"",[]) {[University of Oslo Doctoral Thesis]} else {meta.title},author:names)
  set text(font:("Times New Roman",)+latin-serif,size:12pt*scale,lang:tr("nb","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:if scale==1 {210mm} else {170mm},height:if scale==1 {297mm} else {240mm},
    margin:(inside:20mm*scale,outside:18mm*scale,top:20mm*scale,bottom:20mm*scale),binding:left,numbering:none)
  set par(justify:true,leading:2pt*scale,spacing:5pt*scale)
  show link:set text(fill:black)
  {
    align(center,{
      v(23mm*scale)
      block(text(size:22pt*scale,weight:"bold",meta.title))
      if meta.at("subtitle",default:"") not in ("",none,[]) {
        v(4mm*scale)
        block(text(size:15pt*scale,meta.subtitle))
      }
      v(18mm*scale)
      if names.len()>0 {block(text(size:15pt*scale,weight:"bold",names.join(", ")))}
      v(10mm*scale)
      block(tr([Avhandling for graden philosophiae doctor (PhD)],[Dissertation for the degree of Philosophiae Doctor (PhD)]))
      v(1fr)
      if val("department")!="" {block(val("department"))}
      block(tr([Det matematisk-naturvitenskapelige fakultet],[Faculty of Mathematics and Natural Sciences]))
      block(tr([Universitetet i Oslo],[University of Oslo]))
      if val("year")!="" {v(3mm*scale);block(val("year"))}
      v(12mm*scale)
    })
  }
  if work {
    pagebreak(weak:true)
    if has("colophon") or val("series")!="" or val("issn")!="" or val("isbn")!="" {
      v(1fr)
      {
        set par(justify:false)
        if has("colophon") {s("colophon")}
        if names.len()>0 and val("year")!="" {block([© #names.join(", "), #val("year")])}
        if val("series")!="" {
          block(tr([Avhandlinger ved Det matematisk-naturvitenskapelige fakultet, Universitetet i Oslo],[Series of dissertations submitted to the Faculty of Mathematics and Natural Sciences, University of Oslo]))
          block([#tr([Nr.],[No.]) #val("series")])
        }
        if val("issn")!="" {block([ISSN #val("issn")])}
        if val("isbn")!="" {block([ISBN #val("isbn")])}
      }
      v(10mm*scale)
    } else {
      // The official Graphic Centre supplies this verso if left unfilled.
      v(1fr)
    }
    pagebreak(to:"odd")
    if not meta.is_blind and has("dedication") {
      v(1fr)
      align(right,s("dedication"))
      v(2fr)
      pagebreak(to:"odd")
    }
    let recto() = {
      [#metadata(none)<recto-end>]
      pagebreak(to:"odd",weak:true)
    }
    set page(numbering:"1",footer:context {
      let p=here().page()
      let blank=calc.even(p) and query(<recto-end>).any(x=>x.location().page()==p - 1)
      if not blank {align(center,counter(page).display())}
    })
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:18pt*scale)
    show heading.where(level:1):set block(above:0pt,below:11pt*scale)
    show heading.where(level:2):set text(size:14pt*scale)
    show heading.where(level:2):set block(above:11pt*scale,below:8pt*scale)
    show heading.where(level:3):set text(size:12pt*scale)
    show heading.where(level:3):set block(above:9pt*scale,below:6pt*scale)
    let sec(k,t)=if has(k) {heading(level:1,numbering:none,t);s(k);recto()}
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Innholdsfortegnelse],[Table of Contents]))
      outline(title:none,depth:3)
    }
    if has("preface") or has("abstract") or has("body") or has("bibliography") or has("appendix") {recto()}
    if not meta.is_blind {sec("preface",tr([Forord],[Preface]))}
    if has("abstract") {
      heading(level:1,numbering:none,tr([Sammendrag],[Abstract]))
      s("abstract")
      if meta.keywords_list.len()>0 {block([*#tr([Nøkkelord:],[Keywords:])* #meta.keywords_list.join(", ")])}
      recto()
    }
    sec("summary-no",[Sammendrag på norsk])
    if not meta.is_blind {sec("acknowledgements",tr([Takk],[Acknowledgements]))}
    sec("abbreviations",tr([Forkortelser],[Abbreviations]))
    show heading.where(level:1):h=>{
      if h.numbering!=none {
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt*scale)
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:10pt*scale)
    show figure.caption:set par(justify:false,leading:3pt*scale)
    show figure:set block(above:10pt*scale,below:10pt*scale)
    set table(inset:4pt*scale,align:left+top)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {s("body")}
    if not meta.is_blind {
      if has("publications") {recto();heading(level:1,numbering:none,tr([Publikasjoner],[Publications]));s("publications")}
      if has("vita") {recto();heading(level:1,numbering:none,[Curriculum vitae]);s("vita")}
      if has("ai-use") {recto();heading(level:1,numbering:none,tr([Erklæring om KI-bruk],[Statement on AI use]));s("ai-use")}
    }
    if has("bibliography") {
      recto()
      heading(level:1,numbering:none,tr([Referanser],[References]))
      render-bib(s("bibliography"),size:12pt*scale,leading:2pt*scale,entry-spacing:3pt*scale,hanging-indent:5mm*scale)
    }
    if has("index") {
      recto()
      heading(level:1,numbering:none,tr([Register],[Index]))
      s("index")
    }
    if has("appendix") {
      recto()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Vedlegg],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      s("appendix")
    }
  }
}
