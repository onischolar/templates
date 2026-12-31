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

  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:30mm),numbering:none)
  let book = ("Book Antiqua",) + latin-serif
  set text(font:book,lang:tr("en","fi"),size:12pt,top-edge:0.85em,bottom-edge:-0.18em)
  set par(justify:true,leading:3pt,spacing:3pt,first-line-indent:10mm)
  set heading(numbering:"1.1",supplement:tr([Section],[Luku]))
  show heading:set text(font:book,size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:28pt,below:28pt)
  show heading.where(level:3):set block(above:14pt,below:14pt)
  show heading.where(level:1):it=>{
    if it.numbering == none { text(size:14pt,upper(it)) } else { upper(it) }
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[  ])
  show figure.where(kind:image):set figure(supplement:tr([FIGURE],[KUVIO]))
  show figure.where(kind:table):set figure(supplement:tr([TABLE],[TAULUKKO]))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:14pt,below:14pt)
  show figure.where(kind:image):set block(above:14pt,below:14pt)
  set table(align:left+top)
  show table:set text(size:10.5pt)
  show footnote.entry:set text(font:book,size:10.5pt)
  set math.equation(numbering:"(1)")
  let title-leaf = title not in (none,"",[]) or names.len()>0 or val("date")!="" or val("defence_place")!=""
  if title-leaf {
    set align(left)
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:6pt)
    block(width:100%,text(size:12pt,title))
    if val("subtitle")!="" { block(width:100%,val("subtitle")) }
    if names.len()>0 { block(width:100%,names.join(linebreak())) }
    v(10pt)
    if val("date")!="" { block(width:100%,val("date")) }
    if val("defence_place")!="" { block(width:100%,val("defence_place")) }
  }
  if work {
    if title-leaf {pagebreak(to:"odd")}
    let ab-en=if local { if has("abstract-en") { "abstract-en" } else { "" } } else if has("abstract") { "abstract" } else { "abstract-en" }
    let ab-fi=if local and has("abstract") { "abstract" } else {"abstract-fi"}
    let abs(k,l,ti,keys,keylabel)=if k!="" and has(k) {
      {
        set par(justify:false,first-line-indent:0pt,spacing:6pt)
        heading(numbering:none,outlined:false,l)
        if not meta.is_blind and names.len()>0 { names.join([, ]) ;linebreak() }
        ti
        v(8pt)
        s(k)
        if keys not in (none,"",[]) {v(8pt);[#keylabel #keys]}
      }
      pagebreak(weak:true)
    }
    abs(ab-en,[Abstract],if local and val("title_en")!="" {val("title_en")} else {title},if local {val("keywords_en")} else {meta.keywords},[Keywords:])
    abs(ab-fi,[Tiivistelmä],if local {title} else {val("title_local")},if local {meta.keywords}else{val("keywords_local")},[Avainsanat:])
    if not meta.is_blind and (val("faculty")!="" or val("supervisor")!="" or val("reviewers")!="" or val("opponent")!="" or val("author_email")!="" or val("author_orcid")!="") {
      set par(justify:false,first-line-indent:0pt,spacing:10pt)
      grid(columns:(38mm,1fr),gutter:6pt,align:left+top,
        tr([Author],[Tekijä]),{names.join(linebreak()); linebreak();val("faculty");linebreak();[University of Jyväskylä];linebreak();val("author_email");linebreak();val("author_orcid")},
        tr([Supervisors],[Ohjaajat]),val("supervisor"),
        tr([Preliminary examiners],[Esitarkastajat]),val("reviewers"),
        tr([Opponent],[Vastaväittäjä]),val("opponent"))
      pagebreak(weak:true)
    }
    let front(k,l)=if has(k) {
      heading(numbering:none,outlined:false,l)
      s(k)
      pagebreak(weak:true)
    }
    if not meta.is_blind {front("acknowledgements",tr([Foreword / Acknowledgements],[Esipuhe / Kiitokset]))}
    front("original_publications",tr([Original Publications],[Alkuperäisjulkaisut]))
    front("contribution",tr([Author Contribution],[Tekijän osuus]))
    context if query(figure.where(kind:image)).len()>0 {
      outline(title:tr([Figures],[Kuviot]),target:figure.where(kind:image))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table)).len()>0 {
      outline(title:tr([Tables],[Taulukot]),target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    front("abbreviations",tr([List of Abbreviations],[Lyhenteet]))
    if has("ai_statement") { front("ai_statement",tr([Statement on Using Generative AI],[Selvitys generatiivisen tekoälyn käytöstä])) }
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Contents],[Sisällys]))
      show outline.entry:set text(size:11pt)
      show outline.entry:set block(above:0pt,below:2pt)
      outline(title:none,depth:5,indent:12pt)
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:center+bottom,footer-descent:35%)
    if has("body") {
      show heading.where(level:1):it=>{
        if it.numbering != none {pagebreak(weak:true);v(168pt)}
        it
      }
      s("body")
    }
    if has("summary") {
      pagebreak(weak:true)
      heading(numbering:none,tr([Summary],[Yhteenveto]))
      s("summary")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Lähteet]))
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt,hanging-indent:10mm)
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      heading(numbering:none,tr([Appendices],[Liitteet]))
      set heading(numbering:"A.1",supplement:tr([Appendix],[Liite]))
      s("appendix")
    }
    if has("article-title-pages") {
      pagebreak(weak:true)
      heading(numbering:none,tr([Original Publications],[Alkuperäisjulkaisut]))
      s("article-title-pages")
    }
  }
}
