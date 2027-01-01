#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let decl(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()={
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    if named{
      if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]);if has(s("author-note")){footnote(s("author-note"))};parbreak()}
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      for a in authors{field([#a.name:],a.at("email",default:""));if has(a.at("orcid",default:"")){field([ORCID:],a.orcid)}}
      if has(s("author-addresses")){s("author-addresses");parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{c=authors.slice(0,calc.min(1,authors.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Postal address:],m("correspondence_address"))
    }
    field([Running title:],m("short_title"))
    field([Word count:],m("word_count"))
    field([Number of references:],m("reference_count"))
    field([Subject area:],m("subject_area"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let findings()=if has(s("new-findings-question")) or has(s("new-findings-importance")){
    heading(numbering:none,[New Findings])
    if has(s("new-findings-question")){list([*What is the central question of this study?* #linebreak()#s("new-findings-question")])}
    if has(s("new-findings-importance")){list([*What is the main finding and its importance?* #linebreak()#s("new-findings-importance")])}
  }
  show footnote.entry:e=>context if not query(<ep-inline-note>).any(x=>x.value==e.note.location()){e}
  let body()={
    show footnote:f=>context[(#f.body)#metadata(f.location())<ep-inline-note>]
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let after-methods(t)={
      let at=t.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body))=="discussion")
      let dep()=if has(safe("data-deposition")){heading(numbering:none,[Data Deposition/Accessibility of Sequence Data]);safe("data-deposition");parbreak()}
      if at==none{t.join();dep()}else{t.slice(0,at).join();dep();t.slice(at).join()}
    }
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()=if has(safe("ethics")) or has(safe("consent")) or has(s("trial-registration")){
      heading(level:2,numbering:none,[Ethical Approval])
      if has(safe("ethics")){safe("ethics");parbreak()}
      if has(safe("consent")){safe("consent");parbreak()}
      field([Trial registration:],s("trial-registration"))
    }
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-disclosure");parbreak()}
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,methods+1).join();ethics();nodes.slice(methods+1,end).join();ai();after-methods(nodes.slice(end))
    }else{after-methods(nodes);parbreak();ethics();ai()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let supp()={heading(numbering:none,[Supporting Information]);s("supplementary");parbreak();s("supporting-information-description")}
  if mode=="author-details"{title()}else if mode=="supplement"{supp()}else{
    title()
    findings();part("abstract",[Abstract]);body()
    if has(s("appendix")){counter(heading).update(0);set heading(supplement:[Appendix],numbering:"A.1");s("appendix")}
    refs()
    if ("conflict-of-interest","author-contributions","funding","acknowledgements","data-availability").any(k=>has(safe(k))){
      heading(numbering:none,[Additional Information])
      decl("data-availability",[Data availability statement]);decl("conflict-of-interest",[Competing interests]);decl("author-contributions",[Author contributions]);decl("funding",[Funding]);decl("acknowledgements",[Acknowledgements])
    }
    s("tables");s("figures");part("figure-legends",[Figure legends])
    if mode=="complete" and (has(s("supplementary")) or has(s("supporting-information-description"))){pagebreak(weak:true);supp()}else{part("supporting-information-description",[Supporting Information]);if has(s("supplementary")){[Supporting information is supplied separately.]}}
  }
}
