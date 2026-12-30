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
  let lead=7.65pt
  let blue=rgb("#0070C0")
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt,fill:blue)
  show heading.where(level:1):upper
  show heading.where(level:3):set text(weight:"bold",fill:black)
  show heading.where(level:4):set text(weight:"regular",fill:black)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show link:set text(fill:blue)
  show link:underline
  show ref:set text(fill:blue)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set align(left)
  set table(inset:(x:4pt,y:lead/2),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  set par.line(numbering:if mode=="main" and m("line_numbers",default:true){"1"}else{none},number-margin:left,number-align:right,numbering-scope:"document",number-clearance:10pt)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:e=>context if not query(<vs-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<vs-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10.5pt,top-edge:1em,bottom-edge:0pt)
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
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let equal=if named{m("equal_contributors").split(regex(" *; *")).filter(has).dedup()}else{()}
  let signatures(details:true)=if named{
    set text(size:12pt)
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.name in equal{super("#")}#if a.at("corresponding",default:false){super("*")}#if details and has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      if equal.len()>0{field([Equal contribution:],equal.join("; "))}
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
  let conflict=if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if m("no_conflict",default:false){[The authors declare no conflicts of interest.]}
  let funding=if has(safe("funding")){safe("funding")}else if m("no_funding",default:false){[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
  let details()={
    field([Type of paper:],(research:[Research article],review:[Review article],letter:[Letter],perspective:[Perspective]).at(kind))
    title();signatures();correspondence()
  }
  let abstract()={
    let pairs=(("abstract-background",[Background:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    let filled=has(s("abstract")) or pairs.any(p=>has(s(p.first())))
    if filled and (kind!="letter" or mode=="complete"){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{if has(s(k)){if kind=="review"{s(k);parbreak()}else{field(l,s(k))}}}
    }else if filled{[Abstract is not part of this article type.];parbreak()}
    if meta.keywords_list.len()>0 and (kind!="letter" or mode=="complete"){field([Keywords:],meta.keywords_list.join(", "))}
  }
  let clean-body()={
    let doc=s("body");let found=false
    for e in if has(doc){doc.at("children",default:(doc,))}else{()}{
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){field([AI-assisted research methods:],safe("ai-research"));found=true}
    }
    if not found{field([AI-assisted research methods:],safe("ai-research"))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<vs-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="complete"{[appears in the end matter.]}else{[is supplied separately.]}}else{[appears in the end matter.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<vs-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<vs-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<vs-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("vs-note").update(0)
      {
        show footnote:f=>{counter("vs-note").step();context{let n=numbering("1",counter("vs-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<vs-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<vs-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
    title();signatures(details:false);part("cover-letter",[Cover letter])
    if has(s("ai-disclosure")){field([AI disclosure:],s("ai-disclosure"))}
  }
  let disclosures()={
    if kind=="letter"{
      if has(funding) or has(conflict) or has(safe("ethics")) or has(safe("consent")){
        let notes=((funding,[Funding:]),(conflict,[Conflict of interest:]),(safe("ethics"),[Ethics statement:]),(safe("consent"),[Consent:])).filter(x=>has(x.first())).map(x=>[#x.last() #x.first()])
        [Disclosures#footnote(notes.join(linebreak()))]
        parbreak()
      }
      field([Data availability:],safe("data-availability"))
      if named{part("author-contributions",[Author contributions])}
    }else{
      part(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
      if has(safe("ethics")) or has(safe("consent")){
        heading(numbering:none,[Ethics statement]);safe("ethics");parbreak();field([Informed consent:],safe("consent"))
      }
      if named{part("author-contributions",[Author contributions])}
      if has(conflict){heading(numbering:none,[Conflict of interest]);conflict;parbreak()}
    }
    part(if named{"ai-disclosure"}else{"ai-disclosure-blind"},[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    if kind!="letter" and (named and has(s("acknowledgements")) or has(funding)){
      heading(numbering:none,[Acknowledgments]);if named{s("acknowledgements");parbreak()};field([Funding:],funding)
    }
  }
  let ga()={
    show figure.where(kind:image):set figure(numbering:none)
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{f.body;if f.caption!=none{f.caption.body}}else{p.body;if p.title!=none{p.title};if p.note!=none{p.note};p.footnotes}
    }
    s("graphical-abstract");if has(s("graphical-abstract-caption")){s("graphical-abstract-caption")}
  }
  if mode=="figures"{capture({clean-body();appendix();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture({clean-body();appendix();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="legends"{capture({clean-body();appendix();s("tables");s("figures")},only:true);heading(numbering:none,[Figure legend]);replay(image);s("figure-legends")}
  else if mode=="highlights"{part("highlights",[Highlights])}
  else if mode=="graphical-abstract"{
    set page(width:180mm,height:auto,margin:0pt,numbering:none)
    ga()
  }
  else if mode=="title"{details()}
  else if mode=="supplement"{title();signatures(details:false);part("supplementary",[Supplementary material]);refs()}
  else if mode=="cover"{cover()}
  else if mode=="response"{title();part("response-letter",[Response to reviewers])}
  else{
    details()
    if has(s("highlights")){part("highlights",[Highlights])}
    if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    if kind!="letter"{pagebreak(weak:true)}
    capture(clean-body())
    disclosures()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    capture(appendix())
    capture({s("tables");s("figures")},markers:false)
    context if query(<vs-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legend]);replay(image);s("figure-legends")
    }
    context if query(<vs-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{
      context if query(<vs-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
      if has(s("graphical-abstract")) or has(s("graphical-abstract-caption")){pagebreak(weak:true);heading(numbering:none,[Graphical abstract]);ga()}
      if has(s("supplementary")){pagebreak(weak:true);part("supplementary",[Supplementary material])}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
      if has(s("response-letter")){pagebreak(weak:true);part("response-letter",[Response to reviewers])}
    }else{if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()};if has(s("graphical-abstract")) or has(s("graphical-abstract-caption")){[Graphical abstract supplied separately.]}}
  }
}
