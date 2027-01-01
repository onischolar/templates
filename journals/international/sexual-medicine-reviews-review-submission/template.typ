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
  set page(paper:"a4",margin:2.5cm,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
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
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<smr-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<smr-source-note>).any(x=>x.value==e.note.location()){e}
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
  let signatures()=if named{
    let degrees=str(m("author_degrees")).split(";")
    if authors.len()>0{
      authors.enumerate().map(((i,a))=>[
        #a.name#if degrees.at(i,default:"")!=""{[, #degrees.at(i)]}
        #if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
      ]).join([, ]);parbreak()
    }
    for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{c=authors.slice(0,calc.min(1,authors.len()))}
    for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
    field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
  }
  let details()={
    title();signatures()
    if named{
      part("author-note",[Author notes]);part("author-contributions",[Statement of Authorship])
      if has(s("acknowledgements")) or has(s("funding")) or m("funding_status")=="none"{
        heading(numbering:none,[Acknowledgments and Study Funding])
        if has(s("acknowledgements")){s("acknowledgements");parbreak()}
        if has(s("funding")){field([Funding:],s("funding"))}
        else if m("funding_status")=="none"{[No specific funding was received.];parbreak()}
      }
      if has(s("conflict-of-interest")){part("conflict-of-interest",[Disclosures])}
      else if m("conflict_status")=="none"{heading(numbering:none,[Disclosures]);[The authors declare no conflict of interest.];parbreak()}
    }
  }
  let abstract()={
    let parts=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in parts{if has(s(k)){field([#l:],s(k))}}}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    if not named{declaration("funding",[Funding]);declaration("conflict-of-interest",[Disclosures]);declaration("author-contributions",[Statement of Authorship])}
    declaration("data-availability",[Data Availability Statement])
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
      ethics();ai()
      nodes.slice(end).join()
    }else{
      nodes.join();parbreak()
      ethics();ai()
    }
    s("tables");s("figures")
  }
  let clean-body()=core-body()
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<smr-art>])
      if not only{block(width:100%,[Insert #f.supplement #if n!=none{n} here.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<smr-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<smr-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)={
    let marks=("a","b","c","d")
    marks.at(calc.rem(n - 1,marks.len())) * (calc.floor((n - 1)/marks.len())+1)
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(body,title)={
    let values=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
    if values.len()>0{block(width:100%,[*Alt text:* #values.join("; ")])}
    else{block(width:100%,[*Alt text:* Add an image description distinct from the caption.])}
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<smr-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("smr-note").update(0)
      {
        show footnote:f=>{counter("smr-note").step();context{let n=counter("smr-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<smr-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<smr-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        alt-line(p.body,p.title)
      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures();heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);capture(s("appendix"),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);capture(s("appendix"),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);capture(s("appendix"),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="abstract"{set document(title:"Abstract",author:());abstract()}
  else if mode=="cover"{if named{title();signatures();part("cover-letter",[Cover letter])}}
  else{
    if mode=="complete" and named and has(s("cover-letter")){title();signatures();part("cover-letter",[Cover letter]);pagebreak(weak:true)}
    details();if has(meta.title) and has(s("abstract")){pagebreak(weak:true)}
    abstract()
    
    capture(clean-body());declarations();if has(s("appendix")){heading(numbering:none,[Appendix]);counter(heading).update(0);set heading(supplement:[Appendix],numbering:"A.1");capture(s("appendix"))}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<smr-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends")}
    context if query(<smr-art>).any(m=>m.value.kind==table) and mode=="complete"{pagebreak(weak:true);replay(table)}
    context if query(<smr-art>).any(m=>m.value.kind==image) and mode=="complete"{pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
    part("supplementary-description",[Supporting information])
    if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);supp()}
    else if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
  }
}
