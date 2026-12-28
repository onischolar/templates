#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let get(k,d:"") = meta.at(k,default:d)
  let at(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[],[ ],())
  let name = if not meta.is_blind and meta.authors.len()>0 {meta.authors.first().name} else {""}
  let doc = if get("document_kind",d:"thesis") == "dissertation" {"Dissertation"} else {"Thesis"}
  let sz = 10pt
  let single = sz*.15
  let lead = sz*1.3
  let seq(c) = if c.has("children") {c.children.map(seq).flatten()} else {(c,)}
  let is-top(c) = c.func()==heading and {let l=c.fields().at("level",default:auto); if l==auto {c.fields().at("depth",default:1)==1} else {l==1}}
  let app = if has(at("appendix")) {seq(at("appendix"))} else {()}
  let center-lines(lines,leading:single) = align(center,{
    set par(first-line-indent:0pt,leading:leading,spacing:leading)
    for c in lines.filter(has) {c;parbreak()}
  })
  let line-signature(role) = block(width:3.2in,align(right,{
    v(.40in)
    line(length:100%,stroke:.6pt)
    text(size:10pt,role)
  }))
  let abs = if has(at("abstract")) and has(at("abstract-en")) {
    if at("abstract")==at("abstract-en") {at("abstract")} else {at("abstract");parbreak();at("abstract-en")}
  } else if has(at("abstract")) {at("abstract")} else {at("abstract-en")}
  let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
  let front-heading(title,body,outlined:true,centered:true) = {
    pagebreak(weak:true)
    
    {
      show heading:set text(size:sz,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
      show heading.where(level:1): it=> block(width:100%,above:0pt,below:lead,sticky:true,if centered {align(center,it.body)} else {it.body})
      heading(level:1,numbering:none,outlined:outlined,title)
    }
    body
  }
  let front-slot(k,title,outlined:true) = if has(at(k)) {front-heading(title,at(k),outlined:outlined)}
  let cover-title = meta.title
  let folio(n) = context align.with(center)(counter(page).display(n))
  set document(title:if has(meta.title) {meta.title} else {"Untitled thesis"},author:if has(name) {(name,)} else {()},keywords:keys)
  let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Les mots-clés sont enregistrés dans les propriétés du PDF ; ils ne figurent pas dans le résumé de ce gabarit.] }) }
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:(left:35mm,right:25mm,top:25mm,bottom:25mm),header:none,footer:none)
  set text(font:("Arial",)+latin-sans,size:sz,top-edge:sz,bottom-edge:0pt,lang:"fr")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  
  align(center,{
    v(1.45in)
    strong(cover-title)
    if has(get("subtitle")) {parbreak();strong(get("subtitle"))}
    v(1fr)
    if has(name) {[par #name]}
    v(1fr)
    center-lines((if doc=="Dissertation" {[Thèse à l’Université du Québec à Chicoutimi]} else {[Mémoire à l’Université du Québec à Chicoutimi]},get("partner_university"),if has(get("degree_name")) {[en vue de l’obtention du grade de #get("degree_name")]} else {[]},if has(get("program")) {[en #get("program")]} else {[]},if has(get("concentration")) {[(#get("concentration"))]} else {[]}),leading:lead)
    v(1fr)
    center-lines(([Québec, Canada],if has(get("copyright_year")) {[© #name, #get("copyright_year")]} else {[]}))
  })
  if has(at("body")) or has(abs) or has(at("bibliography")) or has(at("appendix")) or has(at("symbols")) or has(at("abbreviations")) or has(at("dedication")) or has(at("acknowledgements")) or has(at("preface")) or has(at("introduction")) or has(at("conclusion")) or has(at("ethics_statement")) or has(at("index")) {
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:36pt-sz,header:none)
    if has(abs) {front-heading([RÉSUMÉ],{set par(first-line-indent:(amount:1cm,all:true),leading:single,spacing:single,justify:true);abs;keyword-note})}
    front-heading([TABLE DES MATIÈRES],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(width:100%,above:if e.level==1 {lead} else {single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none {[]} else {e.prefix()}, [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[LISTE DES TABLEAUX]),(image,[LISTE DES FIGURES])) {
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>=1 {
          front-heading(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          })
        }
      }
    }
    front-slot("symbols",[LISTE DES SIGLES])
    front-slot("abbreviations",[LISTE DES ABRÉVIATIONS])
    front-slot("dedication",[DÉDICACE])
    front-slot("acknowledgements",[REMERCIEMENTS])
    front-slot("preface",[AVANT-PROPOS])
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:36pt-sz)
    counter(page).update(1)
    front-slot("introduction",[INTRODUCTION])
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapitre])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+3pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPITRE #context counter(heading).display("1") #linebreak() #upper(it.body)
    ]))
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(weight:"regular",style:"italic")
    show heading.where(level:5):set text(weight:"regular")
    show heading.where(level:6):set text(weight:"regular",style:"italic")
    set par(first-line-indent:(amount:1cm,all:true),leading:lead,spacing:lead,justify:true)
    set math.equation(numbering:"(1)")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure(supplement:[Tableau])
    show figure.where(kind:image):set figure(supplement:[Figure])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")) {
      for node in seq(at("body")) {
        if is-top(node) {pagebreak(weak:true)}
        node
      }
    }
    if not has(abs) {keyword-note}
    front-slot("conclusion",[CONCLUSION])
    if has(at("bibliography")) {
      front-heading("LISTE DE RÉFÉRENCES",{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    front-slot("ethics_statement",[CERTIFICATION ÉTHIQUE])
    if has(at("appendix")) {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A",supplement:[Annexe])
      show heading.where(level:1):set heading(supplement:[Annexe])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        ANNEXE #context counter(heading).display("A") #linebreak() #it.body
      ]))
      
      if not app.any(is-top) {heading(level:1,[Supplementary Material])}
      for node in app {if is-top(node) {pagebreak(weak:true) };node}
    }
    front-slot("index",[INDEX])
  } else {keyword-note}
}
