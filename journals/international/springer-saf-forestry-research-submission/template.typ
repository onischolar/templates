#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let target=m("target_journal",default:"jof")
  let journal=if target=="fs"{[Forest Science]}else{[Journal of Forestry]}
  let lead=4pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show table:set par.line(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set footnote.entry(separator:none)
  let body-table(body)=context{
    let start=here()
    counter("jof-table-note").update(0)
    {
      show footnote:f=>{counter("jof-table-note").step();context{let mark=numbering("a",counter("jof-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jof-table-note>]}}
      body
    }
    context for m in query(selector(<jof-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
  }
  show footnote.entry:e=>context{if not query(<jof-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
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
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)};field([Author note (#a.name):],a.at("note",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if named and m(status) in ("none","not-applicable"){empty}else{[]}
  let decls()={
    if has(safe("author-contributions")){heading(numbering:none,[Author Contributions]);safe("author-contributions");parbreak()}
    heading(numbering:none,[Statements and Declarations])
    for (label,v) in (([Competing Interests],value("conflict-of-interest","conflict_status",[The authors declare no competing interests.])),([Data Availability],safe("data-availability"))){if label==[Competing Interests] or has(v){heading(level:2,numbering:none,label);v;parbreak()}}
    for (label,k) in (([Code Availability],"code-availability"),([Ethics Approval],"ethics"),([Consent],"consent"),([Permission],"permissions")){if has(safe(k)){heading(level:2,numbering:none,label);safe(k);parbreak()}}
    field([AI disclosure:],safe("ai-disclosure"))
  }
  let details()={
    title();signatures()
    if named{part("acknowledgements",[Acknowledgements]);field([Writing assistance:],safe("writing-assistance"))}
    if has(safe("funding")){heading(numbering:none,[Funding]);safe("funding");parbreak()}else if named and m("funding_status")=="none"{heading(numbering:none,[Funding]);[The authors received no funding for this work.]}
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    field([Trial registration:],safe("clinical-registration"))
  }
  let main-body()={
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods],[Study Area and Methods],[Study area and methods]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ai-research")){
      if method==none{heading(numbering:none,[Methods])}
      heading(level:2,numbering:none,[AI-assisted research]);safe("ai-research");parbreak()
    }
    for (i,e) in nodes.enumerate(){if i==after{eth()};e}
    if after==none{eth()}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let appendix()={
    if has(s("appendix")){
      let pieces=s("appendix").at("children",default:(s("appendix"),))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:lead,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:table):set figure(numbering:n=>letter+"."+str(n))
          set math.equation(numbering:n=>[(#letter.#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
        }
      }
    }
  }
  if mode=="author-details"{details();return}
  if mode=="cover-letter"{if named{title();part("cover-letter",[Cover letter]);field([Writing assistance:],safe("writing-assistance"));signatures()};return}
  if mode=="reporting-checklist"{part("reporting-checklist",[Reporting checklist]);return}
  if mode=="supplement"{title();block(journal);signatures();set figure(numbering:"S1");set math.equation(numbering:"(S1)");part("supplementary",[Supplementary material]);refs();return}
  if mode=="response"{if named{part("reviewer-response",[Response to reviewers])};return}
  details();if named{pagebreak(weak:true)};abstract()
  main-body();part("management-applications",[Management Applications]);appendix()
  decls();refs();part("figure-legends",[Figure legends])
  if mode=="complete"{
    {set figure(numbering:"S1");set math.equation(numbering:"(S1)");part("supplementary",[Supplementary material])}
    if named{part("cover-letter",[Cover letter]);part("reviewer-response",[Response to reviewers]);part("reporting-checklist",[Reporting checklist])}
  }else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if has(s("reporting-checklist")){block([The reporting checklist is supplied separately.])}
  }
  heading(numbering:none,[Word counts])
  for (k,l) in (("word_count_total",[Total number of words (including references):]),("word_count_without_refs",[Total number of words (excluding references):]),("word_count_abstract",[Abstract number of words:]),("word_count_supplement",[Number of words in Supplementary Information:])){[#l #m(k)];parbreak()}
}
