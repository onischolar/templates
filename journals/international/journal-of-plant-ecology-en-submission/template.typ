#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"manuscript")
  let title=m("title")
  let lang="en"
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+right)
  set page(header:if has(m("running_head")) and not blind and mode in ("manuscript","complete"){align(left,text(font:latin-serif,size:10pt,m("running_head")))})
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:false,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="manuscript" and m("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image{oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none{block(above:6pt,align(left,p.note))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let field(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  let title-page()={
    if has(m("running_head")){block(width:100%,[Running title: #m("running_head")])}
    if has(title){block(width:100%,sticky:true,text(size:12pt,weight:"bold",title))}
    if has(m("subtitle")){block(width:100%,sticky:true,m("subtitle"))}
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for a in people{
        let af=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if af.len()>0{block(width:100%,af.join("; "))}
        if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      }
    }
    if not blind and has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
    if not blind and has(m("telephone")){block(width:100%,[Tel: #m("telephone")])}
    if not blind and has(m("fax")){block(width:100%,[Fax: #m("fax")])}
  }
  let abstracts()={
    if has(s("abstract")){
      block(width:100%,sticky:true,strong[Abstract])
      s("abstract")
      parbreak()
    }
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,[#strong[Keywords:] #ks.join(", ")])}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,[Appendix #counter(heading).display("A") #h.body])
      }
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
  let capture(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jpe-art>])
      if not source-only{
        block(width:100%,if f.kind==table{[\[Insert #f.supplement #n here; the table is included at the end of the manuscript.\]]}else{[\[#f.supplement #n is included in the separate Figures export.\]]})
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<jpe-art>#if not source-only{block(width:100%,[\[This table is included at the end of the manuscript.\]])}])
    }
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jpe-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if mode!="figures" or not query(<jpe-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    for (i,item) in query(<jpe-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or kind==table) and not legends{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:8pt,below:6pt,sticky:kind==table,if kind==image{text(font:("Arial",)+latin-sans,size:12pt,[#item.num: #item.title])}else{[#strong(item.num). #item.title]})}else{none}
      if kind==table and legends{cap}else if kind==table{cap;item.body}
      else if legends{cap}
      else{v(6pt);align(center,item.body);cap}
      if kind==image{alt-line(meaningful-alt(item.body,item.title))}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k)}
  let main-body()={
    section([Introduction],"introduction")
    section([Materials and Methods],"methods")
    section([Results],"results")
    section([Discussion],"discussion")
    s("body")
  }
  let source()={main-body();s("figures");s("tables");appendix()}
  let mandatory(label,v)={
    block(width:100%,sticky:true,strong(label))
    if has(v){v;parbreak()}
  }
  let statements()={
    if not blind{
      field([Funding],s("funding"))
      field([Acknowledgments],s("acknowledgements"))
      field([Author contributions],s("author-contributions"))
    }
    let ci=if blind{s("competing-interests-blind")}else{s("competing-interests")}
    mandatory([Conflict of interest],if has(ci){ci}else if m("no_competing_interests",default:false){[The authors declare no conflicts of interest.]}else{none})
    field([Data availability],if blind{s("data-availability-blind")}else{s("data-availability")})
    field([AI use disclosure],s("ai-declaration"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:6mm)}
    else{s("bib_manual")}
  }
  if mode=="figures"{
    set footnote.entry(separator:none)
    title-page()
    replay(image)
    capture({abstracts();source()},source-only:true)
  }else if mode=="title-page"{
    title-page()
    statements()
  }else if mode=="graphical-abstract"{
    title-page()
    field([Graphical abstract],s("graphical-abstract"))
    field([Teaser text],s("teaser-text"))
  }else if mode=="cover-letter"{
    title-page()
    field([Cover letter],s("cover-letter"))
    if not blind and has(s("cover-letter")){v(12pt);block(width:100%,[Corresponding author signature: #line(length:45mm)])}
  }else if mode=="supplement"{
    title-page()
    field([Supplementary material],s("supplement"))
  }else{
    if not blind{
      title-page()
      if people.len()>0 and (has(s("abstract")) or has(s("body"))){pagebreak(weak:true)}
    }else if has(title){block(width:100%,sticky:true,text(weight:"bold",title))}
    if mode=="complete"{abstracts()}else{capture(abstracts())}
    if mode=="complete"{source()}else{capture(source())}
    statements()
    refs()
    if mode=="complete"{
      field([Supplementary material],s("supplement"))
      field([Graphical abstract],s("graphical-abstract"))
      field([Teaser text],s("teaser-text"))
      if not blind{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("supplement")){block(width:100%,[Supplementary material is included in the separate Supplement export.])}
      if has(s("graphical-abstract")) or has(s("teaser-text")){block(width:100%,[Graphical abstract and teaser text are available in the separate Graphical abstract export.])}
      context if query(<jpe-art>).any(v=>v.value.kind==table){replay(table)}
      context if query(<jpe-art>).any(v=>v.value.kind==image){
        pagebreak(weak:true)
        heading(numbering:none,[Figure captions])
        replay(image,legends:true)
      }
    }
  }
}
