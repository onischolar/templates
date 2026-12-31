#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<cll-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<cll-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<cll-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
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
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let details()={
    title()
    let kind=m("article_type",default:"research")
    block(below:lead,text(weight:"bold",(research:"Original Research",review:"Review",case-study:"Case Study",letter:"Letter to the Editor",commentary:"Commentary").at(kind)))
    if named{
      authors.map(a=>[
        #a.name
        #if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if a.at("corresponding",default:false){super("*")}
        #if a.at("equal_contribution",default:false){super("‡")}
      ]).join([, ])
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Correspondence address:],m("correspondence_address"))
      for a in authors{
        field([ORCID (#a.name):],a.at("orcid",default:""))
        field([Present address (#a.name):],a.at("present_address",default:""))
      }
      if authors.any(a=>a.at("equal_contribution",default:false)){[‡ These authors contributed equally to this work.];parbreak()}
    }
    field([Short running title:],m("short_title"))
  }
  let abstract()={
    if has(s("abstract")) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      field([Trial registration:],safe("trial-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("case-presentation",[Case Presentation]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body))=="methods"))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{let i=idx(x);if i!=none{for j in range(i){if j not in explicit and j not in done{emit(j,head:true);done.push(j)}};x;if i not in done{emit(i);done.push(i)}}else{x}}
    for i in range(parts.len()){if i not in done{emit(i,head:true)}}
  }
  let statement(label,v)={
    heading(level:2,numbering:none,label)
    if has(v){v}else{[Not applicable]};parbreak()
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<cll-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<cll-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<cll-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<cll-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("cll-note").update(0)
      {
        show footnote:f=>{counter("cll-note").step();context{let n=numbering("a",counter("cll-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<cll-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<cll-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices(only:false)=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    capture(s("appendix"),only:only)
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material])
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{details();if named{part("cover-letter",[Cover letter])}}
  else{
    details()
    abstract()
    capture(clean-body())
    let writing=has(s("body")) or has(s("abstract")) or ("methods","results","discussion","case-presentation","conclusions","introduction").any(k=>has(s(k)))
    if writing or has(s("acknowledgements")) or has(safe("ethics")){
      if named{heading(numbering:none,[Acknowledgements]);if has(s("acknowledgements")){s("acknowledgements")}else{[Not applicable]};parbreak()}
      if named{heading(numbering:none,[Authors’ contributions]);if has(s("author-contributions")){s("author-contributions")}else{[Not applicable]};parbreak()}
      heading(numbering:none,[Statements and Declarations])
      statement([Ethical considerations],safe("ethics"))
      statement([Consent to participate],safe("consent"))
      statement([Consent for publication],safe("consent-for-publication"))
      statement([Declaration of conflicting interests],safe("competing-interests"))
      statement([Funding],safe("funding"))
      statement([Availability of data and material],safe("data-availability"))
      if has(safe("ai-disclosure")){statement([AI disclosure],safe("ai-disclosure"))}
    }
    capture({s("tables");s("figures")},markers:false)
    refs()
    if has(s("appendix")){appendices()}
    context if query(<cll-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false);s("figure-legends")
    }
    context if query(<cll-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{
      context if query(<cll-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else{
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}
