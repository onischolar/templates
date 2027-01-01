#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  let main=mode in ("main","complete")
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:7.25pt,spacing:7.25pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:f=>context{if not query(<opo-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("opo-table-note").update(0)
    {
      show footnote:f=>{
        counter("opo-table-note").step()
        context{let mark=numbering("a",counter("opo-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<opo-table-note>]}
      }
      body
    }
    context{for m in query(selector(<opo-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{
      p.body
      if p.number!=none or p.title!=none{block(width:100%,above:5pt,[#if p.number!=none{[#strong(p.number) ]}#if p.title!=none{p.title}])}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  })
  let field(k,label,private:false)=if (not private or named) and has(s(k)){heading(numbering:none,label);s(k)}
  let declared(k,label,empty:false,statement:none)=if has(safe(k)) or named and empty{
    heading(numbering:none,label)
    if has(safe(k)){safe(k)}else if statement!=none{statement}
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=align(center,strong(meta.title))
  let identities()=if named and authors.len()>0{
    authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}]).join([, ]);parbreak()
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors{if has(a.at("present_address",default:"")){[*Present address:* #a.name, #a.present_address];parbreak()}}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in c{[*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak()}
    if has(m("correspondence_address")){m("correspondence_address");parbreak()}
  }
  let front()={title();identities();if named{field("author-note",[Author note])};declared("acknowledgements",[Acknowledgments]);declared("funding",[Funding])}
  let abs()={
    let labels=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or labels.any(x=>has(s(x.first()))) or has(safe("registration")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in labels{if has(s(k)){[#strong(label): #s(k)];parbreak()}}
      if has(safe("registration")){[*Trial registration:* #safe("registration")];parbreak()}
    }
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
    field("key-points",[Key Points])
  }
  let notes()={
    if named or ("author-contributions","competing-interests","data-availability","ethics","consent-publication").any(k=>has(safe(k))){
      heading(numbering:none,[Declarations])
      for (k,label,required) in (("author-contributions",[Author Contribution Statement],true),("competing-interests",[Conflict of Interest Statement],true),("data-availability",[Data Availability Statement],true),("ethics",[Ethics Approval Statement],true),("consent-publication",[Consent to Publish Statement],false)){
        if has(safe(k)) or named and required{heading(level:2,numbering:none,label);if has(safe(k)){safe(k)}}
      }
    }
  }
  let body()={
    let v=s("body")
    let p=if has(v){v.at("children",default:(v,))}else{()}
    let i=p.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","material and methods","materials and methods","methodology"))
    let stop=if i==none{p.len()}else{let n=p.slice(i+1).position(e=>e.func()==heading and e.depth==1);if n==none{p.len()}else{i+1+n}}
    let extra()=if has(safe("ai-disclosure")){if i==none{heading[Methods]};heading(level:2)[AI disclosure];safe("ai-disclosure")}
    for (n,e) in p.enumerate(){if n==stop{extra()};e}
    if stop==p.len(){extra()}
    s("tables");s("figures")
    field("figure-legends",[Figure legends])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:7.25pt,entry-spacing:7.25pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Appendix]}
    a
  }
  let supp()=if has(s("supplementary")){
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  let cover()=if named and (has(s("cover-letter")) or has(s("previous-review-comments"))){
    heading(numbering:none,[Cover letter]);title();s("cover-letter");parbreak()
    let contacts=authors.filter(a=>a.at("corresponding",default:false))
    if contacts.len()==0{let c=authors.find(a=>has(a.at("email",default:"")));if c!=none{contacts=(c,)}}
    for a in contacts{[*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak();for u in units(a){u;parbreak()}}
    if has(m("correspondence_address")){m("correspondence_address");parbreak()}
    field("previous-review-comments",[Previous reviewer comments])
  }
  let supplement-file()={heading(numbering:none,[Ophthalmic and Physiological Optics]);title();identities();supp();field("supplement-description",[Supplementary information captions])}
  if mode=="title-page"{front()}
  else if mode=="cover-letter"{cover()}
  else if mode=="supplement"{supplement-file();refs()}
  else{
    front();abs();body();notes();refs();appendix()
    if mode=="complete"{
      if has(s("supplementary")) or has(s("supplement-description")){pagebreak(weak:true);supplement-file()}
      if named and (has(s("cover-letter")) or has(s("previous-review-comments"))){pagebreak(weak:true);cover()}
    }else if has(s("supplementary")) or has(s("supplement-description")){[Supplementary material is supplied separately.];parbreak();field("supplement-description",[Supplementary information captions])}
  }
}
