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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:f=>context{if not query(<obp-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<obp-inline-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,after:none)=context{
    let start=here()
    counter("obp-table-note").update(0)
    {
      show footnote:f=>{
        counter("obp-table-note").step()
        context{let mark=numbering("a",counter("obp-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<obp-table-note>]}
      }
      body
    }
    if after!=none{after}
    context{for m in query(selector(<obp-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true) #p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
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
    authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("email",default:"")){[, #a.email]}#if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}]).join([, ]);parbreak()
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in authors{if has(a.at("address",default:"")){[#a.name: #a.address];parbreak()}}
    for a in c{[*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak()}
    if has(m("correspondence_address")){m("correspondence_address");parbreak()}
  }
  let front()={title();if has(m("running_title")){[*Running title:* #m("running_title")];parbreak()};identities()}
  let abs()={
    let labels=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or labels.any(x=>has(s(x.first()))) or has(safe("registration")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in labels{if has(s(k)){[#strong(label): #s(k)];parbreak()}}
      if has(safe("registration")){[*Registration:* #safe("registration")];parbreak()}
    }
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.sorted().join("; ")];parbreak()}
  }
  let notes()={
    if named or has(safe("ethics")) or has(safe("registration")){heading(numbering:none,[Ethics Review]);if has(safe("ethics")){safe("ethics");parbreak()};if has(safe("registration")){[*Registration:* #safe("registration")];parbreak()}}
    declared("author-contributions",[Author contributions],empty:true)
    declared("funding",[Source of funding],empty:true)
    declared("competing-interests",[Disclosures],empty:true)
    declared("ai-declaration",[Declaration of Artificial Intelligence (AI) and AI-assisted technologies],empty:true)
    declared("acknowledgements",[Acknowledgements],empty:true)
    declared("data-availability",[Data availability])
  }
  let body()={
    show footnote:f=>context{[#metadata(f.location())<obp-inline-note>(#f.body)]}
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let heading-label(h)=if h.func()==heading and h.depth==1{lower(number-text(h.body))}else{""}
    let i=nodes.position(e=>heading-label(e) in ("methods","material and methods","materials and methods","methods & trial design","methodology"))
    let stop=if i==none{nodes.len()}else{let n=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{i+1+n}}
    let ethics()=if has(safe("ethics")){if i==none{heading[Methods]};heading(level:2)[Ethical review];safe("ethics")}
    let conclusion=nodes.position(e=>heading-label(e) in ("conclusion","conclusions"))
    let limindex=nodes.position(e=>heading-label(e) in ("limitations","limitation"))
    let haslim=limindex!=none
    let display-at=if limindex!=none{limindex}else if conclusion!=none{conclusion}else{nodes.len()}
    let displays()={s("tables");s("figures")}
    let lim()={if not haslim{heading[Limitations]};if has(s("limitations")){s("limitations")}}
    for (n,e) in nodes.enumerate(){if n==stop{ethics()};if n==display-at{displays()};if n==conclusion{lim()};e}
    if stop==nodes.len(){ethics()}
    if display-at==nodes.len(){displays()}
    if conclusion==none{lim();heading[Conclusion]}
    if has(s("takeaways")){s("takeaways")}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Appendix]}
    a
  }
  let supp()=if has(s("supplementary")){
    heading(numbering:none,[Supplement 1])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  let ga()=if has(s("graphical-abstract")){set figure(numbering:none);s("graphical-abstract")}
  let hs()=if has(s("highlights")){heading(numbering:none,[Highlights]);s("highlights")}
  let cover()=if named and has(s("cover-letter")){
    heading(numbering:none,[Cover letter]);[*Obesity Pillars — Original Research*];parbreak();title()
    if has(m("submission_date")){m("submission_date");parbreak()}
    s("cover-letter");parbreak()
    let contacts=authors.filter(a=>a.at("corresponding",default:false))
    if contacts.len()==0{let c=authors.find(a=>has(a.at("email",default:"")));if c!=none{contacts=(c,)}}
    for a in contacts{[*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(a.at("address",default:"")){[, #a.address]}];parbreak()}
    if has(m("correspondence_address")){m("correspondence_address");parbreak()}
  }
  if mode=="title-page"{front()}
  else if mode=="graphical-abstract"{ga()}
  else if mode=="highlights"{hs()}
  else if mode=="cover-letter"{cover()}
  else if mode=="supplement"{title();supp();refs()}
  else{
    front();abs();counter(heading).update(0);body();notes();appendix();if has(s("supplement-description")){heading(numbering:none,[Supplements]);s("supplement-description")};refs()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);ga()}
      if has(s("highlights")){pagebreak(weak:true);hs()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }else if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
  }
}
