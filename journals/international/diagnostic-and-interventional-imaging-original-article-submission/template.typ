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
  let lead=8.7pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:5pt,y:4.35pt))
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
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    if named{
      if authors.len()>0{
        let author(a)={
          let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
          let ns=matched.enumerate().filter(((j,x))=>x.at(0)==a.name).map(((j,x))=>str(j+1))
          [#a.name#if us.len()>0{super(us.join(",")+if ns.len()>0{","}else{""})}#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]
        }
        authors.map(author).join([, ]);parbreak()
      }
      pair([Collaborative author group],m("group_name"))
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
    }
  }
  let article-front()={
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    if named and not complete and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
  }
  let abstract()={
    let rows=(("abstract-objective",[Rationale and Objectives]),("abstract-methods",[Materials (patients) and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,l) in rows{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-content()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let start=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Materials and Methods],[Materials (patients) and Methods],[Patients and Methods]))
    if has(priv("ethics")) and start!=none{
      for (i,e) in nodes.enumerate(){e;if i==start{field([Ethics approval],priv("ethics"),level:2)}}
    }else{
      s("body")
      field([Ethics approval],priv("ethics"))
    }
    s("tables")
    s("figures")
  }
  let title-statements()=if named{
    let conflict=if has(s("competing-interests")){s("competing-interests")}else if m("conflict_status")=="none"{[Declarations of interest: none]}
    field([Declaration of interest],conflict)
    field([Acknowledgments],s("acknowledgements"))
    field([Collaborative group members],s("group-members"))
  }
  let statements()={
    let fund=if has(priv("funding")){priv("funding")}else if m("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
    if named{field([Author contributions],s("author-contributions"));field([CRediT authorship contribution statement],s("credit"))}
    field([Funding],fund)
    if not named{field([Declaration of interest],s("competing-interests-blind"))}
    field([Data statement],priv("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],priv("ai-declaration"))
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
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if not complete{if f.kind==table{[supplied separately.]}else{[artwork supplied separately.]}}else{[appears after the references.]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #if complete{[appears after the references.]}else{[supplied separately.]}])}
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
  let graphic()={
    if complete{heading(numbering:none)[Graphical abstract]}
    set figure(numbering:none)
    show figure.caption:set figure.caption(separator:none)
    if has(s("graphical-abstract")){s("graphical-abstract")}
  }
  if out=="title"{title();title-statements()}
  else if out=="highlights"{heading(numbering:none)[Highlights];s("highlights")}
  else if out=="graphical"{set page(width:13cm,height:auto,margin:0pt,numbering:none);align(center,graphic())}
  else if out=="cover"{heading(numbering:none)[Cover letter];if named and has(s("cover-letter")){s("cover-letter")}}
  else if out in ("figures","tables","captions"){
    capture(body-content(),source-only:true)
    capture(appendix(),source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{supplement();references()}
  else{
    if complete{title();title-statements();pagebreak(weak:true)}
    article-front()
    abstract()
    capture(body-content())
    statements()
    references()
    capture(appendix())
    context if complete and query(<dii-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<dii-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(image,legends:not complete);if has(s("figure-legends")){block(above:lead,below:lead,s("figure-legends"))}
    }
    if complete{
      if has(s("highlights")){pagebreak(weak:true);field([Highlights],s("highlights"))}
      if has(s("graphical-abstract")){pagebreak(weak:true);graphic()}
      if has(s("supplement")){pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
    }
  }
}
