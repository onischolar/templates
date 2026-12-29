#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ethics-statement"){k+"-blind"}else{k}, default: none)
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
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:20pt,below:10pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{right+top},inset:4pt,stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none})
  show table.cell:set par(leading:15.6pt,spacing:5pt)
  let title()={
    if meta.title!=""{block(width:100%,below:15.6pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}]).join(", "))
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>a.at("email",default:"")!="").slice(0,calc.min(1,authors.filter(a=>a.at("email",default:"")!="").len()))}
      for a in contacts{[Correspondence: #a.name #if a.at("email",default:"")!=""{link("mailto:"+a.email,a.email)}];parbreak()}
      for a in authors{
        if a.at("email",default:"")!="" and a not in contacts{block(width:100%,[#a.name: #a.email])}
        if a.at("orcid",default:"")!=""{block(width:100%,[#a.name ORCID: #a.orcid])}
      }
    }
  }
  let disclosures()={
    if named{part("original-publication","Original Publication")}
    heading(numbering:none)[Competing Interests]
    if has("competing-interests"){slot("competing-interests")}
    else if get("competing_interests_status",default:"")=="none"{[The authors declare none.]}
    heading(numbering:none)[Data Availability Statement]
    if has("data-availability"){slot("data-availability")}
    if named{
      heading(numbering:none)[Funding statement]
      if has("funding"){slot("funding")}
      else if get("funding_status",default:"")=="none"{[No specific funding was received.]}
    }
    heading(numbering:none)[Ethics statement]
    if has("ethics-statement"){slot("ethics-statement")}
    if named{
      heading(numbering:none)[Author contributions (CRediT)]
      if has("author-contributions"){slot("author-contributions")}
    }
  }
  let manuscript()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
    heading(numbering:none)[Highlights]
    if has("highlights"){slot("highlights");parbreak()}
    let items=(("highlights-known",[What is already known]),("highlights-new",[What is new]),("highlights-impact",[Potential impact for Research Synthesis Methods readers]))
    if not has("highlights") or items.any(it=>has(it.first())){for (k,h) in items{
      heading(level:2,numbering:none,h)
      if has(k){slot(k);parbreak()}
    }}
    slot("body");slot("figures");slot("tables")
    part("acknowledgements","Acknowledgements",allow:named)
    if has("appendix") or has("supporting-information"){[Supplementary information is supplied separately.];parbreak()}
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
    part("appendix","Appendix");part("supporting-information","Supplementary material")
  }
  let capture-art(content,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if inline{f;return}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<bib-art>])
      if not source-only{
        block(width:100%,text(style:"italic",if f.kind==table{[Table #n is supplied separately.]}else{[Figure #n is supplied separately.]}))
      }
    }
    show table:t=>if inline{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<bib-art>#if not source-only{[Unnumbered table is supplied separately.] }])}
    show image:i=>if inline{i}else{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<bib-art>#if not source-only{[Figure artwork is supplied separately.] }])}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bib-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<bib-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Fig.]}else{x.supplement} #x.n.] #if x.title!=none{x.title}]}
      if not legends and (i>0 or mode=="manuscript"){pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        x.body
      }else{
        if not legends{align(center,x.body)}
        if not images-only{if cap!=none{block(width:100%,cap)}}
      }
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        x.footnotes
      }
    }
  }

  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context{if not query(<bib-hidden-note>).any(m=>m.value==e.note.location()){e}}
  if mode in ("figures-file","tables-file"){
    capture-art({for k in ("abstract","body","figures","tables"){slot(k)}},source-only:true)
    deferred(if mode=="tables-file"{table}else{image},images-only:mode=="figures-file")
  }else if mode=="cover-letter"{
    title();part("cover-letter","Cover letter",allow:named)
    heading(numbering:none)[Competing Interests]
    if has("competing-interests"){slot("competing-interests")}
    else if get("competing_interests_status",default:"")=="none"{[The authors declare none.]}
  }
  else if mode=="title-page"{title();disclosures()}
  else if mode=="supplement"{title();support();if has("bibliography"){heading(numbering:none)[References];render-bib(slot("bibliography"),size:12pt,leading:15.6pt,entry-spacing:6pt)}}
  else{
    title();disclosures()
    if meta.title!="" and (has("abstract") or has("body")){pagebreak(weak:true)}
    if mode=="review-copy"{manuscript();part("figure-legends","Figure legends");support();part("cover-letter","Cover letter",allow:named)}
    else{
      capture-art(manuscript(),inline:get("figure_placement",default:"inline")=="inline")
      if get("figure_placement",default:"inline")=="separate"{deferred(image,legends:true);part("figure-legends","Figure legends")}else{part("figure-legends","Figure legends")}
    }
  }
}
