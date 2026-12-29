#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"complete")
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let addr=m("present_address").split(regex("\\s*;\\s*")).map(x=>x.split(regex("\\s*\\|\\s*"))).filter(x=>x.len()>1 and x.at(0)!="" and x.at(1)!="")
  let address(a)=addr.filter(x=>x.at(0)==a.name).map(x=>x.slice(1).join("|"))
  let unmatched=addr.filter(x=>not authors.any(a=>a.name==x.at(0)))
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  set table(align:left+top,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(gap:lead)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(weight:"bold",size:14pt,meta.title))}
    pair([Short title],m("short_title"))
    if named{
      if authors.len()>0{
        [*Authors:* #authors.map(a=>[#a.name#if has(a.at("degree",default:"")){[, #a.degree]}#if a.at("corresponding",default:false){super("*")}#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([; ])];parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      for a in authors{for v in address(a){pair([Additional affiliation],[#a.name — #v])}}
      for x in unmatched{pair([Additional affiliation],x.join(" — "))}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])}}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name)}
      pair([Postal address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
      field([Author contributions],s("author-contributions"))
      field([CRediT contributions],s("credit"))
    }
    pair([Word count],m("word_count"))
  }
  let abstracts()={
    heading(numbering:none)[Abstract]
    {show footnote:f=>[(#f.body)]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in (("abstract-background",[Background]),("abstract-methods",[Patients and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions])){pair(l,s(k))}
    }
    pair([Clinical trial registration],m("trial_registration"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let ai()=field([Use of artificial intelligence],priv("ai-declaration"),level:2)
  let ethics()=field([Ethics approval],priv("ethics"),level:2)
  let body-content()={
    let doc=s("body")
    let has-method=false
    let in-method=false
    let has-data=has(priv("ethics")) or has(priv("ai-declaration"))
    for n in if has(doc){doc.at("children",default:(doc,))}else{()}{
      if n.func()==heading and n.depth==1{
        if in-method{ethics();ai()}
        in-method=not has-method and lower(n.body.at("text",default:"")) in ("methods","materials and methods","patients and methods","methodology")
        has-method=has-method or in-method
      }
      n
    }
    if in-method{ethics();ai()}
    if not has-method and has-data{heading[Patients and Methods];ethics();ai()}
    field([Data availability],priv("data-availability"))
    s("tables")
    s("figures")
  }
  let agreement()={
    heading(numbering:none)[Author declaration notes]
    if named{
    field([Financial disclosures],s("competing-interests"))
    field([Funding],s("funding"))
    field([Disclaimer],s("disclaimer"))
    field([Previous presentation],s("previous-presentation"))
    if has(s("author-agreement")){s("author-agreement")}
    }
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jnccn-art>])
  }
  let destination(k)=if complete{[is included below.]}else{[is supplied separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<jnccn-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jnccn-source-note>])}
      content
    }else{
      show footnote:f=>context{[#metadata(f.location())<jnccn-inline-note> (#f.body)]}
      content
    }
  }
  show footnote.entry:e=>context if not query(<jnccn-inline-note>).any(m=>m.value==e.note.location()) and not query(<jnccn-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("figures","tables") or not query(<jnccn-source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=numbering("a",index)
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<jnccn-table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<jnccn-table-note>).filter(m=>m.value.table==i){block(width:100%,above:15.6pt,[#super(item.value.mark)#item.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<jnccn-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let supplementary()={
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    set math.equation(numbering:"S1")
    if has(s("appendix")){
      set heading(numbering:"1.1",supplement:[Appendix])
      show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("1",counter(heading).at(h.location()).first()). #h.body])
      let a=s("appendix")
      let items=a.at("children",default:(a,))
      if not items.any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
      a
    }
    if has(s("supplement")){field([Supplementary material],s("supplement"))}
  }
  if out=="title"{title()}
  else if out=="abstract"{if has(meta.title){text(weight:"bold",meta.title);parbreak()};abstracts()}
  else if out=="acknowledgements-file"{heading(numbering:none)[Acknowledgments];if named and has(s("acknowledgements")){s("acknowledgements")}}
  else if out=="agreement"{agreement()}
  else if out in ("figures","tables"){
    capture(body-content(),source-only:true)
    replay(if out=="figures"{image}else{table})
  }
  else if out=="supplement"{supplementary();references()}
  else{
    if complete{title();if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){pagebreak(weak:true);abstracts()};pagebreak(weak:true)}
    else{
      if has(meta.title){text(weight:"bold",size:14pt,meta.title);parbreak()}
      if named and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
    }
    capture(body-content())
    references()
    context if query(<jnccn-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(image,legends:not complete);s("figure-legends");parbreak()
    }
    if complete{
      context if query(<jnccn-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
      if named and has(s("acknowledgements")){pagebreak(weak:true);field([Acknowledgments],s("acknowledgements"))}
      if named and ("competing-interests","funding","disclaimer","previous-presentation","author-agreement").any(k=>has(s(k))){pagebreak(weak:true);agreement()}
      if has(s("appendix")) or has(s("supplement")){pagebreak(weak:true);supplementary()}
    }
  }
}
