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
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+center)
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
  show footnote.entry:e=>context if not query(<enm-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<enm-source-note>).any(x=>x.value==e.note.location()){e}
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
  let title-details()={
    title();field([Running title:],m("short_title"));signatures();field([Word count:],m("word_count"))
    context {
      let items=query(<enm-art>).map(x=>x.value)
      if items.len()>0{field([Number of figures and tables:],[#items.filter(v=>v.kind==image).len() figures; #items.filter(v=>v.kind==table).len() tables])}
    }
    if named{
      let o=authors.filter(a=>has(a.at("orcid",default:"")))
      if o.len()>0{heading(numbering:none,[ORCID]);for a in o{field([#a.name:],a.orcid)}}
    }
    if has(safe("preprint-disclosure")){block([Preprint#footnote(safe("preprint-disclosure"))])}
    correspondence()
  }
  let abstract()={
    let pairs=(("abstract-background",[Background:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusion:]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in pairs{if m("article_type",default:"original")=="original"{field(label,s(k))}else if has(s(k)){s(k);parbreak()}}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let statement(k,l)=if has(safe(k)){heading(numbering:none,l);safe(k);parbreak()}
  let declarations()={
    if named{part("author-contributions",[Author contributions])}
    statement("conflict-of-interest",[Conflicts of interest])
    if named and has(s("acknowledgements")) or has(safe("funding")){
      heading(numbering:none,[Acknowledgments]);if named{s("acknowledgements");parbreak()};if has(safe("funding")){field([Funding:],safe("funding"))}
    }
    statement("data-availability",[Data availability])
    statement("ai-disclosure",[AI-assisted technology])
  }
  let methods()={
    if has(safe("ethics")){field([Ethical approval:],safe("ethics"))}
    if has(safe("consent")){field([Informed consent:],safe("consent"))}
    if has(safe("trial-registration")){field([Clinical trial registration:],safe("trial-registration"))}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<enm-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<enm-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<enm-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<enm-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("enm-note").update(0)
      {
        show footnote:f=>{counter("enm-note").step();context{let n=counter("enm-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:numbering("a",n),body:f.body))<enm-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context {let notes=query(<enm-table-note>).filter(m=>m.value.table==i);if notes.len()>0{block(width:100%,notes.map(item=>[#super(item.value.mark) #item.value.body]).join([; ]))}}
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
    heading(numbering:none,[Online-Only Supplemental Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  let graphical()={
    heading(numbering:none,[Graphical abstract]);set figure(numbering:none);s("graphical-abstract")
  }
  if mode=="author-details"{capture(clean-body(),only:true);counter(footnote).update(0);title-details();declarations()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="graphical-abstract"{graphical()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);part("preprint-disclosure",[Previous publication]);part("ai-disclosure",[AI-assisted technology])}}
  else{
    if mode=="complete"{title-details();pagebreak(weak:true)}
    else if named{title();signatures(details:false)}
    if mode=="main" and has(safe("preprint-disclosure")){block([Preprint#footnote(safe("preprint-disclosure"))])}
    abstract();capture(clean-body())
    declarations();appendix()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<enm-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<enm-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")
    }
    if mode=="complete"{
      context if query(<enm-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
      if named{part("cover-letter",[Cover letter])}
    }else{
      if has(s("supplementary")){[Online-only supplemental material is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    }
  }
}
