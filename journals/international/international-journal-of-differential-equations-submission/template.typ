#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  set table(stroke:(x:none,y:0.5pt))
  show table:set par.line(numbering:none)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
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
      if c.len()==0{c=authors.slice(0,calc.min(1,authors.len()))}
      {
        for a in authors{
          let fields=("department","location","address","email").map(k=>a.at(k,default:"")).filter(has).dedup()
          if fields.len()>0{block(width:100%,[#a.name: #fields.join("; ")])}
        }
        for a in c{field([Corresponding author:],a.name)}
      }
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));if has(s("present-addresses")){footnote(s("present-addresses"))}
    }
  }
  let details()={
    title();signatures();part("author-note",[Author notes])
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract");parbreak()}
    field([Trial registration:],safe("trial-registration"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let declarations()={
    if has(safe("data-availability")) or mode in ("main","complete"){heading(numbering:none,[Data Availability]);safe("data-availability");parbreak()}
    if has(safe("conflict-of-interest")){heading(numbering:none,[Conflicts of Interest]);safe("conflict-of-interest");parbreak()}
    else if named and m("conflict_status")=="none"{heading(numbering:none,[Conflicts of Interest]);[The authors declare that there is no conflict of interest regarding the publication of this article.];parbreak()}
    else{heading(numbering:none,[Conflicts of Interest])}
    if has(safe("funding")){heading(numbering:none,[Funding Statement]);safe("funding");parbreak()}
    else if named and m("funding_status")=="none"{heading(numbering:none,[Funding Statement]);[No specific funding was received.];parbreak()}
    else{heading(numbering:none,[Funding Statement])}
    if named{part("author-contributions",[Author Contributions])}
    part("supplementary-description",[Supplementary Material])
    if has(s("supplementary")) and mode=="main"{[Supplementary material is supplied separately.];parbreak()}
    if has(safe("reporting-checklist")) and mode=="main"{[Reporting checklist is supplied with the supplementary files.];parbreak()}
    if named{part("acknowledgements",[Acknowledgments])}
  }
  let clean-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()=if has(safe("ethics")) or has(safe("consent")){heading(level:2,numbering:none,[Ethical considerations]);field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))}
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-disclosure");parbreak()}
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,methods+1).join()
      nodes.slice(methods+1,end).join()
      ethics();ai()
      nodes.slice(end).join()
    }else{nodes.join();parbreak();ethics();ai()}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="supplement"{supp();if has(safe("reporting-checklist")){part(if named{"reporting-checklist"}else{"reporting-checklist-blind"},[Reporting checklist])}}
  else{
    if named{details()}else{title()}
    abstract()
    {
      set par.line(numbering:if m("line_numbers",default:true){"1"}else{none},numbering-scope:"document")
      clean-body()
      if has(s("appendix")){heading(numbering:none,[Appendix]);counter(heading).update(0);set heading(supplement:[Appendix],numbering:"A.1");s("appendix")}
      declarations();refs()
    }
    if mode=="complete"{
      if has(s("supplementary")) or has(safe("reporting-checklist")){pagebreak(weak:true);supp();part(if named{"reporting-checklist"}else{"reporting-checklist-blind"},[Reporting checklist])}
    }
  }
}
