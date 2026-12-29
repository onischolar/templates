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
  let addr=m("present_address").split(regex("\s*;\s*")).map(x=>x.split(regex("\s*\|\s*"))).filter(x=>x.len()>1 and x.at(0)!="" and x.at(1)!="")
  let matched=addr.filter(x=>authors.any(a=>a.name==x.at(0)))
  let unmatched=addr.filter(x=>not authors.any(a=>a.name==x.at(0)))
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:5pt,y:3pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if out in ("figures","tables","captions","title")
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
    if has(meta.title){block(width:100%,sticky:true,text(size:12pt,weight:"bold",meta.title))}
    pair([Running title],m("running_title"))
    if named{
      if authors.len()>0{
        let author(a)={
          let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
          let ns=matched.enumerate().filter(((j,x))=>x.at(0)==a.name).map(((j,x))=>str(j+1))
          [#a.name#if has(a.at("degree",default:"")){[, #a.degree]}#if us.len()>0{super(us.join(",")+if ns.len()>0{","}else{""})}#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]
        }
        authors.map(author).join([, ]);parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for (j,x) in matched.enumerate(){[#super(str(j+1)) Present address: #x.slice(1).join("|")];parbreak()}
      for x in unmatched{pair([Present address],x.join(" — "))}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      
      if has(s("contact-details")){s("contact-details");parbreak()}
      if has(s("author-details")){s("author-details");parbreak()}
    }
  }
  let first-file()={
    title()
    pair([Article type],[Original article])
    pair([Total pages],m("page_count"))
    pair([Photographs],m("figure_count"))
    pair([Abstract word count],m("abstract_word_count"))
    pair([Text word count],m("word_count"))
    pair([Introduction and Discussion word count],m("intro_discussion_words"))
    pair([Trial registration],m("trial_registration"))
    if named{
      let fund=if has(s("funding")){s("funding")}else if m("funding_status")=="none"{[No funding was received.]}
      let conflict=if has(s("competing-interests")){s("competing-interests")}else if m("conflict_status")=="none"{[No conflicts of interest declared.]}
      field([Sources of support],fund)
      field([Acknowledgements],s("acknowledgements"))
      field([Meeting presentation],s("meeting-presentation"))
      field([Related submissions or reports],s("related-submissions"))
      field([Conflicts of interest],conflict)
      field([Author contributions],s("author-contributions"))
      field([Authorship and approval statement],s("authorship-statement"))
      field([Informed consent],s("patient-consent"))
      field([Covering letter],s("cover-letter"))
    }
  }
  let article-front()={
    if has(meta.title){block(width:100%,sticky:true,text(size:12pt,weight:"bold",meta.title))}
    if named and not complete and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
  }
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(x=>has(s(x.at(0)))) or meta.keywords_list.len()>0{
      heading(numbering:none)[Abstract]
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,label) in parts{if has(s(k)){[*#label:* #s(k)]}}
      parbreak()
      if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
      pagebreak(weak:true)
    }
  }
  let body-content()={
    s("body")
    s("tables")
    s("figures")
  }
  let statements()={
    if not named{
      field([Sources of support],s("funding-blind"))
      field([Conflicts of interest],s("competing-interests-blind"))
    }
    field([Data statement],priv("data-availability"))
    field([Artificial Intelligence (AI) Statement],priv("ai-declaration"))
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<jtim-art>])
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==image and not complete{[artwork supplied separately.]}else{[appears after the references.]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<jtim-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] appears after the references.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jtim-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<jtim-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("tables","figures","captions","title") or not query(<jtim-source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context{
      {show footnote:f=>{
        counter("local-table-note").step()
        context{
          let n=counter("local-table-note").get().first()
          let mark=("*","†","‡","§","||","¶","**","††","‡‡").at(n - 1,default:str(n))
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<jtim-table-note>]
        }
      };body}
      if note!=none{block(above:lead,note)}
      context for item in query(<jtim-table-note>).filter(m=>m.value.table==i){block(width:100%,above:lead,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    for (i,p) in query(<jtim-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:lead,below:lead,sticky:kind==table or p.translated!=none or p.note!=none,[*#if kind==image{[Figure]}else{p.supplement} #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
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
  let supplement()=if has(s("supplement")){
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplement"))
  }
  if out=="title"{first-file()}
  else if out=="cover"{heading(numbering:none)[Cover letter];if named and has(s("cover-letter")){s("cover-letter")}}
  else if out in ("figures","tables","captions"){
    capture(body-content(),source-only:true)
    capture(appendix(),source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{supplement();references()}
  else{
    if complete{{set page(numbering:none);first-file();pagebreak(weak:true)};counter(page).update(1)}
    article-front()
    abstract()
    capture(body-content())
    statements()
    capture(appendix())
    if has(s("bibliography")){pagebreak(weak:true);references()}
    context if query(<jtim-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<jtim-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(image,legends:not complete);if has(s("figure-legends")){block(above:lead,below:lead,s("figure-legends"))}
    }
    if complete{
      if has(s("supplement")){pagebreak(weak:true);supplement()}
    }
  }
}
