#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let corresponding=authors.find(a=>a.at("corresponding",default:false))
  if corresponding==none{corresponding=authors.find(a=>has(a.at("email",default:"")))}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:10pt,justify:false)
  
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if corresponding!=none and a.name==corresponding.name{super("*")}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}])
        }
      }
      if corresponding!=none{[*Corresponding author:* #corresponding.name];parbreak()}
    }
    if has(g("short_title")){[*Running title:* #g("short_title")];parbreak()}
    section("correspondence",[Correspondence])
    section("present-addresses",[Present addresses])
    for (k,h) in (("article_type",[Article type]),("abstract_word_count",[Abstract words]),("manuscript_word_count",[Manuscript words]),("reference_count",[References]),("figure_count",[Figures]),("table_count",[Tables]),("corresponding_phone",[Telephone])){
      if has(g(k)){block([#strong(h): #g(k)])}
    }
    
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:5pt,entry-spacing:6pt,hanging-indent:1.5em)}
    else{s("bib_manual")}
  }
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  let supplement()={
    heading(numbering:none)[Supporting information]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    {
      show figure.where(kind:image):set figure(numbering:"S1")
      show figure.where(kind:table):set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      s("supporting-information")
      s("supplementary")
    }
  }
  let appendix() = if has(s("appendix")) { context {
    let saved = (counter(heading), counter(figure.where(kind: table)), counter(figure.where(kind: image)), counter(math.equation)).map(c => (c,c.get()))
    let ap = s("appendix")
    let parts = ap.fields().at("children", default: (ap,))
    let starts = range(parts.len()).filter(i => parts.at(i).func() == heading and parts.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let start = if i == 0 {0} else {starts.at(i)}
      let stop = starts.at(i + 1, default: parts.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 {letter} else {letter + "." + n.pos().slice(1).map(str).join(".")})
        show heading.where(level: 1): h => block(width: 100%, above: 16pt, below: 8pt, sticky: true, strong([Appendix #letter.#if h.body != [Appendix] { [ #h.body] }]))
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 {heading(level: 1)[Appendix]}
        parts.slice(start, stop).join()
      }
    }
    for (c,n) in saved { c.update(n) }
  } }
  
  
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture-art(body,kind)={
    show figure:f=>context{
      if f.kind==kind{
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<cl-separate-art>])
      }
    }
    show table:t=>if kind==table{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<cl-separate-art>])}
    show text:none
    show raw:none
    show quote:q=>q.body
    show line:none
    show heading:none
    show ref:none
    show math.equation:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<cl-source-footnote>])}
    show list:none
    show enum:none
    show parbreak:none
    show pagebreak:none
    pdf.artifact(body)
  }
  let deferred(kind)=context{
    let artwork=kind==image
    let rows=query(<cl-separate-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    for (i,r) in rows.enumerate(){
      if i>0{pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  if mode in ("figures","tables"){
    let kind=if mode=="tables"{table}else{image}
    show footnote.entry:e=>context{if not query(<cl-source-footnote>).any(m=>m.value==e.note.location()){e}}
    title()
    capture-art({s("body");appendix();s("tables");s("figures")},kind)
    deferred(kind)
    if kind==image{section("figure-legends",[Figure captions])}
    return
  }
  if mode=="supplement"{supplement();refs();return}
  let graphical()={
    set page(numbering:none)
    set figure(numbering:none)
    show image:set image(width:100mm,height:80mm,fit:"contain")
    s("graphical-abstract")
  }
  if mode=="graphical-abstract"{graphical();return}
  if mode=="postable-abstract"{section("postable-abstract",[Social media summary]);return}
  title()
  if named{title-details()}
  
  let keywords=meta.keywords_list.sorted(key:k=>lower(k))
  if keywords.len()>0{block(width:100%,above:4pt,below:8pt,[*Keywords:* #keywords.join(", ")])}
  if has(s("abstract")){pagebreak(weak:true);section("abstract",[Abstract])}
  if has(s("body")){pagebreak(weak:true)}
  
  s("body")
  if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("author-contributions",[Author contributions])
    section("competing-interests",[Conflict of interest])
    section("data-availability",[Data availability statement])
    section("ethics-statement",[Ethics statement])
  }
  section("ai-declaration",[Declaration of AI use])
  
  section("supporting-note",[Supporting information])
  if mode in ("main","revision") and has-si{notice([Supporting information is supplied in a separate file.])}
  refs()
  appendix()
  section("tables",[Tables])
  section("figures",[Figures])
  section("figure-legends",[Figure captions])
  if mode in ("main","revision") and has(s("graphical-abstract")){notice([The social media image is supplied separately.])}
  if mode in ("main","revision") and has(s("postable-abstract")){notice([The social media summary is supplied separately.])}
  if mode=="preview"{
    if has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
    if has(s("postable-abstract")){pagebreak(weak:true);section("postable-abstract",[Social media summary])}
    if has-si{pagebreak(weak:true);supplement()}
  }
}
