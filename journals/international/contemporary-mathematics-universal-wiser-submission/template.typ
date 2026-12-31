#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let mode=g("document_part",d:"manuscript")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(all-units.position(v=>v==u)+1)).join(",")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.2pt,spacing:2.2pt,first-line-indent:(amount:1em,all:true),justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:12pt,below:9pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"bold",size:11pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(1)",number-align:right)
  let kinds=env-kinds.filter(k=>k!="proof")
  let envnum(n)=context{numbering(if query(<cm-appendix>).len()>0 and query(selector(<cm-appendix>).before(here())).len()>0{"A.1"}else{"1.1"},calc.max(1,counter(heading).get().first()),n)}
  show heading.where(level:1):h=>{if h.numbering!=none{for k in kinds{counter(figure.where(kind:k)).update(0)}};h}
  show figure.where(kind:"theorem"):set figure(numbering:envnum)
  show figure.where(kind:"lemma"):set figure(numbering:envnum)
  show figure.where(kind:"proposition"):set figure(numbering:envnum)
  show figure.where(kind:"corollary"):set figure(numbering:envnum)
  show figure.where(kind:"definition"):set figure(numbering:envnum)
  show figure.where(kind:"example"):set figure(numbering:envnum)
  show figure.where(kind:"remark"):set figure(numbering:envnum)
  show figure.where(kind:"algorithm"):set figure(numbering:envnum)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else if e!=none and e.func()==figure and e.kind in kinds and e.numbering!=none and r.supplement==auto{
      let p=e.location()
      let pat=if query(selector(<cm-appendix>).before(p)).len()>0{"A.1"}else{"1.1"}
      link(r.target,[#e.supplement #numbering(pat,calc.max(1,counter(heading).at(p).first()),counter(figure.where(kind:e.kind)).at(p).first())])
    }else{r}
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:2.2pt,spacing:2.2pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10pt)
  set table(inset:3pt)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:2.2pt,spacing:2.2pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let title-block()={
    align(center,block(above:0pt,below:12pt,strong(text(size:16pt,meta.title))))
  }
  if mode=="supplement"{
    title-block();head([Supplementary material],s("supplementary"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2.2pt,entry-spacing:2.2pt)}else{s("bib_manual")};return
  }
  let identity()=if named{
    align(center,block(above:4pt,text(size:11pt,weight:"bold",authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", "))))
    for (i,u) in all-units.enumerate(){align(center,block(above:2pt,text(size:11pt,[#super(str(i+1)) #u])))}
    for a in authors{
      let fields=(a.at("email",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("orcid",default:""),a.at("note",default:"")).filter(has)
      if fields.len()>0{align(center,block(above:2pt,text(size:10pt,[#a.name: #fields.join("; ")])))}
    }
    s("contact-details")
    s("title-note");s("author-note")
  }
  if mode in ("cover-letter","response-letter","title-page"){
    title-block()
    if named{identity();if mode=="cover-letter"{head([Cover letter],s("cover-letter"));head([Reviewer suggestions],s("reviewer-suggestions"))}}
    if mode=="response-letter"{head([Response to reviewers],safe("response-letter"))}
    return
  }
  title-block()
  identity()
  if has(s("abstract")){
    block(above:8pt,below:5pt,text(size:11pt,[#strong[Abstract:] #s("abstract")]))
  }
  if meta.keywords_list.len()>0{block(inset:(left:0pt),above:4pt,text(size:10pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))}
  if has(g("msc")){block(above:4pt,below:6pt,text(size:10pt,[#strong[MSC:] #g("msc")]))}
  slots.body
  s("tables");s("figures")
  if has(s("appendix")){
    [#metadata(none)<cm-appendix>]
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      for k in kinds{counter(figure.where(kind:k)).update(0)}
      block(above:12pt,below:9pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
    }
    s("appendix")
  }
  if named{head([Author contributions],s("author-contributions"))}
  head([Data availability],safe("data-availability"))
  head([AI declaration],s("ai-declaration"))
  if mode!="complete" and has(s("supplementary")){block([Supplementary material is supplied separately.])}
  if mode!="complete" and named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  if mode!="complete" and named and has(s("reviewer-suggestions")){block([Reviewer suggestions are supplied with the cover letter.])}
  if mode!="complete" and has(safe("response-letter")){block([The response to reviewers is supplied separately.])}
  if named and (has(s("acknowledgements")) or has(s("funding"))){heading(numbering:none)[Acknowledgements];s("acknowledgements");if has(s("funding")){parbreak();s("funding")}}
  heading(numbering:none)[Conflict of interest]
  if has(safe("competing-interests")){safe("competing-interests")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2.2pt,entry-spacing:2.2pt)}else{s("bib_manual")}
  }
  if named{head([Author biography],s("author-biography"))}
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);head([Supplementary material],s("supplementary"))}
  if named and mode=="complete"{
    if has(s("cover-letter")) or has(s("reviewer-suggestions")){pagebreak(weak:true);head([Cover letter],s("cover-letter"));head([Reviewer suggestions],s("reviewer-suggestions"))}
  }
  if mode=="complete" and has(safe("response-letter")){pagebreak(weak:true);head([Response to reviewers],safe("response-letter"))}
}
