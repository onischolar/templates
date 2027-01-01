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
  let article=m("article_type",default:"original")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if mode in ("main","complete") and m("line_numbers",default:true)
  show selector(raw).or(figure,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<medknow-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<medknow-source-note>).any(x=>x.value==e.note.location()){e}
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
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}#if details and has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"))
    }
  }
  let details()={
    set par.line(numbering:none)
    title();field([Article type:],(original:[Original Article],meta:[Systematic review/meta-analysis],review:[Review],preliminary:[Preliminary report],opinion:[Opinion],letter:[Letter to the Editor]).at(article));signatures()
    if named{
      part("author-note",[Author notes]);part("acknowledgements",[Acknowledgments])
      if has(safe("funding")){part("funding",[Funding])}else if m("funding_status")=="none"{field([Funding:],[No specific funding.])}
      if has(safe("conflict-of-interest")){part("conflict-of-interest",[Declaration of competing interests])}else if m("conflict_status")=="none"{field([Declaration of competing interests:],[None declared.])}
    }
  }
  let abstract()={
    let parts=((("abstract-background",),[Background]),(("abstract-objectives","abstract-aim"),[Aims]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))
    let structured=article in ("original","meta")
    if article in ("opinion","letter") and mode!="complete"{
      if has(s("abstract")) or parts.any(p=>p.first().any(k=>has(s(k)))){[This article type does not include an abstract; the complete copy retains the supplied abstract.];parbreak()}
      if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
      return
    }
    if has(s("abstract")) or parts.any(p=>p.first().any(k=>has(s(k)))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (ks,label) in parts{let v=ks.map(s).filter(has).join([ ]);if has(v){if structured{field([#label:],v)}else{v;parbreak()}}}
    }
    if has(safe("trial-registration")){field([Trial registration:],safe("trial-registration"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declarations()={
    if has(safe("data-availability")){heading(numbering:none,[Data Availability Statement]);safe("data-availability");parbreak()}
    if has(safe("consent-to-publish")){heading(numbering:none,[Consent to publish]);safe("consent-to-publish");parbreak()}
    if named{part("author-contributions",[Author contributions])}
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]);safe("ai-disclosure");parbreak()}
    if not named{for (k,label) in (("funding",[Funding]),("conflict-of-interest",[Conflicts of Interest]),("author-contributions",[Author contributions])){if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}}}
  }
  let has-cover= ("cover-letter","author-approval","originality-statement","integrity-statement","permissions","author-contributions","individual-conflicts","cover-author-addresses","conflict-of-interest").any(k=>has(s(k)))
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={
      if has(safe("ethics")) or has(safe("consent")){
        field([Ethical approval:],safe("ethics"));field([Consent:],safe("consent"))
      }
    }
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,methods+1).join()
      ethics()
      nodes.slice(methods+1,end).join()
      nodes.slice(end).join()
    }else{
      nodes.join();parbreak()
      if has(safe("ethics")) or has(safe("consent")){heading(numbering:none,[Methods]);ethics()}
    }
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    set par.line(numbering:none)
    block(width:100%)[Editorial Office of Archives of Medical Research]
    title();s("cover-letter");parbreak()
    part("originality-statement",[Originality and exclusive submission]);part("permissions",[Permissions]);part("author-contributions",[Author contributions]);part("individual-conflicts",[Individual declarations of competing interests]);part("author-approval",[Approval of final version]);part("integrity-statement",[Responsibility for integrity and accuracy]);part("cover-author-addresses",[Additional author addresses]);part("conflict-of-interest",[Declaration of competing interests])
    for a in authors{
      block(width:100%,sticky:true,[*#a.name*]);field([ORCID:],a.at("orcid",default:""));field([Affiliation:],units(a).join("; "));field([Email:],a.at("email",default:""));block(width:100%,above:8pt,below:lead,[Signature: #line(length:4cm,stroke:.5pt)])
    }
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<medknow-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete" or f.kind==table{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<medknow-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<medknow-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)=numbering("a",n)
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<medknow-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      set par.line(numbering:none)
      set par(leading:8.7pt,spacing:8.7pt)
      show table.cell:set par(leading:8.7pt,spacing:0pt,first-line-indent:0pt)
      if label!=none{block(width:100%,sticky:true,label)}
      counter("medknow-note").update(0)
      {
        show footnote:f=>{counter("medknow-note").step();context{let n=counter("medknow-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<medknow-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<medknow-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Figure])
    show figure.where(kind:table):set figure(supplement:[Table])
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    part("supplementary-references",[Supplementary references])
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="declaration"{title();if has(safe("conflict-of-interest")){field([Declaration of competing interests:],safe("conflict-of-interest"))}}
  else if mode=="figures"{capture(clean-body(),only:true);capture(s("appendix"),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);capture(s("appendix"),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);capture(s("appendix"),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover-letter()}
  else{
    if named{if mode=="complete" and has-cover{cover-letter();pagebreak(weak:true)};details();if has(s("body")) or has(s("abstract")) or has(s("abstract-background")){pagebreak(weak:true);title()}}else{title()}
    abstract()
    capture(clean-body());if has(s("appendix")){counter(heading).update(0);set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())});capture(s("appendix"))}
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){refs()}
    context if query(<medknow-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<medknow-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    if mode=="complete"{
      if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
    }else{
      if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary material is supplied separately.];parbreak()}
      if named and has-cover{[The cover letter is supplied separately.];parbreak()}
    }
  }
}
