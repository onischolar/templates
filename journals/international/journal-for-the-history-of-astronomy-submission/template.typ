#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:4em,right:0pt))
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let p(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let kind=m("article_type",default:"research")
  let required=kind=="research"
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:false),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set table(align:left+top)
  show table.cell:set par(leading:lead,spacing:lead)
  show footnote:f=>{counter("jha-note").step();context{let n=counter("jha-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<jha-note>]}}
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let part(k,label)=if p(k){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let val(k,status,explicit)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){explicit}else{[Not applicable.]}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let typ()=block((research:[Research article],"book-review":[Book review],obituary:[Obituary notice]).at(kind,default:[Research article]))
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let signatures()=if named{
    for a in authors{
      block(width:100%,[#a.name #if units(a).len()>0{[— #units(a).join("; ")]}])
      if has(a.at("orcid",default:"")){field([ORCID:],a.orcid)}
      if has(a.at("present_address",default:"")){field([Present address:],a.present_address)}
    }
    let cs=authors.filter(a=>a.at("corresponding",default:false))
    if cs.len()==0{let es=authors.filter(a=>has(a.at("email",default:"")));cs=es.slice(0,calc.min(1,es.len()))}
    for a in cs{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([Institutional address:],a.at("address",default:""))}
    field([Institutional address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
  }
  let decls()={
    if named{part("acknowledgements",[Acknowledgments]);heading(numbering:none)[Author Contributions];s("author-contributions");parbreak()}
    field([Writing assistance:],safe("writing-assistance"))
    heading(numbering:none)[Statements and Declarations]
    for (label,v) in (
      ([Ethical considerations],val("ethics","ethics_status",[Not applicable.])),
      ([Consent to participate],val("consent","consent_status",[Not applicable.])),
      ([Consent for publication],val("consent-publication","publication_consent_status",[Not applicable.])),
      ([Declaration of conflicting interest],val("conflict-of-interest","conflict_status",[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.])),
      ([Funding statement],val("funding","funding_status",[No financial support was received for this research.])),
      ([Data availability],val("data-availability","data_availability_status",[Not applicable.])),
    ){heading(level:2,numbering:none,label);v;parbreak()}
    field([AI disclosure:],safe("ai-disclosure"))
  }
  let abstracts()={
    if p("abstract") or has(safe("clinical-registration")){
      heading(numbering:none)[Abstract]
      if p("abstract"){s("abstract");parbreak()}
      field([Clinical trial registration:],safe("clinical-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let body()={
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let start=nodes.position(x=>x.func()==heading and x.depth==1 and x.body in ([Methods],[Materials and Methods],[Method]))
    let next=if start!=none{let r=nodes.enumerate().find(x=>x.at(0)>start and x.at(1).func()==heading and x.at(1).depth==1);if r!=none{r.at(0)}}else{none}
    let ethics()=if has(safe("ethics")){if start==none{heading(numbering:none)[Methods]};field([Ethical approval:],safe("ethics"))}
    for (i,x) in nodes.enumerate(){if i==next{ethics()};x}
    if next==none{ethics()}
    s("figures");s("tables")
  }
  let appendix()=if p("appendix"){
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let notes(after:none)=context{
    let scope=selector(<jha-note>).before(here())
    let boundary=if after!=none{query(<jha-boundary>).find(x=>x.value==after)}else{none}
    let items=query(if boundary==none{scope}else{scope.after(boundary.location())})
    if items.len()>0 or (after==none and p("notes")){
      heading(numbering:none)[Notes]
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      for item in items{block(width:100%,[#item.value.n. #item.value.body])}
      if after==none{s("notes")}
    }
  }
  let refs()=if p("bibliography") or p("bib_manual"){heading(numbering:none)[References];if p("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
  let supp()={pdf.artifact([#metadata("supplement")<jha-boundary>]);title();heading(numbering:none)[Supplementary material];s("supplementary");notes(after:"supplement");if mode=="supplement"{refs()}}
  if mode=="author-details"{typ();title();signatures();if named{decls()};notes()}
  else if mode=="cover-letter"{if named{typ();title();signatures();part("cover-letter",[Cover letter]);field([Writing assistance:],s("writing-assistance"));notes()}}
  else if mode=="supplement"{supp()}
  else{
    typ();title()
    signatures()
    if mode=="complete" and named{decls();pagebreak(weak:true);title()}
    abstracts();body();appendix();notes();refs()
    if mode=="complete"{if p("supplementary"){pagebreak(weak:true);supp()};if named and p("cover-letter"){pdf.artifact([#metadata("cover")<jha-boundary>]);part("cover-letter",[Cover letter]);notes(after:"cover")}}
    else{if named and ("acknowledgements","ethics","consent","consent-publication","funding","conflict-of-interest","data-availability","author-contributions","ai-disclosure","writing-assistance").any(p){block([Statements and declarations are supplied on the title page.])};if p("supplementary"){block([Supplementary material is supplied separately.])};if named and p("cover-letter"){block([Cover letter is supplied separately.])}}
  }
}
