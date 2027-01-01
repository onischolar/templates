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
  set page(paper:"us-letter",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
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
      let degrees=m("author_degrees").split(";")
      authors.enumerate().map(((i,a))=>[
        #a.name#if details and has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{c=authors.slice(0,calc.min(1,authors.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Business telephone:],m("correspondence_phone"));field([Home telephone:],m("correspondence_home_phone"));field([Fax:],m("correspondence_fax"));if has(s("present-addresses")){footnote(s("present-addresses"))}
    }
  }
  let funding-conflict()=if named{
    if has(s("funding")){part("funding",[Funding])}else if m("funding_status")=="none"{heading(numbering:none,[Funding]);[No specific funding was received.];parbreak()}
    if has(s("conflict-of-interest")){part("conflict-of-interest",[Conflict of Interest Statement])}
    else if m("conflict_status")=="none"{heading(numbering:none,[Conflict of Interest Statement]);[The authors declare that they have no financial conflict of interest with regard to the content of this manuscript.];parbreak()}

  }
  let details()={
    [Original Article];parbreak();title();signatures();part("author-note",[Author notes]);field([Word count:],m("word_count"))
    field([Trial registration:],safe("trial-registration"))
    funding-conflict()
  }
  let abstract()={
    if ("abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      field([Background:],s("abstract-background"))
      if has(s("abstract-methods")) or has(s("abstract-results")){[*Methods and Results:* #if has(s("abstract-methods")){s("abstract-methods")} #if has(s("abstract-results")){s("abstract-results")}];parbreak()}
      field([Conclusions:],s("abstract-conclusions"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    part("condensed-abstract",[Condensed abstract])
    part("abbreviations",[Abbreviations])
  }
  let declarations()={
    funding-conflict()
    if named{part("author-contributions",[Author Contributions])}
    if has(safe("data-availability")){heading(numbering:none,[Data Sharing Statement]);safe("data-availability");parbreak()}
    if has(safe("ai-writing")){heading(numbering:none,[Declaration of generative AI use in writing]);safe("ai-writing");parbreak()}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let discussion=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body))=="discussion")
    let after-discussion=if discussion==none{none}else{nodes.slice(discussion+1).position(e=>e.func()==heading and e.depth==1)}
    let disc-end=if discussion==none or after-discussion==none{nodes.len()}else{discussion+1+after-discussion}
    let discussion-note()=if has(s("new-knowledge-gained")){heading(level:2,numbering:none,[New Knowledge Gained and Clinical Implications]);s("new-knowledge-gained");parbreak()}
    let with-discussion(a,b)={if a<=disc-end and disc-end<=b{nodes.slice(a,disc-end).join();discussion-note();nodes.slice(disc-end,b).join()}else{nodes.slice(a,b).join()}}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={
      if has(safe("ethics")) or has(safe("consent")){heading(level:2,numbering:none,[Ethical Statement]);field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))}
      if has(safe("trial-registration")){field([Trial registration:],safe("trial-registration"))}
      if has(safe("data-access-attestation")){heading(level:2,numbering:none,[Data access and verification]);safe("data-access-attestation");parbreak()}
      if has(safe("statistical-analysis")){heading(level:2,numbering:none,[Statistical analysis]);safe("statistical-analysis");parbreak()}
    }
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-disclosure");parbreak()}
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,methods+1).join()
      nodes.slice(methods+1,end).join()
      ethics();ai()
      with-discussion(end,nodes.len())
    }else{
      with-discussion(0,nodes.len());parbreak()
      ethics();ai()
    }
    s("tables");s("figures")
  }
  let clean-body()=core-body()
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
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<uo-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<uo-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)=numbering("a",n)
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<uo-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n* #p.title]}else{p.title}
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
  let appendix-content()={
    let doc=s("appendix")
    if has(doc){
      heading(numbering:none,[Appendix])
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none,[Appendix A])}
      nodes.join()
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
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);capture(appendix-content(),only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture(clean-body(),only:true);capture(appendix-content(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);capture(appendix-content(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover-letter"{if named{title();signatures(details:false);part("cover-letter",[Cover letter])}}
  else if mode=="response"{if named{title();part("reviewer-response",[Rebuttal letter])}}
  else if mode=="graphical-abstract"{set page(width:18cm,height:11cm,margin:0pt,numbering:none);set figure(numbering:none);show figure:f=>f.body;align(center+horizon,s("graphical-abstract"))}
  else{
    if named{details();if has(meta.title){pagebreak(weak:true)}}else{title()}

    abstract()
    
    capture(clean-body());if has(s("appendix")){capture(appendix-content())};if named{part("acknowledgements",[Acknowledgments])};declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<uo-art>).any(m=>m.value.kind==table) {pagebreak(weak:true);replay(table)}
    context if query(<uo-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) or has(s("graphical-abstract-legend")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);set par(leading:15.6pt);replay(image,graphics:true);s("figure-legends");part("graphical-abstract-legend",[Graphical abstract legend])}
    
    part("supplementary-description",[Supporting information])
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,[Graphical Abstract]);s("graphical-abstract")};if named{part("reviewer-response",[Rebuttal letter])}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()};if named and has(s("reviewer-response")){[The rebuttal letter is supplied separately.];parbreak()}
    }
  }
}
