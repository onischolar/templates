#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { str(x) }
  }
  let english = val("language") == "en"
  let tr(fr, en) = if english { en } else { fr }
  let title = meta.at("title", default: "")
  let named = not meta.at("is_blind", default: false)
  let names = if named { meta.at("authors", default: ()).map(a => a.name).filter(has) } else { () }
  let lead = 2pt
  let font = latin-serif
  let slots-used = ("body", "abstract", "abstract-fr", "abstract-en", "dedication", "acknowledgements", "extended-abstract", "abbreviations", "bibliography", "bib_manual", "appendix", "index", "primary-sources").any(k => has(s(k)))
  let merge-a(k, primary) = {
    let a = s(k)
    let b = if primary { s("abstract") } else { none }
    if has(a) and has(b) {
      if a == b { a } else { b; parbreak(); a }
    } else if has(a) { a } else { b }
  }
  let fr = merge-a("abstract-fr", not english)
  let en = merge-a("abstract-en", english)
  let title-fr = if english { val("title_fr") } else { title }
  let title-en = if english { title } else { val("title_en") }
  let kw(k, primary) = {
    let explicit = val(k).split(regex("\s*[,;]\s*")).filter(has)
    let implicit = if primary { meta.at("keywords_list", default: ()) } else { () }
    let items = implicit
    let both = items
    for x in explicit { if x not in both { both.push(x) } }
    both.join(", ")
  }
  let fields(x) = x.split(regex("\s*;\s*")).filter(has).map(row => {
    let items = row.split(regex("\s*\|\s*"))
    (items.first(), items.slice(1).join(", "))
  }).flatten()
  show: oni-academic-defaults
  set document(title: if has(title) { title } else { [Thèse] }, author: names)
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 15mm, bottom: 20mm), numbering: none)
  set text(font: font, size: 12pt, lang: tr("fr", "en"), top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: 7pt + lead, first-line-indent: 0pt, justify: true)

  let name = if not named { [] } else if val("author_display") != "" { val("author_display") } else { names.join(linebreak()) }
  let blue=rgb("#4e82a8")
  {
    set page(margin:(left:17mm,right:17mm,top:15mm,bottom:18mm))
    set text(font:latin-sans,size:11pt,lang:"fr")
    set par(leading:2pt,spacing:4pt,justify:false)
    align(center,text(size:15pt,weight:"bold")[UNIVERSITÉ DE PAU ET DES PAYS DE L’ADOUR])
    if val("joint_institution") != "" { parbreak(); align(center,strong(val("joint_institution"))) }
    v(8mm)
    block(width:100%,stroke:(left:3pt+rgb("#5bafdb")),inset:(left:8pt,top:2pt,bottom:4pt),{
      text(font:latin-serif,size:18pt,weight:"bold",style:"italic",fill:blue)[THÈSE DE DOCTORAT]
      if val("doctoral_school")!="" { parbreak();text(size:14pt,val("doctoral_school")) }
      v(8pt)
      if val("date")!="" { [Présentée et soutenue le : #val("date")];parbreak() }
      if has(name) { [Par : #name];parbreak() }
      v(5pt)
      [Thèse pour obtenir le grade de]
      parbreak()
      strong[Docteur de l’Université de Pau et des Pays de l’Adour]
      if val("discipline") != "" { parbreak(); val("discipline") }
      if val("joint_institution") != "" {
        parbreak()
        strong[Docteur de #val("joint_institution")]
        if val("joint_discipline") != "" { parbreak();val("joint_discipline") }
      }
      if val("research_unit") != "" { parbreak();val("research_unit") }
      v(9mm)
      if has(title) { block(width:100%,text(font:latin-serif,size:15pt,weight:"bold",style:"italic",align(center,title))) }
      if val("subtitle") != "" { align(center,text(font:latin-serif,weight:"bold",style:"italic",val("subtitle"))) }
    })
    if named and val("supervisor")!="" {
      block(width:100%,fill:blue,inset:5pt,text(fill:white)[Thèse dirigée par : #val("supervisor")])
    }
    if named and val("jury")!="" {
      let jurors=val("jury").split(regex("\s*;\s*")).filter(has).map(row=>{
        let a=row.split(regex("\s*\|\s*"))
        (a.first(),a.at(1,default:""),if a.len()>2 {a.slice(2).join(", ")} else {""})
      }).flatten()
      block(width:100%,fill:rgb("#d8eaf5"),inset:6pt,{
        strong[JURY]
        v(3pt)
        set text(size:10pt)
        grid(columns:(.8fr,1fr,2fr),gutter:5pt,row-gutter:4pt,align:left+top,..jurors)
      })
    }
  }
  if slots-used {
    set page(numbering:"1",number-align:center+bottom,margin:(left:25mm,right:25mm,top:15mm,bottom:20mm),header:if val("running_title")!="" {align(center,text(size:9pt,val("running_title")))})
    pagebreak(weak:true)
    set heading(numbering:"1.1")
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:2):set text(size:14pt)
    show heading:set block(width:100%,sticky:true,above:15pt,below:8pt)
    show heading:set par(justify:false)
    set table(align:left+top)
    set figure(gap:6pt)
    show figure.caption:set block(width:100%)
    show figure.caption:set align(left)
    show figure.caption:set par(justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    let front(k,l)=if has(s(k)){heading(numbering:none,outlined:false,l);s(k);pagebreak(weak:true)}
    let summary(t,a,l,k,keylabel,lg)=if has(a){
      set text(lang:lg)
      heading(numbering:none,outlined:false,l)
      if has(t){strong(t);parbreak()}
      a
      if has(k){parbreak();[#strong(keylabel) #k]}
      pagebreak(weak:true)
    }
    let summaries()={
      summary(title-fr,fr,[Résumé],kw("keywords_fr",not english),[Mots-clés :],"fr")
      summary(title-en,en,[Abstract],kw("keywords_en",english),[Keywords:],"en")
    }
    if named { front("dedication",tr([Dédicace],[Dedication]));front("acknowledgements",tr([Remerciements],[Acknowledgements])) }
    if val("abstract_position") != "back" { summaries() }
    front("extended-abstract",[Résumé substantiel en français])
    front("abbreviations",[Abréviations])
    let contents(l,depth)=context if query(heading.where(outlined:true)).len()>0{
      heading(numbering:none,outlined:false,l)
      show outline.entry:set block(above:0pt,below:4pt)
      show outline.entry.where(level:1):set block(above:8pt,below:4pt)
      outline(title:none,depth:depth)
      pagebreak(weak:true)
    }
    contents([Sommaire],1)
    if has(s("body")){s("body")}
    if has(s("primary-sources")) {
      pagebreak(weak:true)
      heading(numbering:none,[Sources primaires])
      s("primary-sources")
    }
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,tr([Bibliographie],[References]))
      if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      heading(numbering:none,tr([Annexes],[Appendices]))
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: tr([Annexe],[Appendix]))
      s("appendix")
    }
    front("index",[Index])
    pagebreak(weak:true)
    contents([Table des matières],6)
    if val("abstract_position") == "back" { summaries() }
  }
}
