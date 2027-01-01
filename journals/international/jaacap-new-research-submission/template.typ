#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let open-journal=m("target_journal",default:"jaacap")=="jaacap-open"
  let selected=m("output",default:"auto")
  let out=if selected=="auto"{if open-journal{"manuscript"}else{"complete"}}else{selected}
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"us-letter",margin:1in,numbering:if out=="title"{none}else if complete{(..ns)=>if ns.pos().first()==1{[]}else{str(ns.pos().first())}}else{"1"},number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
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
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    pair([Running title],m("running_head"))
    if named{
      let degrees=m("author_degrees").split(";").map(str.trim)
      for (i,a) in authors.enumerate(){
        [#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}];parbreak()
        let us=units(a)
        if us.len()>0{us.join("; ");parbreak()}
      }
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"));pair([Fax],m("correspondence_fax"))
      if has(s("contact-details")){s("contact-details");parbreak()}
      field([Acknowledgments],s("acknowledgements"))
      let fund=if has(s("funding")){s("funding")}else if m("funding_status")=="none"{[No funding was received.]}
      field([Funding and sponsor role],fund)
      let c=if has(s("competing-interests")){s("competing-interests")}else if m("conflict_status")=="none"{[The authors report no biomedical financial interests or potential conflicts of interest.]}
      field([Disclosures],c)
      field([Presentation information],s("prior-presentation"))
      if open-journal{
        pair([Total manuscript word count],m("word_count"))
        pair([Region of origin],m("region_of_origin"))
        field([Statistical experts],s("statistical-experts"))
        field([Author contributions],s("author-contributions"))
      }
    }
    if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.join("; "))}
  }
  let abstract()={
    let rows=(("abstract-objective",[Objective]),("abstract-method",[Method]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,l) in rows{pair(l,s(k))}
      if open-journal{pair([Trial registration],priv("trial-registration"))}
    }
    if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.join("; "))}
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
  }
  let body-content()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let start=nodes.position(e=>e.func()==heading and e.depth==1 and (e.body in ([Methods],[Materials and Methods],[Materials and methods]) or (open-journal and e.body==[Method])))
    if open-journal and start!=none{
      let next=nodes.slice(start+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{start+1+next}
      for (i,e) in nodes.enumerate(){
        e
        if i==start{method-extra()}
        if i==stop - 1{field([Use of AI in research],priv("ai-research"),level:2)}
      }
    }else if start!=none{for (i,e) in nodes.enumerate(){e;if i==start{method-extra()}}}
    else{s("body");method-extra();if open-journal{field([Use of AI in research],priv("ai-research"),level:2)}}
    s("tables");s("figures")
  }
  let statements()={
    if not named{
      field([Funding],s("funding-blind"))
      field([Disclosures],s("competing-interests-blind"))
    }
    if not open-journal or has(priv("data-availability")){heading(numbering:none)[Data sharing statement]}
    if has(priv("data-availability")){priv("data-availability");parbreak()}
    field([Declaration of generative AI and AI-assisted technologies in the writing process],priv("ai-declaration"))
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
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table{[appears after the references.]}else{[artwork supplied separately.]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] appears after the references.])}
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
      let cap=if p.n!=none{block(width:100%,above:lead,below:lead,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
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
  let supplements()={
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Supplement #ns.pos().first().]}else{numbering("1.1",..ns.pos())},supplement:[Supplement])
    set figure(numbering:"S1")
    let a=s("appendix")
    if has(a){
      if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading[Additional material]}
      a
    }
    if has(s("supplement")){heading[Supplementary material];s("supplement")}
  }
  let graph()={
    set figure(numbering:none)
    show figure:f=>f.body
    s("graphical-abstract")
  }
  if out=="title"{title()}
  else if out=="graphical"{set page(width:13cm,height:5.2cm,margin:0pt,numbering:none);align(center+horizon,graph())}
  else if out=="cover"{heading(numbering:none)[Cover letter];if named{s("cover-letter")}}
  else if out=="plain-summary"{field([Plain language summary],s("plain-language-summary"))}
  else if out=="response"{heading(numbering:none)[Response to reviewers];s("reviewer-response")}
  else if out in ("figures","tables","captions"){
    capture(body-content(),source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{supplements();references()}
  else{
    if complete{title();pagebreak(weak:true)}else{
      counter(page).update(2)
      if has(meta.title){strong(meta.title);parbreak()}
      if named and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
    }
    abstract()
    capture(body-content())
    statements()
    references()
    context if query(<dii-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<dii-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(image,legends:not complete)
      if has(s("figure-legends")){block(above:lead,below:lead,s("figure-legends"))}
    }
    if complete{
      if has(s("appendix")) or has(s("supplement")){pagebreak(weak:true);supplements()}
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];graph()}
      if named{field([Cover letter],s("cover-letter"))}
      field([Response to reviewers],s("reviewer-response"))
      if open-journal{field([Plain language summary],s("plain-language-summary"))}
    }else{
      if has(s("appendix")) or has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if open-journal and has(s("plain-language-summary")){[Plain language summary is supplied separately.];parbreak()}
    }
  }
}
