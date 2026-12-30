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
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<jerd-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jerd-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<jerd-source-note>).any(m=>m.value==e.note.location())){e}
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
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if details and has(a.at("present_address",default:"")){footnote(numbering:"a",[Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      for a in authors{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}
    }
  }
  let correspondence()=if named{
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    if c.len()>0 or ("correspondence_address","correspondence_phone","correspondence_fax").any(k=>has(m(k))){
      heading(numbering:none,[Correspondence to])
      for a in c{field([Name:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
    }
  }
  let details()={
    set par(leading:6pt,spacing:6pt)
    title();signatures();if named{field([Academic degrees:],m("author_degrees"));field([Meeting name:],m("meeting_name"));field([Meeting date:],m("meeting_date"));field([Meeting location:],m("meeting_location"))};correspondence()
    if named{field([Acknowledgments:],s("acknowledgements"))}
    field([Funding:],safe("funding"));field([Ethics approval:],safe("ethics"));field([Patient consent:],safe("consent"));field([Trial registration:],safe("trial-registration"));field([Permission to reproduce material:],safe("permissions"));field([Data availability statement:],safe("data-availability"))
    if has(safe("conflict-of-interest")){field([Conflict of interest:],safe("conflict-of-interest"))}else if named and m("no_conflict",default:false){field([Conflict of interest:],[The authors do not have any financial interest in the companies whose materials are included in this article.])}
    if named{field([Author contributions:],s("author-contributions"))}
  }
  let abstract()={
    let common=(("abstract-background",[Objective:]),("abstract-methods",[Materials and Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    let clinical=(("abstract-background",[Objective:]),("abstract-clinical-considerations",[Clinical Considerations:]),("abstract-conclusions",[Conclusions:]))
    let review=(("abstract-background",[Objective:]),("abstract-overview",[Overview:]),("abstract-conclusions",[Conclusions:]))
    let pairs=if kind in ("case","technique"){clinical}else if kind=="general-review"{review}else{common}
    let all=("abstract-background","abstract-methods","abstract-results","abstract-clinical-considerations","abstract-overview","abstract-conclusions")
    if has(s("abstract")) or all.any(k=>has(s(k))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{field(l,s(k))}
      for k in all.filter(k=>not pairs.any(p=>p.first()==k)){if has(s(k)){s(k);parbreak()}}
    }
    heading(numbering:none,[Clinical Significance])
    if has(s("clinical-significance")){s("clinical-significance");parbreak()}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let method-disclosures()={
    field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Trial registration:],safe("trial-registration"));field([Permission to use materials:],safe("permissions"));field([Use of AI:],safe("ai-disclosure"))
  }
  let clean-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let found=false
    for e in nodes{
      let method=e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method")
      if not found and method and has(s("research-hypotheses")){field([Research hypotheses:],s("research-hypotheses"))}
      e
      if not found and method{method-disclosures();found=true}
    }
    if not found and has(s("research-hypotheses")){field([Research hypotheses:],s("research-hypotheses"))};if not found and (has(doc) or ("trial-registration","ethics","consent","permissions","ai-disclosure").any(k=>has(safe(k)))){method-disclosures()};if has(s("conclusions")){s("conclusions");parbreak()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jerd-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="revision"{[is supplied separately.]}else{[appears after References.]}}else if mode=="revision"{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jerd-art> #if not only and markers{if mode=="revision"{[Unnumbered table is supplied separately.]}else{[Unnumbered table appears after References.]}}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jerd-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jerd-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jerd-note").update(0)
      {
        show footnote:f=>{counter("jerd-note").step();context{let n=numbering("a",counter("jerd-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jerd-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jerd-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false)
    heading(numbering:none,[Supporting Information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]));let a=s("appendix");if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])};a};s("supplementary")
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:false)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover Letter])}}
  else{
    if mode=="complete"{details();pagebreak(weak:true)}
    title();if named and mode!="complete"{signatures(details:false);if has(s("acknowledgements")) or has(s("funding")) or has(s("conflict-of-interest")){[Author information and disclosures are supplied on the separate title page.];parbreak()}}
    abstract()
    {
      show footnote:f=>{
        counter("jerd-endnote").step()
        context{let n=counter("jerd-endnote").get().first();[#super(str(n))#metadata((number:n,loc:f.location(),body:f.body))<jerd-endnote>]}
      }
      capture(clean-body())
    }
    if mode!="complete" and has(safe("data-availability")){part(if named{"data-availability"}else{"data-availability-blind"},[Data availability statement])}
    context if query(<jerd-endnote>).len()>0{
      heading(numbering:none,[Endnotes])
      for e in query(<jerd-endnote>){[#e.value.number. #e.value.body];parbreak()}
    }
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if mode!="revision" and query(<jerd-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<jerd-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);if mode!="revision"{replay(image,graphics:true);pagebreak(weak:true)};heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary"))){parbreak();[Supporting information is supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if named{part("cover-letter",[Cover Letter])}
    }
  }
}
