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
  let mode=m("document_part",default:"main")
  let lead=6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+right)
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
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("jci-note").step()
    context{let n=counter("jci-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<jci-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>context if e.note.numbering!="1" and not query(<gcc-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<gcc-source-note>).any(x=>x.value==e.note.location()){e}
  show figure.where(kind:table):f=>context{
    let start=here()
    counter("jci-table-note").update(0)
    {
      show footnote:n=>{
        counter("jci-table-note").step()
        context{let mark=numbering("a",counter("jci-table-note").get().first());[#super(mark)#metadata((loc:n.location(),mark:mark,body:n.body))<jci-inline-note>]}
      }
      f
    }
    context{
      let items=query(selector(<jci-inline-note>).after(start).before(here()))
      for x in items{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
    }
  }
  let notes()=context{
    let entries=query(<jci-note>)
    if entries.len()>0 or has(s("endnotes")){
      heading(numbering:none)[Endnotes]
      for item in entries{block(width:100%,above:lead,below:lead,[#item.value.n. #item.value.body])}
      s("endnotes");parbreak()
    }
  }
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
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}#if details and has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){field([Email (#a.name):],a.email)}}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
    }
  }
  let details()={
    title();signatures();field([Short title:],m("short_title"))
    if named{part("author-note",[Author notes]);part("presentation",[Previous presentation])}
  }
  let declarations()={
    if named and has(s("acknowledgements")){part("acknowledgements",[Acknowledgments])}
    for (k,l) in (("funding",[Funding information]),("author-contributions",[Author contributions]),("conflict-of-interest",[Conflict of interest]),("data-availability",[Data availability statement]),("ai-writing",[AI-assisted writing disclosure]),("permissions",[Permissions])){
      let v=safe(k)
      if has(v){heading(numbering:none,l);v;parbreak()}
      else if named and k=="funding" and m("funding_status")=="none"{heading(numbering:none,l);[None declared.];parbreak()}
      else if named and k=="conflict-of-interest" and m("conflict_status")=="none"{heading(numbering:none,l);[Authors state no conflict of interest.];parbreak()}
      else if named and k in ("funding","author-contributions","conflict-of-interest") and (has(s("body")) or has(s("abstract"))){heading(numbering:none,l)}
    }
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract");parbreak()}
    if has(m("msc")){field([MSC 2020:],m("msc"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let boundary=if method==none{nodes.len()}else{range(method+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).depth<=nodes.at(method).depth)}
    let end=if boundary==none{nodes.len()}else{boundary}
    nodes.slice(0,end).join()
    for (k,l) in (("ethics",[Ethical approval]),("consent",[Informed consent]),("ai-disclosure",[AI disclosure])){if has(safe(k)){heading(level:2,numbering:none,l);safe(k);parbreak()}else if named and k=="ethics" and m("no_human_animals",default:false){heading(level:2,numbering:none,l);[The conducted research is not related to either human or animals use.];parbreak()}}

    nodes.slice(end).join()
    part("abbreviations",[Abbreviations])
    s("tables");s("figures")
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+4pt,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  let clean-body()={{set heading(numbering:"1.1");core-body()};appendix()}
  let cover-letter()=if named{
    block(width:100%)[Editor-in-Chief, Journal of Causal Inference]
    title()
    s("cover-letter");parbreak()
    let v=safe("conflict-of-interest");if has(v){field([Conflict of Interest:],v)}else if m("conflict_status")=="none"{field([Conflict of Interest:],[None declared.])}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<gcc-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="revision"{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<gcc-art> #if not only{[Unnumbered table #if mode=="revision"{[is supplied separately.]}else{[appears after References.]}]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<gcc-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<gcc-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("gcc-note").update(0)
      {
        show footnote:f=>{counter("gcc-note").step();context{let n=counter("gcc-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<gcc-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<gcc-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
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
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="title-page"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover-letter"{cover-letter()}
  else if mode=="revision-response"{title();if named{signatures();part("revision-response",[Response to reviewers])}}
  else{
    details()
    abstract()
    if mode=="revision"{capture(clean-body())}else{clean-body()}
    notes();declarations()
    if has(s("bibliography")) or has(s("bib_manual")){refs()}
    if mode=="revision"{
      context if query(<gcc-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
    }else{part("figure-legends",[Figure legends])}
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover-letter()}
      if named and has(s("revision-response")){pagebreak(weak:true);part("revision-response",[Response to reviewers])}
    }else{
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
