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
  set page(paper:"a4",margin:3cm,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  set par.line(numbering:"1",numbering-scope:"document") if m("line_numbers",default:true) and mode in ("main","complete")
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<ijir-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<ijir-source-note>).any(x=>x.value==e.note.location()){e}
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
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));part("equally-contributing-authors",[These authors contributed equally to this work])
    }
  }
  let details()={title();signatures();field([Word count:],m("word_count"));if named{part("author-note",[Author notes])}}
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract");parbreak()}
    if has(s("trial-registration")){field([Trial registration:],s("trial-registration"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    declaration("acknowledgements",[Acknowledgements])
    declaration("author-contributions",[Author Contributions])
    if has(safe("funding")){declaration("funding",[Funding])}else if named and m("funding_status")=="none"{heading(numbering:none,[Funding]);[No financial assistance was received in support of this study.];parbreak()}
    declaration("ethics",[Ethical Approval]);declaration("consent",[Informed Consent]);declaration("consent-publication",[Consent for Publication])
    if has(safe("conflict-of-interest")){declaration("conflict-of-interest",[Competing Interests])}else if named and m("conflict_status")=="none"{heading(numbering:none,[Competing Interests]);[The authors declare no competing interests.];parbreak()}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-disclosure");parbreak()}
    let ethics()=if has(safe("ethics")) or has(safe("consent")){heading(level:2,numbering:none,[Ethical considerations]);if has(safe("ethics")){field([Ethical approval:],safe("ethics"))};if has(safe("consent")){field([Consent:],safe("consent"))}}
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,methods+1).join()
      nodes.slice(methods+1,end).join()
      ai()
      nodes.slice(end).join()
    }else{
      nodes.join();parbreak()
      ai()
    }
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    block(width:100%)[Editor-in-Chief, IJIR: Your Sexual Medicine Journal]
    title()
    s("cover-letter");parbreak()
    signatures();part("reviewer-comments",[Previous reviewer comments])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ijir-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ijir-art> #if not only{[Unnumbered table is supplied separately.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijir-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)={
    let marks=("*","†","‡","§")
    marks.at(calc.rem(n - 1,marks.len())) * (calc.floor((n - 1)/marks.len())+1)
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<ijir-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ijir-note").update(0)
      {
        show footnote:f=>{counter("ijir-note").step();context{let n=counter("ijir-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<ijir-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<ijir-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary Material]);part("supplementary-description",[Description of supplementary files])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){counter(heading).update(0);set heading(supplement:[Appendix],numbering:"A.1");s("appendix")};if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover-letter()}
  else if mode=="graphical-abstract"{set page(width:9cm,height:5cm,margin:1mm,numbering:none);set figure(numbering:none);s("graphical-abstract")}


  else{
    if named{if mode=="complete" and has(s("cover-letter")){cover-letter();pagebreak(weak:true)};details();if mode=="complete" and has(meta.title){pagebreak(weak:true)}}else{title()}
    abstract()
    
    capture(clean-body());declaration("data-availability",[Data Availability Statement])
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()};declarations()
    context if query(<ijir-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends")}
    context if query(<ijir-art>).any(m=>m.value.kind==table) and mode=="complete"{pagebreak(weak:true);replay(table)}
    context if query(<ijir-art>).any(m=>m.value.kind==image) and mode=="complete"{pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
    if mode=="complete"{
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,[Graphical Abstract]);s("graphical-abstract")}
      if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-description")){pagebreak(weak:true);supp()}


    }else{
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-description")){[Supplementary material is supplied separately.];parbreak()}

    }
  }
}
