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
  let revise=out=="revision"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=8.7pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if out in ("figures","tables","captions")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let present=m("present_address").split(";").map(str.trim).filter(has).map(x=>x.split("|").map(str.trim))
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",hyphenate:false,meta.title))}
    if named{
      block(width:100%,above:8pt,authors.map(a=>{
        let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        [#a.name#if us.len()>0{super(us.join(","))}#if a.at("corresponding",default:false){super("*")}#for x in present.filter(x=>x.len()==2 and x.first()==a.name){footnote(numbering:"1",x.at(1))}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name)}
      for a in authors{if has(a.at("email",default:"")){pair([Email],a.email)};if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}}
      
      for x in present.filter(x=>x.len()!=2 or not authors.any(a=>a.name==x.first())){pair([Present address],x.join(" | "))}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
  }
  let abstract()={
    if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){heading(numbering:none)[Abstract];s("abstract");parbreak();for (label,k) in (("Background","background"),("Methods","methods"),("Results","results"),("Conclusions","conclusions")){pair(label,s("abstract-"+k))}}
    pair([Trial registration],s("trial-registration"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-content()={s("body");s("tables");s("figures")}
  let supplement()={
    if has(s("supplement")) or has(s("supplementary-caption")){
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      set figure(numbering:"S1")
      field([Supplementary material],s("supplement"))
      field([Supplementary captions],s("supplementary-caption"))
    }
  }
  let statements()={
    field([Ethics approval],priv("ethics"));field([Informed consent],priv("consent"))
    if has(s("supplement")) or has(s("supplementary-caption")){heading(numbering:none)[Supplementary materials];if complete{supplement()}else{[Supplementary material is supplied separately.]};parbreak()}
    if named{field([Author contributions],s("author-contributions"))}
    if has(priv("competing-interests")) or m("conflict_status")=="none"{field([Conflict of interests],if has(priv("competing-interests")){priv("competing-interests")}else{[The authors declare no conflict of interest.]})}
    if (named and has(s("acknowledgements"))) or has(priv("funding")) or has(priv("ai-declaration")) or m("funding_status")=="none"{
      heading(numbering:none)[Acknowledgements]
      if named{s("acknowledgements");parbreak()}
      if has(priv("funding")){pair([Funding],priv("funding"))}else if m("funding_status")=="none"{[This research received no external funding.];parbreak()}
      pair([AI disclosure],priv("ai-declaration"))
    }
    field([Data availability],priv("data-availability"))
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<dii-art>])
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table{[is presented after the reference list.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] supplied separately.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dii-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<inline-body-note>).any(m=>m.value==e.note.location()) and not query(<dii-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("tables","figures","captions") or not query(<dii-source-note>).any(m=>m.value==e.note.location())){e}
  let mark(n)=numbering("a",n)
  let table-with-notes(body,i,note:none,caption:none)={
    if caption!=none{block(above:6pt,sticky:true,caption)}
    counter("local-table-note").update(0)
    context{
      {show footnote:f=>{
        counter("local-table-note").step()
        context{
          let n=counter("local-table-note").get().first()
          [#super(mark(n))#metadata((table:i,mark:mark(n),loc:f.location(),body:f.body))<dii-table-note>]
        }
      };body}
      if note!=none{block(above:lead,note)}
      context for item in query(<dii-table-note>).filter(m=>m.value.table==i){block(width:100%,above:lead,[#super(item.value.mark) #item.value.body])}
    }
  }
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[A description of this figure is required for readers who cannot see it.]}else{values.join("; ")}]))
  show:oni-figures.with(layout:p=>if p.kind==table{
    counter("inline-table-instance").step()
    context{
      let i=counter("inline-table-instance").get().first()
      p.words
      table-with-notes(p.body,i,note:p.note,caption:p.captions)
      p.footnotes
    }
  }else if p.kind==image{oni-figure-layout((..p,note:none,footnotes:none));alt-line(meaningful-alt(p.body,p.title));if p.note!=none{block(above:4pt,p.note)};p.footnotes}else{oni-figure-layout(p)})
  let replay(kind,legends:false)=context{
    for (i,p) in query(<dii-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:lead,below:lead,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n* #p.title])}else{p.title}
      if kind==table{
        table-with-notes(p.body,i,note:p.note,caption:cap)
        if p.translated!=none{block(above:6pt,p.translated)}
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        cap
        alt-line(meaningful-alt(p.body,p.title))
        if p.translated!=none{block(above:lead,below:lead,sticky:p.note!=none,p.translated)}
        if p.note!=none{block(above:lead,below:lead,p.note)}
        p.footnotes
      }
    }
  }
  let images-out(content)={
    show figure.where(kind:image):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      block(width:100%,above:6pt,below:6pt,[#f.supplement #n supplied separately.])
    }
    content
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let a=s("appendix")
    let items=a.at("children",default:(a,))
    let cuts=items.enumerate().filter(((i,x))=>x.func()==heading and x.depth==1).map(((i,x))=>i)
    let starts=if cuts.len()==0{(0,)}else{cuts}
    if cuts.len()>0 and cuts.first()>0{items.slice(0,cuts.first()).join()}
    for (i,from) in starts.enumerate(){
      let to=starts.at(i+1,default:items.len())
      let letter=numbering("A",i+1)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:n=>letter+"."+str(n))
      set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
      if items.at(from).func()!=heading or items.at(from).depth!=1{heading[Additional material]}
      items.slice(from,to).join()
    }
  }
  let graph()={
    set figure(numbering:none)
    show figure:f=>context{let p=oni-parts(f);if p==none{f.body}else{p.body;if has(p.title){block(above:4pt,p.title)};p.note;p.translated;p.footnotes}}
    s("graphical-abstract")
  }
  if out=="title"{title()}
  else if out=="graphical"{set page(width:18cm,height:auto,margin:0pt,numbering:none);align(center+horizon,graph())}
  else if out=="teaser"{field([Teaser text],s("teaser-text"))}
  else if out=="cover"{heading(numbering:none)[Cover letter];title();if named{s("cover-letter");pair([AI disclosure],s("ai-declaration"))}}
  else if out in ("figures","tables","captions"){
    capture({body-content();appendix()},source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{title();supplement();references()}
  else{
    title()
    abstract()
    if revise{images-out(body-content())}else{body-content()}
    statements()
    references()
    field([Additional figure legends],s("figure-legends"))
    if has(s("appendix")){pagebreak(weak:true);if revise{images-out(appendix())}else{appendix()}}
    if revise{context if query(<dii-art>).any(x=>x.value.kind==image){heading(numbering:none)[Figure legends];replay(image,legends:true)}}
    if complete{
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];graph()}
      field([Teaser text],s("teaser-text"))
      if named{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("teaser-text")){[Teaser text is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}
