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
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if m("line_numbers",default:true) and mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<mim-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<mim-source-note>).any(x=>x.value==e.note.location()){e}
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
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"));part("author-credentials",[Authors’ degrees and positions])
    }
  }
  let details()={
    title();signatures()
    if named{part("author-note",[Author notes])}
  }
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-objective",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))

    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in parts{if has(s(k)){field([#l:],s(k))}}}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    declaration("data-availability",[Data availability])
    if named{part("author-contributions",[Author Contributions]);part("acknowledgements",[Acknowledgments])}
    if has(safe("funding")){declaration("funding",[Funding])}else if named and m("funding_status")=="none"{field([Funding:],[No external funding was received.])}
    if has(safe("conflict-of-interest")){declaration("conflict-of-interest",[Conflict of Interest])}else if named and m("conflict_status")=="none"{field([Conflict of Interest:],[none declared])}
    part("video-legends",[Video legends])
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let discussion=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("discussion","results and discussion"))
    let objective()=if has(s("objectives")){heading(numbering:none,[Objectives]);s("objectives");parbreak()}
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence]);safe("ai-disclosure");parbreak()}
    let ethics()=if has(safe("ethics")) or has(safe("consent")){heading(level:2,numbering:none,[Ethical considerations]);if has(safe("ethics")){field([Ethical approval:],safe("ethics"))};if has(safe("consent")){field([Consent:],safe("consent"))}}
    let clinical()=if has(s("clinical-public-health-implications")){heading(level:2,numbering:none,[Clinical or public health implications]);s("clinical-public-health-implications");parbreak()}
    let method-end=if methods!=none{let n=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{methods+1+n}}else{none}
    let discussion-end=if discussion!=none{let n=nodes.slice(discussion+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{discussion+1+n}}else{none}
    for (i,e) in nodes.enumerate(){if i==method-end{ai();ethics()};if i==discussion-end{clinical()};if i==methods{objective()};e}
    if methods==none{objective();if has(safe("ai-disclosure")) or has(safe("ethics")) or has(safe("consent")){heading(numbering:none,[Methods]);ai();ethics()}}else if method-end==nodes.len(){ai();ethics()}
    if discussion==none{if has(s("clinical-public-health-implications")){heading(numbering:none,[Discussion]);clinical()}}else if discussion-end==nodes.len(){clinical()}
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    block(width:100%)[Editor-in-Chief, Methods of Information in Medicine]
    title()
    s("cover-letter");parbreak()
    signatures()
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<mim-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete" or f.kind==table{[appears after References and Figure legends.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<mim-art> #if not only{[Unnumbered table appears after References and Figure legends.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<mim-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<mim-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("mim-note").update(0)
      {
        show footnote:f=>{counter("mim-note").step();context{let n=counter("mim-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<mim-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<mim-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary Material])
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
  else{
    details();if has(meta.title) and (has(s("abstract")) or has(s("body")) or has(s("abstract-objective"))){pagebreak(weak:true)}
    abstract()
    if (has(s("abstract")) or has(s("abstract-objective")) or has(s("abstract-methods"))) and has(s("body")){pagebreak(weak:true)}
    capture(clean-body());declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<mim-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    context if query(<mim-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover-letter()}
    }else{
      
      if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
