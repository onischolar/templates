#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai_statement": slots.at("ai_statement-blind", default: none))} else {slots}
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { str(x) }
  }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name).filter(n => n not in (none, "")) }
  let title = meta.at("title", default: "")
  let local = val("language") == "fi"
  let tr(a,b) = if local { b } else { a }
  let work = ("body","abstract","abstract-en","abstract-fi","acknowledgements","bibliography","appendix","ai_statement","original_publications","contribution","article-title-pages","abbreviations","summary","dedication").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let arial=("Arial",)+latin-sans
  set page(width:176mm,height:250mm,margin:(left:20mm,right:20mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:arial,size:11pt,lang:tr("en","fi"),top-edge:0.85em,bottom-edge:-0.15em)
  set par(justify:true,leading:3pt,spacing:12pt,first-line-indent:0pt)
  set heading(numbering:"1.1",supplement:tr([Section],[Luku]))
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(justify:false,leading:4pt,first-line-indent:0pt)
  show heading:set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(size:20pt)
  show heading.where(level:1):set block(above:0pt,below:30pt)
  show heading.where(level:2):set text(size:17pt)
  show heading.where(level:3):set text(size:15pt)
  show heading.where(level:4):set text(size:14pt,weight:"regular")
  show heading.where(level:4):set heading(numbering:none,outlined:false)
  show heading.where(level:5):set text(size:14pt,weight:"regular")
  show heading.where(level:5):set heading(numbering:none,outlined:false)
  show heading.where(level:6):set text(size:14pt,weight:"regular")
  show heading.where(level:6):set heading(numbering:none,outlined:false)
  set figure(numbering:"1",gap:6pt)
  set table(align:left+top)
  show table:set text(size:10pt)
  show figure.caption:set align(left)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set par(justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:image):set figure(supplement:tr([Fig.],[Kuva]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Taulukko]))
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:9pt)
  set math.equation(numbering:"(1)")
  let ab-en=if local {if has("abstract-en") {"abstract-en"}else{""}} else if has("abstract") {"abstract"}else{"abstract-en"}
  let ab-fi=if local and has("abstract") {"abstract"}else{"abstract-fi"}
  let ab(k,lab,ti,keys,keylabel,school)=if k!="" and has(k) {
    {
      set text(font:arial,size:11pt)
      set par(justify:true,spacing:12pt,first-line-indent:0pt)
      if names.len()>0 { names.join([, ]); [ , ] }
      strong(ti)
      linebreak()
      school
      if val("faculty")!="" {[; #val("faculty")]}
      linebreak()
      if val("series")!="" {val("series");linebreak()}
      if val("year")!="" { val("year");linebreak() }
      tr([Oulu, Finland],[Oulu])
      v(14pt)
      align(center,strong(lab))
      s(k)
      if keys not in (none,"",[]) {v(6pt);[#strong(keylabel) #keys]}
    }
    pagebreak(weak:true)
  }
  if not has("abstract") and not has("abstract-fi") and not has("abstract-en") {
    block(width:100%,{
      set par(justify:false,spacing:8pt)
      block(width:100%,text(size:20pt,weight:"bold",title))
      if val("subtitle")!="" {block(width:100%,val("subtitle"))}
      if names.len()>0 {block(width:100%,names.join(linebreak()))}
      block(width:100%,tr([University of Oulu Graduate School],[Oulun yliopiston tutkijakoulu]))
      if val("faculty")!="" {block(width:100%,val("faculty"))}
      if val("date")!="" {block(width:100%,val("date"))}
    })
    if work {pagebreak(weak:true)}
  } else {
    ab(ab-en,[Abstract],if local and val("title_en")!="" {val("title_en")} else {title},if local {val("keywords_en")} else {meta.keywords},[Keywords:],[University of Oulu Graduate School])
    ab(ab-fi,[Tiivistelmä],if local {title}else{val("title_local")},if local {meta.keywords}else{val("keywords_local")},[Asiasanat:],[Oulun yliopiston tutkijakoulu])
  }
  if work {
    set page(numbering:"1",number-align:bottom+right,footer-descent:30%)
    let front(k,l)=if has(k) {
      pagebreak(weak:true)
      heading(numbering:none,l)
      s(k)
      pagebreak(weak:true)
    }
    if has("dedication") {
      align(horizon+center,emph(s("dedication")))
      pagebreak(weak:true)
    }
    if not meta.is_blind {front("acknowledgements",tr([Acknowledgements],[Kiitokset]))}
    front("ai_statement",tr([Report on the use of artificial intelligence],[Selvitys tekoälyn käytöstä]))
    front("abbreviations",tr([Abbreviations and symbols],[Lyhenteet ja symbolit]))
    front("original_publications",tr([List of original publications],[Luettelo alkuperäisjulkaisuista]))
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Contents],[Sisällys]))
      show outline.entry:set text(size:11pt)
      show outline.entry:set block(above:0pt,below:3pt)
      outline(title:none,depth:3,indent:14pt)
      pagebreak(weak:true)
    }
    if has("body") {
      show heading.where(level:1):it=>{
        if it.numbering!=none {pagebreak(weak:true)}
        it
      }
      s("body")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Lähteet]))
      render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:6pt,hanging-indent:6pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      heading(numbering:none,tr([Appendices],[Liitteet]))
      set heading(numbering:"A.1",supplement:tr([Appendix],[Liite]))
      s("appendix")
    }
    front("article-title-pages",tr([Original publications],[Alkuperäisjulkaisut]))
  }
}
