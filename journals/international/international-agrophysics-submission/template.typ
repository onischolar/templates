#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let s(k)=slots.at(if not named and k in ("funding","author-contributions","conflicts","data-availability","ethics","ai-declaration"){k+"-blind"}else{k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let authors=if named{meta.authors}else{()}
  let labels=("research":"Research article","review":"Review article","short":"Short communication")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:11pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:18pt,below:9pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:5):set text(size:11pt,weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt,spacing:9pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:10pt,below:10pt)
  set table(inset:4pt,align:left+top,stroke:(left:none,right:none,top:.5pt+black,bottom:.5pt+black))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[Eq.])
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let part-title(t)={heading(numbering:none,t);title()}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
  let identity()=if named{
    if authors.len()>0{
      block(width:100%,below:6pt,authors.map(a=>{
        let marks=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1))
        [#a.name#if marks.len()>0{super(marks.join(","))}#if a in contacts{super("*")}]
      }).join([, ]))
      for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
      for a in authors{
        let values=("department","location","address","present_address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if values.len()>0 or a in contacts{block(width:100%,[#a.name#if a in contacts{[ (Corresponding author)]}#if values.len()>0{[: #values.join("; ")]}])}
      }
    }
    section("Contact details","contact-details")
  }
  let abstract()={
    let parts=(("abstract-background",[Background and Aims]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
    if present("abstract") or parts.any(x=>present(x.first())){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      for (k,label) in parts{if present(k){block([#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:8pt,entry-spacing:11pt,hanging-indent:16pt)}
    else{s("bib_manual")}
  }
  let highlights()={
    part-title([Highlights])
    s("highlights")
  }
  let graphical()={
    part-title([Graphical abstract])
    s("graphical-abstract")
  }
  let declarations()={
    part-title([Declaration of Interest Statement])
    if named and g("conflict_status")=="none" and not present("conflicts"){
      [The authors declare that they have no known competing financial interests or personal relationships that could have appeared to influence the work reported in this paper.]
    }else{s("conflicts")}
  }
  let cover()={
    part-title([Cover letter])
    if named{identity();s("cover-letter");section("Suggested reviewers","reviewer-suggestions")}
  }
  let supplement()={
    part-title([Supplementary material])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    s("supplement")
    section("Supplementary material captions","supplementary-caption")
  }
  if mode=="title-page"{title();identity();return}
  if mode=="highlights"{highlights();return}
  if mode=="graphical-abstract"{graphical();return}
  if mode=="declaration"{declarations();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{supplement();return}
  title()
  if has(g("article_type",d:"research")){block(text(style:"italic",labels.at(g("article_type",d:"research"))))}
  if named{identity()}
  abstract()
  let body=s("body")
  let items=if has(body){body.at("children",default:(body,))}else{()}
  let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("methods","materials and methods","method"))
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
  for (i,x) in items.enumerate(){if stop!=none and i==stop{section("AI use declaration","ai-declaration")};x}
  if stop==none{section("AI use declaration","ai-declaration")}
  s("figures");s("tables")
  if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if present("author-contributions") or (named and authors.len()>1){
    heading(numbering:none)[Authors' Contributions]
    s("author-contributions")
    if named and g("authors_approved",d:false){parbreak();[All authors have read and agreed to the published version of the manuscript.]}
  }
  if named{section("Acknowledgements","acknowledgements")}
  section("Funding","funding")
  section("Data availability","data-availability")
  section("Ethics statement","ethics")
  references()
  section("Additional figure legends","figure-legends")
  section("Additional table legends","table-legends")
  if present("highlights"){
    if mode=="complete"{pagebreak(weak:true);highlights()}
    else{block([Highlights are supplied separately.])}
  }
  if present("graphical-abstract"){
    if mode=="complete"{pagebreak(weak:true);graphical()}
    else{block([Graphical abstract is supplied separately.])}
  }
  if present("conflicts") or (named and g("conflict_status")=="none"){
    if mode=="complete"{pagebreak(weak:true);declarations()}
    else{block([Declaration of Interest Statement is supplied separately.])}
  }
  if present("supplement") or present("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}
    else{block([Supplementary material is supplied separately.])}
  }
  if named and (present("cover-letter") or present("reviewer-suggestions")){
    if mode=="complete"{pagebreak(weak:true);cover()}
    else{block([Cover letter and reviewer suggestions are supplied separately.])}
  }
}
