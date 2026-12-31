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
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<hpp-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<hpp-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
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
      authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if details and has(a.at("present_address",default:"")){footnote(numbering:"a",[Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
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
  let disclosures()=if named{
    part("conflict-of-interest",[Conflict of Interest])
    part("author-contributions",[Authors’ contribution])
    part("acknowledgements",[Acknowledgements])
    part("funding",[Funding])
    if has(s("ethics")){part("ethics",[Ethics approval and consent to participate])}
    else if m("no_human_animal_data",default:false){field([Ethics approval and consent to participate:],[Not applicable.])}
    if has(s("consent")){field([Consent to participate:],s("consent"))}
    if has(s("consent-to-publish")){part("consent-to-publish",[Consent to publish])}
    else if m("no_individual_data",default:false){field([Consent to publish:],[Not applicable.])}
  }
  let details()={
    title();signatures();correspondence()
    field([Running title:],m("short_title"))
    disclosures()
  }
  let abstract()={
    let pairs=(("abstract-background",[Background:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusion:]))
    let filled=has(s("abstract")) or pairs.any(p=>has(s(p.first()))) or has(safe("trial-registration"))
    let standard=kind in ("research","short","systematic")
    if filled and (standard or mode=="complete"){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{if has(s(k)){if kind in ("review","mini-review"){s(k);parbreak()}else{field(l,s(k))}}}
      field([Trial registration:],safe("trial-registration"));field([Data set identifier and repository:],safe("abstract-data-identifier"))
    }else if filled{[Abstract is not part of this article type.];parbreak()}
    if meta.keywords_list.len()>0 and (standard or mode=="complete"){field([Keywords:],meta.keywords_list.sorted(key:k=>lower(k)).join("; "))}
    if has(safe("funding")){field([Funding:],safe("funding"))}else if not named and has(s("funding")){field([Funding:],[Withheld for anonymous review.])}
  }
  let method-disclosures()={
    if has(safe("ethics")){field([Ethics approval:],safe("ethics"))}
    else if m("no_human_animal_data",default:false){field([Ethics approval:],[Not applicable.])}
    field([Informed consent:],safe("consent"))
  }
  let clean-body()={
    let doc=s("body");let found=false
    for e in if has(doc){doc.at("children",default:(doc,))}else{()}{
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){method-disclosures();found=true}
    }
    if not found{method-disclosures()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<hpp-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[appears with the end-matter artwork.]}else{[appears with the end-matter artwork.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<hpp-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hpp-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<hpp-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){parbreak()}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("hpp-note").update(0)
      {
        show footnote:f=>{counter("hpp-note").step();context{let n=numbering("1",counter("hpp-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<hpp-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<hpp-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])}
    a
  }
  let cover()=if named{
    title();signatures(details:false)
    part("cover-letter",[Cover letter])
    part("conflict-of-interest",[Conflict of Interest])
  }
  if mode=="figures"{capture({clean-body();appendix();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:false)}
  else if mode=="tables"{capture({clean-body();appendix();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="supplement"{title();signatures(details:false);part("supplementary",[Additional files]);refs()}
  else if mode=="cover"{cover()}
  else if mode=="response"{title();part("response-letter",[Response to reviewers])}
  else if mode=="graphical-abstract"{show figure:f=>f.body;s("graphical-abstract")}
  else{
    if mode=="complete"{details();parbreak()}else{title();signatures(details:false)}
    abstract()
    capture(clean-body())
    if named and mode!="complete"{part("conflict-of-interest",[Conflict of Interest]);part("author-contributions",[Authors’ contribution]);part("acknowledgements",[Acknowledgements]);part("consent-to-publish",[Consent to publish])}
    field([Ethical Considerations:],safe("ethics"));field([Data Availability Statement:],safe("data-availability"));field([Code Availability Statement:],safe("code-availability"));field([Data Sharing Statement:],safe("data-sharing-statement"))
    field([Use of AI:],safe("ai-disclosure"))
    if has(s("bibliography")) or has(s("bib_manual")){parbreak();refs()}
    capture(appendix())
    capture({s("tables");s("figures")},markers:false)
    context if query(<hpp-art>).any(m=>m.value.kind==table){parbreak();replay(table)}
    context if query(<hpp-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      parbreak();heading(numbering:none,[Figures]);replay(image,graphics:true);s("figure-legends")
    }
    if has(s("additional-files-list")){part("additional-files-list",[List of additional files])}
    if has(s("graphical-abstract")){if mode=="complete"{heading(numbering:none,[Graphical abstract]);{show figure:f=>f.body;s("graphical-abstract")}}else{[Graphical abstract supplied separately.]}}
    if mode=="complete"{
      // Artwork was rendered above as required for both main and complete.
      if has(s("supplementary")){parbreak();part("supplementary",[Additional files])}
      if named and has(s("cover-letter")){parbreak();cover()}
      if has(s("response-letter")){parbreak();part("response-letter",[Response to reviewers])}
    }else if has(s("supplementary")){[Additional files are supplied separately.]}
  }
}
