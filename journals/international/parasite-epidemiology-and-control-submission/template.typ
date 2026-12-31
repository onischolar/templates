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
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:none)
  set heading(numbering:"1.1",supplement:[Section])
  show table:set par.line(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<hpq-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<hpq-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      part("contact-details",[Contact details])
    }
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<hpq-art>])
      
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<hpq-art> #if not only{[Unnumbered table is supplied separately.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show pagebreak:none
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hpq-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<hpq-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if kind==table or (i>0 and graphics){pagebreak(weak:true)}
    let label=if p.n!=none{block(width:100%,sticky:true,[#strong([#p.supplement #p.n])#if p.title!=none{[. #p.title]}])}else{p.title}
    if kind==table{
      set par.line(numbering:none)
      if label!=none{block(width:100%,sticky:true,label)}
      counter("hpq-note").update(0)
      {
        show footnote:f=>{counter("hpq-note").step();context{let n=counter("hpq-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<hpq-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<hpq-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        if graphics{align(center,p.body)}
        let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
        
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>numbering("(A.1)",counter(heading).get().first(),n))
    if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Appendix]}
    a
  }
  let body-part(k,h)=if has(s(k)){heading(h);s(k);parbreak()}
  let content()={body-part("introduction",[Introduction]);body-part("methods",[Materials and methods]);body-part("results",[Results]);s("body");body-part("discussion",[Discussion]);body-part("conclusions",[Conclusions]);s("tables");s("figures");appendix()}
  let abs()={
    part("abstract",[Abstract])
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if has(s("abbreviations")){[Abbreviations#footnote(s("abbreviations"))];parbreak()}
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let decls()={
    if named{part("author-contributions",[CRediT authorship contribution statement]);part("funding",[Funding]);part("acknowledgements",[Acknowledgements])}
    heading(numbering:none)[Declarations of interest]
    if has(safe("conflicts")){safe("conflicts");parbreak()}
    else if m("conflict_status")=="none"{[None.];parbreak()}
    part(if named{"ethics"}else{"ethics-blind"},[Ethics])
    part(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
    part(if named{"ai-declaration"}else{"ai-declaration-blind"},[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
  }
  let details()={title();signatures()}
  if mode=="author-details"{details()}
  else if mode=="highlights"{title();part("highlights",[Highlights])}
  else if mode=="graphical"{title();part("graphical-abstract",[Graphical abstract])}
  else if mode=="figures"{capture(content(),only:true);replay(image,graphics:true);part("figure-legends",[Additional figure legends])}
  else if mode=="tables"{capture(content(),only:true);replay(table)}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter])}}
  else if mode=="supplement"{title();part("supplement",[Supplementary material]);refs()}
  else{
    title();if named{signatures()}
    abs()
    capture(content())
    decls()
    refs()
    replay(table)
    context if query(<hpq-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      heading(numbering:none)[Figure captions]
      replay(image,graphics:mode=="complete");part("figure-legends",[Additional figure captions])
    }
    if mode=="complete"{
      part("highlights",[Highlights]);part("graphical-abstract",[Graphical abstract]);part("supplement",[Supplementary material]);if named{part("cover-letter",[Cover letter])}
    }else if has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
  }
}
