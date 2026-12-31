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
  let lead=13pt
  let kind=m("article_type",default:"original")
  let short=kind in ("editorial","commentary","letter")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<jbc-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jbc-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<jbc-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){parbreak();[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:12pt,weight:"bold",meta.title))}
  let details()={
    field([Manuscript type:],(original:"Original Article",review:"Review Article",special:"Special Article",protocol:"Study Protocol",case-report:"Case Report",brief:"Brief Communication",editorial:"Editorial",commentary:"Commentary",letter:"Letter to the Editor").at(kind))
    title()
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{field([ORCID (#a.name):],a.at("orcid",default:""))}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{
        field([Corresponding author:],a.name)
        if units(a).len()>0{field([Institution:],units(a).join("; "))}
        field([Email:],a.at("email",default:""))
      }
      field([Mailing address:],m("correspondence_address"))
      field([Telephone:],m("telephone"));field([Fax:],m("fax"))
      field([Conference presentation:],m("conference_presentation"))
      if has(s("funding")){field([Funding:],s("funding"))}
      field([Conflicts of interest:],s("competing-interests"))
    }else{
      field([Conflicts of interest:],safe("competing-interests"))
      field([Funding:],safe("funding"))
    }
    field([Running title:],m("short_title"))
  }
  let abstract()={
    let parts=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]),("abstract-conclusions",[Conclusion]))
    let have=has(s("abstract")) or parts.any(p=>has(s(p.first()))) or has(safe("trial-registration"))
    if have{
      if not short or mode=="complete"{
        heading(numbering:none,[Abstract]);s("abstract");parbreak()
        for (k,l) in parts{
          if has(s(k)){
            if kind in ("original","protocol"){field([#l:],s(k))}else{s(k);parbreak()}
          }
        }
        if has(safe("trial-registration")){field([Trial registration:],safe("trial-registration"))}
        if has(m("trial_date")){field([Registration date:],m("trial_date"))}
      }else{[This article type does not include an abstract. The complete manuscript retains its content.];parbreak()}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted().join("; "))}
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("case-report",[Case Report]),("discussion",[Discussion]),("conclusions",[Conclusion]))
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
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true,keep-images:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      if keep-images and f.kind==image and not only{f}else{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jbc-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="revision"{[is supplied separately.]}else{[appears after References.]}])}
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jbc-art> #if not only and markers{if mode=="revision"{[Unnumbered table is supplied separately.]}else{[Unnumbered table appears after References.]}}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jbc-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jbc-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jbc-note").update(0)
      {
        show footnote:f=>{counter("jbc-note").step();context{let index=counter("jbc-note").get().first() - 1;let n=range(calc.floor(index/6)+1).map(_=>("*","†","‡","§","∥","¶").at(calc.rem(index,6))).join();[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jbc-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jbc-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
  if mode=="figures"{capture({clean-body();s("protocol-diagram");s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="cover"{details();if named{part("cover-letter",[Cover letter])}}
  else if mode=="response"{title();s("response-to-reviewers")}
  else{
    if named and mode!="revision"{
      details();if has(s("body")) or has(s("abstract")) or ("abstract-purpose","methods","results").any(k=>has(s(k))){pagebreak(weak:true)}
    }else{
      title()
      if named{authors.map(a=>a.name).join([, ]);parbreak();for u in orgs{u;parbreak()}}
    }
    abstract()
    capture(clean-body(),keep-images:kind=="protocol")
    if has(s("protocol-diagram")){if kind=="protocol"{s("protocol-diagram")}else{capture(s("protocol-diagram"))}}
    field([Ethics approval:],safe("ethics"))
    field([Informed consent:],safe("consent"))
    field([Consent for publication:],safe("consent-for-publication"))
    field([Data sharing:],safe("data-availability"))
    field([AI disclosure:],safe("ai-disclosure"))
    if named and mode=="revision"{
      if has(s("funding")) or has(s("competing-interests")){[Funding and conflicts of interest are included on the separately supplied title page.];parbreak()}
    }else if not named{
      field([Conflicts of interest:],safe("competing-interests"))
      field([Funding:],safe("funding"))
    }
    if named and has(s("acknowledgements")){heading(numbering:none,[Acknowledgements]);s("acknowledgements");parbreak()}
    if named{field([Author contributions:],s("author-contributions"))}
    capture({s("tables");s("figures")},markers:false)
    refs()
    if has(s("appendix")){appendices()}
    if mode!="revision"{
      context if query(<jbc-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<jbc-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);replay(image,graphics:true);s("figure-legends")}
    }else{
      context if query(<jbc-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none,[Figure legends]);replay(image,graphics:false);s("figure-legends")}
      context if query(<jbc-art>).any(m=>m.value.kind==table){[Tables are supplied in the separate tables file.];parbreak()}
    }
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
      if named and has(s("response-to-reviewers")){pagebreak(weak:true);part("response-to-reviewers",[Response to reviewers])}
    }else{
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
      if named and has(s("response-to-reviewers")){[The response to reviewers is supplied separately.];parbreak()}
    }
  }
}
