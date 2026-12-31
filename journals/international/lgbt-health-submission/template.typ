#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let p(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let kind=m("article_type",default:"original")
  
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set table(align:left+top)
  show table.cell:set par(leading:lead,spacing:lead)
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let part(k,label)=if p(k){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let val(k,status,explicit)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){explicit}else{[Not applicable.]}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let typ()=block((original:[Original Article],review:[Review Article],short:[Short Report],perspective:[Perspective],book:[Book Review],letter:[Letter to the Editor],case:[Case Report]).at(kind,default:[Original Article]))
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
    if named{if p("acknowledgements") or p("pronouns"){heading(numbering:none)[Acknowledgments];s("acknowledgements");field([Pronouns:],s("pronouns"));parbreak()};heading(numbering:none)[Author Contributions];s("author-contributions");parbreak()}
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
    let parts=(("abstract-objective",[Purpose:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",if kind=="review"{[Conclusions:]}else{[Conclusion:]}))
    if p("abstract") or parts.any(x=>p(x.first())) or has(safe("clinical-registration")){
      if kind not in ("letter","book") or mode=="complete"{
        heading(numbering:none)[Abstract]
        if p("abstract"){s("abstract");parbreak()}
        for (k,label) in parts{if kind=="perspective"{if p(k){s(k);parbreak()}}else{field(label,s(k))}}
        field([Clinical trial registration:],safe("clinical-registration"))
      }else{block([This article type does not accept abstracts. The supplied abstract is retained in the complete manuscript.])}
    }
    if meta.keywords_list.len()>0{if kind!="letter" or mode=="complete"{field([Keywords:],meta.keywords_list.join("; "))}else{block([Letters do not include keywords; supplied keywords are retained in the complete manuscript.])}}
  }
  let body()={
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let start=nodes.position(x=>x.func()==heading and x.depth==1 and x.body in ([Methods],[Materials and Methods],[Method]))
    let next=if start!=none{let r=nodes.enumerate().find(x=>x.at(0)>start and x.at(1).func()==heading and x.at(1).depth==1);if r!=none{r.at(0)}}else{nodes.position(x=>x.func()==heading and x.depth==1 and x.body in ([Results],[Discussion],[Conclusions]))}
    let ethics()=if has(safe("ethics")) or has(safe("reflexivity")){if start==none{heading(numbering:none)[Methods]};field([Ethical approval:],safe("ethics"));field([Reflexivity/positionality:],safe("reflexivity"))}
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
  let refs()=if p("bibliography") or p("bib_manual"){heading(numbering:none)[References];if p("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}

  let supp()={title();heading(numbering:none)[Supplementary material];s("supplementary");if mode=="supplement"{refs()}}
  if mode=="author-details"{typ();title();if kind!="letter"{field([Running head:],m("running_title"))};signatures();decls()}
  else if mode=="cover-letter"{if named{typ();title();signatures();part("cover-letter",[Cover letter]);field([Writing assistance:],s("writing-assistance"))}}
  else if mode=="supplement"{supp()}
  else{
    typ();title();if named and kind!="letter"{field([Running head:],m("running_title"))};signatures();if kind=="book" or mode=="complete"{part("book-details",[Book details])}else if p("book-details"){block([Book details are only used for book reviews and are retained in the complete manuscript.])}
    abstracts()
    if kind=="letter" and mode!="complete"{{show heading:h=>block(h.body);body()}}
    else if kind=="book" and mode!="complete"{{show figure.where(kind:image):set figure(alt:"Figure not accepted in book reviews");show figure.where(kind:table):set figure(alt:"Table not accepted in book reviews");show figure:f=>block([Figures or tables are not accepted for book reviews; they are retained in the complete manuscript.]);show table:t=>pdf.artifact([Table is not accepted for book reviews; it is retained in the complete manuscript.]);body()}}
    else{body()}
    appendix();decls();refs()
    if mode=="complete"{if p("supplementary"){pagebreak(weak:true);supp()};if named{part("cover-letter",[Cover letter])}}
    else{if p("supplementary"){block([Supplementary material is supplied separately.])};if named and p("cover-letter"){block([Cover letter is supplied separately.])}}
  }
}
