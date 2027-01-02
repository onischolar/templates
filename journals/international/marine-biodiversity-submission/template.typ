#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=get("document_part",d:"main")
  let appendix-online=get("appendix_location",d:"inline")=="online"
  let article-type=get("article_type",d:"research")
  let oceanarium=article-type=="oceanarium"
  let field(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode in ("main","complete")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:12pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:5pt,spacing:8pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:4pt,align:left+top)
  show table:set par.line(numbering:none)
  show table.cell:set par(leading:5pt,spacing:6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:e=>context{
    if not query(<mb-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<mb-source-note>).any(m=>m.value==e.note.location()){e}
  }
  let table-body(b)=context{
    let owner=here()
    counter("mb-table-note").update(0)
    {
      show footnote:f=>{
        counter("mb-table-note").step()
        context {
          let mark=numbering("a",counter("mb-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<mb-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<mb-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let captions(p)={
    if p.title!=none or p.number!=none{
      block(width:100%,sticky:p.above,[#if p.number!=none{strong(p.number)} #if p.title!=none{p.title}])
    }
    if p.translated!=none{block(p.translated)}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{captions(p);v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{captions(p)}
      if p.note!=none{block(p.note)}
    }else{
      p.body
      captions(p)
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  })
  let section(t,k,required:false)=if present(k) or required{heading(numbering:none,t);s(k);parbreak()}
  let title()={
    if has(meta.title){block(width:100%,below:8pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
    let kinds=(research:"Original Paper",review:"Review",short:"Short Communication",oceanarium:"Oceanarium",perspective:"Perspective")
    block(text(style:"italic",kinds.at(article-type,default:"Original Paper")))
    if named{
      let contacts=people.filter(a=>a.at("corresponding",default:false))
      let fallback=people.find(a=>has(a.at("email",default:"")))
      if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
      for a in people{
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
        let details=units+("department","location","address","present_address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
        if a in contacts{details.push("Corresponding author")}
        block(width:100%,[#a.name#if details.len()>0{[: #details.join("; ")]}])
      }
      section("Contact details","contact-details")
    }
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let cover()=if named{
    heading(numbering:none)[Cover letter]
    title()
    s("cover-letter")
    section("Suggested reviewers","reviewer-suggestions")
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body]))
    oni-run-in-headings(s("appendix"),levels:(4,5,6))
  }
  let supplement()={
    if has(meta.title){block(strong(meta.title))}
    block([Marine Biodiversity])
    if named{
      for a in people{
        block([#a.name#if has(a.at("email",default:"")){[ · #a.email]}])
        for u in a.at("affiliation_list",default:()){block(u.name)}
      }
    }
    heading(numbering:none)[Supplementary Information]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    if appendix-online{appendix()}
    s("supplement-description")
    s("supplement")
  }
  let capture(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<mb-art>])
  }
  let artwork(individual:false)=context{
    for (i,x) in query(<mb-art>).map(m=>m.value).enumerate(){
      if individual and i>0{pagebreak(weak:true)}
      align(center,x.body)
      if x.n!=none or x.title!=none{block([#strong[Fig. #x.n] #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  let collect()={
    show figure.where(kind:image):capture
    show selector(table).or(figure.where(kind:table)).or(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<mb-source-note>])}
    pdf.artifact({s("body");s("figures");s("tables");if not appendix-online{appendix()}})
  }
  if mode=="title"{title();abstract();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{supplement();refs();return}
  if mode=="figures"{collect();artwork(individual:true);return}
  title()
  if oceanarium{artwork()}
  abstract()
  let ai=field("ai-declaration")
  let nodes=if present("body"){s("body").at("children",default:(s("body"),))}else{()}
  let mi=nodes.position(n=>n.func()==heading and n.depth==1 and lower(number-text(n.body)) in ("methods","materials and methods","material and methods","methodology"))
  let stop=if mi==none{none}else{let next=nodes.slice(mi+1).position(n=>n.func()==heading and n.depth==1);if next==none{nodes.len()}else{mi+1+next}}
  {
    show figure.where(kind:image):f=>if oceanarium{context if f.counter.at(f.location()).first()==1{capture(f)}else{f}}else{f}
    if stop!=none{
      oni-run-in-headings(nodes.slice(0,stop).join(),levels:(4,5,6))
      if present(ai){section("AI disclosure",ai)}
      oni-run-in-headings(nodes.slice(stop).join(),levels:(4,5,6))
    }else{oni-run-in-headings(nodes.join(),levels:(4,5,6))}
    s("tables")
    s("figures")
  }
  if not appendix-online{appendix()}
  section("Additional figure legends","figure-legends")
  section("Author Contribution Statement",field("author-contributions"),required:present("body"))
  if named{section("Acknowledgements","acknowledgements")}
  section("Funding",field("funding"))
  if present(ai) and stop==none{section("AI disclosure",ai)}
  if present("body") or present(field("conflicts")){
    heading(numbering:none)[Compliance with Ethical Standards]
    section("Competing Interests",field("conflicts"),required:true)
    section("Ethics approval",field("ethics"),required:present("body"))
    section("Consent",field("consent"))
    section("Sampling and field studies",field("sampling-statement"),required:present("body"))
  }
  section("Data availability",field("data-availability"),required:present("body"))
  refs()
  let supp=(appendix-online and present("appendix")) or present("supplement") or present("supplement-description")
  if mode=="complete"{
    if supp{pagebreak(weak:true);supplement()}
    if named and (present("cover-letter") or present("reviewer-suggestions")){pagebreak(weak:true);cover()}
  }else{
    if appendix-online and present("appendix"){block[The appendix is supplied separately as an Online Resource.]}
    if present("supplement") or present("supplement-description"){block[Supplementary information is supplied separately as Online Resources.]}
    if named and (present("cover-letter") or present("reviewer-suggestions")){block([Cover letter accompanies the submission separately.])}
  }
}
