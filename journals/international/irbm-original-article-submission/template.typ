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
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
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
  show footnote.entry:e=>context if not query(<uo-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<uo-source-note>).any(x=>x.value==e.note.location()){e}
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
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       #if details and has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));if has(s("present-addresses")){footnote(s("present-addresses"))}
    }
  }
  let details()={
    title();signatures()
    if named{
      part("author-note",[Author notes]);part("acknowledgements",[Acknowledgments])
      if has(s("conflict-of-interest")){part("conflict-of-interest",[Declaration of competing interest])}
      else if m("conflict_status")=="none"{heading(numbering:none)[Declaration of competing interest];[The authors declare no competing interests.];parbreak()}
    }
  }
  let abstract()={
    if ("abstract","abstract-purpose","abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      let purpose=s("abstract-purpose")
      let background=s("abstract-background")
      if has(background) or has(purpose){field([Background and Objective:],if has(background) and has(purpose){[ #background #parbreak() #purpose ]}else if has(background){background}else{purpose})}
      field([Materials and Methods:],s("abstract-methods"))
      field([Results:],s("abstract-results"))
      field([Conclusion:],s("abstract-conclusions"))
    }
    field([Clinical trial registration:],safe("trial-registration"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let declarations()={
    for (k,l) in (("funding",[Funding]),("author-contributions",[CRediT authorship contribution statement]),("data-availability",[Data availability]),("ai-writing",[Declaration of generative AI and AI-assisted technologies in the writing process])){
      let v=safe(k)
      if has(v){heading(numbering:none,l);v;parbreak()}
      else if named and k=="funding" and m("funding_status")=="none"{heading(numbering:none,[Funding]);[No specific funding was received.];parbreak()}
    }
    if not named and has(safe("conflict-of-interest")){heading(numbering:none)[Declaration of competing interest];safe("conflict-of-interest");parbreak()}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()=if has(safe("ethics")) or has(safe("consent")){heading(level:2,numbering:none,[Ethical considerations]);field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))}
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-disclosure");parbreak()}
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
  let clean-body()={set heading(numbering:"1.1");core-body()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<uo-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image and mode!="complete"{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<uo-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<uo-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)={
    let marks=("a","b","c","d","e","f")
    marks.at(calc.rem(n - 1,marks.len())) * (calc.floor((n - 1)/marks.len())+1)
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<uo-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("uo-note").update(0)
      {
        show footnote:f=>{counter("uo-note").step();context{let n=counter("uo-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<uo-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<uo-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix-content()=if has(s("appendix")){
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
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="title-page"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);capture(appendix-content(),only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture(clean-body(),only:true);capture(appendix-content(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);capture(appendix-content(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="highlights"{heading(numbering:none,[Highlights]);s("highlights")}
  else if mode=="graphical-abstract"{set page(width:13cm,height:auto,margin:0pt,numbering:none);show figure:f=>f.body;s("graphical-abstract")}
  else if mode=="cover-letter"{title();if named{signatures();part("cover-letter",[Cover letter])}}
  else if mode=="declaration"{title();if named{signatures();if has(s("conflict-of-interest")){part("conflict-of-interest",[Declaration of competing interest])}else if m("conflict_status")=="none"{[The authors declare no competing interests.]}}}

  else{
    if named{details()}else{title()}
    if named and has(meta.title) and (authors.len()>0 or ("author-note","acknowledgements","conflict-of-interest","present-addresses").any(k=>has(s(k))) or has(m("correspondence_address"))) and ("abstract","body").any(k=>has(s(k))){pagebreak(weak:true);title()}
    abstract()
    
    capture(clean-body());if has(s("appendix")){capture(appendix-content())};declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<uo-art>).any(m=>m.value.kind==table) {pagebreak(weak:true);replay(table)}
    context if query(<uo-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);set par(leading:15.6pt);replay(image);s("figure-legends")}
    context if query(<uo-art>).any(m=>m.value.kind==image) and mode=="complete"{pagebreak(weak:true);replay(image,graphics:true)}
    part("supplementary-description",[Supporting information])
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("highlights")){pagebreak(weak:true);heading(numbering:none,[Highlights]);s("highlights")}
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,[Graphical Abstract]);s("graphical-abstract")}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    }
  }
}
