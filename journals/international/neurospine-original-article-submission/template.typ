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
  let kind=m("article_type",default:"original")
  let kind-label=(original:[Original article],review:[Review article],perspective:[Perspective],commentary:[Commentary],editorial:[Editorial],letter:[Letter to the editor],reply:[Reply to the letter]).at(kind)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:none,number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<nsp-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<nsp-source-note>).any(x=>x.value==e.note.location()){e}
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
        #if a.at("corresponding",default:false){super("*")}
        #if details and has(a.at("present_address",default:"")){footnote(numbering:"a",[Present address (#a.name): #a.present_address])}
      ]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    }
  }
  let correspondence()=if named{
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
    field([Address:],m("correspondence_address"));field([Tel:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
  }
  let external-title()={
    title();field([Article type:],kind-label);field([Running head:],m("short_title"));signatures()
    if named{
      field([Previous presentation:],m("prior_presentation"))
      let o=authors.filter(a=>has(a.at("orcid",default:"")))
      if o.len()>0{heading(numbering:none,[ORCID]);for a in o{field([#a.name:],a.orcid)}}
    }
    if has(safe("funding")){field([Funding/support:],safe("funding"))}
    v(1fr);correspondence()
  }
  let abstract()={
    let pairs=(("abstract-objective",[Objective:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusion:]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in pairs{if kind=="original"{field(label,s(k))}else if has(s(k)){s(k);parbreak()}}
    }
    if has(safe("trial-registration")){field([Clinical trial registration:],safe("trial-registration"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let statement(k,l)=if has(safe(k)){field(l,safe(k))}
  let declarations()={
    if has(safe("conflict-of-interest")) or has(safe("funding")) or has(safe("data-availability")) or (named and (has(s("acknowledgements")) or has(s("author-contributions")))){
      heading(numbering:none,[Notes])
      statement("conflict-of-interest",[Conflict of interest:])
      if mode!="complete"{statement("funding",[Funding/support:])}
      if named{field([Acknowledgments:],s("acknowledgements"));field([Author contributions:],s("author-contributions"))}
      statement("data-availability",[Data sharing statement:])
    }
  }
  let methods()={
    if has(safe("ethics")){field([Ethical approval:],safe("ethics"))}
    if has(safe("consent")){field([Informed consent:],safe("consent"))}
    if has(safe("ai-disclosure")){field([AI-assisted technology:],safe("ai-disclosure"))}
  }
  let clean-body()={
    let doc=s("body");let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let i=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","patients and methods"))
    if i!=none{nodes.slice(0,i+1).join();methods();nodes.slice(i+1).join()}else{nodes.join();methods()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<nsp-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<nsp-art> #if not only{[#if mode=="complete"{[Unnumbered table appears after References.]}else{[Unnumbered table is supplied separately.]}]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<nsp-source-note>])}
      doc
    }else{show footnote:f=>context [ (#f.body)#metadata(f.location())<nsp-source-note>];doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<nsp-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("nsp-note").update(0)
      {
        show footnote:f=>{counter("nsp-note").step();context{let n=counter("nsp-note").get().first();[#super(("*","†","‡","§","∥","¶").at(calc.rem(n - 1,6))*(calc.floor((n - 1)/6)+1))#metadata((loc:f.location(),table:i,mark:("*","†","‡","§","∥","¶").at(calc.rem(n - 1,6))*(calc.floor((n - 1)/6)+1),body:f.body))<nsp-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context {let notes=query(<nsp-table-note>).filter(m=>m.value.table==i);if notes.len()>0{block(width:100%,notes.map(item=>[#super(item.value.mark) #item.value.body]).join([; ]))}}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let doc=s("appendix");let nodes=doc.at("children",default:(doc,))
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:"A.1")
    show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])}
    doc;parbreak()
  }
  let supp()={
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{external-title()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{
    title();if named{part("cover-letter",[Cover letter]);part("conflict-of-interest",[Conflict of interest]);part("author-contributions",[Author contributions]);part("funding",[Funding/support])}
  }
  else if mode=="response"{title();if named{part("review-response",[Response to reviewers])}}
  else{
    if mode=="complete"{external-title();pagebreak(weak:true)}
    title()
    if mode=="main" and named{signatures(details:false)}
    pagebreak(weak:true)
    set page(numbering:"1",number-align:bottom+center)
    counter(page).update(1)
    abstract();capture(clean-body());declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    appendix()
    if mode=="complete"{
      context if query(<nsp-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    }
    context if query(<nsp-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")
    }
    if mode=="complete"{
      context if query(<nsp-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}
    }else{
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
