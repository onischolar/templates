#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "fi" { "abstract-fi" } else { "abstract-en" }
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
  let val(k)=meta.at(k,default:"")
  let filled(k)=val(k) not in (none,"",[])
  let fi=meta.at("lang_code", default: "en") == "fi"
  let tr(a,b)=if fi {a}else{b}
  let degree=val("degree")
  let degree-label(l:fi)=if degree=="bachelor" {if l {[Kandidaatintutkielma]}else{[Bachelor’s thesis]}}
    else if degree=="diploma" {if l {[Diplomityö]}else{[Diploma thesis]}}
    else if degree=="advanced" {if l {[Syventävien opintojen opinnäyte]}else{[Advanced studies thesis]}}
    else if degree=="minor" {if l {[Sivuaineen tutkielma]}else{[Minor subject thesis]}}
    else {if l {[Pro gradu -tutkielma]}else{[Master’s thesis]}}
  let names=if not meta.is_blind {meta.authors.map(a=>a.name).filter(a=>a not in (none,""))}else{()}
  let title=meta.title
  let work=("abstract","abstract-en","abstract-fi","acknowledgements","body","bibliography","appendix").any(has)
  show:oni-academic-defaults.with(quote-inset:(left:10mm,right:10mm),table-align:left)
  set document(title:if title in (none,[],"") {degree-label()}else{title},author:names)
  let side=if fi {25mm}else{20mm}
  set page(paper:"a4",margin:(top:13mm,bottom:25mm,left:side,right:side),numbering:none)
  set text(font:("Aptos",)+latin-sans,size:12pt,lang:tr("fi","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:12.5pt,spacing:12.5pt,first-line-indent:0pt)
  {
    set text(size:11pt)
    set par(leading:11.5pt,spacing:11.5pt)
    if has("cover-logo") and not meta.is_blind {
      show figure:set figure(numbering:none,outlined:false)
      show figure:set block(above:0pt,below:0pt)
      show figure.caption:_=>none
      block(width:55mm, s("cover-logo"))
    } else {
      text(weight:"bold",size:15pt,tr([TURUN YLIOPISTO],[UNIVERSITY OF TURKU]))
    }
    v(51mm)
    block(width:100%,align(center,text(size:18pt,weight:"bold",title)))
    if filled("subtitle") {block(width:100%,align(center,val("subtitle")))}
    v(1fr)
    if filled("subject") {block(width:100%,align(right,val("subject")))}
    block(width:100%,align(right,degree-label()))
    v(24mm)
    if names.len()>0 {
      for name in names {block(width:100%,align(right,name))}
    }
    v(18mm)
    if filled("date") {block(width:100%,align(right,[#val("date")]))}
    block(width:100%,align(right,if filled("location"){val("location")}else{[Turku]}))
    v(25mm)
    if val("turnitin")=="completed" {
      block(width:100%,align(center,tr(
        [Turun yliopiston laatujärjestelmän mukaisesti tämän julkaisun alkuperäisyys on tarkastettu Turnitin OriginalityCheck -järjestelmällä.],
        [The originality of this thesis has been checked in accordance with the University of Turku quality assurance system using the Turnitin OriginalityCheck service.])))
    }
  }
  if work {
    pagebreak(weak:true)
    set page(margin:(top:25mm,bottom:25mm,left:side,right:side))
    let abstract-page(k,l)=if has(k){
      set text(size:11pt,lang:if l {"fi"}else{"en"})
      set par(leading:4pt,spacing:6pt,justify:false,first-line-indent:0pt)
      let local(a,b)=if l{a}else{b}
      block(degree-label(l:l))
      v(20pt)
      let row(label,x)=if x not in (none,"",[]) {block(above:4pt,below:4pt,[#strong(label) #x])}
      row(local([Koulutusohjelma, oppiaine:],[Subject:]),val("subject"))
      if names.len()>0 {row(local([Tekijä(t):],[Author(s):]),names.join(", "))}
      let title-key=if l {"title_fi"}else{"title_en"}
      row(local([Otsikko:],[Title:]),if l!=fi and filled(title-key){val(title-key)}else{title})
      if not meta.is_blind {row(local([Ohjaaja(t):],[Supervisor(s):]),val("supervisor"))}
      row(local([Sivumäärä:],[Number of pages:]),if filled("page_count"){[#val("page_count")]}else{context [#counter(page).final().first() #local([sivua],[pages])]})
      row(local([Päivämäärä:],[Date:]),val("date"))
      v(18pt)
      s(k)
      if k=="abstract" and has(if l{"abstract-fi"}else{"abstract-en"}) {s(if l{"abstract-fi"}else{"abstract-en"})}
      if meta.keywords not in (none,"",[]) {
        block(above:6pt,[#strong(local([Avainsanat:],[Keywords:])) #meta.keywords])
      }
      pagebreak(weak:true)
    }
    abstract-page("abstract",fi)
    if fi {abstract-page("abstract-en",false)}
    else {abstract-page("abstract-fi",true)}
    if not has("abstract") {abstract-page(if fi{"abstract-fi"}else{"abstract-en"},fi)}
    set heading(numbering:"1.1",supplement:tr([Luku],[Chapter]))
    show heading:set text(weight:"bold",size:12pt)
    show heading:set block(above:12.5pt,below:12.5pt,sticky:true)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:3):set text(weight:"regular")
    show:oni-figures.with(layout:p=>{
      if p.above {p.words;p.captions;v(4pt);align(left,p.body)}
      else {align(left,p.body);p.captions}
      if p.note!=none {block(above:4pt,align(left,text(size:10pt,p.note)))}
      p.footnotes
    })
    show figure.caption:set text(size:10pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(leading:4.5pt,spacing:0pt,justify:false)
    show figure.caption:set align(left)
    set figure.caption(separator:[. ])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set align(left)
    show figure.where(kind:image):set align(left)
    set figure(gap:5pt)
    show figure:set block(above:12.5pt,below:12.5pt)
    set table(align:left+top,inset:3pt)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:4.5pt,spacing:2pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:4.5pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    show quote.where(block:true):set block(above:8pt,below:8pt)
    if has("acknowledgements") and not meta.is_blind {
      heading(level:1,numbering:none,outlined:false,tr([Kiitokset],[Acknowledgements]))
      s("acknowledgements")
      pagebreak(weak:true)
    }
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Sisällysluettelo],[Table of contents]))
      {
        set outline.entry(fill:none)
        show outline.entry:set text(size:12pt,weight:"bold")
        show outline.entry.where(level:2):set text(size:11pt)
        show outline.entry.where(level:3):set text(size:10pt,weight:"regular")
        outline(title:none,depth:3,indent:11pt)
      }
      pagebreak(weak:true)
    }
    if val("lists") in ("figures","both") {
      set outline.entry(fill:none)
      heading(level:1,numbering:none,tr([Kuvioluettelo],[List of Figures]))
      outline(title:none,target:figure.where(kind:image))
      pagebreak(weak:true)
    }
    if val("lists") in ("tables","both") {
      set outline.entry(fill:none)
      heading(level:1,numbering:none,tr([Taulukkoluettelo],[List of Tables]))
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    set page(numbering:"1",header:context align(right,text(size:11pt,counter(page).display())),footer:none)
    if has("body") {
      set par(spacing:22.5pt)
      show heading: set block(above:24.5pt,below:24.5pt)
      s("body")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Lähteet],[References]))
      render-bib(s("bibliography"),size:12pt,leading:12.5pt,entry-spacing:12.5pt,hanging-indent:25pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Liitteet],[Appendices]))
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[#tr([Liite],[Appendix]) #numbering("1.1",..ns.pos())],supplement:none)
      show heading.where(level:1):set text(size:12pt,weight:"bold")
      {
        set par(spacing:22.5pt)
        show heading: set block(above:24.5pt,below:24.5pt)
        s("appendix")
      }
    }
  }
}
