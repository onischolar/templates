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
  let mode=m("document_part",default:"manuscript")
  let kind=m("article_type",default:"research")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"AU",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+3pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if m("line_numbers",default:true) and mode in ("manuscript","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+9pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set align(left)
  set table(align:left+top)
  show table.cell:set par(leading:lead,spacing:lead)
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let part(k,label)=if p(k){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let category()=block((research:[Research Article],practice:[In Practice],perspective:[Perspective],brief:[Brief Report],letter:[News & Views]).at(kind,default:[Research Article]))
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let signatures()=if named{
    let all=authors.map(units).flatten().dedup()
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}]).join([, ]);parbreak()}
    for (i,u) in all.enumerate(){field(super(str(i+1)),u)}
    for a in authors{if has(a.at("orcid",default:"")){field([ORCID (#a.name):],a.orcid)}}
    let contacts=authors.filter(a=>a.at("corresponding",default:false))
    if contacts.len()==0{let es=authors.filter(a=>has(a.at("email",default:"")));contacts=es.slice(0,calc.min(1,es.len()))}
    for a in contacts{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
    field([Correspondence address:],m("correspondence_address"))
  }
  let abstract()={
    let parts=(( "abstract-objective",if kind=="practice"{[Objectives:]}else{[Objectives and importance of study:]}),("abstract-study-type",if kind=="practice"{[Type of program or service:]}else{[Study type:]}),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",if kind=="practice"{[Lessons learnt:]}else{[Conclusions:]}))
    if p("abstract") or parts.any(x=>p(x.first())){
      if kind not in ("brief","letter") or mode=="complete"{
        heading(numbering:none)[Abstract]
        if p("abstract"){s("abstract");parbreak()}
        for (k,label) in parts{if kind=="perspective"{if p(k){s(k);parbreak()}}else{field(label,s(k))}}
      }else{block([This article type does not require an abstract. The supplied abstract is retained in the complete manuscript.])}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if p("key-points"){if kind not in ("brief","letter") or mode=="complete"{part("key-points",[Key points])}else{block([This article type does not require key points. They are retained in the complete manuscript.])}}
  }
  let appendix()=if p("appendix"){
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>numbering("(A.1)",counter(heading).get().first(),n))
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let refs()=if p("bibliography") or p("bib_manual"){heading(numbering:none)[References];if p("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
  let declarations()={
    if named{part("acknowledgements",[Acknowledgements]);part("funding",[Funding]);part("author-contributions",[Author contributions]);part("conflict-of-interest",[Conflicts of interest]);part("data-availability",[Data availability]);part("ethics",[Ethics approval]);part("consent",[Consent]);part("positionality",[Positionality statement])}
  }
  let cover()=if named{
    title();signatures();part("cover-letter",[Cover letter])
    for (k,label) in (("governance-ethics",[Governance and ethics]),("first-nations-authorship",[Authorship]),("consider-statement",[CONSIDER statement]),("data-sovereignty",[Data sovereignty]),("traditional-indigenous-knowledges",[Traditional Indigenous Knowledges])){part(k,label)}
  }
  if mode=="cover"{cover()}
  else if mode=="supplement"{title();part("supplementary",[Supplementary material]);refs()}
  else{
    category();title();signatures();abstract()
    s("body");s("figures");s("tables");part("figure-legends",[Figure legends]);appendix()
    declarations();refs()
    if mode=="complete"{part("supplementary",[Supplementary material]);if named and ("cover-letter","governance-ethics","first-nations-authorship","consider-statement","data-sovereignty","traditional-indigenous-knowledges").any(p){pagebreak(weak:true);cover()}}
    else{if p("supplementary"){block([Supplementary material is supplied separately.])};if named and ("cover-letter","governance-ethics","first-nations-authorship","consider-statement","data-sovereignty","traditional-indigenous-knowledges").any(p){block([Cover letter is supplied separately.])}}
  }
}
