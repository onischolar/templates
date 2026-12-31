#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:1.5cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let primary="en"
  let es=false
  let tr(en,sp,ct:none)=en
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:primary,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1):upper
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set block(above:12pt)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla],ct:[Taula]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],ct:[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(center,text(size:10pt,[#c.supplement#if n!=none{[ #n. ]}#c.body])))
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=block(width:100%,below:3pt,sticky:true,align(left,text(size:12pt,weight:"bold",meta.title)))
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set text(size:12pt)
    set par(first-line-indent:0pt)
    for (i,a) in authors.enumerate(){
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:u.at("name_en",default:""))).filter(has)
      let vals=(units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("fax",default:""),a.at("note",default:"")).filter(has)
      let orcid=a.at("orcid",default:"")
      block([#vals.join("; ")#if has(orcid){[; ORCID: #link(if orcid.starts-with("https://"){orcid}else{"https://orcid.org/"+orcid},orcid)]}#if has(a.at("present_address",default:"")){[; #tr("Present address","Dirección actual"): #a.present_address]}])
    }
    let corr=authors.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.position(a=>has(a.at("email",default:"")))}
    if authors.len()>1 and corr!=none{block([Corresponding author: #authors.at(corr).name])}
    parbreak()
    sect(tr("Contact details","Datos de contacto"),"contact-details")
    sect(tr("Author note","Nota de autoría"),"author-note");
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,hide-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=graphic-alt(f.body).filter(has)
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<chdj-art>])
      if hide-only{block(above:12pt,below:12pt,align(center,[Insert #f.supplement#if n!=none{[ #n]} here.]))}
    }
    show figure.where(kind:table):set figure(alt:"Table")
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<chdj-art>])
    show selector(text).or(heading,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):if hide-only{x=>x}else{none}
    set heading(outlined:hide-only,bookmarked:hide-only)
    set math.equation(alt:"Equation")
    show math.equation:e=>if hide-only{e}else{pdf.artifact([])}
    show image:if hide-only{x=>x}else{none}
    show footnote:f=>if hide-only{f}else{context{pdf.artifact([#metadata(f.location())<chdj-source-note>])}}
    body
  }
  show footnote.entry:e=>context if not query(<chdj-source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(kind)=context{
    for (i,x) in query(<chdj-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table{
        if x.n!=none or has(x.title){block(width:100%,sticky:true,inset:(bottom:6pt),strong([#tr("Table","Tabla",ct:"Taula") #if x.n!=none{[ #x.n. ]}#x.title]))}
        x.body
      }else{
        figure(x.body,kind:image,numbering:none,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  show: if mode in ("figures","tables"){x=>x}else{oni-figures.with(layout:p=>{
    let captions={p.words;p.captions}
    let caption-gap=if p.caption!=none or p.translated!=none{v(6pt,weak:false)}else{[]}
    if p.above{captions;caption-gap;p.body}else{p.body;caption-gap;captions}
    if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })}
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let front()={
    if available("abstract"){block(width:100%,[ *ABSTRACT:* #s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*KEYWORDS:* #meta.keywords_list.join("; ")])}
    if has(g("title_es")){block(width:100%,above:12pt,sticky:true,strong(g("title_es")))}
    if available("abstract-es"){block(width:100%,[*RESUMEN:* #s("abstract-es")])}
    if has(g("keywords_es")){block(width:100%,above:6pt,[*PALABRAS CLAVE:* #g("keywords_es")])}
  }
  let decls()={
    if named{
      sect([Acknowledgments],"acknowledgements")
      if available("conflicts"){sect([Conflict of Interest Declaration],"conflicts")}
      else if g("no_conflicts",d:false){heading(numbering:none,[Conflict of Interest Declaration]);[The authors declare no relevant financial, professional or personal conflicts of interest.]}
      sect([Funding Sources],"funding")
    }
    sect([Data Availability],if named{"data-availability"}else{"data-availability-blind"})
    sect([AI declaration],if named{"ai-declaration"}else{"ai-declaration-blind"})
    if named{sect([Author Contribution Declaration],"author-contributions")}
  }
  let refs()={
    if available("bibliography") or available("bib_manual"){
      heading(numbering:none,[Bibliography])
      if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
    }
    sect([Other References (Recommended Bibliography)],"recommended-bibliography")
    sect([Archive Sources],"archive-sources")
    sect([Unindexed References],"unindexed-references")
  }
  let body()={
    s("body");s("figures");s("tables")
    if available("appendix"){{
      set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
      counter(heading).update(0);s("appendix")
    }}
  }
  let captions()=context{
    let items=query(<chdj-art>).map(m=>m.value).filter(x=>x.kind==image)
    if items.len()>0 or available("figure-legends"){
      page(numbering:none, {
        heading(numbering:none,[Image Captions])
        for x in items{
          if has(x.title){block(width:100%,[Figure#if x.n!=none{[ #x.n]}. #x.title])}
        }
        s("figure-legends")
      })
    }
  }
  if mode=="title"{title();ident()}
  else if mode in ("figures","tables"){
    title();capture(body())
    if mode=="figures"{captions();context if query(<chdj-art>).any(m=>m.value.kind==image){pagebreak(weak:true);artwork(image)}}
    else{artwork(table);sect([Table notes],"table-legends")}
  }else if mode=="supplement"{title();sect([Supplementary Material], "supplement");refs()}
  else{
    title();ident()
    let front-present=available("abstract") or available("abstract-es") or has(g("title_es")) or meta.keywords_list.len()>0 or has(g("keywords_es"))
    if front-present{pagebreak(weak:true);title();front()}
    if available("body") or available("figures") or available("tables") or available("appendix"){pagebreak(weak:true);capture(body(),hide-only:true)}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if available("supplement"){
      if mode=="complete"{sect([Supplementary Material],"supplement")}
      else{block([Supplementary material is supplied as a separate file.])}
    }
    decls();sect([Notes],"notes");refs()
    captions()
    if not named or mode=="complete"{context if query(<chdj-art>).any(m=>m.value.kind==image){pagebreak(weak:true);artwork(image)}}
    context if query(<chdj-art>).any(m=>m.value.kind==table){pagebreak(weak:true);artwork(table)};sect([Table notes],"table-legends")
  }
}
