#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let g(key,default:"")=meta.at(key,default:default)
  let s(key)=slots.at(key,default:none)
  let has(c)=c not in ("",none,[],[ ])
  let part(k,title)=if has(s(k)){heading(numbering:none,title);s(k)}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let mode=g("output_part",default:"manuscript")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:12pt,spacing:12pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:14pt,below:14pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt)
  if mode=="supplement" {
    if has(meta.title){block(below:14pt,sticky:true,strong([Supplementary material for #meta.title]))}
    if authors.len()>0{block(below:10pt,authors.map(a=>a.name).join(", "))}
    counter(heading).update(0)
    set heading(numbering:"S1.1",supplement:[Section])
    set figure(numbering:n=>[S#n])
    set math.equation(numbering:n=>[(S#n)])
    s("supplementary")
    if has(s("supplementary")) and (has(s("bibliography")) or has(s("bib_manual"))){
      heading(numbering:none)[Supplemental references]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)}
      else{s("bib_manual")}
    }
    return
  }
  if has(meta.title) {
    block(width:100%,below:14pt,sticky:true,{
      if has(g("article_type")){text(size:12pt,g("article_type"));parbreak()}
      text(size:16pt,weight:"bold",meta.title)
    })
  }
  if authors.len()>0{
    block(width:100%,below:12pt,authors.map(a=>{
      let marks=units(a).map(u=>str(affiliations.position(x=>x==u)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", "))
    for (i,u) in affiliations.enumerate(){[#super(str(i+1)) #u];parbreak()}
    let cs=authors.filter(a=>a.at("corresponding",default:false))
    if cs.len()==0{cs=authors.filter(a=>a.at("email",default:"")!="").slice(0,calc.min(1,authors.filter(a=>a.at("email",default:"")!="").len()))}
    for a in cs{
      [*Correspondence:* #a.name#if a.at("email",default:"")!=""{[, #link("mailto:"+a.email,a.email)]}]
      if has(g("correspondence_address")){[, #g("correspondence_address")]}
      parbreak()
    }
  }
  part("context-scale",[CONTEXT & SCALE])
  part("abstract",[SUMMARY])
  if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
  part("highlights",[HIGHLIGHTS])
  slots.body
  part("experimental-procedures",[EXPERIMENTAL PROCEDURES])
  if ("resource-availability" in slots or "lead-contact" in slots or "materials-availability" in slots or "data-availability" in slots) {
    heading(numbering:none)[RESOURCE AVAILABILITY]
    s("resource-availability")
    if named{part("lead-contact",[Lead contact])}
    part("materials-availability",[Materials availability])
    part("data-availability",[Data and code availability])
  }
  if named{part("acknowledgements",[ACKNOWLEDGMENTS]);part("author-contributions",[AUTHOR CONTRIBUTIONS]);part("competing-interests",[DECLARATION OF INTERESTS])}
  if mode != "supplement" {
    if slots.at("supplementary", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material: Not included in this submission — export Export part → Supplementary material.]))
    }
  }
  part("supplemental-information",[SUPPLEMENTAL INFORMATION])
  if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }
  part("tables",[Tables])
  if has(s("figure-legends")){pagebreak(weak:true);part("figure-legends",[Figure legends])}
  part("figures",[Figures])
}
