#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let native-table-notes(body,note,after:none,index:none)={
    if index==none{counter("heart-table-index").step()}
    context{
      let table-id=if index==none{counter("heart-table-index").get().first()}else{index}
      counter("heart-note").update(0)
      {
        show footnote:f=>{
          counter("heart-note").step()
          context{
            let mark=numbering("*",counter("heart-note").get().first())
            [#super(mark)#metadata((loc:f.location(),table:table-id,mark:mark,body:f.body))<heart-table-note>]
          }
        }
        body
      }
      if after!=none{after}
      if note!=none{block(note)}
      context for item in query(<heart-table-note>).filter(x=>x.value.table==table-id){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      native-table-notes(p.body,p.note,after:if p.above{none}else{p.captions})
    }else{oni-figure-layout(p)}
  })
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<heart-table-note>).any(x=>x.value.loc==e.note.location()){e}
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
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"))
    }
  }
  let details()={
    title();field([Running title:],m("running_title"));signatures()
    if named{
      for a in authors{if has(a.at("email",default:"")){field([#a.name:],a.email)}}
      part("author-positions",[Author positions]);part("social-media",[Social media])
      part("author-note",[Author notes]);part("disclosures",[Disclosures]);if has(s("conflict-of-interest")){part("conflict-of-interest",[Conflicts of interest])}else if m("conflict_status")=="none"{[The authors have no conflicts of interest to declare.];parbreak()}
      if has(s("funding")){part("funding",[Funding])}
      else if m("funding_status")=="none"{[No funding was received in the publication of this article.];parbreak()}
      part("writing-assistance",[Writing assistance])
    }
  }
  let abstract()={
    let parts=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))

    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in parts{if has(s(k)){field([#l:],s(k))}}}
    if has(s("trial-registration")){field([Trial registration:],s("trial-registration"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let compliance()={
    if has(safe("ethics")) or has(safe("consent")) or has(safe("consent-publication")){
      heading(numbering:none,[Compliance with Ethics])
      if has(safe("ethics")){safe("ethics");parbreak()}
      if has(safe("consent")){safe("consent");parbreak()}
      if has(safe("consent-publication")){safe("consent-publication");parbreak()}
    }
  }
  let declarations()={
    if has(safe("data-availability")){heading(numbering:none,[Data sharing]);safe("data-availability");parbreak()}
    if has(safe("acknowledgements")) or has(safe("ai-disclosure")){
      heading(numbering:none,[Acknowledgements])
      if has(safe("acknowledgements")){safe("acknowledgements");parbreak()}
      if has(safe("ai-disclosure")){safe("ai-disclosure");parbreak()}
    }
    if not named{
      if has(safe("funding")){part("funding-blind",[Funding])}
      if has(safe("conflict-of-interest")){part("conflict-of-interest-blind",[Conflicts of interest])}
    }
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,end).join()
      compliance()
      nodes.slice(end).join()
    }else{nodes.join();parbreak()}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);s("appendix")
  }
  let supp()={
    title();signatures();heading(numbering:none,[Online Resource]);[Heart International];parbreak()
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:n=>"S"+str(n));set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="supplement"{supp()}
  else{
    details();abstract();part("plain-language-summary",[Plain language summary]);compliance()
    core-body();part("figure-legends",[Additional figure legends]);part("supplementary-description",[Supplementary information]);declarations();refs()
    appendix()
    if has(s("supplementary")){
      if mode=="complete"{pagebreak(weak:true);supp()}
      else{[Supporting information is supplied as a separate Online Resource.];parbreak()}
    }
  }
}
