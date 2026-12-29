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
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,x:25mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:latin-serif,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},align:left+top,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt)
  set footnote.entry(separator:none) if out in ("figures","supplement-figures")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let present=m("present_address").split(";").map(str.trim).filter(has).map(x=>x.split("|").map(str.trim))
  let title()={
    if has(meta.title){block(width:100%,sticky:true,align(center,text(font:latin-serif,size:14pt,weight:"bold",hyphenate:false,meta.title)))}
    if named{
      block(width:100%,above:8pt,align(center,authors.map(a=>{
        let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        [#a.name#if us.len()>0{super(us.join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}]
      }).join(", ")))
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""));pair([ORCID],a.at("orcid",default:""))}
      for x in present{pair([Present address],x.join(" | "))}
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      if equal.len()>1{footnote(numbering:n=>"†",[ #equal.map(a=>a.name).join(" and ") contributed equally.])}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
  }
  let abstract()={
    let rows=(("abstract-introduction",[Background and study aims]),("abstract-methods",[Patients and methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in rows{pair(l,s(k))}
      pair([Trial registration],m("trial_registration"))
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Patients and methods]),("results",[Results]),("discussion",[Discussion]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let l=lower(h.body.at("text",default:""))
      if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let alias=(background:"introduction",introduction:"introduction",methods:"methods","materials and methods":"methods","patients and methods":"methods","patients/materials and methods":"methods","patients/material and methods":"methods",results:"results",discussion:"discussion",conclusion:"discussion",conclusions:"discussion")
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
    let filled(k)=has(s(k))
    let print-slot(k,l)={
      heading(numbering:none,l)
      if has(s(k)){s(k);parbreak()}
    }
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      g.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
  }
  let body-content()={sections();s("tables");s("figures")}
  let statements()={
    if named{field([Acknowledgments],s("acknowledgements"));field([Author Contributions],s("author-contributions"))}
    field([Ethics],priv("ethics"));field([Patient consent],priv("consent"))
    heading(numbering:none)[Conflict of Interest]
    if has(priv("competing-interests")){priv("competing-interests");parbreak()}
    else if m("conflict_status")=="none"{[None declared.];parbreak()}
    field([Funding],priv("funding"))
    if not has(priv("funding")) and m("funding_status")=="none"{field([Funding],[None declared.])}
    heading(numbering:none)[Declaration of Generative AI Use]
    if has(priv("ai-declaration")){priv("ai-declaration");parbreak()}
    else if m("ai_status")=="none"{[The authors declare that no Generative AI was used in the preparation of this manuscript.];parbreak()}
    heading(numbering:none)[Data Availability Statement]
    if has(priv("data-availability")){priv("data-availability");parbreak()}
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<dii-art>])
  }
  let capture(content,source-only:false,defer-images:false,art-only:false)={
    let sel=figure.where(kind:image).or(figure.where(kind:table))
    show sel:f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{
        if f.kind==image and not defer-images {
          let p=oni-parts(f)
          if p==none{f}else{block(width:100%,align(center,{p.body;block(above:6pt,[#f.supplement #n])}))}
        }
        else {block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==image{[is supplied separately.]}else{[is presented after the figure legends.]}])}
      }
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] is presented after the figure legends.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dii-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<dii-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("figures","supplement-figures") or not query(<dii-source-note>).any(m=>m.value==e.note.location())){e}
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
        if p.note!=none{block(above:lead,below:lead,p.note)}
        p.footnotes
      }
    }
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let supplement-content()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    appendix()
    s("supplement")
    field([Supporting Information captions],s("supplementary-caption"))
  }
  let supplement(source-only:false,separate:false)={
    if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){
      if not source-only{heading(numbering:none)[Supplementary material]}
      if separate or source-only{
        show figure.where(kind:image):f=>context{
          let p=oni-parts(f)
          if p==none{if not source-only{f}}else{
            let n=numbering(f.numbering,..f.counter.at(f.location()))
            pdf.artifact([#metadata((body:p.body,n:n,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<supp-art>])
            if not source-only{[Figure #n. #p.title];parbreak();if p.note!=none{p.note};if p.translated!=none{p.translated};p.footnotes}
          }
        }
        if source-only{
          show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,figure.where(kind:table),table):none
          show footnote:f=>context{pdf.artifact([#metadata(f.location())<dii-source-note>])}
          pdf.artifact(supplement-content())
        }else{supplement-content()}
      }else{supplement-content()}
    }
  }
  if out=="cover"{heading(numbering:none)[Cover letter];title();if named{s("cover-letter")}}
  else if out=="figures"{
    capture(body-content(),source-only:true)
    replay(image)
  }else if out=="supplement-figures"{
    supplement(source-only:true,separate:true)
    context for (i,p) in query(<supp-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,p.body)
      [*Figure #p.n.* #p.title]
      p.note;p.translated;p.footnotes
    }
  }
  else if out=="supplement"{title();supplement(separate:true);references()}
  else{
    title()
    abstract()
    capture(body-content(),defer-images:out=="revision")
    statements()
    references()
    context if query(<dii-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none)[Figure legends]
      replay(image,legends:true)
      s("figure-legends")
    }
    context if query(<dii-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    if complete{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
      if named{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
