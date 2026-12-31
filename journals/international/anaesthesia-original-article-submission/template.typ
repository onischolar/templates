#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"complete")
  let art=m("article_type",default:"Original Article")
  let lead=2.5pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in)
  set text(font:("Calibri","Carlito")+latin-sans,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:13.5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:13.5pt,below:13.5pt)
  show heading.where(level:2):set text(style:"italic")
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[ ])
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()={
    block(width:100%,sticky:true,strong(art))
    if has(meta.title){block(width:100%,below:13.5pt,sticky:authors.len()>0,strong([Title: #meta.title #if named and has(m("meeting_presentation")){text("*")}]))}
    if named{
      if authors.len()>0{
        authors.map(a=>[
          #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        ]).join([, ]);parbreak()
      }
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{
        field([Correspondence to:],a.name)
        field([Email:],a.at("email",default:""))
      }
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if named{
      field([Social media handles:],m("social_media"))
      if has(m("meeting_presentation")){[#text("*")#m("meeting_presentation")];parbreak()}
    }
    field([Short title:],m("short_title"))
  }
  let summary()={
    let pieces=(("summary-introduction",[Introduction]),("summary-methods",[Methods]),("summary-results",[Results]),("summary-discussion",[Discussion]))
    if has(s("abstract")) or pieces.any(p=>has(s(p.first()))){
      heading(numbering:none,[Summary])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in pieces{if has(s(k)){block(width:100%,sticky:true,strong(label));s(k);parbreak()}}
    }
  }
  let methods-statements()={field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))}
  let body-content()={
    let doc=s("body");let found=false
    let required=has(safe("ethics")) or has(safe("consent"))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method(x)=x.func()==heading and x.depth==1 and lower(number-text(x.body)).contains("method")
    let has-methods=nodes.any(method)
    for e in nodes{
      if required and not found and not has-methods and e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion","conclusion","conclusions"){
        heading(numbering:none,[Methods]);methods-statements();found=true
      }
      e
      if not found and method(e){methods-statements();found=true}
    }
    if not found and required{heading(numbering:none,[Methods]);methods-statements()}
    s("tables")
    s("figures")
  }
  let acknowledgments()={
    let ack=if named{s("acknowledgements")}else{none}
    if has(ack) or ("trial-registration","data-availability","funding","conflict-of-interest").any(k=>has(safe(k))) or has(s("body")){
      heading(numbering:none,[Acknowledgments])
      if has(ack){ack;parbreak()}
      field([Trial registration:],safe("trial-registration"))
      if named and not has(safe("data-availability")){[Data accessibility:];parbreak()}
      else{field([Data accessibility:],safe("data-availability"))}
      field([Funding:],safe("funding"))
      field([Competing interests:],safe("conflict-of-interest"))
    }
    part("ai-disclosure",[AI disclosure])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<anae-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<anae-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<anae-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let mark(n)=if n<=6{("*","**","†","‡","§","¶").at(n - 1)}else{("†","‡","§","¶").at(calc.rem(n - 7,4))*(2+calc.floor((n - 7)/4))}
  let replay(kind,graphics:false)=context for (i,p) in query(<anae-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("anae-note").update(0)
      {
        show footnote:f=>{counter("anae-note").step();context [#mark(counter("anae-note").get().first())#metadata(f.location())<anae-hidden-note>]}
        p.body
      }
      if p.note!=none{block(p.note)}
      for (j,n) in notes-of(p.body).enumerate(){block(width:100%,[#mark(j+1) #n])}
    }else{
      if graphics{align(center,p.body)}
      if label!=none{block(width:100%,label)}
    }
    if p.translated!=none{block(p.translated)}
    if kind!=table and p.note!=none{block(p.note)}
    p.footnotes
  }
  show footnote.entry:e=>context if not query(<anae-hidden-note>).any(m=>m.value==e.note.location()){e}
  let supp()={
    set figure(numbering:"S1")
    set heading(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("appendix",[Appendix])
    part("supplementary",[Supporting information])
  }
  if mode=="title"{title()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    capture(body-content(),only:true)
    replay(image,graphics:true)
    s("figure-legends")
  }else if mode=="supporting"{supp()}
  else{
    title()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    summary()
    if has(s("abstract")) or ("summary-introduction","summary-methods","summary-results","summary-discussion").any(k=>has(s(k))){pagebreak(weak:true)}
    capture(body-content())
    acknowledgments()
    refs()
    context if query(<anae-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<anae-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Captions for Figures])
      replay(image,graphics:mode=="complete")
      s("figure-legends")
    }
    part("supporting-information-captions",[Online Supporting Information])
    if mode=="complete"{supp()}
    else if has(s("appendix")) or has(s("supplementary")){[Supporting information is supplied separately.]}
  }
}
