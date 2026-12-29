#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[A description of this figure is required for readers who cannot see it.]}else{values.join("; ")}]))
  show:oni-figures.with(layout:p=>if p.kind!=image{oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"complete")
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=8pt
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,x:25mm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,lang:"en",region:"GB",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:("Cambria",)+latin-serif,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt)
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
    align(center,text(font:("Cambria",)+latin-serif,size:14pt,weight:"bold",style:"italic")[Research Article])
    if has(meta.title){block(width:100%,sticky:true,align(center,text(font:("Cambria",)+latin-serif,size:14pt,weight:"bold",style:"italic",hyphenate:false,meta.title)))}
    if named{
      block(width:100%,above:8pt,align(center,authors.map(a=>{
        let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        [#a.name#if us.len()>0{super(us.join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}]
      }).join(", ")))
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      for x in present{pair([Present address],x.join(" | "))}
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      if equal.len()>1{footnote(numbering:n=>"†",[ #equal.map(a=>a.name).join(" and ") contributed equally.])}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
    pair([Short title],m("running_head"))
  }
  let abstract()={
    let rows=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in rows{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([Lay summary],s("lay-summary"))
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let l=lower(h.body.at("text",default:""))
      if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let alias=(background:"introduction",introduction:"introduction",methods:"methods","materials and methods":"methods","patients and methods":"methods",results:"results",discussion:"discussion",conclusion:"conclusions",conclusions:"conclusions")
      let k=alias.at(l,default:none)
      if k==none{()}else{(k,)}
    }
    let body=s("body")
    let groups=()
    let group=(head:none,items:())
    for n in if has(body){body.at("children",default:(body,))}else{()}{
      if n.func()==heading and n.depth==1{
        if group.head!=none or group.items.len()>0{groups.push(group)}
        group=(head:n,items:())
      }else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    let filled(k)=has(s(k)) or (k=="methods" and has(m("trial_registration")))
    let method-note()=pair([Trial registration],m("trial_registration"))
    let print-slot(k,l)={
      heading(numbering:none,l)
      if k=="methods"{method-note()}
      if has(s(k)){s(k);parbreak()}
    }
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
      }
      if g.head!=none{g.head}
      if "methods" in matched and "methods" not in emitted{method-note()}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      g.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
  }
  let body-content()={sections();s("tables");s("figures")}
  let statements()={
    heading(numbering:none)[Statements]
    if named{field([Acknowledgements],s("acknowledgements"),level:2)}
    heading(numbering:none,level:2)[Statement of Ethics]
    if has(priv("ethics")){priv("ethics");parbreak()}
    if has(priv("consent")){priv("consent");parbreak()}
    heading(numbering:none,level:2)[Conflict of Interest Statement]
    if has(priv("competing-interests")){priv("competing-interests");parbreak()}
    else if m("conflict_status")=="none"{[The authors declare no conflict of interest.];parbreak()}
    heading(numbering:none,level:2)[Funding Sources]
    if has(priv("funding")){priv("funding");parbreak()}
    else if m("funding_status")=="none"{[None declared.];parbreak()}
    if named{heading(numbering:none,level:2)[Author Contributions];if has(s("author-contributions")){s("author-contributions");parbreak()}}
    heading(numbering:none,level:2)[Data Availability Statement]
    if has(priv("data-availability")){priv("data-availability");parbreak()}
    field([AI disclosure],priv("ai-declaration"),level:2)
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<dii-art>])
  }
  let capture(content,source-only:false)={
    let sel=if source-only{figure.where(kind:image).or(figure.where(kind:table))}else{figure.where(kind:table)}
    show sel:f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n is presented after the reference list.])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] is presented after the reference list.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dii-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<dii-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("tables","figures","captions") or not query(<dii-source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context{
      {show footnote:f=>{
        counter("local-table-note").step()
        context{
          let n=counter("local-table-note").get().first()
          [#super(numbering("a",n))#metadata((table:i,mark:numbering("a",n),loc:f.location(),body:f.body))<dii-table-note>]
        }
      };body}
      if note!=none{block(above:lead,note)}
      context for item in query(<dii-table-note>).filter(m=>m.value.table==i){block(width:100%,above:lead,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    for (i,p) in query(<dii-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:lead,below:lead,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(above:lead,below:lead,sticky:p.note!=none,p.translated)}
        alt-line(meaningful-alt(p.body,p.title))
        if p.note!=none{block(above:lead,below:lead,p.note)}
        p.footnotes
      }
    }
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let supplement()={
    if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      heading(numbering:none)[Supporting Information]
      appendix()
      s("supplement")
      field([Supporting Information captions],s("supplementary-caption"))
    }
  }
  let graph()={
    set figure(numbering:none)
    show figure:f=>f.body
    s("graphical-abstract")
  }
  if out=="title"{title()}
  else if out=="graphical"{set page(width:12.7cm,height:5.08cm,margin:0pt,numbering:none);align(center+horizon,graph())}
  else if out=="cover"{heading(numbering:none)[Cover letter];title();if named{s("cover-letter")}}
  else if out in ("figures","tables","captions"){
    capture(body-content(),source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{title();supplement();references()}
  else{
    title()
    abstract()
    capture(body-content())
    statements()
    references()
    context if query(<dii-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    if has(s("figure-legends")){field([Additional figure legends],s("figure-legends"))}
    if complete{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];graph()}
      if named{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){[Supplementary material is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    }
  }
}
