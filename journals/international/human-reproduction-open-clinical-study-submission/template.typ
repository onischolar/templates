#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[A description of this figure is required for readers who cannot see it.]}else{values.join("; ")}]))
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
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,x:25mm),numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if m("line_numbers",default:true) and out in ("complete","manuscript")
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(font:latin-serif,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},align:left+top,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt)
  set footnote.entry(separator:none) if out in ("figures","tables")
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
      let printed=m("printed_author_names").split(";").map(str.trim)
      block(width:100%,above:8pt,align(center,authors.enumerate().map(((i,a))=>{
        let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        [#if printed.at(i,default:"")!=""{printed.at(i)}else{a.name}#if us.len()>0{super(us.join(","))}#if a.at("corresponding",default:false) or a.at("equal_contribution",default:false){super("*")}]
      }).join(", ")))
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""));pair([ORCID],a.at("orcid",default:""))}
      for x in present{pair([Present address],x.join(" | "))}
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      if equal.len()>1{footnote(numbering:n=>"*",[These authors contributed equally to this work.])}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
    pair([Running title],m("running_head"))
  }
  let abstract()={
    let rows=(("abstract-study-question",[Study question]),("abstract-summary-answer",[Summary answer]),("abstract-what-is-known-already",[What is known already]),("abstract-study-design-size-duration",[Study design, size, duration]),("abstract-participants-materials-setting-methods",[Participants/materials, setting, methods]),("abstract-main-results-and-the-role-of-chance",[Main results and the role of chance]),("abstract-limitations-reasons-for-caution",[Limitations, reasons for caution]),("abstract-wider-implications-of-the-findings",[Wider implications of the findings]),("abstract-funding",[FUNDING]),("abstract-disclosures",[DISCLOSURES]),("abstract-trial-registration-number",[Trial registration number]))
    let content(k)=if k in ("abstract-funding","abstract-disclosures"){priv(k)}else{s(k)}
    if has(s("abstract")) or rows.any(x=>has(content(x.first()))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in rows{[*#l:* #content(k)];parbreak()}
    }
    if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.join("; "))}
    field([What this means for patients],s("lay-summary"))
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Materials and methods]),("results",[Results]),("discussion",[Discussion]))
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
    let ethics-content()={if has(s("ethical-approval")){s("ethical-approval");parbreak()};if has(priv("ethics")){priv("ethics");parbreak()};if has(priv("consent")){pair([Patient consent],priv("consent"))}}
    let has-ethics=has(s("ethical-approval")) or has(priv("ethics")) or has(priv("consent"))
    let filled(k)=has(s(k)) or (k=="methods" and (has(s("statistical-analyses")) or has-ethics))
    let methods-extra(items)={
      let sub=(("statistical-analyses",[Statistical analyses]),("ethical-approval",[Ethical approval]))
      let done=()
      for it in items{
        it
        if it.func()==heading and it.depth==2{
          let x=lower(it.body.at("text",default:""))
          let k=if x in ("statistical analysis","statistical analyses"){"statistical-analyses"}else if x in ("ethical approval","ethics approval"){"ethical-approval"}else{none}
          if k!=none and k not in done{if k=="ethical-approval"{ethics-content()}else if has(s(k)){s(k);parbreak()};done.push(k)}
        }
      }
      for (k,l) in sub{if k not in done and (if k=="ethical-approval"{has-ethics}else{has(s(k))}){heading(numbering:none,level:2,l);if k=="ethical-approval"{ethics-content()}else{s(k)};parbreak()}}
    }
    let print-slot(k,l)={
      heading(numbering:none,l)
      if has(s(k)){s(k);parbreak()}
      if k=="methods"{methods-extra(())}
    }
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      if "methods" in matched{methods-extra(g.items)}else{g.items.join()}
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
  }
  let body-content()={sections();s("tables");s("figures")}
  let statements()={
    if named{heading(numbering:none)[Authors' roles];if has(s("author-contributions")){s("author-contributions");parbreak()}}
    if named{field([Acknowledgements],s("acknowledgements"))}
    heading(numbering:none)[Funding]
    if has(priv("funding")){priv("funding");parbreak()}else if m("funding_status")=="none"{[None declared.];parbreak()}
    heading(numbering:none)[Disclosures]
    if has(priv("competing-interests")){priv("competing-interests");parbreak()}else if m("conflict_status")=="none"{[None declared.];parbreak()}
    heading(numbering:none)[Data availability]
    if has(priv("data-availability")){priv("data-availability");parbreak()}
    field([AI disclosure],priv("ai-declaration"))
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
      if not source-only{
        block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if complete{[is presented after the reference list.]}else{[is supplied separately.]}])
      }
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #if complete{[is presented after the reference list.]}else{[is supplied separately.]}])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dii-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<dii-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("figures","tables") or not query(<dii-source-note>).any(m=>m.value==e.note.location())){e}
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
    set par.line(numbering:none) if not legends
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
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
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
      heading(numbering:none)[Supplementary Data]
      appendix()
      s("supplement")
      field([Supporting Information captions],s("supplementary-caption"))
    }
  }
  if out=="cover"{heading(numbering:none)[Cover letter];title();if named{s("cover-letter")}}
  else if out in ("figures","tables"){
    capture(body-content(),source-only:true)
    replay(if out=="tables"{table}else{image})
  }
  else if out=="supplement"{title();supplement();references()}
  else{
    title()
    if meta.title!="" or authors.len()>0{if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}}
    abstract()
    if has(s("abstract")) or has(s("lay-summary")){pagebreak(weak:true)}
    capture(body-content())
    statements()
    references()
    if out=="manuscript"{
      context if query(<dii-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
        pagebreak(weak:true)
        heading(numbering:none)[Figure legends]
        replay(image,legends:true)
        s("figure-legends")
      }
      field([Video legends],s("video-legends"))
    }else{
      context if query(<dii-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<dii-art>).any(x=>x.value.kind==image){pagebreak(weak:true);replay(image)}
      field([Additional figure legends],s("figure-legends"))
      field([Video legends],s("video-legends"))
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
      if named{field([Cover letter],s("cover-letter"))}
    }
    if out=="manuscript" and (has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption"))){[Supplementary data are supplied separately.];parbreak()}
  }
}
