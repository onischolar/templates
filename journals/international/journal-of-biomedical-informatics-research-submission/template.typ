#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"manuscript")
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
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
        [#a.name#if us.len()>0{super(us.join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote(numbering:"1",a.present_address)}#for x in present.filter(x=>x.len()==2 and x.first()==a.name and x.at(1)!=a.at("present_address",default:"")){footnote(numbering:"1",x.at(1))}]
      }).join(", ") + if has(m("group_name")) and not authors.any(a=>a.name==m("group_name")){[#if authors.len()>0{[, ]}#m("group_name")]}else{[]})
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name)}
      for a in authors{if has(a.at("email",default:"")){pair([Email],a.email)};if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}}
      
      for x in present.filter(x=>x.len()!=2 or not authors.any(a=>a.name==x.first())){pair([Present address],x.join(" | "))}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
  }
  let abstract()={
    let parts=(("abstract-background",[Objective]),("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for l in ([Objective],[Methods],[Results],[Conclusion]){
        let vals=parts.filter(p=>p.last()==l and has(s(p.first()))).map(p=>s(p.first()))
        if vals.len()>0{pair(l,vals.join([ ]))}
      }
    }
    pair([Trial registration],s("trial-registration"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let significance()={
    let rows=(("significance-problem",[Problem or Issue]),("significance-known",[What is Already Known]),("significance-adds",[What this Paper Adds]),("significance-benefit",[Who would benefit from the new knowledge in this paper]))
    if rows.any(p=>has(s(p.first()))){
      heading(numbering:none,level:if out=="significance"{1}else{2})[Statement of Significance]
      table(columns:(1fr,2fr),stroke:0.5pt,table.header([Heading],[Statement]),..rows.map(((k,l))=>(l,if has(s(k)){s(k)}else{[]})).flatten())
    }
  }
  let body-content()={
    let contents=s("body")
    let children=if has(contents){contents.at("children",default:(contents,))}else{()}
    let parts=(("introduction",[Introduction]),("related-work",[Related Work]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let used=()
    let active=none
    let sig=not (out in ("figures","tables","captions")) and ("significance-problem","significance-known","significance-adds","significance-benefit").any(k=>has(s(k)))
    let finish(k)=if k=="introduction" and sig{significance()}
    for el in children{
      if el.func()==heading and el.depth==1{
        finish(active)
        active=none
        let key=lower(number-text(el.body))
        if key=="related work"{key="related-work"}
        if key=="conclusion"{key="conclusions"}
        if key=="materials and methods"{key="methods"}
        if key in parts.map(x=>x.first()){
          active=key
          if key not in used{
            for (k,l) in parts {if k==key{break};if k not in used and not children.any(e=>e.func()==heading and lower(number-text(e.body))==lower(number-text(l))) and (has(s(k)) or (k=="introduction" and sig)){heading(l);s(k);parbreak();finish(k);used.push(k)}}
            used.push(key)
          }
          el
          if has(s(key)){s(key);parbreak()}
        }else{el}
      }else{el}
    }
    finish(active)
    for (k,l) in parts{if k not in used and (has(s(k)) or (k=="introduction" and sig)){heading(l);s(k);parbreak();finish(k)}}
    s("tables");s("figures")
  }
  let statements()={
    if has(priv("ethics")) or has(priv("consent")) or (named and ("ethics_approval_date","ethics_approval_number","ethics_exemption_reason").any(k=>has(m(k)))) {
      heading(numbering:none)[Ethics statement]
      priv("ethics");parbreak()
      if named{pair([Approval date],m("ethics_approval_date"));pair([Approval reference number],m("ethics_approval_number"));pair([Reason ethics approval is not required],m("ethics_exemption_reason"))}
      pair([Informed consent],priv("consent"))
    }
    if named{field([Author contributions],s("author-contributions"))}
    if has(priv("funding")){field([Funding],priv("funding"))}else if m("funding_status")=="none"{field([Funding],[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])}
    heading(numbering:none)[Declaration of competing interests]
    if has(priv("competing-interests")){priv("competing-interests");parbreak()}
    else if m("conflict_status")=="none"{[The authors declare they have no conflict of interest.];parbreak()}
    field([Data availability],priv("data-availability"))
    if named{field([Acknowledgements],s("acknowledgements"))}
    field([Declaration of generative AI and AI-assisted technologies in the writing process],priv("ai-declaration"))
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes,alt:f.body.at("alt",default:none)))<dii-art>])
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table{[is presented after the reference list.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<dii-art>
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
  show:oni-figures.with(layout:p=>if p.kind==table{
    counter("inline-table-instance").step()
    context{
      let i=counter("inline-table-instance").get().first()
      p.words
      table-with-notes(p.body,i,note:p.note,caption:p.captions)
      p.footnotes
    }
  }else{oni-figure-layout(p)})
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
        block[Alt text: #if p.alt==none or p.alt=="" or p.alt==p.title{[Not provided]}else{p.alt}]
        cap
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
  let references()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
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
  let supplement()={
    if has(s("supplement")) or has(s("supplementary-caption")){
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      set figure(numbering:"S1")
      field([Supplementary material],s("supplement"))
      field([Supplementary captions],s("supplementary-caption"))
    }
  }
  if out=="title"{title();abstract()}
  else if out=="graphical-abstract"{set figure(numbering:none,supplement:none);s("graphical-abstract")}
  else if out=="significance"{significance()}
  else if out=="conflict"{if named{title();field([Declaration of competing interests],priv("competing-interests"))}}

  else if out=="cover"{heading(numbering:none)[Cover letter];title();if named{s("cover-letter")}}
  else if out in ("figures","tables","captions"){
    capture({body-content();appendix()},source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{title();supplement();references()}
  else{
    title()
    abstract()
    if complete{body-content()}else{images-out(body-content())}
    statements()
    references()
    field([Additional figure legends],s("figure-legends"))
    if has(s("appendix")){pagebreak(weak:true);if complete{appendix()}else{images-out(appendix())}}
    if not complete{context if query(<dii-art>).any(x=>x.value.kind==image){heading(numbering:none)[Figure legends];replay(image,legends:true)}}
    if named{field([Group contributors],s("group-contributors"))}
    if has(s("supplement")) or has(s("supplementary-caption")){if complete{pagebreak(weak:true);supplement()}else{[Supplementary material is supplied separately.];parbreak()}}
    if complete{
      field([Graphical abstract],s("graphical-abstract"))
      if named{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}
