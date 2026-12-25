#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let vstr(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let dutch = meta.at("lang_code", default: "nl") == "nl"
  let tr(n,e) = if dutch { n } else { e }
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(a => a != "") } else { () }
  let book = vstr("paper") == "book"
  let formfont = ("Arial",) + latin-sans
  let work = ("copyright","dedication","preface","abstract","body","bibliography","appendix","summary-en","summary-nl","index","vita","portfolio","acknowledgements").any(has)
  let private-info = named and ("promotor","copromotor","committee").any(k => vstr(k) != "")
  let names-lines(k) = {
    for x in vstr(k).split(regex(";[ ]*")).filter(a => a != "") { block(x) }
  }
  let mark(k, w,h,a) = if has(k) {
    {
      show figure: set figure(numbering: none, outlined: false)
      show figure.caption: _ => none
      show figure: set align(a)
      show image: set image(width: auto, height: h, fit: "contain")
      block(width: w, align(a, s(k)))
    }
  }
  show: oni-academic-defaults
  show: oni-figures
  set document(title: if meta.title in (none,"",[]) {[Erasmus University Rotterdam Thesis]} else {meta.title}, author: names)
  set text(font: latin-serif, size: if book {10.5pt} else {12pt}, lang: tr("nl","en"), top-edge: 1em, bottom-edge: 0pt)
  set page(width: if book {165mm} else {210mm}, height: if book {240mm} else {297mm}, margin: if book {20mm} else {25mm}, numbering: none)
  show link: set text(fill: black)
  set par(leading: 1.8pt, spacing: 1.8pt)
  {
    set text(font: formfont, size: 12pt)
    set par(justify: false, leading: 1.8pt)
    align(center, {
      v(if book {3mm} else {9.5mm})
      block(meta.title)
      if meta.at("subtitle",default:"") not in (none,"",[]) { block(meta.subtitle) }
      if vstr("translated_title") != "" {
        v(27.6pt)
        block(vstr("translated_title"))
        if vstr("translated_subtitle") != "" {block(vstr("translated_subtitle"))}
      }
      v(27.6pt)
      block(tr([Proefschrift],[Thesis]))
      v(13.8pt)
      block(tr([ter verkrijging van de graad van doctor aan de],[to obtain the degree of Doctor from]))
      block(tr([Erasmus Universiteit Rotterdam],[Erasmus University Rotterdam]))
      block(tr([op gezag van de],[by command of the]))
      block(tr([rector magnificus],[rector magnificus]))
      if vstr("rector") != "" {v(13.8pt);block(vstr("rector"))}
      v(13.8pt)
      block(tr([en volgens besluit van het College voor Promoties.],[and in accordance with the decision of the Doctorate Board.]))
      if vstr("defence") != "" {
        block(tr([De openbare verdediging zal plaatsvinden op],[The public defence shall be held on]))
        v(13.8pt)
        block(vstr("defence"))
      }
      if names.len() > 0 {
        v(13.8pt)
        block(tr([door],[by]))
        v(13.8pt)
        block(names.join(", "))
        if vstr("birthplace") != "" {block([#tr([geboren te],[born in]) #vstr("birthplace")])}
      }
    })
    if has("university-logo") or has("erasmus-mark") {
      place(bottom, dy: if book {10mm} else {18mm}, grid(columns: (1fr, 1fr), align: (left, right), 
        mark("university-logo", if book {49mm} else {60mm}, 9mm, left),
        mark("erasmus-mark", if book {31mm} else {40mm}, 15mm, right)))
    }
  }
  if work or private-info {
    pagebreak(weak: true)
    {
      set text(font: formfont, size: 12pt)
      v(7mm)
      block(text(weight:"bold",tr([Promotiecommissie:],[Doctoral Committee:])))
      let pairs = (
        (tr([Promotor:],[Promotor:]),"promotor"),
        (tr([Copromotor:],[Co-promotor:]),"copromotor"),
        (tr([Beoordelingscommissie:],[Assessment committee:]),"committee"),
      )
      v(20pt)
      if named {
        grid(columns:(40%, 60%),column-gutter:0pt,row-gutter:16pt,align:left+top,
          ..pairs.filter(p=>vstr(p.at(1))!="").map(p => (text(weight:"bold",p.at(0)),names-lines(p.at(1)))).flatten())
      }
      if has("copyright") or named and vstr("copyright") != "" {
        v(1fr)
        if named and vstr("copyright") != "" {block(vstr("copyright"))}
        if has("copyright") {s("copyright")}
      }
    }
  }
  if work {
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",number-align:center, margin:if book { (inside:22mm,outside:19mm,top:22mm,bottom:22mm) } else { 25mm })
    let bs = if book {10.5pt} else {12pt}
    let lead = if book {3.5pt} else {6pt}
    set par(justify:true,leading:lead,spacing:lead+2pt)
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set block(above:20pt,below:bs+lead)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:bs+lead,below:bs+lead)
    show heading.where(level:3):set text(size:bs)
    show heading.where(level:3):set block(above:bs+lead,below:bs+lead)
    show heading.where(level:1): h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    let sec(k,title)=if has(k){heading(level:1,numbering:none,title);s(k)}
    if named {
      if has("dedication") {v(2fr);align(center,s("dedication"));v(3fr);pagebreak(weak:true)}
      sec("preface",tr([Voorwoord],[Preface]))
    }
    sec("abstract",tr([Samenvatting],[Abstract]))
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhoudsopgave],[Table of Contents]))
      outline(title:none,depth:3)
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",number-align:center)
    show figure.caption:set text(size:if book {9pt} else {10pt})
    show figure.caption:set par(justify:false,leading:3pt)
    show figure.where(kind:image):set figure(supplement:tr([Figuur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    set table(inset:4pt,align:left+top)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {s("body")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Referenties],[References]))
      render-bib(s("bibliography"),size:bs,leading:lead,entry-spacing:lead,hanging-indent:6mm)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      s("appendix")
    }
    sec("summary-en",[Summary])
    sec("summary-nl",[Samenvatting])
    sec("index",tr([Register],[Index]))
    if named {
      sec("vita",[Curriculum vitae])
      sec("portfolio",[Portfolio])
      sec("acknowledgements",tr([Dankwoord],[Acknowledgements]))
    }
  }
}
