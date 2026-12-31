#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let out=m("output",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set table(align:left+top,inset:5pt)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let title()={
    let article=("research":"Research article","review":"Review","letter":"Letter to the Editor").at(m("article_type",d:"research"),default:"Research article")
    block(width:100%,text(size:11pt,style:"italic",article))
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    if named{
      let units(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
      let orgs=authors.map(units).flatten().dedup()
      let correspond=authors.filter(a=>a.at("corresponding",default:false))
      if correspond.len()==0{
        let a=authors.find(a=>has(a.at("email",default:"")))
        if a!=none{correspond=(a,)}
      }
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let us=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        if us.len()>0{super(us.join(","))}
        if correspond.contains(a){super("*")}
        if has(a.at("note",default:"")){footnote(a.note)}
      }
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in correspond{
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      let addresses=authors.filter(a=>has(a.at("present_address",default:""))).map(a=>a.name+" — "+a.present_address)
      let extra=m("present_address")
      if has(extra) and not addresses.any(a=>a==extra){addresses.push(extra)}
      for a in addresses{pair([Present address],a)}
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
  }
  let abstract()={
    field([Abstract],s("abstract"))
    pair([Trial registration],s("trial-registration"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let statements()={
    if named{
      field([Acknowledgements],s("acknowledgements"))
      field([Author Contributions],s("author-contributions"))
    }
    heading(numbering:none)[Statements and Declarations]
    let rows=(("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("competing-interests",[Declaration of conflicting interest]),("funding",[Funding statement]),("data-availability",[Data availability]))
    for (k,l) in rows{
      heading(numbering:none,level:2,l)
      if has(safe(k)){safe(k)}
      else if named and k=="competing-interests" and m("no_competing_interests",d:false){[The authors declare no potential conflicts of interest.]}
      else if named and k=="funding" and m("no_funding",d:false){[No funding was received.]}
      else if named{[Not applicable]}
      parbreak()
    }
    field([AI disclosure],safe("ai-declaration"),level:2)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  if out=="title"{title();statements()}
  else if out=="cover"{heading(numbering:none)[Cover letter];if named{s("cover-letter")}}
  else if out=="supplement"{field([Supplementary material],s("supplement"));refs()}
  else{
    title()
    abstract()
    s("body")
    s("figures");s("tables")
    if named or out=="complete"{statements()}
    else{
      field([Ethical considerations],safe("ethics"))
      field([Consent to participate],safe("consent"))
      field([Consent for publication],safe("consent-publication"))
      field([Declaration of conflicting interest],safe("competing-interests"))
      field([Funding statement],safe("funding"))
      field([Data availability],safe("data-availability"))
      field([AI disclosure],safe("ai-declaration"))
    }
    refs()
    appendix()
    if out=="complete"{
      field([Supplementary material],s("supplement"))
      if named{field([Cover letter],s("cover-letter"))}
    }else if has(s("supplement")){heading(numbering:none)[Supplementary material];[Supplementary material is supplied separately.]}
  }
}
