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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("complete","main"){"1"}else{none},numbering-scope:"document",number-clearance:9pt)
  show table:set par.line(numbering:none)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show footnote:f=>h(0.25em)+[(#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry:none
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
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
      field([Academic degrees:],m("author_degrees"));field([Social media handles:],m("social_handles"))
    }
  }
  let short-fields()={
    field([Short title:],m("short_title"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    field([Abstract word count:],m("abstract_word_count"));field([Manuscript word count:],m("text_word_count"))
  }
  let abstract()={
    let parts=(("abstract-background",[Background:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    let abs=has(s("abstract")) or parts.any(p=>has(s(p.first())))
    if abs{
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in parts{field(label,s(k))}
    }
    if named{field([Clinical trial registration:],s("trial-registration"))}
    if abs{pagebreak(weak:true)}
  }
  let declarations()={
    if named{part("acknowledgements",[Acknowledgments]);part("author-contributions",[Author Contributions])}
    if named or has(safe("conflict-of-interest")){
      heading(numbering:none,[Financial Disclosure Statement])
      if has(safe("conflict-of-interest")){safe("conflict-of-interest");parbreak()}
      else if named and m("no_conflict",default:false){[None.];parbreak()}
      if named{field([Funding:],s("funding"))}
    }
    if has(safe("data-availability")){heading(numbering:none,[Data Availability Statement]);safe("data-availability");parbreak()}
    if named{part("ai-disclosure",[Declaration of Generative AI and AI-assisted Technologies in the Writing Process])}
  }
  let details()={
    title();signatures();short-fields()
    if has(s("abbreviations")){pagebreak(weak:true);part("abbreviations",[Non-standard Abbreviations])}
  }
  let ethical()={
    field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Transplant ethics:],safe("transplant-ethics"))
  }
  let clean-methods()={
    let doc=s("body")
    let need=("ethics","consent","transplant-ethics").any(k=>has(safe(k)))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let found=false
    s("central-figure")
    for e in nodes{
      e
      if need and not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){ethical();found=true}
    }
    if need and not found{ethical()}
    s("tables");s("figures")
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jhlt-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete"{[appears in the display items.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jhlt-art> #if not only{[#if mode=="complete"{[Unnumbered table appears in the display items.]}else{[Unnumbered table is supplied separately.]}]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jhlt-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false)=context for (i,p) in query(<jhlt-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jhlt-note").update(0)
      {
        show footnote:f=>{counter("jhlt-note").step();context{let n=counter("jhlt-note").get().first();[#super(str(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jhlt-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jhlt-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(str(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if label!=none{block(width:100%,label)}
    }
    if p.translated!=none{block(p.translated)}
    if kind!=table and p.note!=none{block(p.note)}
    p.footnotes
  }
  let supp()={
    title();signatures(details:false)
    if has(s("supplementary")) or has(s("appendix")){heading(numbering:none,[Supplementary Material]);if mode=="supplement"{outline(title:[Contents],depth:2)}}
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("appendix",[Appendix]);if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-methods(),only:true);replay(image,graphics:true)}
  else if mode=="tables"{heading(numbering:none,[Tables]);capture(clean-methods(),only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover Letter])}}
  else if mode=="social"{title();if named{part("social-media-post",[Social Media Post])}}
  else{
    details()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    abstract()
    capture(clean-methods())
    declarations()
    context if query(<jhlt-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if mode=="complete" and query(<jhlt-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if named{part("cover-letter",[Cover Letter]);part("social-media-post",[Social Media Post])}
    }else{
      if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
