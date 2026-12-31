#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show table:set par.line(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){empty}else{[Not applicable]}
  let decls()={
    if named{part("acknowledgements",[Acknowledgements])};field([Writing assistance:],safe("writing-assistance"))
    if named{part("author-contributions",[Author Contributions])}
    heading(numbering:none,[Statements and Declarations])
    for (label,v) in (([Ethical considerations],value("ethics","ethics_status",[Not applicable])),([Consent to participate],value("consent","consent_status",[Not applicable])),([Consent for publication],value("consent-publication","publication_consent_status",[Not applicable])),([Declaration of conflicting interest],value("conflict-of-interest","conflict_status",[The authors declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.])),([Funding statement],value("funding","funding_status",[No financial support was received for this research.])),([Data availability],value("data-availability","data_availability_status",[Not applicable]))){heading(level:2,numbering:none,label);v;parbreak()}
    field([AI disclosure:],safe("ai-disclosure"))
  }
  let details()={title();signatures()}
  let kind=m("article_type",default:"original")
  let letter=kind=="letter"
  let abstract()={
    let fields=(("abstract-objective",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    let v=s("abstract")
    let filled=has(v) or fields.any(x=>has(s(x.first()))) or has(safe("clinical-registration"))
    if filled{
      if not letter{heading(numbering:none)[Abstract]}
      if has(v){v;parbreak()}
      for (key,label) in fields{if has(s(key)){
        if letter{s(key);parbreak()}else{field([#label:],s(key))}
      }}
      field([Clinical trial registration:],safe("clinical-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let main-body()={
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ethics")) or has(safe("consent")){
      if method==none{heading(numbering:none,[Methods])}
      field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))
    }
    for (i,e) in nodes.enumerate(){if i==after{eth()};e}
    if after==none{eth()}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let appendix()={
    if has(s("appendix")){
      let pieces=s("appendix").at("children",default:(s("appendix"),))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:lead,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          set figure(numbering:n=>letter+"."+str(n))
          set math.equation(numbering:n=>[(#letter.#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
        }
      }
    }
  }
  if mode=="author-details"{details();if named{decls()};return}
  if mode=="cover-letter"{if named{title();part("cover-letter",[Cover letter]);field([Writing assistance:],safe("writing-assistance"));signatures()};return}
  if mode=="reporting-checklist"{part("reporting-checklist",[Reporting checklist]);return}
  if mode=="supplement"{part("supplementary",[Supplementary material]);refs();return}
  if mode=="response"{if named{part("reviewer-response",[Response to reviewers])};return}
  details();abstract()
  if mode=="main" and letter{
    show figure.where(kind:image):set figure(alt:"Image not included in correspondence; retained in complete proof.")
    show figure.where(kind:table):set figure(alt:"Table not included in correspondence; retained in complete proof.")
    show figure:f=>block([Research artwork is not included in correspondence; it is retained in the complete proof.])
    show table:t=>block([Research tables are not included in correspondence; they are retained in the complete proof.])
    main-body();appendix()
  }else{main-body();appendix()}
  decls();refs();part("figure-legends",[Figure legends])
  if mode=="complete"{
    part("supplementary",[Supplementary material])
    if named{part("cover-letter",[Cover letter]);part("reviewer-response",[Response to reviewers]);part("reporting-checklist",[Reporting checklist])}
  }else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if has(s("reporting-checklist")){block([The reporting checklist is supplied separately.])}
  }
}
