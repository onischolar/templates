#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let has(x) = x not in (none, "", [], (), [ ])
  let m(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let mode = m("document_mode", default: "manuscript")
  let blind = m("is_blind", default: false)
  let people = if blind { () } else {m("authors", default: ())}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"es",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:15.6pt,spacing:21.6pt)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:28pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figura],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tabla],numbering:"I")
  set figure(gap:5pt)
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(justify:false,leading:11.7pt,spacing:11.7pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption.where(position:bottom):set align(center)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(justify:false,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:13pt,spacing:13pt)
  let titles() = {
    if has(m("title")) {block(width:100%,sticky:true,align(center,text(size:14pt,weight:"bold",m("title"))))}
    if has(m("title_en")) {block(width:100%,sticky:true,align(center,text(size:14pt,weight:"bold",lang:"en",m("title_en"))))}
  }
  let field(label, value)=if has(value) {
    heading(numbering:none,label)
    value
    parbreak()
  }
  let identities() = {
    for a in people {
      block(width:100%,sticky:true,strong(a.name))
      for unit in a.at("affiliation_list",default:()) {
        if has(unit.at("name",default:"")) {unit.name;parbreak()}
      }
      if has(a.at("orcid",default:"")) {[ORCID: #a.orcid];parbreak()}
      if has(a.at("email",default:"")) {[Correo electrónico: #a.email];parbreak()}
    }
  }
  let declarations() = if not blind {
    field([Agradecimientos],s("acknowledgements"))
    field([Conflicto de intereses],s("conflict-of-interest"))
    field([Financiamiento],s("funding"))
  }
  let abstract-part() = {
    field([Resumen],s("abstract"))
    let ks = m("keywords_list",default:())
    if ks.len()>0 {block(width:100%,text(size:10pt,[*Palabras clave:* #ks.join(", ")]))}
    if has(s("abstract-en")) {heading(numbering:none,text(lang:"en")[Abstract]);text(lang:"en",s("abstract-en"));parbreak()}
    let ke = m("keywords_en_list",default:())
    if ke.len()>0 {block(width:100%,text(lang:"en",size:10pt,[*Keywords:* #ke.join(", ")]))}
  }
  if mode == "title-page" {
    titles()
    identities()
    declarations()
  } else {
    if mode == "complete" {
      titles()
      identities()
      declarations()
      pagebreak(weak:true)
    }
    titles()
    if mode == "manuscript" and not blind {identities();declarations()}
    abstract-part()
    s("body")
    if has(s("bibliography")) {
      heading(numbering:none)[Referencias]
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..n)=>[Apéndice #numbering("A.1",..n.pos())],supplement:[Apéndice])
      show heading.where(level:1):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      show figure.where(kind:image):set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      show figure.where(kind:table):set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      s("appendix")
    }
  }
}
