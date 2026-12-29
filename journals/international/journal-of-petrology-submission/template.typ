#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ai-declaration"){k+"-blind"}else{k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])


  let mode=get("document_mode",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(a)=a.at("affiliation_list",default:()).map(unit).filter(x=>x!="").dedup()
  let all-units=authors.map(units).flatten().dedup()
  let part(k,h,allow:true)=if allow and has(k){heading(numbering:none,outlined:false,h);slot(k);parbreak()}
  let field(k,h)=if get(k,default:"")!=""{[#strong(h) #get(k)];parbreak()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold")
  show heading.where(level:5).or(heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set text(weight:"regular",style:"italic")
  show heading:set block(above:20pt,below:10pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{right+top},inset:4pt,stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none})
  show table.cell:set par(leading:15.6pt,spacing:5pt)
  let title()={
    set par(leading:1.8pt,spacing:6pt)
    block(width:100%,strong(get("article_type",default:"Research Article")))
    if meta.title!=""{block(width:100%,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}#if a.at("present_address",default:"")!=""{footnote(a.present_address)}]).join(", "))
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>a.at("email",default:"")!="").slice(0,calc.min(1,authors.filter(a=>a.at("email",default:"")!="").len()))}
      for a in contacts{[Correspondence: #a.name #if a.at("email",default:"")!=""{link("mailto:"+a.email,a.email)}];parbreak()}
      if get("corresponding_phone",default:"")!=""{block([Telephone: #get("corresponding_phone")])}
      for a in authors{
        if a.at("email",default:"")!="" and a not in contacts{block(width:100%,[#a.name: #a.email])}
        if a.at("orcid",default:"")!=""{block(width:100%,[#a.name ORCID: #a.orcid])}
      }
    }
  }
  let contributions()=if named and has("author-contributions"){heading(numbering:none)[Author Contribution Statement];slot("author-contributions")}
  let manuscript-head()={
    if has("abstract") or meta.keywords_list.len()>0{
      heading(numbering:none)[Abstract]
      if has("abstract"){slot("abstract");parbreak()}
      if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.sorted(key:k=>lower(k)).join("; ")];parbreak()}
      pagebreak(weak:true)
    }
  }
  let appendix()=if has("appendix"){
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"A1");set math.equation(numbering:"(A1)")
    part("appendix","Appendix")
  }
  let manuscript-content()={
    {
      set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:7pt) if get("line_numbers",default:true) and mode in ("manuscript","review-copy")
      show selector(table).or(figure,footnote.entry):set par.line(numbering:none)
      if mode=="manuscript"{
        show footnote.entry:none
        show footnote:f=>[ [Footnote text: #f.body] ]
        slot("body")
      }else{slot("body")}
      slot("tables");slot("figures");appendix()
    }
  }
  let manuscript-tail()={
    part("acknowledgements","Acknowledgements",allow:named)
    part("funding","Funding",allow:named)
    part("competing-interests","Conflict of interest")
    part("ai-declaration","AI declaration")
    heading(numbering:none)[Data Availability Statement]
    if has("data-availability"){slot("data-availability");parbreak()}
    if has("supporting-information"){[Supporting Information is supplied separately.];parbreak()}
    if has("cover-letter"){[Cover letter is supplied separately.];parbreak()}
  }
  let references()={
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slot("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{slot("bib_manual")}
    }
  }
  let support()={
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    part("supporting-information","Supplementary material")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-line(body,title)={
    let alt=graphic-alt(body).filter(a=>a not in (none,"",number-text(title)))
    block(width:100%,above:3pt,below:4pt,[Alt text: #if alt.len()>0{alt.join("; ")}else{[Alternative text not supplied.]}])
  }
  let inline-content(content)={
    show figure.where(kind:image):f=>{
      let p=oni-parts(f)
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      f
      alt-line(body,title)
    }
    content
  }
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<bib-art>])
      if not source-only{
        block(width:100%,align(center,text(style:"italic",[#f.supplement #n #if f.kind==image and get("figure_placement",default:"end")=="separate"{[is supplied separately.]}else{[appears after the text.]}])))
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<bib-art>#if not source-only{block(width:100%,align(center,text(style:"italic",[Table appears after the text.])))}])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<bib-art>#if not source-only{block(width:100%,align(center,text(style:"italic",[Figure artwork appears after the text.])))}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bib-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<bib-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.any(x=>x.title!=none){pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Fig.]}else{x.supplement} #x.n.] #if x.title!=none{x.title}]}
      if not legends and (i>0 or mode=="manuscript"){pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        table-body(x.body)
      }else if not legends{
        if x.n!=none and not images-only{
          set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
          oni-figure(x.body,kind:image,caption:x.title)
        }else{align(center,x.body)}
      }else if cap!=none{block(width:100%,cap)}
      if k==image and not images-only{alt-line(x.body,x.title)}
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context{if not query(<bib-hidden-note>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  if mode in ("figures-file","tables-file"){
    capture-art({for k in ("abstract","body","tables","figures"){slot(k)};appendix()},source-only:true)
    deferred(if mode=="tables-file"{table}else{image},images-only:mode=="figures-file")
  }else if mode=="cover-letter"{if named{heading[Cover letter];title();slot("cover-letter")}}
  else if mode=="title-page"{title();contributions()}
  else if mode=="supplement"{title();support();if has("bibliography"){heading(numbering:none)[References];render-bib(slot("bibliography"),size:12pt,leading:15.6pt,entry-spacing:6pt)}}
  else{
    title();contributions()
    if meta.title!="" and (has("abstract") or has("body") or has("data-availability")){pagebreak(weak:true)}
    let placement=get("figure_placement",default:"end")
    if mode=="review-copy" or placement=="inline"{
      inline-content({manuscript-head();manuscript-content()});manuscript-tail()
      part("figure-legends","Figure legends");references()
      if mode=="review-copy"{support();if named{part("cover-letter","Cover letter")}}
    }else{
      capture-art({manuscript-head();manuscript-content()})
      manuscript-tail()
      references()
      deferred(table)
      deferred(image)
      part("figure-legends","Figure legends")
    }
  }
}
