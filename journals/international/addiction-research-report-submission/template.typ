#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",d:"complete")
  let lead=15.6pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1): it=>upper(it)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4): it=>text(weight:"regular",style:"italic")[#it.body. ]
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<add-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<add-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    set footnote(numbering:"*")
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("†")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("orcid",default:"")){field([ORCID (#a.name)],a.orcid)}
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name)}
    field([Correspondence address],m("correspondence_address"))
  }
  let registration()={
    if named{
      field([Trial registration number],m("trial_registration_number"))
      field([Registration date],m("trial_registration_date"))
      field([Registration timing],m("trial_registration_timing"))
      field([Registry link],m("trial_registration_url"))
    }
    if has(safe("trial-registration")){field([Trial registration],safe("trial-registration"))}
  }
  let conflict()=if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("no_conflict",d:false){
    field([1.1 Funding sources],if has(safe("funding")) or has(safe("primary-funding")){[ #safe("primary-funding") #safe("funding") ]}else{[None.]})
    field([1.2 Constraints on publication],[None.])
    field([2.1 Payments and financial support],[None.])
    field([2.2 Other financial interests],[None.])
  }
  let details()={
    title();signatures();field([Running title],m("short_title"));field([Text word count],m("word_count"))
    if named{part("acknowledgements",[Acknowledgments])}
    heading(numbering:none,[Declaration of Interests])
    if has(conflict()){conflict();parbreak()}
    field([Primary funding],safe("primary-funding"))
    registration()
  }
  let abstract()={
    pagebreak(weak:true)
    let has-aims=has(s("abstract-aims")) or has(s("abstract-background-and-aims"))
    let pairs=(("abstract-design",[Design]),("abstract-setting",[Setting]),("abstract-participants",[Participants]),("abstract-cases",[Cases]),("abstract-interventions",[Intervention(s) and comparator(s)]),("abstract-measurements",[Measurements]),("abstract-results",[Results]),("abstract-summary",[Summary]))
    if has(s("abstract")) or has-aims or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      if has-aims{field(if has(s("abstract-background-and-aims")){[Background and Aims]}else{[Aims]},[ #s("abstract-background-and-aims") #s("abstract-aims") ])}
      for (k,l) in pairs{field(l,s(k))}
    }
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let method-statements()={
    registration()
    if has(safe("preregistration")){field([Preregistration],safe("preregistration"))}else if m("preregistration_status",d:"unspecified")!="unspecified"{field([Preregistration],if m("preregistration_status")=="registered"{[The analysis plan was preregistered.]}else{[The analysis plan was not preregistered.]})}
    if has(safe("ethics")){field([Ethical approval],safe("ethics"))}
    if has(safe("consent")){field([Informed consent],safe("consent"))}
    if has(safe("ai-disclosure")){field([Use of AI],safe("ai-disclosure"))}
  }
  let declarations()={
    if named{part("collaborators",[Collaborators])}
    if has(safe("funding")){heading(numbering:none,[Funding information]);safe("funding");parbreak()}
    if has(safe("data-availability")){heading(numbering:none,[Data Availability Statement]);safe("data-availability");parbreak()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<add-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[supplied separately.]}else{[follows References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<add-art> #if not only and markers{[Unnumbered table follows References.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<add-source-note>])}
      doc
    }else{oni-run-in-headings(doc,levels:(4,))}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<add-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("add-note").update(0)
      {
        show footnote:f=>{counter("add-note").step();context{let n=numbering("a",counter("add-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<add-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<add-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let official=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
  let classify(e)=if e.func()==heading and e.depth==1{
    let k=lower(number-text(e.body))
    if k in ("materials and methods","material and methods","methods","methodology"){"methods"}
    else if k=="conclusion"{"conclusions"}
    else if official.any(p=>p.first()==k){k}
  }
  let sections(only:false)={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let groups=(:)
    let cur="preamble"
    for e in nodes{
      let k=classify(e)
      if k!=none{cur=k}
      groups.insert(cur,groups.at(cur,default:())+(e,))
    }
    if groups.at("preamble",default:()).len()>0{capture(groups.at("preamble").join(),only:only)}
    for (k,label) in official{
      let body=groups.at(k,default:())
      let extra=s(k)
      if body.len()>0 or has(extra) or (k=="methods" and (has(safe("ethics")) or has(safe("consent")) or has(safe("trial-registration")) or has(safe("preregistration")) or m("preregistration_status",d:"unspecified")!="unspecified" or has(safe("ai-disclosure")) or (named and ("trial_registration_number","trial_registration_date","trial_registration_timing","trial_registration_url").any(k=>has(m(k)))))){
        if body.len()>0 and classify(body.first())==k{if only{capture(body.join(),only:true)}else{body.first();capture(body.slice(1).join())}}
        else{if not only{heading(numbering:none,label)};capture(body.join(),only:only)}
        if has(extra){capture(extra,only:only)}
        if k=="methods" and not only{method-statements()}
      }
    }
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=("appendix","supplementary").any(k=>has(s(k)))
  let supplement()={
    heading(numbering:none,[Supporting Information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    if has(s("appendix")){heading(level:2,numbering:none,[Appendix A]);s("appendix");parbreak()}
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary material]);s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode in ("tables","figures"){
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:true,art-only:true)}
  }else if mode=="cover"{title();if named{s("cover-letter")}}
  else if mode=="title"{details()}
  else if mode=="supplement"{title();supplement()}
  else{
    details();counter(footnote).update(0);abstract();sections();declarations()
    capture({s("tables");s("figures")},markers:false)
    refs()
    context if query(<add-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<add-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends");parbreak()}
    if mode=="complete"{
      context if query(<add-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
      if supplied{pagebreak(weak:true);supplement()}
      if named{part("cover-letter",[Cover Letter])}
    }else{
      if supplied{[Supporting Information is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}
