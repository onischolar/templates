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
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<rscmc-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<rscmc-source-note>).any(x=>x.value==e.note.location()){e}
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
        #a.name#if a.at("corresponding",default:false){super("*")}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address],numbering:n=>("†","‡","§","¶","‖").at(calc.rem(n - 1,5)) + if n>5{str(calc.floor((n - 1)/5)+1)}else{""})}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let details()={title();signatures()}
  let abstract()=part("abstract",[Abstract])
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    if named{part("author-contributions",[Author contributions]);part("credit",[CRediT]);if authors.len()>10 and not has(s("author-contributions")) and not has(s("credit")){heading(numbering:none,[Author contributions]);[Not supplied.];parbreak()}}
    heading(numbering:none,[Conflicts of interest])
    if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if m("conflict_status")=="none"{[There are no conflicts to declare.]}else{[Not supplied.]};parbreak()
    heading(numbering:none,[Data availability])
    if has(safe("data-availability")){safe("data-availability")}else{[Not supplied.]};parbreak()
    if (named and has(s("acknowledgements"))) or has(safe("funding")) or has(safe("ai-disclosure")){
      heading(numbering:none,[Acknowledgements])
      if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
      field([Funding:],safe("funding"));field([AI disclosure:],safe("ai-disclosure"))
    }
  }
  let core-body()={
    let doc=s("body");let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("experimental","methods","materials and methods","experimental section"))
    let after=if methods==none{nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion","results and discussion","conclusions"))}else{let next=nodes.enumerate().find(p=>p.at(0)>methods and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let extra()=if has(safe("ethics")) or has(safe("consent")){
      if methods==none{heading(numbering:none,[Experimental])}
      field([Ethics statement:],safe("ethics"));field([Informed consent:],safe("consent"))
    }
    for (i,e) in nodes.enumerate(){if i==after{extra()};e}
    if after==none{extra()}
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    field([Date:],m("cover_date"))
    block(width:100%)[Editor-in-Chief, RSC Medicinal Chemistry]
    title()
    part("cover-letter",[Cover letter])
    heading(numbering:none,[Statement of significance]);if has(s("significance-statement")){s("significance-statement")}else{[Not supplied.]};parbreak();part("preferred-reviewers",[Preferred reviewers])
    signatures()
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let note-mark(n)=("‡","§","¶","‖").at(calc.rem(n - 1,4)) + if n>4{str(calc.floor((n - 1)/4)+1)}else{""}
  let refs()=context if has(s("bibliography")) or has(s("bib_manual")) or has(s("notes")) or query(<rscmc-text-note>).len()>0{
    heading(numbering:none,[Notes and references])
    if mode not in ("supplement",){
      for x in query(<rscmc-text-note>){block(width:100%,[#super(note-mark(x.value.n)) #x.value.body])}
      if has(s("notes")){s("notes");parbreak()}
    }
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<rscmc-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #[appears after Notes and references.]])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<rscmc-art> #if not only{[Unnumbered table appears after Notes and references.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rscmc-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<rscmc-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0{pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("rscmc-note").update(0)
      {
        show footnote:f=>{counter("rscmc-note").step();context{let n=counter("rscmc-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<rscmc-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<rscmc-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
        block(width:100%,[*Alt text:* #values.join("; ")])
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    part("supplementary-references",[Supplementary references])
    
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="graphical-abstract"{
    set page(numbering:none)
    show figure:set figure(numbering:none)
    show figure.caption:none
    s("graphical-abstract");parbreak();s("toc-text")
  }
  else if mode=="cover"{cover-letter()}
  else if mode=="response"{title();declaration("revision-response",[Response to referees])}
  else if mode=="significance"{title();heading(numbering:none,[Statement of significance]);if has(s("significance-statement")){s("significance-statement")}else{[Not supplied.]}}
  else{
    details()
    abstract()
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    {
      show footnote:f=>{
        counter("rscmc-body-notes").step();context{let n=counter("rscmc-body-notes").get().first()
        [#super(note-mark(n))#metadata(f.location())<rscmc-source-note>#metadata((n:n,body:f.body))<rscmc-text-note>]}
      }
      capture(clean-body())
    }
    declarations()
    part("appendix",[Appendix])
    pagebreak(weak:true);refs()
    context if query(<rscmc-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<rscmc-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true)}
    part("figure-legends",[Additional figure legends])
    if mode=="complete"{
      if has(s("graphical-abstract")) or has(s("toc-text")){pagebreak(weak:true);heading(numbering:none,[Table of contents entry]);{show figure:set figure(numbering:none);show figure.caption:none;s("graphical-abstract");parbreak();s("toc-text")}}
      if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
      if has(safe("revision-response")){pagebreak(weak:true);declaration("revision-response",[Response to referees])}
      if named and ("significance-statement","preferred-reviewers","cover-letter").any(k=>has(s(k))){pagebreak(weak:true);cover-letter()}
    }else{
      
      if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary information is supplied separately.];parbreak()}
    }
  }
}
