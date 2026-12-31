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
  let mode=m("document_mode",default:"complete")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  show footnote.entry:e=>context if not query(<jpids-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<jpids-source-note>).any(x=>x.value==e.note.location()){e}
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
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));part("alternate-correspondence",[Alternate corresponding author])
    }
  }
  let details()={
    title();signatures();field([Running head:],m("short_title"))
  }
  let abstract()={
    let trial=m("study_type",default:"observational")=="trial"
    let parts=(("abstract-purpose",if trial{[Aim]}else{[Purpose of the study]}),("abstract-design",if trial{[Design]}else{[Study design]}),("abstract-setting",[Setting]),("abstract-patients",[Patients]),("abstract-interventions",[Interventions]),("abstract-outcome",[Main outcome measures]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{if has(s(k)){field([#l:],s(k))}}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if ("key-known","key-adds","key-implications").any(k=>has(s(k))){
      heading(numbering:none,[Key messages])
      for (k,l) in (("key-known",[What is already known on this topic]),("key-adds",[What this study adds]),("key-implications",[How this study might affect research, practice or policy])){
        block(width:100%,strong(l));s(k);parbreak()
      }
    }
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    if named{part("author-contributions",[Author contributions]);part("acknowledgements",[Acknowledgements])}
    declaration("funding",[Funding])
    heading(numbering:none,[Competing interests])
    if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("conflict_none",default:false){[None declared]}else if not named{[Withheld for anonymous review.]}
    parbreak()
    heading(numbering:none,[Data availability])
    if has(safe("data-availability")){safe("data-availability")}else if not named{[Withheld for anonymous review.]}
    parbreak()
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    if methods!=none{
      nodes.slice(0,methods+1).join()
      if has(safe("ethics")){field([Ethical approval:],safe("ethics"))}
      if has(safe("consent")){field([Consent:],safe("consent"))}
      if has(safe("ai-disclosure")){field([AI disclosure:],safe("ai-disclosure"))}
      nodes.slice(methods+1).join()
    }else{
      nodes.join()
      if has(safe("ethics")){field([Ethical approval:],safe("ethics"))}
      if has(safe("consent")){field([Consent:],safe("consent"))}
      if has(safe("ai-disclosure")){field([AI disclosure:],safe("ai-disclosure"))}
    }
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    field([Date:],m("cover_date"))
    block(width:100%)[Editor-in-Chief, Postgraduate Medical Journal]
    title();s("cover-letter");parbreak()
    if has(safe("ai-disclosure")){field([AI disclosure:],safe("ai-disclosure"))}
    signatures()
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jpids-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jpids-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jpids-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jpids-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0{pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jpids-note").update(0)
      {
        show footnote:f=>{counter("jpids-note").step();context{let n=counter("jpids-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jpids-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jpids-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
        block(width:100%,[*Alt text:* #if values.len()==0{[Alternative text not provided; add a concise description of this image.]}else{values.join("; ")}])
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let render-appendix()=if has(s("appendix")){context{
    let old-h=counter(heading).get()
    let old-i=counter(figure.where(kind:image)).get()
    let old-t=counter(figure.where(kind:table)).get()
    let old-e=counter(math.equation).get()
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#letter.#n)])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
    counter(heading).update(old-h)
    counter(figure.where(kind:image)).update(old-i)
    counter(figure.where(kind:table)).update(old-t)
    counter(math.equation).update(old-e)
  }}
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture({clean-body();render-appendix()},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture({clean-body();render-appendix()},only:true);replay(table)}
  else if mode=="captions"{capture({clean-body();render-appendix()},only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover-letter()}
  else{
    details()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    abstract()
    capture({clean-body();render-appendix()})
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<jpids-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<jpids-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and (has(s("cover-letter")) or has(safe("ai-disclosure"))){pagebreak(weak:true);cover-letter()}
    }else{
      
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
