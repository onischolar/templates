#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"complete")
  let scoping=m("review_type",default:"narrative")=="scoping"
  let lead=14.3pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:1in,right:1in,top:1in,bottom:63pt),numbering:"1",number-align:right+bottom)
  set text(font:("Arial","Liberation Sans")+latin-sans,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("complete","submission"){"1"}else{none},numbering-scope:"document",number-clearance:9pt)
  set heading(numbering:none)
  show heading.where(level:1):set text(weight:"bold",size:11pt)
  show heading.where(level:2):set text(weight:"bold",size:11pt)
  show heading.where(level:3):set text(weight:"bold",style:"italic",size:11pt)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(stroke:none,align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set text(weight:"regular")
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show table:set par.line(numbering:none)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
  let orgs=authors.map(units).flatten().dedup()
  let title()={
    if has(meta.title){align(center,block(width:100%,below:lead,sticky:authors.len()>0,strong(meta.title)))}
    if named{
      if authors.len()>0{
        align(center,authors.map(a=>[
          #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
          #if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
        ]).join([, ]));parbreak()
      }
      for (i,u) in orgs.enumerate(){align(center,[#super(str(i+1))#u]);parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{c=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in c{
        heading(numbering:none,[Correspondence])
        [Address correspondence concerning this article to #a.name#if has(m("correspondence_address")){[, #m("correspondence_address")]}. #if has(a.at("email",default:"")){[Email: #link("mailto:"+a.email,a.email)]}]
        parbreak()
      }
      if c.len()==0{field([Correspondence:],m("correspondence_address"))}
      part("acknowledgements",[Acknowledgments])
      part("disclosures",[Disclosures])
    }
  }
  let abstract()={
    let narrative=(("abstract-purpose",[PURPOSE:]),("abstract-search-methods",[SEARCH METHODS:]),("abstract-search-results",[SEARCH RESULTS:]),("abstract-discussion-conclusions",[DISCUSSION AND CONCLUSIONS:]))
    let scope=(("abstract-background",[BACKGROUND:]),("abstract-objective",[OBJECTIVE:]),("abstract-eligibility",[ELIGIBILITY CRITERIA:]),("abstract-sources",[SOURCES OF EVIDENCE:]),("abstract-charting",[CHARTING METHODS:]),("abstract-results",[RESULTS:]),("abstract-conclusions",[CONCLUSIONS:]))
    let sections=if scoping{scope+narrative}else{narrative+scope}
    if has(s("abstract")) or sections.any(p=>has(s(p.first()))){
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,label) in sections{field(label,s(k))}
    }
    if meta.keywords_list.len()>0{field([KEYWORDS:],meta.keywords_list.join("; "))}
    part("key-takeaways",[KEY TAKEAWAYS:])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[REFERENCES])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false,flow:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,flow:flow))<arcr-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or flow or mode=="complete"{[appears after References.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none,flow:false))<arcr-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<arcr-note-hidden>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let mark(n)=("*","†","‡").at(calc.rem(n - 1,3))*(calc.floor((n - 1)/3)+1)
  let replay(kind,graphics:false)=context for p in query(<arcr-art>).map(m=>m.value).filter(v=>v.kind==kind){
    let label=if p.n!=none{[#p.supplement #p.n. #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,strong(label))}
      counter("arcr-note").update(0)
      {
        show footnote:f=>{counter("arcr-note").step();context [#super(mark(counter("arcr-note").get().first()))#metadata(f.location())<arcr-note-hidden>]}
        p.body
      }
      if p.note!=none{block(p.note)}
      for (j,n) in notes-of(p.body).enumerate(){block(width:100%,[#super(mark(j+1)) #n])}
    }else{
      if graphics or p.flow{align(center,p.body)}
      if label!=none{block(width:100%,strong(label))}
    }
    if p.translated!=none{block(p.translated)}
    if kind!=table and p.note!=none{block(p.note)}
    p.footnotes
    parbreak()
  }
  show footnote.entry:e=>context if not query(<arcr-note-hidden>).any(m=>m.value==e.note.location()){e}
  let supplement()={
    part("appendix",[Appendix])
    part("supplementary",[Supplementary material])
  }
  if mode=="title"{title()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    capture(s("flow-diagram"),only:true,flow:true)
    capture([#s("body")#s("tables")#s("figures")],only:true)
    replay(image,graphics:true)
    s("figure-legends")
  }else if mode=="supplement"{supplement()}
  else{
    title()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    abstract()
    if (has(s("abstract")) or meta.keywords_list.len()>0) and has(s("body")){pagebreak(weak:true)}
    if has(s("flow-diagram")){capture(s("flow-diagram"),flow:scoping)}
    capture([#s("body")#s("tables")#s("figures")])
    part("ai-disclosure",[AI disclosure])
    refs()
    replay(table)
    replay(image,graphics:mode=="complete")
    s("figure-legends")
    part("boxes",[Boxes])
    if mode=="complete"{supplement()}
    else if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.]}
  }
}
